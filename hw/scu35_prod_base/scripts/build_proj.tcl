#*****************************************************************************
#
# Copyright (C) 2019 - 2021 Xilinx, Inc.  All rights reserved.
# Copyright (c) 2025, Advanced Micro Devices Inc.
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in
# all copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL
# THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
# THE SOFTWARE.
#
#******************************************************************************

set my_board [get_board_parts xilinx.com:scu35:part0:* -latest_file_version]    
create_project -force vivado/data_acquisition . -part [get_property PART_NAME [get_board_parts $my_board]]
set_property board_part $my_board [current_project]
set_property  ip_repo_paths  ../ip_repo [current_project]
update_ip_catalog

foreach file [glob ../ip_repo/*.vhd] {
    add_files $file
    set_property file_type VHDL [get_files $file]
}


#set libs
set_property library cl_axi_common [get_files ../ip_repo/axi_register_fifo.vhd]
set_property library cl_common [get_files ../ip_repo/edge_detector.vhd]
set_property library cl_common [get_files ../ip_repo/register_synchroniser.vhd]

#set libs and vhdl 2008

set_property file_type {VHDL 2008} [get_files ../ip_repo/axi_protocol_pkg.vhd]
set_property file_type {VHDL 2008} [get_files ../ip_repo/axi_protocol_fsm.vhd]
set_property file_type {VHDL 2008} [get_files ../ip_repo/axi_protocol.vhd]
set_property library ip_axi_protocol [get_files ../ip_repo/axi_protocol_pkg.vhd]
set_property library ip_axi_protocol [get_files ../ip_repo/axi_protocol_fsm.vhd]
set_property library ip_axi_protocol [get_files ../ip_repo/axi_protocol.vhd]

source scripts/pl_design.tcl


set bdwrapper [make_wrapper -files [get_files data_acquisition.bd] -top]
add_files -norecurse $bdwrapper
set_property top data_acquisition_wrapper [current_fileset]
update_compile_order -fileset sources_1

add_files -fileset constrs_1 -norecurse xdc/io.xdc

validate_bd_design
save_bd_design
