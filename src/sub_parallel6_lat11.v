//----------------------------------------------------------------------------------------
// File Name		      : sub_parallel6_lat11.v
// Author		        	: Yihua Luo
// Description		    : Subtracter resources, parallel 6 subtracters, subtracter delay 11.
// Revision History		: 
// Date        	Description
// 2025-07-09 	1.0, Initial release.
//----------------------------------------------------------------------------------------

module sub_parallel6_lat11 (
		input 																	aclk,
		input																		aresetn,
		// Subtraction Data In: floating-point type
		input		[5:0]														sub_ce,
		input		[63:0]													subi_000,
		input		[63:0]													subi_001,
		input		[63:0]													subi_002,
		input		[63:0]													subi_003,
		input		[63:0]													subi_004,
		input		[63:0]													subi_005,
		// Subtraction Data Out: floating-point type
		output	[5:0]														sub_oe,
		output	[31:0]													subo_000,
		output	[31:0]													subo_001,
		output	[31:0]													subo_002,
		output	[31:0]													subo_003,
		output	[31:0]													subo_004,
		output	[31:0]													subo_005
);


	// 1	Floating-point subtraction unit
	wire																				sub_ce000,sub_ce001,sub_ce002,sub_ce003,sub_ce004,sub_ce005;
	wire	[31:0]																sub_ai000,sub_ai001,sub_ai002,sub_ai003,sub_ai004,sub_ai005;
	wire	[31:0]																sub_bi000,sub_bi001,sub_bi002,sub_bi003,sub_bi004,sub_bi005;
	wire																				sub_oe000,sub_oe001,sub_oe002,sub_oe003,sub_oe004,sub_oe005;
	wire	[31:0]																sub_po000,sub_po001,sub_po002,sub_po003,sub_po004,sub_po005;

	assign	sub_ce000 = sub_ce[0];
	assign	sub_ce001 = sub_ce[1];
	assign	sub_ce002 = sub_ce[2];
	assign	sub_ce003 = sub_ce[3];
	assign	sub_ce004 = sub_ce[4];
	assign	sub_ce005 = sub_ce[5];

	assign	sub_ai000 = subi_000[31:0];
	assign	sub_ai001 = subi_001[31:0];
	assign	sub_ai002 = subi_002[31:0];
	assign	sub_ai003 = subi_003[31:0];
	assign	sub_ai004 = subi_004[31:0];
	assign	sub_ai005 = subi_005[31:0];
	assign	sub_bi000 = subi_000[63:32];
	assign	sub_bi001 = subi_001[63:32];
	assign	sub_bi002 = subi_002[63:32];
	assign	sub_bi003 = subi_003[63:32];
	assign	sub_bi004 = subi_004[63:32];
	assign	sub_bi005 = subi_005[63:32];

	assign	sub_oe = {sub_oe005,sub_oe004,sub_oe003,sub_oe002,sub_oe001,sub_oe000};

	assign	subo_000 = sub_po000;
	assign	subo_001 = sub_po001;
	assign	subo_002 = sub_po002;
	assign	subo_003 = sub_po003;
	assign	subo_004 = sub_po004;
	assign	subo_005 = sub_po005;


	// 1~5
	fp_sub_lat11 fp_a000 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(sub_ce000),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(sub_ai000),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(sub_ce000),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(sub_bi000),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(sub_oe000),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(sub_po000)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_sub_lat11 fp_a001 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(sub_ce001),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(sub_ai001),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(sub_ce001),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(sub_bi001),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(sub_oe001),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(sub_po001)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_sub_lat11 fp_a002 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(sub_ce002),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(sub_ai002),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(sub_ce002),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(sub_bi002),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(sub_oe002),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(sub_po002)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_sub_lat11 fp_a003 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(sub_ce003),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(sub_ai003),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(sub_ce003),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(sub_bi003),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(sub_oe003),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(sub_po003)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_sub_lat11 fp_a004 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(sub_ce004),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(sub_ai004),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(sub_ce004),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(sub_bi004),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(sub_oe004),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(sub_po004)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_sub_lat11 fp_a005 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(sub_ce005),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(sub_ai005),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(sub_ce005),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(sub_bi005),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(sub_oe005),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(sub_po005)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

endmodule
