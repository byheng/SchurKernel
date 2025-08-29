//----------------------------------------------------------------------------------------
// File Name		      : inverse_3x3_parallel2.v
// Author		        	: Yihua Luo
// Description		    : Matrix inversion parallel 2-channel computation: inv(A[3,3]) = M[3,3].
// Revision History		: 
// Date        	Description
// 2025-06-27 	1.0, Initial release.
//----------------------------------------------------------------------------------------

module inverse_3x3_parallel2 (
		input 																	aclk,
		input																		aresetn,
		// Matrix Data In: floating-point type
		input																		mat_set,
		output	[1:0]														mat_ready,
		input		[1:0]														mat_en,
		input		[32*9-1:0]											mat_ai,
		// Matrix Data Out: floating-point type, m00,m01,m02,m10,...,m22
		output																	res_valid,
		output																	res_last,
		output	[31:0]													res_value0
);


	// 1	Matrix parallel unit
	wire																				mat_ready0,mat_ready1;
	wire																				res0_valid,res1_valid;
	wire																				res0_last,res1_last;
	wire	[31:0]																res0_value0,res1_value0;

	assign	mat_ready = {mat_ready1,mat_ready0};

	assign	res_valid  = res0_valid | res1_valid;
	assign	res_last	 = res0_last | res1_last;
	assign	res_value0 = res0_valid ? res0_value0 : res1_value0;

	inverse_3x3 inverse0 (
	  .aclk											(aclk),      									// 	input 			 														aclk,
	  .aresetn									(aresetn),     								// 	input 				 													aresetn,
		// Matrix Data In: floating-point type
		.mat_set									(mat_set),										//	input																		mat_set,
		.mat_ready								(mat_ready0),									//	output																	mat_ready,
		.mat_en										(mat_en[0]),									//	input																		mat_en,
		.mat_ai										(mat_ai),											//	input		[32*9-1:0]											mat_ai,
		// Matrix Data Out: floating-point type, m00,m01,m02,m10,...,m22
		.res_valid								(res0_valid),									//	output																	res_valid,
		.res_last									(res0_last),									//	output																	res_last,
		.res_value0								(res0_value0) 								//	output	[31:0]													res_value0
	);

	inverse_3x3 inverse1 (
	  .aclk											(aclk),      									// 	input 			 														aclk,
	  .aresetn									(aresetn),     								// 	input 				 													aresetn,
		// Matrix Data In: floating-point type
		.mat_set									(mat_set),										//	input																		mat_set,
		.mat_ready								(mat_ready1),									//	output																	mat_ready,
		.mat_en										(mat_en[1]),									//	input																		mat_en,
		.mat_ai										(mat_ai),											//	input		[32*9-1:0]											mat_ai,
		// Matrix Data Out: floating-point type, m00,m01,m02,m10,...,m22
		.res_valid								(res1_valid),									//	output																	res_valid,
		.res_last									(res1_last),									//	output																	res_last,
		.res_value0								(res1_value0) 								//	output	[31:0]													res_value0
	);

endmodule
