//Preprocessor Test Harness
//V

`timescale 1ns/100ps

module preprocessor_tb;
   parameter CLOCK_PERIOD = 2;
   parameter RUN_TIME_CYCLES   = 25;
   parameter MSG_LENGTH = 640;
   parameter BLK_LENGTH = 512;
   parameter HSH_LENGTH =  32;
   parameter HSH_COUNT  =   8;

   //Inputs to MUT
   reg clk, rst;
   reg [MSG_LENGTH-1:0]  dataIn;

   //Outputs from MUT
   wire [BLK_LENGTH-1:0] block0;
   wire [BLK_LENGTH-1:0] block1;
   wire [HSH_LENGTH-1:0] hash0;
   wire [HSH_LENGTH-1:0] hash1;
   wire [HSH_LENGTH-1:0] hash2;
   wire [HSH_LENGTH-1:0] hash3;
   wire [HSH_LENGTH-1:0] hash4;
   wire [HSH_LENGTH-1:0] hash5;
   wire [HSH_LENGTH-1:0] hash6;
   wire [HSH_LENGTH-1:0] hash7;

   //Register Arrays to hold vector data
   reg [0:MSG_LENGTH-1] message_vector[1:1];
   reg [BLK_LENGTH-1:0] block_truth[0:1];

   ////////////////////////////////////////////////////////////////////
   //RTL MUT
   preprocessor mut(
      .clk(clk),
      .rst(rst),
      .hash_clr(rst),
      .message(dataIn),
      .block0(block0),
      .block1(block1),
      .hash0(hash0),
      .hash1(hash1),
      .hash2(hash2),
      .hash3(hash3),
      .hash4(hash4),
      .hash5(hash5),
      .hash6(hash6),
      .hash7(hash7)
   );   

   //Create Clock
   initial clk = 0;
   always
      #(CLOCK_PERIOD/2) clk = !clk;

   ////////////////////////////////////////////////////////////////////
   //Apply Stimulus to MUT
   initial begin
      //Setup and Hold Reset:
      rst =0;
      #CLOCK_PERIOD rst = 1; //Active High
      #CLOCK_PERIOD rst = 0;

      #((RUN_TIME_CYCLES-1)*CLOCK_PERIOD) rst = 1;
      #(CLOCK_PERIOD);
      $stop;
   end

   //Apply Stimulus to MUT
   initial begin
      //Load vectors into memory
      $readmemb("message.txt", message_vector);
      $readmemb("1_blocks.txt", block_truth);

      //Setup and Hold Reset:
      rst = 0;
      #CLOCK_PERIOD rst = 1; //Active High Reset
      #CLOCK_PERIOD rst = 0;

      //Cycle through vectors
      dataIn[MSG_LENGTH-1:0] = message_vector[1][0:MSG_LENGTH-1];
      
      #CLOCK_PERIOD;
      if(block_truth[0] == block0) $display("Block 0 Matches Expected!");
      else begin
         $display("Block 0 doesn't match.");
         $display("HDL:  %b", block0);
         $display("Code: %b", block_truth[0]);
      end
      if(block_truth[1] == block1) $display("Block 1 Matches Expected!");
      else begin
         $display("Block 1 doesn't match.");
         $display("HDL:  %b", block1);
         $display("Code: %b", block_truth[1]);
      end
   end
endmodule
