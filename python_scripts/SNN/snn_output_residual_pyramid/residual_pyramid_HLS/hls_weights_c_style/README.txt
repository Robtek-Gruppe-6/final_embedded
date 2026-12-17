Residual Pyramid SNN | HLS team handoff

Start with fpga_weights.h and reference.cpp. This is a new convolutional
architecture. Erik's MLP IP and prepare_hls_test.py cannot use it unchanged.
The reference is portable host code, with no board interface or HLS pragmas.
From this directory on a little-endian host run
  g++ -O2 -std=c++17 -ftrapv reference.cpp -o check
  ./check
Expect all 3565 signed integer logits to match. No Python or dataset needed.
For Vitis C simulation replace predict() with your DUT wrapper and add both
.bin files as testbench data. Keep the weights header on the design side.

Data contract
* test_raw_q16.bin is headerless little-endian signed int32 [713][384][6].
  Multiply sensor values in training CSV units by 65536, nearest ties to even.
  Channel order acc_x acc_y acc_z gyro_x gyro_y gyro_z. 100 Hz, stride 25.
  Short recordings use edge replication on both sides. See run_info.json.
* test_normalized_q10.npy gives signed int16 before input pooling if the PS
  handles preprocessing. Use 64-bit intermediates for raw sums and scaling.
* test_logits_fixed.bin is little-endian signed int32 [713][5], scale 2097152.
  Use first maximum for prediction. Order circle, idle, square, stroke, triangle.
  test_labels contains ground truth. test_indices maps rows to dataset windows.
  test_predictions and test_logits_float are original checkpoint outputs.
  The fixed variants are the integer reference, in the same row order.

Integer contract
* *_w.txt and *_weights.txt are identical float C initializers, likewise biases.
  *_int16.npy and fpga_weights.h use nearest-even float times 2048 for both
  weights and biases. BatchNorm already folded. No dropout. Float header is
  an alternative reference only. Use one header at a time.
* Runtime divisions round to nearest with ties away from zero. Subtract the
  rounded window mean on accelerometer channels only. Then subtract the Q16
  training mean, multiply by 1024 and divide by Q16 std. Average groups of 4.
* Cross-correlate [out][in][kernel] with stride 1 and symmetric zero padding.
  Use signed 32-bit MACs starting at bias*1024. Add projected shortcut MAC
  in blocks 1 and 2, or input*2048 in block 3. Round combined sum / 2048.
* Each block starts each channel at zero membrane and previous spike per window.
  Use signed 32-bit membrane = round(9*previous_membrane/10) + current
  - previous_spike. Emit 1024 if membrane > 1024, else 0. Average consecutive
  spike pairs after blocks 1 and 2. Shapes progress 96x6, 48x24, 24x32, 24x32.
* Average final spikes in equal time bins. Flatten level first (1,2,4),
  then channel, then bin. Classifier [5][224] starts at bias*1024.
  Return full MACs without rescaling. See reference.cpp for exact loops.

Evaluation
Scale 2048 gave highest agreement with checkpoint decisions on 685 validation
windows among unclipped candidates (681/685). Test accuracy was not used for
selection. Float 554/713, fixed 551/713, identical predictions 699/713.
precision_sweep.csv reports fractions. Weights-only includes biases with
floating-point inference. Fixed includes preprocessing and all inference.
ranges.json records observed integer extrema for validation plus test, including
absolute MAC bounds per branch. No clipping or overflow observed. These checks
do not guarantee bounds on future inputs. Define handling for out-of-range
sensor values before deployment. Vitis synthesis and board tests remain open.

To regenerate numeric files in the original repository run test_cnn_quantization.py
from python_scripts/SNN using the SNN virtual environment and original dataset.
The included copy of that script belongs alongside snn_test.py for regeneration.

Vitis HLS integration
Run `vitis_hls -f run_hls.tcl` from this directory. The script runs C simulation,
synthesis, and IP export for xc7z020clg400-1 at 10 ns. Import the generated
residual_pyramid IP from build/residual_pyramid_hls/solution1/impl/ip.

The top-level AXI interface matches the imu_cnn HLS kernel: m_axi_gmem reads
2304 32-bit words, and the AXI-Lite control interface exposes input_imu,
pred_out, and five logits_out words in that order. Input words are normalized,
detrended Q20 samples in time-major [384][6] order, matching imu_cnn's wire
format. This kernel rounds each sample to Q10 before its initial groups-of-four
average. logits_out uses the imu_cnn Q16 wire scale; prediction is selected
from the model's full-precision Q21 integer logits. The fixed-reference raw-Q16
preprocessing is exercised by the HLS testbench before it calls the IP top.

Matching ports and widths makes the IP a DFX interface candidate; confirm the
generated AXI register map and platform DFX compatibility before deployment.
