//iterator Test Harness
//


`timescale 1ns/100ps

module iterator_tb;
   parameter CLOCK_PERIOD     = 2;
   parameter RUN_TIME_CYCLES  = 100;
   parameter VEC_LENGTH       = 32;
   parameter BLK_LENGTH       = 512;
   parameter WORD_LENGTH      = 32;
   parameter NUM_WORDS        = 64;
   parameter NUM_STAGES       = 64;

   integer clk_cnt;

   //Inputs to MUT
   reg clk, rst;
   reg [WORD_LENGTH*NUM_WORDS-1:0] data_in_schedule; //2 blocks
   reg [WORD_LENGTH*8-1:0]         data_in_workvars; //2 blocks
   reg [WORD_LENGTH*8-1:0]         data_in_hashesin; //2 blocks

   //Outputs from MUT
   wire [WORD_LENGTH-1:0] hash_out0;
   wire [WORD_LENGTH-1:0] hash_out1;
   wire [WORD_LENGTH-1:0] hash_out2;
   wire [WORD_LENGTH-1:0] hash_out3;
   wire [WORD_LENGTH-1:0] hash_out4;
   wire [WORD_LENGTH-1:0] hash_out5;
   wire [WORD_LENGTH-1:0] hash_out6;
   wire [WORD_LENGTH-1:0] hash_out7;

   //Register Arrays to hold vector data
   reg [WORD_LENGTH-1:0] input_vector_schedule[1:128]; //2 blocks
   reg [WORD_LENGTH-1:0] input_vector_workvars[1:16];  //2 blocks
   reg [WORD_LENGTH-1:0] input_vector_hashesin[1:16];  //2 blocks
   reg [WORD_LENGTH-1:0] output_vector_hashout[0:16-1];

   ////////////////////////////////////////////////////////////////////
   //RTL MUT
   iterator mut(
      .clk(clk),
      .rst(rst),
      .msg_schedule_in(data_in_schedule),
      .working_vars_in(data_in_workvars),
      .hashes_in(data_in_hashesin),
      .hash_out0(hash_out0),
      .hash_out1(hash_out1),
      .hash_out2(hash_out2),
      .hash_out3(hash_out3),
      .hash_out4(hash_out4),
      .hash_out5(hash_out5),
      .hash_out6(hash_out6),
      .hash_out7(hash_out7)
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
      $readmemb("2_msgSchedule.txt", input_vector_schedule);
      $readmemb("2_varsinit.txt",    input_vector_workvars);
      $readmemb("1_hashes.txt",      input_vector_hashesin);
      $readmemb("3_hashout.txt",     output_vector_hashout);
   end

   always @(posedge clk) begin
      //Cycle through vectors
      if(clk_cnt == 1) begin
         data_in_schedule = {input_vector_schedule[64], input_vector_schedule[63], input_vector_schedule[62], input_vector_schedule[61], input_vector_schedule[60], input_vector_schedule[59], input_vector_schedule[58], input_vector_schedule[57],
                             input_vector_schedule[56], input_vector_schedule[55], input_vector_schedule[54], input_vector_schedule[53], input_vector_schedule[52], input_vector_schedule[51], input_vector_schedule[50], input_vector_schedule[49], 
                             input_vector_schedule[48], input_vector_schedule[47], input_vector_schedule[46], input_vector_schedule[45], input_vector_schedule[44], input_vector_schedule[43], input_vector_schedule[42], input_vector_schedule[41], 
                             input_vector_schedule[40], input_vector_schedule[39], input_vector_schedule[38], input_vector_schedule[37], input_vector_schedule[36], input_vector_schedule[35], input_vector_schedule[34], input_vector_schedule[33], 
                             input_vector_schedule[32], input_vector_schedule[31], input_vector_schedule[30], input_vector_schedule[29], input_vector_schedule[28], input_vector_schedule[27], input_vector_schedule[26], input_vector_schedule[25], 
                             input_vector_schedule[24], input_vector_schedule[23], input_vector_schedule[22], input_vector_schedule[21], input_vector_schedule[20], input_vector_schedule[19], input_vector_schedule[18], input_vector_schedule[17], 
                             input_vector_schedule[16], input_vector_schedule[15], input_vector_schedule[14], input_vector_schedule[13], input_vector_schedule[12], input_vector_schedule[11], input_vector_schedule[10], input_vector_schedule[9], 
                             input_vector_schedule[8], input_vector_schedule[7], input_vector_schedule[6], input_vector_schedule[5], input_vector_schedule[4], input_vector_schedule[3], input_vector_schedule[2], input_vector_schedule[1]};
         data_in_workvars = {input_vector_workvars[8], input_vector_workvars[7], input_vector_workvars[6], input_vector_workvars[5], 
                             input_vector_workvars[4], input_vector_workvars[3], input_vector_workvars[2], input_vector_workvars[1]};
         data_in_hashesin = {input_vector_hashesin[8], input_vector_hashesin[7], input_vector_hashesin[6], input_vector_hashesin[5], 
                             input_vector_hashesin[4], input_vector_hashesin[3], input_vector_hashesin[2], input_vector_hashesin[1]};
      end else if(clk_cnt == 2) begin
         data_in_schedule = {input_vector_schedule[128], input_vector_schedule[127], input_vector_schedule[126], input_vector_schedule[125], input_vector_schedule[124], input_vector_schedule[123], input_vector_schedule[122], input_vector_schedule[121], 
                             input_vector_schedule[120], input_vector_schedule[119], input_vector_schedule[118], input_vector_schedule[117], input_vector_schedule[116], input_vector_schedule[115], input_vector_schedule[114], input_vector_schedule[113], 
                             input_vector_schedule[112], input_vector_schedule[111], input_vector_schedule[110], input_vector_schedule[109], input_vector_schedule[108], input_vector_schedule[107], input_vector_schedule[106], input_vector_schedule[105], 
                             input_vector_schedule[104], input_vector_schedule[103], input_vector_schedule[102], input_vector_schedule[101], input_vector_schedule[100], input_vector_schedule[99], input_vector_schedule[98], input_vector_schedule[97], 
                             input_vector_schedule[96], input_vector_schedule[95], input_vector_schedule[94], input_vector_schedule[93], input_vector_schedule[92], input_vector_schedule[91], input_vector_schedule[90], input_vector_schedule[89], 
                             input_vector_schedule[88], input_vector_schedule[87], input_vector_schedule[86], input_vector_schedule[85], input_vector_schedule[84], input_vector_schedule[83], input_vector_schedule[82], input_vector_schedule[81], 
                             input_vector_schedule[80], input_vector_schedule[79], input_vector_schedule[78], input_vector_schedule[77], input_vector_schedule[76], input_vector_schedule[75], input_vector_schedule[74], input_vector_schedule[73], 
                             input_vector_schedule[72], input_vector_schedule[71], input_vector_schedule[70], input_vector_schedule[69], input_vector_schedule[68], input_vector_schedule[67], input_vector_schedule[66], input_vector_schedule[65]};
         data_in_workvars = {input_vector_workvars[16], input_vector_workvars[15], input_vector_workvars[14], input_vector_workvars[13], 
                             input_vector_workvars[12], input_vector_workvars[11], input_vector_workvars[10], input_vector_workvars[9]};
         data_in_hashesin = {input_vector_hashesin[16], input_vector_hashesin[15], input_vector_hashesin[14], input_vector_hashesin[13], 
                             input_vector_hashesin[12], input_vector_hashesin[11], input_vector_hashesin[10], input_vector_hashesin[9]};
      end
   end

   //Vector Checks
   always @(negedge clk) begin
      if(clk_cnt == 64) begin      
         if(output_vector_hashout[0] == hash_out0) 
               $display("Hash 0 Matches Expected!");
         else  $display("Hash 0 doesn't match. Truth: %b\t DUT: %b", output_vector_hashout[0], hash_out0);

         if(output_vector_hashout[1] == hash_out1) 
               $display("Hash 1 Matches Expected!");
         else  $display("Hash 1 doesn't match. Truth: %b\t DUT: %b", output_vector_hashout[1], hash_out1);

         if(output_vector_hashout[2] == hash_out2) 
               $display("Hash 2 Matches Expected!");
         else  $display("Hash 2 doesn't match. Truth: %b\t DUT: %b", output_vector_hashout[2], hash_out2);

         if(output_vector_hashout[3] == hash_out3) 
               $display("Hash 3 Matches Expected!");
         else  $display("Hash 3 doesn't match. Truth: %b\t DUT: %b", output_vector_hashout[3], hash_out3);

         if(output_vector_hashout[4] == hash_out4) 
               $display("Hash 4 Matches Expected!");
         else  $display("Hash 4 doesn't match. Truth: %b\t DUT: %b", output_vector_hashout[4], hash_out4);

         if(output_vector_hashout[5] == hash_out5) 
               $display("Hash 5 Matches Expected!");
         else  $display("Hash 5 doesn't match. Truth: %b\t DUT: %b", output_vector_hashout[5], hash_out5);

         if(output_vector_hashout[6] == hash_out6) 
               $display("Hash 6 Matches Expected!");
         else  $display("Hash 6 doesn't match. Truth: %b\t DUT: %b", output_vector_hashout[6], hash_out6);

         if(output_vector_hashout[7] == hash_out7) 
               $display("Hash 7 Matches Expected!");
         else  $display("Hash 7 doesn't match. Truth: %b\t DUT: %b", output_vector_hashout[7], hash_out7);
      end

      if(clk_cnt == 65) begin      
         if(output_vector_hashout[8] == hash_out0) 
               $display("Hash 0 Matches Expected!");
         else  $display("Hash 0 doesn't match. Truth: %b\t DUT: %b", output_vector_hashout[8], hash_out0);

         if(output_vector_hashout[9] == hash_out1) 
               $display("Hash 1 Matches Expected!");
         else  $display("Hash 1 doesn't match. Truth: %b\t DUT: %b", output_vector_hashout[9], hash_out1);

         if(output_vector_hashout[10] == hash_out2) 
               $display("Hash 2 Matches Expected!");
         else  $display("Hash 2 doesn't match. Truth: %b\t DUT: %b", output_vector_hashout[10], hash_out2);

         if(output_vector_hashout[11] == hash_out3) 
               $display("Hash 3 Matches Expected!");
         else  $display("Hash 3 doesn't match. Truth: %b\t DUT: %b", output_vector_hashout[11], hash_out3);

         if(output_vector_hashout[12] == hash_out4) 
               $display("Hash 4 Matches Expected!");
         else  $display("Hash 4 doesn't match. Truth: %b\t DUT: %b", output_vector_hashout[12], hash_out4);

         if(output_vector_hashout[13] == hash_out5) 
               $display("Hash 5 Matches Expected!");
         else  $display("Hash 5 doesn't match. Truth: %b\t DUT: %b", output_vector_hashout[13], hash_out5);

         if(output_vector_hashout[14] == hash_out6) 
               $display("Hash 6 Matches Expected!");
         else  $display("Hash 6 doesn't match. Truth: %b\t DUT: %b", output_vector_hashout[14], hash_out6);

         if(output_vector_hashout[15] == hash_out7) 
               $display("Hash 7 Matches Expected!");
         else  $display("Hash 7 doesn't match. Truth: %b\t DUT: %b", output_vector_hashout[15], hash_out7);
      end
   end
endmodule
