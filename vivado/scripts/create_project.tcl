
# ==================================================
# PYNQ-Z2 FPGA Project
# Project creation script
# ==================================================

# Get repository root directory
set repo_root [file normalize [file join [file dirname [info script]] ../..]]

# Define directories
set vivado_dir [file join $repo_root vivado]
set src_dir [file join $vivado_dir src]
set hdl_dir [file join $src_dir hdl]
set ip_dir [file join $src_dir ip]
set constraints_dir [file join $vivado_dir constraints]
set build_dir [file join $vivado_dir build]

# FPGA configuration
set project_name "Final_prj"
set fpga_part "xc7z020clg400-1"

# Create build directory
file mkdir $build_dir

# Create Vivado project
create_project $project_name $build_dir -part $fpga_part -force

# Add VHDL files
set vhdl_files [glob -nocomplain $hdl_dir/*.vhd]
if {[llength $vhdl_files] > 0} {
    add_files -norecurse $vhdl_files
}

set vhdl_files2 [glob -nocomplain $hdl_dir/*.vhdl]
if {[llength $vhdl_files2] > 0} {
    add_files -norecurse $vhdl_files2
}

# Add Verilog files
set verilog_files [glob -nocomplain $hdl_dir/*.v]
if {[llength $verilog_files] > 0} {
    add_files -norecurse $verilog_files
}

# Add SystemVerilog files
set sv_files [glob -nocomplain $hdl_dir/*.sv]
if {[llength $sv_files] > 0} {
    add_files -norecurse $sv_files
}

# Add IP configuration files
set ip_files [glob -nocomplain $ip_dir/*.xci]
if {[llength $ip_files] > 0} {
    add_files -norecurse $ip_files
}

# Add constraint files
set xdc_files [glob -nocomplain $constraints_dir/*.xdc]
if {[llength $xdc_files] > 0} {
    add_files -fileset constrs_1 -norecurse $xdc_files
}

# Create Zynq block design
source [file join $vivado_dir scripts create_block_design.tcl]

# Update compile order
update_compile_order -fileset sources_1

puts "=========================================="
puts "Vivado project created successfully!"
puts "Project: $project_name"
puts "FPGA: $fpga_part"
puts "=========================================="
