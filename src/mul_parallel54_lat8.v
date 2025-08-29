//----------------------------------------------------------------------------------------
// File Name		      : mul_parallel54_lat8.v
// Author		        	: Yihua Luo
// Description		    : Multiplication resources, parallel 54 multipliers, multiplier delay 8.
// Revision History		: 
// Date        	Description
// 2025-07-03 	1.0, Initial release.
//----------------------------------------------------------------------------------------

module mul_parallel54_lat8 (
		input 																	aclk,
		input																		aresetn,
		// Multiplication Data In: floating-point type
		input		[53:0]													mul_ce,
		input		[63:0]													muli_000,
		input		[63:0]													muli_001,
		input		[63:0]													muli_002,
		input		[63:0]													muli_003,
		input		[63:0]													muli_004,
		input		[63:0]													muli_005,
		input		[63:0]													muli_006,
		input		[63:0]													muli_007,
		input		[63:0]													muli_008,
		input		[63:0]													muli_009,
		input		[63:0]													muli_010,
		input		[63:0]													muli_011,
		input		[63:0]													muli_012,
		input		[63:0]													muli_013,
		input		[63:0]													muli_014,
		input		[63:0]													muli_015,
		input		[63:0]													muli_016,
		input		[63:0]													muli_017,
		input		[63:0]													muli_018,
		input		[63:0]													muli_019,
		input		[63:0]													muli_020,
		input		[63:0]													muli_021,
		input		[63:0]													muli_022,
		input		[63:0]													muli_023,
		input		[63:0]													muli_024,
		input		[63:0]													muli_025,
		input		[63:0]													muli_026,
		input		[63:0]													muli_027,
		input		[63:0]													muli_028,
		input		[63:0]													muli_029,
		input		[63:0]													muli_030,
		input		[63:0]													muli_031,
		input		[63:0]													muli_032,
		input		[63:0]													muli_033,
		input		[63:0]													muli_034,
		input		[63:0]													muli_035,
		input		[63:0]													muli_036,
		input		[63:0]													muli_037,
		input		[63:0]													muli_038,
		input		[63:0]													muli_039,
		input		[63:0]													muli_040,
		input		[63:0]													muli_041,
		input		[63:0]													muli_042,
		input		[63:0]													muli_043,
		input		[63:0]													muli_044,
		input		[63:0]													muli_045,
		input		[63:0]													muli_046,
		input		[63:0]													muli_047,
		input		[63:0]													muli_048,
		input		[63:0]													muli_049,
		input		[63:0]													muli_050,
		input		[63:0]													muli_051,
		input		[63:0]													muli_052,
		input		[63:0]													muli_053,
		// Multiplication Data Out: floating-point type
		output	[53:0]													mul_oe,
		output	[31:0]													mulo_000,
		output	[31:0]													mulo_001,
		output	[31:0]													mulo_002,
		output	[31:0]													mulo_003,
		output	[31:0]													mulo_004,
		output	[31:0]													mulo_005,
		output	[31:0]													mulo_006,
		output	[31:0]													mulo_007,
		output	[31:0]													mulo_008,
		output	[31:0]													mulo_009,
		output	[31:0]													mulo_010,
		output	[31:0]													mulo_011,
		output	[31:0]													mulo_012,
		output	[31:0]													mulo_013,
		output	[31:0]													mulo_014,
		output	[31:0]													mulo_015,
		output	[31:0]													mulo_016,
		output	[31:0]													mulo_017,
		output	[31:0]													mulo_018,
		output	[31:0]													mulo_019,
		output	[31:0]													mulo_020,
		output	[31:0]													mulo_021,
		output	[31:0]													mulo_022,
		output	[31:0]													mulo_023,
		output	[31:0]													mulo_024,
		output	[31:0]													mulo_025,
		output	[31:0]													mulo_026,
		output	[31:0]													mulo_027,
		output	[31:0]													mulo_028,
		output	[31:0]													mulo_029,
		output	[31:0]													mulo_030,
		output	[31:0]													mulo_031,
		output	[31:0]													mulo_032,
		output	[31:0]													mulo_033,
		output	[31:0]													mulo_034,
		output	[31:0]													mulo_035,
		output	[31:0]													mulo_036,
		output	[31:0]													mulo_037,
		output	[31:0]													mulo_038,
		output	[31:0]													mulo_039,
		output	[31:0]													mulo_040,
		output	[31:0]													mulo_041,
		output	[31:0]													mulo_042,
		output	[31:0]													mulo_043,
		output	[31:0]													mulo_044,
		output	[31:0]													mulo_045,
		output	[31:0]													mulo_046,
		output	[31:0]													mulo_047,
		output	[31:0]													mulo_048,
		output	[31:0]													mulo_049,
		output	[31:0]													mulo_050,
		output	[31:0]													mulo_051,
		output	[31:0]													mulo_052,
		output	[31:0]													mulo_053
);


	// 1	Floating-point multiplication unit
	wire																				mul_ce000,mul_ce001,mul_ce002,mul_ce003,mul_ce004,mul_ce005,mul_ce006,mul_ce007,mul_ce008,mul_ce009;
	wire	[31:0]																mul_ai000,mul_ai001,mul_ai002,mul_ai003,mul_ai004,mul_ai005,mul_ai006,mul_ai007,mul_ai008,mul_ai009;
	wire	[31:0]																mul_bi000,mul_bi001,mul_bi002,mul_bi003,mul_bi004,mul_bi005,mul_bi006,mul_bi007,mul_bi008,mul_bi009;
	wire																				mul_oe000,mul_oe001,mul_oe002,mul_oe003,mul_oe004,mul_oe005,mul_oe006,mul_oe007,mul_oe008,mul_oe009;
	wire	[31:0]																mul_po000,mul_po001,mul_po002,mul_po003,mul_po004,mul_po005,mul_po006,mul_po007,mul_po008,mul_po009;

	wire																				mul_ce010,mul_ce011,mul_ce012,mul_ce013,mul_ce014,mul_ce015,mul_ce016,mul_ce017,mul_ce018,mul_ce019;
	wire	[31:0]																mul_ai010,mul_ai011,mul_ai012,mul_ai013,mul_ai014,mul_ai015,mul_ai016,mul_ai017,mul_ai018,mul_ai019;
	wire	[31:0]																mul_bi010,mul_bi011,mul_bi012,mul_bi013,mul_bi014,mul_bi015,mul_bi016,mul_bi017,mul_bi018,mul_bi019;
	wire																				mul_oe010,mul_oe011,mul_oe012,mul_oe013,mul_oe014,mul_oe015,mul_oe016,mul_oe017,mul_oe018,mul_oe019;
	wire	[31:0]																mul_po010,mul_po011,mul_po012,mul_po013,mul_po014,mul_po015,mul_po016,mul_po017,mul_po018,mul_po019;

	wire																				mul_ce020,mul_ce021,mul_ce022,mul_ce023,mul_ce024,mul_ce025,mul_ce026,mul_ce027,mul_ce028,mul_ce029;
	wire	[31:0]																mul_ai020,mul_ai021,mul_ai022,mul_ai023,mul_ai024,mul_ai025,mul_ai026,mul_ai027,mul_ai028,mul_ai029;
	wire	[31:0]																mul_bi020,mul_bi021,mul_bi022,mul_bi023,mul_bi024,mul_bi025,mul_bi026,mul_bi027,mul_bi028,mul_bi029;
	wire																				mul_oe020,mul_oe021,mul_oe022,mul_oe023,mul_oe024,mul_oe025,mul_oe026,mul_oe027,mul_oe028,mul_oe029;
	wire	[31:0]																mul_po020,mul_po021,mul_po022,mul_po023,mul_po024,mul_po025,mul_po026,mul_po027,mul_po028,mul_po029;

	wire																				mul_ce030,mul_ce031,mul_ce032,mul_ce033,mul_ce034,mul_ce035,mul_ce036,mul_ce037,mul_ce038,mul_ce039;
	wire	[31:0]																mul_ai030,mul_ai031,mul_ai032,mul_ai033,mul_ai034,mul_ai035,mul_ai036,mul_ai037,mul_ai038,mul_ai039;
	wire	[31:0]																mul_bi030,mul_bi031,mul_bi032,mul_bi033,mul_bi034,mul_bi035,mul_bi036,mul_bi037,mul_bi038,mul_bi039;
	wire																				mul_oe030,mul_oe031,mul_oe032,mul_oe033,mul_oe034,mul_oe035,mul_oe036,mul_oe037,mul_oe038,mul_oe039;
	wire	[31:0]																mul_po030,mul_po031,mul_po032,mul_po033,mul_po034,mul_po035,mul_po036,mul_po037,mul_po038,mul_po039;

	wire																				mul_ce040,mul_ce041,mul_ce042,mul_ce043,mul_ce044,mul_ce045,mul_ce046,mul_ce047,mul_ce048,mul_ce049;
	wire	[31:0]																mul_ai040,mul_ai041,mul_ai042,mul_ai043,mul_ai044,mul_ai045,mul_ai046,mul_ai047,mul_ai048,mul_ai049;
	wire	[31:0]																mul_bi040,mul_bi041,mul_bi042,mul_bi043,mul_bi044,mul_bi045,mul_bi046,mul_bi047,mul_bi048,mul_bi049;
	wire																				mul_oe040,mul_oe041,mul_oe042,mul_oe043,mul_oe044,mul_oe045,mul_oe046,mul_oe047,mul_oe048,mul_oe049;
	wire	[31:0]																mul_po040,mul_po041,mul_po042,mul_po043,mul_po044,mul_po045,mul_po046,mul_po047,mul_po048,mul_po049;

	wire																				mul_ce050,mul_ce051,mul_ce052,mul_ce053;
	wire	[31:0]																mul_ai050,mul_ai051,mul_ai052,mul_ai053;
	wire	[31:0]																mul_bi050,mul_bi051,mul_bi052,mul_bi053;
	wire																				mul_oe050,mul_oe051,mul_oe052,mul_oe053;
	wire	[31:0]																mul_po050,mul_po051,mul_po052,mul_po053;

	assign	mul_ce000 = mul_ce[0];
	assign	mul_ce001 = mul_ce[1];
	assign	mul_ce002 = mul_ce[2];
	assign	mul_ce003 = mul_ce[3];
	assign	mul_ce004 = mul_ce[4];
	assign	mul_ce005 = mul_ce[5];
	assign	mul_ce006 = mul_ce[6];
	assign	mul_ce007 = mul_ce[7];
	assign	mul_ce008 = mul_ce[8];
	assign	mul_ce009 = mul_ce[9];
	assign	mul_ce010 = mul_ce[10];
	assign	mul_ce011 = mul_ce[11];
	assign	mul_ce012 = mul_ce[12];
	assign	mul_ce013 = mul_ce[13];
	assign	mul_ce014 = mul_ce[14];
	assign	mul_ce015 = mul_ce[15];
	assign	mul_ce016 = mul_ce[16];
	assign	mul_ce017 = mul_ce[17];
	assign	mul_ce018 = mul_ce[18];
	assign	mul_ce019 = mul_ce[19];
	assign	mul_ce020 = mul_ce[20];
	assign	mul_ce021 = mul_ce[21];
	assign	mul_ce022 = mul_ce[22];
	assign	mul_ce023 = mul_ce[23];
	assign	mul_ce024 = mul_ce[24];
	assign	mul_ce025 = mul_ce[25];
	assign	mul_ce026 = mul_ce[26];
	assign	mul_ce027 = mul_ce[27];
	assign	mul_ce028 = mul_ce[28];
	assign	mul_ce029 = mul_ce[29];
	assign	mul_ce030 = mul_ce[30];
	assign	mul_ce031 = mul_ce[31];
	assign	mul_ce032 = mul_ce[32];
	assign	mul_ce033 = mul_ce[33];
	assign	mul_ce034 = mul_ce[34];
	assign	mul_ce035 = mul_ce[35];
	assign	mul_ce036 = mul_ce[36];
	assign	mul_ce037 = mul_ce[37];
	assign	mul_ce038 = mul_ce[38];
	assign	mul_ce039 = mul_ce[39];
	assign	mul_ce040 = mul_ce[40];
	assign	mul_ce041 = mul_ce[41];
	assign	mul_ce042 = mul_ce[42];
	assign	mul_ce043 = mul_ce[43];
	assign	mul_ce044 = mul_ce[44];
	assign	mul_ce045 = mul_ce[45];
	assign	mul_ce046 = mul_ce[46];
	assign	mul_ce047 = mul_ce[47];
	assign	mul_ce048 = mul_ce[48];
	assign	mul_ce049 = mul_ce[49];
	assign	mul_ce050 = mul_ce[50];
	assign	mul_ce051 = mul_ce[51];
	assign	mul_ce052 = mul_ce[52];
	assign	mul_ce053 = mul_ce[53];

	assign	mul_ai000 = muli_000[31:0];
	assign	mul_ai001 = muli_001[31:0];
	assign	mul_ai002 = muli_002[31:0];
	assign	mul_ai003 = muli_003[31:0];
	assign	mul_ai004 = muli_004[31:0];
	assign	mul_ai005 = muli_005[31:0];
	assign	mul_ai006 = muli_006[31:0];
	assign	mul_ai007 = muli_007[31:0];
	assign	mul_ai008 = muli_008[31:0];
	assign	mul_ai009 = muli_009[31:0];
	assign	mul_bi000 = muli_000[63:32];
	assign	mul_bi001 = muli_001[63:32];
	assign	mul_bi002 = muli_002[63:32];
	assign	mul_bi003 = muli_003[63:32];
	assign	mul_bi004 = muli_004[63:32];
	assign	mul_bi005 = muli_005[63:32];
	assign	mul_bi006 = muli_006[63:32];
	assign	mul_bi007 = muli_007[63:32];
	assign	mul_bi008 = muli_008[63:32];
	assign	mul_bi009 = muli_009[63:32];

	assign	mul_ai010 = muli_010[31:0];
	assign	mul_ai011 = muli_011[31:0];
	assign	mul_ai012 = muli_012[31:0];
	assign	mul_ai013 = muli_013[31:0];
	assign	mul_ai014 = muli_014[31:0];
	assign	mul_ai015 = muli_015[31:0];
	assign	mul_ai016 = muli_016[31:0];
	assign	mul_ai017 = muli_017[31:0];
	assign	mul_ai018 = muli_018[31:0];
	assign	mul_ai019 = muli_019[31:0];
	assign	mul_bi010 = muli_010[63:32];
	assign	mul_bi011 = muli_011[63:32];
	assign	mul_bi012 = muli_012[63:32];
	assign	mul_bi013 = muli_013[63:32];
	assign	mul_bi014 = muli_014[63:32];
	assign	mul_bi015 = muli_015[63:32];
	assign	mul_bi016 = muli_016[63:32];
	assign	mul_bi017 = muli_017[63:32];
	assign	mul_bi018 = muli_018[63:32];
	assign	mul_bi019 = muli_019[63:32];

	assign	mul_ai020 = muli_020[31:0];
	assign	mul_ai021 = muli_021[31:0];
	assign	mul_ai022 = muli_022[31:0];
	assign	mul_ai023 = muli_023[31:0];
	assign	mul_ai024 = muli_024[31:0];
	assign	mul_ai025 = muli_025[31:0];
	assign	mul_ai026 = muli_026[31:0];
	assign	mul_ai027 = muli_027[31:0];
	assign	mul_ai028 = muli_028[31:0];
	assign	mul_ai029 = muli_029[31:0];
	assign	mul_bi020 = muli_020[63:32];
	assign	mul_bi021 = muli_021[63:32];
	assign	mul_bi022 = muli_022[63:32];
	assign	mul_bi023 = muli_023[63:32];
	assign	mul_bi024 = muli_024[63:32];
	assign	mul_bi025 = muli_025[63:32];
	assign	mul_bi026 = muli_026[63:32];
	assign	mul_bi027 = muli_027[63:32];
	assign	mul_bi028 = muli_028[63:32];
	assign	mul_bi029 = muli_029[63:32];

	assign	mul_ai030 = muli_030[31:0];
	assign	mul_ai031 = muli_031[31:0];
	assign	mul_ai032 = muli_032[31:0];
	assign	mul_ai033 = muli_033[31:0];
	assign	mul_ai034 = muli_034[31:0];
	assign	mul_ai035 = muli_035[31:0];
	assign	mul_ai036 = muli_036[31:0];
	assign	mul_ai037 = muli_037[31:0];
	assign	mul_ai038 = muli_038[31:0];
	assign	mul_ai039 = muli_039[31:0];
	assign	mul_bi030 = muli_030[63:32];
	assign	mul_bi031 = muli_031[63:32];
	assign	mul_bi032 = muli_032[63:32];
	assign	mul_bi033 = muli_033[63:32];
	assign	mul_bi034 = muli_034[63:32];
	assign	mul_bi035 = muli_035[63:32];
	assign	mul_bi036 = muli_036[63:32];
	assign	mul_bi037 = muli_037[63:32];
	assign	mul_bi038 = muli_038[63:32];
	assign	mul_bi039 = muli_039[63:32];

	assign	mul_ai040 = muli_040[31:0];
	assign	mul_ai041 = muli_041[31:0];
	assign	mul_ai042 = muli_042[31:0];
	assign	mul_ai043 = muli_043[31:0];
	assign	mul_ai044 = muli_044[31:0];
	assign	mul_ai045 = muli_045[31:0];
	assign	mul_ai046 = muli_046[31:0];
	assign	mul_ai047 = muli_047[31:0];
	assign	mul_ai048 = muli_048[31:0];
	assign	mul_ai049 = muli_049[31:0];
	assign	mul_bi040 = muli_040[63:32];
	assign	mul_bi041 = muli_041[63:32];
	assign	mul_bi042 = muli_042[63:32];
	assign	mul_bi043 = muli_043[63:32];
	assign	mul_bi044 = muli_044[63:32];
	assign	mul_bi045 = muli_045[63:32];
	assign	mul_bi046 = muli_046[63:32];
	assign	mul_bi047 = muli_047[63:32];
	assign	mul_bi048 = muli_048[63:32];
	assign	mul_bi049 = muli_049[63:32];

	assign	mul_ai050 = muli_050[31:0];
	assign	mul_ai051 = muli_051[31:0];
	assign	mul_ai052 = muli_052[31:0];
	assign	mul_ai053 = muli_053[31:0];
	assign	mul_bi050 = muli_050[63:32];
	assign	mul_bi051 = muli_051[63:32];
	assign	mul_bi052 = muli_052[63:32];
	assign	mul_bi053 = muli_053[63:32];

	assign	mul_oe = {																														mul_oe053,mul_oe052,mul_oe051,mul_oe050,
										mul_oe049,mul_oe048,mul_oe047,mul_oe046,mul_oe045,mul_oe044,mul_oe043,mul_oe042,mul_oe041,mul_oe040,
										mul_oe039,mul_oe038,mul_oe037,mul_oe036,mul_oe035,mul_oe034,mul_oe033,mul_oe032,mul_oe031,mul_oe030,
										mul_oe029,mul_oe028,mul_oe027,mul_oe026,mul_oe025,mul_oe024,mul_oe023,mul_oe022,mul_oe021,mul_oe020,
										mul_oe019,mul_oe018,mul_oe017,mul_oe016,mul_oe015,mul_oe014,mul_oe013,mul_oe012,mul_oe011,mul_oe010,
										mul_oe009,mul_oe008,mul_oe007,mul_oe006,mul_oe005,mul_oe004,mul_oe003,mul_oe002,mul_oe001,mul_oe000};

	assign	mulo_000 = mul_po000;
	assign	mulo_001 = mul_po001;
	assign	mulo_002 = mul_po002;
	assign	mulo_003 = mul_po003;
	assign	mulo_004 = mul_po004;
	assign	mulo_005 = mul_po005;
	assign	mulo_006 = mul_po006;
	assign	mulo_007 = mul_po007;
	assign	mulo_008 = mul_po008;
	assign	mulo_009 = mul_po009;
	assign	mulo_010 = mul_po010;
	assign	mulo_011 = mul_po011;
	assign	mulo_012 = mul_po012;
	assign	mulo_013 = mul_po013;
	assign	mulo_014 = mul_po014;
	assign	mulo_015 = mul_po015;
	assign	mulo_016 = mul_po016;
	assign	mulo_017 = mul_po017;
	assign	mulo_018 = mul_po018;
	assign	mulo_019 = mul_po019;
	assign	mulo_020 = mul_po020;
	assign	mulo_021 = mul_po021;
	assign	mulo_022 = mul_po022;
	assign	mulo_023 = mul_po023;
	assign	mulo_024 = mul_po024;
	assign	mulo_025 = mul_po025;
	assign	mulo_026 = mul_po026;
	assign	mulo_027 = mul_po027;
	assign	mulo_028 = mul_po028;
	assign	mulo_029 = mul_po029;
	assign	mulo_030 = mul_po030;
	assign	mulo_031 = mul_po031;
	assign	mulo_032 = mul_po032;
	assign	mulo_033 = mul_po033;
	assign	mulo_034 = mul_po034;
	assign	mulo_035 = mul_po035;
	assign	mulo_036 = mul_po036;
	assign	mulo_037 = mul_po037;
	assign	mulo_038 = mul_po038;
	assign	mulo_039 = mul_po039;
	assign	mulo_040 = mul_po040;
	assign	mulo_041 = mul_po041;
	assign	mulo_042 = mul_po042;
	assign	mulo_043 = mul_po043;
	assign	mulo_044 = mul_po044;
	assign	mulo_045 = mul_po045;
	assign	mulo_046 = mul_po046;
	assign	mulo_047 = mul_po047;
	assign	mulo_048 = mul_po048;
	assign	mulo_049 = mul_po049;
	assign	mulo_050 = mul_po050;
	assign	mulo_051 = mul_po051;
	assign	mulo_052 = mul_po052;
	assign	mulo_053 = mul_po053;


	// 1~10
	fp_mul_lat8 fp_m000 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce000),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai000),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce000),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi000),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe000),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po000)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m001 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce001),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai001),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce001),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi001),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe001),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po001)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m002 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce002),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai002),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce002),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi002),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe002),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po002)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m003 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce003),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai003),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce003),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi003),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe003),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po003)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m004 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce004),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai004),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce004),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi004),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe004),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po004)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m005 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce005),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai005),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce005),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi005),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe005),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po005)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m006 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce006),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai006),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce006),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi006),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe006),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po006)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m007 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce007),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai007),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce007),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi007),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe007),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po007)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m008 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce008),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai008),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce008),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi008),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe008),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po008)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m009 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce009),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai009),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce009),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi009),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe009),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po009)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);


	// 11~20
	fp_mul_lat8 fp_m010 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce010),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai010),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce010),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi010),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe010),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po010)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m011 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce011),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai011),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce011),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi011),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe011),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po011)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m012 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce012),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai012),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce012),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi012),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe012),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po012)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m013 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce013),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai013),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce013),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi013),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe013),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po013)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m014 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce014),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai014),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce014),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi014),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe014),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po014)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m015 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce015),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai015),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce015),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi015),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe015),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po015)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m016 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce016),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai016),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce016),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi016),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe016),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po016)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m017 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce017),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai017),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce017),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi017),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe017),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po017)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m018 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce018),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai018),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce018),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi018),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe018),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po018)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m019 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce019),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai019),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce019),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi019),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe019),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po019)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);


	// 21~30
	fp_mul_lat8 fp_m020 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce020),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai020),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce020),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi020),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe020),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po020)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m021 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce021),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai021),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce021),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi021),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe021),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po021)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m022 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce022),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai022),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce022),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi022),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe022),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po022)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m023 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce023),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai023),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce023),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi023),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe023),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po023)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m024 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce024),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai024),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce024),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi024),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe024),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po024)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m025 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce025),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai025),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce025),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi025),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe025),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po025)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m026 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce026),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai026),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce026),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi026),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe026),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po026)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m027 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce027),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai027),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce027),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi027),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe027),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po027)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m028 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce028),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai028),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce028),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi028),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe028),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po028)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m029 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce029),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai029),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce029),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi029),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe029),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po029)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);


	// 31~40
	fp_mul_lat8 fp_m030 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce030),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai030),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce030),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi030),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe030),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po030)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m031 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce031),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai031),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce031),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi031),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe031),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po031)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m032 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce032),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai032),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce032),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi032),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe032),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po032)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m033 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce033),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai033),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce033),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi033),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe033),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po033)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m034 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce034),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai034),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce034),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi034),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe034),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po034)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m035 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce035),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai035),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce035),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi035),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe035),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po035)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m036 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce036),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai036),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce036),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi036),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe036),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po036)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m037 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce037),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai037),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce037),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi037),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe037),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po037)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m038 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce038),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai038),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce038),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi038),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe038),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po038)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m039 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce039),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai039),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce039),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi039),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe039),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po039)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);


	// 41~50
	fp_mul_lat8 fp_m040 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce040),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai040),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce040),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi040),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe040),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po040)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m041 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce041),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai041),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce041),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi041),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe041),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po041)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m042 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce042),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai042),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce042),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi042),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe042),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po042)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m043 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce043),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai043),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce043),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi043),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe043),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po043)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m044 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce044),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai044),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce044),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi044),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe044),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po044)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m045 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce045),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai045),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce045),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi045),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe045),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po045)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m046 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce046),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai046),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce046),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi046),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe046),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po046)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m047 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce047),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai047),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce047),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi047),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe047),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po047)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m048 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce048),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai048),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce048),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi048),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe048),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po048)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m049 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce049),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai049),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce049),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi049),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe049),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po049)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);


	// 51~54
	fp_mul_lat8 fp_m050 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce050),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai050),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce050),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi050),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe050),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po050)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m051 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce051),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai051),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce051),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi051),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe051),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po051)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m052 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce052),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai052),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce052),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi052),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe052),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po052)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

	fp_mul_lat8 fp_m053 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce053),      						// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_ai053),        					// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce053),       						// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_bi053),       						// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe053),  								// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_po053)    								//	output	wire	[31:0] 										m_axis_result_tdata
	);

endmodule
