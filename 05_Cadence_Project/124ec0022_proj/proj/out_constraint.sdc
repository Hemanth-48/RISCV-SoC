# ####################################################################

#  Created by Genus(TM) Synthesis Solution 21.14-s082_1 on Thu Nov 26 18:21:55 IST 2026

# ####################################################################

set sdc_version 2.0

set_units -capacitance 1000fF
set_units -time 1000ps

# Set the current design
current_design pipe_cpu

create_clock -name "clk" -period 10.0 -waveform {0.0 5.0} [get_ports clk]
set_clock_gating_check -setup 0.0 
set_input_delay -clock [get_clocks clk] -add_delay 2.0 [get_ports rst]
set_input_delay -clock [get_clocks clk] -add_delay 2.0 [get_ports {gpio_in_data[7]}]
set_input_delay -clock [get_clocks clk] -add_delay 2.0 [get_ports {gpio_in_data[6]}]
set_input_delay -clock [get_clocks clk] -add_delay 2.0 [get_ports {gpio_in_data[5]}]
set_input_delay -clock [get_clocks clk] -add_delay 2.0 [get_ports {gpio_in_data[4]}]
set_input_delay -clock [get_clocks clk] -add_delay 2.0 [get_ports {gpio_in_data[3]}]
set_input_delay -clock [get_clocks clk] -add_delay 2.0 [get_ports {gpio_in_data[2]}]
set_input_delay -clock [get_clocks clk] -add_delay 2.0 [get_ports {gpio_in_data[1]}]
set_input_delay -clock [get_clocks clk] -add_delay 2.0 [get_ports {gpio_in_data[0]}]
set_output_delay -clock [get_clocks clk] -add_delay 2.0 [get_ports {gpio_out[7]}]
set_output_delay -clock [get_clocks clk] -add_delay 2.0 [get_ports {gpio_out[6]}]
set_output_delay -clock [get_clocks clk] -add_delay 2.0 [get_ports {gpio_out[5]}]
set_output_delay -clock [get_clocks clk] -add_delay 2.0 [get_ports {gpio_out[4]}]
set_output_delay -clock [get_clocks clk] -add_delay 2.0 [get_ports {gpio_out[3]}]
set_output_delay -clock [get_clocks clk] -add_delay 2.0 [get_ports {gpio_out[2]}]
set_output_delay -clock [get_clocks clk] -add_delay 2.0 [get_ports {gpio_out[1]}]
set_output_delay -clock [get_clocks clk] -add_delay 2.0 [get_ports {gpio_out[0]}]
set_output_delay -clock [get_clocks clk] -add_delay 2.0 [get_ports {gpio_direction[7]}]
set_output_delay -clock [get_clocks clk] -add_delay 2.0 [get_ports {gpio_direction[6]}]
set_output_delay -clock [get_clocks clk] -add_delay 2.0 [get_ports {gpio_direction[5]}]
set_output_delay -clock [get_clocks clk] -add_delay 2.0 [get_ports {gpio_direction[4]}]
set_output_delay -clock [get_clocks clk] -add_delay 2.0 [get_ports {gpio_direction[3]}]
set_output_delay -clock [get_clocks clk] -add_delay 2.0 [get_ports {gpio_direction[2]}]
set_output_delay -clock [get_clocks clk] -add_delay 2.0 [get_ports {gpio_direction[1]}]
set_output_delay -clock [get_clocks clk] -add_delay 2.0 [get_ports {gpio_direction[0]}]
set_output_delay -clock [get_clocks clk] -add_delay 2.0 [get_ports uart_tx_out]
set_wire_load_mode "enclosed"
