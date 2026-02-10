module Sign_Extend (In, ImmSrc, Imm_Ext);
    input  [31:0] In;
    input  [1:0]  ImmSrc;
    output [31:0] Imm_Ext;

    // I-type
    wire [31:0] imm_i = {{20{In[31]}}, In[31:20]};

    // S-type
    wire [31:0] imm_s = {{20{In[31]}}, In[31:25], In[11:7]};

    // B-type (branch)
    wire [31:0] imm_b = {{19{In[31]}}, In[31], In[7], In[30:25], In[11:8], 1'b0};

    assign Imm_Ext = (ImmSrc == 2'b00) ? imm_i :
                     (ImmSrc == 2'b01) ? imm_s :
                     (ImmSrc == 2'b10) ? imm_b :
                                         32'h00000000;

endmodule
