//----------------------------------------------------------------------------------------
// File Name		      : ba_src_data.v
// Author		        	: Yihua Luo
// Description		    : Bundle Adjustment Matrix and Vector Source Data Memory.
// Revision History		: 
// Date        	Description
// 2025-06-20 	1.0, Initial release.
//----------------------------------------------------------------------------------------

module ba_src_data (
		input 																	aclk,
		input																		aresetn,
		// BA Parameters
		input		[3:0]														POSE_NUM,
		input		[10:0]													LANDMARK_NUM,
		// BA Control
		input																		ba_set,
		// Matrix and Vector Source Data Input
		input 																	mat_c_rvalid,
		input		[287:0]													mat_c_rdata,								// One 3x3 matrix, 9 data per matrix, 32bit per data
		input		[9:0]														mat_e_rvalid,
		input 																	mat_e_rlast,
		input																		mat_e_reol,
		input		[575:0]													mat_e_rdata,								// One 6x3 matrix, 18 data per matrix, 32bit per data
		input 																	mat_b_rvalid,
		input		[127:0]													mat_b_rdata,								// One 6x6 matrix, 36 data per matrix, 32bit per data
		input 																	vec_v_rvalid,
		input		[127:0]													vec_v_rdata,								// One 6x1 matrix, 6 data per matrix, 32bit per data
		input 																	vec_w_rvalid,
		input		[127:0]													vec_w_rdata,								// One 3x1 matrix, 3 data per matrix, 32bit per data
		// Matrix C Push: Parallel 2-Channel Computation
		input		[1:0]														mat_c_ready,
		output	[1:0]														mat_c_en,
		output	[287:0]													mat_c_ai,
		// Matrix E Push
		output																	mat_e_en,
		output	reg	[575:0]											mat_e_ai,
		// Matrix E Data Program Instruction
		output																	mat_e_state0,
		output																	mat_e_state1,
		output																	mat_e_state2,
		output																	mat_e_ins_en,
		output	[1:0]														mat_e_ins,
		// Matrix E Transposition Push
		output																	mat_et_en,
		output	[575:0]													mat_et_ai,
		// Matrix E Transposition Push
		output																	mat_etxc_en,
		output	[575:0]													mat_etxc_ai,
		// Inverse Matrix C Push
		output																	mat_invc_en,
		output	[287:0]													mat_invc_ai,
		// Inverse Matrix C Push
		input																		mat_xp_valid,
		output	reg															mat_xp_state,
		input																		mat_xp_last,
		output																	mat_invcxp_en,
		output	reg															mat_invcxp_last,
		output	[287:0]													mat_invcxp_ai,
		// Matrix B Push
		input																		mat_b_en,
		output	[191:0]													mat_b_ai,
		// Vector v Push
		input																		vec_v_en,
		output	[31:0]													vec_v_ai,
		// Vector w Push
		output																	vec_w_en,
		output	[95:0]													vec_w_ai,
		// Vector w Push
		input																		vec_wxc_valid,
		output																	vec_wxc_en,
		output	[95:0]													vec_wxc_ai,
		// Vector xc Push
		output																	vec_xc_en,
		output	reg	[191:0]											vec_xc_ai,
		// Inverse Matrix Data Input: m00,m01,m02,m10,...,m22
		input																		res_invc_valid,
		input																		res_invc_last,
		input		[31:0]													res_invc_value0,
		// Delta xc Data Input: n,n-1,n-2,...,0
		input																		xc_valid,
		input																		xc_last,
		input		[5:0]														xc_addr,
		input		[31:0]													xc_data,
		// Delta xc Data AXI Push
		output																	mat_xc_valid,
		output																	mat_xc_last,
		output	reg	[31:0]											mat_xc_data
);


	localparam	DSIZE0	= 288;							// Width of RAM Data
	localparam	ASIZE0	= 10;								// Width of RAM Address
	localparam	NSIZE0 	= 1 << ASIZE0;			// Depth of RAM

	localparam	DSIZE1	= 576;							// Width of RAM Data
	localparam	ASIZE1	= 10;								// Width of RAM Address
	localparam	NSIZE1 	= 1 << ASIZE1;			// Depth of RAM

	localparam	DSIZE2	= 192;							// Width of RAM Data
	localparam	ASIZE2	= 6;								// Width of RAM Address
	localparam	NSIZE2 	= 1 << ASIZE2;			// Depth of RAM

	localparam	DSIZE3	= 128;							// Width of RAM Data
	localparam	ASIZE3	= 4;								// Width of RAM Address
	localparam	NSIZE3 	= 1 << ASIZE3;			// Depth of RAM

	localparam	DSIZE4	= 128;							// Width of RAM Data
	localparam	ASIZE4	= 10;								// Width of RAM Address
	localparam	NSIZE4 	= 1 << ASIZE4;			// Depth of RAM

	localparam	DSIZE5	= 32;								// Width of RAM Data
	localparam	ASIZE5	= 6;								// Width of RAM Address
	localparam	NSIZE5 	= 1 << ASIZE5;			// Depth of RAM

	localparam	DSIZE6	= 192;							// Width of RAM Data
	localparam	ASIZE6	= 4;								// Width of RAM Address
	localparam	NSIZE6 	= 1 << ASIZE5;			// Depth of RAM


	reg																					dp5_avail;
	wire																				dp7_avail;

	// 1	C matrix memory and read processing
	wire																				dp0_we;
	reg		[10:0] 																dp0_waddr;
	wire	[287:0] 															dp0_wdata;
	wire																				dp0_re;
	reg		[10:0] 																dp0_raddr;
	wire	[287:0] 															dp0_rdata;

	wire																				dp0_avail;
	reg																					dp0_push;
	reg																					dp0_re_d1,dp0_re_d2,dp0_re_d3,dp0_re_d4,dp0_re_d5,dp0_re_d6,dp0_re_d7,dp0_re_d8,dp0_re_d9;
	reg		[1:0]																	mat_c_ready_d1;

		// Write and read of memory
	assign	dp0_we = mat_c_rvalid;
	assign	dp0_wdata = mat_c_rdata;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp0_waddr <= 11'd0;
	  else if(ba_set)
	  	dp0_waddr <= 11'd0;
	  else if(dp0_we)
	  	dp0_waddr <= dp0_waddr + 1'b1;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp0_raddr <= 11'd0;
	  else if(ba_set)
	  	dp0_raddr <= 11'd0;
	  else if(dp0_re)
	  	dp0_raddr <= dp0_raddr + 1'b1;
	end

		// Pushing data
	assign	dp0_avail = dp0_waddr != dp0_raddr;
	assign	dp0_re = !dp0_push & dp0_avail & (mat_c_ready[0] | mat_c_ready[1]);

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp0_push <= 1'b0;
	  else if(dp0_re)
	  	dp0_push <= 1'b1;
	  else if(dp0_re_d9)
	  	dp0_push <= 1'b0;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  begin
	  	dp0_re_d1 <= 1'b0;
	  	dp0_re_d2 <= 1'b0;
	  	dp0_re_d3 <= 1'b0;
	  	dp0_re_d4 <= 1'b0;
	  	dp0_re_d5 <= 1'b0;
	  	dp0_re_d6 <= 1'b0;
	  	dp0_re_d7 <= 1'b0;
	  	dp0_re_d8 <= 1'b0;
	  	dp0_re_d9 <= 1'b0;
	  end
	  else
	  begin
	  	dp0_re_d1 <= dp0_re;
	  	dp0_re_d2 <= dp0_re_d1;
	  	dp0_re_d3 <= dp0_re_d2;
	  	dp0_re_d4 <= dp0_re_d3;
	  	dp0_re_d5 <= dp0_re_d4;
	  	dp0_re_d6 <= dp0_re_d5;
	  	dp0_re_d7 <= dp0_re_d6;
	  	dp0_re_d8 <= dp0_re_d7;
	  	dp0_re_d9 <= dp0_re_d8;
	  end
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	mat_c_ready_d1 <= 2'd0;
	  else
	  	mat_c_ready_d1 <= mat_c_ready;
	end

	assign	mat_c_en = dp0_re_d1 & mat_c_ready_d1[0] ? 2'b01 : dp0_re_d1 & mat_c_ready_d1[1] ? 2'b10 : 2'b00;
	assign	mat_c_ai = dp0_rdata;

	blkram_syn #(
		.NSIZE(NSIZE0),
		.DSIZE(DSIZE0),
		.ASIZE(ASIZE0)
	) ram_c (
		.clk											(aclk),												//	input             											clk,
		.wen											(dp0_we),											//	input																		wen,
		.waddr										(dp0_waddr),									//	input		[ASIZE-1:0]											waddr,
		.din											(dp0_wdata),									//	input 	[DSIZE-1:0]  										din,
		.ren											(dp0_re),											//	input																		ren,
		.raddr										(dp0_raddr), 									//	input		[ASIZE-1:0]											raddr,
		.dout											(dp0_rdata) 									//	output	reg	[DSIZE-1:0]  								dout
	);


	// 2	E matrix memory and read processing
	reg																					dp1_state0,dp1_state1,dp1_state2;

	wire	[9:0]																	dp1_we;
	reg		[10:0] 																dp1_waddr;
	wire	[575:0] 															dp1_wdata;
	wire	[9:0]																	dp1_re;
	reg		[10:0] 																dp1_raddr;
	wire	[575:0] 															dp1_rdata0,dp1_rdata1,dp1_rdata2,dp1_rdata3,dp1_rdata4,dp1_rdata5,dp1_rdata6,dp1_rdata7,dp1_rdata8,dp1_rdata9;
	reg																					dp1_avail;

	wire																				pose_lg_or_sm;
	wire	[3:0]																	pose_mux;
	reg		[3:0]																	dp1_pose_cnt;
	reg		[10:0]																dp1_landmark_cnt;
	reg		[3:0]																	dp1_line_cnt;
	reg		[7:0]																	dp1_delay;
	wire																				dp1_rd_rst;
	reg																					dp1_frame_work;
	reg																					dp1_line_work;

	wire																				dp1_pose_first,dp1_pose_last;
	wire																				dp1_re_begin,dp1_re_end;
	reg																					dp1_rd_en,dp1_rd_en_d1,dp1_rd_en_d2;
	wire																				dp1_re0;
	reg		[9:0]																	dp1_re_mux;
	wire	[9:0]																	dp1_ret;
	reg		[9:0]																	dp1_ret_mux;
	reg																					dp1_re0_d1,dp1_re0_d2;
	reg		[9:0]																	dp1_re_d1;
	reg		[9:0]																	dp1_ret_d1;
	wire	[575:0] 															dp1_rdata_mux;
	wire	[575:0] 															dp1_retdata_mux;
	reg		[575:0]																dp1_retdata;
	wire	[31:0]																dp1_m00,dp1_m01,dp1_m02,dp1_m10,dp1_m11,dp1_m12,dp1_m20,dp1_m21,dp1_m22;
	wire	[31:0]																dp1_m30,dp1_m31,dp1_m32,dp1_m40,dp1_m41,dp1_m43,dp1_m50,dp1_m51,dp1_m52;
	wire	[1:0]																	dp1_e_instruct;
	reg		[1:0]																	dp1_e_ins_d1,dp1_e_ins_d2;

		// Read state control
		//POSE_NUM次是EC-1*ET的计算
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp1_state0 <= 1'b0;
	  else if(ba_set)
	  	dp1_state0 <= 1'b1;
	  else if(dp1_re_end && (dp1_line_cnt == POSE_NUM - 1'b1))
	  	dp1_state0 <= 1'b0;
	end

		//第POSE_NUM+1次是EC-1*w的计算
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp1_state1 <= 1'b0;
	  else if(dp1_re_end && (dp1_line_cnt == POSE_NUM - 1'b1))
	  	dp1_state1 <= 1'b1;
	  else if(dp1_state1 & dp1_rd_rst)
	  	dp1_state1 <= 1'b0;
	end

		//第POSE_NUM+2次是ET*Δxc的计算
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp1_state2 <= 1'b0;
	  else if(dp7_avail)
	  	dp1_state2 <= 1'b1;
	  else if(dp1_state2 & dp1_rd_rst)
	  	dp1_state2 <= 1'b0;
	end

		// Write and read of memory
	assign	dp1_we = mat_e_rvalid;
	assign	dp1_wdata = mat_e_rdata;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp1_waddr <= 11'd0;
	  else if(ba_set | mat_e_rlast)
	  	dp1_waddr <= 11'd0;
	  else if(dp1_we > 10'd0)
	  	dp1_waddr <= dp1_waddr + 1'b1;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp1_raddr <= 11'd0;
	  else if(ba_set | dp1_rd_rst)
	  	dp1_raddr <= 11'd0;
	  else if(dp1_pose_last)
	  	dp1_raddr <= dp1_raddr + 1'b1;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp1_avail <= 1'b0;
	  else if(ba_set)
	  	dp1_avail <= 1'b0;
	  else if(mat_e_reol)
	  	dp1_avail <= 1'b1;
	end

		// Read control
			// pose_lg_or_sm信号的使用是与后面mat_e_invc_et模块累加的8个时钟延时匹配，只能大于等于延时，不能小于延时
	assign	pose_lg_or_sm = (POSE_NUM > 4'd8) ? 1'b1 : 1'b0;
	assign	pose_mux = dp1_state2 ? 4'd10 : pose_lg_or_sm ? POSE_NUM : 4'd9;

		// column and row read data positioning
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp1_pose_cnt <= 4'd0;
	  else if(ba_set)
	  	dp1_pose_cnt <= 4'd0;
	  else if(dp1_rd_en)
	  begin
	  	if(dp1_pose_cnt == pose_mux - 1'b1)
	  		dp1_pose_cnt <= 4'd0;
	  	else
	  		dp1_pose_cnt <= dp1_pose_cnt + 1'b1;
	  end
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp1_landmark_cnt <= 11'd0;
	  else if(ba_set | dp1_rd_rst)
	  	dp1_landmark_cnt <= 11'd0;
	  else if(dp1_pose_last)
	  	dp1_landmark_cnt <= dp1_landmark_cnt + 1'b1;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp1_line_cnt <= 4'd0;
	  else if(ba_set)
	  	dp1_line_cnt <= 4'd0;
	  else if(dp1_re_end)
	  	dp1_line_cnt <= dp1_line_cnt + 1'b1;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp1_delay <= 8'd255;
	  else if(dp1_re_end)
	  	dp1_delay <= 8'd0;
	  else if(dp1_line_cnt != 8'd255)
	  	dp1_delay <= dp1_delay + 1'b1;
	  else
	  	dp1_delay <= dp1_delay;
	end

	assign	dp1_rd_rst = dp1_delay == 8'd224;

		// read data control
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp1_frame_work <= 1'b0;
	  else if(ba_set)
	  	dp1_frame_work <= 1'b1;
	  //else if(dp1_re_end && (dp1_line_cnt == POSE_NUM - 1'b1))
	  //要读POSE_NUM+1次，其中POSE_NUM次是EC-1*ET的计算，第POSE_NUM+1次是EC-1*w的计算
	  else if(dp1_re_end && (dp1_line_cnt == POSE_NUM))
	  	dp1_frame_work <= 1'b0;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp1_line_work <= 1'b1;
	  else if(ba_set | dp1_rd_rst)
	  	dp1_line_work <= 1'b1;
	  else if(dp1_re_end)
	  	dp1_line_work <= 1'b0;
	end

	assign	dp1_pose_first = dp1_pose_cnt == 4'd0;
	assign	dp1_pose_last = dp1_rd_en && (dp1_pose_cnt == pose_mux - 1'b1);
	assign	dp1_re_begin = dp1_frame_work & dp1_line_work & !dp1_rd_en & dp1_avail & dp5_avail & dp1_pose_first | dp1_state2 & dp1_line_work & !dp1_rd_en & dp1_pose_first;
	assign	dp1_re_end = dp1_pose_last && (dp1_landmark_cnt == LANDMARK_NUM - 1'b1);

		// Pushing data
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp1_rd_en <= 1'b0;
	  else if(dp1_re_begin)
	  	dp1_rd_en <= 1'b1;
	  else if(dp1_re_end)
	  	dp1_rd_en <= 1'b0;
	end

		//截取dp1_rd_en的部分有效信号是与后面mat_e_invc_et模块累加的延时匹配，只能大于等于延时，不能小于延时
	assign	dp1_re0 = pose_lg_or_sm ? dp1_rd_en : dp1_rd_en && (dp1_pose_cnt <= POSE_NUM - 1'b1);

		// read matrix E data for calculation
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp1_re_mux <= 10'd1;
	  else if(ba_set | dp1_pose_last)
	  	dp1_re_mux <= 10'd1;
	  else if(dp1_re0)
	  	dp1_re_mux <= {dp1_re_mux[8:0],dp1_re_mux[9]};
	end

	assign	dp1_re = {10{dp1_re0}} & dp1_re_mux;

		// read matrix E data for matrix transposition
	assign	dp1_ret = {10{dp1_re0}} & dp1_ret_mux & {10{dp1_state0}};

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp1_ret_mux <= 10'd1;
	  else if(ba_set)
	  	dp1_ret_mux <= 10'd1;
	  else if(dp1_rd_rst)
	  	dp1_ret_mux <= {dp1_ret_mux[8:0],dp1_ret_mux[9]};
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  begin
			dp1_re0_d1 <= 1'b0;
			dp1_re0_d2 <= 1'b0;

	  	dp1_re_d1  <= 10'd0;
			dp1_ret_d1 <= 10'd0;

			dp1_rd_en_d1 <= 1'b0;
			dp1_rd_en_d2 <= 1'b0;
	  end
	  else
	  begin
			dp1_re0_d1 <= dp1_re0;
			dp1_re0_d2 <= dp1_re0_d1;

	  	dp1_re_d1  <= dp1_re;
			dp1_ret_d1 <= dp1_ret;

			dp1_rd_en_d1 <= dp1_rd_en;
			dp1_rd_en_d2 <= dp1_rd_en_d1;
	  end
	end

		// matrix E data multiplex and output
	assign	dp1_rdata_mux = dp1_re_d1[0] ? dp1_rdata0 : dp1_re_d1[1] ? dp1_rdata1 : dp1_re_d1[2] ? dp1_rdata2 : dp1_re_d1[3] ? dp1_rdata3 : dp1_re_d1[4] ? dp1_rdata4 :
											 		dp1_re_d1[5] ? dp1_rdata5 : dp1_re_d1[6] ? dp1_rdata6 : dp1_re_d1[7] ? dp1_rdata7 : dp1_re_d1[8] ? dp1_rdata8 : dp1_re_d1[9] ? dp1_rdata9 : 576'd0;

	assign	mat_e_en = dp1_re0_d2 & (dp1_state0 | dp1_state1);

	always @(posedge aclk)
	begin
	  if(dp1_re0_d1 & (dp1_state0 | dp1_state1))
	  	mat_e_ai <= dp1_rdata_mux;
	end

		// matrix E data transposition multiplex and output
	assign	dp1_retdata_mux = dp1_ret_d1[0] ? dp1_rdata0 : dp1_ret_d1[1] ? dp1_rdata1 : dp1_ret_d1[2] ? dp1_rdata2 : dp1_ret_d1[3] ? dp1_rdata3 : dp1_ret_d1[4] ? dp1_rdata4 :
											 			dp1_ret_d1[5] ? dp1_rdata5 : dp1_ret_d1[6] ? dp1_rdata6 : dp1_ret_d1[7] ? dp1_rdata7 : dp1_ret_d1[8] ? dp1_rdata8 : dp1_ret_d1[9] ? dp1_rdata9 : 576'd0;

	always @(posedge aclk)
	begin
	  if(dp1_re0_d1 & dp1_state0)
	  	dp1_retdata <= dp1_retdata_mux;
	  else if(dp1_rd_en_d1 & dp1_state2)
	  	dp1_retdata <= dp1_rdata_mux;
	end

	assign	dp1_m00 = dp1_retdata[32*1 -1:32*0];
	assign	dp1_m01 = dp1_retdata[32*2 -1:32*1];
	assign	dp1_m02 = dp1_retdata[32*3 -1:32*2];
	assign	dp1_m10 = dp1_retdata[32*4 -1:32*3];
	assign	dp1_m11 = dp1_retdata[32*5 -1:32*4];
	assign	dp1_m12 = dp1_retdata[32*6 -1:32*5];
	assign	dp1_m20 = dp1_retdata[32*7 -1:32*6];
	assign	dp1_m21 = dp1_retdata[32*8 -1:32*7];
	assign	dp1_m22 = dp1_retdata[32*9 -1:32*8];
	assign	dp1_m30 = dp1_retdata[32*10-1:32*9];
	assign	dp1_m31 = dp1_retdata[32*11-1:32*10];
	assign	dp1_m32 = dp1_retdata[32*12-1:32*11];
	assign	dp1_m40 = dp1_retdata[32*13-1:32*12];
	assign	dp1_m41 = dp1_retdata[32*14-1:32*13];
	assign	dp1_m43 = dp1_retdata[32*15-1:32*14];
	assign	dp1_m50 = dp1_retdata[32*16-1:32*15];
	assign	dp1_m51 = dp1_retdata[32*17-1:32*16];
	assign	dp1_m52 = dp1_retdata[32*18-1:32*17];

	assign	mat_et_en = dp1_re0_d2 & dp1_state0;
	assign	mat_et_ai = {dp1_m52,dp1_m43,dp1_m32,dp1_m22,dp1_m12,dp1_m02,
											 dp1_m51,dp1_m41,dp1_m31,dp1_m21,dp1_m11,dp1_m01,
											 dp1_m50,dp1_m40,dp1_m30,dp1_m20,dp1_m10,dp1_m00};

	assign	mat_etxc_en = dp1_rd_en_d2 & dp1_state2;
	assign	mat_etxc_ai = mat_et_ai;

		// matrix E data program instruction
	assign	dp1_e_instruct = dp1_re0 && (dp1_landmark_cnt == 11'd0) ? 2'b01 : dp1_re0 && (dp1_landmark_cnt == LANDMARK_NUM - 1'b1) && (dp1_pose_cnt == POSE_NUM - 1'b1) ? 2'b10 : 2'b00;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  begin
			dp1_e_ins_d1 <= 2'd0;
			dp1_e_ins_d2 <= 2'd0;
	  end
	  else
	  begin
			dp1_e_ins_d1 <= dp1_e_instruct;
			dp1_e_ins_d2 <= dp1_e_ins_d1;
	  end
	end

	assign	mat_e_state0 = dp1_state0;
	assign	mat_e_state1 = dp1_state1;
	assign	mat_e_state2 = dp1_state2;
	assign	mat_e_ins_en = dp1_re0_d2 & (dp1_state0 | dp1_state1);
	assign	mat_e_ins = dp1_e_ins_d2;

	blkram_syn #(
		.NSIZE(NSIZE1),
		.DSIZE(DSIZE1),
		.ASIZE(ASIZE1)
	) ram_e0 (
		.clk											(aclk),												//	input             											clk,
		.wen											(dp1_we[0]),									//	input																		wen,
		.waddr										(dp1_waddr),									//	input		[ASIZE-1:0]											waddr,
		.din											(dp1_wdata),									//	input 	[DSIZE-1:0]  										din,
		.ren											(dp1_re[0] | dp1_ret[0]),			//	input																		ren,
		.raddr										(dp1_raddr), 									//	input		[ASIZE-1:0]											raddr,
		.dout											(dp1_rdata0) 									//	output	reg	[DSIZE-1:0]  								dout
	);

	blkram_syn #(
		.NSIZE(NSIZE1),
		.DSIZE(DSIZE1),
		.ASIZE(ASIZE1)
	) ram_e1 (
		.clk											(aclk),												//	input             											clk,
		.wen											(dp1_we[1]),									//	input																		wen,
		.waddr										(dp1_waddr),									//	input		[ASIZE-1:0]											waddr,
		.din											(dp1_wdata),									//	input 	[DSIZE-1:0]  										din,
		.ren											(dp1_re[1] | dp1_ret[1]),			//	input																		ren,
		.raddr										(dp1_raddr), 									//	input		[ASIZE-1:0]											raddr,
		.dout											(dp1_rdata1) 									//	output	reg	[DSIZE-1:0]  								dout
	);

	blkram_syn #(
		.NSIZE(NSIZE1),
		.DSIZE(DSIZE1),
		.ASIZE(ASIZE1)
	) ram_e2 (
		.clk											(aclk),												//	input             											clk,
		.wen											(dp1_we[2]),									//	input																		wen,
		.waddr										(dp1_waddr),									//	input		[ASIZE-1:0]											waddr,
		.din											(dp1_wdata),									//	input 	[DSIZE-1:0]  										din,
		.ren											(dp1_re[2] | dp1_ret[2]),			//	input																		ren,
		.raddr										(dp1_raddr), 									//	input		[ASIZE-1:0]											raddr,
		.dout											(dp1_rdata2) 									//	output	reg	[DSIZE-1:0]  								dout
	);

	blkram_syn #(
		.NSIZE(NSIZE1),
		.DSIZE(DSIZE1),
		.ASIZE(ASIZE1)
	) ram_e3 (
		.clk											(aclk),												//	input             											clk,
		.wen											(dp1_we[3]),									//	input																		wen,
		.waddr										(dp1_waddr),									//	input		[ASIZE-1:0]											waddr,
		.din											(dp1_wdata),									//	input 	[DSIZE-1:0]  										din,
		.ren											(dp1_re[3] | dp1_ret[3]),			//	input																		ren,
		.raddr										(dp1_raddr), 									//	input		[ASIZE-1:0]											raddr,
		.dout											(dp1_rdata3) 									//	output	reg	[DSIZE-1:0]  								dout
	);

	blkram_syn #(
		.NSIZE(NSIZE1),
		.DSIZE(DSIZE1),
		.ASIZE(ASIZE1)
	) ram_e4 (
		.clk											(aclk),												//	input             											clk,
		.wen											(dp1_we[4]),									//	input																		wen,
		.waddr										(dp1_waddr),									//	input		[ASIZE-1:0]											waddr,
		.din											(dp1_wdata),									//	input 	[DSIZE-1:0]  										din,
		.ren											(dp1_re[4] | dp1_ret[4]),			//	input																		ren,
		.raddr										(dp1_raddr), 									//	input		[ASIZE-1:0]											raddr,
		.dout											(dp1_rdata4) 									//	output	reg	[DSIZE-1:0]  								dout
	);

	blkram_syn #(
		.NSIZE(NSIZE1),
		.DSIZE(DSIZE1),
		.ASIZE(ASIZE1)
	) ram_e5 (
		.clk											(aclk),												//	input             											clk,
		.wen											(dp1_we[5]),									//	input																		wen,
		.waddr										(dp1_waddr),									//	input		[ASIZE-1:0]											waddr,
		.din											(dp1_wdata),									//	input 	[DSIZE-1:0]  										din,
		.ren											(dp1_re[5] | dp1_ret[5]),			//	input																		ren,
		.raddr										(dp1_raddr), 									//	input		[ASIZE-1:0]											raddr,
		.dout											(dp1_rdata5) 									//	output	reg	[DSIZE-1:0]  								dout
	);

	blkram_syn #(
		.NSIZE(NSIZE1),
		.DSIZE(DSIZE1),
		.ASIZE(ASIZE1)
	) ram_e6 (
		.clk											(aclk),												//	input             											clk,
		.wen											(dp1_we[6]),									//	input																		wen,
		.waddr										(dp1_waddr),									//	input		[ASIZE-1:0]											waddr,
		.din											(dp1_wdata),									//	input 	[DSIZE-1:0]  										din,
		.ren											(dp1_re[6] | dp1_ret[6]),			//	input																		ren,
		.raddr										(dp1_raddr), 									//	input		[ASIZE-1:0]											raddr,
		.dout											(dp1_rdata6) 									//	output	reg	[DSIZE-1:0]  								dout
	);

	blkram_syn #(
		.NSIZE(NSIZE1),
		.DSIZE(DSIZE1),
		.ASIZE(ASIZE1)
	) ram_e7 (
		.clk											(aclk),												//	input             											clk,
		.wen											(dp1_we[7]),									//	input																		wen,
		.waddr										(dp1_waddr),									//	input		[ASIZE-1:0]											waddr,
		.din											(dp1_wdata),									//	input 	[DSIZE-1:0]  										din,
		.ren											(dp1_re[7] | dp1_ret[7]),			//	input																		ren,
		.raddr										(dp1_raddr), 									//	input		[ASIZE-1:0]											raddr,
		.dout											(dp1_rdata7) 									//	output	reg	[DSIZE-1:0]  								dout
	);

	blkram_syn #(
		.NSIZE(NSIZE1),
		.DSIZE(DSIZE1),
		.ASIZE(ASIZE1)
	) ram_e8 (
		.clk											(aclk),												//	input             											clk,
		.wen											(dp1_we[8]),									//	input																		wen,
		.waddr										(dp1_waddr),									//	input		[ASIZE-1:0]											waddr,
		.din											(dp1_wdata),									//	input 	[DSIZE-1:0]  										din,
		.ren											(dp1_re[8] | dp1_ret[8]),			//	input																		ren,
		.raddr										(dp1_raddr), 									//	input		[ASIZE-1:0]											raddr,
		.dout											(dp1_rdata8) 									//	output	reg	[DSIZE-1:0]  								dout
	);

	blkram_syn #(
		.NSIZE(NSIZE1),
		.DSIZE(DSIZE1),
		.ASIZE(ASIZE1)
	) ram_e9 (
		.clk											(aclk),												//	input             											clk,
		.wen											(dp1_we[9]),									//	input																		wen,
		.waddr										(dp1_waddr),									//	input		[ASIZE-1:0]											waddr,
		.din											(dp1_wdata),									//	input 	[DSIZE-1:0]  										din,
		.ren											(dp1_re[9] | dp1_ret[9]),			//	input																		ren,
		.raddr										(dp1_raddr), 									//	input		[ASIZE-1:0]											raddr,
		.dout											(dp1_rdata9) 									//	output	reg	[DSIZE-1:0]  								dout
	);


	// 3	B matrix memory and read processing
	reg																					mat_b_rvalid_d1;
	reg		[2:0]																	dp2_smux;
	reg		[127:0]																dp2_sdata0,dp2_sdata1,dp2_sdata2;
	reg																					dp2_we0,dp2_we1;

	wire																				dp2_we;
	reg		[5:0] 																dp2_waddr;
	wire	[191:0] 															dp2_wdata;
	wire																				dp2_re;
	reg		[5:0] 																dp2_raddr;
	wire	[191:0] 															dp2_rdata;

	reg																					dp2_re_1st;
	wire																				dp2_empty;

		// Write of memory
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp2_smux <= 3'd1;
	  else if(ba_set)
	  	dp2_smux <= 3'd1;
	  else if(mat_b_rvalid)
	  	dp2_smux <= {dp2_smux[1:0],dp2_smux[2]};
	end

	always @(posedge aclk)
	begin
	  if(mat_b_rvalid & dp2_smux[0])
	  	dp2_sdata0 <= mat_b_rdata;

		if(mat_b_rvalid & dp2_smux[1])
	  	dp2_sdata1 <= mat_b_rdata;

		if(mat_b_rvalid & dp2_smux[2])
	  	dp2_sdata2 <= mat_b_rdata;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  begin
			dp2_we0 <= 1'b0;
			dp2_we1 <= 1'b0;
		end
		else
		begin
			dp2_we0 <= mat_b_rvalid & dp2_smux[1];
			dp2_we1 <= mat_b_rvalid & dp2_smux[2];
		end
	end

	assign	dp2_we = dp2_we0 | dp2_we1;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp2_waddr <= 6'd0;
	  else if(ba_set)
	  	dp2_waddr <= 6'd0;
	  else if(dp2_we)
	  	dp2_waddr <= dp2_waddr + 1'b1;
	end

	assign	dp2_wdata = dp2_we0 ? {dp2_sdata1[63:0],dp2_sdata0} : {dp2_sdata2,dp2_sdata1[127:64]};

		// Pushing data
	assign	dp2_empty = dp2_waddr != dp2_raddr;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp2_re_1st <= 1'b0;
	  else if(ba_set)
	  	dp2_re_1st <= 1'b1;
	  else if(dp2_re_1st & !dp2_empty)
	  	dp2_re_1st <= 1'b0;
	end

	assign	dp2_re = dp2_re_1st | mat_b_en;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp2_raddr <= 6'd0;
	  else if(ba_set)
	  	dp2_raddr <= 6'd0;
	  else if(dp2_re)
	  	dp2_raddr <= dp2_raddr + 1'b1;
	end

	assign	mat_b_ai = dp2_rdata;

	lutram_syn #(
		.NSIZE(NSIZE2),
		.DSIZE(DSIZE2),
		.ASIZE(ASIZE2)
	) ram_b (
		.clk											(aclk),												//	input             											clk,
		.wen											(dp2_we),											//	input																		wen,
		.waddr										(dp2_waddr),									//	input		[ASIZE-1:0]											waddr,
		.din											(dp2_wdata),									//	input 	[DSIZE-1:0]  										din,
		.ren											(dp2_re),											//	input																		ren,
		.raddr										(dp2_raddr), 									//	input		[ASIZE-1:0]											raddr,
		.dout											(dp2_rdata) 									//	output	reg	[DSIZE-1:0]  								dout
	);


	// 4	V vector memory and read processing
	wire																				dp3_we;
	wire	[127:0]																dp3_wdata;
	wire																				dp3_full;
	wire																				dp3_re;
	wire	[127:0]																dp3_rdata;
	wire																				dp3_empty;

	reg																					dp3_re_1st;
	reg		[3:0]																	dp3_rdmux;
	reg		[31:0]																dp3_rdata0,dp3_rdata1,dp3_rdata2,dp3_rdata3;

		// Write of memory
	assign	dp3_we = vec_v_rvalid & !dp3_full;
	assign	dp3_wdata = vec_v_rdata;

		// Pushing data
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp3_re_1st <= 1'b0;
	  else if(ba_set)
	  	dp3_re_1st <= 1'b1;
	  else if(dp3_re_1st & !dp3_empty)
	  	dp3_re_1st <= 1'b0;
	end

	assign	dp3_re = (dp3_re_1st | vec_v_en & dp3_rdmux[3]) & !dp3_empty;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp3_rdmux <= 4'd1;
	  else if(ba_set)
	  	dp3_rdmux <= 4'd1;
	  else if(vec_v_en)
	  	dp3_rdmux <= {dp3_rdmux[2:0],dp3_rdmux[3]};
	end

	always @(posedge aclk)
	begin
	  if(dp3_re)
	  begin
			dp3_rdata0 <= dp3_rdata[31:0];
			dp3_rdata1 <= dp3_rdata[63:32];
			dp3_rdata2 <= dp3_rdata[95:64];
			dp3_rdata3 <= dp3_rdata[127:96];
	  end
	  else if(vec_v_en & (dp3_rdmux[0] | dp3_rdmux[1] | dp3_rdmux[2]))
	  begin
			dp3_rdata0 <= dp3_rdata1;
			dp3_rdata1 <= dp3_rdata2;
			dp3_rdata2 <= dp3_rdata3;
			dp3_rdata3 <= 32'd0;
	  end
	end

	assign	vec_v_ai = dp3_rdata0;

	sfifo_s1_lram #(
		.DSIZE(DSIZE3),
		.ASIZE(ASIZE3)
	) ram_v (
		.clk											(aclk),												//	input             											clk,
		.srst											(!aresetn | ba_set),					//	input             											srst,
		.wr_en										(dp3_we),											//	input             											wr_en,
		.din											(dp3_wdata),									//	input 	[DSIZE-1:0]  										din,
		.full											(dp3_full),										//	output 			         										full,
		.rd_en										(dp3_re),											//	input              											rd_en,
		.dout											(dp3_rdata),									//	output	[DSIZE-1:0] 										dout,
		.empty										(dp3_empty)										//	output 			         										empty
	);


	// 5	W vector memory and read processing
	wire																				dp4_we;
	reg		[9:0] 																dp4_waddr;
	wire	[127:0] 															dp4_wdata;
	wire																				dp4_re;
	reg		[9:0] 																dp4_raddr;
	wire	[127:0] 															dp4_rdata;

	reg																					dp4_re_d1;
	reg																					dp4_re_wxc_d1,dp4_re_wxc_d2;
	reg		[3:0]																	dp4_rdmux,dp4_rdmux_d1;
	reg		[31:0]																dp4_rdata0,dp4_rdata1,dp4_rdata2,dp4_rdata3,dp4_rdata4,dp4_rdata5;

		// Write of memory
	assign	dp4_we = vec_w_rvalid;
	assign	dp4_wdata = vec_w_rdata;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp4_waddr <= 10'd0;
	  else if(ba_set)
	  	dp4_waddr <= 10'd0;
	  else if(dp4_we)
	  	dp4_waddr <= dp4_waddr + 1'b1;
	end

		// Pushing data
	assign	dp4_re = dp1_state1 & dp1_re0 | vec_wxc_valid & (dp4_rdmux[0] | dp4_rdmux[1] | dp4_rdmux[2]);

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp4_raddr <= 10'd0;
	  else if(ba_set | dp1_rd_rst)
	  	dp4_raddr <= 10'd0;
	  else if((dp1_state1 & dp1_pose_last | vec_wxc_valid) & (dp4_rdmux[0] | dp4_rdmux[1] | dp4_rdmux[2]))
	  	dp4_raddr <= dp4_raddr + 1'b1;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp4_rdmux <= 4'd1;
	  else if(ba_set | dp1_rd_rst)
	  	dp4_rdmux <= 4'd1;
	  else if(dp1_state1 & dp1_pose_last | vec_wxc_valid)
	  	dp4_rdmux <= {dp4_rdmux[2:0],dp4_rdmux[3]};
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  begin
	  	dp4_re_d1	 	  <= 1'b0;
	  	dp4_re_wxc_d1 <= 1'b0;
	  	dp4_re_wxc_d2 <= 1'b0;
	  	dp4_rdmux_d1  <= 4'd0;
	  end
	  else
	  begin
	  	dp4_re_d1	 	  <= dp4_re;
	  	dp4_re_wxc_d1 <= vec_wxc_valid;
	  	dp4_re_wxc_d2 <= dp4_re_wxc_d1;
	  	dp4_rdmux_d1  <= dp4_rdmux;
	  end
	end

	always @(posedge aclk)
	begin
	  if((dp4_re_d1 & dp1_state1 | dp4_re_wxc_d1) & dp4_rdmux_d1[0])
	  begin
			dp4_rdata0 <= dp4_rdata[31:0];
			dp4_rdata1 <= dp4_rdata[63:32];
			dp4_rdata2 <= dp4_rdata[95:64];
			dp4_rdata3 <= dp4_rdata[127:96];
	  end
		if((dp4_re_d1 & dp1_state1 | dp4_re_wxc_d1) & dp4_rdmux_d1[1])
	  begin
			dp4_rdata0 <= dp4_rdata3;
			dp4_rdata1 <= dp4_rdata[31:0];
			dp4_rdata2 <= dp4_rdata[63:32];
			dp4_rdata3 <= dp4_rdata[95:64];
			dp4_rdata4 <= dp4_rdata[127:96];
	  end
	  if((dp4_re_d1 & dp1_state1 | dp4_re_wxc_d1) & dp4_rdmux_d1[2])
	  begin
			dp4_rdata0 <= dp4_rdata3;
			dp4_rdata1 <= dp4_rdata4;
			dp4_rdata2 <= dp4_rdata[31:0];
			dp4_rdata3 <= dp4_rdata[63:32];
			dp4_rdata4 <= dp4_rdata[95:64];
			dp4_rdata5 <= dp4_rdata[127:96];
	  end
	  if((dp4_re_d1 & dp1_state1 | dp4_re_wxc_d1) & dp4_rdmux_d1[3])
	  begin
			dp4_rdata0 <= dp4_rdata3;
			dp4_rdata1 <= dp4_rdata4;
			dp4_rdata2 <= dp4_rdata5;
	  end
	end

	assign	vec_w_en = dp1_re0_d2 & dp1_state1;
	assign	vec_w_ai = {dp4_rdata2,dp4_rdata1,dp4_rdata0};

	assign	vec_wxc_en = dp4_re_wxc_d2;
	assign	vec_wxc_ai = {dp4_rdata2,dp4_rdata1,dp4_rdata0};

	blkram_syn #(
		.NSIZE(NSIZE4),
		.DSIZE(DSIZE4),
		.ASIZE(ASIZE4)
	) ram_w (
		.clk											(aclk),												//	input             											clk,
		.wen											(dp4_we),											//	input																		wen,
		.waddr										(dp4_waddr),									//	input		[ASIZE-1:0]											waddr,
		.din											(dp4_wdata),									//	input 	[DSIZE-1:0]  										din,
		.ren											(dp4_re),											//	input																		ren,
		.raddr										(dp4_raddr), 									//	input		[ASIZE-1:0]											raddr,
		.dout											(dp4_rdata) 									//	output	reg	[DSIZE-1:0]  								dout
	);


	// 6	Inverse matrix C memory and read processing
	reg		[287:0]																dp5_sdata;
	reg																					dp5_we,dp5_we_d1;
	reg		[10:0] 																dp5_waddr;
	wire	[287:0] 															dp5_wdata;
	wire																				dp5_re;
	reg		[10:0] 																dp5_raddr;
	wire	[287:0] 															dp5_rdata;
	reg		[287:0] 															dp5_rdata_d1;

	wire																				dp5_xp_rst;
	reg																					mat_xp_valid_d1,mat_xp_valid_d2;

		// Write of memory
	always @(posedge aclk)
	begin
	  if(res_invc_valid)
	  	dp5_sdata <= {res_invc_value0,dp5_sdata[287:32]};
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  begin
	  	dp5_we 		<= 1'b0;
	  	dp5_we_d1	<= 1'b0;
	  end
	  else
	  begin
	  	dp5_we 		<= res_invc_last;
	  	dp5_we_d1	<= dp5_we;
	  end
	end

	assign	dp5_wdata = dp5_sdata;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp5_waddr <= 11'd0;
	  else if(ba_set)
	  	dp5_waddr <= 11'd0;
	  else if(dp5_we)
	  	dp5_waddr <= dp5_waddr + 1'b1;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp5_avail <= 1'b0;
	  else if(ba_set)
	  	dp5_avail <= 1'b0;
	  else if(dp5_we_d1 && (dp5_waddr == LANDMARK_NUM))
	  	dp5_avail <= 1'b1;
	end

	assign	dp5_re = dp1_re0 | mat_xp_valid;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp5_raddr <= 11'd0;
	  else if(ba_set | dp1_rd_rst)
	  	dp5_raddr <= 11'd0;
	  else if(dp1_pose_last | mat_xp_valid)
	  	dp5_raddr <= dp5_raddr + 1'b1;
	end

		// (Inverse C) x (w - ET × Δxc) data read
	assign	dp5_xp_rst = mat_xp_valid_d1 && (dp5_raddr == LANDMARK_NUM);

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  begin
	  	mat_xp_valid_d1 <= 1'b0;
	  	mat_xp_valid_d2	<= 1'b0;
	  end
	  else
	  begin
	  	mat_xp_valid_d1 <= mat_xp_valid;
	  	mat_xp_valid_d2	<= mat_xp_valid_d1;
	  end
	end

		// Pushing data
	always @(posedge aclk)
	begin
	  if(dp1_re0_d1 | mat_xp_valid_d1)
	  	dp5_rdata_d1 <= dp5_rdata;
	end

	assign	mat_invc_en = dp1_re0_d2 & dp1_state0;
	assign	mat_invc_ai = dp5_rdata_d1;

	assign	mat_invcxp_en = mat_xp_valid_d2;
	assign	mat_invcxp_ai = dp5_rdata_d1;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	mat_invcxp_last <= 1'b0;
	  else
	  	mat_invcxp_last <= dp5_xp_rst;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	mat_xp_state <= 1'b0;
	  else if(dp7_avail)
	  	mat_xp_state <= 1'b1;
	  else if(mat_xp_last)
	  	mat_xp_state <= 1'b0;
	end

	blkram_syn #(
		.NSIZE(NSIZE0),
		.DSIZE(DSIZE0),
		.ASIZE(ASIZE0)
	) ram_invc (
		.clk											(aclk),												//	input             											clk,
		.wen											(dp5_we),											//	input																		wen,
		.waddr										(dp5_waddr),									//	input		[ASIZE-1:0]											waddr,
		.din											(dp5_wdata),									//	input 	[DSIZE-1:0]  										din,
		.ren											(dp5_re),											//	input																		ren,
		.raddr										(dp5_raddr), 									//	input		[ASIZE-1:0]											raddr,
		.dout											(dp5_rdata) 									//	output	reg	[DSIZE-1:0]  								dout
	);


	// 7	Delta xc memory and read processing
	wire																				dp6_we;
	wire	[5:0] 																dp6_waddr;
	wire	[31:0] 																dp6_wdata;
	reg																					dp6_re;
	reg		[5:0] 																dp6_raddr;
	wire	[31:0] 																dp6_rdata;

	reg																					xi_last_d1,xi_last_d2;
	reg		[2:0]																	dp6_re_cnt;
	reg		[3:0]																	dp6_pose_cnt;
	reg																					dp6_re_d1,dp6_re_d2;
	wire																				dp6_merge;
	reg																					dp6_merge_d1,dp6_merge_d2;
	reg		[191:0]																dp6_sdata;

	wire																				dp7_we;
	reg		[3:0] 																dp7_waddr;
	wire	[191:0] 															dp7_wdata;
	wire																				dp7_re;
	reg		[3:0] 																dp7_raddr;
	wire	[191:0] 															dp7_rdata;
	wire	[191:0] 															dp7_rdata_mux;

		// Write of memory
	assign	dp6_we = xc_valid;
	assign	dp6_waddr = xc_addr;
	assign	dp6_wdata = xc_data;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  begin
	  	xi_last_d1 <= 1'b0;
	  	xi_last_d2 <= 1'b0;
	  end
	  else
	  begin
	  	xi_last_d1 <= xc_last;
	  	xi_last_d2 <= xi_last_d1;
	  end
	end

		// Read of memory, 6 32-bit data merge 1 192-bit data
	assign	dp7_avail = dp6_re && (dp6_re_cnt == 3'd5) && (dp6_pose_cnt == POSE_NUM - 1'b1);

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp6_re <= 1'b0;
	  else if(xi_last_d2)
	  	dp6_re <= 1'b1;
	  else if(dp7_avail)
	  	dp6_re <= 1'b0;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp6_raddr <= 6'd0;
	  else if(dp6_re)
	  	dp6_raddr <= dp6_raddr + 1'b1;
	  else
	  	dp6_raddr <= 6'd0;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp6_re_cnt <= 3'd0;
	  else if(dp6_re)
	  begin
	  	if(dp6_re_cnt == 3'd5)
	  		dp6_re_cnt <= 3'd0;
	  	else
	  		dp6_re_cnt <= dp6_re_cnt + 1'b1;
	  end
	  else
	  	dp6_re_cnt <= 3'd0;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp6_pose_cnt <= 4'd0;
	  else if(ba_set)
	  	dp6_pose_cnt <= 4'd0;
	  else if(dp6_re && (dp6_re_cnt == 3'd5))
	  	dp6_pose_cnt <= dp6_pose_cnt + 1'b1;
	end

	assign	dp6_merge = dp6_re && (dp6_re_cnt == 3'd5);

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  begin
	  	dp6_re_d1 	 <= 1'b0;
	  	dp6_re_d2 	 <= 1'b0;
	  	dp6_merge_d1 <= 1'b0;
	  	dp6_merge_d2 <= 1'b0;
	  end
	  else
	  begin
	  	dp6_re_d1 	 <= dp6_re;
	  	dp6_re_d2 	 <= dp6_re_d1;
	  	dp6_merge_d1 <= dp6_merge;
	  	dp6_merge_d2 <= dp6_merge_d1;
	  end
	end

	always @(posedge aclk)
	begin
	  if(dp6_re_d1)
	  	dp6_sdata <= {dp6_rdata,dp6_sdata[191:32]};
	end

		// Pushing data to axi
	assign	mat_xc_valid = dp6_re_d2;
	assign	mat_xc_last  = !dp6_re_d1 & dp6_re_d2;

	always @(posedge aclk)
	begin
	  if(dp6_re_d1)
	  	mat_xc_data <= dp6_rdata;
	end

		// Merge data write of memory
	assign	dp7_we = dp6_merge_d2;
	assign	dp7_wdata = dp6_sdata;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp7_waddr <= 4'd0;
	  else if(ba_set)
	  	dp7_waddr <= 4'd0;
	  else if(dp7_we)
	  	dp7_waddr <= dp7_waddr + 1'b1;
	end

		// Pushing data
	assign	dp7_re = dp1_re0;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp7_raddr <= 4'd0;
	  else if(ba_set)
	  	dp7_raddr <= 4'd0;
	  else if(dp7_re)
	  begin
	  	if(dp1_pose_cnt == POSE_NUM - 1'b1)
	  		dp7_raddr <= 4'd0;
	  	else
	  		dp7_raddr <= dp7_raddr + 1'b1;
	  end
	end

	assign	vec_xc_en = dp1_rd_en_d2 & dp1_state2;

	assign	dp7_rdata_mux = dp1_re0_d1 ? dp7_rdata : 192'd0;

	always @(posedge aclk)
	begin
	  if(dp1_rd_en_d1)
	  	vec_xc_ai <= dp7_rdata_mux;
	end

	lutram_syn #(
		.NSIZE(NSIZE5),
		.DSIZE(DSIZE5),
		.ASIZE(ASIZE5)
	) ram_xci (
		.clk											(aclk),												//	input             											clk,
		.wen											(dp6_we),											//	input																		wen,
		.waddr										(dp6_waddr),									//	input		[ASIZE-1:0]											waddr,
		.din											(dp6_wdata),									//	input 	[DSIZE-1:0]  										din,
		.ren											(dp6_re),											//	input																		ren,
		.raddr										(dp6_raddr), 									//	input		[ASIZE-1:0]											raddr,
		.dout											(dp6_rdata) 									//	output	reg	[DSIZE-1:0]  								dout
	);

	lutram_syn #(
		.NSIZE(NSIZE6),
		.DSIZE(DSIZE6),
		.ASIZE(ASIZE6)
	) ram_xco (
		.clk											(aclk),												//	input             											clk,
		.wen											(dp7_we),											//	input																		wen,
		.waddr										(dp7_waddr),									//	input		[ASIZE-1:0]											waddr,
		.din											(dp7_wdata),									//	input 	[DSIZE-1:0]  										din,
		.ren											(dp7_re),											//	input																		ren,
		.raddr										(dp7_raddr), 									//	input		[ASIZE-1:0]											raddr,
		.dout											(dp7_rdata) 									//	output	reg	[DSIZE-1:0]  								dout
	);

endmodule
