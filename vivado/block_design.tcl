
################################################################
# This is a generated script based on design: cnn_system
#
# Though there are limitations about the generated script,
# the main purpose of this utility is to make learning
# IP Integrator Tcl commands easier.
################################################################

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
set scripts_vivado_version 2025.2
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
# source cnn_system_script.tcl


# The design that will be created by this Tcl script contains the following 
# module references:
# run, cnn, cnn_data

# Please add the sources of those modules before sourcing this Tcl script.

# If there is no project opened, this script will create a
# project, but make sure you do not have an existing project
# <./myproj/project_1.xpr> in the current working folder.

set list_projs [get_projects -quiet]
if { $list_projs eq "" } {
   create_project project_1 myproj -part xc7a100tcsg324-1
}


# CHANGE DESIGN NAME HERE
variable design_name
set design_name cnn_system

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
xilinx.com:ip:floating_point:7.1\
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
run\
cnn\
cnn_data\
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

  # Create ports
  set clk [ create_bd_port -dir I -type clk -freq_hz 100000000 clk ]
  set btn_start [ create_bd_port -dir I btn_start ]
  set sw [ create_bd_port -dir I -from 7 -to 0 sw ]
  set led [ create_bd_port -dir O -from 7 -to 0 led ]

  # Create instance: run_0, and set properties
  set block_name run
  set block_cell_name run_0
  if { [catch {set run_0 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $run_0 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: cnn_0, and set properties
  set block_name cnn
  set block_cell_name cnn_0
  if { [catch {set cnn_0 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $cnn_0 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: cnn_data_0, and set properties
  set block_name cnn_data
  set block_cell_name cnn_data_0
  if { [catch {set cnn_data_0 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $cnn_data_0 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: floating_point_0, and set properties
  set floating_point_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:floating_point:7.1 floating_point_0 ]
  set_property -dict [list \
    CONFIG.C_Latency {8} \
    CONFIG.C_Mult_Usage {Full_Usage} \
    CONFIG.C_Rate {1} \
    CONFIG.C_Result_Exponent_Width {8} \
    CONFIG.C_Result_Fraction_Width {24} \
    CONFIG.Flow_Control {NonBlocking} \
    CONFIG.Has_RESULT_TREADY {false} \
    CONFIG.Operation_Type {Multiply} \
    CONFIG.Result_Precision_Type {Single} \
  ] $floating_point_0


  # Create instance: floating_point_1, and set properties
  set floating_point_1 [ create_bd_cell -type ip -vlnv xilinx.com:ip:floating_point:7.1 floating_point_1 ]
  set_property -dict [list \
    CONFIG.Add_Sub_Value {Add} \
    CONFIG.C_Latency {11} \
    CONFIG.Flow_Control {NonBlocking} \
    CONFIG.Has_RESULT_TREADY {false} \
  ] $floating_point_1


  # Create port connections
  connect_bd_net -net btn_start_1  [get_bd_ports btn_start] \
  [get_bd_pins run_0/btn_start]
  connect_bd_net -net clk_1  [get_bd_ports clk] \
  [get_bd_pins run_0/clk] \
  [get_bd_pins floating_point_0/aclk] \
  [get_bd_pins floating_point_1/aclk] \
  [get_bd_pins cnn_0/clk] \
  [get_bd_pins cnn_data_0/clk]
  connect_bd_net -net cnn_0_add_a  [get_bd_pins cnn_0/add_a] \
  [get_bd_pins floating_point_1/s_axis_a_tdata]
  connect_bd_net -net cnn_0_add_b  [get_bd_pins cnn_0/add_b] \
  [get_bd_pins floating_point_1/s_axis_b_tdata]
  connect_bd_net -net cnn_0_add_go  [get_bd_pins cnn_0/add_go] \
  [get_bd_pins floating_point_1/s_axis_a_tvalid] \
  [get_bd_pins floating_point_1/s_axis_b_tvalid]
  connect_bd_net -net cnn_0_digit  [get_bd_pins cnn_0/digit] \
  [get_bd_pins run_0/digit]
  connect_bd_net -net cnn_0_done  [get_bd_pins cnn_0/done] \
  [get_bd_pins run_0/done]
  connect_bd_net -net cnn_0_img_addr  [get_bd_pins cnn_0/img_addr] \
  [get_bd_pins cnn_data_0/img_addr]
  connect_bd_net -net cnn_0_mul_a  [get_bd_pins cnn_0/mul_a] \
  [get_bd_pins floating_point_0/s_axis_a_tdata]
  connect_bd_net -net cnn_0_mul_b  [get_bd_pins cnn_0/mul_b] \
  [get_bd_pins floating_point_0/s_axis_b_tdata]
  connect_bd_net -net cnn_0_mul_go  [get_bd_pins cnn_0/mul_go] \
  [get_bd_pins floating_point_0/s_axis_a_tvalid] \
  [get_bd_pins floating_point_0/s_axis_b_tvalid]
  connect_bd_net -net cnn_0_w_addr  [get_bd_pins cnn_0/w_addr] \
  [get_bd_pins cnn_data_0/w_addr]
  connect_bd_net -net cnn_data_0_pixel  [get_bd_pins cnn_data_0/pixel] \
  [get_bd_pins cnn_0/pixel]
  connect_bd_net -net cnn_data_0_weight  [get_bd_pins cnn_data_0/weight] \
  [get_bd_pins cnn_0/weight]
  connect_bd_net -net floating_point_0_m_axis_result_tdata  [get_bd_pins floating_point_0/m_axis_result_tdata] \
  [get_bd_pins cnn_0/mul_res]
  connect_bd_net -net floating_point_0_m_axis_result_tvalid  [get_bd_pins floating_point_0/m_axis_result_tvalid] \
  [get_bd_pins cnn_0/mul_ok]
  connect_bd_net -net floating_point_1_m_axis_result_tdata  [get_bd_pins floating_point_1/m_axis_result_tdata] \
  [get_bd_pins cnn_0/add_res]
  connect_bd_net -net floating_point_1_m_axis_result_tvalid  [get_bd_pins floating_point_1/m_axis_result_tvalid] \
  [get_bd_pins cnn_0/add_ok]
  connect_bd_net -net run_0_img_sel  [get_bd_pins run_0/img_sel] \
  [get_bd_pins cnn_0/img_sel]
  connect_bd_net -net run_0_led  [get_bd_pins run_0/led] \
  [get_bd_ports led]
  connect_bd_net -net run_0_start  [get_bd_pins run_0/start] \
  [get_bd_pins cnn_0/start]
  connect_bd_net -net sw_1  [get_bd_ports sw] \
  [get_bd_pins run_0/sw]

  # Create address segments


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


