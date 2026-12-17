#include <stdint.h>
#include "hls_weights_c_style/fpga_weights.h"

static_assert(sizeof(int) == 4, "The DFX AXI-Lite interface requires 32-bit int");

static const int16_t identity_projection_weights[32][32][1] = {};
static const int16_t identity_projection_bias[32] = {};

template<int D>
static int32_t rounded_away(int64_t value) {
#pragma HLS INLINE
    return value < 0
        ? (int32_t)-((-value + D / 2) / D)
        : (int32_t)((value + D / 2) / D);
}

template<int T, int I, int O, int K, int P, bool PROJECTED>
static void residual_block(
    const int32_t (&input)[T][I],
    int32_t (&output)[T / P][O],
    const int16_t (&weights)[O][I][K],
    const int16_t (&bias)[O],
    const int16_t (&projection_weights)[O][I][1],
    const int16_t (&projection_bias)[O]) {
#pragma HLS INLINE off
    for (int o = 0; o < O; ++o) {
        int32_t membrane = 0;
        int32_t previous_spike = 0;
        int32_t pooled_spikes = 0;

        for (int t = 0; t < T; ++t) {
            int64_t convolution = (int64_t)bias[o] * ACTIVATION_SCALE;
            for (int i = 0; i < I; ++i) {
                for (int k = 0; k < K; ++k) {
                    const int j = t + k - K / 2;
                    if (j >= 0 && j < T) {
                        convolution += (int64_t)input[j][i] * weights[o][i][k];
                    }
                }
            }

            int64_t residual;
            if (PROJECTED) {
                residual = (int64_t)projection_bias[o] * ACTIVATION_SCALE;
                for (int i = 0; i < I; ++i) {
                    residual += (int64_t)input[t][i] * projection_weights[o][i][0];
                }
            } else {
                residual = (int64_t)input[t][o] * WEIGHT_SCALE;
            }

            membrane = rounded_away<LIF_BETA_DEN>(
                           (int64_t)membrane * LIF_BETA_NUM)
                     + rounded_away<WEIGHT_SCALE>(convolution + residual)
                     - previous_spike;

            previous_spike = membrane > LIF_THRESHOLD_Q
                ? ACTIVATION_SCALE : 0;
            pooled_spikes += previous_spike;

            if ((t + 1) % P == 0) {
                output[t / P][o] = rounded_away<P>(pooled_spikes);
                pooled_spikes = 0;
            }
        }
    }
}

static int32_t q21_to_q16_ap_rnd(int32_t value) {
#pragma HLS INLINE
    const int64_t shifted = (int64_t)value + 16;
    return shifted >= 0
        ? (int32_t)(shifted / 32)
        : (int32_t)-((-shifted + 31) / 32);
}

static void infer(const int32_t input_q20[T_STEPS][N_FEATURES],
                  int32_t logits_q16[NUM_CLASSES],
                  int &prediction) {
    int32_t pooled_input[96][6] = {};
    int32_t block1_output[48][24];
    int32_t block2_output[24][32];
    int32_t block3_output[24][32];

#pragma HLS ARRAY_PARTITION variable=pooled_input complete dim=2
#pragma HLS BIND_STORAGE variable=pooled_input type=ram_2p impl=bram
#pragma HLS BIND_STORAGE variable=block1_output type=ram_2p impl=bram
#pragma HLS BIND_STORAGE variable=block2_output type=ram_2p impl=bram
#pragma HLS BIND_STORAGE variable=block3_output type=ram_2p impl=bram

    for (int t = 0; t < T_STEPS; ++t) {
        for (int channel = 0; channel < N_FEATURES; ++channel) {
#pragma HLS PIPELINE II=1
            const int32_t activation_q10 =
                rounded_away<1024>(input_q20[t][channel]);
            pooled_input[t / 4][channel] += activation_q10;
        }
    }
    for (int t = 0; t < 96; ++t) {
        for (int channel = 0; channel < N_FEATURES; ++channel) {
#pragma HLS PIPELINE II=1
            pooled_input[t][channel] = rounded_away<4>(pooled_input[t][channel]);
        }
    }

    residual_block<96, 6, 24, 7, 2, true>(
        pooled_input, block1_output, conv1_weights, conv1_bias,
        shortcut1_weights, shortcut1_bias);
    residual_block<48, 24, 32, 5, 2, true>(
        block1_output, block2_output, conv2_weights, conv2_bias,
        shortcut2_weights, shortcut2_bias);
    residual_block<24, 32, 32, 3, 1, false>(
        block2_output, block3_output, conv3_weights, conv3_bias,
        identity_projection_weights, identity_projection_bias);

    int32_t features[224];
    int feature = 0;
    for (int level = 0; level < 3; ++level) {
        const int bins = readout_levels[level];
        const int bin_length = 24 / bins;
        for (int channel = 0; channel < 32; ++channel) {
            for (int bin = 0; bin < bins; ++bin) {
                int32_t sum = 0;
                for (int t = bin * bin_length; t < (bin + 1) * bin_length; ++t) {
                    sum += block3_output[t][channel];
                }
                features[feature++] = rounded_away<24>(sum * (24 / bin_length));
            }
        }
    }

    int32_t logits_q21[NUM_CLASSES];
    for (int output = 0; output < NUM_CLASSES; ++output) {
        int64_t sum = (int64_t)classifier_bias[output] * ACTIVATION_SCALE;
        for (int i = 0; i < 224; ++i) {
            sum += (int64_t)features[i] * classifier_weights[output][i];
        }
        logits_q21[output] = (int32_t)sum;
        logits_q16[output] = q21_to_q16_ap_rnd(logits_q21[output]);
    }

    prediction = 0;
    for (int output = 1; output < NUM_CLASSES; ++output) {
        if (logits_q21[output] > logits_q21[prediction]) {
            prediction = output;
        }
    }
}

void residual_pyramid(const int32_t *input_imu,
                      int *pred_out,
                      int32_t logits_out[NUM_CLASSES]) {
#pragma HLS INTERFACE m_axi port=input_imu offset=slave bundle=gmem depth=2304
#pragma HLS INTERFACE s_axilite port=input_imu bundle=control
#pragma HLS INTERFACE s_axilite port=pred_out bundle=control
#pragma HLS INTERFACE s_axilite port=logits_out bundle=control
#pragma HLS INTERFACE s_axilite port=return bundle=control

    int32_t input_q20[T_STEPS][N_FEATURES];
#pragma HLS BIND_STORAGE variable=input_q20 type=ram_2p impl=bram
#pragma HLS ARRAY_PARTITION variable=input_q20 complete dim=2

    for (int i = 0; i < T_STEPS * N_FEATURES; ++i) {
#pragma HLS PIPELINE II=1
        input_q20[i / N_FEATURES][i % N_FEATURES] = input_imu[i];
    }

    int prediction;
    int32_t logits_q16[NUM_CLASSES];
#pragma HLS ARRAY_PARTITION variable=logits_q16 complete dim=1
    infer(input_q20, logits_q16, prediction);

    *pred_out = prediction;
    for (int i = 0; i < NUM_CLASSES; ++i) {
#pragma HLS UNROLL
        logits_out[i] = logits_q16[i];
    }
}
