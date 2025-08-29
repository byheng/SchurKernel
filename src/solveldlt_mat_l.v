//----------------------------------------------------------------------------------------
// File Name		      : solveldlt_mat_l.v
// Author		        	: Yihua Luo
// Description		    : LDLT decomposition method for solving symmetric linear systems of equations: A = L * D * L^T.
// Revision History		: 
// Date        	Description
// 2025-06-03 	1.0, Initial release.
//----------------------------------------------------------------------------------------

module solveldlt_mat_l (
		input 																	aclk,
		input																		aresetn,
		// Equations parameters
		input																		mat_par,
		input		[5:0]														mat_dim,										// n-2
		input		[5:0]														mat_dim_n,									// n
		// Matrix Data In: arrange inputs by column, (m00,m10,...,mk0), (m01,m11,...,mk1),..., (m0j,m1j,...,mkj) 
		input																		mat_have,
		output																	mat_ready,
		input																		mat_valid,
		input																		mat_sof,										// Start of frame: one clock cycle earlier than the first data
		input																		mat_last,										// The last data in each column
		input		[31:0]													mat_data,
		// LDLT Matrix Decomposition Out: floating-point type
		output																	mat_dec_done,
		output	reg															tri_addr_data,
		output	reg	[5:0]												tri_addr,
		output	reg	[21:0]											tri_data,
		input																		tri_need,
		output																	tri_ready,
		input																		tri_rreq0,
		input		[10:0]													tri_rraddr0,
		output	[31:0]													tri_rrdata0,
		input																		tri_rreq1,
		input		[10:0]													tri_rraddr1,
		output	[31:0]													tri_rrdata1,
		output	reg															dia_valid,
		output	reg	[31:0]											dia_value
);


	localparam	DSIZE0	= 22;								// Width of RAM Data
	localparam	ASIZE0	= 6;								// Width of RAM Address
	localparam	NSIZE0 	= 1 << ASIZE0;			// Depth of RAM

	localparam	DSIZE1	= 32;								// Width of RAM Data
	localparam	ASIZE1	= 6;								// Width of RAM Address
	localparam	NSIZE1 	= 1 << ASIZE1;			// Depth of RAM

	localparam	DSIZE2	= 32;								// Width of RAM Data
	localparam	ASIZE2	= 11;								// Width of RAM Address
	localparam	NSIZE2 	= 1 << ASIZE2;			// Depth of RAM

	localparam	LDLT_IDLE 					= 3'h0;
	localparam 	LDLT_PUSH_DATA			= 3'h1;
	localparam 	LDLT_SAVE_DATA			= 3'h2;
	localparam 	LDLT_CALC_1STC_S0		= 3'h3;
	localparam 	LDLT_CALC_1STC_S1		= 3'h4;
	localparam 	LDLT_CALC_MCOL_S0		= 3'h5;
	localparam 	LDLT_CALC_MCOL_S1		= 3'h6;


	// Internal register and wire declarations
		// Matrix data address ram
	wire																				dp0_we;
	reg		[5:0] 																dp0_waddr;
	wire	[21:0] 																dp0_wdata;
	wire																				dp0_re;
	wire	[5:0] 																dp0_raddr;
	wire	[21:0] 																dp0_rdata;
		// Matrix diagonal data ram
	wire																				dp1_we;
	wire	[5:0] 																dp1_waddr;
	wire	[31:0] 																dp1_wdata;
	wire																				dp1_re;
	wire	[5:0] 																dp1_raddr;
	wire	[31:0] 																dp1_rdata;
		// Lower triangle data ram
	wire																				dp2_we;
	wire	[10:0] 																dp2_waddr;
	wire	[31:0] 																dp2_wdata;
	wire																				dp2_re;
	wire	[10:0] 																dp2_raddr;
	wire	[31:0] 																dp2_rdata;
		// Iterative computation data ram
	wire																				dp3_we;
	wire	[31:0] 																dp3_wdata;
	wire																				dp3_full;
	wire																				dp3_re;
	wire	[31:0] 																dp3_rdata;
	wire																				dp3_empty;

  wire																				mul_oe1_re;
	wire																				sub_ce1,sub_oe1;
	wire	[31:0]																sub_a1,sub_b1,sub_p1;


	// 1	LDLT matrix decomposition control
  wire																				col_calc_cmptd;
  reg		[2:0]                    							ldlt_cstate;
  reg  	[2:0]                    							ldlt_nstate;
	wire																				ldlt_1stc,ldlt_mcol;
  reg		[5:0]																	column_addr;		// j
  reg		[5:0]																	offset_addr;		// n
  reg		[5:0]																	initial_addr;		// k
  wire																				calc_next;
  reg																					calc_last;
  reg																					mat_last_d1;
  reg																					col_1st_done;
  wire																				col_ini_step0;
  reg																					col_ini_step1,col_ini_step2;
  wire																				col_ope_step0;
  reg																					col_ope_step1;
  reg																					tri_inicol_ren,tri_inicol_ren_d1;
  reg																					tri_midcol_ren,tri_midcol_ren_d1,tri_midcol_ren_d2,tri_midcol_ren_d3,tri_midcol_ren_d4;
  reg		[10:0]																tri_raddr,tri_raddr_end;
  wire																				tri_wrback_ren;
  reg		[10:0]																tri_wrback_addr;
	reg		[31:0]																dia_curcol,dia_nxtcol,dia_midcol;
	reg		[31:0]																tri_midcol;
	reg		[5:0]																	mat_dec_cnt;

	assign	ldlt_1stc = ldlt_cstate == LDLT_CALC_1STC_S0;
	assign	ldlt_mcol = ldlt_cstate == LDLT_CALC_MCOL_S0;

		// Lower triangle and diagonal data address calculation
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	column_addr <= 6'd0;
	  else if(mat_sof)
	  	column_addr <= 6'd0;
	  else if(col_calc_cmptd)
	  	column_addr <= column_addr + 1'b1;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	offset_addr <= 6'd0;
	  else if(mat_sof)
	  	offset_addr <= 6'd0;
	  else if(ldlt_mcol)
	  	offset_addr <= column_addr - 1'b1;
		else if(calc_next)
	  	offset_addr <= offset_addr - 1'b1;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	initial_addr <= 6'd0;
	  else if(col_ini_step0)
	  	initial_addr <= 6'd0;
	  else if(calc_next)
	  	initial_addr <= initial_addr + 1'b1;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	calc_last <= 1'b0;
	  else if(mul_oe1_re && (offset_addr == 6'd0))
	  	calc_last <= 1'b1;
	  else if(col_calc_cmptd)
	  	calc_last <= 1'b0;
	end

		// Initialize iterative calculation address and data
	assign	col_ini_step0 = ldlt_1stc | ldlt_mcol;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	col_1st_done <= 1'b0;
	  else if(mat_sof)
	  	col_1st_done <= 1'b1;
	  else if(col_calc_cmptd)
	  	col_1st_done <= 1'b0;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  begin
	  	mat_last_d1 	<= 1'b0;
	  	col_ini_step1 <= 1'b0;
	  	col_ini_step2 <= 1'b0;
	  end
	  else
	  begin
	  	mat_last_d1 	<= mat_last;
	  	col_ini_step1 <= col_ini_step0;
	  	col_ini_step2 <= col_ini_step1;
	  end
	end

		// The first column and other columns data processing flag
	assign	col_ope_step0 = !tri_inicol_ren & tri_inicol_ren_d1 | calc_next;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	col_ope_step1 <= 1'b0;
	  else
	  	col_ope_step1 <= col_ope_step0;
	end

		// The initial value of the current column: L(i, j) = A(i, j)
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	tri_inicol_ren <= 1'b0;
	  else if(col_ini_step1)
	  	tri_inicol_ren <= 1'b1;
	  else if(tri_inicol_ren && (tri_raddr == tri_raddr_end))
	  	tri_inicol_ren <= 1'b0;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	tri_inicol_ren_d1 <= 1'b0;
	  else
	  	tri_inicol_ren_d1 <= tri_inicol_ren;
	end

		// The values of the previously completed columns: L(i, k) * D(k) * L(j, k)
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	tri_midcol_ren <= 1'b0;
	  else if(col_ope_step1)
	  	tri_midcol_ren <= 1'b1;
	  else if(tri_midcol_ren && (tri_raddr == tri_raddr_end))
	  	tri_midcol_ren <= 1'b0;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  begin
	  	tri_midcol_ren_d1 <= 1'b0;
	  	tri_midcol_ren_d2 <= 1'b0;
	  	tri_midcol_ren_d3 <= 1'b0;
	  	tri_midcol_ren_d4 <= 1'b0;
	  end
	  else
	  begin
	  	tri_midcol_ren_d1 <= tri_midcol_ren;
	  	tri_midcol_ren_d2 <= tri_midcol_ren_d1;
	  	tri_midcol_ren_d3 <= tri_midcol_ren_d2;
	  	tri_midcol_ren_d4 <= tri_midcol_ren_d3;
	  end
	end

		// Columns address
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	tri_raddr <= 11'd0;
	  else if(col_ini_step1 | col_ope_step1)
	  	tri_raddr <= dp0_rdata[10:0] + {5'd0,offset_addr};
	  else if(tri_inicol_ren | tri_midcol_ren)
	  	tri_raddr <= tri_raddr + 1'b1;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	tri_raddr_end <= 11'd0;
	  else if(col_ini_step1 | col_ope_step1)
	  	tri_raddr_end <= dp0_rdata[21:11];
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	tri_wrback_addr <= 11'd0;
	  else if(col_ini_step1)
	  	tri_wrback_addr <= dp0_rdata[10:0];
	  else if(tri_wrback_ren)
	  	tri_wrback_addr <= tri_wrback_addr + 1'b1;
	end

		// Diagonal and lower triangle data register
	always @(posedge aclk)
	begin
	  if(col_ini_step1)
	  	dia_curcol <= dp1_rdata;									// D(j): L(i, j) /= D(j)

		if(col_ini_step2)
	  	dia_nxtcol <= dp1_rdata;									// D(j+1): D(i) = A(i, i)
	  else if(sub_oe1)
	  	dia_nxtcol <= sub_p1;

		if(col_ope_step1)
			dia_midcol <= dp1_rdata;									// D(k): L(i, j) -= L(i, k) * D(k) * L(j, k)

		if(tri_midcol_ren_d1 & !tri_midcol_ren_d2)	// L(j, k)
			tri_midcol <= dp2_rdata;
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
					ldlt_nstate = LDLT_PUSH_DATA;
				else if(mat_have)
				  ldlt_nstate = LDLT_SAVE_DATA;
				else
				  ldlt_nstate = LDLT_IDLE;
      end
      LDLT_PUSH_DATA :
      begin
      	if(!tri_need)
      		ldlt_nstate = LDLT_IDLE;
				else
					ldlt_nstate = LDLT_PUSH_DATA;
      end
      LDLT_SAVE_DATA :
      begin
      	if(mat_last_d1 & col_1st_done)
      		ldlt_nstate = LDLT_CALC_1STC_S0;
      	else if(mat_last_d1 & !col_1st_done)
      		ldlt_nstate = LDLT_CALC_MCOL_S0;
				else
					ldlt_nstate = LDLT_SAVE_DATA;
      end
      LDLT_CALC_1STC_S0 :
				  ldlt_nstate = LDLT_CALC_1STC_S1;
      LDLT_CALC_1STC_S1 :
      begin
      	if(col_calc_cmptd)
      		ldlt_nstate = LDLT_IDLE;
				else
					ldlt_nstate = LDLT_CALC_1STC_S1;
      end
      LDLT_CALC_MCOL_S0 :
				  ldlt_nstate = LDLT_CALC_MCOL_S1;
      LDLT_CALC_MCOL_S1 :
      begin
      	if(col_calc_cmptd)
      		ldlt_nstate = LDLT_IDLE;
				else
					ldlt_nstate = LDLT_CALC_MCOL_S1;
      end
      default : ldlt_nstate = LDLT_IDLE;
		endcase
	end

	assign	mat_ready = ldlt_cstate == LDLT_SAVE_DATA;
	assign	tri_ready = ldlt_cstate == LDLT_PUSH_DATA;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	mat_dec_cnt <= 6'd0;
	  else if(mat_sof)
	  	mat_dec_cnt <= 6'd0;
	  else if(col_calc_cmptd)
	  	mat_dec_cnt <= mat_dec_cnt + 1'b1;
	end

	assign	mat_dec_done = mat_dec_cnt == mat_dim_n;


	// 2	Lower triangle data calculation step: L(i, k) * D(k)
	wire																				mul_ce0,mul_oe0;
	wire	[31:0]																mul_a0,mul_b0,mul_p0;

	assign	mul_ce0 = tri_midcol_ren_d1 & tri_midcol_ren_d2;
	assign	mul_a0 = dp2_rdata;
	assign	mul_b0 = dia_midcol;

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


	// 3	Lower triangle data calculation step: L(i, k) * D(k) * L(j, k)
	wire																				mul_ce1,mul_oe1;
	wire	[31:0]																mul_a1,mul_b1,mul_p1;
	reg																					mul_oe1_d1;

	assign	mul_ce1 = mul_oe0;
	assign	mul_a1 = mul_p0;
	assign	mul_b1 = tri_midcol;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	mul_oe1_d1 <= 1'b0;
	  else
	  	mul_oe1_d1 <= mul_oe1;
	end

	assign	mul_oe1_re = mul_oe1 & !mul_oe1_d1;

	fp_mul_lat8 fp_m1 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce1),      							// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_a1),        							// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce1),       							// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_b1),       							// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe1),  									// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_p1)    									//	output	wire	[31:0] 										m_axis_result_tdata
	);


	// 4	Lower triangle data calculation step: L(i, j) = L(i, j) - L(i, k) * D(k) * L(j, k)
	wire																				sub_ce0,sub_oe0;
	wire	[31:0]																sub_a0,sub_b0,sub_p0;
	reg																					sub_oe0_d1;

		// L(i, j) accumulation
	assign	sub_ce0 = mul_oe1;
	assign	sub_a0 = dp3_rdata;
	assign	sub_b0 = mul_p1;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	sub_oe0_d1 <= 1'b0;
	  else
	  	sub_oe0_d1 <= sub_oe0;
	end

	assign	calc_next = !sub_oe0 & sub_oe0_d1 & !calc_last;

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

		// Iterative computation data caching
	assign	dp3_we = (tri_inicol_ren_d1 | !calc_last & sub_oe0) & !dp3_full;
	assign	dp3_wdata = tri_inicol_ren_d1 ? dp2_rdata : sub_p0;	// L(i, j)

	assign	dp3_re = (col_1st_done | mul_oe1) & !dp3_empty;

	sfifo_s1_lram #(
		.DSIZE(DSIZE1),
		.ASIZE(ASIZE1)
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


	// 5	Lower triangle data calculation step: L(i, j) = L(i, j) / D(j)
	wire																				div_ce0,div_oe0;
	wire	[31:0]																div_a0,div_b0,div_p0;

	assign	div_ce0 = dp3_re & col_1st_done | calc_last & sub_oe0;
	assign	div_a0 = dp3_re & col_1st_done ? dp3_rdata : sub_p0;
	assign	div_b0 = dia_curcol;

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

	// 6	Diagonal data calculation step: D(i) = D(i) - L(i, k) * D(k) * L(i, k)
	reg																					div_oe0_d1,div_oe0_d2;
	reg		[31:0]																tri_mid_res;

	reg																					mul_twice;
	wire																				mul_ce2,mul_oe2;
	wire	[31:0]																mul_a2,mul_b2,mul_p2;

		// L(i, k) * D(k) * L(i, k)
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  begin
	  	div_oe0_d1 <= 1'b0;
	  	div_oe0_d2 <= 1'b0;
	  end
	  else
	  begin
	  	div_oe0_d1 <= div_oe0;
	  	div_oe0_d2 <= div_oe0_d1;
	  end
	end

	assign	tri_wrback_ren = div_oe0;

		// Keep L(i, k) (the second L(i, j) data) for D(i) calculation: D(i) -= L(i, k) * D(k) * L(i, k)
	always @(posedge aclk)
	begin
	  if(div_oe0 & !div_oe0_d1)
	  	tri_mid_res <= div_p0;
	  else if(tri_midcol_ren_d2 & !tri_midcol_ren_d3)
	  	tri_mid_res <= dp2_rdata;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	mul_twice <= 1'b0;
	  else if(mat_sof)
	  	mul_twice <= 1'b0;
	  else if(mul_oe2)
	  	mul_twice <= mul_twice + 1'b1;
	end

	assign	mul_ce2 = div_oe0_d1 & !div_oe0_d2 | tri_midcol_ren_d3 & !tri_midcol_ren_d4 | mul_oe2 & !mul_twice;
	assign	mul_a2 = tri_mid_res;
	assign	mul_b2 = div_oe0_d1 & !div_oe0_d2 ? dia_curcol : tri_midcol_ren_d3 & !tri_midcol_ren_d4 ? dia_midcol : mul_oe2 & !mul_twice ? mul_p2 : 32'd0;

	fp_mul_lat8 fp_m2 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(mul_ce2),      							// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(mul_a2),        							// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(mul_ce2),       							// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(mul_b2),       							// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(mul_oe2),  									// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(mul_p2)    									//	output	wire	[31:0] 										m_axis_result_tdata
	);

		// D(i) = D(i) - L(i, k) * D(k) * L(i, k)
	reg																					sub_last;

	assign	sub_ce1 = mul_oe2 & mul_twice;
	assign	sub_a1 = dia_nxtcol;
	assign	sub_b1 = mul_p2;

	fp_sub_lat11 fp_a1 (
	  .aclk											(aclk),                  			// 	input 	wire 														aclk,
	  .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
	  .s_axis_a_tvalid					(sub_ce1),      							// 	input 	wire 														s_axis_a_tvalid,
	  .s_axis_a_tdata						(sub_a1),        							// 	input 	wire 	[31:0] 										s_axis_a_tdata,
	  .s_axis_b_tvalid					(sub_ce1),       							// 	input 	wire 														s_axis_b_tvalid,
	  .s_axis_b_tdata						(sub_b1),       							// 	input 	wire 	[31:0] 										s_axis_b_tdata,
	  .m_axis_result_tvalid			(sub_oe1),  									// 	output	wire 														m_axis_result_tvalid,
	  .m_axis_result_tdata			(sub_p1)    									//	output	wire	[31:0] 										m_axis_result_tdata
	);

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	sub_last <= 1'b0;
	  else if(div_oe0_d1 & !div_oe0_d2)
	  	sub_last <= 1'b1;
	  else if(col_calc_cmptd)
	  	sub_last <= 1'b0;
	end

	assign	col_calc_cmptd = sub_last & sub_oe1;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dia_valid <= 1'b0;
	  else
	  	dia_valid <= col_calc_cmptd;
	end

	always @(posedge aclk)
	begin
	  if(col_calc_cmptd)
	  	dia_value <= sub_p1;
	end


	// 7	Matrix data ram address process
	reg																					addr_proc;
	reg																					addr_oe;
	reg		[5:0]																	addr_inc;
	reg		[10:0]																addr_ini,addr_end;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	addr_proc <= 1'b0;
	  else if(mat_par)
	  	addr_proc <= 1'b1;
	  else if(addr_proc && !addr_oe && (addr_inc == 6'd0))
	  	addr_proc <= 1'b0;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	addr_oe <= 1'b0;
	  else if(addr_proc)
	  	addr_oe <= addr_oe + 1'b1;
	  else
	  	addr_oe <= 1'b0;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	addr_inc <= 6'd0;
	  else if(mat_par)
	  	addr_inc <= mat_dim;
	  else if(addr_proc & addr_oe)
	  	addr_inc <= addr_inc - 1'b1;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	addr_ini <= 11'd0;
	  else if(mat_par)
	  	addr_ini <= 11'd0;
	  else if(addr_proc & addr_oe)
	  	addr_ini <= addr_end + 1'b1;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	addr_end <= 11'd0;
	  else if(mat_par)
	  	addr_end <= mat_dim;
	  else if(addr_proc & addr_oe)
	  	addr_end <= addr_end + addr_inc;
	end

	assign	dp0_we = addr_proc & !addr_oe;
	assign	dp0_wdata = {addr_end,addr_ini};

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp0_waddr <= 6'd0;
	  else if(mat_par)
	  	dp0_waddr <= 6'd0;
	  else if(dp0_we)
	  	dp0_waddr <= dp0_waddr + 1'b1;
	end

	assign	dp0_re = col_ini_step0 | col_ope_step0;
	assign	dp0_raddr = col_ini_step0 ? column_addr : initial_addr;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	tri_addr_data <= 1'b0;
	  else
	  	tri_addr_data <= dp0_we;
	end

	always @(posedge aclk)
	begin
	  if(dp0_we)
	  begin
	  	tri_addr <= dp0_waddr;
	  	tri_data <= dp0_wdata;
	  end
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


	// 8	Matrix data memory
	reg		[5:0] 																data_location;
	reg		[5:0]																	data_in_cnt;
	wire																				data_dia_en;
	reg																					data_tri_en;

	reg		[5:0] 																dp1_wcnt;

		// The diagonal and lower triangle data extraction of a matrix
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	data_location <= 6'h3f;
	  else if(mat_sof)
	  	data_location <= 6'd0;
	  else if(mat_last)
	  	data_location <= data_location + 1'b1;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	data_in_cnt <= 6'd0;
	  else if(mat_last)
	  	data_in_cnt <= 6'd0;
	  else if(mat_valid)
	  	data_in_cnt <= data_in_cnt + 1'b1;
	end

	assign	data_dia_en = mat_valid && (data_in_cnt == data_location);

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	data_tri_en <= 1'b0;
	  else if(mat_last)
	  	data_tri_en <= 1'b0;
	  else if(data_dia_en)
	  	data_tri_en <= 1'b1;
	end

		// The Data on the diagonal of a matrix
	assign	dp1_we = data_dia_en | col_calc_cmptd;
	assign	dp1_wdata = data_dia_en ? mat_data : sub_p1;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp1_wcnt <= 6'd0;
	  else if(mat_sof)
	  	dp1_wcnt <= 6'd0;
	  else if(data_dia_en)
	  	dp1_wcnt <= dp1_wcnt + 1'b1;
	end

	assign	dp1_waddr = data_dia_en ? dp1_wcnt : column_addr + 1'b1;

	assign	dp1_re = col_ini_step0 | col_ini_step1 | col_ope_step0;
	assign	dp1_raddr = col_ini_step0 ? column_addr : col_ini_step1 ? column_addr + 1'b1 : initial_addr;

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

		// The lower triangle data of the matrix
	reg		[10:0] 																dp2_waddr_di;

	assign	dp2_we    = data_tri_en & mat_valid | tri_wrback_ren;
	assign	dp2_waddr = data_tri_en & mat_valid ? dp2_waddr_di : tri_wrback_addr;
	assign	dp2_wdata = data_tri_en & mat_valid ? mat_data : div_p0;

	assign	dp2_re    = tri_rreq0 | tri_rreq1 | tri_inicol_ren | tri_midcol_ren;
	assign	dp2_raddr = tri_rreq0 ? tri_rraddr0 : tri_rreq1 ? tri_rraddr1 : tri_raddr;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	dp2_waddr_di <= 11'd0;
	  else if(mat_sof)
	  	dp2_waddr_di <= 11'd0;
	  else if(data_tri_en & mat_valid)
	  	dp2_waddr_di <= dp2_waddr_di + 1'b1;
	end

	assign	tri_rrdata0 = dp2_rdata;
	assign	tri_rrdata1 = dp2_rdata;

	blkram_syn #(
		.NSIZE(NSIZE2),
		.DSIZE(DSIZE2),
		.ASIZE(ASIZE2)
	) ram2 (
		.clk											(aclk),												//	input             											clk,
		.wen											(dp2_we),											//	input																		wen,
		.waddr										(dp2_waddr),									//	input		[ASIZE-1:0]											waddr,
		.din											(dp2_wdata),									//	input 	[DSIZE-1:0]  										din,
		.ren											(dp2_re),											//	input																		ren,
		.raddr										(dp2_raddr), 									//	input		[ASIZE-1:0]											raddr,
		.dout											(dp2_rdata) 									//	output	reg	[DSIZE-1:0]  								dout
	);

endmodule
