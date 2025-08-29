//----------------------------------------------------------------------------------------
// File Name		      : sfifoctl_fwft_s1.v
// Author		        	: Yihua Luo
// Description		    : Synchronous FIFO control, first word fall through mode.
// Revision History		: 
// Date        	Description
// 2025-03-20 	1.0, Initial release.
//----------------------------------------------------------------------------------------

`timescale 1ns/1ps

module sfifoctl_fwft_s1 #(
		parameter ASIZE = 8				// Width of FIFO Address
)
(
		input             											clk,
		input             											srst,
		// FIFO IF
		input             											wr_en,
		input              											rd_en,
		output 	reg         										full,
		output 	reg         										empty,
		// RAM IF
		output																	wen,
		output	[ASIZE-1:0]											waddr,
		output																	ren,
		output	[ASIZE-1:0]											raddr
);


	// Signal List
	reg 	[ASIZE:0]   													wr_ptr,rd_ptr;
	wire 	[ASIZE:0] 														buf_avail;
	wire 	[ASIZE:0] 														buf_filled;
	wire																				has_more_words;

	// Write Side Logic
	always @(posedge clk)
	begin
		if(srst)
	  	wr_ptr <= 'b0;
		else if(wen)
	    wr_ptr <= wr_ptr + 1'b1;
	end

	assign	wen = wr_en & !full;
	assign	waddr = wr_ptr[ASIZE-1:0];

	// Read Side Logic
	always @(posedge clk)
	begin
		if(srst)
			rd_ptr <= 'b0;
		else if(ren)
	    rd_ptr <= rd_ptr + 1'b1;
	end

	assign	ren = (rd_en | empty) & has_more_words;		// Store the previous value
	assign 	raddr = rd_ptr[ASIZE-1:0];

	// Generate Full Signal
	assign 	buf_avail = rd_ptr - wr_ptr + {1'b1,{ASIZE{1'b0}}};

	always @(posedge clk)
	begin
		if(srst)
			full <= 1'b1;
		else if((buf_avail == 0) || (buf_avail == 1 && wen))
			full <= 1'b1;
		else
			full <= 1'b0;
	end

	// Generate Empty Signal
	assign 	buf_filled = wr_ptr - rd_ptr;
	assign	has_more_words = buf_filled != 0;

	always @(posedge clk)
	begin
		if(srst)
	  	empty <= 1'b1;
	  else if(ren)
	  	empty <= 1'b0;
	  else if(rd_en)
	  	empty <= 1'b1;
	end

endmodule
