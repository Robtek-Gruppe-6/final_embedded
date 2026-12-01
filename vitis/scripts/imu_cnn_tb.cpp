#include "ap_fixed.h"
#include <cmath>
#include <iostream>
#include <fstream>
#include <iomanip>
#include <string>

typedef ap_fixed<32,12,AP_RND,AP_SAT> data_t;
typedef ap_fixed<40,20,AP_RND,AP_SAT> logit_t;

constexpr int T = 128, IN_CH = 6, K1 = 5, C1 = 8;
constexpr int L1 = 124, P1 = 62, K2 = 3, C2 = 16, L2 = 60;
constexpr int N_CLASSES = 5;

void imu_cnn(const data_t *input_imu, int *pred_out,
             logit_t logits_out[N_CLASSES]);

// Independent floating-point reference using the original trained weights.
static const double W1[K1][IN_CH][C1] =
#include "../../python_scripts/weights_c_style/conv1_weights.txt"
;
static const double B1[C1] =
#include "../../python_scripts/weights_c_style/conv1_bias.txt"
;
static const double W2[K2][C1][C2] =
#include "../../python_scripts/weights_c_style/conv2_weights.txt"
;
static const double B2[C2] =
#include "../../python_scripts/weights_c_style/conv2_bias.txt"
;
static const double WD[C2][N_CLASSES] =
#include "../../python_scripts/weights_c_style/classifier_weights.txt"
;
static const double BD[N_CLASSES] =
#include "../../python_scripts/weights_c_style/classifier_bias.txt"
;
static const char *CLASS_NAMES[N_CLASSES] = {
    "circle", "idle", "square", "stroke", "triangle"
};

constexpr int DATASET_SIZE =
#include "../../python_scripts/weights_c_style/dataset_size.txt"
;
static const double DATASET_INPUTS[DATASET_SIZE][T*IN_CH] =
#include "../../python_scripts/weights_c_style/dataset_inputs.txt"
;
static const int DATASET_LABELS[DATASET_SIZE] =
#include "../../python_scripts/weights_c_style/dataset_labels.txt"
;
static const char *DATASET_FILES[DATASET_SIZE] =
#include "../../python_scripts/weights_c_style/dataset_files.txt"
;

static int reference(const double in[T*IN_CH], double logits[N_CLASSES]) {
    double conv1[L1][C1], pool[P1][C1], conv2[L2][C2];
    double gap[C2] = {};
    for (int t = 0; t < L1; ++t)
        for (int o = 0; o < C1; ++o) {
            double sum = B1[o];
            for (int k = 0; k < K1; ++k)
                for (int i = 0; i < IN_CH; ++i)
                    sum += in[(t+k)*IN_CH+i] * W1[k][i][o];
            conv1[t][o] = sum > 0 ? sum : 0;
        }
    for (int t = 0; t < P1; ++t)
        for (int c = 0; c < C1; ++c)
            pool[t][c] = std::fmax(conv1[2*t][c], conv1[2*t+1][c]);
    for (int t = 0; t < L2; ++t)
        for (int o = 0; o < C2; ++o) {
            double sum = B2[o];
            for (int k = 0; k < K2; ++k)
                for (int i = 0; i < C1; ++i)
                    sum += pool[t+k][i] * W2[k][i][o];
            conv2[t][o] = sum > 0 ? sum : 0;
        }
    for (int c = 0; c < C2; ++c) {
        for (int t = 0; t < L2; ++t) gap[c] += conv2[t][c];
        gap[c] /= L2;
    }
    int best = 0;
    for (int o = 0; o < N_CLASSES; ++o) {
        logits[o] = BD[o];
        for (int c = 0; c < C2; ++c) logits[o] += gap[c]*WD[c][o];
        if (logits[o] > logits[best]) best = o;
    }
    return best;
}

static bool run_test(const double input[T*IN_CH], const char *name) {
    data_t fixed_input[T*IN_CH];
    logit_t logits[N_CLASSES];
    double ref[N_CLASSES];
    int pred = -1;
    for (int i = 0; i < T*IN_CH; ++i) fixed_input[i] = input[i];
    imu_cnn(fixed_input, &pred, logits);
    int expected = reference(input, ref);
    double max_err = 0;
    int argmax = 0;
    std::cout << "\n" << name << "\n";
    for (int c = 0; c < N_CLASSES; ++c) {
        double got = logits[c].to_double();
        double error = std::fabs(got - ref[c]);
        if (error > max_err) max_err = error;
        if (logits[c] > logits[argmax]) argmax = c;
        std::cout << CLASS_NAMES[c] << ": HLS=" << got
                  << " reference=" << ref[c] << " error=" << error << '\n';
    }
    std::cout << "HLS class=" << pred;
    if (pred >= 0 && pred < N_CLASSES) std::cout << " (" << CLASS_NAMES[pred] << ")";
    std::cout << ", reference=" << expected << " (" << CLASS_NAMES[expected]
              << "), max logit error=" << max_err << '\n';
    // Initial numerical tolerance; adjust only after validating model precision.
    const double tolerance = 0.1;
    bool passed = pred == expected && pred == argmax && max_err <= tolerance;
    std::cout << (passed ? "PASS" : "FAIL") << '\n';
    return passed;
}

static bool run_dataset() {
    const double tolerance = 0.1;
    int numerical_failures = 0;
    int label_matches = 0;
    double overall_max_error = 0;

    for (int sample = 0; sample < DATASET_SIZE; ++sample) {
        data_t fixed_input[T*IN_CH];
        logit_t logits[N_CLASSES];
        double ref[N_CLASSES];
        int pred = -1;

        for (int i = 0; i < T*IN_CH; ++i)
            fixed_input[i] = DATASET_INPUTS[sample][i];
        imu_cnn(fixed_input, &pred, logits);

        int expected = reference(DATASET_INPUTS[sample], ref);
        int argmax = 0;
        double sample_max_error = 0;
        for (int c = 0; c < N_CLASSES; ++c) {
            double error = std::fabs(logits[c].to_double() - ref[c]);
            if (error > sample_max_error) sample_max_error = error;
            if (error > overall_max_error) overall_max_error = error;
            if (logits[c] > logits[argmax]) argmax = c;
        }

        if (pred == DATASET_LABELS[sample]) ++label_matches;
        if (pred != expected || pred != argmax || sample_max_error > tolerance) {
            ++numerical_failures;
            std::cout << "\nMismatch: " << DATASET_FILES[sample]
                      << ", HLS class=" << pred
                      << ", float reference=" << expected
                      << ", CSV label=" << DATASET_LABELS[sample]
                      << ", max logit error=" << sample_max_error << '\n';
        }

        if ((sample + 1) % 10 == 0 || sample + 1 == DATASET_SIZE) {
            std::cout << "\rProcessed " << sample + 1 << "/"
                      << DATASET_SIZE << " recordings" << std::flush;
        }
    }

    std::cout << "\nNumerical mismatches: " << numerical_failures
              << ", maximum logit error: " << overall_max_error << '\n';
    std::cout << "HLS predictions matching CSV labels: " << label_matches
              << "/" << DATASET_SIZE << " (not a held-out accuracy score)\n";
    return numerical_failures == 0;
}

int main(int argc, char **argv) {
    std::cout << std::fixed << std::setprecision(6);
    double input[T*IN_CH] = {};

    // Optional real input: a text file containing exactly 768 normalized
    // whitespace-separated values, in time-major order (no CSV header).
    if (argc > 1) {
        std::ifstream file(argv[1]);
        for (int i = 0; i < T*IN_CH; ++i) {
            if (!(file >> input[i]) || !std::isfinite(input[i])) {
                std::cerr << "Expected 768 finite normalized values.\n";
                return 1;
            }
        }
        std::string extra;
        if (file >> extra) {
            std::cerr << "Unexpected extra input values.\n";
            return 1;
        }
        return run_test(input, "Real input") ? 0 : 1;
    }

    return run_dataset() ? 0 : 1;
}