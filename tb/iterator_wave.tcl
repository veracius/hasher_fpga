#create_wave_config iterator_sim
remove_wave [get_waves *]
add_wave -radix bin {{/iterator_tb/clk}} {{/iterator_tb/rst}} 
add_wave -radix dec {{/iterator_tb/clk_cnt}} 
add_wave -radix hex {{/iterator_tb/data_in_schedule}} 
add_wave -radix hex {{/iterator_tb/data_in_workvars}} 
add_wave -radix hex {{/iterator_tb/data_in_hashesin}} 
add_wave -radix bin {{/iterator_tb/hash_out0}} {{/iterator_tb/hash_out1}} {{/iterator_tb/hash_out2}} {{/iterator_tb/hash_out3}} {{/iterator_tb/hash_out4}} {{/iterator_tb/hash_out5}} {{/iterator_tb/hash_out6}} {{/iterator_tb/hash_out7}} 

run all
save_wave_config {./iterator_sim.wcfg}
