//scheduler Test Harness
//


`timescale 1ns/100ps

module scheduler_tb;
   parameter CLOCK_PERIOD     = 2;
   parameter RUN_TIME_CYCLES  = 64;
   parameter BLK_LENGTH       = 512;
   parameter WORD_LENGTH      = 32;
   parameter NUM_WORDS        = 64;
   parameter SCHED_LENGTH     = WORD_LENGTH*NUM_WORDS;
   parameter NUM_VARS         = 8;
   integer clk_cnt;
   integer i, fp;
   
   //Inputs to MUT
   reg clk, rst;
   reg [BLK_LENGTH-1:0]  dataIn;

   //Outputs from MUT
   wire [SCHED_LENGTH-1:0]  dataOut;
   wire [WORD_LENGTH*8-1:0] varsOut;

   //Register Arrays to hold vector data
   reg [0:BLK_LENGTH-1]  input_vector[1:2];
   reg [0:WORD_LENGTH-1] output_vector[1:128];
   reg [WORD_LENGTH-1:0] output_vector_vars[1:16];

   ////////////////////////////////////////////////////////////////////
   //RTL MUT
   scheduler mut(
      .clk(         clk    ),
      .rst(         rst    ),
      .msg_block(   dataIn ),
      .hash0(  32'h6a09e667),
      .hash1(  32'hbb67ae85),
      .hash2(  32'h3c6ef372),
      .hash3(  32'ha54ff53a),
      .hash4(  32'h510e527f),
      .hash5(  32'h9b05688c),
      .hash6(  32'h1f83d9ab),
      .hash7(  32'h5be0cd19),
      .msg_schedule(dataOut),
      .working_vars(varsOut)
   );   

   //Create Clock
   initial clk = 0;
   always
      #(CLOCK_PERIOD/2) clk = !clk;
   initial clk_cnt = 0;
   always @(posedge clk) begin
      clk_cnt = clk_cnt + 1;
      #1
      if(clk_cnt == 49) begin
         for(i=0; i<NUM_WORDS; i=i+1) begin
            if(dataOut[i*32 +: 32] == output_vector[i+1]) $display("Block %d Matches Expected!", i);
            else begin
               $display("Block %d doesn't match.", i);
               $display("\t Truth: %b", output_vector[i+1]);
               $display("\t Egest: %b", dataOut[i*32 +: 32]);
            end
            $fdisplay(fp, "%b", dataOut[i*32 +: 32]);
         end

         $display("");
         $fdisplay(fp, "");

         for(i=0; i<NUM_VARS; i=i+1) begin
            if(varsOut[i*32 +:WORD_LENGTH] == output_vector_vars[i+1]) $display("Working Var %d Matches Expected.", i);
            else begin
               $display("Working Var %d doesn't match.", i);
               $display("\t Truth: %b", output_vector_vars[i+1]);
               $display("\t Egest: %b", varsOut[i*32 +: 32]);
            end
            $fdisplay(fp, "%b", varsOut[i*32 +: 32]);
         end
      end
   end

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
      #CLOCK_PERIOD;

      $stop;
   end
   
   //Record output to file
   initial begin
      fp = $fopen("ScheduleEgest.txt", "w");
      if(fp == 0) begin
         $display("Failed to open file for writing");
         $stop;
      end
      $fdisplay(fp, "opened file for writing");
      #(RUN_TIME_CYCLES*CLOCK_PERIOD);
      $fclose(fp);
   end

   //Apply Stimulus to MUT
   initial begin
      //Load vectors into memory
      $readmemb("1_blocks.txt", input_vector);
      $readmemb("2_msgSchedule.txt", output_vector);
      $readmemb("2_varsinit.txt", output_vector_vars);

      //Setup and Hold Reset:
      rst = 0;
      #CLOCK_PERIOD rst = 1; //Active High Reset
      #CLOCK_PERIOD rst = 0;

      //Cycle through vectors
      dataIn[BLK_LENGTH-1:0] = input_vector[1][0:BLK_LENGTH-1];
   end
endmodule
