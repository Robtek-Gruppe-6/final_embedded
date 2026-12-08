#include "snn_mlp.h"
#include <limits.h>

static_assert(WEIGHT_SCALE == 128, "Expected the trainer's Q7 weights");
static_assert(N_FEATURES == 6, "Expected six IMU channels");
static_assert(INPUT_SIZE == T_STEPS * N_FEATURES, "Invalid input depth");
static constexpr int BETA_Q15 = int(LIF_BETA * 32768.0 + 0.5);
static constexpr int THRESHOLD_Q14 = int(LIF_THRESHOLD * SNN_MEM_SCALE + 0.5);

static acc_t saturate(int64_t v) {
#pragma HLS INLINE
    if (v > INT32_MAX) return INT32_MAX;
    if (v < INT32_MIN) return INT32_MIN;
    return (acc_t)v;
}

static uint8_t lif_update(int64_t current, acc_t &mem) {
#pragma HLS INLINE
    // Delayed reset: use previous membrane, then integrate and emit spike.
    const bool reset = mem > THRESHOLD_Q14;
    const int64_t decay = ((int64_t)mem * BETA_Q15) >> 15;
    mem = saturate(decay + current - (reset ? THRESHOLD_Q14 : 0));
    return mem > THRESHOLD_Q14;
}

void snn_mlp(volatile data_t *feature_mem,
             volatile uint8_t *prediction,
             volatile acc_t logits_out[NUM_CLASSES]) {
#pragma HLS INTERFACE m_axi port=feature_mem offset=slave bundle=gmem depth=INPUT_SIZE
#pragma HLS INTERFACE s_axilite port=feature_mem bundle=CTRL
#pragma HLS INTERFACE s_axilite port=prediction bundle=CTRL
#pragma HLS INTERFACE s_axilite port=logits_out bundle=CTRL
#pragma HLS INTERFACE s_axilite port=return bundle=CTRL

    // All state is local to one window; no state persists between calls.
    acc_t mem1[HIDDEN1] = {0};
    acc_t mem2[HIDDEN2] = {0};
    acc_t mem3[NUM_CLASSES] = {0};
    uint8_t spk1[HIDDEN1], spk2[HIDDEN2];
    int64_t sum[NUM_CLASSES] = {0};
    data_t x[N_FEATURES];
#pragma HLS ARRAY_PARTITION variable=x complete
#pragma HLS ARRAY_PARTITION variable=mem3 complete
#pragma HLS ARRAY_PARTITION variable=sum complete

    // Consume a contiguous time-major buffer, six signed 16-bit values per step.
    for (int t = 0; t < T_STEPS; ++t) {
        READ_SAMPLE: for (int i = 0; i < N_FEATURES; ++i) {
#pragma HLS PIPELINE II=1
            x[i] = feature_mem[t*N_FEATURES + i];
        }
        FC1: for (int h = 0; h < HIDDEN1; ++h) {
            // Q7 x Q7 -> Q14; bias Q7 -> Q14. No per-product truncation.
            int64_t current = (int64_t)fc1_b[h] * 128;
            MAC1: for (int i = 0; i < N_FEATURES; ++i) {
#pragma HLS PIPELINE II=1
                current += (int32_t)x[i] * (int32_t)fc1_w[h][i];
            }
            spk1[h] = lif_update(current, mem1[h]);
        }
        FC2: for (int h = 0; h < HIDDEN2; ++h) {
            // A spike is exactly 0 or 1, so only additions are necessary.
            int32_t current = fc2_b[h];
            MAC2: for (int i = 0; i < HIDDEN1; ++i) {
#pragma HLS PIPELINE II=1
                if (spk1[i]) current += fc2_w[h][i];
            }
            spk2[h] = lif_update((int64_t)current * 128, mem2[h]);
        }
        FC3: for (int o = 0; o < NUM_CLASSES; ++o) {
            int32_t current = fc3_b[o];
            MAC3: for (int i = 0; i < HIDDEN2; ++i) {
#pragma HLS PIPELINE II=1
                if (spk2[i]) current += fc3_w[o][i];
            }
            lif_update((int64_t)current * 128, mem3[o]);
            sum[o] += mem3[o];
        }
    }
    int best = 0;
    for (int o = 0; o < NUM_CLASSES; ++o) {
        if (sum[o] > sum[best]) best = o;
        logits_out[o] = (acc_t)(sum[o] / T_STEPS);
    }
    *prediction = (uint8_t)best;
}
