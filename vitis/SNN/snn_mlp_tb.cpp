#include <iostream>
#include <fstream>
#include <string>
#include <vector>
#include <algorithm>
#include <cmath>
#include <exception>
#include <sstream>
#include <dirent.h>
#include <sys/stat.h>

#include "ap_int.h"
#include "fpga_weights.h"

typedef ap_int<16> data_t;
typedef ap_int<32> acc_t;

void snn_mlp(
    volatile data_t *feature_mem,
    int valid_steps,
    volatile ap_uint<8> *prediction,
    volatile acc_t logits_out[NUM_CLASSES]
);

static int label_from_folder(const std::string &name)
{
    if (name == "square") return 0;
    if (name == "circle") return 1;
    if (name == "stroke") return 2;
    if (name == "triangle") return 3;
    if (name == "idle") return 4;
    return -1;
}

static const char* class_name(int label)
{
    if (label == 0) return "square";
    if (label == 1) return "circle";
    if (label == 2) return "stroke";
    if (label == 3) return "triangle";
    if (label == 4) return "idle";
    return "Unknown";
}

static bool is_directory(const std::string &path)
{
    struct stat st;
    if (stat(path.c_str(), &st) != 0) return false;
    return S_ISDIR(st.st_mode);
}

static bool has_txt_extension(const std::string &name)
{
    if (name.size() < 4) return false;
    return name.substr(name.size() - 4) == ".txt";
}

static bool load_txt_to_bram_array(
    const std::string &txt_path,
    data_t feature_mem[T_STEPS * N_FEATURES],
    int &valid_steps
) {
    std::ifstream file(txt_path.c_str());

    if (!file.is_open()) {
        std::cerr << "Could not open file: " << txt_path << std::endl;
        return false;
    }

    static const char *field_names[N_FEATURES] = {
        "AX", "AY", "AZ", "GX", "GY", "GZ"
    };

    for (int i = 0; i < T_STEPS * N_FEATURES; i++) {
        feature_mem[i] = 0;
    }

    std::string line;
    valid_steps = 0;
    while (std::getline(file, line)) {
        const std::string::size_type first = line.find_first_not_of(" \t\r\n");
        if (first == std::string::npos || line[first] == '#') continue;
        if (valid_steps >= T_STEPS) {
            std::cerr << "Too many IMU rows in " << txt_path
                      << " (maximum " << T_STEPS << ")" << std::endl;
            return false;
        }

        std::istringstream row_stream(line);
        std::string token;
        bool seen[N_FEATURES] = {false};
        float values[N_FEATURES] = {0.0f};
        int field_count = 0;

        while (row_stream >> token) {
            const std::string::size_type separator = token.find('=');
            if (separator == std::string::npos) {
                std::cerr << "Expected labeled IMU fields in " << txt_path
                          << " at row " << valid_steps + 1 << std::endl;
                return false;
            }

            const std::string field = token.substr(0, separator);
            int field_index = -1;
            for (int i = 0; i < N_FEATURES; i++) {
                if (field == field_names[i]) {
                    field_index = i;
                    break;
                }
            }
            if (field_index < 0 || seen[field_index]) {
                std::cerr << "Unknown or duplicate field '" << field
                          << "' in " << txt_path
                          << " at row " << valid_steps + 1 << std::endl;
                return false;
            }

            const std::string value_text = token.substr(separator + 1);
            try {
                std::size_t parsed = 0;
                values[field_index] = std::stof(value_text, &parsed);
                if (parsed != value_text.size() ||
                    !std::isfinite(values[field_index])) {
                    std::cerr << "Invalid value '" << value_text << "' in "
                              << txt_path << " at row " << valid_steps + 1
                              << std::endl;
                    return false;
                }
            } catch (const std::exception &) {
                std::cerr << "Invalid value '" << value_text << "' in "
                          << txt_path << " at row " << valid_steps + 1
                          << std::endl;
                return false;
            }

            seen[field_index] = true;
            field_count++;
        }

        if (field_count != N_FEATURES) {
            std::cerr << "Expected " << N_FEATURES << " IMU fields in "
                      << txt_path << " at row " << valid_steps + 1
                      << ", got " << field_count << std::endl;
            return false;
        }

        for (int i = 0; i < N_FEATURES; i++) {
            const float divisor = i < 3
                ? ACCELERATION_SCALE_M_S2
                : GYRO_SCALE_DEG_S;
            const long quantized = std::lround(
                (values[i] / divisor) * WEIGHT_SCALE
            );
            feature_mem[valid_steps * N_FEATURES + i] = (data_t)quantized;
        }

        valid_steps++;
    }

    if (valid_steps < 3) {
        std::cerr << "Expected at least 3 IMU rows in " << txt_path
                  << ", got " << valid_steps << std::endl;
        return false;
    }

    return true;
}

static std::vector<std::string> list_subfolders(const std::string &root)
{
    std::vector<std::string> folders;

    DIR *dir = opendir(root.c_str());
    if (!dir) {
        std::cerr << "Could not open root folder: " << root << std::endl;
        return folders;
    }

    struct dirent *entry;

    while ((entry = readdir(dir)) != NULL) {
        std::string name = entry->d_name;

        if (name == "." || name == "..") continue;

        std::string full_path = root + "/" + name;

        if (is_directory(full_path)) {
            folders.push_back(name);
        }
    }

    closedir(dir);

    std::sort(folders.begin(), folders.end());
    return folders;
}

static std::vector<std::string> list_txt_files(const std::string &folder_path)
{
    std::vector<std::string> files;

    DIR *dir = opendir(folder_path.c_str());
    if (!dir) {
        std::cerr << "Could not open folder: " << folder_path << std::endl;
        return files;
    }

    struct dirent *entry;

    while ((entry = readdir(dir)) != NULL) {
        std::string name = entry->d_name;

        if (name == "." || name == "..") continue;
        if (!has_txt_extension(name)) continue;

        std::string full_path = folder_path + "/" + name;
        files.push_back(full_path);
    }

    closedir(dir);

    std::sort(files.begin(), files.end());
    return files;
}

int main()
{
    const int N = 1000;

    const std::string root =
        "/home/zenith/Documents/University/7.Semester/EMS/Exercises/Final/synthetic_test";

    int total = 0;
    int correct = 0;

    int confusion[NUM_CLASSES][NUM_CLASSES] = {0};

    std::vector<std::string> folders = list_subfolders(root);

    for (size_t fi = 0; fi < folders.size(); fi++) {
        std::string folder_name = folders[fi];
        std::string folder_path = root + "/" + folder_name;

        int true_label = label_from_folder(folder_name);

        if (true_label < 0) {
            std::cout << "Skipping unknown folder: "
                      << folder_name << std::endl;
            continue;
        }

        std::vector<std::string> txt_files =
            list_txt_files(folder_path);

        int files_to_use =
            std::min((int)txt_files.size(), N);

        std::cout << "\nClass: " << folder_name
                  << " | using " << files_to_use
                  << " files" << std::endl;

        for (int i = 0; i < files_to_use; i++) {
            std::string txt_path = txt_files[i];

            data_t feature_mem[T_STEPS * N_FEATURES];
            int valid_steps = 0;

            ap_uint<8> prediction = 0;
            acc_t logits_out[NUM_CLASSES];

            bool ok = load_txt_to_bram_array(
                txt_path,
                feature_mem,
                valid_steps
            );

            if (!ok) continue;


            snn_mlp(
                feature_mem,
                valid_steps,
                &prediction,
                logits_out
            );

            int pred = (int)prediction;

            total++;

            if (pred == true_label) {
                correct++;
            }

            if (pred >= 0 && pred < NUM_CLASSES) {
                confusion[true_label][pred]++;
            }

            std::cout << "[" << total << "] "
                      << txt_path
                      << " | true=" << class_name(true_label)
                      << " | pred=" << class_name(pred)
                      << " | logits=[";

            for (int k = 0; k < NUM_CLASSES; k++) {
                std::cout << (int)logits_out[k];

                if (k != NUM_CLASSES - 1)
                    std::cout << ", ";
            }

            std::cout << "]"
                      << std::endl;

        }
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