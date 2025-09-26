//----------------------------------------------------------------------------------------
// File Name		      : inverse_3x3.v
// Author		        	: Yihua Luo
// Description		    : Matrix inversion calculation: inv(A[3,3]) = M[3,3].
// Revision History		:
// Date        	Description
// 2025-05-28 	1.0, Initial release.
//----------------------------------------------------------------------------------------

module inverse_3x3 (
        input 																	aclk,
        input																		aresetn,
        // Matrix Data In: floating-point type
        input																		mat_set,
        output																	mat_ready,
        input																		mat_en,
        input		[32*9-1:0]											mat_ai,
        // Matrix Data Out: floating-point type, m00,m01,m02,m10,...,m22
        output																	res_valid,
        output																	res_last,
        output	[31:0]													res_value0
    );


    // 1	Matrix data input
    reg		[31:0]																mat_a00,mat_a01,mat_a02;
    reg		[31:0]																mat_a10,mat_a11,mat_a12;
    reg		[31:0]																mat_a20,mat_a21,mat_a22;

    always @(posedge aclk) begin
        if(mat_en) begin
            mat_a00 <= mat_ai[32*1-1:0*32];
            mat_a01 <= mat_ai[32*2-1:1*32];
            mat_a02 <= mat_ai[32*3-1:2*32];
            mat_a10 <= mat_ai[32*4-1:3*32];
            mat_a11 <= mat_ai[32*5-1:4*32];
            mat_a12 <= mat_ai[32*6-1:5*32];
            mat_a20 <= mat_ai[32*7-1:6*32];
            mat_a21 <= mat_ai[32*8-1:7*32];
            mat_a22 <= mat_ai[32*9-1:8*32];
        end
    end


    // 2	Matrix data allocation
    reg					mat_valid;
    reg		[8:0]		mat_mux;
    // A
    wire	[31:0]		mat_ax0;
    wire	[31:0]		mat_ax1;
    // B
    wire	[31:0]		mat_bx0;
    wire	[31:0]		mat_bx1;

    always @(posedge aclk) begin
        if(!aresetn)
            mat_valid <= 1'b0;
        else if(mat_en)
            mat_valid <= 1'b1;
        else if(mat_valid & mat_mux[8])
            mat_valid <= 1'b0;
    end

    always @(posedge aclk) begin
        if(!aresetn)
            mat_mux <= 9'b000000001;
        else if(mat_set)
            mat_mux <= 9'b000000001;
        else if(mat_valid)
            mat_mux <= {mat_mux[7:0],mat_mux[8]};
    end

    assign	mat_ax0 = mat_mux[0] ? mat_a11 : mat_mux[1] ? mat_a02 : mat_mux[2] ? mat_a01 : mat_mux[3] ? mat_a12 : mat_mux[4] ? mat_a00 : mat_mux[5] ? mat_a02 : mat_mux[6] ? mat_a10 : mat_mux[7] ? mat_a01 : mat_mux[8] ? mat_a00 : 32'd0;
    assign	mat_ax1 = mat_mux[0] ? mat_a12 : mat_mux[1] ? mat_a01 : mat_mux[2] ? mat_a02 : mat_mux[3] ? mat_a10 : mat_mux[4] ? mat_a02 : mat_mux[5] ? mat_a00 : mat_mux[6] ? mat_a11 : mat_mux[7] ? mat_a00 : mat_mux[8] ? mat_a01 : 32'd0;

    assign	mat_bx0 = mat_mux[0] ? mat_a22 : mat_mux[1] ? mat_a21 : mat_mux[2] ? mat_a12 : mat_mux[3] ? mat_a20 : mat_mux[4] ? mat_a22 : mat_mux[5] ? mat_a10 : mat_mux[6] ? mat_a21 : mat_mux[7] ? mat_a20 : mat_mux[8] ? mat_a11 : 32'd0;
    assign	mat_bx1 = mat_mux[0] ? mat_a21 : mat_mux[1] ? mat_a22 : mat_mux[2] ? mat_a11 : mat_mux[3] ? mat_a22 : mat_mux[4] ? mat_a20 : mat_mux[5] ? mat_a12 : mat_mux[6] ? mat_a20 : mat_mux[7] ? mat_a21 : mat_mux[8] ? mat_a10 : 32'd0;


    // 3	Matrix calculation and result output

    inverse_3x3_core core (
                         .aclk											(aclk),      									// 	input 			 														aclk,
                         .aresetn									(aresetn),     								// 	input 				 													aresetn,
                         // Matrix Data In: floating-point type
                         .mat_set									(mat_set),										//	input																		mat_set,
                         .mat_valid								(mat_valid),									//	input																		mat_valid,
                         .mat_ready								(mat_ready),									//	output	reg															mat_ready,
                         // A
                         .mat_ax0									(mat_ax0),										//	input		[31:0]													mat_ax0,
                         .mat_ax1									(mat_ax1),										//	input		[31:0]													mat_ax1,
                         // B
                         .mat_bx0									(mat_bx0),										//	input		[31:0]													mat_bx0,
                         .mat_bx1									(mat_bx1),										//	input		[31:0]													mat_bx1,
                         // C
                         .mat_00										(mat_a00),										//	input		[31:0]													mat_00,
                         .mat_01										(mat_a01),										//	input		[31:0]													mat_01,
                         .mat_02										(mat_a02),										//	input		[31:0]													mat_02,
                         // Matrix Data Out: floating-point type
                         .res_valid								(res_valid),									//	output																	res_valid,
                         .res_value0								(res_value0)									//	output	[31:0]													res_value0
                     );

    reg		[3:0]																	mat_cnt;

    always @(posedge aclk) begin
        if(!aresetn)
            mat_cnt <= 4'd0;
        else if(res_valid)
            mat_cnt <= mat_cnt + 1'b1;
        else
            mat_cnt <= 4'd0;
    end

    assign	res_last = res_valid && (mat_cnt == 4'd8);

endmodule
