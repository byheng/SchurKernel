//----------------------------------------------------------------------------------------
// File Name		      : sfifo_s1_bram.v
// Author		        	: Yihua Luo
// Description		    : Synchronous FIFO, first word fall through mode, implemented by block ram.
// Revision History		: 
// Date        	Description
// 2025-03-20 	1.0, Initial release.
//----------------------------------------------------------------------------------------

`timescale 1ns/1ps

module sfifo_s1_bram #(
		parameter DSIZE = 16,			// Width of FIFO Data
		parameter	ASIZE = 8				// Width of RAM Address
)
(
		input             											clk,
		input             											srst,
		input             											wr_en,
		input 	[DSIZE-1:0]  										din,
		output 			         										full,
		input              											rd_en,
		output	[DSIZE-1:0] 										dout,
		output 			         										empty
);


	localparam	NSIZE = 1 << ASIZE;		// Depth of FIFO


	// FIFO Control
	wire 																				wen;
	wire 	[ASIZE-1:0]														waddr;
	wire 																				ren;
	wire 	[ASIZE-1:0]														raddr;

	sfifoctl_fwft_s1 #(
		.ASIZE(ASIZE)
	) ctl (
		.clk											(clk),												//	input             											clk,
		.srst											(srst),												//	input             											srst,
		// FIFO IF
		.wr_en										(wr_en),											//	input             											wr_en,
		.rd_en										(rd_en),											//	input              											rd_en,
		.full											(full),												//	output 	reg         										full,
		.empty										(empty),											//	output 	reg         										empty,
		// RAM IF
		.wen											(wen),												//	output																	wen,
		.waddr										(waddr),											//	output	[ASIZE-1:0]											waddr,
		.ren											(ren),												//	output																	ren,
		.raddr										(raddr) 											//	output	[ASIZE-1:0]											raddr
 );


	// Dualport RAM

	blkram_syn #(
		.NSIZE(NSIZE),
		.DSIZE(DSIZE),
		.ASIZE(ASIZE)
	) ram (
		.clk											(clk),												//	input             											clk,
		.wen											(wen),												//	input																		wen,
		.waddr										(waddr),											//	input		[ASIZE-1:0]											waddr,
		.din											(din),												//	input 	[DSIZE-1:0]  										din,
		.ren											(ren),												//	input																		ren,
		.raddr										(raddr), 											//	input		[ASIZE-1:0]											raddr,
		.dout											(dout) 												//	output	reg	[DSIZE-1:0]  								dout
	);

endmodule
