//Scheduler
//Generates 64x 32-bit words to use for message generation;
//First 16 are message, last 48 are generated from first 16.
//Chose to write to maximize pipelining; expands register sizes.
//49 (48?) clk cycle delay (first 16 words are 1 CLK, next 48 are 1 CLK each)

//Also computes then stages the 8 working variables in parallel to the schedule.
//These are set to the previous blocks final hash values (or the initial hash values).
//{h, g, f, e, d, c, b, a}, each 32 bits

//Performs step 1 & 2 of the FIP 180-4 Section 6.2.2:

//FF

`timescale 1ns/100ps
import sha_pkg::*;
`define CalcMSb(t, offset) ((((t+offset)+1)*32)-1)
`define CalcLSb(t, offset) ((t+offset)*32)

module scheduler
   #( parameter BLK_LENGTH  = 512,
      parameter WORD_LENGTH = 32,
      parameter NUM_WORDS   = 64)
   (  input clk, rst,
      input  [BLK_LENGTH-1:0] msg_block,
      input  [WORD_LENGTH-1:0] hash0,
      input  [WORD_LENGTH-1:0] hash1,
      input  [WORD_LENGTH-1:0] hash2,
      input  [WORD_LENGTH-1:0] hash3,
      input  [WORD_LENGTH-1:0] hash4,
      input  [WORD_LENGTH-1:0] hash5,
      input  [WORD_LENGTH-1:0] hash6,
      input  [WORD_LENGTH-1:0] hash7,
      output [WORD_LENGTH*NUM_WORDS-1:0] msg_schedule, //combine into a single bus for simplicity's sake
      output [WORD_LENGTH*8-1:0]         working_vars
   );
   
   //Script generated register definitions. Skipped <generate>, didn't seem applicable for my application
   //hopefully doesn't infer a 2d memory but 48 separate 32bit regs
   reg [WORD_LENGTH*NUM_WORDS-1:0] sched_stage_reg[15:63];
   reg [WORD_LENGTH*8-1:0]         working_var_reg[15:63];

   //Assign first register stage the block input bits (from preprocessor)
   always @(posedge clk) begin: scheduler_stage_0to15
      if(rst == 1'b1) begin
         sched_stage_reg[15] <= 0;
      end else begin
         sched_stage_reg[15][WORD_LENGTH*NUM_WORDS-BLK_LENGTH-1:BLK_LENGTH] <= 0;
         for(integer t=BLK_LENGTH; t>0; t=t-WORD_LENGTH) begin
            sched_stage_reg[15][BLK_LENGTH-t +: WORD_LENGTH] <= msg_block[t-1 -: WORD_LENGTH];
         end
      end
   end

   //Calculate working variables initial values, and store in first register stage
   always @(posedge clk) begin: calc_working_vars
      if(rst == 1'b1) begin
         working_var_reg[15] <= 0;
      end else begin
         working_var_reg[15] <= {hash7, hash6, hash5, hash4, hash3, hash2, hash1, hash0};
      end
   end


   //Generate the next 48 register stages using the previous stage as input
   generate
      genvar t;
      for(t=16; t<NUM_WORDS; t=t+1) begin: scheduler_stage_t
         always @(posedge clk) begin
            if(rst == 1'b1) begin
               sched_stage_reg[t] <= 0;
            end else begin
               if(t < NUM_WORDS-1) begin
                  sched_stage_reg[t][`CalcMSb(t,0)+1 +: (WORD_LENGTH*NUM_WORDS-1-`CalcMSb(t,0))] <= 0; //Written this way for clarity
               end
               sched_stage_reg[t][`CalcLSb(t,0)   +: 32           ] <= SmallSigma1(sched_stage_reg[t-1][`CalcLSb(t,  -2) +: 32]) + 
                                                                                  (sched_stage_reg[t-1][`CalcLSb(t,  -7) +: 32]) +
                                                                       SmallSigma0(sched_stage_reg[t-1][`CalcLSb(t, -15) +: 32]) +  
                                                                                  (sched_stage_reg[t-1][`CalcLSb(t, -16) +: 32]);
               sched_stage_reg[t][0              +: `CalcLSb(t, 0)] <= sched_stage_reg[t-1][0 +: `CalcLSb(t, 0)];
            end
         end
         
         //Generate staging registers so hash values parallel schedule computation.
         always @(posedge clk) begin
            if(rst == 1'b1) begin
               working_var_reg[t] <= 0;
            end else begin
               working_var_reg[t] <= working_var_reg[t-1];
            end
         end
      end
   endgenerate

   assign msg_schedule = sched_stage_reg[63];
   assign working_vars = working_var_reg[63];
endmodule
