#include "ap_fixed.h"

typedef ap_fixed<32,12,AP_RND,AP_SAT> data_t;
typedef ap_fixed<24,8,AP_RND,AP_SAT> weight_t;
typedef ap_fixed<48,24,AP_RND,AP_SAT> acc_t;
typedef ap_fixed<40,20,AP_RND,AP_SAT> logit_t;

constexpr int T = 128;
constexpr int IN_CH = 6;
constexpr int K1 = 5;
constexpr int C1 = 8;
constexpr int L1 = T - K1 + 1; // 124 (valid padding)
constexpr int P1 = L1 / 2;     // 62
constexpr int K2 = 3;
constexpr int C2 = 16;
constexpr int L2 = P1 - K2 + 1; // 60 (valid padding)
constexpr int N_CLASSES = 5;

// Include the brace-enclosed array initializers exported by cnn_model.py.
namespace weights {
static const weight_t CONV1_W[K1][IN_CH][C1] =
#include "../../python_scripts/weights_c_style/conv1_weights.txt"
;
static const weight_t CONV1_B[C1] =
#include "../../python_scripts/weights_c_style/conv1_bias.txt"
;
static const weight_t CONV2_W[K2][C1][C2] =
#include "../../python_scripts/weights_c_style/conv2_weights.txt"
;
static const weight_t CONV2_B[C2] =
#include "../../python_scripts/weights_c_style/conv2_bias.txt"
;
static const weight_t CLS_W[C2][N_CLASSES] =
#include "../../python_scripts/weights_c_style/classifier_weights.txt"
;
static const weight_t CLS_B[N_CLASSES] =
#include "../../python_scripts/weights_c_style/classifier_bias.txt"
;
}

static inline data_t relu_dt(acc_t x) {
#pragma HLS INLINE
    return x > 0 ? (data_t)x : (data_t)0;
}


// Conv1D (kernel 5, 8 filters) + ReLU + max pooling (size/stride 2).
static void conv1_relu_maxpool(const data_t in[T][IN_CH],
                               data_t out[P1][C1]) {
#pragma HLS INLINE off
    POOL_TIME: for (int p = 0; p < P1; ++p) {
        FILTER1: for (int oc = 0; oc < C1; ++oc) {
            data_t maxv = 0;
            POOL_PAIR: for (int q = 0; q < 2; ++q) {
                int t = 2*p + q;
                acc_t acc = weights::CONV1_B[oc];
                MAC1: for (int m = 0; m < K1*IN_CH; ++m) {
#pragma HLS PIPELINE II=1
                    int k = m / IN_CH;
                    int ic = m % IN_CH;
                    acc += in[t+k][ic] * weights::CONV1_W[k][ic][oc];
                }
                data_t v = relu_dt(acc);
                if (v > maxv) maxv = v;
            }
            out[p][oc] = maxv;
        }
    }
}

// Conv1D (kernel 3, 16 filters) + ReLU.
static void conv2_relu(const data_t in[P1][C1], data_t out[L2][C2]) {
#pragma HLS INLINE off
    TIME2: for (int t = 0; t < L2; ++t) {
        FILTER2: for (int oc = 0; oc < C2; ++oc) {
            acc_t acc = weights::CONV2_B[oc];
            MAC2: for (int m = 0; m < K2*C1; ++m) {
#pragma HLS PIPELINE II=1
                int k = m / C1;
                int ic = m % C1;
                acc += in[t+k][ic] * weights::CONV2_W[k][ic][oc];
            }
            out[t][oc] = relu_dt(acc);
        }
    }
}

// Global average pooling + dense classifier + argmax.
// Softmax and dropout are unnecessary for inference class prediction.
static int gap_dense_argmax(const data_t in[L2][C2],
                            logit_t logits_out[N_CLASSES]) {
#pragma HLS INLINE off
    data_t gap[C2];
#pragma HLS ARRAY_PARTITION variable=gap complete dim=1
    const ap_ufixed<24,1,AP_RND,AP_SAT> inv_len = 1.0 / L2;

    GAP_CHANNEL: for (int c = 0; c < C2; ++c) {
        acc_t sum = 0;
        GAP_TIME: for (int t = 0; t < L2; ++t) {
#pragma HLS PIPELINE II=1
            sum += in[t][c];
        }
        gap[c] = (data_t)(sum * inv_len);
    }

    int pred = 0;
    logit_t best = 0;
    CLASS_LOOP: for (int o = 0; o < N_CLASSES; ++o) {
        acc_t acc = weights::CLS_B[o];
        DENSE_MAC: for (int c = 0; c < C2; ++c) {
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

// Input: already resampled to 128 samples and normalized per channel.
// DDR order: ax0, ay0, az0, gx0, gy0, gz0, ax1, ...
void imu_cnn(const data_t *input_imu, int *pred_out,
             logit_t logits_out[N_CLASSES]) {
#pragma HLS INTERFACE m_axi port=input_imu offset=slave bundle=gmem depth=768
#pragma HLS INTERFACE s_axilite port=input_imu bundle=control
#pragma HLS INTERFACE s_axilite port=pred_out bundle=control
#pragma HLS INTERFACE s_axilite port=logits_out bundle=control
#pragma HLS INTERFACE s_axilite port=return bundle=control

    static data_t imu[T][IN_CH];
    static data_t pool1[P1][C1];
    static data_t conv2[L2][C2];
#pragma HLS BIND_STORAGE variable=imu type=ram_2p impl=bram
#pragma HLS BIND_STORAGE variable=pool1 type=ram_2p impl=bram
#pragma HLS BIND_STORAGE variable=conv2 type=ram_2p impl=bram

    LOAD_INPUT: for (int i = 0; i < T*IN_CH; ++i) {
#pragma HLS PIPELINE II=1
        imu[i/IN_CH][i%IN_CH] = input_imu[i];
    }

    conv1_relu_maxpool(imu, pool1);
    conv2_relu(pool1, conv2);
    *pred_out = gap_dense_argmax(conv2, logits_out);
}
