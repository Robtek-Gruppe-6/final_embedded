#ifndef IMU_SNN_MLP_H
#define IMU_SNN_MLP_H
#include <stdint.h>
#include "fpga_weights.h"
// Signed 16-bit normalized input, integer value / 128.
// Output logits are signed 32-bit mean membrane potentials, integer / 16384.
typedef int16_t data_t;
typedef int32_t acc_t;
#define SNN_INPUT_SCALE 128
#define SNN_MEM_SCALE 16384
void snn_mlp(volatile data_t *feature_mem,
             volatile uint8_t *prediction,
             volatile acc_t logits_out[NUM_CLASSES]);
#endif
