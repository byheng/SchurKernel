//----------------------------------------------------------------------------------------
// File Name		      : fifo_parallel12_bit192.v
// Author		        	: Yihua Luo
// Description		    : FIFO resources, parallel 12 FIFOs, data bit width 192.
// Revision History		: 
// Date        	Description
// 2025-07-03 	1.0, Initial release.
//----------------------------------------------------------------------------------------

module fifo_parallel12_bit192 (
		input 																	aclk,
		input																		aresetn,
		// FIFO Data In: floating-point type
		input		[11:0]													wr_en,
		input		[191:0]													wdata_00,
		input		[191:0]													wdata_01,
		input		[191:0]													wdata_02,
		input		[191:0]													wdata_03,
		input		[191:0]													wdata_04,
		input		[191:0]													wdata_05,
		input		[191:0]													wdata_06,
		input		[191:0]													wdata_07,
		input		[191:0]													wdata_08,
		input		[191:0]													wdata_09,
		input		[191:0]													wdata_10,
		input		[191:0]													wdata_11,
		output	[5:0]														wdata_up_empty,
		output	[5:0]														wdata_dn_empty,
		// FIFO Data Out: floating-point type
		input		[11:0]													rd_en,
		output	[191:0]													rdata_00,
		output	[191:0]													rdata_01,
		output	[191:0]													rdata_02,
		output	[191:0]													rdata_03,
		output	[191:0]													rdata_04,
		output	[191:0]													rdata_05,
		output	[191:0]													rdata_06,
		output	[191:0]													rdata_07,
		output	[191:0]													rdata_08,
		output	[191:0]													rdata_09,
		output	[191:0]													rdata_10,
		output	[191:0]													rdata_11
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

	wire																				dp06_we;
	wire	[DSIZE-1:0]														dp06_wdata;
	wire																				dp06_full;
	wire																				dp06_re;
	wire	[DSIZE-1:0]														dp06_rdata;
	wire																				dp06_empty;

	wire																				dp07_we;
	wire	[DSIZE-1:0]														dp07_wdata;
	wire																				dp07_full;
	wire																				dp07_re;
	wire	[DSIZE-1:0]														dp07_rdata;
	wire																				dp07_empty;

	wire																				dp08_we;
	wire	[DSIZE-1:0]														dp08_wdata;
	wire																				dp08_full;
	wire																				dp08_re;
	wire	[DSIZE-1:0]														dp08_rdata;
	wire																				dp08_empty;

	wire																				dp09_we;
	wire	[DSIZE-1:0]														dp09_wdata;
	wire																				dp09_full;
	wire																				dp09_re;
	wire	[DSIZE-1:0]														dp09_rdata;
	wire																				dp09_empty;

	wire																				dp10_we;
	wire	[DSIZE-1:0]														dp10_wdata;
	wire																				dp10_full;
	wire																				dp10_re;
	wire	[DSIZE-1:0]														dp10_rdata;
	wire																				dp10_empty;


	wire																				dp11_we;
	wire	[DSIZE-1:0]														dp11_wdata;
	wire																				dp11_full;
	wire																				dp11_re;
	wire	[DSIZE-1:0]														dp11_rdata;
	wire																				dp11_empty;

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

	assign	dp06_we = wr_en[6] & !dp06_full;
	assign	dp06_wdata = wdata_06;
	assign	dp06_re = rd_en[6] & !dp06_empty;

	assign	dp07_we = wr_en[7] & !dp07_full;
	assign	dp07_wdata = wdata_07;
	assign	dp07_re = rd_en[7] & !dp07_empty;

	assign	dp08_we = wr_en[8] & !dp08_full;
	assign	dp08_wdata = wdata_08;
	assign	dp08_re = rd_en[8] & !dp08_empty;

	assign	dp09_we = wr_en[9] & !dp09_full;
	assign	dp09_wdata = wdata_09;
	assign	dp09_re = rd_en[9] & !dp09_empty;

	assign	dp10_we = wr_en[10] & !dp10_full;
	assign	dp10_wdata = wdata_10;
	assign	dp10_re = rd_en[10] & !dp10_empty;

	assign	dp11_we = wr_en[11] & !dp11_full;
	assign	dp11_wdata = wdata_11;
	assign	dp11_re = rd_en[11] & !dp11_empty;

	assign	rdata_00 = dp00_rdata;
	assign	rdata_01 = dp01_rdata;
	assign	rdata_02 = dp02_rdata;
	assign	rdata_03 = dp03_rdata;
	assign	rdata_04 = dp04_rdata;
	assign	rdata_05 = dp05_rdata;
	assign	rdata_06 = dp06_rdata;
	assign	rdata_07 = dp07_rdata;
	assign	rdata_08 = dp08_rdata;
	assign	rdata_09 = dp09_rdata;
	assign	rdata_10 = dp10_rdata;
	assign	rdata_11 = dp11_rdata;

	assign	wdata_up_empty = {dp05_empty,dp04_empty,dp03_empty,dp02_empty,dp01_empty,dp00_empty};
	assign	wdata_dn_empty = {dp11_empty,dp10_empty,dp09_empty,dp08_empty,dp07_empty,dp06_empty};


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


	// Group 1
	sfifo_s1_lram #(
		.DSIZE(DSIZE),
		.ASIZE(ASIZE)
	) fifo06 (
		.clk											(aclk),												//	input             											clk,
		.srst											(!aresetn),										//	input             											srst,
		.wr_en										(dp06_we),										//	input             											wr_en,
		.din											(dp06_wdata),									//	input 	[DSIZE-1:0]  										din,
		.full											(dp06_full),									//	output 			         										full,
		.rd_en										(dp06_re),										//	input              											rd_en,
		.dout											(dp06_rdata),									//	output	[DSIZE-1:0] 										dout,
		.empty										(dp06_empty)									//	output 			         										empty
	);

	sfifo_s1_lram #(
		.DSIZE(DSIZE),
		.ASIZE(ASIZE)
	) fifo07 (
		.clk											(aclk),												//	input             											clk,
		.srst											(!aresetn),										//	input             											srst,
		.wr_en										(dp07_we),										//	input             											wr_en,
		.din											(dp07_wdata),									//	input 	[DSIZE-1:0]  										din,
		.full											(dp07_full),									//	output 			         										full,
		.rd_en										(dp07_re),										//	input              											rd_en,
		.dout											(dp07_rdata),									//	output	[DSIZE-1:0] 										dout,
		.empty										(dp07_empty)									//	output 			         										empty
	);

	sfifo_s1_lram #(
		.DSIZE(DSIZE),
		.ASIZE(ASIZE)
	) fifo08 (
		.clk											(aclk),												//	input             											clk,
		.srst											(!aresetn),										//	input             											srst,
		.wr_en										(dp08_we),										//	input             											wr_en,
		.din											(dp08_wdata),									//	input 	[DSIZE-1:0]  										din,
		.full											(dp08_full),									//	output 			         										full,
		.rd_en										(dp08_re),										//	input              											rd_en,
		.dout											(dp08_rdata),									//	output	[DSIZE-1:0] 										dout,
		.empty										(dp08_empty)									//	output 			         										empty
	);

	sfifo_s1_lram #(
		.DSIZE(DSIZE),
		.ASIZE(ASIZE)
	) fifo09 (
		.clk											(aclk),												//	input             											clk,
		.srst											(!aresetn),										//	input             											srst,
		.wr_en										(dp09_we),										//	input             											wr_en,
		.din											(dp09_wdata),									//	input 	[DSIZE-1:0]  										din,
		.full											(dp09_full),									//	output 			         										full,
		.rd_en										(dp09_re),										//	input              											rd_en,
		.dout											(dp09_rdata),									//	output	[DSIZE-1:0] 										dout,
		.empty										(dp09_empty)									//	output 			         										empty
	);

	sfifo_s1_lram #(
		.DSIZE(DSIZE),
		.ASIZE(ASIZE)
	) fifo10 (
		.clk											(aclk),												//	input             											clk,
		.srst											(!aresetn),										//	input             											srst,
		.wr_en										(dp10_we),										//	input             											wr_en,
		.din											(dp10_wdata),									//	input 	[DSIZE-1:0]  										din,
		.full											(dp10_full),									//	output 			         										full,
		.rd_en										(dp10_re),										//	input              											rd_en,
		.dout											(dp10_rdata),									//	output	[DSIZE-1:0] 										dout,
		.empty										(dp10_empty)									//	output 			         										empty
	);

	sfifo_s1_lram #(
		.DSIZE(DSIZE),
		.ASIZE(ASIZE)
	) fifo11 (
		.clk											(aclk),												//	input             											clk,
		.srst											(!aresetn),										//	input             											srst,
		.wr_en										(dp11_we),										//	input             											wr_en,
		.din											(dp11_wdata),									//	input 	[DSIZE-1:0]  										din,
		.full											(dp11_full),									//	output 			         										full,
		.rd_en										(dp11_re),										//	input              											rd_en,
		.dout											(dp11_rdata),									//	output	[DSIZE-1:0] 										dout,
		.empty										(dp11_empty)									//	output 			         										empty
	);

endmodule
