//----------------------------------------------------------------------------------------
// File Name		      : inverse_3x3_core.v
// Author		        	: Yihua Luo
// Description		    : Matrix inversion calculation: inv(A[3,3]) = M[3,3].
// Revision History		:
// Date        	Description
// 2025-05-27 	1.0, Initial release.
//----------------------------------------------------------------------------------------

module inverse_3x3_core (
        input 																	aclk,
        input																		aresetn,
        // Matrix Data In: floating-point type
        input																		mat_set,
        input																		mat_valid,
        output	reg															mat_ready,
        // A
        input		[31:0]													mat_ax0,
        input		[31:0]													mat_ax1,
        // B
        input		[31:0]													mat_bx0,
        input		[31:0]													mat_bx1,
        // C
        input		[31:0]													mat_00,
        input		[31:0]													mat_01,
        input		[31:0]													mat_02,
        // Matrix Data Out: floating-point type
        output																	res_valid,
        output	[31:0]													res_value0
    );


    localparam	DSIZE	= 32;				// Width of FIFO Data
    localparam	ASIZE	= 5;				// Width of RAM Address


    // 1	Floating-point multiplication calculation unit
    wire																				mul_ce0,mul_oe0;
    wire	[31:0]																mul_a0,mul_b0,mul_p0;
    wire																				mul_ce1,mul_oe1;
    wire	[31:0]																mul_a1,mul_b1,mul_p1;
    wire																				mul_ce_2nd;
    wire	[31:0]																mul_a0_2nd,mul_b0_2nd;

    assign	mul_ce0 = mat_valid | mul_ce_2nd;
    assign	mul_ce1 = mat_valid;

    assign	mul_a0 = mul_ce_2nd ? mul_a0_2nd : mat_ax0;
    assign	mul_b0 = mul_ce_2nd ? mul_b0_2nd : mat_bx0;
    assign	mul_a1 = mat_ax1;
    assign	mul_b1 = mat_bx1;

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


    // 2	Multiplication result memory and calculation
    wire																				add_ce0,add_oe0;
    wire	[31:0]																add_a0,add_b0,add_p0;
    wire																				add_ce1,add_oe1;
    wire	[31:0]																add_a1,add_b1,add_p1;

    wire																				dp_we;
    wire	[DSIZE-1:0]														dp_wdata;
    wire																				dp_full;
    wire																				dp_re;
    wire	[DSIZE-1:0]														dp_rdata;
    wire																				dp_empty;

    reg																					det_en;

    reg		[8:0]																	add_idx_i;
    reg		[2:0]																	add_idx_o;
    reg																					mul_2nd;
    reg		[31:0]																mul_p0_d1;
    reg																					add_2nd;

    // Data subtraction
    assign	add_ce0 = mul_oe1;

    assign	add_a0 = mul_p0;
    assign	add_b0 = mul_p1;

    fp_sub_lat11 fp_a0 (
                     .aclk											(aclk),                  			// 	input 	wire 														aclk,
                     .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
                     .s_axis_a_tvalid					(add_ce0),      							// 	input 	wire 														s_axis_a_tvalid,
                     .s_axis_a_tdata						(add_a0),        							// 	input 	wire 	[31:0] 										s_axis_a_tdata,
                     .s_axis_b_tvalid					(add_ce0),       							// 	input 	wire 														s_axis_b_tvalid,
                     .s_axis_b_tdata						(add_b0),       							// 	input 	wire 	[31:0] 										s_axis_b_tdata,
                     .m_axis_result_tvalid			(add_oe0),  									// 	output	wire 														m_axis_result_tvalid,
                     .m_axis_result_tdata			(add_p0)    									//	output	wire	[31:0] 										m_axis_result_tdata
                 );

    // FIFO memory
    assign	dp_we = add_oe0 & !dp_full;
    assign	dp_wdata = add_p0;

    assign	dp_re = det_en & !dp_empty;

    sfifo_s1_lram #(
                      .DSIZE(DSIZE),
                      .ASIZE(ASIZE)
                  ) fifo (
                      .clk											(aclk),												//	input             											clk,
                      .srst											(!aresetn),										//	input             											srst,
                      .wr_en										(dp_we),											//	input             											wr_en,
                      .din											(dp_wdata),										//	input 	[DSIZE-1:0]  										din,
                      .full											(dp_full),										//	output 			         										full,
                      .rd_en										(dp_re),											//	input              											rd_en,
                      .dout											(dp_rdata),										//	output	[DSIZE-1:0] 										dout,
                      .empty										(dp_empty)										//	output 			         										empty
                  );

    // Second multiplication
    always @(posedge aclk) begin
        if(!aresetn)
            add_idx_i <= 9'b000000001;
        else if(mat_set)
            add_idx_i <= 9'b000000001;
        else if(add_oe0)
            add_idx_i <= {add_idx_i[7:0],add_idx_i[8]};
    end

	// 减法器输出的第 0 3 6 项可用于计算行列式
    assign	mul_ce_2nd = add_oe0 & (add_idx_i[0] | add_idx_i[3] | add_idx_i[6]);
    assign	mul_a0_2nd = add_idx_i[0] ? mat_00 : add_idx_i[3] ? mat_01 : add_idx_i[6] ? mat_02 : 32'd0;
    assign	mul_b0_2nd = (add_idx_i[0] | add_idx_i[6]) ? add_p0 : add_idx_i[3] ? {!add_p0[31],add_p0[30:0]} : 32'd0; //  - + - ;1、3项是-，第2项是+

    always @(posedge aclk) begin
        if(!aresetn)
            mat_ready <= 1'b1;
        else if(mat_valid)
            mat_ready <= 1'b0;
        else if(add_oe0 & add_idx_i[6])
            mat_ready <= 1'b1;
    end

    // First accumulation
    always @(posedge aclk) begin
        if(!aresetn)
            mul_2nd <= 1'b0;
        else if(add_oe0 & add_idx_i[0])
            mul_2nd <= 1'b1;
        else if(mul_oe0 & add_idx_o[2])
            mul_2nd <= 1'b0;
    end

    always @(posedge aclk) begin
        if(!aresetn)
            add_idx_o <= 3'b000;
        else if(add_oe0 & add_idx_i[0])
            add_idx_o <= 3'b001;
        else if(mul_oe0 & mul_2nd)
            add_idx_o <= {add_idx_o[1:0],1'b0};
    end

    always @(posedge aclk) begin
        if(mul_oe0 & mul_2nd & (add_idx_o[0] | add_idx_o[2]))
            mul_p0_d1 <= mul_p0;
    end

    // Second accumulation
    always @(posedge aclk) begin
        if(!aresetn)
            add_2nd <= 1'b0;
        else if(!add_2nd & add_oe1)
            add_2nd <= 1'b1;
        else if( add_2nd & add_oe1)
            add_2nd <= 1'b0;
    end

    assign	add_ce1 = mul_oe0 & mul_2nd & add_idx_o[1] | !add_2nd & add_oe1;

    assign	add_a1 = mul_p0_d1;
    assign	add_b1 = mul_oe0 & mul_2nd & add_idx_o[1] ? {!mul_p0[31],mul_p0[30:0]} : add_p1;	// Reverse the sign bit, convert subtraction to addition

    fp_add_lat11 fp_a1 (
                     .aclk											(aclk),                  			// 	input 	wire 														aclk,
                     .aresetn									(aresetn),              			// 	input 	wire 														aresetn,
                     .s_axis_a_tvalid					(add_ce1),      							// 	input 	wire 														s_axis_a_tvalid,
                     .s_axis_a_tdata						(add_a1),        							// 	input 	wire 	[31:0] 										s_axis_a_tdata,
                     .s_axis_b_tvalid					(add_ce1),       							// 	input 	wire 														s_axis_b_tvalid,
                     .s_axis_b_tdata						(add_b1),       							// 	input 	wire 	[31:0] 										s_axis_b_tdata,
                     .m_axis_result_tvalid			(add_oe1),  									// 	output	wire 														m_axis_result_tvalid,
                     .m_axis_result_tdata			(add_p1)    									//	output	wire	[31:0] 										m_axis_result_tdata
                 );


    // 3	Matrix division
    reg		[31:0]																det;
    reg		[3:0]																	det_cnt;
    wire																				div_ce0,div_oe0;
    wire	[31:0]																div_a0,div_b0,div_p0;

    always @(posedge aclk) begin
        if(add_2nd & add_oe1)
            det <= add_p1;
    end

    always @(posedge aclk) begin
        if(!aresetn)
            det_en <= 1'b0;
        else if(add_2nd & add_oe1)
            det_en <= 1'b1;
        else if(det_cnt == 4'd8)
            det_en <= 1'b0;
    end

    always @(posedge aclk) begin
        if(!aresetn)
            det_cnt <= 4'd0;
        else if(det_en)
            det_cnt <= det_cnt + 1'b1;
        else
            det_cnt <= 4'd0;
    end

    assign	div_ce0 = det_en;
    assign	div_a0 = dp_rdata;
    assign	div_b0 = det;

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


    // 5	Matrix result output
    assign	res_valid  = div_oe0;
    assign	res_value0 = div_p0;

endmodule
