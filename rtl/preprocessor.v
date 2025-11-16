//SHA 256 Preprocessing module takes the 80B message and converts the data into two 512-bit messages
//Also generates the initial has values H_0 through H_7 (first 32 bits of fracional parts of square
//roots of first 8 prime numbers)
//V, FF

//Latency should be 1 clock cycle

`timescale 1ns/100ps

module preprocessor
   #( parameter MSG_LENGTH = 640, //80B bitcoin header
      parameter BLK_LENGTH = 512, //16x32b words
      parameter HSH_LENGTH =  32, //Hash Word is 32 bits
      parameter HSH_COUNT  =   8) //SHA256 has 8 Hash Words
    ( input clk, rst, hash_clr,   //hash_clr sets hash values to 0; for debugging
      input  [MSG_LENGTH-1:0] message,
      output [BLK_LENGTH-1:0] block0,
      output [BLK_LENGTH-1:0] block1,
      output [HSH_LENGTH-1:0] hash0,
      output [HSH_LENGTH-1:0] hash1,
      output [HSH_LENGTH-1:0] hash2,
      output [HSH_LENGTH-1:0] hash3,
      output [HSH_LENGTH-1:0] hash4,
      output [HSH_LENGTH-1:0] hash5,
      output [HSH_LENGTH-1:0] hash6,
      output [HSH_LENGTH-1:0] hash7
   );

   reg [BLK_LENGTH-1:0] block0_reg;
   reg [BLK_LENGTH-1:0] block1_reg;
   reg [HSH_LENGTH-1:0] hashes_reg[HSH_COUNT -1:0];

   always @(posedge clk) begin: message_parsing_proc
      if(rst == 1'b1) begin
         block0_reg <= {BLK_LENGTH{1'b0}};
         block1_reg <= {BLK_LENGTH{1'b0}};
      end else begin
         block0_reg <= message[MSG_LENGTH-1:MSG_LENGTH-BLK_LENGTH];
         block1_reg <= {message[BLK_LENGTH-1:0], 1'b1, 319'd0, 64'd640};
      end
   end

   integer i;
   always @(posedge clk) begin: hash_init_proc
      if(hash_clr == 1'b1) begin
         for(i=0; i<HSH_COUNT; i=i+1) begin
            hashes_reg[i] <= {HSH_LENGTH{1'b0}};
         end
      end else begin
         hashes_reg[0] <= 32'h6a09e667;
         hashes_reg[1] <= 32'hbb67ae85;
         hashes_reg[2] <= 32'h3c6ef372;
         hashes_reg[3] <= 32'ha54ff53a;
         hashes_reg[4] <= 32'h510e527f;
         hashes_reg[5] <= 32'h9b05688c;
         hashes_reg[6] <= 32'h1f83d9ab;
         hashes_reg[7] <= 32'h5be0cd19;
      end
   end

   //Assign registers to output nets
   assign block0  = block0_reg;
   assign block1  = block1_reg;
   assign hash0 = hashes_reg[0];
   assign hash1 = hashes_reg[1];
   assign hash2 = hashes_reg[2];
   assign hash3 = hashes_reg[3];
   assign hash4 = hashes_reg[4];
   assign hash5 = hashes_reg[5];
   assign hash6 = hashes_reg[6];
   assign hash7 = hashes_reg[7];
endmodule
