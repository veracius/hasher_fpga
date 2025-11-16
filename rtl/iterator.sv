//iterator
//Performs step 3 & 4 of the FIP 180-4 Section 6.2.2:
//Iterates the 8 working variables and 2 temporary variabes 64 times
//63 clock cycles delay

//V

import sha_pkg::*;
`define CalcMSb(t, offset) ((((t+offset)+1)*32)-1)
`define CalcLSb(t, offset) ((t+offset)*32)

module iterator
   #( parameter BLK_LENGTH  = 512,
      parameter WORD_LENGTH = 32,
      parameter NUM_WORDS   = 64,
      parameter NUM_STAGES  = 64)
   (  input clk, rst,
      input  [WORD_LENGTH*NUM_WORDS-1:0] msg_schedule_in,
      input  [WORD_LENGTH*8-1:0]         working_vars_in,
      input  [WORD_LENGTH*8-1:0]         hashes_in, //hash_0 is 32 LSbs
      output [WORD_LENGTH-1:0]           hash_out0,
      output [WORD_LENGTH-1:0]           hash_out1,
      output [WORD_LENGTH-1:0]           hash_out2,
      output [WORD_LENGTH-1:0]           hash_out3,
      output [WORD_LENGTH-1:0]           hash_out4,
      output [WORD_LENGTH-1:0]           hash_out5,
      output [WORD_LENGTH-1:0]           hash_out6,
      output [WORD_LENGTH-1:0]           hash_out7
   );

   //Variables for the K256 constants
   int  k_constants[64] = { 32'b01000010100010100010111110011000,
                              32'b01110001001101110100010010010001,
                              32'b10110101110000001111101111001111,
                              32'b11101001101101011101101110100101,
                              32'b00111001010101101100001001011011,
                              32'b01011001111100010001000111110001,
                              32'b10010010001111111000001010100100,
                              32'b10101011000111000101111011010101,
                              32'b11011000000001111010101010011000,
                              32'b00010010100000110101101100000001,
                              32'b00100100001100011000010110111110,
                              32'b01010101000011000111110111000011,
                              32'b01110010101111100101110101110100,
                              32'b10000000110111101011000111111110,
                              32'b10011011110111000000011010100111,
                              32'b11000001100110111111000101110100,
                              32'b11100100100110110110100111000001,
                              32'b11101111101111100100011110000110,
                              32'b00001111110000011001110111000110,
                              32'b00100100000011001010000111001100,
                              32'b00101101111010010010110001101111,
                              32'b01001010011101001000010010101010,
                              32'b01011100101100001010100111011100,
                              32'b01110110111110011000100011011010,
                              32'b10011000001111100101000101010010,
                              32'b10101000001100011100011001101101,
                              32'b10110000000000110010011111001000,
                              32'b10111111010110010111111111000111,
                              32'b11000110111000000000101111110011,
                              32'b11010101101001111001000101000111,
                              32'b00000110110010100110001101010001,
                              32'b00010100001010010010100101100111,
                              32'b00100111101101110000101010000101,
                              32'b00101110000110110010000100111000,
                              32'b01001101001011000110110111111100,
                              32'b01010011001110000000110100010011,
                              32'b01100101000010100111001101010100,
                              32'b01110110011010100000101010111011,
                              32'b10000001110000101100100100101110,
                              32'b10010010011100100010110010000101,
                              32'b10100010101111111110100010100001,
                              32'b10101000000110100110011001001011,
                              32'b11000010010010111000101101110000,
                              32'b11000111011011000101000110100011,
                              32'b11010001100100101110100000011001,
                              32'b11010110100110010000011000100100,
                              32'b11110100000011100011010110000101,
                              32'b00010000011010101010000001110000,
                              32'b00011001101001001100000100010110,
                              32'b00011110001101110110110000001000,
                              32'b00100111010010000111011101001100,
                              32'b00110100101100001011110010110101,
                              32'b00111001000111000000110010110011,
                              32'b01001110110110001010101001001010,
                              32'b01011011100111001100101001001111,
                              32'b01101000001011100110111111110011,
                              32'b01110100100011111000001011101110,
                              32'b01111000101001010110001101101111,
                              32'b10000100110010000111100000010100,
                              32'b10001100110001110000001000001000,
                              32'b10010000101111101111111111111010,
                              32'b10100100010100000110110011101011,
                              32'b10111110111110011010001111110111,
                              32'b11000110011100010111100011110010};

   //Skipped <generate>, need series of stages so data can flow through it
   reg [WORD_LENGTH*NUM_WORDS-1:0] schedule_stage_reg[0:NUM_STAGES-1];
   reg [WORD_LENGTH*8-1:0]         hashesin_stage_reg[0:NUM_STAGES-1];
   reg [WORD_LENGTH*8-1:0]         workvars_stage_reg[0:NUM_STAGES-1];

   //First stage is computed from values in the input busses
   always @(posedge clk) begin
      if(rst == 1'b1) begin
         schedule_stage_reg[0] <= 0;
         hashesin_stage_reg[0] <= 0;
         workvars_stage_reg[0] <= 0;
      end else begin
         //The message schedule and hashes get promulgated through unchanged
         schedule_stage_reg[0] <= msg_schedule_in;
         hashesin_stage_reg[0] <= hashes_in;

         //a <= T1+T2 <= (h+S1(e)+ch(e,f,g)+Kt+Wt) + (S0(a)+Maj(a,b,c))
         workvars_stage_reg[0][  0+:32] <= working_vars_in[224+:32] +
                                           BigSigma1(working_vars_in[128+:32]) +
                                           Ch(working_vars_in[128+:32], working_vars_in[160+:32], working_vars_in[192+:32])+
                                           k_constants[0] +
                                           msg_schedule_in[`CalcLSb(0,0)+:32] +
                                           (BigSigma0(working_vars_in[0+:32])) + //functions need to be automatic
                                           (Maj(working_vars_in[0+:32], working_vars_in[32+:32], working_vars_in[64+:32])); //Functions need to be automatic - still not working
         //b <= a_prev
         workvars_stage_reg[0][ 32+:32] <= working_vars_in[ 0+:32];
         //c <= b_prev
         workvars_stage_reg[0][ 64+:32] <= working_vars_in[32+:32];
         //d <= c_prev
         workvars_stage_reg[0][ 96+:32] <= working_vars_in[64+:32];
         //e <= d_prev + T1 <= d_prev + (h+S0(e)+ch(e,f,g)+Kt+Wt)
         workvars_stage_reg[0][128+:32] <= working_vars_in[96+:32] +
                                           working_vars_in[224+:32] +
                                           BigSigma1(working_vars_in[128+:32]) +
                                           Ch(working_vars_in[128+:32], working_vars_in[160+:32], working_vars_in[192+:32])+
                                           k_constants[0] +
                                           msg_schedule_in[`CalcLSb(0,0)+:32];
         //f <= e_prev
         workvars_stage_reg[0][160+:32] <= working_vars_in[128+:32];
         //g <= f_prev
         workvars_stage_reg[0][192+:32] <= working_vars_in[160+:32];
         //h <= g_prev
         workvars_stage_reg[0][224+:32] <= working_vars_in[192+:32];
      end
   end

   //Generate the next 63 stages for the datastream to iterate 64 times
   generate
      genvar stage;
      for(stage=1; stage<NUM_STAGES; stage=stage+1) begin: iterator_stage
         always @(posedge clk) begin
            if(rst == 1'b1) begin
               schedule_stage_reg[stage] <= 0;
               hashesin_stage_reg[stage] <= 0;
               workvars_stage_reg[stage] <= 0;
            end else begin
               //The message schedule and hashes get promulgated through unchanged
               schedule_stage_reg[stage] <= schedule_stage_reg[stage-1];
               hashesin_stage_reg[stage] <= hashesin_stage_reg[stage-1];

               //a <= T1+T2 <= (h+S0(e)+ch(e,f,g)+Kt_Wt) + (S0()a)+Maj(a,b,c))
               workvars_stage_reg[stage][  0+:32] <= workvars_stage_reg[stage-1][224+:32] +
                                                     BigSigma1(workvars_stage_reg[stage-1][128+:32]) +
                                                     Ch(workvars_stage_reg[stage-1][128+:32], workvars_stage_reg[stage-1][160+:32], workvars_stage_reg[stage-1][192+:32]) +
                                                     k_constants[stage] +
                                                     schedule_stage_reg[stage-1][`CalcLSb(stage,0)+:32] +
                                                     BigSigma0(workvars_stage_reg[stage-1][0+:32])+ 
                                                     Maj(workvars_stage_reg[stage-1][0+:32], workvars_stage_reg[stage-1][32+:32], workvars_stage_reg[stage-1][64+:32]); 
               //b <= a_prev
               workvars_stage_reg[stage][ 32+:32] <= workvars_stage_reg[stage-1][ 0+:32];
               //c <= b_prev
               workvars_stage_reg[stage][ 64+:32] <= workvars_stage_reg[stage-1][32+:32];
               //d <= c_prev
               workvars_stage_reg[stage][ 96+:32] <= workvars_stage_reg[stage-1][64+:32];
               //e <= d_prev + T1 <= d_prev + (h+S0(e)+ch(e,f,g)+Kt_Wt)
               workvars_stage_reg[stage][128+:32] <= workvars_stage_reg[stage-1][96+:32] +
                                                workvars_stage_reg[stage-1][224+:32] +
                                                BigSigma1(workvars_stage_reg[stage-1][128+:32]) +
                                                Ch(workvars_stage_reg[stage-1][128+:32], workvars_stage_reg[stage-1][160+:32], workvars_stage_reg[stage-1][192+:32])+
                                                k_constants[stage] +
                                                schedule_stage_reg[stage-1][`CalcLSb(stage,0)+:32];
               //f <= e_prev
               workvars_stage_reg[stage][160+:32] <= workvars_stage_reg[stage-1][128+:32];
               //g <= f_prev
               workvars_stage_reg[stage][192+:32] <= workvars_stage_reg[stage-1][160+:32];
               //h <= g_prev
               workvars_stage_reg[stage][224+:32] <= workvars_stage_reg[stage-1][192+:32];
            end
         end
      end
   endgenerate

   //Generate output hashes by mixing the final stage working variables and the hash values
   //This is step 4
   assign hash_out0 = workvars_stage_reg[63][  0+:32] + hashesin_stage_reg[63][  0+:32]; //a + prev_hash0
   assign hash_out1 = workvars_stage_reg[63][ 32+:32] + hashesin_stage_reg[63][ 32+:32]; //b + prev_hash1
   assign hash_out2 = workvars_stage_reg[63][ 64+:32] + hashesin_stage_reg[63][ 64+:32]; //c + prev_hash2
   assign hash_out3 = workvars_stage_reg[63][ 96+:32] + hashesin_stage_reg[63][ 96+:32]; //d + prev_hash3
   assign hash_out4 = workvars_stage_reg[63][128+:32] + hashesin_stage_reg[63][128+:32]; //e + prev_hash4
   assign hash_out5 = workvars_stage_reg[63][160+:32] + hashesin_stage_reg[63][160+:32]; //f + prev_hash5
   assign hash_out6 = workvars_stage_reg[63][192+:32] + hashesin_stage_reg[63][192+:32]; //g + prev_hash6
   assign hash_out7 = workvars_stage_reg[63][224+:32] + hashesin_stage_reg[63][224+:32]; //h + prev_hash7
   
endmodule