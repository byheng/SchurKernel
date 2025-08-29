//----------------------------------------------------------------------------------------
// File Name		      : lutram_syn.v
// Author		        	: Yihua Luo
// Description		    : Dual port lut ram, Synchronous.
// Revision History		: Two port sram model with one read port and one write port.
//											All signals are high active.
// Date        	Description
// 2025-03-20 	1.0, Initial release.
//----------------------------------------------------------------------------------------

`timescale 1ns/1ps

module lutram_syn #(
		parameter	NSIZE = 256,		// Depth of RAM
		parameter	DSIZE = 16,			// Width of RAM Data
		parameter	ASIZE = 8				// Width of RAM Address
)
(
		input              											clk,
		input              											wen,
		input 	[ASIZE-1:0] 										waddr,
		input 	[DSIZE-1:0] 										din,
		input              											ren,
		input 	[ASIZE-1:0] 										raddr,
		output	reg	[DSIZE-1:0] 								dout
);


(*ram_style="distributed"*)	reg 	[DSIZE-1:0] 													mem[0:NSIZE-1];

	always @(posedge clk)
	  if (wen)
	    mem[waddr] <= din;

	always @(posedge clk)
	  if (ren)
	    dout <= mem[raddr];

endmodule
