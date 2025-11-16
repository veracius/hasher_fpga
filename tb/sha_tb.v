//sha Test Harness

//112 clock cycles of latency (49+63); if clocked in on cycle 1 check on cycle 113


`timescale 1ns/100ps

module sha_tb;
   parameter CLOCK_PERIOD     = 2;
   parameter RUN_TIME_CYCLES  = 120;
   parameter VEC_LENGTH       = 32;
   parameter BLK_LENGTH       = 512;
   parameter HSH_LENGTH       = 32;
   parameter WORD_LENGTH = 32;

   integer clk_cnt;
   integer i;

   //Inputs to MUT
   reg clk, rst;
   reg [BLK_LENGTH-1:0]  dataIn;
   reg [WORD_LENGTH-1:0] hashIn[0:7];

   //Outputs from MUT
   wire [WORD_LENGTH-1:0] dataOut[0:7];

   //Register Arrays to hold vector data
   reg [0:BLK_LENGTH-1]  input_vector_blocks[1:2]; //bits are flipped in vector file
   reg [HSH_LENGTH-1:0]  input_hashes[0:16-1];
   reg [WORD_LENGTH-1:0] output_vector_hashout[0:16-1];
   
   ////////////////////////////////////////////////////////////////////
   //RTL MUT
   sha mut(
      .clk(  clk),
      .rst(  rst),
      .block(dataIn),
      .i_hash0(hashIn[0]),
      .i_hash1(hashIn[1]),
      .i_hash2(hashIn[2]),
      .i_hash3(hashIn[3]),
      .i_hash4(hashIn[4]),
      .i_hash5(hashIn[5]),
      .i_hash6(hashIn[6]),
      .i_hash7(hashIn[7]),
      .o_hash0(dataOut[0]),
      .o_hash1(dataOut[1]),
      .o_hash2(dataOut[2]),
      .o_hash3(dataOut[3]),
      .o_hash4(dataOut[4]),
      .o_hash5(dataOut[5]),
      .o_hash6(dataOut[6]),
      .o_hash7(dataOut[7])
   ); 

   //Create Clock
   initial begin 
      clk = 0;
      clk_cnt = 0;
   end
   always
      #(CLOCK_PERIOD/2) clk = !clk;
   always @(posedge clk) clk_cnt = clk_cnt+1;

   ////////////////////////////////////////////////////////////////////
   //Apply Stimulus to MUT
   initial begin
      //Setup and Hold Reset:
      rst = 0;
      #CLOCK_PERIOD rst = 1; //Active High
      #CLOCK_PERIOD rst = 0;
      clk_cnt = 0;

      #((RUN_TIME_CYCLES-1)*CLOCK_PERIOD) rst = 1;
      #(CLOCK_PERIOD);
      $stop;
   end

   //Apply Stimulus to MUT
   initial begin
      //Load vectors into memory
      $readmemb("1_blocks.txt",      input_vector_blocks);
      $readmemb("1_hashes.txt",      input_hashes);
      $readmemb("3_hashout.txt",     output_vector_hashout);
   end

   
   always @(posedge clk) begin
      //Cycle through vectors
      if(clk_cnt == 1) begin
         dataIn = input_vector_blocks[1];
         for(i=0; i<8; i=i+1) begin
            hashIn[i] = input_hashes[i];
         end
      end
   end
   
   //Vector Checks
   always @(negedge clk) begin
      if(clk_cnt == 113) begin
         if(output_vector_hashout[0] == dataOut[0]) 
               $display("Hash 0 Matches Expected!");
         else  $display("Hash 0 doesn't match. Truth: %b\t DUT: %b", output_vector_hashout[0], dataOut[0]);

         if(output_vector_hashout[1] == dataOut[1]) 
               $display("Hash 1 Matches Expected!");
         else  $display("Hash 1 doesn't match. Truth: %b\t DUT: %b", output_vector_hashout[1], dataOut[1]);

         if(output_vector_hashout[2] == dataOut[2]) 
               $display("Hash 2 Matches Expected!");
         else  $display("Hash 2 doesn't match. Truth: %b\t DUT: %b", output_vector_hashout[2], dataOut[2]);

         if(output_vector_hashout[3] == dataOut[3]) 
               $display("Hash 3 Matches Expected!");
         else  $display("Hash 3 doesn't match. Truth: %b\t DUT: %b", output_vector_hashout[3], dataOut[3]);

         if(output_vector_hashout[4] == dataOut[4]) 
               $display("Hash 4 Matches Expected!");
         else  $display("Hash 4 doesn't match. Truth: %b\t DUT: %b", output_vector_hashout[4], dataOut[4]);

         if(output_vector_hashout[5] == dataOut[5]) 
               $display("Hash 5 Matches Expected!");
         else  $display("Hash 5 doesn't match. Truth: %b\t DUT: %b", output_vector_hashout[5], dataOut[5]);

         if(output_vector_hashout[6] == dataOut[6]) 
               $display("Hash 6 Matches Expected!");
         else  $display("Hash 6 doesn't match. Truth: %b\t DUT: %b", output_vector_hashout[6], dataOut[6]);

         if(output_vector_hashout[7] == dataOut[7]) 
               $display("Hash 7 Matches Expected!");
         else  $display("Hash 7 doesn't match. Truth: %b\t DUT: %b", output_vector_hashout[7], dataOut[7]);
      end
   end
endmodule
