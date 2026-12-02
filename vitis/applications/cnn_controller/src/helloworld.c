#include <stddef.h>
#include <stdint.h>
#include <string.h>

#include "platform.h"
#include "xil_cache.h"
#include "xil_io.h"
#include "xil_printf.h"
#include "xiltimer.h"
#include "xparameters.h"
#include "xstatus.h"
#include "xuartps.h"
#include "ximu_cnn_hw.h"

#define CNN_SAMPLE_COUNT        384U
#define CNN_CHANNEL_COUNT       6U
#define CNN_INPUT_VALUE_COUNT   (CNN_SAMPLE_COUNT * CNN_CHANNEL_COUNT)
#define CNN_CLASS_COUNT         5U

#define UART_BAUD_RATE          921600U
#define CNN_TIMEOUT_SECONDS     1U

#define CNN_BASE_ADDRESS        XPAR_XIMU_CNN_0_BASEADDR
#define CNN_REG_CONTROL         XIMU_CNN_CONTROL_ADDR_AP_CTRL
#define CNN_REG_INPUT_ADDRESS   XIMU_CNN_CONTROL_ADDR_INPUT_IMU_DATA
#define CNN_REG_PREDICTION      XIMU_CNN_CONTROL_ADDR_PRED_OUT_DATA
#define CNN_REG_LOGITS          XIMU_CNN_CONTROL_ADDR_LOGITS_OUT_BASE

#define CNN_CONTROL_START       (1U << 0)
#define CNN_CONTROL_DONE        (1U << 1)

#define CNN_LOGIT_FRACTION_BITS 20U
#define CNN_LOGIT_TOTAL_BITS    40U
#define CNN_LOGIT_SLOT_BYTES    8U
#define CNN_LOGIT_UPPER_OFFSET  4U

static int32_t input_window[CNN_INPUT_VALUE_COUNT] __attribute__((aligned(64)));

static int configure_uart(void)
{
    XUartPs uart;
    XUartPs_Config *config =
        XUartPs_LookupConfig(XPAR_XUARTPS_0_DEVICE_ID);
    int status;

    if (config == NULL) {
        return XST_FAILURE;
    }

    status = XUartPs_CfgInitialize(&uart, config, config->BaseAddress);
    if (status != XST_SUCCESS) {
        return status;
    }

    return XUartPs_SetBaudRate(&uart, UART_BAUD_RATE);
}

static void receive_input_window(void)
{
    uint8_t *input_bytes = (uint8_t *)input_window;
    size_t byte_count = sizeof(input_window);

    /* The host sends 2304 little-endian int32 values (9216 bytes). */
    for (size_t i = 0; i < byte_count; ++i) {
        input_bytes[i] = (uint8_t)inbyte();
    }
}

static float read_logit(unsigned int class_index)
{
    uintptr_t logit_address =
        CNN_BASE_ADDRESS + CNN_REG_LOGITS + class_index * CNN_LOGIT_SLOT_BYTES;
    uint32_t low_word = Xil_In32(logit_address);
    uint32_t high_word = Xil_In32(logit_address + CNN_LOGIT_UPPER_OFFSET);
    uint64_t raw_value =
        ((uint64_t)(high_word & 0xffU) << 32) | low_word;
    int64_t signed_value = (int64_t)raw_value;

    /* Sign-extend the 40-bit ap_fixed<40,20> value. */
    if ((raw_value & (UINT64_C(1) << (CNN_LOGIT_TOTAL_BITS - 1U))) != 0U) {
        signed_value -= (INT64_C(1) << CNN_LOGIT_TOTAL_BITS);
    }

    return (float)signed_value / (float)(1U << CNN_LOGIT_FRACTION_BITS);
}

static int run_cnn(uint8_t *prediction,
                   uint32_t *runtime_us,
                   float logits[CNN_CLASS_COUNT])
{
    uintptr_t input_address = (uintptr_t)input_window;
    XTime start_time;
    XTime current_time;
    uint32_t control;

    Xil_DCacheFlushRange((INTPTR)input_window, sizeof(input_window));

    Xil_Out32(CNN_BASE_ADDRESS + CNN_REG_INPUT_ADDRESS,
              (uint32_t)input_address);
    Xil_Out32(CNN_BASE_ADDRESS + CNN_REG_INPUT_ADDRESS + 4U,
              (uint32_t)((uint64_t)input_address >> 32));

    XTime_GetTime(&start_time);
    Xil_Out32(CNN_BASE_ADDRESS + CNN_REG_CONTROL, CNN_CONTROL_START);

    for (;;) {
        control = Xil_In32(CNN_BASE_ADDRESS + CNN_REG_CONTROL);
        if ((control & CNN_CONTROL_DONE) != 0U) {
            break;
        }

        XTime_GetTime(&current_time);
        if ((current_time - start_time) >
            ((XTime)CNN_TIMEOUT_SECONDS * COUNTS_PER_SECOND)) {
            return XST_FAILURE;
        }
    }

    XTime_GetTime(&current_time);
    *runtime_us = (uint32_t)(
        ((current_time - start_time) * 1000000ULL) / COUNTS_PER_SECOND);
    *prediction = (uint8_t)Xil_In32(CNN_BASE_ADDRESS + CNN_REG_PREDICTION);

    for (unsigned int i = 0; i < CNN_CLASS_COUNT; ++i) {
        logits[i] = read_logit(i);
    }

    return XST_SUCCESS;
}

static void send_bytes(const uint8_t *bytes, size_t count)
{
    for (size_t i = 0; i < count; ++i) {
        outbyte((char)bytes[i]);
    }
}

static void send_u32_little_endian(uint32_t value)
{
    for (unsigned int shift = 0; shift < 32U; shift += 8U) {
        outbyte((char)((value >> shift) & 0xffU));
    }
}

static void send_float_little_endian(float value)
{
    uint32_t float_bits;

    memcpy(&float_bits, &value, sizeof(float_bits));
    send_u32_little_endian(float_bits);
}

static void send_response(uint8_t prediction,
                          uint32_t runtime_us,
                          const float logits[CNN_CLASS_COUNT])
{
    send_bytes(&prediction, sizeof(prediction));
    send_u32_little_endian(runtime_us);

    for (unsigned int i = 0; i < CNN_CLASS_COUNT; ++i) {
        send_float_little_endian(logits[i]);
    }
}

int main(void)
{
    uint8_t prediction;
    uint32_t runtime_us;
    float logits[CNN_CLASS_COUNT];
    int status;

    init_platform();

    status = configure_uart();
    if (status != XST_SUCCESS) {
        xil_printf("UART setup failed (status %d)\r\n", status);
        cleanup_platform();
        return status;
    }

    for (;;) {
        receive_input_window();

        status = run_cnn(&prediction, &runtime_us, logits);
        if (status != XST_SUCCESS) {
            prediction = UINT8_MAX;
            runtime_us = 0U;
            memset(logits, 0, sizeof(logits));
        }

        send_response(prediction, runtime_us, logits);
    }
}
