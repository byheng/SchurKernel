//----------------------------------------------------------------------------------------
// File Name		      : mat_e_invc_et.v
// Author		        	: Yihua Luo
// Description		    : Matrix computation: 
//											1) E × (Inverse C) x ET;
//											2) E × (Inverse C) x w;
//											3) ET × Δxc;
// Revision History		: 
// Date        	Description
// 2025-07-04 	1.0, Initial release.
//----------------------------------------------------------------------------------------

module mat_e_invc_et (
		input 																	aclk,
		input																		aresetn,
		// Matrix E Data Program Instruction
		input																		mat_e_state0,
		input																		mat_e_state1,
		input																		mat_e_state2,
		input																		mat_e_ins_en,
		input		[1:0]														mat_e_ins,
		// Matrix E × (Inverse C) Data In
		input																		mat_ec_valid,
		input		[31:0]													mat_ec_00,
		input		[31:0]													mat_ec_01,
		input		[31:0]													mat_ec_02,
		input		[31:0]													mat_ec_10,
		input		[31:0]													mat_ec_11,
		input		[31:0]													mat_ec_12,
		input		[31:0]													mat_ec_20,
		input		[31:0]													mat_ec_21,
		input		[31:0]													mat_ec_22,
		input		[31:0]													mat_ec_30,
		input		[31:0]													mat_ec_31,
		input		[31:0]													mat_ec_32,
		input		[31:0]													mat_ec_40,
		input		[31:0]													mat_ec_41,
		input		[31:0]													mat_ec_42,
		input		[31:0]													mat_ec_50,
		input		[31:0]													mat_ec_51,
		input		[31:0]													mat_ec_52,
		// Matrix E Transposition Data In
		input																		mat_et_en,
		input		[575:0]													mat_et_ai,
		// Matrix E Transposition Data In
		input																		mat_etxc_en,
		input		[575:0]													mat_etxc_ai,
		// Vector w Data In
		input																		vec_w_en,
		input		[95:0]													vec_w_ai,
		// Vector xc Data In
		input																		vec_xc_en,
		input		[191:0]													vec_xc_ai,
		// E × (Inverse C) x ET Data Out: mx0,mx1,mx2,mx3,mx4,mx5
		output																	mat_ec_et_valid,
		output																	mat_ec_et_last,
		output	[191:0]													mat_ec_et_value,
		// E × (Inverse C) x w Data Out: m0,m1,m2,m3,m4,m5
		output																	mat_ec_w_valid,
		output																	mat_ec_w_last,
		output	[31:0]													mat_ec_w_value,
		// ET × Δxc Data Out: v0,v1,v2
		output																	mat_ec_xc_valid,
		output	[95:0]													mat_ec_xc_value
);


	localparam	DSIZE0	= 576;							// Width of FIFO Data
	localparam	ASIZE0	= 5;								// Width of RAM Address

	localparam	DSIZE1	= 2;								// Width of FIFO Data
	localparam	ASIZE1	= 7;								// Width of RAM Address


	// 1	E × (Inverse C) and E transposition data allocation
	wire	[31:0]																ma00,ma01,ma02;
	wire	[31:0]																ma10,ma11,ma12;
	wire	[31:0]																ma20,ma21,ma22;
	wire	[31:0]																ma30,ma31,ma32;
	wire	[31:0]																ma40,ma41,ma43;
	wire	[31:0]																ma50,ma51,ma52;
	wire	[31:0]																mb00,mb01,mb02,mb03,mb04,mb05;
	wire	[31:0]																mb10,mb11,mb12,mb13,mb14,mb15;
	wire	[31:0]																mb20,mb21,mb22,mb23,mb24,mb25;
	wire	[63:0]																muli_000,muli_001,muli_002,muli_003,muli_004,muli_005,muli_006,muli_007,muli_008,muli_009;
	wire	[63:0]																muli_010,muli_011,muli_012,muli_013,muli_014,muli_015,muli_016,muli_017,muli_018,muli_019;
	wire	[63:0]																muli_020,muli_021,muli_022,muli_023,muli_024,muli_025,muli_026,muli_027,muli_028,muli_029;
	wire	[63:0]																muli_030,muli_031,muli_032,muli_033,muli_034,muli_035,muli_036,muli_037,muli_038,muli_039;
	wire	[63:0]																muli_040,muli_041,muli_042,muli_043,muli_044,muli_045,muli_046,muli_047,muli_048,muli_049;
	wire	[63:0]																muli_050,muli_051,muli_052,muli_053,muli_054,muli_055,muli_056,muli_057,muli_058,muli_059;
	wire	[63:0]																muli_060,muli_061,muli_062,muli_063,muli_064,muli_065,muli_066,muli_067,muli_068,muli_069;
	wire	[63:0]																muli_070,muli_071,muli_072,muli_073,muli_074,muli_075,muli_076,muli_077,muli_078,muli_079;
	wire	[63:0]																muli_080,muli_081,muli_082,muli_083,muli_084,muli_085,muli_086,muli_087,muli_088,muli_089;
	wire	[63:0]																muli_090,muli_091,muli_092,muli_093,muli_094,muli_095,muli_096,muli_097,muli_098,muli_099;
	wire	[63:0]																muli_100,muli_101,muli_102,muli_103,muli_104,muli_105,muli_106,muli_107;

		// Matrix E transposition data
	wire																				dp0_we;
	wire	[575:0]																dp0_wdata;
	wire																				dp0_full;
	wire																				dp0_re;
	wire	[575:0]																dp0_rdata;
	wire																				dp0_empty;

	assign	dp0_we = (mat_et_en | vec_w_en) & !dp0_full;
	assign	dp0_wdata = mat_et_en ? mat_et_ai : {480'd0,vec_w_ai};

	assign	dp0_re = mat_ec_valid & !dp0_empty;

	sfifo_s1_lram #(
		.DSIZE(DSIZE0),
		.ASIZE(ASIZE0)
	) fifo_et (
		.clk											(aclk),												//	input             											clk,
		.srst											(!aresetn),										//	input             											srst,
		.wr_en										(dp0_we),											//	input             											wr_en,
		.din											(dp0_wdata),									//	input 	[DSIZE-1:0]  										din,
		.full											(dp0_full),										//	output 			         										full,
		.rd_en										(dp0_re),											//	input              											rd_en,
		.dout											(dp0_rdata),									//	output	[DSIZE-1:0] 										dout,
		.empty										(dp0_empty)										//	output 			         										empty
	);

	assign	mb00 = dp0_rdata[32*1 -1:32*0];
	assign	mb01 = dp0_rdata[32*2 -1:32*1];
	assign	mb02 = dp0_rdata[32*3 -1:32*2];
	assign	mb03 = dp0_rdata[32*4 -1:32*3];
	assign	mb04 = dp0_rdata[32*5 -1:32*4];
	assign	mb05 = dp0_rdata[32*6 -1:32*5];
	assign	mb10 = dp0_rdata[32*7 -1:32*6];
	assign	mb11 = dp0_rdata[32*8 -1:32*7];
	assign	mb12 = dp0_rdata[32*9 -1:32*8];
	assign	mb13 = dp0_rdata[32*10-1:32*9];
	assign	mb14 = dp0_rdata[32*11-1:32*10];
	assign	mb15 = dp0_rdata[32*12-1:32*11];
	assign	mb20 = dp0_rdata[32*13-1:32*12];
	assign	mb21 = dp0_rdata[32*14-1:32*13];
	assign	mb22 = dp0_rdata[32*15-1:32*14];
	assign	mb23 = dp0_rdata[32*16-1:32*15];
	assign	mb24 = dp0_rdata[32*17-1:32*16];
	assign	mb25 = dp0_rdata[32*18-1:32*17];

		// Matrix data
    /* result(0, 0) = mat63(0, 0) * mat36(0, 0) + mat63(0, 1) * mat36(1, 0) + mat63(0, 2) * mat36(2, 0);
       result(0, 1) = mat63(0, 0) * mat36(0, 1) + mat63(0, 1) * mat36(1, 1) + mat63(0, 2) * mat36(2, 1);
       result(0, 2) = mat63(0, 0) * mat36(0, 2) + mat63(0, 1) * mat36(1, 2) + mat63(0, 2) * mat36(2, 2);
       result(0, 3) = mat63(0, 0) * mat36(0, 3) + mat63(0, 1) * mat36(1, 3) + mat63(0, 2) * mat36(2, 3);
       result(0, 4) = mat63(0, 0) * mat36(0, 4) + mat63(0, 1) * mat36(1, 4) + mat63(0, 2) * mat36(2, 4);
       result(0, 5) = mat63(0, 0) * mat36(0, 5) + mat63(0, 1) * mat36(1, 5) + mat63(0, 2) * mat36(2, 5); */

    /* result(0) = mat63(0, 0) * mat31(0) + mat63(0, 1) * mat31(1) + mat63(0, 2) * mat31(2);
    	 result(1) = mat63(1, 0) * mat31(0) + mat63(1, 1) * mat31(1) + mat63(1, 2) * mat31(2);
    	 result(2) = mat63(2, 0) * mat31(0) + mat63(2, 1) * mat31(1) + mat63(2, 2) * mat31(2);
    	 result(3) = mat63(3, 0) * mat31(0) + mat63(3, 1) * mat31(1) + mat63(3, 2) * mat31(2);
    	 result(4) = mat63(4, 0) * mat31(0) + mat63(4, 1) * mat31(1) + mat63(4, 2) * mat31(2);
    	 result(5) = mat63(5, 0) * mat31(0) + mat63(5, 1) * mat31(1) + mat63(5, 2) * mat31(2); */

		/* result(0) = mat36(0, 0) * vec6(0) + mat36(0, 1) * vec6(1) + mat36(0, 2) * vec6(2) + mat36(0, 3) * vec6(3) + mat36(0, 4) * vec6(4) + mat36(0, 5) * vec6(5);
    	 result(1) = mat36(1, 0) * vec6(0) + mat36(1, 1) * vec6(1) + mat36(1, 2) * vec6(2) + mat36(1, 3) * vec6(3) + mat36(1, 4) * vec6(4) + mat36(1, 5) * vec6(5);
    	 result(2) = mat36(2, 0) * vec6(0) + mat36(2, 1) * vec6(1) + mat36(2, 2) * vec6(2) + mat36(2, 3) * vec6(3) + mat36(2, 4) * vec6(4) + mat36(2, 5) * vec6(5); */
	assign	muli_000 = mat_e_state0 ? {mb00,mat_ec_00} : mat_e_state1 ? {mb00,mat_ec_00} : {vec_xc_ai[32*1-1:32*0],mat_etxc_ai[32*1 -1:32*0]};
	assign	muli_001 = mat_e_state0 ? {mb10,mat_ec_01} : mat_e_state1 ? {mb01,mat_ec_01} : {vec_xc_ai[32*2-1:32*1],mat_etxc_ai[32*2 -1:32*1]};
	assign	muli_002 = mat_e_state0 ? {mb20,mat_ec_02} : mat_e_state1 ? {mb02,mat_ec_02} : {vec_xc_ai[32*3-1:32*2],mat_etxc_ai[32*3 -1:32*2]};
	assign	muli_003 = mat_e_state0 ? {mb01,mat_ec_00} : mat_e_state1 ? {mb00,mat_ec_10} : {vec_xc_ai[32*4-1:32*3],mat_etxc_ai[32*4 -1:32*3]};
	assign	muli_004 = mat_e_state0 ? {mb11,mat_ec_01} : mat_e_state1 ? {mb01,mat_ec_11} : {vec_xc_ai[32*5-1:32*4],mat_etxc_ai[32*5 -1:32*4]};
	assign	muli_005 = mat_e_state0 ? {mb21,mat_ec_02} : mat_e_state1 ? {mb02,mat_ec_12} : {vec_xc_ai[32*6-1:32*5],mat_etxc_ai[32*6 -1:32*5]};
	assign	muli_006 = mat_e_state0 ? {mb02,mat_ec_00} : mat_e_state1 ? {mb00,mat_ec_20} : {vec_xc_ai[32*1-1:32*0],mat_etxc_ai[32*7 -1:32*6]};
	assign	muli_007 = mat_e_state0 ? {mb12,mat_ec_01} : mat_e_state1 ? {mb01,mat_ec_21} : {vec_xc_ai[32*2-1:32*1],mat_etxc_ai[32*8 -1:32*7]};
	assign	muli_008 = mat_e_state0 ? {mb22,mat_ec_02} : mat_e_state1 ? {mb02,mat_ec_22} : {vec_xc_ai[32*3-1:32*2],mat_etxc_ai[32*9 -1:32*8]};
	assign	muli_009 = mat_e_state0 ? {mb03,mat_ec_00} : mat_e_state1 ? {mb00,mat_ec_30} : {vec_xc_ai[32*4-1:32*3],mat_etxc_ai[32*10-1:32*9]};
	assign	muli_010 = mat_e_state0 ? {mb13,mat_ec_01} : mat_e_state1 ? {mb01,mat_ec_31} : {vec_xc_ai[32*5-1:32*4],mat_etxc_ai[32*11-1:32*10]};
	assign	muli_011 = mat_e_state0 ? {mb23,mat_ec_02} : mat_e_state1 ? {mb02,mat_ec_32} : {vec_xc_ai[32*6-1:32*5],mat_etxc_ai[32*12-1:32*11]};
	assign	muli_012 = mat_e_state0 ? {mb04,mat_ec_00} : mat_e_state1 ? {mb00,mat_ec_40} : {vec_xc_ai[32*1-1:32*0],mat_etxc_ai[32*13-1:32*12]};
	assign	muli_013 = mat_e_state0 ? {mb14,mat_ec_01} : mat_e_state1 ? {mb01,mat_ec_41} : {vec_xc_ai[32*2-1:32*1],mat_etxc_ai[32*14-1:32*13]};
	assign	muli_014 = mat_e_state0 ? {mb24,mat_ec_02} : mat_e_state1 ? {mb02,mat_ec_42} : {vec_xc_ai[32*3-1:32*2],mat_etxc_ai[32*15-1:32*14]};
	assign	muli_015 = mat_e_state0 ? {mb05,mat_ec_00} : mat_e_state1 ? {mb00,mat_ec_50} : {vec_xc_ai[32*4-1:32*3],mat_etxc_ai[32*16-1:32*15]};
	assign	muli_016 = mat_e_state0 ? {mb15,mat_ec_01} : mat_e_state1 ? {mb01,mat_ec_51} : {vec_xc_ai[32*5-1:32*4],mat_etxc_ai[32*17-1:32*16]};
	assign	muli_017 = mat_e_state0 ? {mb25,mat_ec_02} : mat_e_state1 ? {mb02,mat_ec_52} : {vec_xc_ai[32*6-1:32*5],mat_etxc_ai[32*18-1:32*17]};

    /* result(1, 0) = mat63(1, 0) * mat36(0, 0) + mat63(1, 1) * mat36(1, 0) + mat63(1, 2) * mat36(2, 0);
    	 result(1, 1) = mat63(1, 0) * mat36(0, 1) + mat63(1, 1) * mat36(1, 1) + mat63(1, 2) * mat36(2, 1);
    	 result(1, 2) = mat63(1, 0) * mat36(0, 2) + mat63(1, 1) * mat36(1, 2) + mat63(1, 2) * mat36(2, 2);
    	 result(1, 3) = mat63(1, 0) * mat36(0, 3) + mat63(1, 1) * mat36(1, 3) + mat63(1, 2) * mat36(2, 3);
    	 result(1, 4) = mat63(1, 0) * mat36(0, 4) + mat63(1, 1) * mat36(1, 4) + mat63(1, 2) * mat36(2, 4);
    	 result(1, 5) = mat63(1, 0) * mat36(0, 5) + mat63(1, 1) * mat36(1, 5) + mat63(1, 2) * mat36(2, 5); */
	assign	muli_018 = {mb00,mat_ec_10};
	assign	muli_019 = {mb10,mat_ec_11};
	assign	muli_020 = {mb20,mat_ec_12};
	assign	muli_021 = {mb01,mat_ec_10};
	assign	muli_022 = {mb11,mat_ec_11};
	assign	muli_023 = {mb21,mat_ec_12};
	assign	muli_024 = {mb02,mat_ec_10};
	assign	muli_025 = {mb12,mat_ec_11};
	assign	muli_026 = {mb22,mat_ec_12};
	assign	muli_027 = {mb03,mat_ec_10};
	assign	muli_028 = {mb13,mat_ec_11};
	assign	muli_029 = {mb23,mat_ec_12};
	assign	muli_030 = {mb04,mat_ec_10};
	assign	muli_031 = {mb14,mat_ec_11};
	assign	muli_032 = {mb24,mat_ec_12};
	assign	muli_033 = {mb05,mat_ec_10};
	assign	muli_034 = {mb15,mat_ec_11};
	assign	muli_035 = {mb25,mat_ec_12};

    /* result(2, 0) = mat63(2, 0) * mat36(0, 0) + mat63(2, 1) * mat36(1, 0) + mat63(2, 2) * mat36(2, 0);
    	 result(2, 1) = mat63(2, 0) * mat36(0, 1) + mat63(2, 1) * mat36(1, 1) + mat63(2, 2) * mat36(2, 1);
    	 result(2, 2) = mat63(2, 0) * mat36(0, 2) + mat63(2, 1) * mat36(1, 2) + mat63(2, 2) * mat36(2, 2);
    	 result(2, 3) = mat63(2, 0) * mat36(0, 3) + mat63(2, 1) * mat36(1, 3) + mat63(2, 2) * mat36(2, 3);
    	 result(2, 4) = mat63(2, 0) * mat36(0, 4) + mat63(2, 1) * mat36(1, 4) + mat63(2, 2) * mat36(2, 4);
    	 result(2, 5) = mat63(2, 0) * mat36(0, 5) + mat63(2, 1) * mat36(1, 5) + mat63(2, 2) * mat36(2, 5); */
	assign	muli_036 = {mb00,mat_ec_20};
	assign	muli_037 = {mb10,mat_ec_21};
	assign	muli_038 = {mb20,mat_ec_22};
	assign	muli_039 = {mb01,mat_ec_20};
	assign	muli_040 = {mb11,mat_ec_21};
	assign	muli_041 = {mb21,mat_ec_22};
	assign	muli_042 = {mb02,mat_ec_20};
	assign	muli_043 = {mb12,mat_ec_21};
	assign	muli_044 = {mb22,mat_ec_22};
	assign	muli_045 = {mb03,mat_ec_20};
	assign	muli_046 = {mb13,mat_ec_21};
	assign	muli_047 = {mb23,mat_ec_22};
	assign	muli_048 = {mb04,mat_ec_20};
	assign	muli_049 = {mb14,mat_ec_21};
	assign	muli_050 = {mb24,mat_ec_22};
	assign	muli_051 = {mb05,mat_ec_20};
	assign	muli_052 = {mb15,mat_ec_21};
	assign	muli_053 = {mb25,mat_ec_22};

    /* result(3, 0) = mat63(3, 0) * mat36(0, 0) + mat63(3, 1) * mat36(1, 0) + mat63(3, 2) * mat36(2, 0);
    	 result(3, 1) = mat63(3, 0) * mat36(0, 1) + mat63(3, 1) * mat36(1, 1) + mat63(3, 2) * mat36(2, 1);
    	 result(3, 2) = mat63(3, 0) * mat36(0, 2) + mat63(3, 1) * mat36(1, 2) + mat63(3, 2) * mat36(2, 2);
    	 result(3, 3) = mat63(3, 0) * mat36(0, 3) + mat63(3, 1) * mat36(1, 3) + mat63(3, 2) * mat36(2, 3);
    	 result(3, 4) = mat63(3, 0) * mat36(0, 4) + mat63(3, 1) * mat36(1, 4) + mat63(3, 2) * mat36(2, 4);
    	 result(3, 5) = mat63(3, 0) * mat36(0, 5) + mat63(3, 1) * mat36(1, 5) + mat63(3, 2) * mat36(2, 5); */
	assign	muli_054 = {mb00,mat_ec_30};
	assign	muli_055 = {mb10,mat_ec_31};
	assign	muli_056 = {mb20,mat_ec_32};
	assign	muli_057 = {mb01,mat_ec_30};
	assign	muli_058 = {mb11,mat_ec_31};
	assign	muli_059 = {mb21,mat_ec_32};
	assign	muli_060 = {mb02,mat_ec_30};
	assign	muli_061 = {mb12,mat_ec_31};
	assign	muli_062 = {mb22,mat_ec_32};
	assign	muli_063 = {mb03,mat_ec_30};
	assign	muli_064 = {mb13,mat_ec_31};
	assign	muli_065 = {mb23,mat_ec_32};
	assign	muli_066 = {mb04,mat_ec_30};
	assign	muli_067 = {mb14,mat_ec_31};
	assign	muli_068 = {mb24,mat_ec_32};
	assign	muli_069 = {mb05,mat_ec_30};
	assign	muli_070 = {mb15,mat_ec_31};
	assign	muli_071 = {mb25,mat_ec_32};

    /* result(4, 0) = mat63(4, 0) * mat36(0, 0) + mat63(4, 1) * mat36(1, 0) + mat63(4, 2) * mat36(2, 0);
    	 result(4, 1) = mat63(4, 0) * mat36(0, 1) + mat63(4, 1) * mat36(1, 1) + mat63(4, 2) * mat36(2, 1);
    	 result(4, 2) = mat63(4, 0) * mat36(0, 2) + mat63(4, 1) * mat36(1, 2) + mat63(4, 2) * mat36(2, 2);
    	 result(4, 3) = mat63(4, 0) * mat36(0, 3) + mat63(4, 1) * mat36(1, 3) + mat63(4, 2) * mat36(2, 3);
    	 result(4, 4) = mat63(4, 0) * mat36(0, 4) + mat63(4, 1) * mat36(1, 4) + mat63(4, 2) * mat36(2, 4);
    	 result(4, 5) = mat63(4, 0) * mat36(0, 5) + mat63(4, 1) * mat36(1, 5) + mat63(4, 2) * mat36(2, 5); */
	assign	muli_072 = {mb00,mat_ec_40};
	assign	muli_073 = {mb10,mat_ec_41};
	assign	muli_074 = {mb20,mat_ec_42};
	assign	muli_075 = {mb01,mat_ec_40};
	assign	muli_076 = {mb11,mat_ec_41};
	assign	muli_077 = {mb21,mat_ec_42};
	assign	muli_078 = {mb02,mat_ec_40};
	assign	muli_079 = {mb12,mat_ec_41};
	assign	muli_080 = {mb22,mat_ec_42};
	assign	muli_081 = {mb03,mat_ec_40};
	assign	muli_082 = {mb13,mat_ec_41};
	assign	muli_083 = {mb23,mat_ec_42};
	assign	muli_084 = {mb04,mat_ec_40};
	assign	muli_085 = {mb14,mat_ec_41};
	assign	muli_086 = {mb24,mat_ec_42};
	assign	muli_087 = {mb05,mat_ec_40};
	assign	muli_088 = {mb15,mat_ec_41};
	assign	muli_089 = {mb25,mat_ec_42};

    /* result(5, 0) = mat63(5, 0) * mat36(0, 0) + mat63(5, 1) * mat36(1, 0) + mat63(5, 2) * mat36(2, 0);
    	 result(5, 1) = mat63(5, 0) * mat36(0, 1) + mat63(5, 1) * mat36(1, 1) + mat63(5, 2) * mat36(2, 1);
    	 result(5, 2) = mat63(5, 0) * mat36(0, 2) + mat63(5, 1) * mat36(1, 2) + mat63(5, 2) * mat36(2, 2);
    	 result(5, 3) = mat63(5, 0) * mat36(0, 3) + mat63(5, 1) * mat36(1, 3) + mat63(5, 2) * mat36(2, 3);
    	 result(5, 4) = mat63(5, 0) * mat36(0, 4) + mat63(5, 1) * mat36(1, 4) + mat63(5, 2) * mat36(2, 4);
    	 result(5, 5) = mat63(5, 0) * mat36(0, 5) + mat63(5, 1) * mat36(1, 5) + mat63(5, 2) * mat36(2, 5); */
	assign	muli_090 = {mb00,mat_ec_50};
	assign	muli_091 = {mb10,mat_ec_51};
	assign	muli_092 = {mb20,mat_ec_52};
	assign	muli_093 = {mb01,mat_ec_50};
	assign	muli_094 = {mb11,mat_ec_51};
	assign	muli_095 = {mb21,mat_ec_52};
	assign	muli_096 = {mb02,mat_ec_50};
	assign	muli_097 = {mb12,mat_ec_51};
	assign	muli_098 = {mb22,mat_ec_52};
	assign	muli_099 = {mb03,mat_ec_50};
	assign	muli_100 = {mb13,mat_ec_51};
	assign	muli_101 = {mb23,mat_ec_52};
	assign	muli_102 = {mb04,mat_ec_50};
	assign	muli_103 = {mb14,mat_ec_51};
	assign	muli_104 = {mb24,mat_ec_52};
	assign	muli_105 = {mb05,mat_ec_50};
	assign	muli_106 = {mb15,mat_ec_51};
	assign	muli_107 = {mb25,mat_ec_52};


	// 2	E × (Inverse C) and E matrix multiplication
	wire	[107:0]																mul_ce;
	wire	[107:0]																mul_oe;
	wire	[31:0]																mulo_000,mulo_001,mulo_002,mulo_003,mulo_004,mulo_005,mulo_006,mulo_007,mulo_008,mulo_009;
	wire	[31:0]																mulo_010,mulo_011,mulo_012,mulo_013,mulo_014,mulo_015,mulo_016,mulo_017,mulo_018,mulo_019;
	wire	[31:0]																mulo_020,mulo_021,mulo_022,mulo_023,mulo_024,mulo_025,mulo_026,mulo_027,mulo_028,mulo_029;
	wire	[31:0]																mulo_030,mulo_031,mulo_032,mulo_033,mulo_034,mulo_035,mulo_036,mulo_037,mulo_038,mulo_039;
	wire	[31:0]																mulo_040,mulo_041,mulo_042,mulo_043,mulo_044,mulo_045,mulo_046,mulo_047,mulo_048,mulo_049;
	wire	[31:0]																mulo_050,mulo_051,mulo_052,mulo_053,mulo_054,mulo_055,mulo_056,mulo_057,mulo_058,mulo_059;
	wire	[31:0]																mulo_060,mulo_061,mulo_062,mulo_063,mulo_064,mulo_065,mulo_066,mulo_067,mulo_068,mulo_069;
	wire	[31:0]																mulo_070,mulo_071,mulo_072,mulo_073,mulo_074,mulo_075,mulo_076,mulo_077,mulo_078,mulo_079;
	wire	[31:0]																mulo_080,mulo_081,mulo_082,mulo_083,mulo_084,mulo_085,mulo_086,mulo_087,mulo_088,mulo_089;
	wire	[31:0]																mulo_090,mulo_091,mulo_092,mulo_093,mulo_094,mulo_095,mulo_096,mulo_097,mulo_098,mulo_099;
	wire	[31:0]																mulo_100,mulo_101,mulo_102,mulo_103,mulo_104,mulo_105,mulo_106,mulo_107;

	assign	mul_ce = mat_e_state0 & mat_ec_valid ? {108{1'b1}} : 
									 mat_e_state1 & mat_ec_valid | mat_e_state2 & mat_etxc_en ? {90'd0,{18{1'b1}}} : 108'd0;

	mul_parallel108_lat8 mat_mul (
	  .aclk											(aclk),      									// 	input 			 														aclk,
	  .aresetn									(aresetn),     								// 	input 				 													aresetn,
		// Multiplication Data In: floating-point type
		.mul_ce										(mul_ce),											//	input		[107:0]													mul_ce,
		.muli_000									(muli_000),										//	input		[63:0]													muli_000,
		.muli_001									(muli_001),										//	input		[63:0]													muli_001,
		.muli_002									(muli_002),										//	input		[63:0]													muli_002,
		.muli_003									(muli_003),										//	input		[63:0]													muli_003,
		.muli_004									(muli_004),										//	input		[63:0]													muli_004,
		.muli_005									(muli_005),										//	input		[63:0]													muli_005,
		.muli_006									(muli_006),										//	input		[63:0]													muli_006,
		.muli_007									(muli_007),										//	input		[63:0]													muli_007,
		.muli_008									(muli_008),										//	input		[63:0]													muli_008,
		.muli_009									(muli_009),										//	input		[63:0]													muli_009,
		.muli_010									(muli_010),										//	input		[63:0]													muli_010,
		.muli_011									(muli_011),										//	input		[63:0]													muli_011,
		.muli_012									(muli_012),										//	input		[63:0]													muli_012,
		.muli_013									(muli_013),										//	input		[63:0]													muli_013,
		.muli_014									(muli_014),										//	input		[63:0]													muli_014,
		.muli_015									(muli_015),										//	input		[63:0]													muli_015,
		.muli_016									(muli_016),										//	input		[63:0]													muli_016,
		.muli_017									(muli_017),										//	input		[63:0]													muli_017,
		.muli_018									(muli_018),										//	input		[63:0]													muli_018,
		.muli_019									(muli_019),										//	input		[63:0]													muli_019,
		.muli_020									(muli_020),										//	input		[63:0]													muli_020,
		.muli_021									(muli_021),										//	input		[63:0]													muli_021,
		.muli_022									(muli_022),										//	input		[63:0]													muli_022,
		.muli_023									(muli_023),										//	input		[63:0]													muli_023,
		.muli_024									(muli_024),										//	input		[63:0]													muli_024,
		.muli_025									(muli_025),										//	input		[63:0]													muli_025,
		.muli_026									(muli_026),										//	input		[63:0]													muli_026,
		.muli_027									(muli_027),										//	input		[63:0]													muli_027,
		.muli_028									(muli_028),										//	input		[63:0]													muli_028,
		.muli_029									(muli_029),										//	input		[63:0]													muli_029,
		.muli_030									(muli_030),										//	input		[63:0]													muli_030,
		.muli_031									(muli_031),										//	input		[63:0]													muli_031,
		.muli_032									(muli_032),										//	input		[63:0]													muli_032,
		.muli_033									(muli_033),										//	input		[63:0]													muli_033,
		.muli_034									(muli_034),										//	input		[63:0]													muli_034,
		.muli_035									(muli_035),										//	input		[63:0]													muli_035,
		.muli_036									(muli_036),										//	input		[63:0]													muli_036,
		.muli_037									(muli_037),										//	input		[63:0]													muli_037,
		.muli_038									(muli_038),										//	input		[63:0]													muli_038,
		.muli_039									(muli_039),										//	input		[63:0]													muli_039,
		.muli_040									(muli_040),										//	input		[63:0]													muli_040,
		.muli_041									(muli_041),										//	input		[63:0]													muli_041,
		.muli_042									(muli_042),										//	input		[63:0]													muli_042,
		.muli_043									(muli_043),										//	input		[63:0]													muli_043,
		.muli_044									(muli_044),										//	input		[63:0]													muli_044,
		.muli_045									(muli_045),										//	input		[63:0]													muli_045,
		.muli_046									(muli_046),										//	input		[63:0]													muli_046,
		.muli_047									(muli_047),										//	input		[63:0]													muli_047,
		.muli_048									(muli_048),										//	input		[63:0]													muli_048,
		.muli_049									(muli_049),										//	input		[63:0]													muli_049,
		.muli_050									(muli_050),										//	input		[63:0]													muli_050,
		.muli_051									(muli_051),										//	input		[63:0]													muli_051,
		.muli_052									(muli_052),										//	input		[63:0]													muli_052,
		.muli_053									(muli_053),										//	input		[63:0]													muli_053,
		.muli_054									(muli_054),										//	input		[63:0]													muli_054,
		.muli_055									(muli_055),										//	input		[63:0]													muli_055,
		.muli_056									(muli_056),										//	input		[63:0]													muli_056,
		.muli_057									(muli_057),										//	input		[63:0]													muli_057,
		.muli_058									(muli_058),										//	input		[63:0]													muli_058,
		.muli_059									(muli_059),										//	input		[63:0]													muli_059,
		.muli_060									(muli_060),										//	input		[63:0]													muli_060,
		.muli_061									(muli_061),										//	input		[63:0]													muli_061,
		.muli_062									(muli_062),										//	input		[63:0]													muli_062,
		.muli_063									(muli_063),										//	input		[63:0]													muli_063,
		.muli_064									(muli_064),										//	input		[63:0]													muli_064,
		.muli_065									(muli_065),										//	input		[63:0]													muli_065,
		.muli_066									(muli_066),										//	input		[63:0]													muli_066,
		.muli_067									(muli_067),										//	input		[63:0]													muli_067,
		.muli_068									(muli_068),										//	input		[63:0]													muli_068,
		.muli_069									(muli_069),										//	input		[63:0]													muli_069,
		.muli_070									(muli_070),										//	input		[63:0]													muli_070,
		.muli_071									(muli_071),										//	input		[63:0]													muli_071,
		.muli_072									(muli_072),										//	input		[63:0]													muli_072,
		.muli_073									(muli_073),										//	input		[63:0]													muli_073,
		.muli_074									(muli_074),										//	input		[63:0]													muli_074,
		.muli_075									(muli_075),										//	input		[63:0]													muli_075,
		.muli_076									(muli_076),										//	input		[63:0]													muli_076,
		.muli_077									(muli_077),										//	input		[63:0]													muli_077,
		.muli_078									(muli_078),										//	input		[63:0]													muli_078,
		.muli_079									(muli_079),										//	input		[63:0]													muli_079,
		.muli_080									(muli_080),										//	input		[63:0]													muli_080,
		.muli_081									(muli_081),										//	input		[63:0]													muli_081,
		.muli_082									(muli_082),										//	input		[63:0]													muli_082,
		.muli_083									(muli_083),										//	input		[63:0]													muli_083,
		.muli_084									(muli_084),										//	input		[63:0]													muli_084,
		.muli_085									(muli_085),										//	input		[63:0]													muli_085,
		.muli_086									(muli_086),										//	input		[63:0]													muli_086,
		.muli_087									(muli_087),										//	input		[63:0]													muli_087,
		.muli_088									(muli_088),										//	input		[63:0]													muli_088,
		.muli_089									(muli_089),										//	input		[63:0]													muli_089,
		.muli_090									(muli_090),										//	input		[63:0]													muli_090,
		.muli_091									(muli_091),										//	input		[63:0]													muli_091,
		.muli_092									(muli_092),										//	input		[63:0]													muli_092,
		.muli_093									(muli_093),										//	input		[63:0]													muli_093,
		.muli_094									(muli_094),										//	input		[63:0]													muli_094,
		.muli_095									(muli_095),										//	input		[63:0]													muli_095,
		.muli_096									(muli_096),										//	input		[63:0]													muli_096,
		.muli_097									(muli_097),										//	input		[63:0]													muli_097,
		.muli_098									(muli_098),										//	input		[63:0]													muli_098,
		.muli_099									(muli_099),										//	input		[63:0]													muli_099,
		.muli_100									(muli_100),										//	input		[63:0]													muli_100,
		.muli_101									(muli_101),										//	input		[63:0]													muli_101,
		.muli_102									(muli_102),										//	input		[63:0]													muli_102,
		.muli_103									(muli_103),										//	input		[63:0]													muli_103,
		.muli_104									(muli_104),										//	input		[63:0]													muli_104,
		.muli_105									(muli_105),										//	input		[63:0]													muli_105,
		.muli_106									(muli_106),										//	input		[63:0]													muli_106,
		.muli_107									(muli_107),										//	input		[63:0]													muli_107,
		// Multiplication Data Out: floating-point type
		.mul_oe										(mul_oe),											//	output	[107:0]													mul_oe,
		.mulo_000									(mulo_000),										//	output	[31:0]													mulo_000,
		.mulo_001									(mulo_001),										//	output	[31:0]													mulo_001,
		.mulo_002									(mulo_002),										//	output	[31:0]													mulo_002,
		.mulo_003									(mulo_003),										//	output	[31:0]													mulo_003,
		.mulo_004									(mulo_004),										//	output	[31:0]													mulo_004,
		.mulo_005									(mulo_005),										//	output	[31:0]													mulo_005,
		.mulo_006									(mulo_006),										//	output	[31:0]													mulo_006,
		.mulo_007									(mulo_007),										//	output	[31:0]													mulo_007,
		.mulo_008									(mulo_008),										//	output	[31:0]													mulo_008,
		.mulo_009									(mulo_009),										//	output	[31:0]													mulo_009,
		.mulo_010									(mulo_010),										//	output	[31:0]													mulo_010,
		.mulo_011									(mulo_011),										//	output	[31:0]													mulo_011,
		.mulo_012									(mulo_012),										//	output	[31:0]													mulo_012,
		.mulo_013									(mulo_013),										//	output	[31:0]													mulo_013,
		.mulo_014									(mulo_014),										//	output	[31:0]													mulo_014,
		.mulo_015									(mulo_015),										//	output	[31:0]													mulo_015,
		.mulo_016									(mulo_016),										//	output	[31:0]													mulo_016,
		.mulo_017									(mulo_017),										//	output	[31:0]													mulo_017,
		.mulo_018									(mulo_018),										//	output	[31:0]													mulo_018,
		.mulo_019									(mulo_019),										//	output	[31:0]													mulo_019,
		.mulo_020									(mulo_020),										//	output	[31:0]													mulo_020,
		.mulo_021									(mulo_021),										//	output	[31:0]													mulo_021,
		.mulo_022									(mulo_022),										//	output	[31:0]													mulo_022,
		.mulo_023									(mulo_023),										//	output	[31:0]													mulo_023,
		.mulo_024									(mulo_024),										//	output	[31:0]													mulo_024,
		.mulo_025									(mulo_025),										//	output	[31:0]													mulo_025,
		.mulo_026									(mulo_026),										//	output	[31:0]													mulo_026,
		.mulo_027									(mulo_027),										//	output	[31:0]													mulo_027,
		.mulo_028									(mulo_028),										//	output	[31:0]													mulo_028,
		.mulo_029									(mulo_029),										//	output	[31:0]													mulo_029,
		.mulo_030									(mulo_030),										//	output	[31:0]													mulo_030,
		.mulo_031									(mulo_031),										//	output	[31:0]													mulo_031,
		.mulo_032									(mulo_032),										//	output	[31:0]													mulo_032,
		.mulo_033									(mulo_033),										//	output	[31:0]													mulo_033,
		.mulo_034									(mulo_034),										//	output	[31:0]													mulo_034,
		.mulo_035									(mulo_035),										//	output	[31:0]													mulo_035,
		.mulo_036									(mulo_036),										//	output	[31:0]													mulo_036,
		.mulo_037									(mulo_037),										//	output	[31:0]													mulo_037,
		.mulo_038									(mulo_038),										//	output	[31:0]													mulo_038,
		.mulo_039									(mulo_039),										//	output	[31:0]													mulo_039,
		.mulo_040									(mulo_040),										//	output	[31:0]													mulo_040,
		.mulo_041									(mulo_041),										//	output	[31:0]													mulo_041,
		.mulo_042									(mulo_042),										//	output	[31:0]													mulo_042,
		.mulo_043									(mulo_043),										//	output	[31:0]													mulo_043,
		.mulo_044									(mulo_044),										//	output	[31:0]													mulo_044,
		.mulo_045									(mulo_045),										//	output	[31:0]													mulo_045,
		.mulo_046									(mulo_046),										//	output	[31:0]													mulo_046,
		.mulo_047									(mulo_047),										//	output	[31:0]													mulo_047,
		.mulo_048									(mulo_048),										//	output	[31:0]													mulo_048,
		.mulo_049									(mulo_049),										//	output	[31:0]													mulo_049,
		.mulo_050									(mulo_050),										//	output	[31:0]													mulo_050,
		.mulo_051									(mulo_051),										//	output	[31:0]													mulo_051,
		.mulo_052									(mulo_052),										//	output	[31:0]													mulo_052,
		.mulo_053									(mulo_053),										//	output	[31:0]													mulo_053,
		.mulo_054									(mulo_054),										//	output	[31:0]													mulo_054,
		.mulo_055									(mulo_055),										//	output	[31:0]													mulo_055,
		.mulo_056									(mulo_056),										//	output	[31:0]													mulo_056,
		.mulo_057									(mulo_057),										//	output	[31:0]													mulo_057,
		.mulo_058									(mulo_058),										//	output	[31:0]													mulo_058,
		.mulo_059									(mulo_059),										//	output	[31:0]													mulo_059,
		.mulo_060									(mulo_060),										//	output	[31:0]													mulo_060,
		.mulo_061									(mulo_061),										//	output	[31:0]													mulo_061,
		.mulo_062									(mulo_062),										//	output	[31:0]													mulo_062,
		.mulo_063									(mulo_063),										//	output	[31:0]													mulo_063,
		.mulo_064									(mulo_064),										//	output	[31:0]													mulo_064,
		.mulo_065									(mulo_065),										//	output	[31:0]													mulo_065,
		.mulo_066									(mulo_066),										//	output	[31:0]													mulo_066,
		.mulo_067									(mulo_067),										//	output	[31:0]													mulo_067,
		.mulo_068									(mulo_068),										//	output	[31:0]													mulo_068,
		.mulo_069									(mulo_069),										//	output	[31:0]													mulo_069,
		.mulo_070									(mulo_070),										//	output	[31:0]													mulo_070,
		.mulo_071									(mulo_071),										//	output	[31:0]													mulo_071,
		.mulo_072									(mulo_072),										//	output	[31:0]													mulo_072,
		.mulo_073									(mulo_073),										//	output	[31:0]													mulo_073,
		.mulo_074									(mulo_074),										//	output	[31:0]													mulo_074,
		.mulo_075									(mulo_075),										//	output	[31:0]													mulo_075,
		.mulo_076									(mulo_076),										//	output	[31:0]													mulo_076,
		.mulo_077									(mulo_077),										//	output	[31:0]													mulo_077,
		.mulo_078									(mulo_078),										//	output	[31:0]													mulo_078,
		.mulo_079									(mulo_079),										//	output	[31:0]													mulo_079,
		.mulo_080									(mulo_080),										//	output	[31:0]													mulo_080,
		.mulo_081									(mulo_081),										//	output	[31:0]													mulo_081,
		.mulo_082									(mulo_082),										//	output	[31:0]													mulo_082,
		.mulo_083									(mulo_083),										//	output	[31:0]													mulo_083,
		.mulo_084									(mulo_084),										//	output	[31:0]													mulo_084,
		.mulo_085									(mulo_085),										//	output	[31:0]													mulo_085,
		.mulo_086									(mulo_086),										//	output	[31:0]													mulo_086,
		.mulo_087									(mulo_087),										//	output	[31:0]													mulo_087,
		.mulo_088									(mulo_088),										//	output	[31:0]													mulo_088,
		.mulo_089									(mulo_089),										//	output	[31:0]													mulo_089,
		.mulo_090									(mulo_090),										//	output	[31:0]													mulo_090,
		.mulo_091									(mulo_091),										//	output	[31:0]													mulo_091,
		.mulo_092									(mulo_092),										//	output	[31:0]													mulo_092,
		.mulo_093									(mulo_093),										//	output	[31:0]													mulo_093,
		.mulo_094									(mulo_094),										//	output	[31:0]													mulo_094,
		.mulo_095									(mulo_095),										//	output	[31:0]													mulo_095,
		.mulo_096									(mulo_096),										//	output	[31:0]													mulo_096,
		.mulo_097									(mulo_097),										//	output	[31:0]													mulo_097,
		.mulo_098									(mulo_098),										//	output	[31:0]													mulo_098,
		.mulo_099									(mulo_099),										//	output	[31:0]													mulo_099,
		.mulo_100									(mulo_100),										//	output	[31:0]													mulo_100,
		.mulo_101									(mulo_101),										//	output	[31:0]													mulo_101,
		.mulo_102									(mulo_102),										//	output	[31:0]													mulo_102,
		.mulo_103									(mulo_103),										//	output	[31:0]													mulo_103,
		.mulo_104									(mulo_104),										//	output	[31:0]													mulo_104,
		.mulo_105									(mulo_105),										//	output	[31:0]													mulo_105,
		.mulo_106									(mulo_106),										//	output	[31:0]													mulo_106,
		.mulo_107									(mulo_107)										//	output	[31:0]													mulo_107
	);


	// 3	Accumulate multiplication values step by step
	wire	[35:0]																s1_add_ce;
	wire	[63:0]																s1_addi_000,s1_addi_001,s1_addi_002,s1_addi_003,s1_addi_004,s1_addi_005,s1_addi_006,s1_addi_007,s1_addi_008,s1_addi_009;
	wire	[63:0]																s1_addi_010,s1_addi_011,s1_addi_012,s1_addi_013,s1_addi_014,s1_addi_015,s1_addi_016,s1_addi_017,s1_addi_018,s1_addi_019;
	wire	[63:0]																s1_addi_020,s1_addi_021,s1_addi_022,s1_addi_023,s1_addi_024,s1_addi_025,s1_addi_026,s1_addi_027,s1_addi_028,s1_addi_029;
	wire	[63:0]																s1_addi_030,s1_addi_031,s1_addi_032,s1_addi_033,s1_addi_034,s1_addi_035;
	wire	[35:0]																s1_add_oe;
	wire	[31:0]																s1_addo_000,s1_addo_001,s1_addo_002,s1_addo_003,s1_addo_004,s1_addo_005,s1_addo_006,s1_addo_007,s1_addo_008,s1_addo_009;
	wire	[31:0]																s1_addo_010,s1_addo_011,s1_addo_012,s1_addo_013,s1_addo_014,s1_addo_015,s1_addo_016,s1_addo_017,s1_addo_018,s1_addo_019;
	wire	[31:0]																s1_addo_020,s1_addo_021,s1_addo_022,s1_addo_023,s1_addo_024,s1_addo_025,s1_addo_026,s1_addo_027,s1_addo_028,s1_addo_029;
	wire	[31:0]																s1_addo_030,s1_addo_031,s1_addo_032,s1_addo_033,s1_addo_034,s1_addo_035;

		// Step 1 accumulation
	assign	s1_add_ce = mat_e_state0 & mul_oe[0] 		? {36{1'b1}} : 
											mat_e_state1 & mul_oe[0] 		? {30'd0,{6{1'b1}}} : 
											mat_e_state2 & mul_oe[0] 		? {27'd0,{9{1'b1}}} :					// 第1级累加，使用1-9加法器
											mat_e_state2 & s1_add_oe[0] ? {21'd0,{6{1'b1}},9'd0} : 		// 第2级累加，使用10-15加法器
											mat_e_state2 & s1_add_oe[9] ? {18'd0,{3{1'b1}},15'd0} : 	// 第3级累加，使用16-18加法器
											36'd0;

	assign	s1_addi_000 = {mulo_001,mulo_000};
	assign	s1_addi_001 = mat_e_state2 & mul_oe[0] ? {mulo_003,mulo_002} : {mulo_004,mulo_003};
	assign	s1_addi_002 = mat_e_state2 & mul_oe[0] ? {mulo_005,mulo_004} : {mulo_007,mulo_006};
	assign	s1_addi_003 = mat_e_state2 & mul_oe[0] ? {mulo_007,mulo_006} : {mulo_010,mulo_009};
	assign	s1_addi_004 = mat_e_state2 & mul_oe[0] ? {mulo_009,mulo_008} : {mulo_013,mulo_012};
	assign	s1_addi_005 = mat_e_state2 & mul_oe[0] ? {mulo_011,mulo_010} : {mulo_016,mulo_015};
	assign	s1_addi_006 = mat_e_state2 & mul_oe[0] ? {mulo_013,mulo_012} : {mulo_019,mulo_018};
	assign	s1_addi_007 = mat_e_state2 & mul_oe[0] ? {mulo_015,mulo_014} : {mulo_022,mulo_021};
	assign	s1_addi_008 = mat_e_state2 & mul_oe[0] ? {mulo_017,mulo_016} : {mulo_025,mulo_024};
	assign	s1_addi_009 = mat_e_state2 & s1_add_oe[0] ? {s1_addo_001,s1_addo_000} : {mulo_028,mulo_027};
	assign	s1_addi_010 = mat_e_state2 & s1_add_oe[0] ? {32'd0,s1_addo_002} 			: {mulo_031,mulo_030};
	assign	s1_addi_011 = mat_e_state2 & s1_add_oe[0] ? {s1_addo_004,s1_addo_003} : {mulo_034,mulo_033};
	assign	s1_addi_012 = mat_e_state2 & s1_add_oe[0] ? {32'd0,s1_addo_005} 			: {mulo_037,mulo_036};
	assign	s1_addi_013 = mat_e_state2 & s1_add_oe[0] ? {s1_addo_007,s1_addo_006} : {mulo_040,mulo_039};
	assign	s1_addi_014 = mat_e_state2 & s1_add_oe[0] ? {32'd0,s1_addo_008} 			: {mulo_043,mulo_042};
	assign	s1_addi_015 = mat_e_state2 & s1_add_oe[9] ? {s1_addo_010,s1_addo_009} : {mulo_046,mulo_045};
	assign	s1_addi_016 = mat_e_state2 & s1_add_oe[9] ? {s1_addo_012,s1_addo_011} : {mulo_049,mulo_048};
	assign	s1_addi_017 = mat_e_state2 & s1_add_oe[9] ? {s1_addo_014,s1_addo_013} : {mulo_052,mulo_051};
	assign	s1_addi_018 = {mulo_055,mulo_054};
	assign	s1_addi_019 = {mulo_058,mulo_057};
	assign	s1_addi_020 = {mulo_061,mulo_060};
	assign	s1_addi_021 = {mulo_064,mulo_063};
	assign	s1_addi_022 = {mulo_067,mulo_066};
	assign	s1_addi_023 = {mulo_070,mulo_069};
	assign	s1_addi_024 = {mulo_073,mulo_072};
	assign	s1_addi_025 = {mulo_076,mulo_075};
	assign	s1_addi_026 = {mulo_079,mulo_078};
	assign	s1_addi_027 = {mulo_082,mulo_081};
	assign	s1_addi_028 = {mulo_085,mulo_084};
	assign	s1_addi_029 = {mulo_088,mulo_087};
	assign	s1_addi_030 = {mulo_091,mulo_090};
	assign	s1_addi_031 = {mulo_094,mulo_093};
	assign	s1_addi_032 = {mulo_097,mulo_096};
	assign	s1_addi_033 = {mulo_100,mulo_099};
	assign	s1_addi_034 = {mulo_103,mulo_102};
	assign	s1_addi_035 = {mulo_106,mulo_105};

	add_parallel36_lat11 mat_add0 (
	  .aclk											(aclk),      									// 	input 			 														aclk,
	  .aresetn									(aresetn),     								// 	input 				 													aresetn,
		// Accuaddation Data In: floating-point type
		.add_ce										(s1_add_ce),									//	input		[35:0]													add_ce,
		.addi_000									(s1_addi_000),								//	input		[63:0]													addi_000,
		.addi_001									(s1_addi_001),								//	input		[63:0]													addi_001,
		.addi_002									(s1_addi_002),								//	input		[63:0]													addi_002,
		.addi_003									(s1_addi_003),								//	input		[63:0]													addi_003,
		.addi_004									(s1_addi_004),								//	input		[63:0]													addi_004,
		.addi_005									(s1_addi_005),								//	input		[63:0]													addi_005,
		.addi_006									(s1_addi_006),								//	input		[63:0]													addi_006,
		.addi_007									(s1_addi_007),								//	input		[63:0]													addi_007,
		.addi_008									(s1_addi_008),								//	input		[63:0]													addi_008,
		.addi_009									(s1_addi_009),								//	input		[63:0]													addi_009,
		.addi_010									(s1_addi_010),								//	input		[63:0]													addi_010,
		.addi_011									(s1_addi_011),								//	input		[63:0]													addi_011,
		.addi_012									(s1_addi_012),								//	input		[63:0]													addi_012,
		.addi_013									(s1_addi_013),								//	input		[63:0]													addi_013,
		.addi_014									(s1_addi_014),								//	input		[63:0]													addi_014,
		.addi_015									(s1_addi_015),								//	input		[63:0]													addi_015,
		.addi_016									(s1_addi_016),								//	input		[63:0]													addi_016,
		.addi_017									(s1_addi_017),								//	input		[63:0]													addi_017,
		.addi_018									(s1_addi_018),								//	input		[63:0]													addi_018,
		.addi_019									(s1_addi_019),								//	input		[63:0]													addi_019,
		.addi_020									(s1_addi_020),								//	input		[63:0]													addi_020,
		.addi_021									(s1_addi_021),								//	input		[63:0]													addi_021,
		.addi_022									(s1_addi_022),								//	input		[63:0]													addi_022,
		.addi_023									(s1_addi_023),								//	input		[63:0]													addi_023,
		.addi_024									(s1_addi_024),								//	input		[63:0]													addi_024,
		.addi_025									(s1_addi_025),								//	input		[63:0]													addi_025,
		.addi_026									(s1_addi_026),								//	input		[63:0]													addi_026,
		.addi_027									(s1_addi_027),								//	input		[63:0]													addi_027,
		.addi_028									(s1_addi_028),								//	input		[63:0]													addi_028,
		.addi_029									(s1_addi_029),								//	input		[63:0]													addi_029,
		.addi_030									(s1_addi_030),								//	input		[63:0]													addi_030,
		.addi_031									(s1_addi_031),								//	input		[63:0]													addi_031,
		.addi_032									(s1_addi_032),								//	input		[63:0]													addi_032,
		.addi_033									(s1_addi_033),								//	input		[63:0]													addi_033,
		.addi_034									(s1_addi_034),								//	input		[63:0]													addi_034,
		.addi_035									(s1_addi_035),								//	input		[63:0]													addi_035,
		// Accuaddation Data Out: floating-point type
		.add_oe										(s1_add_oe),									//	output	[35:0]													add_oe,
		.addo_000									(s1_addo_000),								//	output	[31:0]													addo_000,
		.addo_001									(s1_addo_001),								//	output	[31:0]													addo_001,
		.addo_002									(s1_addo_002),								//	output	[31:0]													addo_002,
		.addo_003									(s1_addo_003),								//	output	[31:0]													addo_003,
		.addo_004									(s1_addo_004),								//	output	[31:0]													addo_004,
		.addo_005									(s1_addo_005),								//	output	[31:0]													addo_005,
		.addo_006									(s1_addo_006),								//	output	[31:0]													addo_006,
		.addo_007									(s1_addo_007),								//	output	[31:0]													addo_007,
		.addo_008									(s1_addo_008),								//	output	[31:0]													addo_008,
		.addo_009									(s1_addo_009),								//	output	[31:0]													addo_009,
		.addo_010									(s1_addo_010),								//	output	[31:0]													addo_010,
		.addo_011									(s1_addo_011),								//	output	[31:0]													addo_011,
		.addo_012									(s1_addo_012),								//	output	[31:0]													addo_012,
		.addo_013									(s1_addo_013),								//	output	[31:0]													addo_013,
		.addo_014									(s1_addo_014),								//	output	[31:0]													addo_014,
		.addo_015									(s1_addo_015),								//	output	[31:0]													addo_015,
		.addo_016									(s1_addo_016),								//	output	[31:0]													addo_016,
		.addo_017									(s1_addo_017),								//	output	[31:0]													addo_017,
		.addo_018									(s1_addo_018),								//	output	[31:0]													addo_018,
		.addo_019									(s1_addo_019),								//	output	[31:0]													addo_019,
		.addo_020									(s1_addo_020),								//	output	[31:0]													addo_020,
		.addo_021									(s1_addo_021),								//	output	[31:0]													addo_021,
		.addo_022									(s1_addo_022),								//	output	[31:0]													addo_022,
		.addo_023									(s1_addo_023),								//	output	[31:0]													addo_023,
		.addo_024									(s1_addo_024),								//	output	[31:0]													addo_024,
		.addo_025									(s1_addo_025),								//	output	[31:0]													addo_025,
		.addo_026									(s1_addo_026),								//	output	[31:0]													addo_026,
		.addo_027									(s1_addo_027),								//	output	[31:0]													addo_027,
		.addo_028									(s1_addo_028),								//	output	[31:0]													addo_028,
		.addo_029									(s1_addo_029),								//	output	[31:0]													addo_029,
		.addo_030									(s1_addo_030),								//	output	[31:0]													addo_030,
		.addo_031									(s1_addo_031),								//	output	[31:0]													addo_031,
		.addo_032									(s1_addo_032),								//	output	[31:0]													addo_032,
		.addo_033									(s1_addo_033),								//	output	[31:0]													addo_033,
		.addo_034									(s1_addo_034),								//	output	[31:0]													addo_034,
		.addo_035									(s1_addo_035)									//	output	[31:0]													addo_035
	);

		// Step 1 memory
	wire	[5:0]																	s1_wr_en;
	wire	[191:0]																s1_wdata_00,s1_wdata_01,s1_wdata_02,s1_wdata_03,s1_wdata_04,s1_wdata_05;
	wire	[5:0]																	s1_rd_en;
	wire	[191:0]																s1_rdata_00,s1_rdata_01,s1_rdata_02,s1_rdata_03,s1_rdata_04,s1_rdata_05;

	assign	s1_wr_en = mat_e_state0 & mul_oe[0] ? {6{1'b1}} : 
										 mat_e_state1 & mul_oe[0] ? {5'd0,{1{1'b1}}} : 6'd0;

	assign	s1_wdata_00 = {mulo_017,mulo_014,mulo_011,mulo_008,mulo_005,mulo_002};
	assign	s1_wdata_01 = {mulo_035,mulo_032,mulo_029,mulo_026,mulo_023,mulo_020};
	assign	s1_wdata_02 = {mulo_053,mulo_050,mulo_047,mulo_044,mulo_041,mulo_038};
	assign	s1_wdata_03 = {mulo_071,mulo_068,mulo_065,mulo_062,mulo_059,mulo_056};
	assign	s1_wdata_04 = {mulo_089,mulo_086,mulo_083,mulo_080,mulo_077,mulo_074};
	assign	s1_wdata_05 = {mulo_107,mulo_104,mulo_101,mulo_098,mulo_095,mulo_092};

	assign	s1_rd_en = mat_e_state0 & s1_add_oe[0] ? {6{1'b1}} : 
										 mat_e_state1 & s1_add_oe[0] ? {5'd0,{1{1'b1}}} : 6'd0;

	fifo_parallel6_bit192 fifo0 (
	  .aclk											(aclk),      									// 	input 			 														aclk,
	  .aresetn									(aresetn),     								// 	input 				 													aresetn,
		// FIFO Data In: floating-point type
		.wr_en										(s1_wr_en),										//	input		[5:0]														wr_en,
		.wdata_00									(s1_wdata_00),								//	input		[191:0]													wdata_00,
		.wdata_01									(s1_wdata_01),								//	input		[191:0]													wdata_01,
		.wdata_02									(s1_wdata_02),								//	input		[191:0]													wdata_02,
		.wdata_03									(s1_wdata_03),								//	input		[191:0]													wdata_03,
		.wdata_04									(s1_wdata_04),								//	input		[191:0]													wdata_04,
		.wdata_05									(s1_wdata_05),								//	input		[191:0]													wdata_05,
		// FIFO Data Out: floating-point type
		.rd_en										(s1_rd_en),										//	input		[5:0]														rd_en,
		.rdata_00									(s1_rdata_00),								//	output	[191:0]													rdata_00,
		.rdata_01									(s1_rdata_01),								//	output	[191:0]													rdata_01,
		.rdata_02									(s1_rdata_02),								//	output	[191:0]													rdata_02,
		.rdata_03									(s1_rdata_03),								//	output	[191:0]													rdata_03,
		.rdata_04									(s1_rdata_04),								//	output	[191:0]													rdata_04,
		.rdata_05									(s1_rdata_05) 								//	output	[191:0]													rdata_05
	);

		// Step 2 accumulation
	wire	[35:0]																s2_add_ce;
	wire	[63:0]																s2_addi_000,s2_addi_001,s2_addi_002,s2_addi_003,s2_addi_004,s2_addi_005,s2_addi_006,s2_addi_007,s2_addi_008,s2_addi_009;
	wire	[63:0]																s2_addi_010,s2_addi_011,s2_addi_012,s2_addi_013,s2_addi_014,s2_addi_015,s2_addi_016,s2_addi_017,s2_addi_018,s2_addi_019;
	wire	[63:0]																s2_addi_020,s2_addi_021,s2_addi_022,s2_addi_023,s2_addi_024,s2_addi_025,s2_addi_026,s2_addi_027,s2_addi_028,s2_addi_029;
	wire	[63:0]																s2_addi_030,s2_addi_031,s2_addi_032,s2_addi_033,s2_addi_034,s2_addi_035;
	wire	[35:0]																s2_add_oe;
	wire	[31:0]																s2_addo_000,s2_addo_001,s2_addo_002,s2_addo_003,s2_addo_004,s2_addo_005,s2_addo_006,s2_addo_007,s2_addo_008,s2_addo_009;
	wire	[31:0]																s2_addo_010,s2_addo_011,s2_addo_012,s2_addo_013,s2_addo_014,s2_addo_015,s2_addo_016,s2_addo_017,s2_addo_018,s2_addo_019;
	wire	[31:0]																s2_addo_020,s2_addo_021,s2_addo_022,s2_addo_023,s2_addo_024,s2_addo_025,s2_addo_026,s2_addo_027,s2_addo_028,s2_addo_029;
	wire	[31:0]																s2_addo_030,s2_addo_031,s2_addo_032,s2_addo_033,s2_addo_034,s2_addo_035;

	reg																					s2_add_sw1;
	reg		[31:0]																s2_l1_vec0,s2_l1_vec1,s2_l1_vec2;
	reg		[4:0]																	s2_add_sw2;
	reg		[31:0]																s2_l2_vec0,s2_l2_vec1,s2_l2_vec2;
	reg		[2:0]																	s2_add_sw3;
	reg		[31:0]																s2_l3_vec0,s2_l3_vec1,s2_l3_vec2;
	reg																					s2_add_sw4;
	reg		[31:0]																s2_l4_vec0,s2_l4_vec1,s2_l4_vec2;

	//10个数据逐级相加
	//-- --  -- --  -- --  -- --  -- --
	//\   /  \   /  \   /  \   /  \   /
	// --			--		 --			--		 -- 0
	// \			 /		 \			 /		 \  /
	// 		---						---					--- 0
	// 		 \						 /					 \	/
	// 		 		   ---								 ---
	// 		 		    \										/
	// 		 		    				result

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	s2_add_sw1 <= 1'b0;
	  else if(!mat_e_state2)
	  	s2_add_sw1 <= 1'b0;
	  else if(mat_e_state2 & s1_add_oe[15])
	  	s2_add_sw1 <= s2_add_sw1 + 1'b1;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	s2_add_sw2 <= 5'd1;
	  else if(!mat_e_state2)
	  	s2_add_sw2 <= 5'd1;
	  else if(mat_e_state2 & s2_add_oe[0])
	  	s2_add_sw2 <= {s2_add_sw2[3:0],s2_add_sw2[4]};
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	s2_add_sw3 <= 3'd1;
	  else if(!mat_e_state2)
	  	s2_add_sw3 <= 3'd1;
	  else if(mat_e_state2 & s2_add_oe[3])
	  	s2_add_sw3 <= {s2_add_sw3[1:0],s2_add_sw3[2]};
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	s2_add_sw4 <= 1'b0;
	  else if(!mat_e_state2)
	  	s2_add_sw4 <= 1'b0;
	  else if(mat_e_state2 & s2_add_oe[6])
	  	s2_add_sw4 <= s2_add_sw4 + 1'b1;
	end

	always @(posedge aclk)
	begin
	  if(mat_e_state2 & s1_add_oe[15] & !s2_add_sw1)
	  begin
	  	s2_l1_vec0 <= s1_addo_015;
	  	s2_l1_vec1 <= s1_addo_016;
	  	s2_l1_vec2 <= s1_addo_017;
	  end

	  if(mat_e_state2 & s2_add_oe[0] & (s2_add_sw2[0] | s2_add_sw2[2]))
	  begin
	  	s2_l2_vec0 <= s2_addo_000;
	  	s2_l2_vec1 <= s2_addo_001;
	  	s2_l2_vec2 <= s2_addo_002;
	  end
	  else if(mat_e_state2 & s2_add_oe[0] & s2_add_sw2[3])
	  begin
	  	s2_l2_vec0 <= 32'd0;
	  	s2_l2_vec1 <= 32'd0;
	  	s2_l2_vec2 <= 32'd0;
	  end

	  if(mat_e_state2 & s2_add_oe[3] & s2_add_sw3[0])
	  begin
	  	s2_l3_vec0 <= s2_addo_003;
	  	s2_l3_vec1 <= s2_addo_004;
	  	s2_l3_vec2 <= s2_addo_005;
	  end
	  else if(mat_e_state2 & s2_add_oe[3] & s2_add_sw3[1])
	  begin
	  	s2_l3_vec0 <= 32'd0;
	  	s2_l3_vec1 <= 32'd0;
	  	s2_l3_vec2 <= 32'd0;
	  end

	  if(mat_e_state2 & s2_add_oe[6] & !s2_add_sw4)
	  begin
	  	s2_l4_vec0 <= s2_addo_006;
	  	s2_l4_vec1 <= s2_addo_007;
	  	s2_l4_vec2 <= s2_addo_008;
	  end
	end

	assign	s2_add_ce = mat_e_state0 & s1_add_oe[0] ? {36{1'b1}} : 
											mat_e_state1 & s1_add_oe[0] ? {30'd0,{6{1'b1}}} : 
											mat_e_state2 & s1_add_oe[9] & s2_add_sw1 ? {33'd0,{3{1'b1}}} :																						// 第1级10个数据两两相加，使用1-3加法器
											mat_e_state2 & s2_add_oe[0] & (s2_add_sw2[1] | s2_add_sw2[3] | s2_add_sw2[4]) ? {30'd0,{3{1'b1}},3'd0} :	// 第2级5个数据两两相加，使用4-6加法器
											mat_e_state2 & s2_add_oe[3] & (s2_add_sw3[1] | s2_add_sw3[2]) ? {27'd0,{3{1'b1}},6'd0} :									// 第3级3个数据两两相加，使用7-9加法器
											mat_e_state2 & s2_add_oe[6] & s2_add_sw4 ? {24'd0,{3{1'b1}},9'd0} :																				// 第4级2个数据两两相加，使用10-12加法器
											36'd0;

	assign	s2_addi_000 = mat_e_state2 & s1_add_oe[9] & s2_add_sw1 ? {s1_addo_015,s2_l1_vec0} : {s1_rdata_00[32*1-1:32*0],s1_addo_000};
	assign	s2_addi_001 = mat_e_state2 & s1_add_oe[9] & s2_add_sw1 ? {s1_addo_016,s2_l1_vec1} : {s1_rdata_00[32*2-1:32*1],s1_addo_001};
	assign	s2_addi_002 = mat_e_state2 & s1_add_oe[9] & s2_add_sw1 ? {s1_addo_017,s2_l1_vec2} : {s1_rdata_00[32*3-1:32*2],s1_addo_002};
	assign	s2_addi_003 = mat_e_state2 & s2_add_oe[0] & (s2_add_sw2[1] | s2_add_sw2[3] | s2_add_sw2[4]) ? {s2_addo_000,s2_l2_vec0} : {s1_rdata_00[32*4-1:32*3],s1_addo_003};
	assign	s2_addi_004 = mat_e_state2 & s2_add_oe[0] & (s2_add_sw2[1] | s2_add_sw2[3] | s2_add_sw2[4]) ? {s2_addo_001,s2_l2_vec1} : {s1_rdata_00[32*5-1:32*4],s1_addo_004};
	assign	s2_addi_005 = mat_e_state2 & s2_add_oe[0] & (s2_add_sw2[1] | s2_add_sw2[3] | s2_add_sw2[4]) ? {s2_addo_002,s2_l2_vec2} : {s1_rdata_00[32*6-1:32*5],s1_addo_005};
	assign	s2_addi_006 = mat_e_state2 & s2_add_oe[3] & (s2_add_sw3[1] | s2_add_sw3[2]) ? {s2_addo_003,s2_l3_vec0 } :{s1_rdata_01[32*1-1:32*0],s1_addo_006};
	assign	s2_addi_007 = mat_e_state2 & s2_add_oe[3] & (s2_add_sw3[1] | s2_add_sw3[2]) ? {s2_addo_004,s2_l3_vec1 } :{s1_rdata_01[32*2-1:32*1],s1_addo_007};
	assign	s2_addi_008 = mat_e_state2 & s2_add_oe[3] & (s2_add_sw3[1] | s2_add_sw3[2]) ? {s2_addo_005,s2_l3_vec2 } :{s1_rdata_01[32*3-1:32*2],s1_addo_008};
	assign	s2_addi_009 = mat_e_state2 & s2_add_oe[6] & s2_add_sw4 ? {s2_addo_006,s2_l4_vec0} : {s1_rdata_01[32*4-1:32*3],s1_addo_009};
	assign	s2_addi_010 = mat_e_state2 & s2_add_oe[6] & s2_add_sw4 ? {s2_addo_007,s2_l4_vec1} : {s1_rdata_01[32*5-1:32*4],s1_addo_010};
	assign	s2_addi_011 = mat_e_state2 & s2_add_oe[6] & s2_add_sw4 ? {s2_addo_008,s2_l4_vec2} : {s1_rdata_01[32*6-1:32*5],s1_addo_011};
	assign	s2_addi_012 = {s1_rdata_02[32*1-1:32*0],s1_addo_012};
	assign	s2_addi_013 = {s1_rdata_02[32*2-1:32*1],s1_addo_013};
	assign	s2_addi_014 = {s1_rdata_02[32*3-1:32*2],s1_addo_014};
	assign	s2_addi_015 = {s1_rdata_02[32*4-1:32*3],s1_addo_015};
	assign	s2_addi_016 = {s1_rdata_02[32*5-1:32*4],s1_addo_016};
	assign	s2_addi_017 = {s1_rdata_02[32*6-1:32*5],s1_addo_017};
	assign	s2_addi_018 = {s1_rdata_03[32*1-1:32*0],s1_addo_018};
	assign	s2_addi_019 = {s1_rdata_03[32*2-1:32*1],s1_addo_019};
	assign	s2_addi_020 = {s1_rdata_03[32*3-1:32*2],s1_addo_020};
	assign	s2_addi_021 = {s1_rdata_03[32*4-1:32*3],s1_addo_021};
	assign	s2_addi_022 = {s1_rdata_03[32*5-1:32*4],s1_addo_022};
	assign	s2_addi_023 = {s1_rdata_03[32*6-1:32*5],s1_addo_023};
	assign	s2_addi_024 = {s1_rdata_04[32*1-1:32*0],s1_addo_024};
	assign	s2_addi_025 = {s1_rdata_04[32*2-1:32*1],s1_addo_025};
	assign	s2_addi_026 = {s1_rdata_04[32*3-1:32*2],s1_addo_026};
	assign	s2_addi_027 = {s1_rdata_04[32*4-1:32*3],s1_addo_027};
	assign	s2_addi_028 = {s1_rdata_04[32*5-1:32*4],s1_addo_028};
	assign	s2_addi_029 = {s1_rdata_04[32*6-1:32*5],s1_addo_029};
	assign	s2_addi_030 = {s1_rdata_05[32*1-1:32*0],s1_addo_030};
	assign	s2_addi_031 = {s1_rdata_05[32*2-1:32*1],s1_addo_031};
	assign	s2_addi_032 = {s1_rdata_05[32*3-1:32*2],s1_addo_032};
	assign	s2_addi_033 = {s1_rdata_05[32*4-1:32*3],s1_addo_033};
	assign	s2_addi_034 = {s1_rdata_05[32*5-1:32*4],s1_addo_034};
	assign	s2_addi_035 = {s1_rdata_05[32*6-1:32*5],s1_addo_035};

		// ET × Δxc out
	assign	mat_ec_xc_valid = mat_e_state2 & s2_add_oe[9];
	assign	mat_ec_xc_value = {s2_addo_011,s2_addo_010,s2_addo_009};

	add_parallel36_lat11 mat_add1 (
	  .aclk											(aclk),      									// 	input 			 														aclk,
	  .aresetn									(aresetn),     								// 	input 				 													aresetn,
		// Accuaddation Data In: floating-point type
		.add_ce										(s2_add_ce),									//	input		[35:0]													add_ce,
		.addi_000									(s2_addi_000),								//	input		[63:0]													addi_000,
		.addi_001									(s2_addi_001),								//	input		[63:0]													addi_001,
		.addi_002									(s2_addi_002),								//	input		[63:0]													addi_002,
		.addi_003									(s2_addi_003),								//	input		[63:0]													addi_003,
		.addi_004									(s2_addi_004),								//	input		[63:0]													addi_004,
		.addi_005									(s2_addi_005),								//	input		[63:0]													addi_005,
		.addi_006									(s2_addi_006),								//	input		[63:0]													addi_006,
		.addi_007									(s2_addi_007),								//	input		[63:0]													addi_007,
		.addi_008									(s2_addi_008),								//	input		[63:0]													addi_008,
		.addi_009									(s2_addi_009),								//	input		[63:0]													addi_009,
		.addi_010									(s2_addi_010),								//	input		[63:0]													addi_010,
		.addi_011									(s2_addi_011),								//	input		[63:0]													addi_011,
		.addi_012									(s2_addi_012),								//	input		[63:0]													addi_012,
		.addi_013									(s2_addi_013),								//	input		[63:0]													addi_013,
		.addi_014									(s2_addi_014),								//	input		[63:0]													addi_014,
		.addi_015									(s2_addi_015),								//	input		[63:0]													addi_015,
		.addi_016									(s2_addi_016),								//	input		[63:0]													addi_016,
		.addi_017									(s2_addi_017),								//	input		[63:0]													addi_017,
		.addi_018									(s2_addi_018),								//	input		[63:0]													addi_018,
		.addi_019									(s2_addi_019),								//	input		[63:0]													addi_019,
		.addi_020									(s2_addi_020),								//	input		[63:0]													addi_020,
		.addi_021									(s2_addi_021),								//	input		[63:0]													addi_021,
		.addi_022									(s2_addi_022),								//	input		[63:0]													addi_022,
		.addi_023									(s2_addi_023),								//	input		[63:0]													addi_023,
		.addi_024									(s2_addi_024),								//	input		[63:0]													addi_024,
		.addi_025									(s2_addi_025),								//	input		[63:0]													addi_025,
		.addi_026									(s2_addi_026),								//	input		[63:0]													addi_026,
		.addi_027									(s2_addi_027),								//	input		[63:0]													addi_027,
		.addi_028									(s2_addi_028),								//	input		[63:0]													addi_028,
		.addi_029									(s2_addi_029),								//	input		[63:0]													addi_029,
		.addi_030									(s2_addi_030),								//	input		[63:0]													addi_030,
		.addi_031									(s2_addi_031),								//	input		[63:0]													addi_031,
		.addi_032									(s2_addi_032),								//	input		[63:0]													addi_032,
		.addi_033									(s2_addi_033),								//	input		[63:0]													addi_033,
		.addi_034									(s2_addi_034),								//	input		[63:0]													addi_034,
		.addi_035									(s2_addi_035),								//	input		[63:0]													addi_035,
		// Accuaddation Data Out: floating-point type
		.add_oe										(s2_add_oe),									//	output	[35:0]													add_oe,
		.addo_000									(s2_addo_000),								//	output	[31:0]													addo_000,
		.addo_001									(s2_addo_001),								//	output	[31:0]													addo_001,
		.addo_002									(s2_addo_002),								//	output	[31:0]													addo_002,
		.addo_003									(s2_addo_003),								//	output	[31:0]													addo_003,
		.addo_004									(s2_addo_004),								//	output	[31:0]													addo_004,
		.addo_005									(s2_addo_005),								//	output	[31:0]													addo_005,
		.addo_006									(s2_addo_006),								//	output	[31:0]													addo_006,
		.addo_007									(s2_addo_007),								//	output	[31:0]													addo_007,
		.addo_008									(s2_addo_008),								//	output	[31:0]													addo_008,
		.addo_009									(s2_addo_009),								//	output	[31:0]													addo_009,
		.addo_010									(s2_addo_010),								//	output	[31:0]													addo_010,
		.addo_011									(s2_addo_011),								//	output	[31:0]													addo_011,
		.addo_012									(s2_addo_012),								//	output	[31:0]													addo_012,
		.addo_013									(s2_addo_013),								//	output	[31:0]													addo_013,
		.addo_014									(s2_addo_014),								//	output	[31:0]													addo_014,
		.addo_015									(s2_addo_015),								//	output	[31:0]													addo_015,
		.addo_016									(s2_addo_016),								//	output	[31:0]													addo_016,
		.addo_017									(s2_addo_017),								//	output	[31:0]													addo_017,
		.addo_018									(s2_addo_018),								//	output	[31:0]													addo_018,
		.addo_019									(s2_addo_019),								//	output	[31:0]													addo_019,
		.addo_020									(s2_addo_020),								//	output	[31:0]													addo_020,
		.addo_021									(s2_addo_021),								//	output	[31:0]													addo_021,
		.addo_022									(s2_addo_022),								//	output	[31:0]													addo_022,
		.addo_023									(s2_addo_023),								//	output	[31:0]													addo_023,
		.addo_024									(s2_addo_024),								//	output	[31:0]													addo_024,
		.addo_025									(s2_addo_025),								//	output	[31:0]													addo_025,
		.addo_026									(s2_addo_026),								//	output	[31:0]													addo_026,
		.addo_027									(s2_addo_027),								//	output	[31:0]													addo_027,
		.addo_028									(s2_addo_028),								//	output	[31:0]													addo_028,
		.addo_029									(s2_addo_029),								//	output	[31:0]													addo_029,
		.addo_030									(s2_addo_030),								//	output	[31:0]													addo_030,
		.addo_031									(s2_addo_031),								//	output	[31:0]													addo_031,
		.addo_032									(s2_addo_032),								//	output	[31:0]													addo_032,
		.addo_033									(s2_addo_033),								//	output	[31:0]													addo_033,
		.addo_034									(s2_addo_034),								//	output	[31:0]													addo_034,
		.addo_035									(s2_addo_035)									//	output	[31:0]													addo_035
	);

		// Step 2 memory
	wire																				dp1_we;
	wire	[1:0]																	dp1_wdata;
	wire																				dp1_full;
	wire																				dp1_re;
	wire	[1:0]																	dp1_rdata;
	wire																				dp1_empty;

	wire	[11:0]																s2_wr_en;
	wire	[191:0]																s2_wdata_00,s2_wdata_01,s2_wdata_02,s2_wdata_03,s2_wdata_04,s2_wdata_05,s2_wdata_06,s2_wdata_07,s2_wdata_08,s2_wdata_09,s2_wdata_10,s2_wdata_11;
	wire	[5:0]																	s2_rdup_en0,s2_rdup_en1;
	wire																				s2_rdup_en2;
	wire	[5:0]																	s2_rddn_en0;
	wire	[11:0]																s2_rd_en;
	wire	[191:0]																s2_rdata_00,s2_rdata_01,s2_rdata_02,s2_rdata_03,s2_rdata_04,s2_rdata_05,s2_rdata_06,s2_rdata_07,s2_rdata_08,s2_rdata_09,s2_rdata_10,s2_rdata_11;

	wire	[35:0]																s3_add_ce;
	wire	[63:0]																s3_addi_000,s3_addi_001,s3_addi_002,s3_addi_003,s3_addi_004,s3_addi_005,s3_addi_006,s3_addi_007,s3_addi_008,s3_addi_009;
	wire	[63:0]																s3_addi_010,s3_addi_011,s3_addi_012,s3_addi_013,s3_addi_014,s3_addi_015,s3_addi_016,s3_addi_017,s3_addi_018,s3_addi_019;
	wire	[63:0]																s3_addi_020,s3_addi_021,s3_addi_022,s3_addi_023,s3_addi_024,s3_addi_025,s3_addi_026,s3_addi_027,s3_addi_028,s3_addi_029;
	wire	[63:0]																s3_addi_030,s3_addi_031,s3_addi_032,s3_addi_033,s3_addi_034,s3_addi_035;
	wire	[35:0]																s3_add_oe;
	wire	[31:0]																s3_addo_000,s3_addo_001,s3_addo_002,s3_addo_003,s3_addo_004,s3_addo_005,s3_addo_006,s3_addo_007,s3_addo_008,s3_addo_009;
	wire	[31:0]																s3_addo_010,s3_addo_011,s3_addo_012,s3_addo_013,s3_addo_014,s3_addo_015,s3_addo_016,s3_addo_017,s3_addo_018,s3_addo_019;
	wire	[31:0]																s3_addo_020,s3_addo_021,s3_addo_022,s3_addo_023,s3_addo_024,s3_addo_025,s3_addo_026,s3_addo_027,s3_addo_028,s3_addo_029;
	wire	[31:0]																s3_addo_030,s3_addo_031,s3_addo_032,s3_addo_033,s3_addo_034,s3_addo_035;
	wire	[5:0]																	wdata_up_empty,wdata_dn_empty;

	reg																					s3_add_oe0_d1;
	reg		[1:0]																	s3_push0;
	reg		[5:0]																	s3_addo_mux0,s3_addo_mux0_d1;
	reg																					s3_push0_d1;
	reg																					s3_push0_last;
	wire	[191:0]																s2_updata_mux0;

	reg		[1:0]																	s3_push1;
	reg		[5:0]																	s3_addo_mux1,s3_addo_mux1_d1;
	reg																					s3_push1_d1;
	reg		[191:0]																s2_data_o;

	assign	dp1_we = mat_e_ins_en & !dp1_full;
	assign	dp1_wdata = mat_e_ins;

	assign	dp1_re = s2_add_oe[0] & (mat_e_state0 | mat_e_state1) & !dp1_empty;

	sfifo_s1_lram #(
		.DSIZE(DSIZE1),
		.ASIZE(ASIZE1)
	) fifo_ins (
		.clk											(aclk),												//	input             											clk,
		.srst											(!aresetn),										//	input             											srst,
		.wr_en										(dp1_we),											//	input             											wr_en,
		.din											(dp1_wdata),									//	input 	[DSIZE-1:0]  										din,
		.full											(dp1_full),										//	output 			         										full,
		.rd_en										(dp1_re),											//	input              											rd_en,
		.dout											(dp1_rdata),									//	output	[DSIZE-1:0] 										dout,
		.empty										(dp1_empty)										//	output 			         										empty
	);

	assign	s2_wr_en[5:0]  = mat_e_state0 && (dp1_re && (dp1_rdata == 2'b01) || s3_add_oe[0]) ? {6{1'b1}} : 
													 mat_e_state1 && (dp1_re && (dp1_rdata == 2'b01) || s3_add_oe[0]) ? {5'd0,{1{1'b1}}} : 6'd0;
	assign	s2_wr_en[11:6] = mat_e_state0 & s2_add_oe[0] ? {6{1'b1}} : 
													 mat_e_state1 & s2_add_oe[0] ? {5'd0,{1{1'b1}}} : 6'd0;

		// add a
	assign	s2_wdata_00 = dp1_re && (dp1_rdata == 2'b01) ? 192'd0 : {s3_addo_005,s3_addo_004,s3_addo_003,s3_addo_002,s3_addo_001,s3_addo_000};
	assign	s2_wdata_01 = dp1_re && (dp1_rdata == 2'b01) ? 192'd0 : {s3_addo_011,s3_addo_010,s3_addo_009,s3_addo_008,s3_addo_007,s3_addo_006};
	assign	s2_wdata_02 = dp1_re && (dp1_rdata == 2'b01) ? 192'd0 : {s3_addo_017,s3_addo_016,s3_addo_015,s3_addo_014,s3_addo_013,s3_addo_012};
	assign	s2_wdata_03 = dp1_re && (dp1_rdata == 2'b01) ? 192'd0 : {s3_addo_023,s3_addo_022,s3_addo_021,s3_addo_020,s3_addo_019,s3_addo_018};
	assign	s2_wdata_04 = dp1_re && (dp1_rdata == 2'b01) ? 192'd0 : {s3_addo_029,s3_addo_028,s3_addo_027,s3_addo_026,s3_addo_025,s3_addo_024};
	assign	s2_wdata_05 = dp1_re && (dp1_rdata == 2'b01) ? 192'd0 : {s3_addo_035,s3_addo_034,s3_addo_033,s3_addo_032,s3_addo_031,s3_addo_030};

		// add b
	assign	s2_wdata_06 = {s2_addo_005,s2_addo_004,s2_addo_003,s2_addo_002,s2_addo_001,s2_addo_000};
	assign	s2_wdata_07 = {s2_addo_011,s2_addo_010,s2_addo_009,s2_addo_008,s2_addo_007,s2_addo_006};
	assign	s2_wdata_08 = {s2_addo_017,s2_addo_016,s2_addo_015,s2_addo_014,s2_addo_013,s2_addo_012};
	assign	s2_wdata_09 = {s2_addo_023,s2_addo_022,s2_addo_021,s2_addo_020,s2_addo_019,s2_addo_018};
	assign	s2_wdata_10 = {s2_addo_029,s2_addo_028,s2_addo_027,s2_addo_026,s2_addo_025,s2_addo_024};
	assign	s2_wdata_11 = {s2_addo_035,s2_addo_034,s2_addo_033,s2_addo_032,s2_addo_031,s2_addo_030};

	assign	s2_rdup_en0 = mat_e_state0 & !wdata_up_empty[0] & !wdata_dn_empty[0] ? {6{1'b1}} : 
												mat_e_state1 & !wdata_up_empty[0] & !wdata_dn_empty[0] ? {5'd0,{1{1'b1}}} : 6'd0;
	assign	s2_rddn_en0 = s2_rdup_en0;
	assign	s2_rdup_en1 = {6{s3_push0}} & s3_addo_mux0;
	assign	s2_rd_en = {s2_rddn_en0,s2_rdup_en0 | s2_rdup_en1 | {5'd0,s2_rdup_en2}};

		// E x (inv C) x E transposition accumulated result output
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	s3_add_oe0_d1 <= 1'b0;
	  else
	  	s3_add_oe0_d1 <= s3_add_oe[0];
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	s3_push0 <= 2'b00;
	  else if(mat_e_state0 && dp1_re && (dp1_rdata == 2'b10))
	  	s3_push0 <= 2'b01;
	  else if(s3_push0[0] & !s3_add_oe[0] & s3_add_oe0_d1)
	  	s3_push0 <= 2'b10;
	  else if(s3_push0_last & s3_push0[1] & s3_addo_mux0[5])
	  	s3_push0 <= 2'b00;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	s3_addo_mux0 <= 6'd0;
	  else if(s3_push0[0] & !s3_add_oe[0] & s3_add_oe0_d1)
	  	s3_addo_mux0 <= 6'd1;
	  else if(s3_push0_last & s3_push0[1] & s3_addo_mux0[5])
	  	s3_addo_mux0 <= 6'd0;
	  else if(s3_push0[1])
	  	s3_addo_mux0 <= {s3_addo_mux0[4:0],s3_addo_mux0[5]};
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	s3_push0_last <= 1'b0;
	  else if(!s3_push0_last & s3_push0[1] & wdata_up_empty[0])
	  	s3_push0_last <= 1'b1;
	  else if(s3_push0_last & s3_addo_mux0_d1[5])
	  	s3_push0_last <= 1'b0;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  begin
	  	s3_push0_d1			<= 1'b0;
	  	s3_addo_mux0_d1 <= 6'd0;
	  end
	  else
	  begin
	  	s3_push0_d1			<= s3_push0[1];
	  	s3_addo_mux0_d1 <= s3_addo_mux0;
	  end
	end

	assign	s2_updata_mux0 = s3_addo_mux0[0] ? s2_rdata_00 : s3_addo_mux0[1] ? s2_rdata_01 : s3_addo_mux0[2] ? s2_rdata_02 : 
													 s3_addo_mux0[3] ? s2_rdata_03 : s3_addo_mux0[4] ? s2_rdata_04 : s3_addo_mux0[5] ? s2_rdata_05 : 192'd0;

		// E x (inv C) x w accumulated result output
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	s3_push1 <= 2'b00;
	  else if(mat_e_state1 && dp1_re && (dp1_rdata == 2'b10))
	  	s3_push1 <= 2'b01;
	  else if(s3_push1[0] & !s3_add_oe[0] & s3_add_oe0_d1)
	  	s3_push1 <= 2'b10;
	  else if(wdata_up_empty[0] & s3_push1[1] & s3_addo_mux1[5])
	  	s3_push1 <= 2'b00;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	s3_addo_mux1 <= 6'd0;
	   else if(s3_push1[0] & !s3_add_oe[0] & s3_add_oe0_d1)
	  	s3_addo_mux1 <= 6'd1;
	  else if(wdata_up_empty[0] & s3_push1[1] & s3_addo_mux1[5])
	  	s3_addo_mux1 <= 6'd0;
	  else if(s3_push1[1])
	  	s3_addo_mux1 <= {s3_addo_mux1[4:0],s3_addo_mux1[5]};
	end

	assign	s2_rdup_en2 = s3_push1[1] & s3_addo_mux1[0] & !wdata_up_empty[0];

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  begin
	  	s3_push1_d1			<= 1'b0;
	  	s3_addo_mux1_d1 <= 6'd0;
	  end
	  else
	  begin
	  	s3_push1_d1			<= s3_push1[1];
	  	s3_addo_mux1_d1 <= s3_addo_mux1;
	  end
	end

		// result output
	always @(posedge aclk)
	begin
	  if(s3_push0)
	  	s2_data_o <= s2_updata_mux0;
	  else if(s2_rdup_en2)
	  	s2_data_o <= s2_rdata_00;
	end

	assign	mat_ec_et_valid = s3_push0_d1;
	assign	mat_ec_et_last  = s3_push0_last & s3_addo_mux0_d1[5];
	assign	mat_ec_et_value = s2_data_o;

	assign	mat_ec_w_valid = s3_push1_d1;
	assign	mat_ec_w_last	 = s3_push1_d1 & s3_addo_mux1_d1[5] & wdata_up_empty[0];
	assign	mat_ec_w_value = s3_addo_mux1_d1[0] ? s2_data_o[32*1-1:32*0] : s3_addo_mux1_d1[1] ? s2_data_o[32*2-1:32*1] : s3_addo_mux1_d1[2] ? s2_data_o[32*3-1:32*2] : 
													 s3_addo_mux1_d1[3] ? s2_data_o[32*4-1:32*3] : s3_addo_mux1_d1[4] ? s2_data_o[32*5-1:32*4] : s3_addo_mux1_d1[5] ? s2_data_o[32*6-1:32*5] : 32'd0;

	fifo_parallel12_bit192 fifo1 (
	  .aclk											(aclk),      									// 	input 			 														aclk,
	  .aresetn									(aresetn),     								// 	input 				 													aresetn,
		// FIFO Data In: floating-point type
		.wr_en										(s2_wr_en),										//	input		[11:0]													wr_en,
		.wdata_00									(s2_wdata_00),								//	input		[191:0]													wdata_00,
		.wdata_01									(s2_wdata_01),								//	input		[191:0]													wdata_01,
		.wdata_02									(s2_wdata_02),								//	input		[191:0]													wdata_02,
		.wdata_03									(s2_wdata_03),								//	input		[191:0]													wdata_03,
		.wdata_04									(s2_wdata_04),								//	input		[191:0]													wdata_04,
		.wdata_05									(s2_wdata_05),								//	input		[191:0]													wdata_05,
		.wdata_06									(s2_wdata_06),								//	input		[191:0]													wdata_06,
		.wdata_07									(s2_wdata_07),								//	input		[191:0]													wdata_07,
		.wdata_08									(s2_wdata_08),								//	input		[191:0]													wdata_08,
		.wdata_09									(s2_wdata_09),								//	input		[191:0]													wdata_09,
		.wdata_10									(s2_wdata_10),								//	input		[191:0]													wdata_10,
		.wdata_11									(s2_wdata_11),								//	input		[191:0]													wdata_11,
		.wdata_up_empty						(wdata_up_empty),							//	output	[5:0]														wdata_up_empty,
		.wdata_dn_empty						(wdata_dn_empty),							//	output	[5:0]														wdata_dn_empty,
		// FIFO Data Out: floating-point type
		.rd_en										(s2_rd_en),										//	input		[11:0]													rd_en,
		.rdata_00									(s2_rdata_00),								//	output	[191:0]													rdata_00,
		.rdata_01									(s2_rdata_01),								//	output	[191:0]													rdata_01,
		.rdata_02									(s2_rdata_02),								//	output	[191:0]													rdata_02,
		.rdata_03									(s2_rdata_03),								//	output	[191:0]													rdata_03,
		.rdata_04									(s2_rdata_04),								//	output	[191:0]													rdata_04,
		.rdata_05									(s2_rdata_05),								//	output	[191:0]													rdata_05,
		.rdata_06									(s2_rdata_06),								//	output	[191:0]													rdata_06,
		.rdata_07									(s2_rdata_07),								//	output	[191:0]													rdata_07,
		.rdata_08									(s2_rdata_08),								//	output	[191:0]													rdata_08,
		.rdata_09									(s2_rdata_09),								//	output	[191:0]													rdata_09,
		.rdata_10									(s2_rdata_10),								//	output	[191:0]													rdata_10,
		.rdata_11									(s2_rdata_11) 								//	output	[191:0]													rdata_11
	);

		// Step 3 accumulation
	assign	s3_add_ce = mat_e_state0 & !wdata_up_empty[0] & !wdata_dn_empty[0] ? {36{1'b1}} : 
											mat_e_state1 & !wdata_up_empty[0] & !wdata_dn_empty[0] ? {30'd0,{6{1'b1}}} : 36'd0;

	assign	s3_addi_000 = {s2_rdata_06[32*1-1:32*0],s2_rdata_00[32*1-1:32*0]};
	assign	s3_addi_001 = {s2_rdata_06[32*2-1:32*1],s2_rdata_00[32*2-1:32*1]};
	assign	s3_addi_002 = {s2_rdata_06[32*3-1:32*2],s2_rdata_00[32*3-1:32*2]};
	assign	s3_addi_003 = {s2_rdata_06[32*4-1:32*3],s2_rdata_00[32*4-1:32*3]};
	assign	s3_addi_004 = {s2_rdata_06[32*5-1:32*4],s2_rdata_00[32*5-1:32*4]};
	assign	s3_addi_005 = {s2_rdata_06[32*6-1:32*5],s2_rdata_00[32*6-1:32*5]};
	assign	s3_addi_006 = {s2_rdata_07[32*1-1:32*0],s2_rdata_01[32*1-1:32*0]};
	assign	s3_addi_007 = {s2_rdata_07[32*2-1:32*1],s2_rdata_01[32*2-1:32*1]};
	assign	s3_addi_008 = {s2_rdata_07[32*3-1:32*2],s2_rdata_01[32*3-1:32*2]};
	assign	s3_addi_009 = {s2_rdata_07[32*4-1:32*3],s2_rdata_01[32*4-1:32*3]};
	assign	s3_addi_010 = {s2_rdata_07[32*5-1:32*4],s2_rdata_01[32*5-1:32*4]};
	assign	s3_addi_011 = {s2_rdata_07[32*6-1:32*5],s2_rdata_01[32*6-1:32*5]};
	assign	s3_addi_012 = {s2_rdata_08[32*1-1:32*0],s2_rdata_02[32*1-1:32*0]};
	assign	s3_addi_013 = {s2_rdata_08[32*2-1:32*1],s2_rdata_02[32*2-1:32*1]};
	assign	s3_addi_014 = {s2_rdata_08[32*3-1:32*2],s2_rdata_02[32*3-1:32*2]};
	assign	s3_addi_015 = {s2_rdata_08[32*4-1:32*3],s2_rdata_02[32*4-1:32*3]};
	assign	s3_addi_016 = {s2_rdata_08[32*5-1:32*4],s2_rdata_02[32*5-1:32*4]};
	assign	s3_addi_017 = {s2_rdata_08[32*6-1:32*5],s2_rdata_02[32*6-1:32*5]};
	assign	s3_addi_018 = {s2_rdata_09[32*1-1:32*0],s2_rdata_03[32*1-1:32*0]};
	assign	s3_addi_019 = {s2_rdata_09[32*2-1:32*1],s2_rdata_03[32*2-1:32*1]};
	assign	s3_addi_020 = {s2_rdata_09[32*3-1:32*2],s2_rdata_03[32*3-1:32*2]};
	assign	s3_addi_021 = {s2_rdata_09[32*4-1:32*3],s2_rdata_03[32*4-1:32*3]};
	assign	s3_addi_022 = {s2_rdata_09[32*5-1:32*4],s2_rdata_03[32*5-1:32*4]};
	assign	s3_addi_023 = {s2_rdata_09[32*6-1:32*5],s2_rdata_03[32*6-1:32*5]};
	assign	s3_addi_024 = {s2_rdata_10[32*1-1:32*0],s2_rdata_04[32*1-1:32*0]};
	assign	s3_addi_025 = {s2_rdata_10[32*2-1:32*1],s2_rdata_04[32*2-1:32*1]};
	assign	s3_addi_026 = {s2_rdata_10[32*3-1:32*2],s2_rdata_04[32*3-1:32*2]};
	assign	s3_addi_027 = {s2_rdata_10[32*4-1:32*3],s2_rdata_04[32*4-1:32*3]};
	assign	s3_addi_028 = {s2_rdata_10[32*5-1:32*4],s2_rdata_04[32*5-1:32*4]};
	assign	s3_addi_029 = {s2_rdata_10[32*6-1:32*5],s2_rdata_04[32*6-1:32*5]};
	assign	s3_addi_030 = {s2_rdata_11[32*1-1:32*0],s2_rdata_05[32*1-1:32*0]};
	assign	s3_addi_031 = {s2_rdata_11[32*2-1:32*1],s2_rdata_05[32*2-1:32*1]};
	assign	s3_addi_032 = {s2_rdata_11[32*3-1:32*2],s2_rdata_05[32*3-1:32*2]};
	assign	s3_addi_033 = {s2_rdata_11[32*4-1:32*3],s2_rdata_05[32*4-1:32*3]};
	assign	s3_addi_034 = {s2_rdata_11[32*5-1:32*4],s2_rdata_05[32*5-1:32*4]};
	assign	s3_addi_035 = {s2_rdata_11[32*6-1:32*5],s2_rdata_05[32*6-1:32*5]};

	add_parallel36_lat8 mat_add2 (
	  .aclk											(aclk),      									// 	input 			 														aclk,
	  .aresetn									(aresetn),     								// 	input 				 													aresetn,
		// Accuaddation Data In: floating-point type
		.add_ce										(s3_add_ce),									//	input		[35:0]													add_ce,
		.addi_000									(s3_addi_000),								//	input		[63:0]													addi_000,
		.addi_001									(s3_addi_001),								//	input		[63:0]													addi_001,
		.addi_002									(s3_addi_002),								//	input		[63:0]													addi_002,
		.addi_003									(s3_addi_003),								//	input		[63:0]													addi_003,
		.addi_004									(s3_addi_004),								//	input		[63:0]													addi_004,
		.addi_005									(s3_addi_005),								//	input		[63:0]													addi_005,
		.addi_006									(s3_addi_006),								//	input		[63:0]													addi_006,
		.addi_007									(s3_addi_007),								//	input		[63:0]													addi_007,
		.addi_008									(s3_addi_008),								//	input		[63:0]													addi_008,
		.addi_009									(s3_addi_009),								//	input		[63:0]													addi_009,
		.addi_010									(s3_addi_010),								//	input		[63:0]													addi_010,
		.addi_011									(s3_addi_011),								//	input		[63:0]													addi_011,
		.addi_012									(s3_addi_012),								//	input		[63:0]													addi_012,
		.addi_013									(s3_addi_013),								//	input		[63:0]													addi_013,
		.addi_014									(s3_addi_014),								//	input		[63:0]													addi_014,
		.addi_015									(s3_addi_015),								//	input		[63:0]													addi_015,
		.addi_016									(s3_addi_016),								//	input		[63:0]													addi_016,
		.addi_017									(s3_addi_017),								//	input		[63:0]													addi_017,
		.addi_018									(s3_addi_018),								//	input		[63:0]													addi_018,
		.addi_019									(s3_addi_019),								//	input		[63:0]													addi_019,
		.addi_020									(s3_addi_020),								//	input		[63:0]													addi_020,
		.addi_021									(s3_addi_021),								//	input		[63:0]													addi_021,
		.addi_022									(s3_addi_022),								//	input		[63:0]													addi_022,
		.addi_023									(s3_addi_023),								//	input		[63:0]													addi_023,
		.addi_024									(s3_addi_024),								//	input		[63:0]													addi_024,
		.addi_025									(s3_addi_025),								//	input		[63:0]													addi_025,
		.addi_026									(s3_addi_026),								//	input		[63:0]													addi_026,
		.addi_027									(s3_addi_027),								//	input		[63:0]													addi_027,
		.addi_028									(s3_addi_028),								//	input		[63:0]													addi_028,
		.addi_029									(s3_addi_029),								//	input		[63:0]													addi_029,
		.addi_030									(s3_addi_030),								//	input		[63:0]													addi_030,
		.addi_031									(s3_addi_031),								//	input		[63:0]													addi_031,
		.addi_032									(s3_addi_032),								//	input		[63:0]													addi_032,
		.addi_033									(s3_addi_033),								//	input		[63:0]													addi_033,
		.addi_034									(s3_addi_034),								//	input		[63:0]													addi_034,
		.addi_035									(s3_addi_035),								//	input		[63:0]													addi_035,
		// Accuaddation Data Out: floating-point type
		.add_oe										(s3_add_oe),									//	output	[35:0]													add_oe,
		.addo_000									(s3_addo_000),								//	output	[31:0]													addo_000,
		.addo_001									(s3_addo_001),								//	output	[31:0]													addo_001,
		.addo_002									(s3_addo_002),								//	output	[31:0]													addo_002,
		.addo_003									(s3_addo_003),								//	output	[31:0]													addo_003,
		.addo_004									(s3_addo_004),								//	output	[31:0]													addo_004,
		.addo_005									(s3_addo_005),								//	output	[31:0]													addo_005,
		.addo_006									(s3_addo_006),								//	output	[31:0]													addo_006,
		.addo_007									(s3_addo_007),								//	output	[31:0]													addo_007,
		.addo_008									(s3_addo_008),								//	output	[31:0]													addo_008,
		.addo_009									(s3_addo_009),								//	output	[31:0]													addo_009,
		.addo_010									(s3_addo_010),								//	output	[31:0]													addo_010,
		.addo_011									(s3_addo_011),								//	output	[31:0]													addo_011,
		.addo_012									(s3_addo_012),								//	output	[31:0]													addo_012,
		.addo_013									(s3_addo_013),								//	output	[31:0]													addo_013,
		.addo_014									(s3_addo_014),								//	output	[31:0]													addo_014,
		.addo_015									(s3_addo_015),								//	output	[31:0]													addo_015,
		.addo_016									(s3_addo_016),								//	output	[31:0]													addo_016,
		.addo_017									(s3_addo_017),								//	output	[31:0]													addo_017,
		.addo_018									(s3_addo_018),								//	output	[31:0]													addo_018,
		.addo_019									(s3_addo_019),								//	output	[31:0]													addo_019,
		.addo_020									(s3_addo_020),								//	output	[31:0]													addo_020,
		.addo_021									(s3_addo_021),								//	output	[31:0]													addo_021,
		.addo_022									(s3_addo_022),								//	output	[31:0]													addo_022,
		.addo_023									(s3_addo_023),								//	output	[31:0]													addo_023,
		.addo_024									(s3_addo_024),								//	output	[31:0]													addo_024,
		.addo_025									(s3_addo_025),								//	output	[31:0]													addo_025,
		.addo_026									(s3_addo_026),								//	output	[31:0]													addo_026,
		.addo_027									(s3_addo_027),								//	output	[31:0]													addo_027,
		.addo_028									(s3_addo_028),								//	output	[31:0]													addo_028,
		.addo_029									(s3_addo_029),								//	output	[31:0]													addo_029,
		.addo_030									(s3_addo_030),								//	output	[31:0]													addo_030,
		.addo_031									(s3_addo_031),								//	output	[31:0]													addo_031,
		.addo_032									(s3_addo_032),								//	output	[31:0]													addo_032,
		.addo_033									(s3_addo_033),								//	output	[31:0]													addo_033,
		.addo_034									(s3_addo_034),								//	output	[31:0]													addo_034,
		.addo_035									(s3_addo_035)									//	output	[31:0]													addo_035
	);

endmodule
