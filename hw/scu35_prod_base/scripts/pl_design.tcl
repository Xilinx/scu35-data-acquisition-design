################################################################
# This is a generated script based on design: data_acquisition
#
# Though there are limitations about the generated script,
# the main purpose of this utility is to make learning
# IP Integrator Tcl commands easier.
################################################################
#
# Copyright (c) 2025-2026, Advanced Micro Devices Inc.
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


namespace eval _tcl {
proc get_script_folder {} {
   set script_path [file normalize [info script]]
   set script_folder [file dirname $script_path]
   return $script_folder
}
}
variable script_folder
set script_folder [_tcl::get_script_folder]

################################################################
# Check if script is running in correct Vivado version.
################################################################
set scripts_vivado_version 2025.1
set current_vivado_version [version -short]

if { [string first $scripts_vivado_version $current_vivado_version] == -1 } {
   puts ""
   if { [string compare $scripts_vivado_version $current_vivado_version] > 0 } {
      catch {common::send_gid_msg -ssname BD::TCL -id 2042 -severity "ERROR" " This script was generated using Vivado <$scripts_vivado_version> and is being run in <$current_vivado_version> of Vivado. Sourcing the script failed since it was created with a future version of Vivado."}

   } else {
     catch {common::send_gid_msg -ssname BD::TCL -id 2041 -severity "ERROR" "This script was generated using Vivado <$scripts_vivado_version> and is being run in <$current_vivado_version> of Vivado. Please run the script in Vivado <$scripts_vivado_version> then open the design in Vivado <$current_vivado_version>. Upgrade the design by running \"Tools => Report => Report IP Status...\", then run write_bd_tcl to create an updated script."}

   }

   return 1
}

################################################################
# START
################################################################

# To test this script, run the following commands from Vivado Tcl console:
# source data_acquisition_script.tcl


# The design that will be created by this Tcl script contains the following 
# module references:
# SPI_AXI

# Please add the sources of those modules before sourcing this Tcl script.

# If there is no project opened, this script will create a
# project, but make sure you do not have an existing project
# <./myproj/project_1.xpr> in the current working folder.

set list_projs [get_projects -quiet]
if { $list_projs eq "" } {
   create_project project_1 myproj -part xcsu35p-sbvb625-2-e
   set_property BOARD_PART xilinx.com:scu35:part0:1.0 [current_project]
}


# CHANGE DESIGN NAME HERE
variable design_name
set design_name data_acquisition

# If you do not already have an existing IP Integrator design open,
# you can create a design using the following command:
#    create_bd_design $design_name

# Creating design if needed
set errMsg ""
set nRet 0

set cur_design [current_bd_design -quiet]
set list_cells [get_bd_cells -quiet]

if { ${design_name} eq "" } {
   # USE CASES:
   #    1) Design_name not set

   set errMsg "Please set the variable <design_name> to a non-empty value."
   set nRet 1

} elseif { ${cur_design} ne "" && ${list_cells} eq "" } {
   # USE CASES:
   #    2): Current design opened AND is empty AND names same.
   #    3): Current design opened AND is empty AND names diff; design_name NOT in project.
   #    4): Current design opened AND is empty AND names diff; design_name exists in project.

   if { $cur_design ne $design_name } {
      common::send_gid_msg -ssname BD::TCL -id 2001 -severity "INFO" "Changing value of <design_name> from <$design_name> to <$cur_design> since current design is empty."
      set design_name [get_property NAME $cur_design]
   }
   common::send_gid_msg -ssname BD::TCL -id 2002 -severity "INFO" "Constructing design in IPI design <$cur_design>..."

} elseif { ${cur_design} ne "" && $list_cells ne "" && $cur_design eq $design_name } {
   # USE CASES:
   #    5) Current design opened AND has components AND same names.

   set errMsg "Design <$design_name> already exists in your project, please set the variable <design_name> to another value."
   set nRet 1
} elseif { [get_files -quiet ${design_name}.bd] ne "" } {
   # USE CASES: 
   #    6) Current opened design, has components, but diff names, design_name exists in project.
   #    7) No opened design, design_name exists in project.

   set errMsg "Design <$design_name> already exists in your project, please set the variable <design_name> to another value."
   set nRet 2

} else {
   # USE CASES:
   #    8) No opened design, design_name not in project.
   #    9) Current opened design, has components, but diff names, design_name not in project.

   common::send_gid_msg -ssname BD::TCL -id 2003 -severity "INFO" "Currently there is no design <$design_name> in project, so creating one..."

   create_bd_design $design_name

   common::send_gid_msg -ssname BD::TCL -id 2004 -severity "INFO" "Making design <$design_name> as current_bd_design."
   current_bd_design $design_name

}

common::send_gid_msg -ssname BD::TCL -id 2005 -severity "INFO" "Currently the variable <design_name> is equal to \"$design_name\"."

if { $nRet != 0 } {
   catch {common::send_gid_msg -ssname BD::TCL -id 2006 -severity "ERROR" $errMsg}
   return $nRet
}

set bCheckIPsPassed 1
##################################################################
# CHECK IPs
##################################################################
set bCheckIPs 1
if { $bCheckIPs == 1 } {
   set list_check_ips "\ 
digilent.com:user:ZmodScopeController:1.2\
xilinx.com:ip:ila:6.2\
xilinx.com:ip:clk_wiz:6.0\
xilinx.com:ip:axi_bram_ctrl:4.1\
xilinx.com:ip:system_ila:1.1\
xilinx.com:ip:axi_fifo_mm_s:4.3\
xilinx.com:ip:blk_mem_gen:8.4\
xilinx.com:ip:smartconnect:1.0\
xilinx.com:inline_hdl:ilconstant:1.0\
xilinx.com:ip:util_ds_buf:2.2\
xilinx.com:ip:axis_subset_converter:1.1\
xilinx.com:ip:axi_gpio:2.0\
xilinx.com:ip:util_vector_logic:2.0\
xilinx.com:ip:c_counter_binary:12.0\
xilinx.com:inline_hdl:ilslice:1.0\
"

   set list_ips_missing ""
   common::send_gid_msg -ssname BD::TCL -id 2011 -severity "INFO" "Checking if the following IPs exist in the project's IP catalog: $list_check_ips ."

   foreach ip_vlnv $list_check_ips {
      set ip_obj [get_ipdefs -all $ip_vlnv]
      if { $ip_obj eq "" } {
         lappend list_ips_missing $ip_vlnv
      }
   }

   if { $list_ips_missing ne "" } {
      catch {common::send_gid_msg -ssname BD::TCL -id 2012 -severity "ERROR" "The following IPs are not found in the IP Catalog:\n  $list_ips_missing\n\nResolution: Please add the repository containing the IP(s) to the project." }
      set bCheckIPsPassed 0
   }

}

##################################################################
# CHECK Modules
##################################################################
set bCheckModules 1
if { $bCheckModules == 1 } {
   set list_check_mods "\ 
SPI_AXI\
"

   set list_mods_missing ""
   common::send_gid_msg -ssname BD::TCL -id 2020 -severity "INFO" "Checking if the following modules exist in the project's sources: $list_check_mods ."

   foreach mod_vlnv $list_check_mods {
      if { [can_resolve_reference $mod_vlnv] == 0 } {
         lappend list_mods_missing $mod_vlnv
      }
   }

   if { $list_mods_missing ne "" } {
      catch {common::send_gid_msg -ssname BD::TCL -id 2021 -severity "ERROR" "The following module(s) are not found in the project: $list_mods_missing" }
      common::send_gid_msg -ssname BD::TCL -id 2022 -severity "INFO" "Please add source files for the missing module(s) above."
      set bCheckIPsPassed 0
   }
}

if { $bCheckIPsPassed != 1 } {
  common::send_gid_msg -ssname BD::TCL -id 2023 -severity "WARNING" "Will not continue with creation of design due to the error(s) above."
  return 3
}

##################################################################
# DESIGN PROCs
##################################################################



# Procedure to create entire design; Provide argument to make
# procedure reusable. If parentCell is "", will use root.
proc create_root_design { parentCell } {

  variable script_folder
  variable design_name

  if { $parentCell eq "" } {
     set parentCell [get_bd_cells /]
  }

  # Get object for parentCell
  set parentObj [get_bd_cells $parentCell]
  if { $parentObj == "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2090 -severity "ERROR" "Unable to find parent cell <$parentCell>!"}
     return
  }

  # Make sure parentObj is hier blk
  set parentType [get_property TYPE $parentObj]
  if { $parentType ne "hier" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2091 -severity "ERROR" "Parent <$parentObj> has TYPE = <$parentType>. Expected to be <hier>."}
     return
  }

  # Save current instance; Restore later
  set oldCurInst [current_bd_instance .]

  # Set parent object as current
  current_bd_instance $parentObj


  # Create interface ports
  set CLK_IN1_D_0 [ create_bd_intf_port -mode Slave -vlnv xilinx.com:interface:diff_clock_rtl:1.0 CLK_IN1_D_0 ]


  # Create ports
  set dZmodADC_Data_0 [ create_bd_port -dir I -from 13 -to 0 dZmodADC_Data_0 ]
  set ZmodDcoClk_0 [ create_bd_port -dir I -type clk ZmodDcoClk_0 ]
  set ZmodAdcClkIn_p_0 [ create_bd_port -dir O ZmodAdcClkIn_p_0 ]
  set ZmodAdcClkIn_n_0 [ create_bd_port -dir O ZmodAdcClkIn_n_0 ]
  set iZmodSync_0 [ create_bd_port -dir O iZmodSync_0 ]
  set sZmodADC_CS_0 [ create_bd_port -dir O sZmodADC_CS_0 ]
  set sZmodADC_SDIO_0 [ create_bd_port -dir IO sZmodADC_SDIO_0 ]
  set sZmodADC_Sclk_0 [ create_bd_port -dir O sZmodADC_Sclk_0 ]
  set sZmodCh2GainL_0 [ create_bd_port -dir O sZmodCh2GainL_0 ]
  set sZmodCh2GainH_0 [ create_bd_port -dir O sZmodCh2GainH_0 ]
  set sZmodCh1GainL_0 [ create_bd_port -dir O sZmodCh1GainL_0 ]
  set sZmodCh1CouplingH_0 [ create_bd_port -dir O sZmodCh1CouplingH_0 ]
  set sZmodCh1GainH_0 [ create_bd_port -dir O sZmodCh1GainH_0 ]
  set sZmodCh2CouplingL_0 [ create_bd_port -dir O sZmodCh2CouplingL_0 ]
  set sZmodCh2CouplingH_0 [ create_bd_port -dir O sZmodCh2CouplingH_0 ]
  set sZmodCh1CouplingL_0 [ create_bd_port -dir O sZmodCh1CouplingL_0 ]
  set sZmodRelayComH_0 [ create_bd_port -dir O sZmodRelayComH_0 ]
  set sZmodRelayComL_0 [ create_bd_port -dir O sZmodRelayComL_0 ]
  set i_cs_0 [ create_bd_port -dir I i_cs_0 ]
  set i_sclk_0 [ create_bd_port -dir I i_sclk_0 ]
  set i_sdi_0 [ create_bd_port -dir I i_sdi_0 ]
  set o_sdo_0 [ create_bd_port -dir O o_sdo_0 ]
  set PMOD0 [ create_bd_port -dir O -from 7 -to 0 PMOD0 ]

  # Create instance: ZmodScopeController_0, and set properties
  set ZmodScopeController_0 [ create_bd_cell -type ip -vlnv digilent.com:user:ZmodScopeController:1.2 ZmodScopeController_0 ]
  set_property -dict [list \
    CONFIG.kADC_ClkDiv {1} \
    CONFIG.kCh1CouplingStatic {"1"} \
    CONFIG.kCh1GainStatic {"0"} \
    CONFIG.kCh2CouplingStatic {"1"} \
    CONFIG.kCh2GainStatic {"0"} \
    CONFIG.kExtCalibEn {false} \
    CONFIG.kExtRelayConfigEn {false} \
    CONFIG.kSamplingPeriod {25000} \
  ] $ZmodScopeController_0


  # Create instance: ila_0, and set properties
  set ila_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:ila:6.2 ila_0 ]
  set_property -dict [list \
    CONFIG.C_MONITOR_TYPE {Native} \
    CONFIG.C_NUM_OF_PROBES {6} \
  ] $ila_0


  # Create instance: clk_wiz_0, and set properties
  set clk_wiz_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:clk_wiz:6.0 clk_wiz_0 ]
  set_property -dict [list \
    CONFIG.CLKOUT1_JITTER {139.033} \
    CONFIG.CLKOUT1_PHASE_ERROR {87.180} \
    CONFIG.CLKOUT1_REQUESTED_OUT_FREQ {40.000} \
    CONFIG.CLKOUT2_JITTER {139.033} \
    CONFIG.CLKOUT2_PHASE_ERROR {87.180} \
    CONFIG.CLKOUT2_REQUESTED_OUT_FREQ {40} \
    CONFIG.CLKOUT2_REQUESTED_PHASE {90.000} \
    CONFIG.CLKOUT2_USED {true} \
    CONFIG.CLKOUT3_JITTER {115.831} \
    CONFIG.CLKOUT3_PHASE_ERROR {87.180} \
    CONFIG.CLKOUT3_USED {true} \
    CONFIG.CLK_OUT1_PORT {ADC_Sample} \
    CONFIG.CLK_OUT2_PORT {ADC_CLKIN} \
    CONFIG.CLK_OUT3_PORT {clk} \
    CONFIG.MMCM_CLKFBOUT_MULT_F {12.000} \
    CONFIG.MMCM_CLKIN1_PERIOD {10.000} \
    CONFIG.MMCM_CLKIN2_PERIOD {10.000} \
    CONFIG.MMCM_CLKOUT0_DIVIDE_F {30.000} \
    CONFIG.MMCM_CLKOUT1_DIVIDE {30} \
    CONFIG.MMCM_CLKOUT1_PHASE {90.000} \
    CONFIG.MMCM_CLKOUT2_DIVIDE {12} \
    CONFIG.MMCM_DIVCLK_DIVIDE {1} \
    CONFIG.NUM_OUT_CLKS {3} \
    CONFIG.PRIM_SOURCE {Global_buffer} \
    CONFIG.USE_LOCKED {true} \
    CONFIG.USE_RESET {false} \
  ] $clk_wiz_0


  # Create instance: axi_bram_ctrl_0, and set properties
  set axi_bram_ctrl_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_bram_ctrl:4.1 axi_bram_ctrl_0 ]
  set_property -dict [list \
    CONFIG.PROTOCOL {AXI4LITE} \
    CONFIG.SINGLE_PORT_BRAM {1} \
  ] $axi_bram_ctrl_0


  # Create instance: system_ila_0, and set properties
  set system_ila_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:system_ila:1.1 system_ila_0 ]
  set_property -dict [list \
    CONFIG.C_MON_TYPE {INTERFACE} \
    CONFIG.C_NUM_MONITOR_SLOTS {2} \
    CONFIG.C_SLOT {0} \
    CONFIG.C_SLOT_2_INTF_TYPE {xilinx.com:interface:axis_rtl:1.0} \
  ] $system_ila_0


  # Create instance: axi_fifo_mm_s_0, and set properties
  set axi_fifo_mm_s_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_fifo_mm_s:4.3 axi_fifo_mm_s_0 ]
  set_property -dict [list \
    CONFIG.C_DATA_INTERFACE_TYPE {0} \
    CONFIG.C_RX_FIFO_DEPTH {1024} \
    CONFIG.C_RX_FIFO_PE_THRESHOLD {5} \
    CONFIG.C_RX_FIFO_PF_THRESHOLD {507} \
    CONFIG.C_USE_RX_CUT_THROUGH {false} \
    CONFIG.C_USE_RX_DATA {1} \
    CONFIG.C_USE_TX_CTRL {0} \
    CONFIG.C_USE_TX_DATA {0} \
  ] $axi_fifo_mm_s_0


  # Create instance: blk_mem_gen_0, and set properties
  set blk_mem_gen_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:blk_mem_gen:8.4 blk_mem_gen_0 ]

  # Create instance: smartconnect_0, and set properties
  set smartconnect_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:smartconnect:1.0 smartconnect_0 ]
  set_property -dict [list \
    CONFIG.NUM_CLKS {2} \
    CONFIG.NUM_MI {3} \
  ] $smartconnect_0


  # Create instance: ilconstant_0, and set properties
  set ilconstant_0 [ create_bd_cell -type inline_hdl -vlnv xilinx.com:inline_hdl:ilconstant:1.0 ilconstant_0 ]

  # Create instance: ilconstant_1, and set properties
  set ilconstant_1 [ create_bd_cell -type inline_hdl -vlnv xilinx.com:inline_hdl:ilconstant:1.0 ilconstant_1 ]
  set_property CONFIG.CONST_VAL {0} $ilconstant_1


  # Create instance: SPI_AXI_1, and set properties
  set block_name SPI_AXI
  set block_cell_name SPI_AXI_1
  if { [catch {set SPI_AXI_1 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $SPI_AXI_1 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: util_ds_buf_0, and set properties
  set util_ds_buf_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:util_ds_buf:2.2 util_ds_buf_0 ]
  set_property CONFIG.C_BUF_TYPE {BUFG} $util_ds_buf_0


  # Create instance: util_ds_buf_1, and set properties
  set util_ds_buf_1 [ create_bd_cell -type ip -vlnv xilinx.com:ip:util_ds_buf:2.2 util_ds_buf_1 ]

  # Create instance: axis_subset_converter_0, and set properties
  set axis_subset_converter_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:axis_subset_converter:1.1 axis_subset_converter_0 ]
  set_property -dict [list \
    CONFIG.DEFAULT_TLAST {256} \
    CONFIG.M_HAS_TKEEP {0} \
    CONFIG.M_HAS_TLAST {1} \
    CONFIG.M_HAS_TREADY {1} \
    CONFIG.M_HAS_TSTRB {0} \
    CONFIG.M_TDATA_NUM_BYTES {4} \
    CONFIG.M_TDEST_WIDTH {0} \
    CONFIG.M_TID_WIDTH {0} \
    CONFIG.M_TUSER_WIDTH {0} \
    CONFIG.S_HAS_TKEEP {0} \
    CONFIG.S_HAS_TLAST {0} \
    CONFIG.S_HAS_TREADY {1} \
    CONFIG.S_HAS_TSTRB {0} \
    CONFIG.S_TDATA_NUM_BYTES {4} \
    CONFIG.S_TDEST_WIDTH {0} \
    CONFIG.S_TID_WIDTH {0} \
    CONFIG.S_TUSER_WIDTH {0} \
  ] $axis_subset_converter_0

  set_property -dict [list \
    CONFIG.M_HAS_TKEEP.VALUE_MODE {auto} \
    CONFIG.M_HAS_TREADY.VALUE_MODE {auto} \
    CONFIG.M_HAS_TSTRB.VALUE_MODE {auto} \
    CONFIG.M_TDATA_NUM_BYTES.VALUE_MODE {auto} \
    CONFIG.M_TDEST_WIDTH.VALUE_MODE {auto} \
    CONFIG.M_TID_WIDTH.VALUE_MODE {auto} \
    CONFIG.M_TUSER_WIDTH.VALUE_MODE {auto} \
    CONFIG.S_HAS_TKEEP.VALUE_MODE {auto} \
    CONFIG.S_HAS_TLAST.VALUE_MODE {auto} \
    CONFIG.S_HAS_TREADY.VALUE_MODE {auto} \
    CONFIG.S_HAS_TSTRB.VALUE_MODE {auto} \
    CONFIG.S_TDATA_NUM_BYTES.VALUE_MODE {auto} \
    CONFIG.S_TDEST_WIDTH.VALUE_MODE {auto} \
    CONFIG.S_TID_WIDTH.VALUE_MODE {auto} \
    CONFIG.S_TUSER_WIDTH.VALUE_MODE {auto} \
  ] $axis_subset_converter_0


  # Create instance: system_ila_1, and set properties
  set system_ila_1 [ create_bd_cell -type ip -vlnv xilinx.com:ip:system_ila:1.1 system_ila_1 ]
  set_property CONFIG.C_SLOT_0_INTF_TYPE {xilinx.com:interface:axis_rtl:1.0} $system_ila_1


  # Create instance: ila_1, and set properties
  set ila_1 [ create_bd_cell -type ip -vlnv xilinx.com:ip:ila:6.2 ila_1 ]
  set_property -dict [list \
    CONFIG.C_MONITOR_TYPE {Native} \
    CONFIG.C_NUM_OF_PROBES {2} \
  ] $ila_1


  # Create instance: axi_gpio_0, and set properties
  set axi_gpio_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_gpio:2.0 axi_gpio_0 ]
  set_property -dict [list \
    CONFIG.C_ALL_OUTPUTS {1} \
    CONFIG.C_DOUT_DEFAULT {0xFFFFFFFF} \
    CONFIG.C_GPIO_WIDTH {1} \
  ] $axi_gpio_0


  # Create instance: util_vector_logic_0, and set properties
  set util_vector_logic_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:util_vector_logic:2.0 util_vector_logic_0 ]
  set_property CONFIG.C_SIZE {1} $util_vector_logic_0

  # Create instance: c_counter_binary_0, and set properties
  set c_counter_binary_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:c_counter_binary:12.0 c_counter_binary_0 ]
  set_property CONFIG.Output_Width {12} $c_counter_binary_0

  # Create instance: ilslice_0, and set properties
  set ilslice_0 [ create_bd_cell -type inline_hdl -vlnv xilinx.com:inline_hdl:ilslice:1.0 ilslice_0 ]
  set_property -dict [list \
    CONFIG.DIN_FROM {11} \
    CONFIG.DIN_TO {4} \
    CONFIG.DIN_WIDTH {12} \
    CONFIG.DOUT_WIDTH {8} \
  ] $ilslice_0


  # Create interface connections
  connect_bd_intf_net -intf_net CLK_IN1_D_0_1 [get_bd_intf_ports CLK_IN1_D_0] [get_bd_intf_pins util_ds_buf_1/CLK_IN_D]
  connect_bd_intf_net -intf_net SPI_AXI_0_m_axi [get_bd_intf_pins SPI_AXI_1/m_axi] [get_bd_intf_pins smartconnect_0/S00_AXI]
connect_bd_intf_net -intf_net [get_bd_intf_nets SPI_AXI_0_m_axi] [get_bd_intf_pins SPI_AXI_1/m_axi] [get_bd_intf_pins system_ila_0/SLOT_1_AXI]
  connect_bd_intf_net -intf_net SPI_AXI_0_m_axil [get_bd_intf_pins smartconnect_0/S01_AXI] [get_bd_intf_pins SPI_AXI_1/m_axil]
connect_bd_intf_net -intf_net [get_bd_intf_nets SPI_AXI_0_m_axil] [get_bd_intf_pins smartconnect_0/S01_AXI] [get_bd_intf_pins system_ila_0/SLOT_0_AXI]
  connect_bd_intf_net -intf_net ZmodScopeController_0_DataStream [get_bd_intf_pins ZmodScopeController_0/DataStream] [get_bd_intf_pins axis_subset_converter_0/S_AXIS]
connect_bd_intf_net -intf_net [get_bd_intf_nets ZmodScopeController_0_DataStream] [get_bd_intf_pins ZmodScopeController_0/DataStream] [get_bd_intf_pins system_ila_1/SLOT_0_AXIS]
  connect_bd_intf_net -intf_net axi_bram_ctrl_0_BRAM_PORTA [get_bd_intf_pins axi_bram_ctrl_0/BRAM_PORTA] [get_bd_intf_pins blk_mem_gen_0/BRAM_PORTA]
  connect_bd_intf_net -intf_net axis_subset_converter_0_M_AXIS [get_bd_intf_pins axis_subset_converter_0/M_AXIS] [get_bd_intf_pins axi_fifo_mm_s_0/AXI_STR_RXD]
  connect_bd_intf_net -intf_net smartconnect_0_M00_AXI [get_bd_intf_pins smartconnect_0/M00_AXI] [get_bd_intf_pins axi_bram_ctrl_0/S_AXI]
  connect_bd_intf_net -intf_net smartconnect_0_M01_AXI [get_bd_intf_pins smartconnect_0/M01_AXI] [get_bd_intf_pins axi_fifo_mm_s_0/S_AXI]
  connect_bd_intf_net -intf_net smartconnect_0_M02_AXI [get_bd_intf_pins axi_gpio_0/S_AXI] [get_bd_intf_pins smartconnect_0/M02_AXI]

  # Create port connections
  connect_bd_net -net Net  [get_bd_ports sZmodADC_SDIO_0] \
  [get_bd_pins ZmodScopeController_0/sZmodADC_SDIO]
  connect_bd_net -net SPI_AXI_1_o_sdo  [get_bd_pins SPI_AXI_1/o_sdo] \
  [get_bd_ports o_sdo_0]
  connect_bd_net -net ZmodDcoClk_0_1  [get_bd_ports ZmodDcoClk_0] \
  [get_bd_pins util_ds_buf_0/BUFG_I]
  connect_bd_net -net ZmodScopeController_0_ZmodAdcClkIn_n  [get_bd_pins ZmodScopeController_0/ZmodAdcClkIn_n] \
  [get_bd_ports ZmodAdcClkIn_n_0]
  connect_bd_net -net ZmodScopeController_0_ZmodAdcClkIn_p  [get_bd_pins ZmodScopeController_0/ZmodAdcClkIn_p] \
  [get_bd_ports ZmodAdcClkIn_p_0]
  connect_bd_net -net ZmodScopeController_0_iZmodSync  [get_bd_pins ZmodScopeController_0/iZmodSync] \
  [get_bd_ports iZmodSync_0]
  connect_bd_net -net ZmodScopeController_0_sConfigError  [get_bd_pins ZmodScopeController_0/sConfigError] \
  [get_bd_pins ila_0/probe3]
  connect_bd_net -net ZmodScopeController_0_sDataOverflow  [get_bd_pins ZmodScopeController_0/sDataOverflow] \
  [get_bd_pins ila_0/probe5]
  connect_bd_net -net ZmodScopeController_0_sInitDoneADC  [get_bd_pins ZmodScopeController_0/sInitDoneADC] \
  [get_bd_pins ila_0/probe2]
  connect_bd_net -net ZmodScopeController_0_sInitDoneRelay  [get_bd_pins ZmodScopeController_0/sInitDoneRelay] \
  [get_bd_pins ila_0/probe4]
  connect_bd_net -net ZmodScopeController_0_sRstBusy  [get_bd_pins ZmodScopeController_0/sRstBusy] \
  [get_bd_pins ila_0/probe1]
  connect_bd_net -net ZmodScopeController_0_sZmodADC_CS  [get_bd_pins ZmodScopeController_0/sZmodADC_CS] \
  [get_bd_ports sZmodADC_CS_0]
  connect_bd_net -net ZmodScopeController_0_sZmodADC_Sclk  [get_bd_pins ZmodScopeController_0/sZmodADC_Sclk] \
  [get_bd_ports sZmodADC_Sclk_0]
  connect_bd_net -net ZmodScopeController_0_sZmodCh1CouplingH  [get_bd_pins ZmodScopeController_0/sZmodCh1CouplingH] \
  [get_bd_ports sZmodCh1CouplingH_0]
  connect_bd_net -net ZmodScopeController_0_sZmodCh1CouplingL  [get_bd_pins ZmodScopeController_0/sZmodCh1CouplingL] \
  [get_bd_ports sZmodCh1CouplingL_0]
  connect_bd_net -net ZmodScopeController_0_sZmodCh1GainH  [get_bd_pins ZmodScopeController_0/sZmodCh1GainH] \
  [get_bd_ports sZmodCh1GainH_0]
  connect_bd_net -net ZmodScopeController_0_sZmodCh1GainL  [get_bd_pins ZmodScopeController_0/sZmodCh1GainL] \
  [get_bd_ports sZmodCh1GainL_0]
  connect_bd_net -net ZmodScopeController_0_sZmodCh2CouplingH  [get_bd_pins ZmodScopeController_0/sZmodCh2CouplingH] \
  [get_bd_ports sZmodCh2CouplingH_0]
  connect_bd_net -net ZmodScopeController_0_sZmodCh2CouplingL  [get_bd_pins ZmodScopeController_0/sZmodCh2CouplingL] \
  [get_bd_ports sZmodCh2CouplingL_0]
  connect_bd_net -net ZmodScopeController_0_sZmodCh2GainH  [get_bd_pins ZmodScopeController_0/sZmodCh2GainH] \
  [get_bd_ports sZmodCh2GainH_0]
  connect_bd_net -net ZmodScopeController_0_sZmodCh2GainL  [get_bd_pins ZmodScopeController_0/sZmodCh2GainL] \
  [get_bd_ports sZmodCh2GainL_0]
  connect_bd_net -net ZmodScopeController_0_sZmodRelayComH  [get_bd_pins ZmodScopeController_0/sZmodRelayComH] \
  [get_bd_ports sZmodRelayComH_0]
  connect_bd_net -net ZmodScopeController_0_sZmodRelayComL  [get_bd_pins ZmodScopeController_0/sZmodRelayComL] \
  [get_bd_ports sZmodRelayComL_0]
  connect_bd_net -net axi_fifo_mm_s_0_s2mm_prmry_reset_out_n  [get_bd_pins axi_fifo_mm_s_0/s2mm_prmry_reset_out_n] \
  [get_bd_pins ila_1/probe0] \
  [get_bd_pins axis_subset_converter_0/aresetn]
  connect_bd_net -net axi_gpio_0_gpio_io_o  [get_bd_pins axi_gpio_0/gpio_io_o] \
  [get_bd_pins util_vector_logic_0/Op2]
  connect_bd_net -net c_counter_binary_0_Q  [get_bd_pins c_counter_binary_0/Q] \
  [get_bd_pins ilslice_0/Din]
  connect_bd_net -net clk_wiz_0_ADC_CLKIN  [get_bd_pins clk_wiz_0/ADC_CLKIN] \
  [get_bd_pins ZmodScopeController_0/ADC_InClk]
  connect_bd_net -net clk_wiz_0_ADC_Sample  [get_bd_pins clk_wiz_0/ADC_Sample] \
  [get_bd_pins axi_fifo_mm_s_0/s_axi_aclk] \
  [get_bd_pins smartconnect_0/aclk1] \
  [get_bd_pins axis_subset_converter_0/aclk] \
  [get_bd_pins ZmodScopeController_0/ADC_SamplingClk] \
  [get_bd_pins system_ila_1/clk] \
  [get_bd_pins ila_1/clk]
  connect_bd_net -net clk_wiz_0_locked  [get_bd_pins clk_wiz_0/locked] \
  [get_bd_pins axi_bram_ctrl_0/s_axi_aresetn] \
  [get_bd_pins ila_0/probe0] \
  [get_bd_pins smartconnect_0/aresetn] \
  [get_bd_pins system_ila_0/resetn] \
  [get_bd_pins ZmodScopeController_0/aRst_n] \
  [get_bd_pins SPI_AXI_1/i_aresetn] \
  [get_bd_pins system_ila_1/resetn] \
  [get_bd_pins axi_gpio_0/s_axi_aresetn] \
  [get_bd_pins util_vector_logic_0/Op1]
  connect_bd_net -net dZmodADC_Data_0_1  [get_bd_ports dZmodADC_Data_0] \
  [get_bd_pins ZmodScopeController_0/dZmodADC_Data]
  connect_bd_net -net i_cs_0_1  [get_bd_ports i_cs_0] \
  [get_bd_pins SPI_AXI_1/i_cs]
  connect_bd_net -net i_sclk_0_1  [get_bd_ports i_sclk_0] \
  [get_bd_pins SPI_AXI_1/i_sclk]
  connect_bd_net -net i_sdi_0_1  [get_bd_ports i_sdi_0] \
  [get_bd_pins SPI_AXI_1/i_sdi]
  connect_bd_net -net ilconstant_0_dout  [get_bd_pins ilconstant_0/dout] \
  [get_bd_pins ZmodScopeController_0/sEnableAcquisition]
  connect_bd_net -net ilconstant_1_dout  [get_bd_pins ilconstant_1/dout] \
  [get_bd_pins ZmodScopeController_0/sTestMode]
  connect_bd_net -net ilslice_0_Dout  [get_bd_pins ilslice_0/Dout] \
  [get_bd_ports PMOD0]
  connect_bd_net -net util_ds_buf_0_BUFG_O  [get_bd_pins util_ds_buf_0/BUFG_O] \
  [get_bd_pins ZmodScopeController_0/ZmodDcoClk]
  connect_bd_net -net util_ds_buf_1_IBUF_OUT  [get_bd_pins util_ds_buf_1/IBUF_OUT] \
  [get_bd_pins clk_wiz_0/clk_in1]
  connect_bd_net -net util_vector_logic_0_Res  [get_bd_pins util_vector_logic_0/Res] \
  [get_bd_pins axi_fifo_mm_s_0/s_axi_aresetn] \
  [get_bd_pins ila_1/probe1]
  connect_bd_net -net zynq_ultra_ps_e_0_pl_clk0  [get_bd_pins clk_wiz_0/clk] \
  [get_bd_pins axi_bram_ctrl_0/s_axi_aclk] \
  [get_bd_pins ila_0/clk] \
  [get_bd_pins smartconnect_0/aclk] \
  [get_bd_pins system_ila_0/clk] \
  [get_bd_pins ZmodScopeController_0/SysClk100] \
  [get_bd_pins SPI_AXI_1/i_clk] \
  [get_bd_pins axi_gpio_0/s_axi_aclk] \
  [get_bd_pins c_counter_binary_0/CLK]


  # Create address segments
  assign_bd_address -offset 0xC0000000 -range 0x00002000 -target_address_space [get_bd_addr_spaces SPI_AXI_1/m_axi] [get_bd_addr_segs axi_bram_ctrl_0/S_AXI/Mem0] -force
  assign_bd_address -offset 0x44A00000 -range 0x00010000 -target_address_space [get_bd_addr_spaces SPI_AXI_1/m_axi] [get_bd_addr_segs axi_fifo_mm_s_0/S_AXI/Mem0] -force
  assign_bd_address -offset 0x40000000 -range 0x00010000 -target_address_space [get_bd_addr_spaces SPI_AXI_1/m_axi] [get_bd_addr_segs axi_gpio_0/S_AXI/Reg] -force
  assign_bd_address -offset 0xC0000000 -range 0x00002000 -target_address_space [get_bd_addr_spaces SPI_AXI_1/m_axil] [get_bd_addr_segs axi_bram_ctrl_0/S_AXI/Mem0] -force
  assign_bd_address -offset 0x44A00000 -range 0x00010000 -target_address_space [get_bd_addr_spaces SPI_AXI_1/m_axil] [get_bd_addr_segs axi_fifo_mm_s_0/S_AXI/Mem0] -force
  assign_bd_address -offset 0x40000000 -range 0x00010000 -target_address_space [get_bd_addr_spaces SPI_AXI_1/m_axil] [get_bd_addr_segs axi_gpio_0/S_AXI/Reg] -force


  # Restore current instance
  current_bd_instance $oldCurInst

  validate_bd_design
  save_bd_design
}
# End of create_root_design()


##################################################################
# MAIN FLOW
##################################################################

create_root_design ""


