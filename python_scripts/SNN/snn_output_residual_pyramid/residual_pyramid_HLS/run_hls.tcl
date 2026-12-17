set script_dir [file dirname [file normalize [info script]]]
set project_dir [file join $script_dir build residual_pyramid_hls]

open_project -reset $project_dir
set_top residual_pyramid

add_files [file join $script_dir residual_pyramid_hls.cpp] \
    -cflags "-I[file join $script_dir hls_weights_c_style]"
add_files -tb [file join $script_dir residual_pyramid_hls_tb.cpp] \
    -cflags "-I[file join $script_dir hls_weights_c_style]"

open_solution -reset solution1 -flow_target vivado
set_part xc7z020clg400-1
create_clock -period 10 -name default

csim_design
csynth_design
export_design -format ip_catalog -rtl verilog

puts "Residual pyramid IP exported to: $project_dir/solution1/impl/ip"
