#include <iostream>
#include <fstream>
#include <iterator>
#include <string>
#include <vector>
#include <cmath>
#include <sstream>

#include "ap_int.h"
#include "fpga_weights.h"

typedef ap_int<16> data_t;
typedef ap_int<32> acc_t;

#ifndef SNN_EXPORT_DIR
#define SNN_EXPORT_DIR "/home/zenith/Documents/University/7.Semester/EMS/Exercises/Final/final_embedded/final_embedded/python_scripts/SNN/snn_output_erik_magnus_4/weights_c_style"
#endif

void snn_mlp(
    volatile data_t *feature_mem,
    int valid_steps,
    volatile ap_uint<8> *prediction,
    volatile acc_t logits_out[NUM_CLASSES]
);

static bool read_integer_list(
    const std::string &path,
    std::vector<int> &values
) {
    std::ifstream file(path.c_str());
    if (!file) {
        std::cerr << "Could not open " << path << std::endl;
        return false;
    }

    std::string contents(
        (std::istreambuf_iterator<char>(file)),
        std::istreambuf_iterator<char>()
    );
    for (char &character : contents) {
        if (character == '{' || character == '}' || character == ',') {
            character = ' ';
        }
    }

    std::istringstream parser(contents);
    int value;
    while (parser >> value) {
        values.push_back(value);
    }
    if (!parser.eof()) {
        std::cerr << "Invalid integer list in " << path << std::endl;
        return false;
    }
    return true;
}

static bool parse_input_row(
    const std::string &line,
    std::vector<double> &values
) {
    std::string contents = line;
    for (char &character : contents) {
        if (character == '{' || character == '}' || character == ',') {
            character = ' ';
        }
    }

    std::istringstream parser(contents);
    double value;
    while (parser >> value) {
        if (!std::isfinite(value)) {
            return false;
        }
        values.push_back(value);
    }
    return parser.eof();
}

static const char* class_name(int label)
{
    static const char *names[NUM_CLASSES] = {
        "circle", "idle", "square", "stroke", "triangle"
    };
    return label >= 0 && label < NUM_CLASSES ? names[label] : "Unknown";
}

int main()
{
    static_assert(INPUT_SIZE == T_STEPS * N_FEATURES,
                  "Export input size does not match the HLS model.");
    const std::string export_dir = SNN_EXPORT_DIR;
    std::vector<int> labels;
    std::vector<int> test_indices;
    if (!read_integer_list(export_dir + "/dataset_labels.txt", labels) ||
        !read_integer_list(export_dir + "/test_indices.txt", test_indices)) {
        return 1;
    }
    if (labels.empty() || test_indices.empty()) {
        std::cerr << "The exported labels or test indices are empty." << std::endl;
        return 1;
    }

    std::vector<bool> is_test(labels.size(), false);
    for (int index : test_indices) {
        if (index < 0 || static_cast<size_t>(index) >= labels.size() ||
            is_test[index]) {
            std::cerr << "Invalid or duplicate test index: " << index << std::endl;
            return 1;
        }
        is_test[index] = true;
    }

    std::ifstream input_file((export_dir + "/dataset_inputs.txt").c_str());
    if (!input_file) {
        std::cerr << "Could not open "
                  << export_dir << "/dataset_inputs.txt" << std::endl;
        return 1;
    }

    int total = 0;
    int correct = 0;
    int confusion[NUM_CLASSES][NUM_CLASSES] = {0};
    size_t dataset_index = 0;
    std::string line;
    while (std::getline(input_file, line)) {
        std::vector<double> values;
        if (!parse_input_row(line, values)) {
            std::cerr << "Invalid numeric input at dataset row "
                      << dataset_index << std::endl;
            return 1;
        }
        if (values.empty()) continue;
        if (values.size() != INPUT_SIZE || dataset_index >= labels.size()) {
            std::cerr << "Unexpected input row size/index at dataset row "
                      << dataset_index << ": " << values.size()
                      << " values; expected " << INPUT_SIZE << std::endl;
            return 1;
        }

        if (is_test[dataset_index]) {
            const int true_label = labels[dataset_index];
            if (true_label < 0 || true_label >= NUM_CLASSES) {
                std::cerr << "Invalid class label at dataset row "
                          << dataset_index << std::endl;
                return 1;
            }

            data_t feature_mem[INPUT_SIZE];
            for (int i = 0; i < INPUT_SIZE; ++i) {
                double quantized = std::nearbyint(values[i] * WEIGHT_SCALE);
                if (!std::isfinite(quantized)) {
                    std::cerr << "Non-finite quantized input at dataset row "
                              << dataset_index << std::endl;
                    return 1;
                }
                if (quantized < -32768) quantized = -32768;
                if (quantized > 32767) quantized = 32767;
                feature_mem[i] = static_cast<data_t>(quantized);
            }

            ap_uint<8> prediction = 0;
            acc_t logits_out[NUM_CLASSES];
            snn_mlp(feature_mem, T_STEPS, &prediction, logits_out);

            const int pred = static_cast<int>(prediction);
            ++total;
            correct += pred == true_label;
            if (pred >= 0 && pred < NUM_CLASSES) {
                ++confusion[true_label][pred];
            }

            std::cout << "[" << total << "] row=" << dataset_index
                      << " true=" << class_name(true_label)
                      << " pred=" << class_name(pred)
                      << " logits=[";
            for (int k = 0; k < NUM_CLASSES; ++k) {
                std::cout << static_cast<int>(logits_out[k]);
                if (k != NUM_CLASSES - 1) std::cout << ", ";
            }
            std::cout << "]" << std::endl;
        }

        ++dataset_index;
    }

    if (dataset_index != labels.size() ||
        static_cast<size_t>(total) != test_indices.size()) {
        std::cerr << "Export row counts do not match labels/test indices: "
                  << dataset_index << " inputs, " << labels.size()
                  << " labels, " << total << " selected test rows, "
                  << test_indices.size() << " test indices." << std::endl;
        return 1;
    }

    std::cout << "\n====================================" << std::endl;
    std::cout << "Total tested: " << total << std::endl;
    std::cout << "Correct: " << correct << std::endl;

    if (total > 0) {
        float acc = 100.0f * correct / total;
        std::cout << "Accuracy: " << acc << "%" << std::endl;
    }

    std::cout << "\nConfusion Matrix" << std::endl;
    std::cout << "(rows=true, cols=pred)" << std::endl;

    for (int i = 0; i < NUM_CLASSES; i++) {
        for (int j = 0; j < NUM_CLASSES; j++) {
            std::cout << confusion[i][j] << " ";
        }
        std::cout << std::endl;
    }

    return 0;
}