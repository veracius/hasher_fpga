//sha

//the sha implementation for a single word
//modules are registered on outputs, so not needed at top level

module sha
   #( parameter BLK_LENGTH  = 512,
      parameter WORD_LENGTH = 32,
      parameter NUM_WORDS   = 64,
      parameter HSH_LENGTH  = 32,
      parameter HSH_COUNT   =  8)
   (  input clk, rst,
      input  [BLK_LENGTH-1:0] block,
      input  [HSH_LENGTH-1:0] i_hash0,
      input  [HSH_LENGTH-1:0] i_hash1,
      input  [HSH_LENGTH-1:0] i_hash2,
      input  [HSH_LENGTH-1:0] i_hash3,
      input  [HSH_LENGTH-1:0] i_hash4,
      input  [HSH_LENGTH-1:0] i_hash5,
      input  [HSH_LENGTH-1:0] i_hash6,
      input  [HSH_LENGTH-1:0] i_hash7,
      output [HSH_LENGTH-1:0] o_hash0,
      output [HSH_LENGTH-1:0] o_hash1,
      output [HSH_LENGTH-1:0] o_hash2,
      output [HSH_LENGTH-1:0] o_hash3,
      output [HSH_LENGTH-1:0] o_hash4,
      output [HSH_LENGTH-1:0] o_hash5,
      output [HSH_LENGTH-1:0] o_hash6,
      output [HSH_LENGTH-1:0] o_hash7
   );

   wire [WORD_LENGTH*NUM_WORDS-1:0] s2i_schedule;
   wire [WORD_LENGTH*8-1:0]         s2i_workvars;

   scheduler sched(
      .clk(         clk),
      .rst(         rst),
      .msg_block(   block), //input 
      .hash0(       i_hash0), //input 
      .hash1(       i_hash1), //input 
      .hash2(       i_hash2), //input 
      .hash3(       i_hash3), //input 
      .hash4(       i_hash4), //input 
      .hash5(       i_hash5), //input 
      .hash6(       i_hash6), //input 
      .hash7(       i_hash7), //input 
      .msg_schedule(s2i_schedule), //output
      .working_vars(s2i_workvars)  //output
   );

   iterator iter_w1(
      .clk(            clk),
      .rst(            rst),   
      .msg_schedule_in(s2i_schedule), //input  
      .working_vars_in(s2i_workvars), //input  
      .hashes_in(      s2i_workvars),//{i_hash7, i_hash6, i_hash5, i_hash4, i_hash3, i_hash2, i_hash1, i_hash0}), //input  
      .hash_out0(      o_hash0), //output 
      .hash_out1(      o_hash1), //output 
      .hash_out2(      o_hash2), //output 
      .hash_out3(      o_hash3), //output 
      .hash_out4(      o_hash4), //output 
      .hash_out5(      o_hash5), //output 
      .hash_out6(      o_hash6), //output 
      .hash_out7(      o_hash7)  //output 
   );
endmodule