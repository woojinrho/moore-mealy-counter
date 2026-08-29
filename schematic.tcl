# Create project to check schematic
# NOTE: this Vivado install has no Zynq-7000 support; use an installed Artix-7 part.
# The part choice is irrelevant for -rtl elaboration / schematic viewing.
create_project -force counter_schematic ./project_schematic -part xc7a35tcpg236-1
# Add sources (headers are pulled in via `include, not read as sources)
read_verilog ./moore_counter.v
#read_verilog ./mealy_counter.v
set_property include_dirs [pwd] [current_fileset]
# RTL Analysis (Schematic)
set_property top moore_counter [current_fileset]
synth_design -rtl -rtl_skip_mlo -name rtl_1
