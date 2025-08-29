//----------------------------------------------------------------------------------------
// File Name		      : mat_sub.v
// Author		        	: Yihua Luo
// Description		    : Matrix subtraction computation: 
//											1) B - E ¡Á (Inverse C) x ET;
//											2) v - E ¡Á (Inverse C) x w;
//											3) w - ET ¡Á ¦¤xc;
// Revision History		: 
// Date        	Description
// 2025-07-09 	1.0, Initial release.
//----------------------------------------------------------------------------------------

module mat_sub (
		input 																	aclk,
		input																		aresetn,
		// BA Control
		input																		ba_set,
		// E ¡Á (Inverse C) x ET Data In: mx0,mx1,mx2,mx3,mx4,mx5
		input																		mat_ec_et_valid,
		input																		mat_ec_et_last,
		input		[191:0]													mat_ec_et_value,
		// Matrix B Data In: mx0,mx1,mx2,mx3,mx4,mx5
		output																	mat_b_en,
		input		[191:0]													mat_b_ai,
		// B - E ¡Á (Inverse C) x ET Data Out: mx0,mx1,mx2,mx3,mx4,mx5
		output																	mat_b_ec_et_valid,
		output																	mat_b_ec_et_last,
		output	[191:0]													mat_b_ec_et_value,
		// E ¡Á (Inverse C) x w Data In: m0,m1,m2,m3,m4,m5
		input																		mat_ec_w_valid,
		input																		mat_ec_w_last,
		input		[31:0]													mat_ec_w_value,
		// Vector v Data In: m0,m1,m2,m3,m4,m5
		output																	vec_v_en,
		input		[31:0]													vec_v_ai,
		// v - E ¡Á (Inverse C) x w Data Out: mx0,mx1,mx2,mx3,mx4,mx5
		output																	mat_v_ec_w_valid,
		output																	mat_v_ec_w_last,
		output	[31:0]													mat_v_ec_w_value,
		// ET ¡Á ¦¤xc Data In: v0,v1,v2
		input																		mat_ec_xc_valid,
		input		[95:0]													mat_ec_xc_value,
		// Vector w Data In
		input																		vec_wxc_en,
		input		[95:0]													vec_wxc_ai,
		// w - ET ¡Á ¦¤xc Data Out: v0,v1,v2
		output																	mat_w_ec_xc_valid,
		output	[95:0]													mat_w_ec_xc_value
);


	localparam	DSIZE	= 5;									// Width of FIFO Data
	localparam	ASIZE	= 5;									// Width of RAM Address


	// 1	Input data location filtering: B - E ¡Á (Inverse C) x ET
	reg																					mat_ec_et_valid_d1;
	reg		[191:0]																mat_ec_et_value_d1;
	reg		[5:0]																	mat_ec_et_cnt;
	reg		[5:0]																	mat_b_range;
	reg		[2:0]																	mat_b_cnt;
	reg																					mat_b_cut;
	wire	[191:0]																mat_b_ai_mux;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	mat_ec_et_valid_d1 <= 1'b0;
	  else
	  	mat_ec_et_valid_d1 <= mat_ec_et_valid;
	end

	always @(posedge aclk)
	begin
		if(mat_ec_et_valid)
	  	mat_ec_et_value_d1 <= mat_ec_et_value;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	mat_ec_et_cnt <= 6'd0;
	  else if(mat_ec_et_valid)
	  	mat_ec_et_cnt <= mat_ec_et_cnt + 1'b1;
	  else
	  	mat_ec_et_cnt <= 6'd0;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	mat_b_range <= 6'd0;
	  else if(ba_set)
	  	mat_b_range <= 6'd0;
	  else if(mat_b_cut)
	  	mat_b_range <= mat_b_range + 1'b1;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	mat_b_cnt <= 3'd0;
	  else if(mat_b_cut)
	  	mat_b_cnt <= mat_b_cnt + 1'b1;
	  else
	  	mat_b_cnt <= 3'd0;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	mat_b_cut <= 1'b0;
	  else if(mat_ec_et_valid && (mat_ec_et_cnt == mat_b_range))
	  	mat_b_cut <= 1'b1;
	  else if(mat_b_cnt == 3'd5)
	  	mat_b_cut <= 1'b0;
	end

	assign	mat_b_en = mat_b_cut;
	assign	mat_b_ai_mux = mat_b_cut ? mat_b_ai : 192'd0;


	// 2	ET ¡Á ¦¤xc data delay
	reg		[95:0]																ec_xc_value_d1,ec_xc_value_d2;

	always @(posedge aclk)
	begin
		ec_xc_value_d1 <= mat_ec_xc_value;
	  ec_xc_value_d2 <= ec_xc_value_d1;
	end


	// 3	Subtraction calculation
	wire	[5:0]																	s1_sub_ce;
	wire	[63:0]																s1_subi_000,s1_subi_001,s1_subi_002,s1_subi_003,s1_subi_004,s1_subi_005;
	wire	[5:0]																	s1_sub_oe;
	wire	[31:0]																s1_subo_000,s1_subo_001,s1_subo_002,s1_subo_003,s1_subo_004,s1_subo_005;

	assign	vec_v_en = mat_ec_w_valid;

	assign	s1_sub_ce = mat_ec_et_valid_d1 ? {6{1'b1}} : mat_ec_w_valid ? 6'd1 : vec_wxc_en ? {3'd0,{3{1'b1}}} : 6'd0;

	assign	s1_subi_000 = mat_ec_et_valid_d1 ? {mat_ec_et_value_d1[32*1-1:32*0],mat_b_ai_mux[32*1-1:32*0]} : mat_ec_w_valid ? {mat_ec_w_value,vec_v_ai} : 
												vec_wxc_en ? {ec_xc_value_d2[32*1-1:32*0],vec_wxc_ai[32*1-1:32*0]} : 32'd0;
	assign	s1_subi_001 = vec_wxc_en ? {ec_xc_value_d2[32*2-1:32*1],vec_wxc_ai[32*2-1:32*1]} : {mat_ec_et_value_d1[32*2-1:32*1],mat_b_ai_mux[32*2-1:32*1]};
	assign	s1_subi_002 = vec_wxc_en ? {ec_xc_value_d2[32*3-1:32*2],vec_wxc_ai[32*3-1:32*2]} : {mat_ec_et_value_d1[32*3-1:32*2],mat_b_ai_mux[32*3-1:32*2]};
	assign	s1_subi_003 = {mat_ec_et_value_d1[32*4-1:32*3],mat_b_ai_mux[32*4-1:32*3]};
	assign	s1_subi_004 = {mat_ec_et_value_d1[32*5-1:32*4],mat_b_ai_mux[32*5-1:32*4]};
	assign	s1_subi_005 = {mat_ec_et_value_d1[32*6-1:32*5],mat_b_ai_mux[32*6-1:32*5]};

	sub_parallel6_lat11 mat_sub (
	  .aclk											(aclk),      									// 	input 			 														aclk,
	  .aresetn									(aresetn),     								// 	input 				 													aresetn,
		// Subtraction Data In: floating-point type
		.sub_ce										(s1_sub_ce),									//	input		[5:0]														sub_ce,
		.subi_000									(s1_subi_000),								//	input		[63:0]													subi_000,
		.subi_001									(s1_subi_001),								//	input		[63:0]													subi_001,
		.subi_002									(s1_subi_002),								//	input		[63:0]													subi_002,
		.subi_003									(s1_subi_003),								//	input		[63:0]													subi_003,
		.subi_004									(s1_subi_004),								//	input		[63:0]													subi_004,
		.subi_005									(s1_subi_005),								//	input		[63:0]													subi_005,
		// Subtraction Data Out: floating-point type
		.sub_oe										(s1_sub_oe),									//	output	[5:0]														sub_oe,
		.subo_000									(s1_subo_000),								//	output	[31:0]													subo_000,
		.subo_001									(s1_subo_001),								//	output	[31:0]													subo_001,
		.subo_002									(s1_subo_002),								//	output	[31:0]													subo_002,
		.subo_003									(s1_subo_003),								//	output	[31:0]													subo_003,
		.subo_004									(s1_subo_004),								//	output	[31:0]													subo_004,
		.subo_005									(s1_subo_005) 								//	output	[31:0]													subo_005
	);


	// 4	Subtraction result
	wire																				dp_we;
	wire	[4:0]																	dp_wdata;
	wire																				dp_full;
	wire																				dp_re;
	wire	[4:0]																	dp_rdata;
	wire																				dp_empty;

	assign	dp_we = mat_ec_et_valid & !dp_full;
	assign	dp_wdata = {mat_ec_xc_valid,mat_ec_w_last,mat_ec_w_valid,mat_ec_et_last,mat_ec_et_valid};
	assign	dp_re = s1_sub_oe[0] & !dp_empty;

	assign	mat_b_ec_et_valid = dp_re & dp_rdata[0];
	assign	mat_b_ec_et_last  = dp_re & dp_rdata[1];
	assign	mat_b_ec_et_value = {s1_subo_005,s1_subo_004,s1_subo_003,s1_subo_002,s1_subo_001,s1_subo_000};

	assign	mat_v_ec_w_valid = dp_re & dp_rdata[2];
	assign	mat_v_ec_w_last  = dp_re & dp_rdata[3];
	assign	mat_v_ec_w_value = s1_subo_000;

	assign	mat_w_ec_xc_valid = dp_re & dp_rdata[4];
	assign	mat_w_ec_xc_value = {s1_subo_002,s1_subo_001,s1_subo_000};

	sfifo_s1_lram #(
		.DSIZE(DSIZE),
		.ASIZE(ASIZE)
	) fifo (
		.clk											(aclk),												//	input             											clk,
		.srst											(!aresetn),										//	input             											srst,
		.wr_en										(dp_we),											//	input             											wr_en,
		.din											(dp_wdata),										//	input 	[DSIZE-1:0]  										din,
		.full											(dp_full),										//	output 			         										full,
		.rd_en										(dp_re),											//	input              											rd_en,
		.dout											(dp_rdata),										//	output	[DSIZE-1:0] 										dout,
		.empty										(dp_empty)										//	output 			         										empty
	);

endmodule
