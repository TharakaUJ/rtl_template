# Example clock constraint for Vivado: 50 MHz on port clk
create_clock -name clk -period 20.000 [get_ports clk]
