//----------------------------------------------------------------------------------------
// File Name		      : fifo_parallel6_bit192.v
// Author		        	: Yihua Luo
// Description		    : FIFO resources, parallel 6 FIFOs, data bit width 192.
// Revision History		: 
// Date        	Description
// 2025-07-03 	1.0, Initial release.
//----------------------------------------------------------------------------------------

module fifo_parallel6_bit192 (
		input 																	aclk,
		input																		aresetn,
		// FIFO Data In: floating-point type
		input		[5:0]														wr_en,
		input		[191:0]													wdata_00,
		input		[191:0]													wdata_01,
		input		[191:0]													wdata_02,
		input		[191:0]													wdata_03,
		input		[191:0]													wdata_04,
		input		[191:0]													wdata_05,
		// FIFO Data Out: floating-point type
		input		[5:0]														rd_en,
		output	[191:0]													rdata_00,
		output	[191:0]													rdata_01,
		output	[191:0]													rdata_02,
		output	[191:0]													rdata_03,
		output	[191:0]													rdata_04,
		output	[191:0]													rdata_05
);


	localparam	DSIZE	= 192;			// Width of FIFO Data
	localparam	ASIZE	= 5;				// Width of RAM Address


	// 1	FIFO unit
	wire																				dp00_we;
	wire	[DSIZE-1:0]														dp00_wdata;
	wire																				dp00_full;
	wire																				dp00_re;
	wire	[DSIZE-1:0]														dp00_rdata;
	wire																				dp00_empty;

	wire																				dp01_we;
	wire	[DSIZE-1:0]														dp01_wdata;
	wire																				dp01_full;
	wire																				dp01_re;
	wire	[DSIZE-1:0]														dp01_rdata;
	wire																				dp01_empty;

	wire																				dp02_we;
	wire	[DSIZE-1:0]														dp02_wdata;
	wire																				dp02_full;
	wire																				dp02_re;
	wire	[DSIZE-1:0]														dp02_rdata;
	wire																				dp02_empty;

	wire																				dp03_we;
	wire	[DSIZE-1:0]														dp03_wdata;
	wire																				dp03_full;
	wire																				dp03_re;
	wire	[DSIZE-1:0]														dp03_rdata;
	wire																				dp03_empty;

	wire																				dp04_we;
	wire	[DSIZE-1:0]														dp04_wdata;
	wire																				dp04_full;
	wire																				dp04_re;
	wire	[DSIZE-1:0]														dp04_rdata;
	wire																				dp04_empty;

	wire																				dp05_we;
	wire	[DSIZE-1:0]														dp05_wdata;
	wire																				dp05_full;
	wire																				dp05_re;
	wire	[DSIZE-1:0]														dp05_rdata;
	wire																				dp05_empty;

	assign	dp00_we = wr_en[0] & !dp00_full;
	assign	dp00_wdata = wdata_00;
	assign	dp00_re = rd_en[0] & !dp00_empty;

	assign	dp01_we = wr_en[1] & !dp01_full;
	assign	dp01_wdata = wdata_01;
	assign	dp01_re = rd_en[1] & !dp01_empty;

	assign	dp02_we = wr_en[2] & !dp02_full;
	assign	dp02_wdata = wdata_02;
	assign	dp02_re = rd_en[2] & !dp02_empty;

	assign	dp03_we = wr_en[3] & !dp03_full;
	assign	dp03_wdata = wdata_03;
	assign	dp03_re = rd_en[3] & !dp03_empty;

	assign	dp04_we = wr_en[4] & !dp04_full;
	assign	dp04_wdata = wdata_04;
	assign	dp04_re = rd_en[4] & !dp04_empty;

	assign	dp05_we = wr_en[5] & !dp05_full;
	assign	dp05_wdata = wdata_05;
	assign	dp05_re = rd_en[5] & !dp05_empty;

	assign	rdata_00 = dp00_rdata;
	assign	rdata_01 = dp01_rdata;
	assign	rdata_02 = dp02_rdata;
	assign	rdata_03 = dp03_rdata;
	assign	rdata_04 = dp04_rdata;
	assign	rdata_05 = dp05_rdata;


	// Group 0
	sfifo_s1_lram #(
		.DSIZE(DSIZE),
		.ASIZE(ASIZE)
	) fifo00 (
		.clk											(aclk),												//	input             											clk,
		.srst											(!aresetn),										//	input             											srst,
		.wr_en										(dp00_we),										//	input             											wr_en,
		.din											(dp00_wdata),									//	input 	[DSIZE-1:0]  										din,
		.full											(dp00_full),									//	output 			         										full,
		.rd_en										(dp00_re),										//	input              											rd_en,
		.dout											(dp00_rdata),									//	output	[DSIZE-1:0] 										dout,
		.empty										(dp00_empty)									//	output 			         										empty
	);

	sfifo_s1_lram #(
		.DSIZE(DSIZE),
		.ASIZE(ASIZE)
	) fifo01 (
		.clk											(aclk),												//	input             											clk,
		.srst											(!aresetn),										//	input             											srst,
		.wr_en										(dp01_we),										//	input             											wr_en,
		.din											(dp01_wdata),									//	input 	[DSIZE-1:0]  										din,
		.full											(dp01_full),									//	output 			         										full,
		.rd_en										(dp01_re),										//	input              											rd_en,
		.dout											(dp01_rdata),									//	output	[DSIZE-1:0] 										dout,
		.empty										(dp01_empty)									//	output 			         										empty
	);

	sfifo_s1_lram #(
		.DSIZE(DSIZE),
		.ASIZE(ASIZE)
	) fifo02 (
		.clk											(aclk),												//	input             											clk,
		.srst											(!aresetn),										//	input             											srst,
		.wr_en										(dp02_we),										//	input             											wr_en,
		.din											(dp02_wdata),									//	input 	[DSIZE-1:0]  										din,
		.full											(dp02_full),									//	output 			         										full,
		.rd_en										(dp02_re),										//	input              											rd_en,
		.dout											(dp02_rdata),									//	output	[DSIZE-1:0] 										dout,
		.empty										(dp02_empty)									//	output 			         										empty
	);

	sfifo_s1_lram #(
		.DSIZE(DSIZE),
		.ASIZE(ASIZE)
	) fifo03 (
		.clk											(aclk),												//	input             											clk,
		.srst											(!aresetn),										//	input             											srst,
		.wr_en										(dp03_we),										//	input             											wr_en,
		.din											(dp03_wdata),									//	input 	[DSIZE-1:0]  										din,
		.full											(dp03_full),									//	output 			         										full,
		.rd_en										(dp03_re),										//	input              											rd_en,
		.dout											(dp03_rdata),									//	output	[DSIZE-1:0] 										dout,
		.empty										(dp03_empty)									//	output 			         										empty
	);

	sfifo_s1_lram #(
		.DSIZE(DSIZE),
		.ASIZE(ASIZE)
	) fifo04 (
		.clk											(aclk),												//	input             											clk,
		.srst											(!aresetn),										//	input             											srst,
		.wr_en										(dp04_we),										//	input             											wr_en,
		.din											(dp04_wdata),									//	input 	[DSIZE-1:0]  										din,
		.full											(dp04_full),									//	output 			         										full,
		.rd_en										(dp04_re),										//	input              											rd_en,
		.dout											(dp04_rdata),									//	output	[DSIZE-1:0] 										dout,
		.empty										(dp04_empty)									//	output 			         										empty
	);

	sfifo_s1_lram #(
		.DSIZE(DSIZE),
		.ASIZE(ASIZE)
	) fifo05 (
		.clk											(aclk),												//	input             											clk,
		.srst											(!aresetn),										//	input             											srst,
		.wr_en										(dp05_we),										//	input             											wr_en,
		.din											(dp05_wdata),									//	input 	[DSIZE-1:0]  										din,
		.full											(dp05_full),									//	output 			         										full,
		.rd_en										(dp05_re),										//	input              											rd_en,
		.dout											(dp05_rdata),									//	output	[DSIZE-1:0] 										dout,
		.empty										(dp05_empty)									//	output 			         										empty
	);

endmodule
