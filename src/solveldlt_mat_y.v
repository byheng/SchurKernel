//----------------------------------------------------------------------------------------
// File Name		      : solveldlt_mat_y.v
// Author		        	: Yihua Luo
// Description		    : LDLT decomposition method for solving symmetric linear systems of equations: L * y = b and D * z = y.
// Revision History		: 
// Date        	Description
// 2025-06-03 	1.0, Initial release.
//----------------------------------------------------------------------------------------

module solveldlt_mat_y (
		input 																	aclk,
		input																		aresetn,
		// Equations parameters
		input		[5:0]														mat_dim_n,									// n
		// Vector Data In
		input																		vec_valid,
		input																		vec_sof,
		input		[31:0]													vec_data,
		// Matrix Data Address In
		input																		tri_addr_data,
		input		[5:0]														tri_addr,
		input		[10:0]													tri_data,
		// LDLT Matrix Diagonal Data In
		input																		dia_valid,
		input		[31:0]													dia_value,
		// LDLT Matrix Decomposition Data In
		output	reg															tri_need,
		input																		tri_ready,
		output																	tri_rreq,
		output	reg	[10:0]											tri_rraddr,
		input		[31:0]													tri_rrdata,
		// LDLT Vector Out: floating-point type
		output	reg															zi_valid,
		output																	zi_last,
		output	reg	[31:0]											zi_data
);


	localparam	DSIZE0	= 32;								// Width of RAM Data
	localparam	ASIZE0	= 6;								// Width of RAM Address
	localparam	NSIZE0 	= 1 << ASIZE0;			// Depth of RAM

	localparam	DSIZE1	= 11;								// Width of RAM Data
	localparam	ASIZE1	= 6;								// Width of RAM Address
	localparam	NSIZE1 	= 1 << ASIZE1;			// Depth of RAM

	localparam	LDLT_IDLE 					= 2'h0;
	localparam 	LDLT_READ_DATA			= 2'h1;
	localparam 	LDLT_CALC_VEC				= 2'h2;


	// Internal register and wire declarations
		// Vector data b and y ram
	wire																				dp0_we;
	wire	[5:0] 																dp0_waddr;
	wire	[31:0] 																dp0_wdata;
	wire																				dp0_re;
	wire	[5:0] 																dp0_raddr;
	wire	[31:0] 																dp0_rdata;
		// Matrix data address ram
	wire																				dp1_we;
	wire	[5:0] 																dp1_waddr;
	wire	[10:0] 																dp1_wdata;
	wire																				dp1_re;
	wire	[5:0] 																dp1_raddr;
	wire	[10:0] 																dp1_rdata;
		// Matrix diagonal data ram
	wire																				dp2_we;
	reg		[5:0] 																dp2_waddr;
	wire	[31:0] 																dp2_wdata;
	wire																				dp2_re;
	reg		[5:0] 																dp2_raddr;
	wire	[31:0] 																dp2_rdata;
	reg																					dp2_re_d1,dp2_re_d2;
		// Lower triangle data ram
	wire																				dp3_we;
	wire	[31:0] 																dp3_wdata;
	wire																				dp3_full;
	wire																				dp3_re;
	wire	[31:0] 																dp3_rdata;
	wire																				dp3_empty;

	wire																				sub_ce0,sub_oe0;
	wire	[31:0]																sub_a0,sub_b0,sub_p0;


	// 1	Solving linear equations control
  wire																				vec_calc_cmptd;
  reg																					vec_1st_done;
  wire																				vec_1st_re;
  reg																					vec_1st_re_d1;
  wire																				vec_1st_tri;

	reg		[5:0]																	vec_range;
	reg		[5:0]																	vec_zi_cnt;
	wire																				vce_calc_term0,vce_calc_term1;
	wire																				tri_rd_exe;
	reg																					tri_rd_exe_d1;
  wire																				vec_ini_step0;
  reg																					vec_ini_step1,vec_ini_step2;
  reg																					tri_rd,tri_rd_d1,tri_rd_d2,tri_rd_d3,tri_rd_d4,tri_rd_d5,tri_rd_d6;
  reg		[5:0]                    							tri_rd_cnt;
  reg		[5:0]																	initial_addr;
  reg		[5:0]																	offset_addr;
  reg		[1:0]                    							ldlt_cstate;
  reg  	[1:0]                    							ldlt_nstate;
  wire																				calc_next;
  reg																					calc_next_d1;
  reg																					calc_last;
	reg		[31:0]																y_curval,y_midval;
	reg		[31:0]																dia_curval;

		// Solution for the first value
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	vec_1st_done <= 1'b0;
	  else if(vec_sof)
	  	vec_1st_done <= 1'b1;
	  else if(vec_calc_cmptd)
	  	vec_1st_done <= 1'b0;
	end

	assign	vec_1st_re = vec_1st_done && (dp0_waddr > 6'd0) && (dp2_waddr > 6'd0);

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	vec_1st_re_d1 <= 1'b0;
	  else
	  	vec_1st_re_d1 <= vec_1st_re;
	end

	assign	vec_1st_tri = vec_1st_re & !vec_1st_re_d1;

		// Other value solving and judgment
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	vec_range <= 6'd0;
	  else if(vec_sof)
	  	vec_range <= 6'd0;
	  else if(vec_valid | vec_calc_cmptd)
	  begin
	  	if(vec_valid & vec_calc_cmptd)
	  		vec_range <= vec_range;
	  	else if(vec_valid)
	  		vec_range <= vec_range + 1'b1;
	  	else
	  		vec_range <= vec_range - 1'b1;
	  end
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	vec_zi_cnt <= 6'd0;
	  else if(vec_sof)
	  	vec_zi_cnt <= 6'd0;
	  else if(vec_calc_cmptd)
	  	vec_zi_cnt <= vec_zi_cnt + 1'b1;
	end

	assign	vce_calc_term0 = vec_range > 6'd0;
	assign	vce_calc_term1 = dp2_waddr > vec_zi_cnt;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	tri_need <= 1'b0;
	  else if(!vec_1st_done && vce_calc_term0 && vce_calc_term1 && (ldlt_cstate == LDLT_IDLE))
	  	tri_need <= 1'b1;
	  else if(!tri_rd_d1 & tri_rd_d2)
	  	tri_need <= 1'b0;
	end

	assign	tri_rd_exe = tri_need & tri_ready;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	tri_rd_exe_d1 <= 1'b0;
	  else
	  	tri_rd_exe_d1 <= tri_rd_exe;
	end

		// Linear equation solving data address calculation and read control
	assign	vec_ini_step0 = tri_rd_exe & !tri_rd_exe_d1;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  begin
	  	vec_ini_step1 <= 1'b0;
	  	vec_ini_step2 <= 1'b0;
	  end
	  else
	  begin
	  	vec_ini_step1 <= vec_ini_step0;
	  	vec_ini_step2 <= vec_ini_step1;
	  end
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	tri_rd <= 1'b0;
	  else if(vec_ini_step1)
	  	tri_rd <= 1'b1;
	  else if(tri_rd && (tri_rd_cnt == 6'd0))
	  	tri_rd <= 1'b0;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  begin
	  	tri_rd_d1 <= 1'b0;
	  	tri_rd_d2 <= 1'b0;
	  	tri_rd_d3 <= 1'b0;
	  	tri_rd_d4 <= 1'b0;
	  	tri_rd_d5 <= 1'b0;
	  	tri_rd_d6 <= 1'b0;
	  end
	  else
	  begin
	  	tri_rd_d1 <= tri_rd;
	  	tri_rd_d2 <= tri_rd_d1;
	  	tri_rd_d3 <= tri_rd_d2;
	  	tri_rd_d4 <= tri_rd_d3;
	  	tri_rd_d5 <= tri_rd_d4;
	  	tri_rd_d6 <= tri_rd_d5;
	  end
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	tri_rd_cnt <= 6'd0;
	  else if(vec_ini_step1)
	  	tri_rd_cnt <= vec_zi_cnt - 1'b1;
	  else if(tri_rd)
	  	tri_rd_cnt <= tri_rd_cnt - 1'b1;
	  else
	  	tri_rd_cnt <= 6'd0;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	initial_addr <= 6'd0;
	  else if(vec_ini_step1)
	  	initial_addr <= 6'd0;
	  else if(tri_rd)
	  	initial_addr <= initial_addr + 1'b1;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	offset_addr <= 6'd0;
	  else if(vec_ini_step1)
	  	offset_addr <= vec_zi_cnt - 1'b1;
		else if(tri_rd_d1)
	  	offset_addr <= offset_addr - 1'b1;
	end

	assign	tri_rreq = tri_rd_d2;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	tri_rraddr <= 11'd0;
	  else if(tri_rd_d1)
	  	tri_rraddr <= dp1_rdata + offset_addr;
	end

		// Vector data y register
	always @(posedge aclk)
	begin
	  if(vec_ini_step1)
	  	y_curval <= dp0_rdata;										// y(i): y(i) -= L(i, j) * y(j)
	  else if(sub_oe0)
	  	y_curval <= sub_p0;

		if(vec_ini_step2 | calc_next_d1)
	  	y_midval <= dp0_rdata;										// y(j): y(i) -= L(i, j) * y(j)

		if(dp2_re_d1)
			dia_curval <= dp2_rdata;
	end

		// LDLT FSM
	always @(posedge aclk)
	begin
	  if(!aresetn)
			ldlt_cstate <= LDLT_IDLE;
		else
		  ldlt_cstate <= ldlt_nstate;
	end

  always @(*)
	begin
		case(ldlt_cstate)
			LDLT_IDLE :
			begin
				if(tri_need)
					ldlt_nstate = LDLT_READ_DATA;
				else
				  ldlt_nstate = LDLT_IDLE;
      end
      LDLT_READ_DATA :
      begin
      	if(!tri_need)
      		ldlt_nstate = LDLT_CALC_VEC;
				else
					ldlt_nstate = LDLT_READ_DATA;
      end
      LDLT_CALC_VEC :
      begin
      	if(vec_calc_cmptd)
      		ldlt_nstate = LDLT_IDLE;
				else
					ldlt_nstate = LDLT_CALC_VEC;
      end
      default : ldlt_nstate = LDLT_IDLE;
		endcase
	end


	// 2	Solving linear equations calculation step: L(i, j) * y(j)
	wire																				mul_ce0,mul_oe0;
	wire	[31:0]																mul_a0,mul_b0,mul_p0;

	assign	mul_ce0 = dp3_re;
	assign	mul_a0 = dp3_rdata;
	assign	mul_b0 = y_midval;

	fp_mul_lat8 fp_m0 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce0),      							// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_a0),        							// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce0),       							// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_b0),       							// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe0),  									// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_p0)    									//	output	wire	[31:0] 										m_axis_result_tdata
	);

	assign	calc_next = mul_oe0 & !dp3_empty;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	calc_next_d1 <= 1'b0;
	  else
	  	calc_next_d1 <= calc_next;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	calc_last <= 1'b0;
	  else if(mul_oe0 & dp3_empty)
	  	calc_last <= 1'b1;
	  else if(vec_calc_cmptd)
	  	calc_last <= 1'b0;
	end


	// 3	Solving linear equations calculation step: y(i) = y(i) - L(i, j) * y(j)
	assign	sub_ce0 = mul_oe0;
	assign	sub_a0 = y_curval;
	assign	sub_b0 = mul_p0;

	fp_sub_lat11 fp_a0 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(sub_ce0),      							// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(sub_a0),        							// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(sub_ce0),       							// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(sub_b0),       							// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(sub_oe0),  									// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(sub_p0)    									//	output	wire	[31:0] 										m_axis_result_tdata
	);


	// 4	Lower triangle data calculation step: z(i) = y(i) / D(i)
	wire																				div_ce0,div_oe0;
	wire	[31:0]																div_a0,div_b0,div_p0;
	reg		[5:0]																	vec_calc_cnt;

	assign	div_ce0 = vec_1st_done & dp2_re_d1 | !vec_1st_done & dp2_re_d2;
	assign	div_a0 = vec_1st_done & dp2_re_d1 ? dp0_rdata : y_curval;
	assign	div_b0 = vec_1st_done & dp2_re_d1 ? dp2_rdata : dia_curval;

	fp_div_lat28 fp_d0 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(div_ce0),      							// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(div_a0),        							// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(div_ce0),       							// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(div_b0),       							// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(div_oe0),  									// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(div_p0)    									//	output	wire	[31:0] 										m_axis_result_tdata
	);

	assign	vec_calc_cmptd = div_oe0;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	vec_calc_cnt <= 6'd0;
	  else if(vec_sof)
	  	vec_calc_cnt <= 6'd0;
	  else if(div_oe0)
	  	vec_calc_cnt <= vec_calc_cnt + 1'b1;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	zi_valid <= 1'b0;
	  else
	  	zi_valid <= div_oe0;
	end

	always @(posedge aclk)
	begin
	  if(div_oe0)
	  	zi_data <= div_p0;
	end

	assign	zi_last = zi_valid && (vec_calc_cnt == mat_dim_n);


	// 5	Vector data b and y memory
	reg																					dp0_wrback;
	reg		[5:0] 																dp0_waddr_m,dp0_raddr_m;

	assign	dp0_we = vec_valid | dp0_wrback & !vec_valid;
	assign	dp0_waddr = vec_valid ? dp0_waddr_m : vec_zi_cnt;
	assign	dp0_wdata = vec_valid ? vec_data : y_curval;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp0_waddr_m <= 6'd0;
	  else if(vec_sof)
	  	dp0_waddr_m <= 6'd0;
	  else if(vec_valid)
	  	dp0_waddr_m <= dp0_waddr_m + 1'b1;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp0_wrback <= 1'b0;
	  else if(calc_last & sub_oe0)
	  	dp0_wrback <= 1'b1;
	  else if(dp0_wrback & !vec_valid)
	  	dp0_wrback <= 1'b0;
	end

	assign	dp0_re = vec_ini_step0 | vec_1st_tri | vec_ini_step1 | calc_next;
	assign	dp0_raddr = vec_ini_step0 ? vec_zi_cnt : dp0_raddr_m;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp0_raddr_m <= 6'd0;
	  else if(vec_sof | vec_calc_cmptd)
	  	dp0_raddr_m <= 6'd0;
	  else if(vec_1st_tri | vec_ini_step1 | calc_next)
	  	dp0_raddr_m <= dp0_raddr_m + 1'b1;
	end

	lutram_syn #(
		.NSIZE(NSIZE0),
		.DSIZE(DSIZE0),
		.ASIZE(ASIZE0)
	) ram0 (
		.clk											(aclk),												//	input             											clk,
		.wen											(dp0_we),											//	input																		wen,
		.waddr										(dp0_waddr),									//	input		[ASIZE-1:0]											waddr,
		.din											(dp0_wdata),									//	input 	[DSIZE-1:0]  										din,
		.ren											(dp0_re),											//	input																		ren,
		.raddr										(dp0_raddr), 									//	input		[ASIZE-1:0]											raddr,
		.dout											(dp0_rdata) 									//	output	reg	[DSIZE-1:0]  								dout
	);


	// 6	Matrix data ram address memory
	assign	dp1_we = tri_addr_data;
	assign	dp1_waddr = tri_addr;
	assign	dp1_wdata = tri_data;

	assign	dp1_re = tri_rd;
	assign	dp1_raddr = initial_addr;

	lutram_syn #(
		.NSIZE(NSIZE1),
		.DSIZE(DSIZE1),
		.ASIZE(ASIZE1)
	) ram1 (
		.clk											(aclk),												//	input             											clk,
		.wen											(dp1_we),											//	input																		wen,
		.waddr										(dp1_waddr),									//	input		[ASIZE-1:0]											waddr,
		.din											(dp1_wdata),									//	input 	[DSIZE-1:0]  										din,
		.ren											(dp1_re),											//	input																		ren,
		.raddr										(dp1_raddr), 									//	input		[ASIZE-1:0]											raddr,
		.dout											(dp1_rdata) 									//	output	reg	[DSIZE-1:0]  								dout
	);


	// 7	Diagonal data memory
	assign	dp2_we = dia_valid;
	assign	dp2_wdata = dia_value;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp2_waddr <= 6'd0;
	  else if(vec_sof)
	  	dp2_waddr <= 6'd0;
	  else if(dp2_we)
	  	dp2_waddr <= dp2_waddr + 1'b1;
	end

	assign	dp2_re = vec_1st_tri | calc_last & sub_oe0;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp2_raddr <= 6'd0;
	  else if(vec_sof)
	  	dp2_raddr <= 6'd0;
	  else if(dp2_re)
	  	dp2_raddr <= dp2_raddr + 1'b1;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  begin
	  	dp2_re_d1 <= 1'b0;
	  	dp2_re_d2 <= 1'b0;
	  end
	  else
	  begin
	  	dp2_re_d1 <= dp2_re;
	  	dp2_re_d2 <= dp2_re_d1;
	  end
	end

	lutram_syn #(
		.NSIZE(NSIZE0),
		.DSIZE(DSIZE0),
		.ASIZE(ASIZE0)
	) ram2 (
		.clk											(aclk),												//	input             											clk,
		.wen											(dp2_we),											//	input																		wen,
		.waddr										(dp2_waddr),									//	input		[ASIZE-1:0]											waddr,
		.din											(dp2_wdata),									//	input 	[DSIZE-1:0]  										din,
		.ren											(dp2_re),											//	input																		ren,
		.raddr										(dp2_raddr), 									//	input		[ASIZE-1:0]											raddr,
		.dout											(dp2_rdata) 									//	output	reg	[DSIZE-1:0]  								dout
	);

	// 8	The lower triangle data memory
	assign	dp3_we = tri_rd_d3;
	assign	dp3_wdata = tri_rrdata;

	assign	dp3_re = (tri_rd_d5 & !tri_rd_d6 | sub_oe0) & !dp3_empty;

	sfifo_s1_lram #(
		.DSIZE(DSIZE0),
		.ASIZE(ASIZE0)
	) fifo0 (
		.clk											(aclk),												//	input             											clk,
		.srst											(!aresetn),										//	input             											srst,
		.wr_en										(dp3_we),											//	input             											wr_en,
		.din											(dp3_wdata),									//	input 	[DSIZE-1:0]  										din,
		.full											(dp3_full),										//	output 			         										full,
		.rd_en										(dp3_re),											//	input              											rd_en,
		.dout											(dp3_rdata),									//	output	[DSIZE-1:0] 										dout,
		.empty										(dp3_empty)										//	output 			         										empty
	);

endmodule
