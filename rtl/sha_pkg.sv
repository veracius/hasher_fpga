package sha_pkg;

   function automatic [31:0] ROTR(input [31:0] x, input integer n);
      begin
         ROTR = (x>>n) | (x << 32-n);
      end
   endfunction

   function automatic [31:0] ROTL(input [31:0] x, input integer n);
       begin
         ROTL = (x<<n) | (x>>32-n);
      end
   endfunction

   function automatic [31:0] Ch(input [31:0] x, y, z);
       begin
         Ch = (x&y)^(~x&z);
      end
   endfunction

   function automatic [31:0] Maj(input [31:0] x, y, z);
       begin
         Maj = (x&y)^(x&z)^(y&z);
      end
   endfunction

   function automatic [31:0] BigSigma0([31:0] x);
       begin
         BigSigma0 = ROTR(x, 2) ^ ROTR(x, 13) ^ ROTR(x, 22);
      end
   endfunction

   function automatic [31:0] BigSigma1([31:0] x);
      begin
         BigSigma1 = ROTR(x, 6) ^ ROTR(x, 11) ^ ROTR(x, 25);   
      end
   endfunction

   function automatic [31:0] SmallSigma0([31:0] x);
       begin
         SmallSigma0 = ROTR(x, 7) ^ ROTR(x, 18) ^ (x>>3);
      end
   endfunction

   function automatic [31:0] SmallSigma1([31:0] x);
       begin
         SmallSigma1 = ROTR(x, 17) ^ ROTR(x, 19) ^ (x>>10);
      end
   endfunction
endpackage