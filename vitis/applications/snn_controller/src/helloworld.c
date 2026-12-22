#define USE_UART_INPUT          0
#define VERBOSE_PRINT           0       /* 1 = raw + averaged probabilities, 0 = "[Model] pred=" only */

#include <stdio.h>
#include <string.h>
#include <stdint.h>
#include <math.h>
#include <xil_types.h>
#include "platform.h"
#include "xil_printf.h"
#include "xparameters.h"
#include "xil_cache.h"
#include "xil_io.h"
#include "xstatus.h"
#include "xdevcfg.h"
#include "xdevcfg_hw.h"
#include "xuartps_hw.h"
#include "sleep.h"
#include <xiltimer.h>
#include "ximu_cnn_hw.h"
#include "xsnn_mlp_hw.h"
#include "xuartps.h"

/* Software filtering on the PS; use RAW BRAM data for FIR/IIR modes. */
#define IMU_SW_RAW 0
#define IMU_SW_FIR 1
#define IMU_SW_IIR 2
#define IMU_SW_AXES 6
#ifndef IMU_SW_FILTER_MODE
#define IMU_SW_FILTER_MODE IMU_SW_RAW  /* IMU_SW_RAW, IMU_SW_FIR, IMU_SW_IIR */
#endif
#if IMU_SW_FILTER_MODE != IMU_SW_RAW && IMU_SW_FILTER_MODE != IMU_SW_FIR && IMU_SW_FILTER_MODE != IMU_SW_IIR
#error "Invalid IMU_SW_FILTER_MODE"
#endif

/* Partial bitstreams generated with xxd -i (rm1_bin / rm2_bin) */
#include "rm1.h"
#include "rm2.h"

#define AVG_K 4
#define CONFIDENCE_THRESH 0.40f

/************************************************************************/
/*                         DFX configuration                            */
/************************************************************************/
#define CNN_RM                  1           /* RM1 = CNN */
#define SNN_RM                  2           /* RM2 = SNN */

#define MAX_BITSTREAM_SIZE      2213820U
#define PCAP_TIMEOUT_US         20000000ULL
#define IDLE_TIMEOUT_US         2000000ULL
#define IDLE_MAX_READS          100000U

#define PCAP_BASEADDR           XPAR_XDEVCFG_0_BASEADDR
#define PCAP_COMPLETION_MASK    (XDCFG_IXR_DMA_DONE_MASK | XDCFG_IXR_D_P_DONE_MASK)

#define DECOUPLER_BASEADDR      XPAR_DFX_DECOUPLER_0_BASEADDR   /* 0x43C00000 */

/* Register window of whichever RM is loaded (same address for both) */
#define RM_BASEADDR             XPAR_XIMU_CNN_0_BASEADDR        /* 0x40010000 */
#define CNN_BASE                RM_BASEADDR
#define SNN_BASE                RM_BASEADDR
#define REG_AP_CTRL             0x00U
#define AP_IDLE_MASK            (1U << 2)

static XDcfg Dcfg;
static int current_rm = 0;      /* 0 = unknown/failed, 1 = RM1, 2 = RM2 */

/* Static so it stays off the stack; lives in DDR */
static unsigned char DmaBuffer[MAX_BITSTREAM_SIZE] __attribute__((aligned(64)));

#define N_CLASSES    5
#define IDLE_CLASS   1
#define UART_BAUDRATE 4000000U

static float prob_hist[AVG_K][N_CLASSES];
static int   hist_head  = 0;
static int   hist_count = 0;
static int   last_printed = -1;

static XUartPs uart;

static int uart_init(void)
{
    XUartPs_Config *config;

    config = XUartPs_LookupConfig(XPAR_XUARTPS_0_BASEADDR);
    if (config == NULL)
        return XST_FAILURE;

    if (XUartPs_CfgInitialize(&uart, config, config->BaseAddress) != XST_SUCCESS)
        return XST_FAILURE;

    if (XUartPs_SetBaudRate(&uart, UART_BAUDRATE) != XST_SUCCESS)
        return XST_FAILURE;

    return XST_SUCCESS;
}

static uint64_t time_us(XTime start, XTime end)
{
    if (end < start) return 0U;
    return ((uint64_t)(end - start) * 1000000ULL) / (uint64_t)COUNTS_PER_SECOND;
}

static void decouple(unsigned int enable)
{
    Xil_Out32(DECOUPLER_BASEADDR, enable ? 1U : 0U);
}

static int pcap_init(void)
{
    XDcfg_Config *Cfg = XDcfg_LookupConfig(PCAP_BASEADDR);
    if (Cfg == NULL) return XST_FAILURE;
    if (XDcfg_CfgInitialize(&Dcfg, Cfg, Cfg->BaseAddr) != XST_SUCCESS) return XST_FAILURE;

    XDcfg_EnablePCAP(&Dcfg);
    XDcfg_SelectPcapInterface(&Dcfg);
    XDcfg_IntrClear(&Dcfg, PCAP_COMPLETION_MASK | XDCFG_IXR_ERROR_FLAGS_MASK);
    return XST_SUCCESS;
}

static int pcap_load(const unsigned char *bits, unsigned int size_bytes)
{
    XTime t_start, t_now;
    int dma_done = 0, pcap_done = 0;

    if (size_bytes == 0U || size_bytes > MAX_BITSTREAM_SIZE || (size_bytes % 4U) != 0U)
        return XST_FAILURE;

    memcpy(DmaBuffer, bits, size_bytes);
    Xil_DCacheFlushRange((INTPTR)DmaBuffer, size_bytes);

    /* XDcfg_IsDmaBusy returns XST_SUCCESS when the DMA IS busy */
    if (XDcfg_IsDmaBusy(&Dcfg) == XST_SUCCESS) return XST_FAILURE;

    XDcfg_EnablePCAP(&Dcfg);
    XDcfg_SelectPcapInterface(&Dcfg);
    XDcfg_IntrClear(&Dcfg, PCAP_COMPLETION_MASK | XDCFG_IXR_ERROR_FLAGS_MASK);

    if (XDcfg_Transfer(&Dcfg,
                       (void *)(((uintptr_t)DmaBuffer) | 1U),
                       size_bytes / 4U,
                       (void *)(uintptr_t)XDCFG_DMA_INVALID_ADDRESS,
                       0U,
                       XDCFG_NON_SECURE_PCAP_WRITE) != XST_SUCCESS)
        return XST_FAILURE;

    XTime_GetTime(&t_start);
    while (!(dma_done && pcap_done)) {
        u32 intr = XDcfg_IntrGetStatus(&Dcfg);

        if (intr & XDCFG_IXR_ERROR_FLAGS_MASK) return XST_FAILURE;
        if (intr & XDCFG_IXR_DMA_DONE_MASK)    dma_done = 1;
        if (intr & XDCFG_IXR_D_P_DONE_MASK)    pcap_done = 1;

        XTime_GetTime(&t_now);
        if (time_us(t_start, t_now) >= PCAP_TIMEOUT_US) return XST_FAILURE;
    }

    XDcfg_IntrClear(&Dcfg, PCAP_COMPLETION_MASK | XDCFG_IXR_ERROR_FLAGS_MASK);
    return XST_SUCCESS;
}

/* A sane HLS ap_ctrl only has bits 7..0 used, and idle must be set */
static int ap_ctrl_is_sane(u32 ap)
{
    return ((ap & 0xFFFFFF00U) == 0U) && ((ap & AP_IDLE_MASK) != 0U);
}

static int rm_wait_idle(u32 *ap_ctrl)
{
    XTime t0, now;
    XTime_GetTime(&t0);
    for (u32 n = 0; n < IDLE_MAX_READS; n++) {
        *ap_ctrl = Xil_In32(RM_BASEADDR + REG_AP_CTRL);
        if (ap_ctrl_is_sane(*ap_ctrl)) return XST_SUCCESS;
        XTime_GetTime(&now);
        if (time_us(t0, now) >= IDLE_TIMEOUT_US) break;
    }
    return XST_FAILURE;
}

/* decouple -> PCAP load -> recouple -> idle check */
static int switch_rm(int which)
{
    const unsigned char *bits = (which == CNN_RM) ? rm1_bin : rm2_bin;
    unsigned int len          = (which == CNN_RM) ? rm1_bin_len : rm2_bin_len;
    const char *name          = (which == CNN_RM) ? "CNN" : "SNN";
    u32 ap = 0;

    xil_printf("Switching to RM%d (%s)...\r\n", which, name);

    decouple(1U);
    if (pcap_load(bits, len) != XST_SUCCESS) {
        current_rm = 0;                         /* RP stays decoupled */
        xil_printf("RM%d load FAILED (RP left decoupled)\r\n", which);
        return XST_FAILURE;
    }
    decouple(0U);
    usleep(10);                                 /* let the new RM settle */

    int idle_ok = (rm_wait_idle(&ap) == XST_SUCCESS);

    current_rm = which;
    xil_printf("RM%d (%s) loaded, ap_ctrl=0x%08x, %s\r\n",
               which, name, (unsigned)ap,
               idle_ok ? "idle OK" : "NOT idle / ap_ctrl not valid");
    return idle_ok ? XST_SUCCESS : XST_FAILURE;
}

/************************************************************************/
/*                         Stuff for reading IMU                        */
/************************************************************************/
#define BRAM_BASE    XPAR_AXI_BRAM_CTRL_0_BASEADDR   /* 0x40000000 */
#define FRAME_WORDS  1020

#define MYMEM_u(A) ((volatile u32 *)BRAM_BASE)[A]

static float translate_to_acc(u8 low, u8 high)
{
    int16_t raw = (s16)(((u16)high << 8) | (u16)low);
    return (float)raw / 8192.0f * 9.80665f;
}

static float gyro_to_degree_p_second(u8 low, u8 high)
{
    s16 raw = (s16)(((u16)high << 8) | (u16)low);
    return (float)raw * 0.00875f;
}

typedef struct {
    float accel_x, accel_y, accel_z;
    float gyro_x, gyro_y, gyro_z;
} imuData;

static u8 bram_byte(u32 addr_value, u32 off)
{
    return (u8)(MYMEM_u((addr_value + off) % FRAME_WORDS) & 0xFF);
}

/* SOFTWARE FILTERS: same fixed-point arithmetic as the FPGA, at 100 Hz.
 * All six axes have independent histories. No extra source files required. */
#if IMU_SW_FILTER_MODE != IMU_SW_RAW
/* Same coefficients, scaling and rounding as FIR_Filter.vhd/IIR_Filter.vhd. */
#if IMU_SW_FILTER_MODE == IMU_SW_FIR
static const int16_t fir_b[13] = {
    95, 238, -388, -1739, 995, 9674, 15017,
    9674, 995, -1739, -388, 238, 95
};
static int16_t fir_history[IMU_SW_AXES][12];

#else
typedef struct {
    int32_t x1, x2, y1, y2;
} sos_state;

static sos_state sos1[IMU_SW_AXES], sos2[IMU_SW_AXES];
#endif

/* Round to nearest, ties away from zero, matching the VHDL round_shift.
 * Division of signed integers in C99 truncates toward zero. */
static int64_t round_shift(int64_t v, unsigned bits)
{
    const int64_t scale = INT64_C(1) << bits;
    const int64_t half = scale / 2;
    return (v >= 0 ? v + half : v - half) / scale;
}

static int16_t saturate16(int64_t v)
{
    if (v > INT16_MAX) return INT16_MAX;
    if (v < INT16_MIN) return INT16_MIN;
    return (int16_t)v;
}

static void imu_sw_reset(void)
{
#if IMU_SW_FILTER_MODE == IMU_SW_FIR
    memset(fir_history, 0, sizeof fir_history);
#else
    memset(sos1, 0, sizeof sos1);
    memset(sos2, 0, sizeof sos2);
#endif
}

#if IMU_SW_FILTER_MODE == IMU_SW_FIR
static int16_t imu_sw_fir(unsigned axis, int16_t input)
{
    if (axis >= IMU_SW_AXES) return input;
    int16_t *h = fir_history[axis];
    int32_t acc = (int32_t)input * fir_b[0];
    for (unsigned k = 1; k < 13; ++k)
        acc += (int32_t)h[k - 1] * fir_b[k];
    for (unsigned k = 11; k > 0; --k) h[k] = h[k - 1];
    h[0] = input;
    return saturate16(round_shift(acc, 15));
}

#else
/* Q1.15 numerator, Q2.14 denominator, 12 internal fractional bits.
 * 64-bit intermediates avoid overflow in the products and signed shifts. */
static int32_t calculate_sos(int32_t x, sos_state *s,
                            int b0, int b1, int b2, int a1, int a2)
{
    int64_t acc = (int64_t)x * b0
                + (int64_t)s->x1 * b1
                + (int64_t)s->x2 * b2
                - INT64_C(2) * s->y1 * a1
                - INT64_C(2) * s->y2 * a2;
    int32_t y = (int32_t)round_shift(acc, 15);
    s->x2 = s->x1;
    s->x1 = x;
    s->y2 = s->y1;
    s->y1 = y;
    return y;
}

static int16_t imu_sw_iir(unsigned axis, int16_t input)
{
    if (axis >= IMU_SW_AXES) return input;
    int32_t x = (int32_t)input * 4096;
    int32_t gain = (int32_t)round_shift((int64_t)x * 8248, 14);
    int32_t y1 = calculate_sos(gain, &sos1[axis], 9788, 19577, 9788, -7424, 7640);
    int32_t y2 = calculate_sos(y1, &sos2[axis], 10150, 20300, 10150, -5390, 1058);
    return saturate16(round_shift(y2, 12));
}
#endif

#endif /* software filter implementation */

#if IMU_SW_FILTER_MODE != IMU_SW_RAW
/* Reconstruct signed counts once, filter, then reuse the original unit conversion. */
static float read_sw_filtered_axis(u32 a, u32 off, unsigned axis)
{
    u8 low = bram_byte(a, off);
    u8 high = bram_byte(a, off + 1U);
    uint16_t bits = ((uint16_t)high << 8) | low;
    int16_t raw = (int16_t)((int32_t)bits - ((bits & 0x8000U) ? 65536 : 0));
#if IMU_SW_FILTER_MODE == IMU_SW_FIR
    int16_t filtered = imu_sw_fir(axis, raw);
#else
    int16_t filtered = imu_sw_iir(axis, raw);
#endif
    bits = (uint16_t)filtered;
    low = (u8)(bits & 0xFFU);
    high = (u8)(bits >> 8);
    return axis < 3U ? translate_to_acc(low, high)
                     : gyro_to_degree_p_second(low, high);
}
#endif

static imuData read_imu_frame(const u32 a)
{
    imuData d;
#if IMU_SW_FILTER_MODE == IMU_SW_RAW
    d.accel_x = translate_to_acc(bram_byte(a, 0),  bram_byte(a, 1));
    d.accel_y = translate_to_acc(bram_byte(a, 2),  bram_byte(a, 3));
    d.accel_z = translate_to_acc(bram_byte(a, 4),  bram_byte(a, 5));
    d.gyro_x  = gyro_to_degree_p_second(bram_byte(a, 6),  bram_byte(a, 7));
    d.gyro_y  = gyro_to_degree_p_second(bram_byte(a, 8),  bram_byte(a, 9));
    d.gyro_z  = gyro_to_degree_p_second(bram_byte(a, 10), bram_byte(a, 11));
#else
    d.accel_x = read_sw_filtered_axis(a,  0, 0);
    d.accel_y = read_sw_filtered_axis(a,  2, 1);
    d.accel_z = read_sw_filtered_axis(a,  4, 2);
    d.gyro_x  = read_sw_filtered_axis(a,  6, 3);
    d.gyro_y  = read_sw_filtered_axis(a,  8, 4);
    d.gyro_z  = read_sw_filtered_axis(a, 10, 5);
#endif
    return d;
}

/************************************************************************/
/*                    Window shared by both models                      */
/************************************************************************/
#define SEQUENCE_LENGTH       384
#define N_CH                  6
#define STRIDE                96

static float window[SEQUENCE_LENGTH][N_CH];
static u32 sample_count = 0;

static void add_sample(const imuData *data)
{
    memmove(window[0], window[1], (SEQUENCE_LENGTH - 1) * N_CH * sizeof(float));

    window[SEQUENCE_LENGTH - 1][0] = data->accel_x;
    window[SEQUENCE_LENGTH - 1][1] = data->accel_y;
    window[SEQUENCE_LENGTH - 1][2] = data->accel_z;
    window[SEQUENCE_LENGTH - 1][3] = data->gyro_x;
    window[SEQUENCE_LENGTH - 1][4] = data->gyro_z;
    window[SEQUENCE_LENGTH - 1][5] = data->gyro_y;

    sample_count++;
}

static int window_ready(void)
{
    return sample_count >= SEQUENCE_LENGTH && (sample_count - SEQUENCE_LENGTH) % STRIDE == 0;
}

static void reset_prob_history(void)
{
    hist_head  = 0;
    hist_count = 0;
    last_printed = -1;
}


/* Throw away everything collected so far (called on every switch) */
static void reset_imu_window(void)
{
#if IMU_SW_FILTER_MODE != IMU_SW_RAW
    imu_sw_reset();
#endif
    memset(window, 0, sizeof(window));
    sample_count = 0;
    reset_prob_history();
}

/* Each model has its own normalization, exported from its own training run */
static const float CNN_NORM_MEAN[N_CH] =
#include "cnn_normalization_mean.txt"
;
static const float CNN_NORM_STD[N_CH] =
#include "cnn_normalization_std.txt"
;
static const float SNN_NORM_MEAN[N_CH] = {-6.4766561e-09f, -3.45314721e-10f, 4.27975033e-09f, 1.7605685f, 0.377109885f, -0.16282852f};
static const float SNN_NORM_STD[N_CH] = {4.08245277f, 2.09599996f, 3.63907433f, 44.6604462f, 46.0831566f, 37.6945686f};

static float pre[SEQUENCE_LENGTH][N_CH];     /* detrended + normalized copy of window */

/* Detrend ax/ay/az per window, then normalize all six channels */
static void preprocess_window(const float *norm_mean, const float *norm_std)
{
    float mean[3] = {0.0f, 0.0f, 0.0f};
    int t, c;

    for (t = 0; t < SEQUENCE_LENGTH; t++)
        for (c = 0; c < 3; c++) mean[c] += window[t][c];
    for (c = 0; c < 3; c++) mean[c] /= (float)SEQUENCE_LENGTH;

    for (t = 0; t < SEQUENCE_LENGTH; t++) {
        for (c = 0; c < N_CH; c++) {
            float v = window[t][c];
            if (c < 3) v -= mean[c];
            pre[t][c] = (v - norm_mean[c]) / norm_std[c];
        }
    }
}



static const char *CLASS_NAMES[N_CLASSES] = {
    "circle", "idle", "square", "stroke", "triangle"
};

static float fast_expf(float x)
{
    if (x < -30.0f) return 0.0f;
    float t = x * 1.4426950409f;                 /* x / ln(2) */
    int   n = (int)t;
    if ((float)n > t) n--;                       /* floor */
    float f = t - (float)n;                      /* 0 <= f < 1 */
    float p = 1.0f + f * (0.6931472f + f * (0.2402265f + f * (0.0555041f
              + f * (0.0096181f + f * 0.0013333f))));   /* 2^f */
    union { u32 u; float fl; } s;
    s.u = (u32)(n + 127) << 23;                  /* 2^n */
    return p * s.fl;
}

static void print_probs(const char *tag, const float *logits, int pred)
{
    float probs[N_CLASSES];
    float maxl = logits[0], sum = 0.0f;
    int i;

    for (i = 1; i < N_CLASSES; i++) if (logits[i] > maxl) maxl = logits[i];
    for (i = 0; i < N_CLASSES; i++) { probs[i] = fast_expf(logits[i] - maxl); sum += probs[i]; }

    xil_printf("[%s] pred=%s |", tag, CLASS_NAMES[pred]);
    for (i = 0; i < N_CLASSES; i++) {
        int tenths = (int)(probs[i] / sum * 1000.0f + 0.5f);   /* percent with one decimal */
        xil_printf(" %s %d.%d%%", CLASS_NAMES[i], tenths / 10, tenths % 10);
    }
    xil_printf("\r\n");
}

/************************************************************************/
/*              Averaging over the last AVG_K inferences                */
/************************************************************************/


static void softmax_probs(const float *logits, float *probs)
{
    float maxl = logits[0], sum = 0.0f;
    int i;

    for (i = 1; i < N_CLASSES; i++) if (logits[i] > maxl) maxl = logits[i];
    for (i = 0; i < N_CLASSES; i++) { probs[i] = fast_expf(logits[i] - maxl); sum += probs[i]; }
    for (i = 0; i < N_CLASSES; i++) probs[i] /= sum;
}



/* Pushes this inference into the ring buffer, averages what is stored (up to AVG_K
 * entries), and returns the best class, or -1 if its averaged probability is
 * below CONFIDENCE_THRESH. avg_out receives the averaged probabilities. */
static int average_predict(const float *logits, float *avg_out, int *best_out)
{
    int c, i, best = 0;

    softmax_probs(logits, prob_hist[hist_head]);
    hist_head = (hist_head + 1) % AVG_K;
    if (hist_count < AVG_K) hist_count++;

    for (c = 0; c < N_CLASSES; c++) {
        float s = 0.0f;
        for (i = 0; i < hist_count; i++) s += prob_hist[i][c];
        avg_out[c] = s / (float)hist_count;
        if (avg_out[c] > avg_out[best]) best = c;
    }

    *best_out = best;
    return (avg_out[best] >= CONFIDENCE_THRESH) ? best : -1;
}

static void print_smoothed(const char *tag, const float *logits)
{
    float avg[N_CLASSES];
    int best, pred, i;

    pred = average_predict(logits, avg, &best);

    if (!VERBOSE_PRINT) {
        if (pred >= 0) {
            if (!(pred == IDLE_CLASS && last_printed == IDLE_CLASS))
                xil_printf("[%s] pred=%s\r\n", tag, CLASS_NAMES[pred]);
            last_printed = pred;
        }
        return;
    }

    if (pred >= 0) xil_printf("[%s avg%d] pred=%s |", tag, hist_count, CLASS_NAMES[pred]);
    else           xil_printf("[%s avg%d] uncertain (best=%s) |", tag, hist_count, CLASS_NAMES[best]);

    for (i = 0; i < N_CLASSES; i++) {
        int tenths = (int)(avg[i] * 1000.0f + 0.5f);
        xil_printf(" %s %d.%d%%", CLASS_NAMES[i], tenths / 10, tenths % 10);
    }
    xil_printf("\r\n");
}

/************************************************************************/
/*                         CNN inference (RM1)                          */
/************************************************************************/
#define CNN_N_IN         (SEQUENCE_LENGTH * N_CH)  /* 2304 values, time-major */
#define CNN_IN_FRAC      20                        /* input  = ap_fixed<32,12>: raw = x * 2^20 */
#define CNN_LOGIT_FRAC   16                        /* logits = ap_fixed<32,16>: x = raw / 2^16 */

/* Buffer the IP reads through its AXI master. Must live in DDR. */
static s32 cnn_buf[CNN_N_IN] __attribute__((aligned(64)));

/* Runs the CNN on 2304 raw ap_fixed<32,12> words. Returns class or -1 on timeout. */
static int cnn_infer_raw(const s32 *raw, float *logits)
{
    int i;

    for (i = 0; i < CNN_N_IN; i++) cnn_buf[i] = raw[i];
    Xil_DCacheFlushRange((UINTPTR)cnn_buf, sizeof(cnn_buf));

    /* input_imu is a 64-bit pointer: low word, then high word */
    Xil_Out32(CNN_BASE + XIMU_CNN_CONTROL_ADDR_INPUT_IMU_DATA,     (u32)(UINTPTR)cnn_buf);
    Xil_Out32(CNN_BASE + XIMU_CNN_CONTROL_ADDR_INPUT_IMU_DATA + 4, 0);

    Xil_Out32(CNN_BASE + XIMU_CNN_CONTROL_ADDR_AP_CTRL, 0x1);                /* ap_start */

    u32 timeout = 5000000;
    while (!(Xil_In32(CNN_BASE + XIMU_CNN_CONTROL_ADDR_AP_CTRL) & 0x2)) {    /* ap_done */
        if (--timeout == 0) return -1;
    }

    int pred = (int)Xil_In32(CNN_BASE + XIMU_CNN_CONTROL_ADDR_PRED_OUT_DATA);

    if (logits) {
        for (i = 0; i < N_CLASSES; i++) {
            s32 r = (s32)Xil_In32(CNN_BASE + XIMU_CNN_CONTROL_ADDR_LOGITS_OUT_BASE + 4 * i);
            logits[i] = (float)r / (float)(1 << CNN_LOGIT_FRAC);
        }
    }
    return pred;
}

/* Takes 2304 floats (already detrended + normalized) and converts to fixed point */
static int cnn_infer_float(const float *x, float *logits)
{
    static s32 raw[CNN_N_IN];
    const float scale = (float)(1 << CNN_IN_FRAC);
    int i;

    for (i = 0; i < CNN_N_IN; i++) {
        float v = x[i];
        if (v >  2047.0f) v =  2047.0f;     /* data_t range is about +-2048 */
        if (v < -2047.0f) v = -2047.0f;
        float s = v * scale;
        raw[i] = (s32)(s >= 0.0f ? s + 0.5f : s - 0.5f);
    }
    return cnn_infer_raw(raw, logits);
}

/************************************************************************/
/*                         SNN inference (RM2)                          */
/************************************************************************/
#define SNN_T_STEPS      96
#define SNN_N_IN         (SNN_T_STEPS * N_CH)     /* 576 values, time-major */
#define SNN_IN_FRAC      7                        /* input: int16_t, raw = x * 128 */

/* Buffer the IP reads through its AXI master. Must live in DDR. */
static s16 snn_buf[SNN_N_IN] __attribute__((aligned(64)));

/* Runs the SNN on 576 signed 16-bit words. Returns class or -1 on failure. */
static int snn_infer_raw(const s16 *raw, float *logits)
{
    int i;

    if (!(Xil_In32(SNN_BASE + XSNN_MLP_CTRL_ADDR_AP_CTRL) & 0x4)) return -1;   /* not idle */

    for (i = 0; i < SNN_N_IN; i++) snn_buf[i] = raw[i];
    Xil_DCacheFlushRange((UINTPTR)snn_buf, sizeof(snn_buf));

    /* feature_mem is a 64-bit pointer: low word, then high word */
    Xil_Out32(SNN_BASE + XSNN_MLP_CTRL_ADDR_FEATURE_MEM_DATA,     (u32)(UINTPTR)snn_buf);
    Xil_Out32(SNN_BASE + XSNN_MLP_CTRL_ADDR_FEATURE_MEM_DATA + 4, 0);

    Xil_Out32(SNN_BASE + XSNN_MLP_CTRL_ADDR_VALID_STEPS_DATA, SNN_T_STEPS);
    Xil_Out32(SNN_BASE + XSNN_MLP_CTRL_ADDR_AP_CTRL, 0x1);                   /* ap_start */

    u32 timeout = 5000000;
    while (!(Xil_In32(SNN_BASE + XSNN_MLP_CTRL_ADDR_AP_CTRL) & 0x2)) {       /* ap_done */
        if (--timeout == 0) return -1;
    }

    int pred = (int)(Xil_In32(SNN_BASE + XSNN_MLP_CTRL_ADDR_PREDICTION_DATA) & 0xFF);
    if (pred >= N_CLASSES) return -1;

    if (logits) {
        for (i = 0; i < N_CLASSES; i++) {
            s32 r = (s32)Xil_In32(SNN_BASE + XSNN_MLP_CTRL_ADDR_LOGITS_OUT_BASE + 4 * i);
            logits[i] = (float)r / (float)((1 << SNN_IN_FRAC) * SNN_T_STEPS);
        }
    }
    return pred;
}

/* Average-pool 384 normalized timesteps to 96, then quantize to Q7. */
static int snn_infer_float(const float *x, float *logits)
{
    static s16 raw[SNN_N_IN];
    const float scale = (float)(1 << SNN_IN_FRAC);
    int i;

    for (i = 0; i < SNN_N_IN; i++) {
        int t = i / N_CH;
        int c = i % N_CH;
        int base = (4 * t) * N_CH + c;
        float v = (x[base] + x[base + N_CH] +
                   x[base + 2 * N_CH] + x[base + 3 * N_CH]) * 0.25f * scale;
        if (!isfinite(v)) return -1;
        if (v > 32767.0f) v = 32767.0f;
        if (v < -32768.0f) v = -32768.0f;

        /* Round to nearest, ties to even (same as Python np.rint). */
        s32 q = (s32)v;
        float f = v - (float)q;
        if (f > 0.5f || (f == 0.5f && q % 2 != 0)) q++;
        if (f < -0.5f || (f == -0.5f && q % 2 != 0)) q--;
        raw[i] = (s16)q;
    }
    return snn_infer_raw(raw, logits);
}

/* Preprocess with the loaded model's own normalization, infer, print */
static void run_inference(void)
{
    float logits[N_CLASSES];
    int pred;

    if (current_rm == CNN_RM) {
        preprocess_window(CNN_NORM_MEAN, CNN_NORM_STD);
        pred = cnn_infer_float(&pre[0][0], logits);
        if (pred >= 0) {
            if (VERBOSE_PRINT) print_probs("CNN", logits, pred);
            print_smoothed("CNN", logits);
        } else {
            xil_printf("CNN timeout\r\n");
        }
    } else if (current_rm == SNN_RM) {
        preprocess_window(SNN_NORM_MEAN, SNN_NORM_STD);
        pred = snn_infer_float(&pre[0][0], logits);
        if (pred >= 0) {
            if (VERBOSE_PRINT) print_probs("SNN", logits, pred);
            print_smoothed("SNN", logits);
        } else {
            xil_printf("SNN inference failed\r\n");
        }
    }
}

/************************************************************************/
/*                          User input (UART)                           */
/************************************************************************/
/* Non-blocking: returns immediately if no key was typed */



static void handle_uart_command(void)
{
    if (!XUartPs_IsReceiveData(XPAR_XUARTPS_0_BASEADDR)) return;

    char c = (char)inbyte();

    if (c == '1' || c == '2') {
        int want = c - '0';
        if (want == current_rm) {
            xil_printf("RM%d already loaded\r\n", want);
        } else {
            switch_rm(want);
            reset_imu_window();
        }
    } else if (c == '?') {
        xil_printf("Current RM: %d, ap_ctrl=0x%08x, samples in window: %d\r\n",
                   current_rm, (unsigned)Xil_In32(RM_BASEADDR + REG_AP_CTRL),
                   (int)sample_count);
    }
}

#if USE_UART_INPUT
/************************************************************************/
/*        UART test mode: windows streamed from the PC (no IMU)         */
/************************************************************************/
#define UART_BASE            XPAR_XUARTPS_0_BASEADDR
#define FRAME_MAGIC0         0xA5U
#define FRAME_MAGIC1         0x5AU
#define RX_IDLE_TIMEOUT_US   500000ULL      /* max gap between two received bytes */

#define ST_OK                0
#define ST_RX_TIMEOUT        1
#define ST_BAD_CHECKSUM      2
#define ST_INFER_FAIL        3
#define ST_BAD_MODEL         4
#define ST_RM_FAIL           5

/* Reads exactly n bytes, polling the UART FIFO. Fails if the line goes quiet. */
static int uart_read(u8 *dst, u32 n)
{
    XTime last, now;
    XTime_GetTime(&last);

    while (n > 0U) {
        if (XUartPs_IsReceiveData(UART_BASE)) {
            *dst++ = (u8)XUartPs_RecvByte(UART_BASE);
            n--;
            XTime_GetTime(&last);
        } else {
            XTime_GetTime(&now);
            if (time_us(last, now) >= RX_IDLE_TIMEOUT_US) return XST_FAILURE;
        }
    }
    return XST_SUCCESS;
}

static void uart_write(const u8 *src, u32 n)
{
    while (n--) XUartPs_SendByte(UART_BASE, *src++);
}

static void send_response(u8 status, int pred, u32 us, const float *logits)
{
    u8 hdr[8];
    float zeros[N_CLASSES] = {0.0f, 0.0f, 0.0f, 0.0f, 0.0f};

    hdr[0] = FRAME_MAGIC0;
    hdr[1] = FRAME_MAGIC1;
    hdr[2] = status;
    hdr[3] = (u8)(pred < 0 ? 0 : pred);
    hdr[4] = (u8)(us);
    hdr[5] = (u8)(us >> 8);
    hdr[6] = (u8)(us >> 16);
    hdr[7] = (u8)(us >> 24);

    uart_write(hdr, sizeof(hdr));
    uart_write((const u8 *)(logits ? logits : zeros), sizeof(zeros));
}

/* Same dispatch as run_inference(), but returns the result instead of printing it */
static int run_inference_uart(float *logits)
{
    if (current_rm == CNN_RM) {
        preprocess_window(CNN_NORM_MEAN, CNN_NORM_STD);
        return cnn_infer_float(&pre[0][0], logits);
    } else if (current_rm == SNN_RM) {
        preprocess_window(SNN_NORM_MEAN, SNN_NORM_STD);
        return snn_infer_float(&pre[0][0], logits);
    }
    return -1;
}

/* Called after the 0xA5 0x5A header was seen. Receives the frame, runs the model, replies. */
static void handle_frame(void)
{
    u8  model = 0;
    u32 rx_sum = 0, sum = 0, i;
    float logits[N_CLASSES] = {0.0f, 0.0f, 0.0f, 0.0f, 0.0f};
    int pred;
    XTime t0, t1;

    /* Receive everything first: the UART FIFO is tiny, so no slow work (like a
     * partial reconfiguration) may happen while the host is still sending. */
    if (uart_read(&model, 1U) != XST_SUCCESS ||
        uart_read((u8 *)window, (u32)sizeof(window)) != XST_SUCCESS ||
        uart_read((u8 *)&rx_sum, 4U) != XST_SUCCESS) {
        send_response(ST_RX_TIMEOUT, 0, 0U, NULL);
        return;
    }

    {
        const u8 *p = (const u8 *)window;
        for (i = 0; i < (u32)sizeof(window); i++) sum += p[i];
    }
    if (sum != rx_sum) {
        send_response(ST_BAD_CHECKSUM, 0, 0U, NULL);
        return;
    }

    if (model > SNN_RM) {
        send_response(ST_BAD_MODEL, 0, 0U, NULL);
        return;
    }
    if (model != 0 && model != current_rm) {
        switch_rm(model);
        if (current_rm != model) {
            send_response(ST_RM_FAIL, 0, 0U, NULL);
            return;
        }
    }
    if (current_rm == 0) {
        send_response(ST_BAD_MODEL, 0, 0U, NULL);
        return;
    }

    XTime_GetTime(&t0);
    pred = run_inference_uart(logits);
    XTime_GetTime(&t1);

    if (pred < 0) send_response(ST_INFER_FAIL, 0, 0U, NULL);
    else          send_response(ST_OK, pred, (u32)time_us(t0, t1), logits);
}

/* Terminal keys, same as handle_uart_command() (reached when the byte starts no frame) */
static void handle_key(char c)
{
    if (c == '1' || c == '2') {
        int want = c - '0';
        if (want == current_rm) xil_printf("RM%d already loaded\r\n", want);
        else                    switch_rm(want);
    } else if (c == '?') {
        xil_printf("Current RM: %d, ap_ctrl=0x%08x\r\n",
                   current_rm, (unsigned)Xil_In32(RM_BASEADDR + REG_AP_CTRL));
    }
}

/* Never returns. Replaces the IMU sampling loop in main(). */
static void uart_input_loop(void)
{
    while (1) {
        if (!XUartPs_IsReceiveData(UART_BASE)) continue;

        u8 c = (u8)XUartPs_RecvByte(UART_BASE);

        if (c == FRAME_MAGIC0) {
            u8 c2 = 0;
            if (uart_read(&c2, 1U) == XST_SUCCESS && c2 == FRAME_MAGIC1) handle_frame();
        } else {
            handle_key((char)c);
        }
    }
}
#endif /* USE_UART_INPUT */

static u64 ticks_since(XTime start)
{
    XTime now;
    XTime_GetTime(&now);
    return (now >= start) ? (now - start) : (start - now);
}

int main(void)
{
    init_platform();
    if (uart_init() != XST_SUCCESS) {
        xil_printf("UART initialization failed\r\n");
        while (1);  
    }
    Xil_DCacheDisable();

    xil_printf("\r\n=== DFX switching + CNN/SNN inference ===\r\n");

    if (pcap_init() != XST_SUCCESS) {
        xil_printf("PCAP init failed\r\n");
        while (1) sleep(1);
    }

    switch_rm(CNN_RM);
    xil_printf("Keys: 1 = RM1 (CNN), 2 = RM2 (SNN), ? = status\r\n");

#if USE_UART_INPUT
    xil_printf("UART input mode: waiting for frames from the PC (IMU not used)\r\n");
    uart_input_loop();                              /* never returns */
#endif

    /* Calibrate the timer against 100 ms, then sample on a 10 ms period. */
    XTime t0, t1, t_start;
    XTime_GetTime(&t0);
    usleep(100000);
    XTime_GetTime(&t1);
    const u64 period = ((t1 >= t0) ? (t1 - t0) : (t0 - t1)) / 10U;
    XTime_GetTime(&t_start);

    u32 addr_value = 0;
    imuData data;

    while (1)
    {
        handle_uart_command();

        data = read_imu_frame(addr_value);
        addr_value = (addr_value + 12) % FRAME_WORDS;
        add_sample(&data);

        if (window_ready()) run_inference();

        while (ticks_since(t_start) < period) { }   /* wait out the rest of the 10 ms */
        XTime_GetTime(&t_start);
    }

    cleanup_platform();
    return 0;
}