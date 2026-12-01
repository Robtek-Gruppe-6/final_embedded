#include <stdio.h>
#include <string.h>
#include <stdint.h>
#include <stdarg.h>

#include "xparameters.h"
#include "xdevcfg.h"
#include "xdevcfg_hw.h"
#include "xil_cache.h"
#include "xil_printf.h"
#include "xstatus.h"
#include "xiltimer.h"
#include "sleep.h"
#include "platform.h"
#include "ximu_cnn_hw.h" 

/* Uart */
#include "xuartps.h"


#define N_INPUTS        768
#define N_CLASSES       5
#define UART_BAUD       921600u

/* VERIFY against xds_cnn_hw.h */
#define ACCEL_BASE        XPAR_XIMU_CNN_0_BASEADDR
#define REG_AP_CTRL       0x00
#define REG_INPUT_L       0x10
#define REG_INPUT_H       0x14
#define REG_PRED_OUT      0x1C
#define REG_LOGITS_BASE   0x30      /* 5 x 64-bit slots, logit_t = ap_fixed<40,20> */

#define AP_START          (1U << 0)
#define AP_DONE           (1U << 1)
#define LOGIT_FRAC_BITS   20

static int32_t ddr_input[N_INPUTS] __attribute__((aligned(64)));

static inline void     ip_write(uint32_t o, uint32_t v) { Xil_Out32(ACCEL_BASE + o, v); }
static inline uint32_t ip_read(uint32_t o)              { return Xil_In32(ACCEL_BASE + o); }

static void uart_set_baudrate(uint32_t baud)
{
    XUartPs Uart;
    XUartPs_Config *Cfg = XUartPs_LookupConfig(XPAR_XSLCR_0_DEVICE_ID);
    if (Cfg == NULL) return;
    if (XUartPs_CfgInitialize(&Uart, Cfg, Cfg->BaseAddress) != XST_SUCCESS) return;
    (void)XUartPs_SetBaudRate(&Uart, baud);
}

static void tx(const void *p, uint32_t n)
{
    const uint8_t *b = (const uint8_t *)p;
    while (n--) outbyte((char)*b++);
}

int main(void)
{
    init_platform();
    uart_set_baudrate(UART_BAUD);

    uint8_t *rx = (uint8_t *)ddr_input;

    for (;;) {
        for (uint32_t i = 0; i < sizeof(ddr_input); i++)
            rx[i] = (uint8_t)inbyte();

        Xil_DCacheFlushRange((UINTPTR)ddr_input, sizeof(ddr_input));
        ip_write(REG_INPUT_L, (uint32_t)(UINTPTR)ddr_input);
        ip_write(REG_INPUT_H, 0U);

        XTime t0, t1;
        XTime_GetTime(&t0);
        ip_write(REG_AP_CTRL, AP_START);
        while (!(ip_read(REG_AP_CTRL) & AP_DONE)) { }   /* ap_done is clear-on-read */
        XTime_GetTime(&t1);

        uint8_t  pred = (uint8_t)ip_read(REG_PRED_OUT);
        uint32_t us   = (uint32_t)(((t1 - t0) * 1000000ULL) / COUNTS_PER_SECOND);

        float logits[N_CLASSES];
        for (int i = 0; i < N_CLASSES; i++) {
            uint64_t raw = ((uint64_t)ip_read(REG_LOGITS_BASE + 8 * i + 4) << 32)
                         |  ip_read(REG_LOGITS_BASE + 8 * i);
            logits[i] = (float)((int64_t)(raw << 24) >> 24) / (float)(1 << LOGIT_FRAC_BITS);
        }

        tx(&pred, 1);
        tx(&us, 4);
        tx(logits, sizeof(logits));
    }
}
