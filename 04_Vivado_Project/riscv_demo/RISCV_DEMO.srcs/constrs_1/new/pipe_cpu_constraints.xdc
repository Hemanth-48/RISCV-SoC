# ZedBoard constraints for top.v
# Only the 100 MHz input clock needs create_clock. Vivado derives the 50 MHz MMCM output clock automatically.
create_clock -period 10.000 -name clk [get_ports clk]

# Config voltage (silences CFGBVS DRC)
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]

# Clock - 100 MHz GCLK (Bank 13, 3.3 V)
set_property PACKAGE_PIN Y9 [get_ports {clk}]
set_property IOSTANDARD LVCMOS33 [get_ports {clk}]

# Reset - BTNC (Bank 34, VADJ = 1.8 V with the default J18 jumper)
set_property PACKAGE_PIN P16 [get_ports {rst}]
set_property IOSTANDARD LVCMOS18 [get_ports {rst}]

# gpio_out - LD0..LD7 (Bank 33, 3.3 V)
set_property PACKAGE_PIN T22 [get_ports {gpio_out[0]}]
set_property PACKAGE_PIN T21 [get_ports {gpio_out[1]}]
set_property PACKAGE_PIN U22 [get_ports {gpio_out[2]}]
set_property PACKAGE_PIN U21 [get_ports {gpio_out[3]}]
set_property PACKAGE_PIN V22 [get_ports {gpio_out[4]}]
set_property PACKAGE_PIN W22 [get_ports {gpio_out[5]}]
set_property PACKAGE_PIN U19 [get_ports {gpio_out[6]}]
set_property PACKAGE_PIN U14 [get_ports {gpio_out[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports {gpio_out[*]}]

# gpio_in_data - SW0..SW7 (Bank 35, VADJ = 1.8 V with the default J18 jumper)
set_property PACKAGE_PIN F22 [get_ports {gpio_in_data[0]}]
set_property PACKAGE_PIN G22 [get_ports {gpio_in_data[1]}]
set_property PACKAGE_PIN H22 [get_ports {gpio_in_data[2]}]
set_property PACKAGE_PIN F21 [get_ports {gpio_in_data[3]}]
set_property PACKAGE_PIN H19 [get_ports {gpio_in_data[4]}]
set_property PACKAGE_PIN H18 [get_ports {gpio_in_data[5]}]
set_property PACKAGE_PIN H17 [get_ports {gpio_in_data[6]}]
set_property PACKAGE_PIN M15 [get_ports {gpio_in_data[7]}]
set_property IOSTANDARD LVCMOS18 [get_ports {gpio_in_data[*]}]

# gpio_direction - JB Pmod (Bank 13, 3.3 V)
set_property PACKAGE_PIN W12 [get_ports {gpio_direction[0]}]
set_property PACKAGE_PIN W11 [get_ports {gpio_direction[1]}]
set_property PACKAGE_PIN V10 [get_ports {gpio_direction[2]}]
set_property PACKAGE_PIN W8  [get_ports {gpio_direction[3]}]
set_property PACKAGE_PIN V12 [get_ports {gpio_direction[4]}]
set_property PACKAGE_PIN W10 [get_ports {gpio_direction[5]}]
set_property PACKAGE_PIN V9  [get_ports {gpio_direction[6]}]
set_property PACKAGE_PIN V8  [get_ports {gpio_direction[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports {gpio_direction[*]}]

# uart_tx_out - JA1 (Bank 13, 3.3 V)
set_property PACKAGE_PIN Y11 [get_ports {uart_tx_out}]
set_property IOSTANDARD LVCMOS33 [get_ports {uart_tx_out}]

# Async I/O (rst is also synchronised inside top.v)
set_false_path -from [get_ports {rst gpio_in_data[*]}]
set_false_path -to [get_ports {gpio_out[*] gpio_direction[*] uart_tx_out}]
