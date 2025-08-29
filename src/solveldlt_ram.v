//----------------------------------------------------------------------------------------
// File Name		      : solveldlt_ram.v
// Author		        	: Yihua Luo
// Description		    : RAM resources, parallel 6 RAMs, data bit width 32.
// Revision History		: 
// Date        	Description
// 2025-07-15 	1.0, Initial release.
//----------------------------------------------------------------------------------------

module solveldlt_ram (
		input 																	aclk,
		input																		aresetn,
		// BA Control
		input																		ba_set,
		// Matrix Data In: arrange inputs by column, (m00,m10,...,mk0), (m01,m11,...,mk1),..., (m0j,m1j,...,mkj)
		input																		mat_b_ec_et_valid,
		input																		mat_b_ec_et_last,						// The last data in each column
		input		[191:0]													mat_b_ec_et_value,
		// Matrix Data Out: arrange inputs by column, (m00,m10,...,mk0), (m01,m11,...,mk1),..., (m0j,m1j,...,mkj)
		output																	mat_have,
		input																		mat_ready,
		output																	mat_valid,
		output																	mat_last,										// The last data in each column
		output	[31:0]													mat_data
);


	localparam	DSIZE		= 33;								// Width of RAM Data
	localparam	ASIZE		= 10;								// Width of RAM Address
	localparam	NSIZE	 	= 1 << ASIZE;				// Depth of RAM


	// 1	RAM w/r
	wire																				dp0_we;
	reg		[9:0] 																dp0_waddr;
	wire	[32:0] 																dp0_wdata;
	wire																				dp0_re;
	reg		[9:0] 																dp0_raddr;
	wire	[32:0] 																dp0_rdata;

	wire																				dp1_we;
	wire	[9:0] 																dp1_waddr;
	wire	[32:0] 																dp1_wdata;
	wire																				dp1_re;
	reg		[9:0] 																dp1_raddr;
	wire	[32:0] 																dp1_rdata;

	wire																				dp2_we;
	wire	[9:0] 																dp2_waddr;
	wire	[32:0] 																dp2_wdata;
	wire																				dp2_re;
	reg		[9:0] 																dp2_raddr;
	wire	[32:0] 																dp2_rdata;

	wire																				dp3_we;
	wire	[9:0] 																dp3_waddr;
	wire	[32:0] 																dp3_wdata;
	wire																				dp3_re;
	reg		[9:0] 																dp3_raddr;
	wire	[32:0] 																dp3_rdata;

	wire																				dp4_we;
	wire	[9:0] 																dp4_waddr;
	wire	[32:0] 																dp4_wdata;
	wire																				dp4_re;
	reg		[9:0] 																dp4_raddr;
	wire	[32:0] 																dp4_rdata;

	wire																				dp5_we;
	wire	[9:0] 																dp5_waddr;
	wire	[32:0] 																dp5_wdata;
	wire																				dp5_re;
	reg		[9:0] 																dp5_raddr;
	wire	[32:0] 																dp5_rdata;

	reg																					ram_push;
	reg																					ram_re;
	reg		[5:0]																	ram_mux;
	reg																					ram_re_d1,ram_re_d2,ram_re_d3;
	reg																					dp0_re_d1,dp1_re_d1,dp2_re_d1,dp3_re_d1,dp4_re_d1,dp5_re_d1;

		// RAM write
	assign	dp0_we = mat_b_ec_et_valid;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp0_waddr <= 10'd0;
	  else if(ba_set)
	  	dp0_waddr <= 10'd0;
	  else if(dp0_we)
	  	dp0_waddr <= dp0_waddr + 1'b1;
	end

	assign	dp1_we = dp0_we;
	assign	dp2_we = dp0_we;
	assign	dp3_we = dp0_we;
	assign	dp4_we = dp0_we;
	assign	dp5_we = dp0_we;

	assign	dp1_waddr = dp0_waddr;
	assign	dp2_waddr = dp0_waddr;
	assign	dp3_waddr = dp0_waddr;
	assign	dp4_waddr = dp0_waddr;
	assign	dp5_waddr = dp0_waddr;

	assign	dp0_wdata = {mat_b_ec_et_last,mat_b_ec_et_value[32*1-1:32*0]};
	assign	dp1_wdata = {mat_b_ec_et_last,mat_b_ec_et_value[32*2-1:32*1]};
	assign	dp2_wdata = {mat_b_ec_et_last,mat_b_ec_et_value[32*3-1:32*2]};
	assign	dp3_wdata = {mat_b_ec_et_last,mat_b_ec_et_value[32*4-1:32*3]};
	assign	dp4_wdata = {mat_b_ec_et_last,mat_b_ec_et_value[32*5-1:32*4]};
	assign	dp5_wdata = {mat_b_ec_et_last,mat_b_ec_et_value[32*6-1:32*5]};

		// RAM read
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	ram_push <= 1'b0;
	  else if(!ram_push & mat_have & mat_ready)
	  	ram_push <= 1'b1;
	  else if(!ram_re_d2 & ram_re_d3)
	  	ram_push <= 1'b0;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	ram_re <= 1'b0;
	  else if(ba_set)
	  	ram_re <= 1'b0;
	  else if(!ram_push & mat_have & mat_ready)
	  	ram_re <= 1'b1;
	  else if(mat_last)
	  	ram_re <= 1'b0;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	ram_mux <= 6'd1;
	  else if(ba_set)
	  	ram_mux <= 6'd1;
	  else if(mat_last)
	  	ram_mux <= {ram_mux[4:0],ram_mux[5]};
	end

	assign	dp0_re = ram_re & ram_mux[0];
	assign	dp1_re = ram_re & ram_mux[1];
	assign	dp2_re = ram_re & ram_mux[2];
	assign	dp3_re = ram_re & ram_mux[3];
	assign	dp4_re = ram_re & ram_mux[4];
	assign	dp5_re = ram_re & ram_mux[5];

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp0_raddr <= 10'd0;
	  else if(ba_set)
	  	dp0_raddr <= 10'd0;
	  else if(dp0_re)
	  	dp0_raddr <= dp0_raddr + 1'b1;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp1_raddr <= 10'd0;
	  else if(ba_set)
	  	dp1_raddr <= 10'd0;
	  else if(dp1_re)
	  	dp1_raddr <= dp1_raddr + 1'b1;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp2_raddr <= 10'd0;
	  else if(ba_set)
	  	dp2_raddr <= 10'd0;
	  else if(dp2_re)
	  	dp2_raddr <= dp2_raddr + 1'b1;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp3_raddr <= 10'd0;
	  else if(ba_set)
	  	dp3_raddr <= 10'd0;
	  else if(dp3_re)
	  	dp3_raddr <= dp3_raddr + 1'b1;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp4_raddr <= 10'd0;
	  else if(ba_set)
	  	dp4_raddr <= 10'd0;
	  else if(dp4_re)
	  	dp4_raddr <= dp4_raddr + 1'b1;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp5_raddr <= 10'd0;
	  else if(ba_set)
	  	dp5_raddr <= 10'd0;
	  else if(dp5_re)
	  	dp5_raddr <= dp5_raddr + 1'b1;
	end

		// Data push
	assign	mat_have = dp0_waddr != dp5_raddr;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  begin
	  	ram_re_d1 <= 1'b0;
	  	ram_re_d2 <= 1'b0;
	  	ram_re_d3 <= 1'b0;
	  	dp0_re_d1 <= 1'b0;
	  	dp1_re_d1 <= 1'b0;
	  	dp2_re_d1 <= 1'b0;
	  	dp3_re_d1 <= 1'b0;
	  	dp4_re_d1 <= 1'b0;
	  	dp5_re_d1 <= 1'b0;
	  end
	  begin
	  	ram_re_d1 <= ram_re;
	  	ram_re_d2 <= ram_re_d1;
	  	ram_re_d3 <= ram_re_d2;
	  	dp0_re_d1 <= dp0_re;
	  	dp1_re_d1 <= dp1_re;
	  	dp2_re_d1 <= dp2_re;
	  	dp3_re_d1 <= dp3_re;
	  	dp4_re_d1 <= dp4_re;
	  	dp5_re_d1 <= dp5_re;
	  end
	end

	assign	mat_valid = ram_re_d1;
	assign	mat_last  = dp0_re_d1 & dp0_rdata[32] | dp1_re_d1 & dp1_rdata[32] | dp2_re_d1 & dp2_rdata[32] | dp3_re_d1 & dp3_rdata[32] | dp4_re_d1 & dp4_rdata[32] | dp5_re_d1 & dp5_rdata[32];
	assign	mat_data	= dp0_re_d1 ? dp0_rdata[31:0] : dp1_re_d1 ? dp1_rdata[31:0] : dp2_re_d1 ? dp2_rdata[31:0] : dp3_re_d1 ? dp3_rdata[31:0] : dp4_re_d1 ? dp4_rdata[31:0] : dp5_re_d1 ? dp5_rdata[31:0] : 32'd0;


	// 2	RAM unit

	blkram_syn #(
		.NSIZE(NSIZE),
		.DSIZE(DSIZE),
		.ASIZE(ASIZE)
	) ram0 (
		.clk											(aclk),												//	input             											clk,
		.wen											(dp0_we),											//	input																		wen,
		.waddr										(dp0_waddr),									//	input		[ASIZE-1:0]											waddr,
		.din											(dp0_wdata),									//	input 	[DSIZE-1:0]  										din,
		.ren											(dp0_re),											//	input																		ren,
		.raddr										(dp0_raddr), 									//	input		[ASIZE-1:0]											raddr,
		.dout											(dp0_rdata) 									//	output	reg	[DSIZE-1:0]  								dout
	);

	blkram_syn #(
		.NSIZE(NSIZE),
		.DSIZE(DSIZE),
		.ASIZE(ASIZE)
	) ram1 (
		.clk											(aclk),												//	input             											clk,
		.wen											(dp1_we),											//	input																		wen,
		.waddr										(dp1_waddr),									//	input		[ASIZE-1:0]											waddr,
		.din											(dp1_wdata),									//	input 	[DSIZE-1:0]  										din,
		.ren											(dp1_re),											//	input																		ren,
		.raddr										(dp1_raddr), 									//	input		[ASIZE-1:0]											raddr,
		.dout											(dp1_rdata) 									//	output	reg	[DSIZE-1:0]  								dout
	);

	blkram_syn #(
		.NSIZE(NSIZE),
		.DSIZE(DSIZE),
		.ASIZE(ASIZE)
	) ram2 (
		.clk											(aclk),												//	input             											clk,
		.wen											(dp2_we),											//	input																		wen,
		.waddr										(dp2_waddr),									//	input		[ASIZE-1:0]											waddr,
		.din											(dp2_wdata),									//	input 	[DSIZE-1:0]  										din,
		.ren											(dp2_re),											//	input																		ren,
		.raddr										(dp2_raddr), 									//	input		[ASIZE-1:0]											raddr,
		.dout											(dp2_rdata) 									//	output	reg	[DSIZE-1:0]  								dout
	);

	blkram_syn #(
		.NSIZE(NSIZE),
		.DSIZE(DSIZE),
		.ASIZE(ASIZE)
	) ram3 (
		.clk											(aclk),												//	input             											clk,
		.wen											(dp3_we),											//	input																		wen,
		.waddr										(dp3_waddr),									//	input		[ASIZE-1:0]											waddr,
		.din											(dp3_wdata),									//	input 	[DSIZE-1:0]  										din,
		.ren											(dp3_re),											//	input																		ren,
		.raddr										(dp3_raddr), 									//	input		[ASIZE-1:0]											raddr,
		.dout											(dp3_rdata) 									//	output	reg	[DSIZE-1:0]  								dout
	);

	blkram_syn #(
		.NSIZE(NSIZE),
		.DSIZE(DSIZE),
		.ASIZE(ASIZE)
	) ram4 (
		.clk											(aclk),												//	input             											clk,
		.wen											(dp4_we),											//	input																		wen,
		.waddr										(dp4_waddr),									//	input		[ASIZE-1:0]											waddr,
		.din											(dp4_wdata),									//	input 	[DSIZE-1:0]  										din,
		.ren											(dp4_re),											//	input																		ren,
		.raddr										(dp4_raddr), 									//	input		[ASIZE-1:0]											raddr,
		.dout											(dp4_rdata) 									//	output	reg	[DSIZE-1:0]  								dout
	);

	blkram_syn #(
		.NSIZE(NSIZE),
		.DSIZE(DSIZE),
		.ASIZE(ASIZE)
	) ram5 (
		.clk											(aclk),												//	input             											clk,
		.wen											(dp5_we),											//	input																		wen,
		.waddr										(dp5_waddr),									//	input		[ASIZE-1:0]											waddr,
		.din											(dp5_wdata),									//	input 	[DSIZE-1:0]  										din,
		.ren											(dp5_re),											//	input																		ren,
		.raddr										(dp5_raddr), 									//	input		[ASIZE-1:0]											raddr,
		.dout											(dp5_rdata) 									//	output	reg	[DSIZE-1:0]  								dout
	);

endmodule
