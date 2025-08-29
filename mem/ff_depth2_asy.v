//----------------------------------------------------------------------------------------
// File Name		      : ff_depth2_asy.v
// Author		        	: Yihua Luo
// Description		    : Flip-Flop ram, depth=2, Asynchronous.
// Revision History		: Two port sram model with one read port and one write port.
//											All signals are high active.
// Date        	Description
// 2025-03-20 	1.0, Initial release.
//----------------------------------------------------------------------------------------

`timescale 1ns/1ps

module ff_depth2_asy #(
		parameter	DSIZE = 16,			// Width of RAM Data
		parameter	ASIZE = 8				// Width of RAM Address
)
(
		input              											wr_clk,
		input              											wen,
		input 	[ASIZE-1:0] 										waddr,
		input 	[DSIZE-1:0] 										din,
		input             											rd_clk,
		input              											ren,
		input 	[ASIZE-1:0] 										raddr,
		output	reg	[DSIZE-1:0] 								dout
);


	reg 	[DSIZE-1:0] 													mem0,mem1;
	wire	[DSIZE-1:0] 													mem_rd;

	always @(posedge wr_clk)
	  if (wen & !waddr)
	    mem0 <= din;

	always @(posedge wr_clk)
	  if (wen &  waddr)
	    mem1 <= din;

	assign	mem_rd = !raddr ? mem0 : mem1;

	always @(posedge rd_clk)
	  if (ren)
	    dout <= mem_rd;

endmodule
