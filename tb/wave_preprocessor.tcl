add_wave -radix bin {{/preprocessor_tb/clk}} {{/preprocessor_tb/rst}} 
add_wave -radix hex {{/preprocessor_tb/dataIn}} {{/preprocessor_tb/block0}} {{/preprocessor_tb/block1}} {{/preprocessor_tb/hash0}} {{/preprocessor_tb/hash1}} {{/preprocessor_tb/hash2}} {{/preprocessor_tb/hash3}} {{/preprocessor_tb/hash4}} {{/preprocessor_tb/hash5}} {{/preprocessor_tb/hash6}} {{/preprocessor_tb/hash7}}
run all
save_wave_config {./preprocessor_sim.wcfg}