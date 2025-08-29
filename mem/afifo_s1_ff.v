//----------------------------------------------------------------------------------------
// File Name		      : afifo_s1_ff.v
// Author		        	: Yihua Luo
// Description		    : Asynchronous FIFO, first word fall through mode, implemented by flip-flop.
// Revision History		:
// Date        	Description
// 2025-03-20 	1.0, Initial release.
//----------------------------------------------------------------------------------------

`timescale 1ns/1ps

module afifo_s1_ff #(
        parameter DSIZE = 16			// Width of FIFO Data
    )
    (
        input             											rst,
        input             											wr_clk,
        input             											wr_en,
        input 	[DSIZE-1:0]  										din,
        output 			         										full,
        input             											rd_clk,
        input              											rd_en,
        output	[DSIZE-1:0] 										dout,
        output 			         										empty
    );


    localparam	ASIZE = 1;						// Width of RAM Address


    // FIFO Control
    wire 																				wen;
    wire 	[ASIZE-1:0]														waddr;
    wire 																				ren;
    wire 	[ASIZE-1:0]														raddr;

    afifoctl_fwft_s1 #(
                         .ASIZE(ASIZE)
                     ) ctl (
                         .rst											(rst),												//	input             											rst,
                         // FIFO IF
                         .wr_clk										(wr_clk),											//	input             											wr_clk,
                         .wr_en										(wr_en),											//	input             											wr_en,
                         .rd_clk										(rd_clk),											//	input             											rd_clk,
                         .rd_en										(rd_en),											//	input              											rd_en,
                         .full											(full),												//	output 	reg         										full,
                         .empty										(empty),											//	output 	reg         										empty,
                         // RAM IF
                         .wen											(wen),												//	output																	wen,
                         .waddr										(waddr),											//	output	[ASIZE-1:0]											waddr,
                         .ren											(ren),												//	output																	ren,
                         .raddr										(raddr) 											//	output	[ASIZE-1:0]											raddr
                     );


    // Flip-Flop RAM

    ff_depth2_asy #(
                      .DSIZE(DSIZE),
                      .ASIZE(ASIZE)
                  ) ram (
                      .wr_clk										(wr_clk),											//	input             											wr_clk,
                      .wen											(wen),												//	input																		wen,
                      .waddr										(waddr),											//	input		[ASIZE-1:0]											waddr,
                      .din											(din),												//	input 	[DSIZE-1:0]  										din,
                      .rd_clk										(rd_clk),											//	input             											rd_clk,
                      .ren											(ren),												//	input																		ren,
                      .raddr										(raddr), 											//	input		[ASIZE-1:0]											raddr,
                      .dout											(dout) 												//	output	reg	[DSIZE-1:0]  								dout
                  );

endmodule
