#include "ap_fixed.h"

typedef ap_fixed<32,12,AP_RND,AP_SAT> data_t;   // activations / input (raw = x * 2^20)
typedef ap_fixed<32,16,AP_RND,AP_SAT> logit_t;  // 32 bit => one AXI-Lite register per logit
typedef ap_fixed<24,8,AP_RND,AP_SAT> weight_t;
// Plain accumulator (default AP_TRN / AP_WRAP): no rounding or saturation logic
// in the loop-carried "acc +=" path, so II=1 is realistic. 24 integer bits is
// far more than the activations can reach, so wrapping cannot happen in practice.
typedef ap_fixed<48,24> acc_t;

constexpr int T = 384;
constexpr int IN_CH = 6;
constexpr int K1 = 7;
constexpr int C1 = 8;
constexpr int L1 = T - K1 + 1;          // 380
constexpr int POOL1_SIZE = 4;
constexpr int P1 = L1 / POOL1_SIZE;     // 95
constexpr int K2 = 7;
constexpr int C2 = 16;
constexpr int L2 = P1 - K2 + 1;         // 91
constexpr int POOL2_SIZE = 4;
constexpr int P2 = L2 / POOL2_SIZE;     // 22
constexpr int K3 = 7;
constexpr int C3 = 16;
constexpr int L3 = P2 - K3 + 1;         // 18
constexpr int POOL3_SIZE = 2;
constexpr int P3 = L3 / POOL3_SIZE;     // 9
constexpr int N_CLASSES = 5;

// Include the brace-enclosed array initializers exported by cnn_model.py.
namespace weights {
static const weight_t CONV1_W[K1][IN_CH][C1] =
#include "../../python_scripts/CNN/weights_c_style/conv1_weights.txt"
;
static const weight_t CONV1_B[C1] =
#include "../../python_scripts/CNN/weights_c_style/conv1_bias.txt"
;
static const weight_t CONV2_W[K2][C1][C2] =
#include "../../python_scripts/CNN/weights_c_style/conv2_weights.txt"
;
static const weight_t CONV2_B[C2] =
#include "../../python_scripts/CNN/weights_c_style/conv2_bias.txt"
;
static const weight_t CONV3_W[K3][C2][C3] =
#include "../../python_scripts/CNN/weights_c_style/conv3_weights.txt"
;
static const weight_t CONV3_B[C3] =
#include "../../python_scripts/CNN/weights_c_style/conv3_bias.txt"
;
static const weight_t CLS_W[C3][N_CLASSES] =
#include "../../python_scripts/CNN/weights_c_style/classifier_weights.txt"
;
static const weight_t CLS_B[N_CLASSES] =
#include "../../python_scripts/CNN/weights_c_style/classifier_bias.txt"
;
}

// Saturating conversion happens here (data_t is AP_SAT), not inside the MAC loop.
static inline data_t relu_dt(acc_t x) {
#pragma HLS INLINE
    return x > 0 ? (data_t)x : (data_t)0;
}

// Conv1D + folded BatchNorm + ReLU + max pooling (size/stride 4).
static void conv1_relu_pool(const data_t in[T][IN_CH],
                            data_t out[P1][C1]) {
#pragma HLS INLINE off
    POOL_TIME1: for (int p = 0; p < P1; ++p) {
        FILTER1: for (int oc = 0; oc < C1; ++oc) {
            data_t maxv = 0;
            POOL1: for (int q = 0; q < POOL1_SIZE; ++q) {
                int t = POOL1_SIZE*p + q;
                acc_t acc = weights::CONV1_B[oc];
                MAC1: for (int m = 0; m < K1*IN_CH; ++m) {
#pragma HLS PIPELINE II=1
                    int k = m / IN_CH;
                    int ic = m % IN_CH;
                    acc += in[t+k][ic] * weights::CONV1_W[k][ic][oc];
                }
                data_t v = relu_dt(acc);
                if (q == 0 || v > maxv) maxv = v;
            }
            out[p][oc] = maxv;
        }
    }
}

// Conv1D + folded BatchNorm + ReLU + max pooling (size/stride 4).
static void conv2_relu_pool(const data_t in[P1][C1],
                            data_t out[P2][C2]) {
#pragma HLS INLINE off
    POOL_TIME2: for (int p = 0; p < P2; ++p) {
        FILTER2: for (int oc = 0; oc < C2; ++oc) {
            data_t maxv = 0;
            POOL2: for (int q = 0; q < POOL2_SIZE; ++q) {
                int t = POOL2_SIZE*p + q;
                acc_t acc = weights::CONV2_B[oc];
                MAC2: for (int m = 0; m < K2*C1; ++m) {
#pragma HLS PIPELINE II=1
                    int k = m / C1;
                    int ic = m % C1;
                    acc += in[t+k][ic] * weights::CONV2_W[k][ic][oc];
                }
                data_t v = relu_dt(acc);
                if (q == 0 || v > maxv) maxv = v;
            }
            out[p][oc] = maxv;
        }
    }
}

// Conv1D + folded BatchNorm + ReLU + max pooling (size/stride 2).
static void conv3_relu_pool(const data_t in[P2][C2],
                            data_t out[P3][C3]) {
#pragma HLS INLINE off
    POOL_TIME3: for (int p = 0; p < P3; ++p) {
        FILTER3: for (int oc = 0; oc < C3; ++oc) {
            data_t maxv = 0;
            POOL3: for (int q = 0; q < POOL3_SIZE; ++q) {
                int t = POOL3_SIZE*p + q;
                acc_t acc = weights::CONV3_B[oc];
                MAC3: for (int m = 0; m < K3*C2; ++m) {
#pragma HLS PIPELINE II=1
                    int k = m / C2;
                    int ic = m % C2;
                    acc += in[t+k][ic] * weights::CONV3_W[k][ic][oc];
                }
                data_t v = relu_dt(acc);
                if (q == 0 || v > maxv) maxv = v;
            }
            out[p][oc] = maxv;
        }
    }
}

// Global average pooling + dense classifier + argmax.
// Softmax and dropout are unnecessary for inference class prediction.
static int gap_dense_argmax(const data_t in[P3][C3],
                            logit_t logits_out[N_CLASSES]) {
#pragma HLS INLINE off
    data_t gap[C3];
#pragma HLS ARRAY_PARTITION variable=gap complete dim=1
    const ap_ufixed<24,1,AP_RND,AP_SAT> inv_len = 1.0 / P3;

    GAP_CHANNEL: for (int c = 0; c < C3; ++c) {
        acc_t sum = 0;
        GAP_TIME: for (int t = 0; t < P3; ++t) {
#pragma HLS PIPELINE II=1
            sum += in[t][c];
        }
        gap[c] = (data_t)(sum * inv_len);
    }

    int pred = 0;
    logit_t best = 0;
    CLASS_LOOP: for (int o = 0; o < N_CLASSES; ++o) {
        acc_t acc = weights::CLS_B[o];
        DENSE_MAC: for (int c = 0; c < C3; ++c) {
#pragma HLS PIPELINE II=1
            acc += gap[c] * weights::CLS_W[c][o];
        }
        logit_t v = (logit_t)acc;
        logits_out[o] = v;
        if (o == 0 || v > best) {
            best = v;
            pred = o;
        }
    }
    return pred;
}

// Input: 384-sample window, detrended on accelerometer channels and
// normalized per channel before calling this accelerator.
// DDR order: ax0, ay0, az0, gx0, gy0, gz0, ax1, ...
// DDR holds raw ap_fixed<32,12> bits, i.e. int32(round(x * 2^20)).
void imu_cnn(const data_t *input_imu, int *pred_out,
             logit_t logits_out[N_CLASSES]) {
#pragma HLS INTERFACE m_axi port=input_imu offset=slave bundle=gmem depth=2304
#pragma HLS INTERFACE s_axilite port=input_imu bundle=control
#pragma HLS INTERFACE s_axilite port=pred_out bundle=control
#pragma HLS INTERFACE s_axilite port=logits_out bundle=control
#pragma HLS INTERFACE s_axilite port=return bundle=control

    static data_t imu[T][IN_CH];
    static data_t pool1[P1][C1];
    static data_t pool2[P2][C2];
    static data_t pool3[P3][C3];
#pragma HLS BIND_STORAGE variable=imu type=ram_2p impl=bram
#pragma HLS BIND_STORAGE variable=pool1 type=ram_2p impl=bram
#pragma HLS BIND_STORAGE variable=pool2 type=ram_2p impl=bram
#pragma HLS BIND_STORAGE variable=pool3 type=ram_2p impl=bram

    LOAD_INPUT: for (int i = 0; i < T*IN_CH; ++i) {
#pragma HLS PIPELINE II=1
        imu[i/IN_CH][i%IN_CH] = input_imu[i];
    }

    conv1_relu_pool(imu, pool1);
    conv2_relu_pool(pool1, pool2);
    conv3_relu_pool(pool2, pool3);
    *pred_out = gap_dense_argmax(pool3, logits_out);
}