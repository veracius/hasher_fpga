#create_wave_config headerhash_sim.wcfg
remove_wave [get_waves *]
add_wave -radix bin {{/headerhash_tb/clk}} {{/headerhash_tb/rst}}
add_wave -radix dec {{/headerhash_tb/clk_cnt}} 
add_wave_divider HEADERHASH_IO
add_wave -radix hex {{/headerhash_tb/dataIn}} 
add_wave -radix hex {{/headerhash_tb/dataOut}} 
add_wave_divider SHA1_IO
add_wave -radix hex {{/headerhash_tb/mut/sha_w1/block}} 
add_wave -radix hex {{/headerhash_tb/mut/sha_w1/i_hash0}} {{/headerhash_tb/mut/sha_w1/i_hash1}} {{/headerhash_tb/mut/sha_w1/i_hash2}} {{/headerhash_tb/mut/sha_w1/i_hash3}} {{/headerhash_tb/mut/sha_w1/i_hash4}} {{/headerhash_tb/mut/sha_w1/i_hash5}} {{/headerhash_tb/mut/sha_w1/i_hash6}} {{/headerhash_tb/mut/sha_w1/i_hash7}} {{/headerhash_tb/mut/sha_w1/o_hash0}} {{/headerhash_tb/mut/sha_w1/o_hash1}} {{/headerhash_tb/mut/sha_w1/o_hash2}} {{/headerhash_tb/mut/sha_w1/o_hash3}} {{/headerhash_tb/mut/sha_w1/o_hash4}} {{/headerhash_tb/mut/sha_w1/o_hash5}} {{/headerhash_tb/mut/sha_w1/o_hash6}} {{/headerhash_tb/mut/sha_w1/o_hash7}} 
add_wave_divider SHA2_IO
add_wave -radix hex {{/headerhash_tb/mut/sha_w2/block}} 
add_wave -radix hex {{/headerhash_tb/mut/sha_w2/i_hash0}} {{/headerhash_tb/mut/sha_w2/i_hash1}} {{/headerhash_tb/mut/sha_w2/i_hash2}} {{/headerhash_tb/mut/sha_w2/i_hash3}} {{/headerhash_tb/mut/sha_w2/i_hash4}} {{/headerhash_tb/mut/sha_w2/i_hash5}} {{/headerhash_tb/mut/sha_w2/i_hash6}} {{/headerhash_tb/mut/sha_w2/i_hash7}} 
add_wave -radix hex {{/headerhash_tb/mut/sha_w2/o_hash0}} {{/headerhash_tb/mut/sha_w2/o_hash1}} {{/headerhash_tb/mut/sha_w2/o_hash2}} {{/headerhash_tb/mut/sha_w2/o_hash3}} {{/headerhash_tb/mut/sha_w2/o_hash4}} {{/headerhash_tb/mut/sha_w2/o_hash5}} {{/headerhash_tb/mut/sha_w2/o_hash6}} {{/headerhash_tb/mut/sha_w2/o_hash7}} 
add_wave_divider SHA3_IO
add_wave -radix hex {{/headerhash_tb/mut/second_sha/block}} 
add_wave -radix hex {{/headerhash_tb/mut/second_sha/i_hash0}} {{/headerhash_tb/mut/second_sha/i_hash1}} {{/headerhash_tb/mut/second_sha/i_hash2}} {{/headerhash_tb/mut/second_sha/i_hash3}} {{/headerhash_tb/mut/second_sha/i_hash4}} {{/headerhash_tb/mut/second_sha/i_hash5}} {{/headerhash_tb/mut/second_sha/i_hash6}} {{/headerhash_tb/mut/second_sha/i_hash7}} 
add_wave -radix hex {{/headerhash_tb/mut/second_sha/o_hash0}} {{/headerhash_tb/mut/second_sha/o_hash1}} {{/headerhash_tb/mut/second_sha/o_hash2}} {{/headerhash_tb/mut/second_sha/o_hash3}} {{/headerhash_tb/mut/second_sha/o_hash4}} {{/headerhash_tb/mut/second_sha/o_hash5}} {{/headerhash_tb/mut/second_sha/o_hash6}} {{/headerhash_tb/mut/second_sha/o_hash7}} 

add_wave_divider BLOCKFIFO
add_wave {{/headerhash_tb/mut/block2_fifo}} 

run all
save_wave_config {./headerhash_sim.wcfg}
