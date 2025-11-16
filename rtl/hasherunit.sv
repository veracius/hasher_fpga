//Hasher Unit
//Contains the headerhash top level hash (x2) block used to perform the actual header computation,
//As well as the surrounding logic to automatically add the nonce, check the output against the
//target (& store the target/generate nonce&success flag on success), and the control logic to orchestrate
//the entire thing.

module hasherunit
   #( parameter START_NONCE = 0,
      parameter END_NONCE   = 32'hFFFFFFFF,
      parameter MSG_LENGTH  = 640,
      parameter WORD_LENGTH = 32)
   (  input clk, rst,
      input run, restart,
      input [MSG_LENGTH-32-1:0] header,
      output success,
      output [WORD_LENGTH*8-1:0] hash,
      output [0+:32] nonce
   );

   //Internal Variables
   integer nonce_value;

   //Internal Registers
   reg [MSG_LENGTH-1:0] message_reg;
   reg exhausted_nonces_flag;

   //Internal Wires
   wire restart_flag;
   wire increment_nonce_flag;
   wire [WORD_LENGTH*8-1:0] headerhash_egest;


   ////////////////////////////////////////////////////////////////////////////
   // REGISTERS

   //Nonce Counter
   always @(posedge clk) begin
      if(rst == 1'b1) begin
         nonce_value <= 0;
         exhausted_nonces_flag <= 0;
      end else begin
         if(restart_flag) begin
            exhausted_nonces_flag <= 0;
            nonce_value <= START_NONCE;
         end else if((nonce_value < END_NONCE) && increment_nonce_flag) begin
            exhausted_nonces_flag <= 0;
            nonce_value <= nonce_value + 1;
         end else begin
            exhausted_nonces_flag <= 1;
            nonce_value <= nonce_value;
         end
      end
   end

   //Message (header + nonce)
   always @(posedge clk) begin
      if(rst == 1'b1) begin
         message_reg <= 0;
      end else begin
         message_reg[MSG_LENGTH-1:32] <= header;
         message_reg[31:0] <= {<<8{nonce_value}}; //Should use streaming operator to unpack bits into reverse byte
      end
   end


   ////////////////////////////////////////////////////////////////////////////
   // MODULES
   
   //HeaderHash Module
   headerhash headerhash_inst(
      .clk(clk),
      .rst(rst),
      .message(message_reg),
      .hash(headerhash_egest)
   );

   //Hash Verifier