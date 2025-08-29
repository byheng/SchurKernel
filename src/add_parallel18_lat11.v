//----------------------------------------------------------------------------------------
// File Name		      : add_parallel18_lat11.v
// Author		        	: Yihua Luo
// Description		    : Accuaddation resources, parallel 18 adders, adder delay 11.
// Revision History		: 
// Date        	Description
// 2025-07-03 	1.0, Initial release.
//----------------------------------------------------------------------------------------

module add_parallel18_lat11 (
		input 																	aclk,
		input																		aresetn,
		// Accuaddation Data In: floating-point type
		input		[17:0]													add_ce,
		input		[63:0]													addi_000,
		input		[63:0]													addi_001,
		input		[63:0]													addi_002,
		input		[63:0]													addi_003,
		input		[63:0]													addi_004,
		input		[63:0]													addi_005,
		input		[63:0]													addi_006,
		input		[63:0]													addi_007,
		input		[63:0]													addi_008,
		input		[63:0]													addi_009,
		input		[63:0]													addi_010,
		input		[63:0]													addi_011,
		input		[63:0]													addi_012,
		input		[63:0]													addi_013,
		input		[63:0]													addi_014,
		input		[63:0]													addi_015,
		input		[63:0]													addi_016,
		input		[63:0]													addi_017,
		// Accuaddation Data Out: floating-point type
		output	[17:0]													add_oe,
		output	[31:0]													addo_000,
		output	[31:0]													addo_001,
		output	[31:0]													addo_002,
		output	[31:0]													addo_003,
		output	[31:0]													addo_004,
		output	[31:0]													addo_005,
		output	[31:0]													addo_006,
		output	[31:0]													addo_007,
		output	[31:0]													addo_008,
		output	[31:0]													addo_009,
		output	[31:0]													addo_010,
		output	[31:0]													addo_011,
		output	[31:0]													addo_012,
		output	[31:0]													addo_013,
		output	[31:0]													addo_014,
		output	[31:0]													addo_015,
		output	[31:0]													addo_016,
		output	[31:0]													addo_017
);


	// 1	Floating-point addition unit
	wire																				add_ce000,add_ce001,add_ce002,add_ce003,add_ce004,add_ce005,add_ce006,add_ce007,add_ce008,add_ce009;
	wire	[31:0]																add_ai000,add_ai001,add_ai002,add_ai003,add_ai004,add_ai005,add_ai006,add_ai007,add_ai008,add_ai009;
	wire	[31:0]																add_bi000,add_bi001,add_bi002,add_bi003,add_bi004,add_bi005,add_bi006,add_bi007,add_bi008,add_bi009;
	wire																				add_oe000,add_oe001,add_oe002,add_oe003,add_oe004,add_oe005,add_oe006,add_oe007,add_oe008,add_oe009;
	wire	[31:0]																add_po000,add_po001,add_po002,add_po003,add_po004,add_po005,add_po006,add_po007,add_po008,add_po009;

	wire																				add_ce010,add_ce011,add_ce012,add_ce013,add_ce014,add_ce015,add_ce016,add_ce017;
	wire	[31:0]																add_ai010,add_ai011,add_ai012,add_ai013,add_ai014,add_ai015,add_ai016,add_ai017;
	wire	[31:0]																add_bi010,add_bi011,add_bi012,add_bi013,add_bi014,add_bi015,add_bi016,add_bi017;
	wire																				add_oe010,add_oe011,add_oe012,add_oe013,add_oe014,add_oe015,add_oe016,add_oe017;
	wire	[31:0]																add_po010,add_po011,add_po012,add_po013,add_po014,add_po015,add_po016,add_po017;

	assign	add_ce000 = add_ce[0];
	assign	add_ce001 = add_ce[1];
	assign	add_ce002 = add_ce[2];
	assign	add_ce003 = add_ce[3];
	assign	add_ce004 = add_ce[4];
	assign	add_ce005 = add_ce[5];
	assign	add_ce006 = add_ce[6];
	assign	add_ce007 = add_ce[7];
	assign	add_ce008 = add_ce[8];
	assign	add_ce009 = add_ce[9];
	assign	add_ce010 = add_ce[10];
	assign	add_ce011 = add_ce[11];
	assign	add_ce012 = add_ce[12];
	assign	add_ce013 = add_ce[13];
	assign	add_ce014 = add_ce[14];
	assign	add_ce015 = add_ce[15];
	assign	add_ce016 = add_ce[16];
	assign	add_ce017 = add_ce[17];

	assign	add_ai000 = addi_000[31:0];
	assign	add_ai001 = addi_001[31:0];
	assign	add_ai002 = addi_002[31:0];
	assign	add_ai003 = addi_003[31:0];
	assign	add_ai004 = addi_004[31:0];
	assign	add_ai005 = addi_005[31:0];
	assign	add_ai006 = addi_006[31:0];
	assign	add_ai007 = addi_007[31:0];
	assign	add_ai008 = addi_008[31:0];
	assign	add_ai009 = addi_009[31:0];
	assign	add_bi000 = addi_000[63:32];
	assign	add_bi001 = addi_001[63:32];
	assign	add_bi002 = addi_002[63:32];
	assign	add_bi003 = addi_003[63:32];
	assign	add_bi004 = addi_004[63:32];
	assign	add_bi005 = addi_005[63:32];
	assign	add_bi006 = addi_006[63:32];
	assign	add_bi007 = addi_007[63:32];
	assign	add_bi008 = addi_008[63:32];
	assign	add_bi009 = addi_009[63:32];

	assign	add_ai010 = addi_010[31:0];
	assign	add_ai011 = addi_011[31:0];
	assign	add_ai012 = addi_012[31:0];
	assign	add_ai013 = addi_013[31:0];
	assign	add_ai014 = addi_014[31:0];
	assign	add_ai015 = addi_015[31:0];
	assign	add_ai016 = addi_016[31:0];
	assign	add_ai017 = addi_017[31:0];
	assign	add_bi010 = addi_010[63:32];
	assign	add_bi011 = addi_011[63:32];
	assign	add_bi012 = addi_012[63:32];
	assign	add_bi013 = addi_013[63:32];
	assign	add_bi014 = addi_014[63:32];
	assign	add_bi015 = addi_015[63:32];
	assign	add_bi016 = addi_016[63:32];
	assign	add_bi017 = addi_017[63:32];

	assign	add_oe = {										add_oe017,add_oe016,add_oe015,add_oe014,add_oe013,add_oe012,add_oe011,add_oe010,
										add_oe009,add_oe008,add_oe007,add_oe006,add_oe005,add_oe004,add_oe003,add_oe002,add_oe001,add_oe000};

	assign	addo_000 = add_po000;
	assign	addo_001 = add_po001;
	assign	addo_002 = add_po002;
	assign	addo_003 = add_po003;
	assign	addo_004 = add_po004;
	assign	addo_005 = add_po005;
	assign	addo_006 = add_po006;
	assign	addo_007 = add_po007;
	assign	addo_008 = add_po008;
	assign	addo_009 = add_po009;
	assign	addo_010 = add_po010;
	assign	addo_011 = add_po011;
	assign	addo_012 = add_po012;
	assign	addo_013 = add_po013;
	assign	addo_014 = add_po014;
	assign	addo_015 = add_po015;
	assign	addo_016 = add_po016;
	assign	addo_017 = add_po017;


	// 1~10
	fp_add_lat11 fp_a000 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce000),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai000),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce000),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi000),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe000),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po000)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_add_lat11 fp_a001 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce001),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai001),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce001),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi001),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe001),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po001)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_add_lat11 fp_a002 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce002),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai002),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce002),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi002),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe002),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po002)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_add_lat11 fp_a003 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce003),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai003),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce003),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi003),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe003),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po003)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_add_lat11 fp_a004 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce004),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai004),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce004),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi004),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe004),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po004)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_add_lat11 fp_a005 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce005),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai005),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce005),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi005),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe005),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po005)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_add_lat11 fp_a006 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce006),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai006),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce006),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi006),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe006),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po006)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_add_lat11 fp_a007 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce007),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai007),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce007),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi007),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe007),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po007)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_add_lat11 fp_a008 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce008),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai008),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce008),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi008),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe008),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po008)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_add_lat11 fp_a009 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce009),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai009),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce009),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi009),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe009),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po009)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);


	// 11~18
	fp_add_lat11 fp_a010 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce010),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai010),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce010),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi010),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe010),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po010)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_add_lat11 fp_a011 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce011),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai011),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce011),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi011),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe011),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po011)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_add_lat11 fp_a012 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce012),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai012),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce012),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi012),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe012),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po012)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_add_lat11 fp_a013 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce013),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai013),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce013),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi013),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe013),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po013)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_add_lat11 fp_a014 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce014),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai014),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce014),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi014),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe014),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po014)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_add_lat11 fp_a015 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce015),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai015),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce015),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi015),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe015),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po015)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_add_lat11 fp_a016 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce016),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai016),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce016),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi016),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe016),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po016)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_add_lat11 fp_a017 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce017),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai017),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce017),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi017),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe017),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po017)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

endmodule
