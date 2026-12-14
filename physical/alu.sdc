create_clock -name virtual -period 10
set_input_delay 1 -clock virtual [all_inputs]
set_output_delay 1 -clock virtual [all_outputs]
