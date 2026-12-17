#include <stdint.h>
#include <fstream>
#include <iostream>
#include <string>
#include "hls_weights_c_style/fpga_weights.h"

void residual_pyramid(const int32_t *input_imu,
                      int *pred_out,
                      int32_t logits_out[NUM_CLASSES]);

static bool read_i32_le(std::ifstream &stream, int32_t &value) {
    uint8_t bytes[4];
    if (!stream.read(reinterpret_cast<char *>(bytes), sizeof(bytes))) {
        return false;
    }
    const uint32_t bits = (uint32_t)bytes[0]
                        | ((uint32_t)bytes[1] << 8)
                        | ((uint32_t)bytes[2] << 16)
                        | ((uint32_t)bytes[3] << 24);
    const int64_t signed_value = bits <= INT32_MAX
        ? (int64_t)bits : (int64_t)bits - 0x100000000LL;
    value = (int32_t)signed_value;
    return true;
}

static int32_t rounded_away(int64_t value, int divisor) {
    return value < 0
        ? (int32_t)-((-value + divisor / 2) / divisor)
        : (int32_t)((value + divisor / 2) / divisor);
}

static int32_t q21_to_q16_ap_rnd(int32_t value) {
    const int64_t shifted = (int64_t)value + 16;
    return shifted >= 0
        ? (int32_t)(shifted / 32)
        : (int32_t)-((-shifted + 31) / 32);
}

int main() {
    std::string source_path = __FILE__;
    const size_t separator = source_path.find_last_of("/\\");
    const std::string data_dir = (separator == std::string::npos
        ? std::string(".")
        : source_path.substr(0, separator)) + "/hls_weights_c_style/";
    std::ifstream raw_file(data_dir + "test_raw_q16.bin", std::ios::binary);
    std::ifstream expected_file(data_dir + "test_logits_fixed.bin", std::ios::binary);
    if (!raw_file || !expected_file) {
        std::cerr << "Could not open test vectors under " << data_dir << '\n';
        return 2;
    }

    static int32_t input_q20[T_STEPS * N_FEATURES];
    int failures = 0;
    for (int sample = 0; sample < 713; ++sample) {
        int32_t raw[T_STEPS][N_FEATURES];
        int32_t expected_q21[NUM_CLASSES];

        for (int t = 0; t < T_STEPS; ++t) {
            for (int channel = 0; channel < N_FEATURES; ++channel) {
                if (!read_i32_le(raw_file, raw[t][channel])) {
                    std::cerr << "Missing raw test input at sample " << sample << '\n';
                    return 3;
                }
            }
        }
        for (int output = 0; output < NUM_CLASSES; ++output) {
            if (!read_i32_le(expected_file, expected_q21[output])) {
                std::cerr << "Missing expected logit at sample " << sample << '\n';
                return 3;
            }
        }

        for (int channel = 0; channel < N_FEATURES; ++channel) {
            int64_t sum = 0;
            for (int t = 0; t < T_STEPS; ++t) {
                sum += raw[t][channel];
            }
            const int32_t offset = detrend_channel[channel]
                ? rounded_away(sum, T_STEPS) : 0;
            for (int t = 0; t < T_STEPS; ++t) {
                const int32_t normalized_q10 = rounded_away(
                    ((int64_t)raw[t][channel] - offset
                     - normalization_mean_q[channel]) * ACTIVATION_SCALE,
                    normalization_std_q[channel]);
                input_q20[t * N_FEATURES + channel] = normalized_q10 * 1024;
            }
        }

        int prediction = -1;
        int32_t logits_q16[NUM_CLASSES];
        residual_pyramid(input_q20, &prediction, logits_q16);

        int expected_prediction = 0;
        for (int output = 1; output < NUM_CLASSES; ++output) {
            if (expected_q21[output] > expected_q21[expected_prediction]) {
                expected_prediction = output;
            }
        }
        bool passed = prediction == expected_prediction;
        for (int output = 0; output < NUM_CLASSES; ++output) {
            passed = passed && logits_q16[output]
                == q21_to_q16_ap_rnd(expected_q21[output]);
        }
        if (!passed) {
            ++failures;
            std::cerr << "Mismatch at sample " << sample
                      << ": prediction " << prediction
                      << ", expected " << expected_prediction << '\n';
        }
    }

    if (failures != 0) {
        std::cerr << failures << " of 713 windows failed\n";
        return 1;
    }
    std::cout << "PASS: all 713 windows match the integer reference\n";
    return 0;
}
