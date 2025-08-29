//----------------------------------------------------------------------------------------
// File Name		      : solveldlt.v
// Author		        	: Yihua Luo
// Description		    : LDLT decomposition method for solving symmetric linear systems of equations.
// Revision History		: 
// Date        	Description
// 2025-07-02 	1.0, Initial release.
//----------------------------------------------------------------------------------------

module solveldlt (
		input 																	aclk,
		input																		aresetn,
		// Equations parameters
		input		[5:0]														mat_dim,										// n-2
		input		[5:0]														mat_dim_m,									// n-1
		input		[5:0]														mat_dim_n,									// n
		// BA Control
		input																		ba_set,
		output																	mat_dec_done,
		// Matrix Data In: arrange inputs by column, (m00,m10,...,mk0), (m01,m11,...,mk1),..., (m0j,m1j,...,mkj)
		input																		mat_b_ec_et_valid,
		input																		mat_b_ec_et_last,
		input		[191:0]													mat_b_ec_et_value,
		// Vector Data In
		input																		vec_valid,
		input		[31:0]													vec_data,
		// LDLT Linear Equation Solution Vector Out: floating-point type
		output																	xi_valid,
		output																	xi_last,
		output	[5:0]														xi_addr,
		output	[31:0]													xi_data
);


	wire																				mat_have;
	wire																				mat_ready;
	wire																				mat_valid;
	wire																				mat_last;
	wire	[31:0]																mat_data;

	wire																				tri_addr_data;
	wire	[5:0]																	tri_addr;
	wire	[21:0]																tri_data;
	wire																				tri_need;
	wire																				tri_ready;
	wire																				tri_rreq0;
	wire	[10:0]																tri_rraddr0;
	wire	[31:0]																tri_rrdata0;
	wire																				tri_rreq1;
	wire	[10:0]																tri_rraddr1;
	wire	[31:0]																tri_rrdata1;
	wire																				dia_valid;
	wire	[31:0]																dia_value;

	wire																				zi_valid;
	wire																				zi_last;
	wire	[31:0]																zi_data;


	solveldlt_ram ram (
	  .aclk											(aclk),      									// 	input 			 														aclk,
	  .aresetn									(aresetn),     								// 	input 				 													aresetn,
		// BA Control
		.ba_set										(ba_set),											//	input																		ba_set,
		// Matrix Data In: arrange inputs by column, (m00,m10,...,mk0), (m01,m11,...,mk1),..., (m0j,m1j,...,mkj)
		.mat_b_ec_et_valid				(mat_b_ec_et_valid),					//	input																		mat_b_ec_et_valid,
		.mat_b_ec_et_last					(mat_b_ec_et_last),						//	input																		mat_b_ec_et_last,
		.mat_b_ec_et_value				(mat_b_ec_et_value),					//	input		[191:0]													mat_b_ec_et_value,
		// Matrix Data Out: arrange inputs by column, (m00,m10,...,mk0), (m01,m11,...,mk1),..., (m0j,m1j,...,mkj)
		.mat_have									(mat_have),										//	output																	mat_have,
		.mat_ready								(mat_ready),									//	input																		mat_ready,
		.mat_valid								(mat_valid),									//	output																	mat_valid,
		.mat_last									(mat_last),										//	output																	mat_last,
		.mat_data									(mat_data) 										//	output	[31:0]													mat_data,
	);


	solveldlt_mat_l  slv_l (
	  .aclk											(aclk),      									// 	input 			 														aclk,
	  .aresetn									(aresetn),     								// 	input 				 													aresetn,
		// Equations parameters
		.mat_par									(ba_set),											//	input																		mat_par,
		.mat_dim									(mat_dim),										//	input		[5:0]														mat_dim,
		.mat_dim_n								(mat_dim_n),									//	input		[5:0]														mat_dim_n,
		// Matrix Data In: arrange inputs by column, (m00,m10,...,mk0), (m01,m11,...,mk1),..., (m0j,m1j,...,mkj) 
		.mat_have									(mat_have),										//	input																		mat_have,
		.mat_ready								(mat_ready),									//	output																	mat_ready,
		.mat_valid								(mat_valid),									//	input																		mat_valid,
		.mat_sof									(ba_set),											//	input																		mat_sof,
		.mat_last									(mat_last),										//	input																		mat_last,
		.mat_data									(mat_data),										//	input		[31:0]													mat_data,
		// LDLT Matrix Decomposition Out: floating-point type
		.mat_dec_done							(mat_dec_done),								//	output																	mat_dec_done,
		.tri_addr_data						(tri_addr_data),							//	output	reg															tri_addr_data,
		.tri_addr									(tri_addr),										//	output	reg	[5:0]												tri_addr,
		.tri_data									(tri_data),										//	output	reg	[21:0]											tri_data,
		.tri_need									(tri_need),										//	input																		tri_need,
		.tri_ready								(tri_ready),									//	output																	tri_ready,
		.tri_rreq0								(tri_rreq0),									//	input																		tri_rreq0,
		.tri_rraddr0							(tri_rraddr0),								//	input		[10:0]													tri_rraddr0,
		.tri_rrdata0							(tri_rrdata0),								//	output	[31:0]													tri_rrdata0,
		.tri_rreq1								(tri_rreq1),									//	input																		tri_rreq1,
		.tri_rraddr1							(tri_rraddr1),								//	input		[10:0]													tri_rraddr1,
		.tri_rrdata1							(tri_rrdata1),								//	output	[31:0]													tri_rrdata1,
		.dia_valid								(dia_valid),									//	output	reg															dia_valid,
		.dia_value								(dia_value) 									//	output	reg	[31:0]											dia_value
	);


	solveldlt_mat_y slv_y (
	  .aclk											(aclk),      									// 	input 			 														aclk,
	  .aresetn									(aresetn),     								// 	input 				 													aresetn,
		// Equations parameters
		.mat_dim_n								(mat_dim_n),									//	input		[5:0]														mat_dim_n,
		// Vector Data In
		.vec_valid								(vec_valid),									//	input																		vec_valid,
		.vec_sof									(ba_set),											//	input																		vec_sof,
		.vec_data									(vec_data),										//	input		[31:0]													vec_data,
		// Matrix Data Address In
		.tri_addr_data						(tri_addr_data),							//	input																		tri_addr_data,
		.tri_addr									(tri_addr),										//	input		[5:0]														tri_addr,
		.tri_data									(tri_data[10:0]),							//	input		[10:0]													tri_data,
		// LDLT Matrix Diagonal Data In
		.dia_valid								(dia_valid),									//	input																		dia_valid,
		.dia_value								(dia_value),									//	input		[31:0]													dia_value,
		// LDLT Matrix Decomposition Data In
		.tri_need									(tri_need),										//	output	reg															tri_need,
		.tri_ready								(tri_ready),									//	input																		tri_ready,
		.tri_rreq									(tri_rreq0),									//	output																	tri_rreq,
		.tri_rraddr								(tri_rraddr0),								//	output	reg	[10:0]											tri_rraddr,
		.tri_rrdata								(tri_rrdata0),								//	input		[31:0]													tri_rrdata,
		// LDLT Vector Out: floating-point type
		.zi_valid									(zi_valid),										//	output	reg															zi_valid,
		.zi_last									(zi_last),										//	output																	zi_last,
		.zi_data									(zi_data) 										//	output	reg	[31:0]											zi_data
	);


	solveldlt_mat_x  slv_x (
	  .aclk											(aclk),      									// 	input 			 														aclk,
	  .aresetn									(aresetn),     								// 	input 				 													aresetn,
		// Equations parameters
		.mat_dim									(mat_dim),										//	input		[5:0]														mat_dim,
		.mat_dim_m								(mat_dim_m),									//	input		[5:0]														mat_dim_m,
		.mat_dim_n								(mat_dim_n),									//	input		[5:0]														mat_dim_n,
		// Vector Data In
		.zi_valid									(zi_valid),										//	input																		zi_valid,
		.zi_sof										(ba_set),											//	input																		zi_sof,
		.zi_last									(zi_last),										//	input																		zi_last,
		.zi_data									(zi_data),										//	input		[31:0]													zi_data,
		// Matrix Data Address In
		.tri_addr_data						(tri_addr_data),							//	input																		tri_addr_data,
		.tri_addr									(tri_addr),										//	input		[5:0]														tri_addr,
		.tri_data									(tri_data),										//	input		[10:0]													tri_data,
		// LDLT Matrix Decomposition Data In
		.tri_rreq									(tri_rreq1),									//	output																	tri_rreq,
		.tri_rraddr								(tri_rraddr1),								//	output	[10:0]													tri_rraddr,
		.tri_rrdata								(tri_rrdata1),								//	input		[31:0]													tri_rrdata,
		// LDLT Linear Equation Solution Vector Out: floating-point type
		.xi_valid									(xi_valid),										//	output	reg															xi_valid,
		.xi_last									(xi_last),										//	output																	xi_last,
		.xi_addr									(xi_addr),										//	output	reg	[5:0]												xi_addr,
		.xi_data									(xi_data) 										//	output	reg	[31:0]											xi_data
	);

endmodule
