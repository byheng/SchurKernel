//----------------------------------------------------------------------------------------
// File Name		      : ba_core.v
// Author		        	: Yihua Luo
// Description		    : Bundle Adjustment(BA) Core.
// Revision History		: 
// Date        	Description
// 2025-07-15 	1.0, Initial release.
//----------------------------------------------------------------------------------------

module ba_core (
		input 																	aclk,
		input																		aresetn,
		// BA Parameters
		input		[3:0]														POSE_NUM,
		input		[10:0]													LANDMARK_NUM,
		input		[5:0]														mat_dim,										// n-2
		input		[5:0]														mat_dim_m,									// n-1
		input		[5:0]														mat_dim_n,									// n
		// BA Control
		input																		ba_set,
		output																	mat_dec_done,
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
		// Delta xc Data AXI Push
		output																	mat_xc_valid,
		output																	mat_xc_last,
		output	[31:0]													mat_xc_data,
		// Delta xp Data AXI Push
		output																	mat_xp_valid,
		output																	mat_xp_last,
		output	[95:0]													mat_xp_data
);


	//*****************************************************************************
	// Internal Register and Wire Declarations
	//*****************************************************************************
	// Matrix C Push: Parallel 2-Channel Computation
	wire	[1:0]																	mat_c_ready;
	wire	[1:0]																	mat_c_en;
	wire	[287:0]																mat_c_ai;
	// Matrix E Push
	wire																				mat_e_en;
	wire	[575:0]																mat_e_ai;
	// Matrix E Data Program Instruction
	wire																				mat_e_state0;
	wire																				mat_e_state1;
	wire																				mat_e_state2;
	wire																				mat_e_ins_en;
	wire	[1:0]																	mat_e_ins;
	// Matrix E Transposition Push
	wire																				mat_et_en;
	wire	[575:0]																mat_et_ai;
	// Matrix E Transposition Push
	wire																				mat_etxc_en;
	wire	[575:0]																mat_etxc_ai;
	// Inverse Matrix C Push
	wire																				mat_invc_en;
	wire	[287:0]																mat_invc_ai;
	// Inverse Matrix C Push
	wire																				mat_xp_state;
	wire																				mat_invcxp_en;
	wire																				mat_invcxp_last;
	wire	[287:0]																mat_invcxp_ai;
	// Matrix B Push
	wire																				mat_b_en;
	wire	[191:0]																mat_b_ai;
	// Vector v Push
	wire																				vec_v_en;
	wire	[31:0]																vec_v_ai;
	// Vector w Push
	wire																				vec_w_en;
	wire	[95:0]																vec_w_ai;
	// Vector w Push
	wire																				vec_wxc_valid;
	wire																				vec_wxc_en;
	wire	[95:0]																vec_wxc_ai;
	// Vector xc Push
	wire																				vec_xc_en;
	wire	[191:0]																vec_xc_ai;
	// Inverse Matrix Data Input: m00,m01,m02,m10,...,m22
	wire																				res_invc_valid;
	wire																				res_invc_last;
	wire	[31:0]																res_invc_value0;
	// Delta xc Data Input: n,n-1,n-2,...,0
	wire																				xc_valid;
	wire																				xc_last;
	wire	[5:0]																	xc_addr;
	wire	[31:0]																xc_data;
	// w - ET × Δxc Data In: v0,v1,v2
	wire																				mat_w_ec_xc_valid;
	wire	[95:0]																mat_w_ec_xc_value;
	// Matrix E × (Inverse C) Data Out
	wire																				mat_ec_valid;
	wire	[31:0]																mat_ec_00;
	wire	[31:0]																mat_ec_01;
	wire	[31:0]																mat_ec_02;
	wire	[31:0]																mat_ec_10;
	wire	[31:0]																mat_ec_11;
	wire	[31:0]																mat_ec_12;
	wire	[31:0]																mat_ec_20;
	wire	[31:0]																mat_ec_21;
	wire	[31:0]																mat_ec_22;
	wire	[31:0]																mat_ec_30;
	wire	[31:0]																mat_ec_31;
	wire	[31:0]																mat_ec_32;
	wire	[31:0]																mat_ec_40;
	wire	[31:0]																mat_ec_41;
	wire	[31:0]																mat_ec_42;
	wire	[31:0]																mat_ec_50;
	wire	[31:0]																mat_ec_51;
	wire	[31:0]																mat_ec_52;
	// E × (Inverse C) x ET Data Out: mx0,mx1,mx2,mx3,mx4,mx5
	wire																				mat_ec_et_valid;
	wire																				mat_ec_et_last;
	wire	[191:0]																mat_ec_et_value;
	// B - E × (Inverse C) x ET Data Out: mx0,mx1,mx2,mx3,mx4,mx5
	wire																				mat_b_ec_et_valid;
	wire																				mat_b_ec_et_last;
	wire	[191:0]																mat_b_ec_et_value;
	// E × (Inverse C) x w Data Out: m0,m1,m2,m3,m4,m5
	wire																				mat_ec_w_valid;
	wire																				mat_ec_w_last;
	wire	[31:0]																mat_ec_w_value;
	// v - E × (Inverse C) x w Data Out: mx0,mx1,mx2,mx3,mx4,mx5
	wire																				mat_v_ec_w_valid;
	wire																				mat_v_ec_w_last;
	wire	[31:0]																mat_v_ec_w_value;
	// ET × Δxc Data Out: v0,v1,v2
	wire																				mat_ec_xc_valid;
	wire	[95:0]																mat_ec_xc_value;




	//*****************************************************************************
	// Source Data Memory and Push
	//*****************************************************************************

	ba_src_data src_data (
		.aclk											(aclk),												//	input 																	aclk,
		.aresetn									(aresetn),										//	input																		aresetn,
		// BA Parameters
		.POSE_NUM									(POSE_NUM),										//	input		[3:0]														POSE_NUM,
		.LANDMARK_NUM							(LANDMARK_NUM),								//	input		[10:0]													LANDMARK_NUM,
		// BA Control
		.ba_set										(ba_set),											//	input																		ba_set,
		// Matrix and Vector Source Data Input
		.mat_c_rvalid							(mat_c_rvalid),								//	input 																	mat_c_rvalid,
		.mat_c_rdata							(mat_c_rdata),								//	input		[287:0]													mat_c_rdata,
		.mat_e_rvalid							(mat_e_rvalid),								//	input		[9:0]														mat_e_rvalid,
		.mat_e_rlast							(mat_e_rlast),								//	input 																	mat_e_rlast,
		.mat_e_reol								(mat_e_reol),									//	input																		mat_e_reol,
		.mat_e_rdata							(mat_e_rdata),								//	input		[575:0]													mat_e_rdata,
		.mat_b_rvalid							(mat_b_rvalid),								//	input 																	mat_b_rvalid,
		.mat_b_rdata							(mat_b_rdata),								//	input		[127:0]													mat_b_rdata,
		.vec_v_rvalid							(vec_v_rvalid),								//	input 																	vec_v_rvalid,
		.vec_v_rdata							(vec_v_rdata),								//	input		[127:0]													vec_v_rdata,
		.vec_w_rvalid							(vec_w_rvalid),								//	input 																	vec_w_rvalid,
		.vec_w_rdata							(vec_w_rdata),								//	input		[127:0]													vec_w_rdata,
		// Matrix C Push: Parallel 2-Channel Computation
		.mat_c_ready							(mat_c_ready),								//	input		[1:0]														mat_c_ready,
		.mat_c_en									(mat_c_en),										//	output	[1:0]														mat_c_en,
		.mat_c_ai									(mat_c_ai),										//	output	[287:0]													mat_c_ai,
		// Matrix E Push
		.mat_e_en									(mat_e_en),										//	output																	mat_e_en,
		.mat_e_ai									(mat_e_ai),										//	output	reg	[575:0]											mat_e_ai,
		// Matrix E Data Program Instruction
		.mat_e_state0							(mat_e_state0),								//	output																	mat_e_state0,
		.mat_e_state1							(mat_e_state1),								//	output																	mat_e_state1,
		.mat_e_state2							(mat_e_state2),								//	output																	mat_e_state2,
		.mat_e_ins_en							(mat_e_ins_en),								//	output																	mat_e_ins_en,
		.mat_e_ins								(mat_e_ins),									//	output	[1:0]														mat_e_ins,
		// Matrix E Transposition Push
		.mat_et_en								(mat_et_en),									//	output																	mat_et_en,
		.mat_et_ai								(mat_et_ai),									//	output	[575:0]													mat_et_ai,
		// Matrix E Transposition Push
		.mat_etxc_en							(mat_etxc_en),								//	output																	mat_etxc_en,
		.mat_etxc_ai							(mat_etxc_ai),								//	output	[575:0]													mat_etxc_ai,
		// Inverse Matrix C Push
		.mat_invc_en							(mat_invc_en),								//	output																	mat_invc_en,
		.mat_invc_ai							(mat_invc_ai),								//	output	[287:0]													mat_invc_ai,
		// Inverse Matrix C Push
		.mat_xp_valid							(mat_xp_valid),								//	input																		mat_xp_valid,
		.mat_xp_state							(mat_xp_state),								//	output	reg															mat_xp_state,
		.mat_xp_last							(mat_xp_last),								//	input																		mat_xp_last,
		.mat_invcxp_en						(mat_invcxp_en),							//	output																	mat_invcxp_en,
		.mat_invcxp_last					(mat_invcxp_last),						//	output	reg															mat_invcxp_last,
		.mat_invcxp_ai						(mat_invcxp_ai),							//	output	[287:0]													mat_invcxp_ai,
		// Matrix B Push
		.mat_b_en									(mat_b_en),										//	input																		mat_b_en,
		.mat_b_ai									(mat_b_ai),										//	output	[191:0]													mat_b_ai,
		// Vector v Push
		.vec_v_en									(vec_v_en),										//	input																		vec_v_en,
		.vec_v_ai									(vec_v_ai),										//	output	[31:0]													vec_v_ai,
		// Vector w Push
		.vec_w_en									(vec_w_en),										//	output																	vec_w_en,
		.vec_w_ai									(vec_w_ai),										//	output	[95:0]													vec_w_ai,
		// Vector w Push
		.vec_wxc_valid						(vec_wxc_valid),							//	input																		vec_wxc_valid,
		.vec_wxc_en								(vec_wxc_en),									//	output																	vec_wxc_en,
		.vec_wxc_ai								(vec_wxc_ai),									//	output	[95:0]													vec_wxc_ai,
		// Vector xc Push
		.vec_xc_en								(vec_xc_en),									//	output																	vec_xc_en,
		.vec_xc_ai								(vec_xc_ai),									//	output	reg	[191:0]											vec_xc_ai,
		// Inverse Matrix Data Input: m00,m01,m02,m10,...,m22
		.res_invc_valid						(res_invc_valid),							//	input																		res_invc_valid,
		.res_invc_last						(res_invc_last),							//	input																		res_invc_last,
		.res_invc_value0					(res_invc_value0),						//	input		[31:0]													res_invc_value0,
		// Delta xc Data Input: n,n-1,n-2,...,0
		.xc_valid									(xc_valid),										//	input																		xc_valid,
		.xc_last									(xc_last),										//	input																		xc_last,
		.xc_addr									(xc_addr),										//	input		[5:0]														xc_addr,
		.xc_data									(xc_data),										//	input		[31:0]													xc_data,
		// Delta xc Data AXI Push
		.mat_xc_valid							(mat_xc_valid),								//	output																	mat_xc_valid,
		.mat_xc_last							(mat_xc_last),								//	output																	mat_xc_last,
		.mat_xc_data							(mat_xc_data) 								//	output	reg	[31:0]											mat_xc_data
	);


	//*****************************************************************************
	// Matrix Inversion Computation
	//*****************************************************************************

	inverse_3x3_parallel2 inv_calc (
		.aclk											(aclk),												//	input 																	aclk,
		.aresetn									(aresetn),										//	input																		aresetn,
		// Matrix Data In: floating-point type
		.mat_set									(ba_set),											//	input																		mat_set,
		.mat_ready								(mat_c_ready),								//	output	[1:0]														mat_ready,
		.mat_en										(mat_c_en),										//	input		[1:0]														mat_en,
		.mat_ai										(mat_c_ai),										//	input		[32*9-1:0]											mat_ai,
		// Matrix Data Out: floating-point type, m00,m01,m02,m10,...,m22
		.res_valid								(res_invc_valid),							//	output																	res_valid,
		.res_last									(res_invc_last),							//	output																	res_last,
		.res_value0								(res_invc_value0) 						//	output	[31:0]													res_value0
	);


	//*****************************************************************************
	// E × (Inverse C) Matrix Computing Resource
	//*****************************************************************************

	mat_e_invc e_invc (
		.aclk											(aclk),												//	input 																	aclk,
		.aresetn									(aresetn),										//	input																		aresetn,
		// Matrix E Data In
		.mat_e_en									(mat_e_en),										//	input																		mat_e_en,
		.mat_e_ai									(mat_e_ai),										//	input		[575:0]													mat_e_ai,
		// Inverse Matrix C Data In
		.mat_invc_en							(mat_invc_en),								//	input																		mat_invc_en,
		.mat_invc_ai							(mat_invc_ai),								//	input		[287:0]													mat_invc_ai,
		// Inverse Matrix C Data In
		.mat_xp_state							(mat_xp_state),								//	input																		mat_xp_state,
		.mat_invcxp_en						(mat_invcxp_en),							//	input																		mat_invcxp_en,
		.mat_invcxp_last					(mat_invcxp_last),						//	input																		mat_invcxp_last,
		.mat_invcxp_ai						(mat_invcxp_ai),							//	input		[287:0]													mat_invcxp_ai,
		// w - ET × Δxc Data In: v0,v1,v2
		.mat_w_ec_xc_valid				(mat_w_ec_xc_valid),					//	input																		mat_w_ec_xc_valid,
		.mat_w_ec_xc_value				(mat_w_ec_xc_value),					//	input		[95:0]													mat_w_ec_xc_value,
		// Matrix E × (Inverse C) Data Out
		.mat_ec_valid							(mat_ec_valid),								//	output																	mat_ec_valid,
		.mat_ec_00								(mat_ec_00),									//	output	[31:0]													mat_ec_00,
		.mat_ec_01								(mat_ec_01),									//	output	[31:0]													mat_ec_01,
		.mat_ec_02								(mat_ec_02),									//	output	[31:0]													mat_ec_02,
		.mat_ec_10								(mat_ec_10),									//	output	[31:0]													mat_ec_10,
		.mat_ec_11								(mat_ec_11),									//	output	[31:0]													mat_ec_11,
		.mat_ec_12								(mat_ec_12),									//	output	[31:0]													mat_ec_12,
		.mat_ec_20								(mat_ec_20),									//	output	[31:0]													mat_ec_20,
		.mat_ec_21								(mat_ec_21),									//	output	[31:0]													mat_ec_21,
		.mat_ec_22								(mat_ec_22),									//	output	[31:0]													mat_ec_22,
		.mat_ec_30								(mat_ec_30),									//	output	[31:0]													mat_ec_30,
		.mat_ec_31								(mat_ec_31),									//	output	[31:0]													mat_ec_31,
		.mat_ec_32								(mat_ec_32),									//	output	[31:0]													mat_ec_32,
		.mat_ec_40								(mat_ec_40),									//	output	[31:0]													mat_ec_40,
		.mat_ec_41								(mat_ec_41),									//	output	[31:0]													mat_ec_41,
		.mat_ec_42								(mat_ec_42),									//	output	[31:0]													mat_ec_42,
		.mat_ec_50								(mat_ec_50),									//	output	[31:0]													mat_ec_50,
		.mat_ec_51								(mat_ec_51),									//	output	[31:0]													mat_ec_51,
		.mat_ec_52								(mat_ec_52),									//	output	[31:0]													mat_ec_52,
		// Matrix Δxp Data Out
		.mat_xp_valid							(mat_xp_valid),								//	output																	mat_xp_valid,
		.mat_xp_last							(mat_xp_last),								//	output																	mat_xp_last,
		.mat_xp_data							(mat_xp_data) 								//	output	[95:0]													mat_xp_data
	);


	//*****************************************************************************
	// E × (Inverse C) x ET Matrix Computing Resource
	//*****************************************************************************

	mat_e_invc_et e_invc_et (
		.aclk											(aclk),												//	input 																	aclk,
		.aresetn									(aresetn),										//	input																		aresetn,
		// Matrix E Data Program Instruction
		.mat_e_state0							(mat_e_state0),								//	input																		mat_e_state0,
		.mat_e_state1							(mat_e_state1),								//	input																		mat_e_state1,
		.mat_e_state2							(mat_e_state2),								//	input																		mat_e_state2,
		.mat_e_ins_en							(mat_e_ins_en),								//	input																		mat_e_ins_en,
		.mat_e_ins								(mat_e_ins),									//	input		[1:0]														mat_e_ins,
		// Matrix E × (Inverse C) Data In
		.mat_ec_valid							(mat_ec_valid),								//	input																		mat_ec_valid,
		.mat_ec_00								(mat_ec_00),									//	input		[31:0]													mat_ec_00,
		.mat_ec_01								(mat_ec_01),									//	input		[31:0]													mat_ec_01,
		.mat_ec_02								(mat_ec_02),									//	input		[31:0]													mat_ec_02,
		.mat_ec_10								(mat_ec_10),									//	input		[31:0]													mat_ec_10,
		.mat_ec_11								(mat_ec_11),									//	input		[31:0]													mat_ec_11,
		.mat_ec_12								(mat_ec_12),									//	input		[31:0]													mat_ec_12,
		.mat_ec_20								(mat_ec_20),									//	input		[31:0]													mat_ec_20,
		.mat_ec_21								(mat_ec_21),									//	input		[31:0]													mat_ec_21,
		.mat_ec_22								(mat_ec_22),									//	input		[31:0]													mat_ec_22,
		.mat_ec_30								(mat_ec_30),									//	input		[31:0]													mat_ec_30,
		.mat_ec_31								(mat_ec_31),									//	input		[31:0]													mat_ec_31,
		.mat_ec_32								(mat_ec_32),									//	input		[31:0]													mat_ec_32,
		.mat_ec_40								(mat_ec_40),									//	input		[31:0]													mat_ec_40,
		.mat_ec_41								(mat_ec_41),									//	input		[31:0]													mat_ec_41,
		.mat_ec_42								(mat_ec_42),									//	input		[31:0]													mat_ec_42,
		.mat_ec_50								(mat_ec_50),									//	input		[31:0]													mat_ec_50,
		.mat_ec_51								(mat_ec_51),									//	input		[31:0]													mat_ec_51,
		.mat_ec_52								(mat_ec_52),									//	input		[31:0]													mat_ec_52,
		// Matrix E Transposition Data In
		.mat_et_en								(mat_et_en),									//	input																		mat_et_en,
		.mat_et_ai								(mat_et_ai),									//	input		[575:0]													mat_et_ai,
		// Matrix E Transposition Data In
		.mat_etxc_en							(mat_etxc_en),								//	input																		mat_etxc_en,
		.mat_etxc_ai							(mat_etxc_ai),								//	input		[575:0]													mat_etxc_ai,
		// Vector w Data In
		.vec_w_en									(vec_w_en),										//	input																		vec_w_en,
		.vec_w_ai									(vec_w_ai),										//	input		[95:0]													vec_w_ai,
		// Vector xc Data In
		.vec_xc_en								(vec_xc_en),									//	input																		vec_xc_en,
		.vec_xc_ai								(vec_xc_ai),									//	input		[191:0]													vec_xc_ai,
		// E × (Inverse C) x ET Data Out: mx0,mx1,mx2,mx3,mx4,mx5
		.mat_ec_et_valid					(mat_ec_et_valid),						//	output																	mat_ec_et_valid,
		.mat_ec_et_last						(mat_ec_et_last),							//	output																	mat_ec_et_last,
		.mat_ec_et_value					(mat_ec_et_value),						//	output	[191:0]													mat_ec_et_value,
		// E × (Inverse C) x w Data Out: m0,m1,m2,m3,m4,m5
		.mat_ec_w_valid						(mat_ec_w_valid),							//	output																	mat_ec_w_valid,
		.mat_ec_w_last						(mat_ec_w_last),							//	output																	mat_ec_w_last,
		.mat_ec_w_value						(mat_ec_w_value),							//	output	[31:0]													mat_ec_w_value,
		// ET × Δxc Data Out: v0,v1,v2
		.mat_ec_xc_valid					(mat_ec_xc_valid),						//	output																	mat_ec_xc_valid,
		.mat_ec_xc_value					(mat_ec_xc_value) 						//	output	[95:0]													mat_ec_xc_value
	);


	//*****************************************************************************
	// Matrix Subtraction Computation
	//*****************************************************************************

	mat_sub sub (
		.aclk											(aclk),												//	input 																	aclk,
		.aresetn									(aresetn),										//	input																		aresetn,
		// BA Control
		.ba_set										(ba_set),											//	input																		ba_set,
		// E × (Inverse C) x ET Data In: mx0,mx1,mx2,mx3,mx4,mx5
		.mat_ec_et_valid					(mat_ec_et_valid),						//	input																		mat_ec_et_valid,
		.mat_ec_et_last						(mat_ec_et_last),							//	input																		mat_ec_et_last,
		.mat_ec_et_value					(mat_ec_et_value),						//	input		[191:0]													mat_ec_et_value,
		// Matrix B Data In: mx0,mx1,mx2,mx3,mx4,mx5
		.mat_b_en									(mat_b_en),										//	output																	mat_b_en,
		.mat_b_ai									(mat_b_ai),										//	input		[191:0]													mat_b_ai,
		// B - E × (Inverse C) x ET Data Out: mx0,mx1,mx2,mx3,mx4,mx5
		.mat_b_ec_et_valid				(mat_b_ec_et_valid),					//	output																	mat_b_ec_et_valid,
		.mat_b_ec_et_last					(mat_b_ec_et_last),						//	output																	mat_b_ec_et_last,
		.mat_b_ec_et_value				(mat_b_ec_et_value),					//	output	[191:0]													mat_b_ec_et_value,
		// E × (Inverse C) x w Data In: m0,m1,m2,m3,m4,m5
		.mat_ec_w_valid						(mat_ec_w_valid),							//	input																		mat_ec_w_valid,
		.mat_ec_w_last						(mat_ec_w_last),							//	input																		mat_ec_w_last,
		.mat_ec_w_value						(mat_ec_w_value),							//	input		[31:0]													mat_ec_w_value,
		// Vector v Data In: m0,m1,m2,m3,m4,m5
		.vec_v_en									(vec_v_en),										//	output																	vec_v_en,
		.vec_v_ai									(vec_v_ai),										//	input		[31:0]													vec_v_ai,
		// v - E × (Inverse C) x w Data Out: mx0,mx1,mx2,mx3,mx4,mx5
		.mat_v_ec_w_valid					(mat_v_ec_w_valid),						//	output																	mat_v_ec_w_valid,
		.mat_v_ec_w_last					(mat_v_ec_w_last),						//	output																	mat_v_ec_w_last,
		.mat_v_ec_w_value					(mat_v_ec_w_value),						//	output	[31:0]													mat_v_ec_w_value,
		// ET × Δxc Data In: v0,v1,v2
		.mat_ec_xc_valid					(mat_ec_xc_valid),						//	input																		mat_ec_xc_valid,
		.mat_ec_xc_value					(mat_ec_xc_value),						//	input		[95:0]													mat_ec_xc_value,
		// Vector w Data In
		.vec_wxc_en								(vec_wxc_en),									//	input																		vec_wxc_en,
		.vec_wxc_ai								(vec_wxc_ai),									//	input		[95:0]													vec_wxc_ai,
		// w - ET × Δxc Data Out: v0,v1,v2
		.mat_w_ec_xc_valid				(mat_w_ec_xc_valid),					//	output																	mat_w_ec_xc_valid,
		.mat_w_ec_xc_value				(mat_w_ec_xc_value) 					//	output	[95:0]													mat_w_ec_xc_value
	);


	//*****************************************************************************
	// LDC LDLT Solving Symmetric Linear Equations
	//*****************************************************************************

	solveldlt ldlt (
		.aclk											(aclk),												//	input 																	aclk,
		.aresetn									(aresetn),										//	input																		aresetn,
		// Equations parameters
		.mat_dim									(mat_dim),										//	input		[5:0]														mat_dim,
		.mat_dim_m								(mat_dim_m),									//	input		[5:0]														mat_dim_m,
		.mat_dim_n								(mat_dim_n),									//	input		[5:0]														mat_dim_n,
		// BA Control
		.ba_set										(ba_set),											//	input																		ba_set,
		.mat_dec_done							(mat_dec_done),								//	output																	mat_dec_done,
		// Matrix Data In: arrange inputs by column, (m00,m10,...,mk0), (m01,m11,...,mk1),..., (m0j,m1j,...,mkj) 
		.mat_b_ec_et_valid				(mat_b_ec_et_valid),					//	input																		mat_b_ec_et_valid,
		.mat_b_ec_et_last					(mat_b_ec_et_last),						//	input																		mat_b_ec_et_last,
		.mat_b_ec_et_value				(mat_b_ec_et_value),					//	input		[191:0]													mat_b_ec_et_value,
		// Vector Data In
		.vec_valid								(mat_v_ec_w_valid),						//	input																		vec_valid,
		.vec_data									(mat_v_ec_w_value),						//	input		[31:0]													vec_data,
		// LDLT Linear Equation Solution Vector Out: floating-point type
		.xi_valid									(xc_valid),										//	output																	xi_valid,
		.xi_last									(xc_last),										//	output																	xi_last,
		.xi_addr									(xc_addr),										//	output	[5:0]														xi_addr,
		.xi_data									(xc_data)											//	output	[31:0]													xi_data
	);

endmodule
