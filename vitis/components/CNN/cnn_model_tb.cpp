#include "ap_fixed.h"
#include <cmath>
#include <iostream>
#include <fstream>
#include <iomanip>
#include <string>

// MUST match the typedefs and constants at the top of imu_cnn.cpp.
typedef ap_fixed<32,12,AP_RND,AP_SAT> data_t;
typedef ap_fixed<32,16,AP_RND,AP_SAT> logit_t;

constexpr int T = 384, IN_CH = 6, K1 = 5, C1 = 8;
constexpr int L1 = T - K1 + 1, POOL1_SIZE = 4, P1 = L1 / POOL1_SIZE;
constexpr int K2 = 5, C2 = 16, L2 = P1 - K2 + 1;
constexpr int POOL2_SIZE = 4, P2 = L2 / POOL2_SIZE;
constexpr int K3 = 5, C3 = 16, L3 = P2 - K3 + 1;
constexpr int POOL3_SIZE = 2, P3 = L3 / POOL3_SIZE;
constexpr int N_CLASSES = 5;

void imu_cnn(const data_t *input_imu, int *pred_out,
             logit_t logits_out[N_CLASSES]);

// Tolerances
constexpr double HLS_TOL   = 0.1;    // fixed-point HLS vs float reference (initial value)
constexpr double KERAS_TOL = 1e-3;   // float reference vs real Keras model (checks export/folding)
constexpr int MAX_TEST_SAMPLES = 1000;  // maximum number of windows to run

// Independent floating-point reference using the exported (BN-folded) weights.
static const double W1[K1][IN_CH][C1] =
#include "../../python_scripts/CNN/weights_c_style/conv1_weights.txt"
;
static const double B1[C1] =
#include "../../python_scripts/CNN/weights_c_style/conv1_bias.txt"
;
static const double W2[K2][C1][C2] =
#include "../../python_scripts/CNN/weights_c_style/conv2_weights.txt"
;
static const double B2[C2] =
#include "../../python_scripts/CNN/weights_c_style/conv2_bias.txt"
;
static const double W3[K3][C2][C3] =
#include "../../python_scripts/CNN/weights_c_style/conv3_weights.txt"
;
static const double B3[C3] =
#include "../../python_scripts/CNN/weights_c_style/conv3_bias.txt"
;
static const double WD[C3][N_CLASSES] =
#include "../../python_scripts/CNN/weights_c_style/classifier_weights.txt"
;
static const double BD[N_CLASSES] =
#include "../../python_scripts/CNN/weights_c_style/classifier_bias.txt"
;
static const char *CLASS_NAMES[N_CLASSES] = {
    "circle", "idle", "square", "stroke", "triangle"
};

// The exported subset (a few windows per class, see the Python export snippet).
constexpr int DATASET_SIZE =
#include "../../python_scripts/CNN/weights_c_style/dataset_size.txt"
;
static const int DATASET_LABELS[DATASET_SIZE] =
#include "../../python_scripts/CNN/weights_c_style/dataset_labels.txt"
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
    static double conv1[L1][C1], pool1[P1][C1];
    static double conv2[L2][C2], pool2[P2][C2];
    static double conv3[L3][C3], pool3[P3][C3];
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

static bool run_single(const double input[T*IN_CH], const char *name) {
    static data_t fixed_input[T*IN_CH];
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
    bool passed = pred == expected && pred == argmax && max_err <= HLS_TOL;
    std::cout << (passed ? "PASS" : "FAIL") << '\n';
    return passed;
}

// Runs the small exported subset (DATASET_SIZE windows, balanced over classes).
static bool run_dataset() {
    std::string source_path = __FILE__;
    size_t dir_end = source_path.find_last_of("/\\");
    std::string dir = dir_end == std::string::npos
        ? "" : source_path.substr(0, dir_end + 1);
    std::string base = dir + "../../python_scripts/CNN/weights_c_style/";

    std::ifstream dataset((base + "dataset_inputs.txt").c_str());
    if (!dataset) {
        std::cerr << "Could not open " << base << "dataset_inputs.txt\n";
        return false;
    }
    std::ifstream keras((base + "dataset_keras_logits.txt").c_str());
    const bool have_keras = static_cast<bool>(keras);
    if (!have_keras)
        std::cout << "NOTE: dataset_keras_logits.txt not found, skipping Keras comparison.\n";

    // At most MAX_TEST_SAMPLES windows are run. If the export is larger, the tested
    // windows are evenly spaced over the whole file (so all classes are covered).
    const long samples_to_test = DATASET_SIZE < MAX_TEST_SAMPLES
        ? DATASET_SIZE : MAX_TEST_SAMPLES;
    std::cout << "Testing " << samples_to_test << " of " << DATASET_SIZE
              << " exported windows.\n";

    int hls_failures = 0, keras_failures = 0;
    int class_total[N_CLASSES] = {}, class_correct[N_CLASSES] = {};
    double max_hls_err = 0, max_keras_err = 0;
    static double input[T*IN_CH];
    static data_t fixed_input[T*IN_CH];

    for (int sample = 0; sample < DATASET_SIZE; ++sample) {
        logit_t logits[N_CLASSES];
        double ref[N_CLASSES];
        int pred = -1;

        // Window is tested when the running quota ticks over (exactly samples_to_test hits).
        const bool selected =
            ((long)(sample + 1) * samples_to_test) / DATASET_SIZE >
            ((long)sample * samples_to_test) / DATASET_SIZE;

        for (int i = 0; i < T*IN_CH; ++i) {
            if (!read_next_number(dataset, input[i]) || !std::isfinite(input[i])) {
                std::cerr << "\nInvalid or missing input at sample " << sample
                          << ", value " << i << ".\n";
                return false;
            }
            fixed_input[i] = input[i];
        }
        if (!selected) {
            // Keep the Keras logits file in step with the inputs.
            if (have_keras) {
                double skip;
                for (int c = 0; c < N_CLASSES; ++c) read_next_number(keras, skip);
            }
            continue;
        }
        imu_cnn(fixed_input, &pred, logits);
        int expected = reference(input, ref);

        int argmax = 0;
        double hls_err = 0;
        for (int c = 0; c < N_CLASSES; ++c) {
            double e = std::fabs(logits[c].to_double() - ref[c]);
            if (e > hls_err) hls_err = e;
            if (logits[c] > logits[argmax]) argmax = c;
        }
        if (hls_err > max_hls_err) max_hls_err = hls_err;

        bool hls_bad = pred != expected || pred != argmax || hls_err > HLS_TOL;
        if (hls_bad) {
            ++hls_failures;
            std::cout << "HLS mismatch: sample " << sample
                      << " HLS=" << pred << " float_ref=" << expected
                      << " label=" << DATASET_LABELS[sample]
                      << " max logit err=" << hls_err << '\n';
        }

        if (have_keras) {
            double k_err = 0;
            for (int c = 0; c < N_CLASSES; ++c) {
                double kv;
                if (!read_next_number(keras, kv)) {
                    std::cerr << "Keras logits file too short.\n";
                    return false;
                }
                double e = std::fabs(kv - ref[c]);
                if (e > k_err) k_err = e;
            }
            if (k_err > max_keras_err) max_keras_err = k_err;
            if (k_err > KERAS_TOL) {
                ++keras_failures;
                std::cout << "Keras mismatch: sample " << sample
                          << " max err vs float ref=" << k_err << '\n';
            }
        }

        int label = DATASET_LABELS[sample];
        ++class_total[label];
        if (pred == label) ++class_correct[label];
    }

    std::cout << "\nPer class (HLS prediction == label):\n";
    for (int c = 0; c < N_CLASSES; ++c)
        std::cout << "  " << CLASS_NAMES[c] << ": "
                  << class_correct[c] << "/" << class_total[c] << '\n';
    std::cout << "HLS vs float reference: " << hls_failures
              << " failures, max logit error " << max_hls_err << '\n';
    if (have_keras)
        std::cout << "Float reference vs Keras: " << keras_failures
                  << " failures, max logit error " << max_keras_err << '\n';
    std::cout << "(Labels are training-set windows: this is a consistency check, not accuracy.)\n";

    return hls_failures == 0 && keras_failures == 0;
}

int main(int argc, char **argv) {
    std::cout << std::fixed << std::setprecision(6);

    // Optional single real input: exactly 2304 normalized, detrended values in
    // time-major order (no header).
    if (argc > 1) {
        static double input[T*IN_CH];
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
        return run_single(input, "Real input") ? 0 : 1;
    }

    bool ok = run_dataset();
    std::cout << (ok ? "\nTEST PASSED\n" : "\nTEST FAILED\n");
    return ok ? 0 : 1;
}