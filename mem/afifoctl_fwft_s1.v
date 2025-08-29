//----------------------------------------------------------------------------------------
// File Name		      : afifoctl_fwft_s1.v
// Author		        	: Yihua Luo
// Description		    : Asynchronous FIFO control, first word fall through mode.
// Revision History		: 
// Date        	Description
// 2025-03-31 	1.0, Initial release.
//----------------------------------------------------------------------------------------

`timescale 1ns/1ps

module afifoctl_fwft_s1 #(
		parameter ASIZE = 8				// Width of FIFO Address
)
(
		input             											rst,
		// FIFO IF
		input             											wr_clk,
		input             											wr_en,
		input             											rd_clk,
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
	wire	[ASIZE:0]															wr_ptr_gray,rd_ptr_gray;
	reg		[ASIZE:0]															wr_ptr_gray_d1,wr_ptr_gray_d2,wr_ptr_gray_d3;
	reg		[ASIZE:0]															rd_ptr_gray_d1,rd_ptr_gray_d2,rd_ptr_gray_d3;
	wire	[ASIZE:0]															wr_ptr_bin,rd_ptr_bin;
	reg		[ASIZE:0]															wr_ptr_bin_d1,rd_ptr_bin_d1;
	wire 	[ASIZE:0] 														buf_avail;
	wire 	[ASIZE:0] 														buf_filled;
	wire																				has_more_words;

	// Write Side Logic
	always @(posedge wr_clk or posedge rst)
	begin
		if(rst)
	  	wr_ptr <= 'b0;
		else if(wen)
	    wr_ptr <= wr_ptr + 1'b1;
	end

	assign	wen = wr_en & !full;
	assign	waddr = wr_ptr[ASIZE-1:0];

	// Binary to Gray Code and Read Pointer Synchronization of Gray Code
	assign	rd_ptr_gray = rd_ptr ^ (rd_ptr >> 1);

	always @(posedge wr_clk or posedge rst)
	begin
		if(rst)
		begin
	  	rd_ptr_gray_d1 <= 'b0;
	  	rd_ptr_gray_d2 <= 'b0;
	  	rd_ptr_gray_d3 <= 'b0;
		end
		else
		begin
	    rd_ptr_gray_d1 <= rd_ptr_gray;
	  	rd_ptr_gray_d2 <= rd_ptr_gray_d1;
	  	rd_ptr_gray_d3 <= rd_ptr_gray_d2;
	  end
	end

	// Gray to Binary Code of Read Pointer
	assign	rd_ptr_bin[ASIZE] = rd_ptr_gray_d3[ASIZE];

	genvar i;
	generate
		for(i = ASIZE-1; i >= 0; i = i-1)
		begin
			assign	rd_ptr_bin[i] = rd_ptr_bin[i+1] ^ rd_ptr_gray_d3[i];
		end
	endgenerate

	always @(posedge wr_clk or posedge rst)
	begin
		if(rst)
			rd_ptr_bin_d1 <= 'b0;
		else
	    rd_ptr_bin_d1 <= rd_ptr_bin;
	end

	// Read Side Logic
	always @(posedge rd_clk or posedge rst)
	begin
		if(rst)
			rd_ptr <= 'b0;
		else if(ren)
	    rd_ptr <= rd_ptr + 1'b1;
	end

	assign	ren = (rd_en | empty) & has_more_words;		// Store the previous value
	assign 	raddr = rd_ptr[ASIZE-1:0];

	// Binary to Gray Code and Write Pointer Synchronization of Gray Code
	assign	wr_ptr_gray = wr_ptr ^ (wr_ptr >> 1);

	always @(posedge rd_clk or posedge rst)
	begin
		if(rst)
		begin
	  	wr_ptr_gray_d1 <= 'b0;
	  	wr_ptr_gray_d2 <= 'b0;
	  	wr_ptr_gray_d3 <= 'b0;
		end
		else
		begin
	    wr_ptr_gray_d1 <= wr_ptr_gray;
	  	wr_ptr_gray_d2 <= wr_ptr_gray_d1;
	  	wr_ptr_gray_d3 <= wr_ptr_gray_d2;
	  end
	end

	// Gray to Binary Code of Write Pointer
	assign	wr_ptr_bin[ASIZE] = wr_ptr_gray_d3[ASIZE];

	genvar j;
	generate
		for(j = ASIZE-1; j >= 0; j = j-1)
		begin
			assign	wr_ptr_bin[j] = wr_ptr_bin[j+1] ^ wr_ptr_gray_d3[j];
		end
	endgenerate

	always @(posedge rd_clk or posedge rst)
	begin
		if(rst)
			wr_ptr_bin_d1 <= 'b0;
		else
	    wr_ptr_bin_d1 <= wr_ptr_bin;
	end

	// Generate Full Signal
	assign 	buf_avail = rd_ptr_bin_d1 - wr_ptr + {1'b1,{ASIZE{1'b0}}};

	always @(posedge wr_clk or posedge rst)
	begin
		if(rst)
			full <= 1'b1;
		else if((buf_avail == 0) || (buf_avail == 1 && wen))
			full <= 1'b1;
		else
			full <= 1'b0;
	end

	// Generate Empty Signal
	assign 	buf_filled = wr_ptr_bin_d1 - rd_ptr;
	assign	has_more_words = buf_filled != 0;

	always @(posedge rd_clk or posedge rst)
	begin
		if(rst)
	  	empty <= 1'b1;
	  else if(ren)
	  	empty <= 1'b0;
	  else if(rd_en)
	  	empty <= 1'b1;
	end

endmodule
