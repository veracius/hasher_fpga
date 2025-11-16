#!/bin/bash

echo "//$1 Test Harness" >> ./tb/$1_tb.v
echo "//" >> ./tb/$1_tb.v
echo "" >> ./tb/$1_tb.v

echo "" >> ./tb/$1_tb.v
echo "\`timeunit      1ns" >> ./tb/$1_tb.v
echo "\`timeprecision 100ps" >> ./tb/$1_tb.v
echo "" >> ./tb/$1_tb.v
echo "module $1_tb;" >> ./tb/$1_tb.v
echo "   parameter CLOCK_PERIOD     = 2;" >> ./tb/$1_tb.v
echo "   parameter LATENCY          = 1;  //Set LATENCY to match system" >> ./tb/$1_tb.v
echo "   parameter RUN_TIME_CYCLES  = 25; //RUN_TIME_CYCLES must exceed LATENCY for TB to work" >> ./tb/$1_tb.v
echo "   parameter NUM_IN_VECTORS   = 1;" >> ./tb/$1_tb.v
echo "   parameter NUM_OUT_VECTORS  = 1;" >> ./tb/$1_tb.v
echo "   parameter IN_VEC_LENGTH    = 32;" >> ./tb/$1_tb.v
echo "   parameter OUT_VEC_LENGTH   = 32;" >> ./tb/$1_tb.v
echo "" >> ./tb/$1_tb.v
echo "   integer clk_cnt;" >> ./tb/$1_tb.v
echo "   integer i;" >> ./tb/$1_tb.v
echo "" >> ./tb/$1_tb.v
echo "   //Inputs to MUT" >> ./tb/$1_tb.v
echo "   reg clk, rst;" >> ./tb/$1_tb.v
echo "   reg [IN_VEC_LENGTH-1:0]   dataIn;" >> ./tb/$1_tb.v
echo "" >> ./tb/$1_tb.v
echo "   //Outputs from MUT" >> ./tb/$1_tb.v
echo "   wire [OUT_VEC_LENGTH-1:0] dataOut;" >> ./tb/$1_tb.v
echo "" >> ./tb/$1_tb.v
echo "   //Register Arrays to hold vector data" >> ./tb/$1_tb.v
echo "   reg [IN_VEC_LENGTH-1:0]  input_vector[1:NUM_IN_VECTORS];" >> ./tb/$1_tb.v
echo "   reg [OUT_VEC_LENGTH-1:0] output_truth[1:NUM_OUT_VECTORS];" >> ./tb/$1_tb.v
echo "" >> ./tb/$1_tb.v
echo "   ////////////////////////////////////////////////////////////////////" >> ./tb/$1_tb.v
echo "   //RTL MUT" >> ./tb/$1_tb.v
echo "   $1 mut(" >> ./tb/$1_tb.v
echo "      .clk(clk)," >> ./tb/$1_tb.v
echo "      .rst(rst)," >> ./tb/$1_tb.v
echo "   );   " >> ./tb/$1_tb.v
echo "" >> ./tb/$1_tb.v
echo "   //Create Clock" >> ./tb/$1_tb.v
echo "   initial begin"  >> ./tb/$1_tb.v
echo "      clk     = 0;" >> ./tb/$1_tb.v
echo "      clk_cnt = 0;" >> ./tb/$1_tb.v
echo "   end" >> ./tb/$1_tb.v
echo "   always" >> ./tb/$1_tb.v
echo "      #(CLOCK_PERIOD/2) clk = !clk;" >> ./tb/$1_tb.v
echo "   always@(posedge clk)" >> ./tb/$1_tb.v
echo "      clk_cnt = clk_cnt+1;" >> ./tb/$1_tb.v
echo "" >> ./tb/$1_tb.v
echo "   ////////////////////////////////////////////////////////////////////" >> ./tb/$1_tb.v
echo "   //Apply Stimulus to MUT" >> ./tb/$1_tb.v
echo "   initial begin" >> ./tb/$1_tb.v
echo "      //Setup and Hold Reset:" >> ./tb/$1_tb.v
echo "      rst = 0;" >> ./tb/$1_tb.v
echo "      #CLOCK_PERIOD rst = 1; //Active High" >> ./tb/$1_tb.v
echo "      #CLOCK_PERIOD rst = 0;" >> ./tb/$1_tb.v
echo "      clk_cnt = 0;" >> ./tb/$1_tb.v
echo "" >> ./tb/$1_tb.v
echo "      #((RUN_TIME_CYCLES-1)*CLOCK_PERIOD) rst = 1;" >> ./tb/$1_tb.v
echo "      #(CLOCK_PERIOD);" >> ./tb/$1_tb.v
echo "      \$stop;" >> ./tb/$1_tb.v
echo "   end" >> ./tb/$1_tb.v
echo "" >> ./tb/$1_tb.v
echo "   //Load Vectors into Memory" >> ./tb/$1_tb.v
echo "   initial begin" >> ./tb/$1_tb.v
echo "      \$readmemb(\"$1_vec.txt\",   input_vector);" >> ./tb/$1_tb.v
echo "      \$readmemb(\"$1_truth.txt\", output_truth);" >> ./tb/$1_tb.v
echo "   end" >> ./tb/$1_tb.v
echo "   always @(posedge clk) begin" >> ./tb/$1_tb.v
echo "      //Cycle through vectors" >> ./tb/$1_tb.v
echo "      if(clk_cnt == 1) begin" >> ./tb/$1_tb.v
echo "         dataIn = input_vector[1];" >> ./tb/$1_tb.v
echo "      end" >> ./tb/$1_tb.v
echo "   end" >> ./tb/$1_tb.v
echo "" >> ./tb/$1_tb.v
echo "   //Vector Checks" >> ./tb/$1_tb.v
echo "   always @(negedge clk) begin" >> ./tb/$1_tb.v
echo "      if(clk_cnt == 1+LATENCY) begin" >> ./tb/$1_tb.v
echo "	      if(output_truth[0] == dataOut) \$display("Data 0 Matches Expected!");" >> ./tb/$1_tb.v
echo "         else begin" >> ./tb/$1_tb.v
echo "            \$display(\"Data 0 doesn't match. \n\tTruth: %b\n\t DUT: %b\", output_truth[1], dataOut);" >> ./tb/$1_tb.v
echo "         end" >> ./tb/$1_tb.v
echo "      end" >> ./tb/$1_tb.v
echo "   end" >> ./tb/$1_tb.v
echo "endmodule" >> ./tb/$1_tb.v
