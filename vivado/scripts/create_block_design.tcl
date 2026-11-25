
# ==================================================
# PYNQ-Z2 Block Design Creation
# ==================================================

# Find repository root
set repo_root [file normalize [file join [file dirname [info script]] ../..]]

# Define directories
set vivado_dir [file join $repo_root vivado]
set bd_dir [file join $vivado_dir block_design]

# Create directory if it doesn't exist
file mkdir $bd_dir

# Board definition
set board_name "tul.com.tw:pynq-z2:part0:1.0"

# Block design file
set bd_file [file join $bd_dir system system.bd]

# Check if block design already exists
if {[file exists $bd_file]} {

    puts "Adding existing block design to project..."

    add_files -fileset sources_1 -norecurse $bd_file
    open_bd_design $bd_file

} else {

    puts "Creating new block design..."

    # Create block design
    create_bd_design -dir $bd_dir system

    # Add Zynq Processing System
    create_bd_cell -type ip \
        -vlnv xilinx.com:ip:processing_system7:5.5 \
        processing_system7_0

    # Check whether PYNQ-Z2 board files are installed
    set board_parts [get_board_parts -quiet $board_name]

    if {[llength $board_parts] > 0} {

        puts "PYNQ-Z2 board definition found."

        set_property board_part $board_name [current_project]

        # Apply PYNQ-Z2 board preset
        apply_bd_automation \
            -rule xilinx.com:bd_rule:processing_system7 \
            -config [list make_external "FIXED_IO, DDR" apply_board_preset "1"] \
            [get_bd_cells processing_system7_0]

    } else {

        puts "WARNING: PYNQ-Z2 board definition not found."
        puts "Install Digilent board files before continuing."
    }
}

# Validate design
validate_bd_design

# Save block design
save_bd_design

puts "=========================================="
puts "Block design ready!"
puts "Location: $bd_file"
puts "=========================================="
