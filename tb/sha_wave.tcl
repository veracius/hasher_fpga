remove_wave [get_waves *]
add_wave -radix bin {{/sha_tb/clk}} {{/sha_tb/rst}}
add_wave -radix dec {{/sha_tb/clk_cnt}} 
add_wave_divider SHA_IO
add_wave -radix hex {{/sha_tb/dataIn}} 
add_wave -radix hex {{/sha_tb/dataOut}} 
add_wave_divider SCHED_OUT
add_wave -radix hex {{/sha_tb/mut/sched/msg_schedule}} {{/sha_tb/mut/sched/working_vars}} 
run all
save_wave_config {./sha_sim.wcfg}
