IMU SNN HLS starter, adapted to the lecture's AXI master + AXI-Lite interface.
1. Train the existing Python SNN (no retraining necessary if exports already exist).
2. In this directory run:
   python prepare_hls_test.py --export "C:/path/to/SNN/snn_output_erik/weights_c_style" --per-class 10
   Requires NumPy. Uses the existing held-out indices and float predictions.
   Generates fpga_weights.h and test_vectors.h. Do not copy the lecture weights.
3. Vitis HLS: new HLS component, top snn_mlp, part xc7z020clg400-1,
   clock 10 ns, Vivado IP flow. Design sources: snn_mlp.cpp, snn_mlp.h,
   fpga_weights.h. Testbench: snn_mlp_tb.cpp, test_vectors.h.
4. C simulation: integer reference mismatches must be 0. Float agreement and
   true-label accuracy may differ due to quantization. Test more than 10/class
   for final metrics. Run synthesis, co-sim, package as Vivado IP.
5. Input: signed int16, normalized value * 128, rounded and saturated.
   Weight integers /128. Internal membrane Q14, beta Q15, output mean Q14.
   AXI master input contiguous time-major 16-bit words. 8-bit prediction,
   five 32-bit logits via AXI-Lite. These logits are NOT lecture Q7 sums.
6. Vivado: SNN m_axi_gmem needs an addressable input memory via AXI interconnect
   (BRAM controller or DDR); S_AXI_CTRL connects to PS GP0 via interconnect.
   Use same clock/reset. Check generated address map and driver. PS loads test
   buffer, sets feature_mem base address, starts IP and polls done; read result.
   Flush cache if writing cached DDR. Do not update input until inference ends.
7. For DFX match actual CNN IP interface incl. fixed-point input encoding, AXI
   width/burst/address parameters, register map, clock/reset, output, and
   control signals using wrappers if necessary. This is a standalone starter,
   not a verified DFX RM. Use the same trained normalization on both models.
   Keep memory/preprocessing static; quiesce transactions before decoupling.
8. Initial implementation prioritizes correctness and small resource usage.
   Inspect latency before optimizing, especially FC2; unroll/partition if needed.
