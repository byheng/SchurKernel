//----------------------------------------------------------------------------------------
// File Name		      : mat_e_invc.v
// Author		        	: Yihua Luo
// Description		    : Matrix computation: 
//											1) E ¡Á (Inverse C);
//											2) (Inverse C) x (w - ET ¡Á ¦¤xc);
// Revision History		: 
// Date        	Description
// 2025-07-04 	1.0, Initial release.
//----------------------------------------------------------------------------------------

module mat_e_invc (
		input 																	aclk,
		input																		aresetn,
		// Matrix E Data In
		input																		mat_e_en,
		input		[575:0]													mat_e_ai,
		// Inverse Matrix C Data In
		input																		mat_invc_en,
		input		[287:0]													mat_invc_ai,
		// Inverse Matrix C Data In
		input																		mat_xp_state,
		input																		mat_invcxp_en,
		input																		mat_invcxp_last,
		input		[287:0]													mat_invcxp_ai,
		// w - ET ¡Á ¦¤xc Data In: v0,v1,v2
		input																		mat_w_ec_xc_valid,
		input		[95:0]													mat_w_ec_xc_value,
		// Matrix E ¡Á (Inverse C) Data Out
		output																	mat_ec_valid,
		output	[31:0]													mat_ec_00,
		output	[31:0]													mat_ec_01,
		output	[31:0]													mat_ec_02,
		output	[31:0]													mat_ec_10,
		output	[31:0]													mat_ec_11,
		output	[31:0]													mat_ec_12,
		output	[31:0]													mat_ec_20,
		output	[31:0]													mat_ec_21,
		output	[31:0]													mat_ec_22,
		output	[31:0]													mat_ec_30,
		output	[31:0]													mat_ec_31,
		output	[31:0]													mat_ec_32,
		output	[31:0]													mat_ec_40,
		output	[31:0]													mat_ec_41,
		output	[31:0]													mat_ec_42,
		output	[31:0]													mat_ec_50,
		output	[31:0]													mat_ec_51,
		output	[31:0]													mat_ec_52,
		// Matrix ¦¤xp Data Out
		output																	mat_xp_valid,
		output																	mat_xp_last,
		output	[95:0]													mat_xp_data
);


	localparam	DSIZE	= 1;									// Width of FIFO Data
	localparam	ASIZE	= 6;									// Width of RAM Address


	// 1	E and inverse matrix C data allocation
	reg		[95:0]																mat_w_ec_xc_d1,mat_w_ec_xc_d2;

	wire	[31:0]																ma00,ma01,ma02;
	wire	[31:0]																ma10,ma11,ma12;
	wire	[31:0]																ma20,ma21,ma22;
	wire	[31:0]																ma30,ma31,ma32;
	wire	[31:0]																ma40,ma41,ma42;
	wire	[31:0]																ma50,ma51,ma52;
	wire	[31:0]																mb00,mb01,mb02;
	wire	[31:0]																mb10,mb11,mb12;
	wire	[31:0]																mb20,mb21,mb22;

	wire	[63:0]																muli_000,muli_001,muli_002,muli_003,muli_004,muli_005,muli_006,muli_007,muli_008,muli_009;
	wire	[63:0]																muli_010,muli_011,muli_012,muli_013,muli_014,muli_015,muli_016,muli_017,muli_018,muli_019;
	wire	[63:0]																muli_020,muli_021,muli_022,muli_023,muli_024,muli_025,muli_026,muli_027,muli_028,muli_029;
	wire	[63:0]																muli_030,muli_031,muli_032,muli_033,muli_034,muli_035,muli_036,muli_037,muli_038,muli_039;
	wire	[63:0]																muli_040,muli_041,muli_042,muli_043,muli_044,muli_045,muli_046,muli_047,muli_048,muli_049;
	wire	[63:0]																muli_050,muli_051,muli_052,muli_053;

	always @(posedge aclk)
	begin
		mat_w_ec_xc_d1 <= mat_w_ec_xc_value;
	  mat_w_ec_xc_d2 <= mat_w_ec_xc_d1;
	end

		// Matrix E data
	assign	ma00 = mat_e_ai[32*1 -1:32*0];
	assign	ma01 = mat_e_ai[32*2 -1:32*1];
	assign	ma02 = mat_e_ai[32*3 -1:32*2];
	assign	ma10 = mat_e_ai[32*4 -1:32*3];
	assign	ma11 = mat_e_ai[32*5 -1:32*4];
	assign	ma12 = mat_e_ai[32*6 -1:32*5];
	assign	ma20 = mat_e_ai[32*7 -1:32*6];
	assign	ma21 = mat_e_ai[32*8 -1:32*7];
	assign	ma22 = mat_e_ai[32*9 -1:32*8];
	assign	ma30 = mat_e_ai[32*10-1:32*9];
	assign	ma31 = mat_e_ai[32*11-1:32*10];
	assign	ma32 = mat_e_ai[32*12-1:32*11];
	assign	ma40 = mat_e_ai[32*13-1:32*12];
	assign	ma41 = mat_e_ai[32*14-1:32*13];
	assign	ma42 = mat_e_ai[32*15-1:32*14];
	assign	ma50 = mat_e_ai[32*16-1:32*15];
	assign	ma51 = mat_e_ai[32*17-1:32*16];
	assign	ma52 = mat_e_ai[32*18-1:32*17];

		// Inverse matrix C data
	assign	mb00 = mat_invc_ai[32*1-1:32*0];
	assign	mb01 = mat_invc_ai[32*2-1:32*1];
	assign	mb02 = mat_invc_ai[32*3-1:32*2];
	assign	mb10 = mat_invc_ai[32*4-1:32*3];
	assign	mb11 = mat_invc_ai[32*5-1:32*4];
	assign	mb12 = mat_invc_ai[32*6-1:32*5];
	assign	mb20 = mat_invc_ai[32*7-1:32*6];
	assign	mb21 = mat_invc_ai[32*8-1:32*7];
	assign	mb22 = mat_invc_ai[32*9-1:32*8];

		// Matrix data
    /* result(0, 0) = mat63(0, 0) * mat33(0, 0) + mat63(0, 1) * mat33(1, 0) + mat63(0, 2) * mat33(2, 0);
    	 result(0, 1) = mat63(0, 0) * mat33(0, 1) + mat63(0, 1) * mat33(1, 1) + mat63(0, 2) * mat33(2, 1);
    	 result(0, 2) = mat63(0, 0) * mat33(0, 2) + mat63(0, 1) * mat33(1, 2) + mat63(0, 2) * mat33(2, 2); */

    /* result(0) = mat33(0, 0) * vec3(0) + mat33(0, 1) * vec3(1) + mat33(0, 2) * vec3(2);
    	 result(1) = mat33(1, 0) * vec3(0) + mat33(1, 1) * vec3(1) + mat33(1, 2) * vec3(2);
    	 result(2) = mat33(2, 0) * vec3(0) + mat33(2, 1) * vec3(1) + mat33(2, 2) * vec3(2); */
	assign	muli_000 = mat_invcxp_en ? {mat_w_ec_xc_d2[32*1-1:32*0],mat_invcxp_ai[32*1-1:32*0]} : {mb00,ma00};
	assign	muli_001 = mat_invcxp_en ? {mat_w_ec_xc_d2[32*2-1:32*1],mat_invcxp_ai[32*2-1:32*1]} : {mb10,ma01};
	assign	muli_002 = mat_invcxp_en ? {mat_w_ec_xc_d2[32*3-1:32*2],mat_invcxp_ai[32*3-1:32*2]} : {mb20,ma02};
	assign	muli_003 = mat_invcxp_en ? {mat_w_ec_xc_d2[32*1-1:32*0],mat_invcxp_ai[32*4-1:32*3]} : {mb01,ma00};
	assign	muli_004 = mat_invcxp_en ? {mat_w_ec_xc_d2[32*2-1:32*1],mat_invcxp_ai[32*5-1:32*4]} : {mb11,ma01};
	assign	muli_005 = mat_invcxp_en ? {mat_w_ec_xc_d2[32*3-1:32*2],mat_invcxp_ai[32*6-1:32*5]} : {mb21,ma02};
	assign	muli_006 = mat_invcxp_en ? {mat_w_ec_xc_d2[32*1-1:32*0],mat_invcxp_ai[32*7-1:32*6]} : {mb02,ma00};
	assign	muli_007 = mat_invcxp_en ? {mat_w_ec_xc_d2[32*2-1:32*1],mat_invcxp_ai[32*8-1:32*7]} : {mb12,ma01};
	assign	muli_008 = mat_invcxp_en ? {mat_w_ec_xc_d2[32*3-1:32*2],mat_invcxp_ai[32*9-1:32*8]} : {mb22,ma02};

    /* result(1, 0) = mat63(1, 0) * mat33(0, 0) + mat63(1, 1) * mat33(1, 0) + mat63(1, 2) * mat33(2, 0);
    	 result(1, 1) = mat63(1, 0) * mat33(0, 1) + mat63(1, 1) * mat33(1, 1) + mat63(1, 2) * mat33(2, 1);
    	 result(1, 2) = mat63(1, 0) * mat33(0, 2) + mat63(1, 1) * mat33(1, 2) + mat63(1, 2) * mat33(2, 2); */
	assign	muli_009 = {mb00,ma10};
	assign	muli_010 = {mb10,ma11};
	assign	muli_011 = {mb20,ma12};
	assign	muli_012 = {mb01,ma10};
	assign	muli_013 = {mb11,ma11};
	assign	muli_014 = {mb21,ma12};
	assign	muli_015 = {mb02,ma10};
	assign	muli_016 = {mb12,ma11};
	assign	muli_017 = {mb22,ma12};

    /* result(2, 0) = mat63(2, 0) * mat33(0, 0) + mat63(2, 1) * mat33(1, 0) + mat63(2, 2) * mat33(2, 0);
    	 result(2, 1) = mat63(2, 0) * mat33(0, 1) + mat63(2, 1) * mat33(1, 1) + mat63(2, 2) * mat33(2, 1);
    	 result(2, 2) = mat63(2, 0) * mat33(0, 2) + mat63(2, 1) * mat33(1, 2) + mat63(2, 2) * mat33(2, 2); */
	assign	muli_018 = {mb00,ma20};
	assign	muli_019 = {mb10,ma21};
	assign	muli_020 = {mb20,ma22};
	assign	muli_021 = {mb01,ma20};
	assign	muli_022 = {mb11,ma21};
	assign	muli_023 = {mb21,ma22};
	assign	muli_024 = {mb02,ma20};
	assign	muli_025 = {mb12,ma21};
	assign	muli_026 = {mb22,ma22};

    /* result(3, 0) = mat63(3, 0) * mat33(0, 0) + mat63(3, 1) * mat33(1, 0) + mat63(3, 2) * mat33(2, 0);
    	 result(3, 1) = mat63(3, 0) * mat33(0, 1) + mat63(3, 1) * mat33(1, 1) + mat63(3, 2) * mat33(2, 1);
    	 result(3, 2) = mat63(3, 0) * mat33(0, 2) + mat63(3, 1) * mat33(1, 2) + mat63(3, 2) * mat33(2, 2); */
	assign	muli_027 = {mb00,ma30};
	assign	muli_028 = {mb10,ma31};
	assign	muli_029 = {mb20,ma32};
	assign	muli_030 = {mb01,ma30};
	assign	muli_031 = {mb11,ma31};
	assign	muli_032 = {mb21,ma32};
	assign	muli_033 = {mb02,ma30};
	assign	muli_034 = {mb12,ma31};
	assign	muli_035 = {mb22,ma32};

    /* result(4, 0) = mat63(4, 0) * mat33(0, 0) + mat63(4, 1) * mat33(1, 0) + mat63(4, 2) * mat33(2, 0);
    	 result(4, 1) = mat63(4, 0) * mat33(0, 1) + mat63(4, 1) * mat33(1, 1) + mat63(4, 2) * mat33(2, 1);
    	 result(4, 2) = mat63(4, 0) * mat33(0, 2) + mat63(4, 1) * mat33(1, 2) + mat63(4, 2) * mat33(2, 2); */
	assign	muli_036 = {mb00,ma40};
	assign	muli_037 = {mb10,ma41};
	assign	muli_038 = {mb20,ma42};
	assign	muli_039 = {mb01,ma40};
	assign	muli_040 = {mb11,ma41};
	assign	muli_041 = {mb21,ma42};
	assign	muli_042 = {mb02,ma40};
	assign	muli_043 = {mb12,ma41};
	assign	muli_044 = {mb22,ma42};

    /* result(5, 0) = mat63(5, 0) * mat33(0, 0) + mat63(5, 1) * mat33(1, 0) + mat63(5, 2) * mat33(2, 0);
    	 result(5, 1) = mat63(5, 0) * mat33(0, 1) + mat63(5, 1) * mat33(1, 1) + mat63(5, 2) * mat33(2, 1);
    	 result(5, 2) = mat63(5, 0) * mat33(0, 2) + mat63(5, 1) * mat33(1, 2) + mat63(5, 2) * mat33(2, 2); */
	assign	muli_045 = {mb00,ma50};
	assign	muli_046 = {mb10,ma51};
	assign	muli_047 = {mb20,ma52};
	assign	muli_048 = {mb01,ma50};
	assign	muli_049 = {mb11,ma51};
	assign	muli_050 = {mb21,ma52};
	assign	muli_051 = {mb02,ma50};
	assign	muli_052 = {mb12,ma51};
	assign	muli_053 = {mb22,ma52};


	// 2	E ¡Á (Inverse C) and E matrix multiplication
	wire	[53:0]																mul_ce;
	wire	[53:0]																mul_oe;
	wire	[31:0]																mulo_000,mulo_001,mulo_002,mulo_003,mulo_004,mulo_005,mulo_006,mulo_007,mulo_008,mulo_009;
	wire	[31:0]																mulo_010,mulo_011,mulo_012,mulo_013,mulo_014,mulo_015,mulo_016,mulo_017,mulo_018,mulo_019;
	wire	[31:0]																mulo_020,mulo_021,mulo_022,mulo_023,mulo_024,mulo_025,mulo_026,mulo_027,mulo_028,mulo_029;
	wire	[31:0]																mulo_030,mulo_031,mulo_032,mulo_033,mulo_034,mulo_035,mulo_036,mulo_037,mulo_038,mulo_039;
	wire	[31:0]																mulo_040,mulo_041,mulo_042,mulo_043,mulo_044,mulo_045,mulo_046,mulo_047,mulo_048,mulo_049;
	wire	[31:0]																mulo_050,mulo_051,mulo_052,mulo_053;

	assign	mul_ce = mat_e_en ? {54{1'b1}} : mat_invcxp_en ? {45'd0,{9{1'b1}}} : 54'd0;

	mul_parallel54_lat8 mat_mul (
	  .aclk											(aclk),      									// 	input 			 														aclk,
	  .aresetn									(aresetn),     								// 	input 				 													aresetn,
		// Multiplication Data In: floating-point type
		.mul_ce										(mul_ce),											//	input		[53:0]													mul_ce,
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
		// Multiplication Data Out: floating-point type
		.mul_oe										(mul_oe),											//	output	[53:0]													mul_oe,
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
		.mulo_053									(mulo_053)										//	output	[31:0]													mulo_053
	);


	// 3	Accumulate multiplication values step by step
	wire	[17:0]																s1_add_ce;
	wire	[63:0]																s1_addi_000,s1_addi_001,s1_addi_002,s1_addi_003,s1_addi_004,s1_addi_005,s1_addi_006,s1_addi_007,s1_addi_008,s1_addi_009;
	wire	[63:0]																s1_addi_010,s1_addi_011,s1_addi_012,s1_addi_013,s1_addi_014,s1_addi_015,s1_addi_016,s1_addi_017;
	wire	[17:0]																s1_add_oe;
	wire	[31:0]																s1_addo_000,s1_addo_001,s1_addo_002,s1_addo_003,s1_addo_004,s1_addo_005,s1_addo_006,s1_addo_007,s1_addo_008,s1_addo_009;
	wire	[31:0]																s1_addo_010,s1_addo_011,s1_addo_012,s1_addo_013,s1_addo_014,s1_addo_015,s1_addo_016,s1_addo_017;

		// Step 1 accumulation
	assign	s1_add_ce = !mat_xp_state & mul_oe[0] ? {18{1'b1}} : mat_xp_state & mul_oe[0] ? {15'd0,{3{1'b1}}} : 18'd0;

	assign	s1_addi_000 = {mulo_001,mulo_000};
	assign	s1_addi_001 = {mulo_004,mulo_003};
	assign	s1_addi_002 = {mulo_007,mulo_006};
	assign	s1_addi_003 = {mulo_010,mulo_009};
	assign	s1_addi_004 = {mulo_013,mulo_012};
	assign	s1_addi_005 = {mulo_016,mulo_015};
	assign	s1_addi_006 = {mulo_019,mulo_018};
	assign	s1_addi_007 = {mulo_022,mulo_021};
	assign	s1_addi_008 = {mulo_025,mulo_024};
	assign	s1_addi_009 = {mulo_028,mulo_027};
	assign	s1_addi_010 = {mulo_031,mulo_030};
	assign	s1_addi_011 = {mulo_034,mulo_033};
	assign	s1_addi_012 = {mulo_037,mulo_036};
	assign	s1_addi_013 = {mulo_040,mulo_039};
	assign	s1_addi_014 = {mulo_043,mulo_042};
	assign	s1_addi_015 = {mulo_046,mulo_045};
	assign	s1_addi_016 = {mulo_049,mulo_048};
	assign	s1_addi_017 = {mulo_052,mulo_051};

	add_parallel18_lat11 mat_add0 (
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
		.addo_017									(s1_addo_017)									//	output	[31:0]													addo_017
	);

		// Step 1 memory
	wire	[5:0]																	s1_wr_en;
	wire	[95:0]																s1_wdata_00,s1_wdata_01,s1_wdata_02,s1_wdata_03,s1_wdata_04,s1_wdata_05;
	wire	[5:0]																	s1_rd_en;
	wire	[95:0]																s1_rdata_00,s1_rdata_01,s1_rdata_02,s1_rdata_03,s1_rdata_04,s1_rdata_05;

	assign	s1_wr_en = !mat_xp_state & mul_oe[0] ? {6{1'b1}} : mat_xp_state & mul_oe[0] ? {5'd0,{1{1'b1}}} : 6'd0;

	assign	s1_wdata_00 = {mulo_008,mulo_005,mulo_002};
	assign	s1_wdata_01 = {mulo_017,mulo_014,mulo_011};
	assign	s1_wdata_02 = {mulo_026,mulo_023,mulo_020};
	assign	s1_wdata_03 = {mulo_035,mulo_032,mulo_029};
	assign	s1_wdata_04 = {mulo_044,mulo_041,mulo_038};
	assign	s1_wdata_05 = {mulo_053,mulo_050,mulo_047};

	assign	s1_rd_en = !mat_xp_state & s1_add_oe[0] ? {6{1'b1}} : mat_xp_state & s1_add_oe[0] ? {5'd0,{1{1'b1}}} : 6'd0;

	fifo_parallel6_bit96 fifo0 (
	  .aclk											(aclk),      									// 	input 			 														aclk,
	  .aresetn									(aresetn),     								// 	input 				 													aresetn,
		// FIFO Data In: floating-point type
		.wr_en										(s1_wr_en),										//	input		[5:0]														wr_en,
		.wdata_00									(s1_wdata_00),								//	input		[95:0]													wdata_00,
		.wdata_01									(s1_wdata_01),								//	input		[95:0]													wdata_01,
		.wdata_02									(s1_wdata_02),								//	input		[95:0]													wdata_02,
		.wdata_03									(s1_wdata_03),								//	input		[95:0]													wdata_03,
		.wdata_04									(s1_wdata_04),								//	input		[95:0]													wdata_04,
		.wdata_05									(s1_wdata_05),								//	input		[95:0]													wdata_05,
		// FIFO Data Out: floating-point type
		.rd_en										(s1_rd_en),										//	input		[5:0]														rd_en,
		.rdata_00									(s1_rdata_00),								//	output	[95:0]													rdata_00,
		.rdata_01									(s1_rdata_01),								//	output	[95:0]													rdata_01,
		.rdata_02									(s1_rdata_02),								//	output	[95:0]													rdata_02,
		.rdata_03									(s1_rdata_03),								//	output	[95:0]													rdata_03,
		.rdata_04									(s1_rdata_04),								//	output	[95:0]													rdata_04,
		.rdata_05									(s1_rdata_05) 								//	output	[95:0]													rdata_05
	);

		// Step 2 accumulation
	wire	[17:0]																s2_add_ce;
	wire	[63:0]																s2_addi_000,s2_addi_001,s2_addi_002,s2_addi_003,s2_addi_004,s2_addi_005,s2_addi_006,s2_addi_007,s2_addi_008,s2_addi_009;
	wire	[63:0]																s2_addi_010,s2_addi_011,s2_addi_012,s2_addi_013,s2_addi_014,s2_addi_015,s2_addi_016,s2_addi_017;
	wire	[17:0]																s2_add_oe;
	wire	[31:0]																s2_addo_000,s2_addo_001,s2_addo_002,s2_addo_003,s2_addo_004,s2_addo_005,s2_addo_006,s2_addo_007,s2_addo_008,s2_addo_009;
	wire	[31:0]																s2_addo_010,s2_addo_011,s2_addo_012,s2_addo_013,s2_addo_014,s2_addo_015,s2_addo_016,s2_addo_017;

	assign	s2_add_ce = !mat_xp_state & s1_add_oe[0] ? {18{1'b1}} : mat_xp_state & s1_add_oe[0] ? {15'd0,{3{1'b1}}} : 18'd0;

	assign	s2_addi_000 = {s1_rdata_00[32*1-1:32*0],s1_addo_000};
	assign	s2_addi_001 = {s1_rdata_00[32*2-1:32*1],s1_addo_001};
	assign	s2_addi_002 = {s1_rdata_00[32*3-1:32*2],s1_addo_002};
	assign	s2_addi_003 = {s1_rdata_01[32*1-1:32*0],s1_addo_003};
	assign	s2_addi_004 = {s1_rdata_01[32*2-1:32*1],s1_addo_004};
	assign	s2_addi_005 = {s1_rdata_01[32*3-1:32*2],s1_addo_005};
	assign	s2_addi_006 = {s1_rdata_02[32*1-1:32*0],s1_addo_006};
	assign	s2_addi_007 = {s1_rdata_02[32*2-1:32*1],s1_addo_007};
	assign	s2_addi_008 = {s1_rdata_02[32*3-1:32*2],s1_addo_008};
	assign	s2_addi_009 = {s1_rdata_03[32*1-1:32*0],s1_addo_009};
	assign	s2_addi_010 = {s1_rdata_03[32*2-1:32*1],s1_addo_010};
	assign	s2_addi_011 = {s1_rdata_03[32*3-1:32*2],s1_addo_011};
	assign	s2_addi_012 = {s1_rdata_04[32*1-1:32*0],s1_addo_012};
	assign	s2_addi_013 = {s1_rdata_04[32*2-1:32*1],s1_addo_013};
	assign	s2_addi_014 = {s1_rdata_04[32*3-1:32*2],s1_addo_014};
	assign	s2_addi_015 = {s1_rdata_05[32*1-1:32*0],s1_addo_015};
	assign	s2_addi_016 = {s1_rdata_05[32*2-1:32*1],s1_addo_016};
	assign	s2_addi_017 = {s1_rdata_05[32*3-1:32*2],s1_addo_017};

	add_parallel18_lat11 mat_add1 (
	  .aclk											(aclk),      									// 	input 			 														aclk,
	  .aresetn									(aresetn),     								// 	input 				 													aresetn,
		// Accuaddation Data In: floating-point type
		.add_ce										(s2_add_ce),									//	input		[17:0]													add_ce,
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
		// Accuaddation Data Out: floating-point type
		.add_oe										(s2_add_oe),									//	output	[17:0]													add_oe,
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
		.addo_017									(s2_addo_017) 								//	output	[31:0]													addo_017
	);


	// 4	Result output
	wire																				dp_we;
	wire	[0:0]																	dp_wdata;
	wire																				dp_full;
	wire																				dp_re;
	wire	[0:0]																	dp_rdata;
	wire																				dp_empty;

	assign	dp_we = mat_invcxp_en & !dp_full;
	assign	dp_wdata = mat_invcxp_last;
	assign	dp_re = mat_xp_state & s2_add_oe[0] & !dp_empty;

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

	assign	mat_ec_valid = !mat_xp_state & s2_add_oe[0];
	assign	mat_ec_00 = s2_addo_000;
	assign	mat_ec_01 = s2_addo_001;
	assign	mat_ec_02 = s2_addo_002;
	assign	mat_ec_10 = s2_addo_003;
	assign	mat_ec_11 = s2_addo_004;
	assign	mat_ec_12 = s2_addo_005;
	assign	mat_ec_20 = s2_addo_006;
	assign	mat_ec_21 = s2_addo_007;
	assign	mat_ec_22 = s2_addo_008;
	assign	mat_ec_30 = s2_addo_009;
	assign	mat_ec_31 = s2_addo_010;
	assign	mat_ec_32 = s2_addo_011;
	assign	mat_ec_40 = s2_addo_012;
	assign	mat_ec_41 = s2_addo_013;
	assign	mat_ec_42 = s2_addo_014;
	assign	mat_ec_50 = s2_addo_015;
	assign	mat_ec_51 = s2_addo_016;
	assign	mat_ec_52 = s2_addo_017;

	assign	mat_xp_valid = mat_xp_state & s2_add_oe[0];
	assign	mat_xp_last	 = dp_re & dp_rdata;
	assign	mat_xp_data  = {s2_addo_002,s2_addo_001,s2_addo_000};

endmodule
