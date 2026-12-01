#include "ap_fixed.h"
#include <cmath>
#include <iostream>
#include <fstream>
#include <iomanip>
#include <string>

typedef ap_fixed<32,12,AP_RND,AP_SAT> data_t;
typedef ap_fixed<40,20,AP_RND,AP_SAT> logit_t;

constexpr int T = 384, IN_CH = 6, K1 = 5, C1 = 8;
constexpr int L1 = T - K1 + 1, POOL1_SIZE = 4, P1 = L1 / POOL1_SIZE;
constexpr int K2 = 5, C2 = 16, L2 = P1 - K2 + 1;
constexpr int POOL2_SIZE = 4, P2 = L2 / POOL2_SIZE;
constexpr int K3 = 5, C3 = 16, L3 = P2 - K3 + 1;
constexpr int POOL3_SIZE = 2, P3 = L3 / POOL3_SIZE;
constexpr int N_CLASSES = 5;
constexpr int MAX_DATASET_TEST_SAMPLES = 100;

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
static const double W3[K3][C2][C3] =
#include "../../python_scripts/weights_c_style/conv3_weights.txt"
;
static const double B3[C3] =
#include "../../python_scripts/weights_c_style/conv3_bias.txt"
;
static const double WD[C3][N_CLASSES] =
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
static const int DATASET_LABELS[DATASET_SIZE] =
#include "../../python_scripts/weights_c_style/dataset_labels.txt"
;

static bool read_next_number(std::istream &stream, double &value) {
    char ch;
    while (stream.get(ch)) {
        if ((ch >= '0' && ch <= '9') || ch == '-' || ch == '+' || ch == '.') {
            stream.unget();
            return static_cast<bool>(stream >> value);
        }
        if (ch != '{' && ch != '}' && ch != ',' &&
            ch != ' ' && ch != '\n' && ch != '\r' && ch != '\t') {
            return false;
        }
    }
    return false;
}

static int reference(const double in[T*IN_CH], double logits[N_CLASSES]) {
    double conv1[L1][C1], pool1[P1][C1];
    double conv2[L2][C2], pool2[P2][C2];
    double conv3[L3][C3], pool3[P3][C3];
    double gap[C3] = {};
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
            for (int q = 0; q < POOL1_SIZE; ++q)
                if (q == 0 || conv1[POOL1_SIZE*t+q][c] > pool1[t][c])
                    pool1[t][c] = conv1[POOL1_SIZE*t+q][c];
    for (int t = 0; t < L2; ++t)
        for (int o = 0; o < C2; ++o) {
            double sum = B2[o];
            for (int k = 0; k < K2; ++k)
                for (int i = 0; i < C1; ++i)
                    sum += pool1[t+k][i] * W2[k][i][o];
            conv2[t][o] = sum > 0 ? sum : 0;
        }
    for (int t = 0; t < P2; ++t)
        for (int c = 0; c < C2; ++c)
            for (int q = 0; q < POOL2_SIZE; ++q)
                if (q == 0 || conv2[POOL2_SIZE*t+q][c] > pool2[t][c])
                    pool2[t][c] = conv2[POOL2_SIZE*t+q][c];
    for (int t = 0; t < L3; ++t)
        for (int o = 0; o < C3; ++o) {
            double sum = B3[o];
            for (int k = 0; k < K3; ++k)
                for (int i = 0; i < C2; ++i)
                    sum += pool2[t+k][i] * W3[k][i][o];
            conv3[t][o] = sum > 0 ? sum : 0;
        }
    for (int t = 0; t < P3; ++t)
        for (int c = 0; c < C3; ++c)
            for (int q = 0; q < POOL3_SIZE; ++q)
                if (q == 0 || conv3[POOL3_SIZE*t+q][c] > pool3[t][c])
                    pool3[t][c] = conv3[POOL3_SIZE*t+q][c];
    for (int c = 0; c < C3; ++c) {
        for (int t = 0; t < P3; ++t) gap[c] += pool3[t][c];
        gap[c] /= P3;
    }
    int best = 0;
    for (int o = 0; o < N_CLASSES; ++o) {
        logits[o] = BD[o];
        for (int c = 0; c < C3; ++c) logits[o] += gap[c]*WD[c][o];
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
    std::string source_path = __FILE__;
    size_t source_dir_end = source_path.find_last_of("/\\");
    std::string dataset_path = source_dir_end == std::string::npos
        ? "../../python_scripts/weights_c_style/dataset_inputs.txt"
        : source_path.substr(0, source_dir_end + 1) +
            "../../python_scripts/weights_c_style/dataset_inputs.txt";
    std::ifstream dataset(dataset_path.c_str());
    if (!dataset) {
        std::cerr << "Could not open exported dataset inputs: "
                  << dataset_path << '\n';
        return false;
    }

    const double tolerance = 0.1;
    const int samples_to_test = DATASET_SIZE < MAX_DATASET_TEST_SAMPLES
        ? DATASET_SIZE : MAX_DATASET_TEST_SAMPLES;
    int numerical_failures = 0;
    int label_matches = 0;
    double overall_max_error = 0;
    double input[T*IN_CH];

    std::cout << "Testing " << samples_to_test << " of " << DATASET_SIZE
              << " exported windows.\n";
    for (int sample = 0; sample < samples_to_test; ++sample) {
        data_t fixed_input[T*IN_CH];
        logit_t logits[N_CLASSES];
        double ref[N_CLASSES];
        int pred = -1;

        for (int i = 0; i < T*IN_CH; ++i) {
            if (!read_next_number(dataset, input[i]) ||
                !std::isfinite(input[i])) {
                std::cerr << "\nInvalid or missing dataset input at sample "
                          << sample << ", value " << i << ".\n";
                return false;
            }
            fixed_input[i] = input[i];
        }
        imu_cnn(fixed_input, &pred, logits);

        int expected = reference(input, ref);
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
            std::cout << "\nMismatch at sample " << sample
                      << ", HLS class=" << pred
                      << ", float reference=" << expected
                      << ", CSV label=" << DATASET_LABELS[sample]
                      << ", max logit error=" << sample_max_error << '\n';
        }

        if ((sample + 1) % 10 == 0 || sample + 1 == samples_to_test) {
            std::cout << "\rProcessed " << sample + 1 << "/"
                      << samples_to_test << " windows" << std::flush;
        }
    }

    std::cout << "\nNumerical mismatches: " << numerical_failures
              << ", maximum logit error: " << overall_max_error << '\n';
    std::cout << "HLS predictions matching CSV labels: " << label_matches
              << "/" << samples_to_test
              << " tested windows (not a held-out accuracy score)\n";
    if (samples_to_test == DATASET_SIZE) {
        double extra;
        if (read_next_number(dataset, extra)) {
            std::cerr << "Exported dataset contains more values than expected.\n";
            return false;
        }
    }
    return numerical_failures == 0;
}

int main(int argc, char **argv) {
    std::cout << std::fixed << std::setprecision(6);
    double input[T*IN_CH] = {};

    // Optional real input: exactly 2304 normalized, detrended values in
    // time-major order (no CSV header).
    if (argc > 1) {
        std::ifstream file(argv[1]);
        for (int i = 0; i < T*IN_CH; ++i) {
            if (!(file >> input[i]) || !std::isfinite(input[i])) {
                std::cerr << "Expected 2304 finite normalized values.\n";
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