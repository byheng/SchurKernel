//----------------------------------------------------------------------------------------
// File Name		      : solveldlt_mat_x.v
// Author		        	: Yihua Luo
// Description		    : LDLT decomposition method for solving symmetric linear systems of equations: L^T * x = z.
// Revision History		: 
// Date        	Description
// 2025-06-03 	1.0, Initial release.
//----------------------------------------------------------------------------------------

module solveldlt_mat_x (
		input 																	aclk,
		input																		aresetn,
		// Equations parameters
		input		[5:0]														mat_dim,										// n-2
		input		[5:0]														mat_dim_m,									// n-1
		input		[5:0]														mat_dim_n,									// n
		// Vector Data In
		input																		zi_valid,
		input																		zi_sof,
		input																		zi_last,
		input		[31:0]													zi_data,
		// Matrix Data Address In
		input																		tri_addr_data,
		input		[5:0]														tri_addr,
		input		[21:0]													tri_data,
		// LDLT Matrix Decomposition Data In
		output																	tri_rreq,
		output	[10:0]													tri_rraddr,
		input		[31:0]													tri_rrdata,
		// LDLT Linear Equation Solution Vector Out: floating-point type
		output	reg															xi_valid,
		output																	xi_last,
		output	reg	[5:0]												xi_addr,
		output	reg	[31:0]											xi_data
);


	localparam	DSIZE0	= 32;								// Width of RAM Data
	localparam	ASIZE0	= 6;								// Width of RAM Address
	localparam	NSIZE0 	= 1 << ASIZE0;			// Depth of RAM

	localparam	DSIZE1	= 22;								// Width of RAM Data
	localparam	ASIZE1	= 6;								// Width of RAM Address
	localparam	NSIZE1 	= 1 << ASIZE1;			// Depth of RAM

	localparam	LDLT_IDLE 					= 2'h0;
	localparam 	LDLT_CALC_VEC_S0		= 2'h1;
	localparam 	LDLT_CALC_VEC_S1		= 2'h2;


	// Internal register and wire declarations
		// Vector data z and x ram
	wire																				dp0_we;
	wire	[5:0] 																dp0_waddr;
	wire	[31:0] 																dp0_wdata;
	wire																				dp0_re;
	wire	[5:0] 																dp0_raddr;
	wire	[31:0] 																dp0_rdata;
		// Matrix data address ram
	wire																				dp1_we;
	wire	[5:0] 																dp1_waddr;
	wire	[21:0] 																dp1_wdata;
	wire																				dp1_re;
	wire	[5:0] 																dp1_raddr;
	wire	[21:0] 																dp1_rdata;
		// Vector data x ram
	wire																				dp2_we;
	wire	[31:0] 																dp2_wdata;
	wire																				dp2_full;
	wire																				dp2_re;
	wire	[31:0] 																dp2_rdata;
	wire																				dp2_empty;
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
	reg																					solve_work;
	reg		[5:0]																	vec_xi_cnt;
  reg		[5:0]																	vec_xi_addr;
  wire																				vec_ini_step0;
  reg																					vec_ini_step1,vec_ini_step2;
	reg		[31:0]																x_curval;
  reg																					tri_rd,tri_rd_d1,tri_rd_d2,tri_rd_d3,tri_rd_d4;
  reg		[10:0]																tri_raddr,tri_raddr_end;
  reg		[1:0]                    							ldlt_cstate;
  reg  	[1:0]                    							ldlt_nstate;
  reg																					calc_last;

		// Linear equation solving work and control
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	solve_work <= 1'b0;
	  else if(zi_last)
	  	solve_work <= 1'b1;
	  else if(xi_last)
	  	solve_work <= 1'b0;
	end

	assign	vec_ini_step0 = ldlt_cstate == LDLT_CALC_VEC_S0;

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
	  	vec_xi_cnt <= 6'd0;
	  else if(zi_sof)
	  	vec_xi_cnt <= mat_dim;
	  else if(vec_calc_cmptd)
	  	vec_xi_cnt <= vec_xi_cnt - 1'b1;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	vec_xi_addr <= 6'd0;
	  else if(vec_ini_step0)
	  	vec_xi_addr <= vec_xi_cnt;
	  else if(tri_rd)
	  	vec_xi_addr <= vec_xi_addr + 1'b1;
	end

		// Vector data x register
	always @(posedge aclk)
	begin
	  if(vec_ini_step2)
	  	x_curval <= dp0_rdata;										// x(i): x(i) = z(i)
	  else if(sub_oe0)
	  	x_curval <= sub_p0;												// x(i) -= L(j, i) * x(j)
	end

		// Lower triangle data columns address L(j, i):  x(i) -= L(j, i) * x(j)
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	tri_rd <= 1'b0;
	  else if(vec_ini_step2)
	  	tri_rd <= 1'b1;
	  else if(tri_rd && (tri_raddr == tri_raddr_end))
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
	  end
	  else
	  begin
	  	tri_rd_d1 <= tri_rd;
	  	tri_rd_d2 <= tri_rd_d1;
	  	tri_rd_d3 <= tri_rd_d2;
	  	tri_rd_d4 <= tri_rd_d3;
	  end
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	tri_raddr <= 11'd0;
	  else if(vec_ini_step2)
	  	tri_raddr <= dp1_rdata[10:0];
	  else if(tri_rd)
	  	tri_raddr <= tri_raddr + 1'b1;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	tri_raddr_end <= 11'd0;
	  else if(vec_ini_step2)
	  	tri_raddr_end <= dp1_rdata[21:11];
	end

	assign	tri_rreq = tri_rd;
	assign	tri_rraddr = tri_raddr;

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
				if(solve_work)
					ldlt_nstate = LDLT_CALC_VEC_S0;
				else
				  ldlt_nstate = LDLT_IDLE;
      end
      LDLT_CALC_VEC_S0 :
				  ldlt_nstate = LDLT_CALC_VEC_S1;
      LDLT_CALC_VEC_S1 :
      begin
      	if(vec_calc_cmptd)
      		ldlt_nstate = LDLT_IDLE;
				else
					ldlt_nstate = LDLT_CALC_VEC_S1;
      end
      default : ldlt_nstate = LDLT_IDLE;
		endcase
	end


	// 2	Solving linear equations calculation step: L(j, i) * x(j)
	wire																				mul_ce0,mul_oe0;
	wire	[31:0]																mul_a0,mul_b0,mul_p0;

	assign	mul_ce0 = dp2_re;
	assign	mul_a0 = dp3_rdata;
	assign	mul_b0 = dp2_rdata;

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

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	calc_last <= 1'b0;
	  else if(mul_oe0 & dp2_empty)
	  	calc_last <= 1'b1;
	  else if(vec_calc_cmptd)
	  	calc_last <= 1'b0;
	end


	// 3	Solving linear equations calculation step: x(i) = x(i) - L(j, i) * x(j)
	reg		[5:0]																	vec_calc_cnt;
	reg																					vec_sof_latch;

	assign	sub_ce0 = mul_oe0;
	assign	sub_a0 = x_curval;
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

	assign	vec_calc_cmptd = calc_last & sub_oe0;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	vec_calc_cnt <= 6'd0;
	  else if(zi_sof)
	  	vec_calc_cnt <= 6'd0;
	  else if(vec_calc_cmptd)
	  	vec_calc_cnt <= vec_calc_cnt + 1'b1;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	vec_sof_latch <= 1'b0;
	  else if(zi_sof)
	  	vec_sof_latch <= 1'b1;
	  else if(vec_sof_latch & zi_valid)
	  	vec_sof_latch <= 1'b0;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	xi_valid <= 1'b0;
	  else
	  	xi_valid <= vec_sof_latch & zi_valid | vec_calc_cmptd;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	xi_addr <= 6'd0;
	  else if(zi_sof)
	  	xi_addr <= mat_dim_m;
	  else if(xi_valid)
	  	xi_addr <= xi_addr - 1'b1;
	end

	always @(posedge aclk)
	begin
		if(vec_sof_latch & zi_valid)
			xi_data <= zi_data;
	  else if(vec_calc_cmptd)
	  	xi_data <= sub_p0;
	end

	assign	xi_last = xi_valid && (vec_calc_cnt == mat_dim_n);


	// 4	Vector data z and x memory
	reg		[5:0] 																dp0_waddr_m;

	assign	dp0_we = zi_valid | vec_calc_cmptd;
	assign	dp0_waddr = zi_valid ? dp0_waddr_m : vec_xi_cnt;
	assign	dp0_wdata = zi_valid ? zi_data : sub_p0;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp0_waddr_m <= 6'd0;
	  else if(zi_sof)
	  	dp0_waddr_m <= 6'd0;
	  else if(zi_valid)
	  	dp0_waddr_m <= dp0_waddr_m + 1'b1;
	end

	assign	dp0_re = vec_ini_step1 | tri_rd;
	assign	dp0_raddr = vec_xi_addr;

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


	// 5	Matrix data ram address memory
	assign	dp1_we = tri_addr_data;
	assign	dp1_waddr = tri_addr;
	assign	dp1_wdata = tri_data;

	assign	dp1_re = vec_ini_step1;
	assign	dp1_raddr = vec_xi_cnt;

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


	// 6	Vector data x memory
	assign	dp2_we = tri_rd_d1 & !dp2_full;
	assign	dp2_wdata = dp0_rdata;

	assign	dp2_re = (tri_rd_d3 & !tri_rd_d4 | sub_oe0) & !dp2_empty;

	sfifo_s1_lram #(
		.DSIZE(DSIZE0),
		.ASIZE(ASIZE0)
	) fifo0 (
		.clk											(aclk),												//	input             											clk,
		.srst											(!aresetn),										//	input             											srst,
		.wr_en										(dp2_we),											//	input             											wr_en,
		.din											(dp2_wdata),									//	input 	[DSIZE-1:0]  										din,
		.full											(dp2_full),										//	output 			         										full,
		.rd_en										(dp2_re),											//	input              											rd_en,
		.dout											(dp2_rdata),									//	output	[DSIZE-1:0] 										dout,
		.empty										(dp2_empty)										//	output 			         										empty
	);


	// 7	The lower triangle data memory
	assign	dp3_we = tri_rd_d1 & !dp3_full;
	assign	dp3_wdata = tri_rrdata;

	assign	dp3_re = (tri_rd_d3 & !tri_rd_d4 | sub_oe0) & !dp3_empty;

	sfifo_s1_lram #(
		.DSIZE(DSIZE0),
		.ASIZE(ASIZE0)
	) fifo1 (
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
