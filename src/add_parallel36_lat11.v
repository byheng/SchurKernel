//----------------------------------------------------------------------------------------
// File Name		      : add_parallel36_lat11.v
// Author		        	: Yihua Luo
// Description		    : Accuaddation resources, parallel 36 adders, adder delay 11.
// Revision History		: 
// Date        	Description
// 2025-07-03 	1.0, Initial release.
//----------------------------------------------------------------------------------------

module add_parallel36_lat11 (
		input 																	aclk,
		input																		aresetn,
		// Accuaddation Data In: floating-point type
		input		[35:0]													add_ce,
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
		input		[63:0]													addi_018,
		input		[63:0]													addi_019,
		input		[63:0]													addi_020,
		input		[63:0]													addi_021,
		input		[63:0]													addi_022,
		input		[63:0]													addi_023,
		input		[63:0]													addi_024,
		input		[63:0]													addi_025,
		input		[63:0]													addi_026,
		input		[63:0]													addi_027,
		input		[63:0]													addi_028,
		input		[63:0]													addi_029,
		input		[63:0]													addi_030,
		input		[63:0]													addi_031,
		input		[63:0]													addi_032,
		input		[63:0]													addi_033,
		input		[63:0]													addi_034,
		input		[63:0]													addi_035,
		// Accuaddation Data Out: floating-point type
		output	[35:0]													add_oe,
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
		output	[31:0]													addo_017,
		output	[31:0]													addo_018,
		output	[31:0]													addo_019,
		output	[31:0]													addo_020,
		output	[31:0]													addo_021,
		output	[31:0]													addo_022,
		output	[31:0]													addo_023,
		output	[31:0]													addo_024,
		output	[31:0]													addo_025,
		output	[31:0]													addo_026,
		output	[31:0]													addo_027,
		output	[31:0]													addo_028,
		output	[31:0]													addo_029,
		output	[31:0]													addo_030,
		output	[31:0]													addo_031,
		output	[31:0]													addo_032,
		output	[31:0]													addo_033,
		output	[31:0]													addo_034,
		output	[31:0]													addo_035
);


	// 1	Floating-point addition unit
	wire																				add_ce000,add_ce001,add_ce002,add_ce003,add_ce004,add_ce005,add_ce006,add_ce007,add_ce008,add_ce009;
	wire	[31:0]																add_ai000,add_ai001,add_ai002,add_ai003,add_ai004,add_ai005,add_ai006,add_ai007,add_ai008,add_ai009;
	wire	[31:0]																add_bi000,add_bi001,add_bi002,add_bi003,add_bi004,add_bi005,add_bi006,add_bi007,add_bi008,add_bi009;
	wire																				add_oe000,add_oe001,add_oe002,add_oe003,add_oe004,add_oe005,add_oe006,add_oe007,add_oe008,add_oe009;
	wire	[31:0]																add_po000,add_po001,add_po002,add_po003,add_po004,add_po005,add_po006,add_po007,add_po008,add_po009;

	wire																				add_ce010,add_ce011,add_ce012,add_ce013,add_ce014,add_ce015,add_ce016,add_ce017,add_ce018,add_ce019;
	wire	[31:0]																add_ai010,add_ai011,add_ai012,add_ai013,add_ai014,add_ai015,add_ai016,add_ai017,add_ai018,add_ai019;
	wire	[31:0]																add_bi010,add_bi011,add_bi012,add_bi013,add_bi014,add_bi015,add_bi016,add_bi017,add_bi018,add_bi019;
	wire																				add_oe010,add_oe011,add_oe012,add_oe013,add_oe014,add_oe015,add_oe016,add_oe017,add_oe018,add_oe019;
	wire	[31:0]																add_po010,add_po011,add_po012,add_po013,add_po014,add_po015,add_po016,add_po017,add_po018,add_po019;

	wire																				add_ce020,add_ce021,add_ce022,add_ce023,add_ce024,add_ce025,add_ce026,add_ce027,add_ce028,add_ce029;
	wire	[31:0]																add_ai020,add_ai021,add_ai022,add_ai023,add_ai024,add_ai025,add_ai026,add_ai027,add_ai028,add_ai029;
	wire	[31:0]																add_bi020,add_bi021,add_bi022,add_bi023,add_bi024,add_bi025,add_bi026,add_bi027,add_bi028,add_bi029;
	wire																				add_oe020,add_oe021,add_oe022,add_oe023,add_oe024,add_oe025,add_oe026,add_oe027,add_oe028,add_oe029;
	wire	[31:0]																add_po020,add_po021,add_po022,add_po023,add_po024,add_po025,add_po026,add_po027,add_po028,add_po029;

	wire																				add_ce030,add_ce031,add_ce032,add_ce033,add_ce034,add_ce035;
	wire	[31:0]																add_ai030,add_ai031,add_ai032,add_ai033,add_ai034,add_ai035;
	wire	[31:0]																add_bi030,add_bi031,add_bi032,add_bi033,add_bi034,add_bi035;
	wire																				add_oe030,add_oe031,add_oe032,add_oe033,add_oe034,add_oe035;
	wire	[31:0]																add_po030,add_po031,add_po032,add_po033,add_po034,add_po035;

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
	assign	add_ce018 = add_ce[18];
	assign	add_ce019 = add_ce[19];
	assign	add_ce020 = add_ce[20];
	assign	add_ce021 = add_ce[21];
	assign	add_ce022 = add_ce[22];
	assign	add_ce023 = add_ce[23];
	assign	add_ce024 = add_ce[24];
	assign	add_ce025 = add_ce[25];
	assign	add_ce026 = add_ce[26];
	assign	add_ce027 = add_ce[27];
	assign	add_ce028 = add_ce[28];
	assign	add_ce029 = add_ce[29];
	assign	add_ce030 = add_ce[30];
	assign	add_ce031 = add_ce[31];
	assign	add_ce032 = add_ce[32];
	assign	add_ce033 = add_ce[33];
	assign	add_ce034 = add_ce[34];
	assign	add_ce035 = add_ce[35];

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
	assign	add_ai018 = addi_018[31:0];
	assign	add_ai019 = addi_019[31:0];
	assign	add_bi010 = addi_010[63:32];
	assign	add_bi011 = addi_011[63:32];
	assign	add_bi012 = addi_012[63:32];
	assign	add_bi013 = addi_013[63:32];
	assign	add_bi014 = addi_014[63:32];
	assign	add_bi015 = addi_015[63:32];
	assign	add_bi016 = addi_016[63:32];
	assign	add_bi017 = addi_017[63:32];
	assign	add_bi018 = addi_018[63:32];
	assign	add_bi019 = addi_019[63:32];

	assign	add_ai020 = addi_020[31:0];
	assign	add_ai021 = addi_021[31:0];
	assign	add_ai022 = addi_022[31:0];
	assign	add_ai023 = addi_023[31:0];
	assign	add_ai024 = addi_024[31:0];
	assign	add_ai025 = addi_025[31:0];
	assign	add_ai026 = addi_026[31:0];
	assign	add_ai027 = addi_027[31:0];
	assign	add_ai028 = addi_028[31:0];
	assign	add_ai029 = addi_029[31:0];
	assign	add_bi020 = addi_020[63:32];
	assign	add_bi021 = addi_021[63:32];
	assign	add_bi022 = addi_022[63:32];
	assign	add_bi023 = addi_023[63:32];
	assign	add_bi024 = addi_024[63:32];
	assign	add_bi025 = addi_025[63:32];
	assign	add_bi026 = addi_026[63:32];
	assign	add_bi027 = addi_027[63:32];
	assign	add_bi028 = addi_028[63:32];
	assign	add_bi029 = addi_029[63:32];

	assign	add_ai030 = addi_030[31:0];
	assign	add_ai031 = addi_031[31:0];
	assign	add_ai032 = addi_032[31:0];
	assign	add_ai033 = addi_033[31:0];
	assign	add_ai034 = addi_034[31:0];
	assign	add_ai035 = addi_035[31:0];
	assign	add_bi030 = addi_030[63:32];
	assign	add_bi031 = addi_031[63:32];
	assign	add_bi032 = addi_032[63:32];
	assign	add_bi033 = addi_033[63:32];
	assign	add_bi034 = addi_034[63:32];
	assign	add_bi035 = addi_035[63:32];

	assign	add_oe = {																				add_oe035,add_oe034,add_oe033,add_oe032,add_oe031,add_oe030,
										add_oe029,add_oe028,add_oe027,add_oe026,add_oe025,add_oe024,add_oe023,add_oe022,add_oe021,add_oe020,
										add_oe019,add_oe018,add_oe017,add_oe016,add_oe015,add_oe014,add_oe013,add_oe012,add_oe011,add_oe010,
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
	assign	addo_018 = add_po018;
	assign	addo_019 = add_po019;
	assign	addo_020 = add_po020;
	assign	addo_021 = add_po021;
	assign	addo_022 = add_po022;
	assign	addo_023 = add_po023;
	assign	addo_024 = add_po024;
	assign	addo_025 = add_po025;
	assign	addo_026 = add_po026;
	assign	addo_027 = add_po027;
	assign	addo_028 = add_po028;
	assign	addo_029 = add_po029;
	assign	addo_030 = add_po030;
	assign	addo_031 = add_po031;
	assign	addo_032 = add_po032;
	assign	addo_033 = add_po033;
	assign	addo_034 = add_po034;
	assign	addo_035 = add_po035;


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


	// 11~20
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

	fp_add_lat11 fp_a018 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce018),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai018),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce018),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi018),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe018),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po018)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_add_lat11 fp_a019 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce019),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai019),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce019),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi019),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe019),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po019)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);


	// 21~30
	fp_add_lat11 fp_a020 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce020),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai020),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce020),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi020),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe020),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po020)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_add_lat11 fp_a021 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce021),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai021),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce021),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi021),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe021),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po021)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_add_lat11 fp_a022 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce022),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai022),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce022),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi022),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe022),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po022)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_add_lat11 fp_a023 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce023),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai023),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce023),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi023),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe023),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po023)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_add_lat11 fp_a024 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce024),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai024),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce024),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi024),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe024),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po024)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_add_lat11 fp_a025 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce025),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai025),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce025),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi025),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe025),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po025)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_add_lat11 fp_a026 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce026),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai026),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce026),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi026),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe026),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po026)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_add_lat11 fp_a027 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce027),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai027),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce027),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi027),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe027),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po027)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_add_lat11 fp_a028 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce028),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai028),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce028),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi028),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe028),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po028)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_add_lat11 fp_a029 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce029),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai029),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce029),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi029),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe029),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po029)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);


	// 31~36
	fp_add_lat11 fp_a030 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce030),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai030),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce030),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi030),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe030),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po030)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_add_lat11 fp_a031 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce031),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai031),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce031),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi031),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe031),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po031)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_add_lat11 fp_a032 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce032),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai032),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce032),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi032),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe032),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po032)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_add_lat11 fp_a033 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce033),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai033),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce033),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi033),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe033),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po033)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_add_lat11 fp_a034 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce034),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai034),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce034),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi034),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe034),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po034)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_add_lat11 fp_a035 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(add_ce035),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(add_ai035),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(add_ce035),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(add_bi035),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(add_oe035),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(add_po035)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

endmodule
