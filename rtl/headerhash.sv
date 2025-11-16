//headerhash
//Top level of the bitcoin header hash, which is two words consecutively hashed.
//Header needs to be hashed via SHA256 twice, the second operating on the results of the first.
//Module wraps around the preprocessor and two sha blocks for the first hash, and a third sha block for the second.

//Latency should be (preproc+sha+sha)+sha = 1?+(1+112+112)+112 = 338
// I think sha is actually 113?

//Output hash is flipped relative to other modules; instead of H0 being the LSBs, H0 is the MSBs
// H0||H1||H2||H3||H4||H5||H6||H7

module headerhash
   #( parameter MSG_LENGTH  = 640,
      parameter BLK_LENGTH  = 512,
      parameter WORD_LENGTH = 32,
      parameter NUM_WORDS   = 64,
      parameter HSH_LENGTH  = 32,
      parameter HSH_COUNT   =  8,
      parameter SHA_DELAY   = 113)
   (  input clk, rst,
      input  [MSG_LENGTH-1:0]    message,
      output [WORD_LENGTH*8-1:0] hash
   );

   //Preprocessor to SHA Modules (messages)
   wire [BLK_LENGTH-1:0] p2s1_block;
   wire [BLK_LENGTH-1:0] p2s2_block;
   //Preprocessor to SHA Module for Word 1 (hashes)
   wire [HSH_LENGTH-1:0] p2s1_hash0;
   wire [HSH_LENGTH-1:0] p2s1_hash1;
   wire [HSH_LENGTH-1:0] p2s1_hash2;
   wire [HSH_LENGTH-1:0] p2s1_hash3;
   wire [HSH_LENGTH-1:0] p2s1_hash4;
   wire [HSH_LENGTH-1:0] p2s1_hash5;
   wire [HSH_LENGTH-1:0] p2s1_hash6;
   wire [HSH_LENGTH-1:0] p2s1_hash7;
   //SHA Module W1 to SHA Module for Word 2 (hashes)
   wire [HSH_LENGTH-1:0] s1s2_hash0;
   wire [HSH_LENGTH-1:0] s1s2_hash1;
   wire [HSH_LENGTH-1:0] s1s2_hash2;
   wire [HSH_LENGTH-1:0] s1s2_hash3;
   wire [HSH_LENGTH-1:0] s1s2_hash4;
   wire [HSH_LENGTH-1:0] s1s2_hash5;
   wire [HSH_LENGTH-1:0] s1s2_hash6;
   wire [HSH_LENGTH-1:0] s1s2_hash7;
   //Output of First SHA becomes input of second SHA
   wire [HSH_LENGTH-1:0] s2s3_hash0;
   wire [HSH_LENGTH-1:0] s2s3_hash1;
   wire [HSH_LENGTH-1:0] s2s3_hash2;
   wire [HSH_LENGTH-1:0] s2s3_hash3;
   wire [HSH_LENGTH-1:0] s2s3_hash4;
   wire [HSH_LENGTH-1:0] s2s3_hash5;
   wire [HSH_LENGTH-1:0] s2s3_hash6;
   wire [HSH_LENGTH-1:0] s2s3_hash7;
   //Final hash is concantenated from SHA output hashes
   wire [HSH_LENGTH-1:0] o_hash0;
   wire [HSH_LENGTH-1:0] o_hash1;
   wire [HSH_LENGTH-1:0] o_hash2;
   wire [HSH_LENGTH-1:0] o_hash3;
   wire [HSH_LENGTH-1:0] o_hash4;
   wire [HSH_LENGTH-1:0] o_hash5;
   wire [HSH_LENGTH-1:0] o_hash6;
   wire [HSH_LENGTH-1:0] o_hash7;
   //Register block for FIFOing the block1 chunk to parallel the first sha stage
   reg [BLK_LENGTH-1:0] block2_fifo[1:SHA_DELAY];

   preprocessor preproc(
      .clk(     clk),        //input
      .rst(     rst),        //input
      .hash_clr(1'b0),       //input (debug)
      .message( message),    //input, flip endianness for hash
      .block0(  p2s1_block), //output 
      .block1(  p2s2_block), //output 
      .hash0(   p2s1_hash0), //output 
      .hash1(   p2s1_hash1), //output 
      .hash2(   p2s1_hash2), //output 
      .hash3(   p2s1_hash3), //output 
      .hash4(   p2s1_hash4), //output 
      .hash5(   p2s1_hash5), //output 
      .hash6(   p2s1_hash6), //output 
      .hash7(   p2s1_hash7)  //output 
   );

   sha sha_w1(
      .clk(    clk),        //input 
      .rst(    rst),        //input 
      .block(  p2s1_block), //input [BLK_LENGTH-1:0]
      .i_hash0(p2s1_hash0), //input [HSH_LENGTH-1:0]
      .i_hash1(p2s1_hash1), //input [HSH_LENGTH-1:0]
      .i_hash2(p2s1_hash2), //input [HSH_LENGTH-1:0]
      .i_hash3(p2s1_hash3), //input [HSH_LENGTH-1:0]
      .i_hash4(p2s1_hash4), //input [HSH_LENGTH-1:0]
      .i_hash5(p2s1_hash5), //input [HSH_LENGTH-1:0]
      .i_hash6(p2s1_hash6), //input [HSH_LENGTH-1:0]
      .i_hash7(p2s1_hash7), //input [HSH_LENGTH-1:0]
      .o_hash0(s1s2_hash0), //output[HSH_LENGTH-1:0]
      .o_hash1(s1s2_hash1), //output[HSH_LENGTH-1:0]
      .o_hash2(s1s2_hash2), //output[HSH_LENGTH-1:0]
      .o_hash3(s1s2_hash3), //output[HSH_LENGTH-1:0]
      .o_hash4(s1s2_hash4), //output[HSH_LENGTH-1:0]
      .o_hash5(s1s2_hash5), //output[HSH_LENGTH-1:0]
      .o_hash6(s1s2_hash6), //output[HSH_LENGTH-1:0]
      .o_hash7(s1s2_hash7)  //output[HSH_LENGTH-1:0]
   );

   //FIFO structure to delay block 2 so it arrives in time for the sha2 pipeline stage input
   always @(posedge clk) begin
      if(rst==1'b1) begin
         block2_fifo[1] <= 0;
      end else begin
         block2_fifo[1] <= p2s2_block;
      end
   end
   generate
      genvar t;
      for(t=2; t<=SHA_DELAY; t=t+1) begin
         always @(posedge clk) begin
            if(rst==1'b1) begin
               block2_fifo[t] <= 0;
            end else begin
               block2_fifo[t] <= block2_fifo[t-1];
            end
         end
      end
   endgenerate

   sha sha_w2(
      .clk(    clk),        //input 
      .rst(    rst),        //input 
      .block(  block2_fifo[SHA_DELAY]), //input [BLK_LENGTH-1:0]
      //.block(  p2s2_block), //input [BLK_LENGTH-1:0]
      .i_hash0(s1s2_hash0), //input [HSH_LENGTH-1:0]
      .i_hash1(s1s2_hash1), //input [HSH_LENGTH-1:0]
      .i_hash2(s1s2_hash2), //input [HSH_LENGTH-1:0]
      .i_hash3(s1s2_hash3), //input [HSH_LENGTH-1:0]
      .i_hash4(s1s2_hash4), //input [HSH_LENGTH-1:0]
      .i_hash5(s1s2_hash5), //input [HSH_LENGTH-1:0]
      .i_hash6(s1s2_hash6), //input [HSH_LENGTH-1:0]
      .i_hash7(s1s2_hash7), //input [HSH_LENGTH-1:0]
      .o_hash0(s2s3_hash0), //output[HSH_LENGTH-1:0]
      .o_hash1(s2s3_hash1), //output[HSH_LENGTH-1:0]
      .o_hash2(s2s3_hash2), //output[HSH_LENGTH-1:0]
      .o_hash3(s2s3_hash3), //output[HSH_LENGTH-1:0]
      .o_hash4(s2s3_hash4), //output[HSH_LENGTH-1:0]
      .o_hash5(s2s3_hash5), //output[HSH_LENGTH-1:0]
      .o_hash6(s2s3_hash6), //output[HSH_LENGTH-1:0]
      .o_hash7(s2s3_hash7)  //output[HSH_LENGTH-1:0]
   );

   //Bitcoin headers are hashed via SHA256 *twice*.
   //Second SHA hash uses the result of the first as input.
   sha second_sha(
      .clk(    clk),          //input 
      .rst(    rst),          //input 
      .block(  {s2s3_hash0, s2s3_hash1, s2s3_hash2, s2s3_hash3, s2s3_hash4, s2s3_hash5, s2s3_hash6, s2s3_hash7, 1'b1, 191'b0, 64'd256}),
      //.block({256'h1e9f14cdfc0460715fdcf127025349a0d034921e755dc8c3f462227312d672e7, 1'b1, 191'b0, 64'd256}),
      .i_hash0(32'h6a09e667), //First Stage uses fixed constants
      .i_hash1(32'hbb67ae85), //First Stage uses fixed constants
      .i_hash2(32'h3c6ef372), //First Stage uses fixed constants
      .i_hash3(32'ha54ff53a), //First Stage uses fixed constants
      .i_hash4(32'h510e527f), //First Stage uses fixed constants
      .i_hash5(32'h9b05688c), //First Stage uses fixed constants
      .i_hash6(32'h1f83d9ab), //First Stage uses fixed constants
      .i_hash7(32'h5be0cd19), //First Stage uses fixed constants
      .o_hash0(o_hash0),      //output[HSH_LENGTH-1:0]
      .o_hash1(o_hash1),      //output[HSH_LENGTH-1:0]   
      .o_hash2(o_hash2),      //output[HSH_LENGTH-1:0]
      .o_hash3(o_hash3),      //output[HSH_LENGTH-1:0]
      .o_hash4(o_hash4),      //output[HSH_LENGTH-1:0]
      .o_hash5(o_hash5),      //output[HSH_LENGTH-1:0]
      .o_hash6(o_hash6),      //output[HSH_LENGTH-1:0]
      .o_hash7(o_hash7)       //output[HSH_LENGTH-1:0]
   );

   //streaming operator (SV) to flip bits {>>n{reg}} n is the chunks to revers: 4 flips nibbles, 8 bytes, etc. (didn't work?)
   //>> does something, but doesn't look right
   assign hash = {<<8{o_hash0, o_hash1, o_hash2, o_hash3, o_hash4, o_hash5, o_hash6, o_hash7}}; //Concantenate the hashes then flip endianness
endmodule

