//headerhash Test Harness
//


`timescale 1ns/100ps

module headerhash_tb;
   parameter CLOCK_PERIOD     = 2;
   parameter LATENCY          = 339;  //Set LATENCY to match system, 112+112+112+1+...1+2? Not sure where three extra from
   parameter RUN_TIME_CYCLES  = 350; //RUN_TIME_CYCLES must exceed LATENCY for TB to work
   parameter NUM_IN_VECTORS   = 10;
   parameter NUM_OUT_VECTORS  = 10;
   parameter IN_VEC_LENGTH    = 640;
   parameter OUT_VEC_LENGTH   = 256;

   integer clk_cnt;
   integer i;

   //Inputs to MUT
   reg clk, rst;
   reg [IN_VEC_LENGTH-1:0]   dataIn;

   //Outputs from MUT
   wire [OUT_VEC_LENGTH-1:0] dataOut;

   //Register Arrays to hold vector data
   reg [IN_VEC_LENGTH-1:0]  input_vector[1:NUM_IN_VECTORS];
   reg [OUT_VEC_LENGTH-1:0] output_truth[1:NUM_OUT_VECTORS];

   ////////////////////////////////////////////////////////////////////
   //RTL MUT
   headerhash mut(
      .clk(    clk),
      .rst(    rst),
      .message(dataIn),
      .hash(   dataOut)
   );   

   //Create Clock
   initial begin
      clk     = 0;
      clk_cnt = 0;
   end
   always
      #(CLOCK_PERIOD/2) clk = !clk;
   always@(posedge clk)
      clk_cnt = clk_cnt+1;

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

   //Load Vectors into Memory
   initial begin
      //$readmemb("headerhash_vec.txt",   input_vector);
      //$readmemh("headerhash_truth.txt", output_truth);
      $readmemh("blockheaders.txt", input_vector);
      $readmemh("blockhashes.txt",  output_truth);
   end
   always @(posedge clk) begin
      //Cycle through vectors
      for(i=1; i<=NUM_IN_VECTORS; i=i+1) begin
         if(clk_cnt == i) begin
            dataIn = input_vector[i];
         end
      end
   end

   //Vector Checks
   always @(negedge clk) begin
      for(i=1; i<=NUM_IN_VECTORS; i=i+1) begin
         if(clk_cnt == i+LATENCY) begin
            if(output_truth[i] == dataOut) $display("Data %d Matches Expected!", i);
            else begin
               $display("Data %d doesn't match. \n\tTruth: %b\n\t DUT: %b", i, output_truth[i], dataOut);
            end
         end
      end
   end
endmodule
