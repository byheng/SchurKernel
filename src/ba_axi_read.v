//----------------------------------------------------------------------------------------
// File Name		      : ba_axi_read.v
// Author		        	: Yihua Luo
// Description		    : Bundle Adjustment Read Matrix Data by AXI Interface.
// Revision History		: 
// Date        	Description
// 2025-06-17 	1.0, Initial release.
//----------------------------------------------------------------------------------------

module ba_axi_read #(
		parameter AXI_DATA_WIDTH		= 128,		// Width of AXI Data

		parameter AXI_ADDR_WIDTH 		= 32,			// Width of AXI Address

		parameter AXI_BBYTE_WIDTH		= 12,			// Width of Burst Byte

		parameter	AXI_INFO_WIDTH 		= AXI_ADDR_WIDTH + AXI_BBYTE_WIDTH
)
(
		input 																	aclk,
		input																		aresetn,
		// BA Parameters
		input		[3:0]														POSE_NUM,
		input		[10:0]													LANDMARK_NUM,
		// AXI Parameters
		input		[8:0]														AXI_BLEN_R,									// Burst length
		input		[15:0]													MATB_BYTE_NUM,							// B matrix byte number
		input		[19:0]													MATE_BYTE_NUM,							// E matrix byte number
		input		[15:0]													MATC_BYTE_NUM,							// C matrix byte number
		input		[15:0]													VECV_BYTE_NUM,							// V vector byte number
		input		[15:0]													VECW_BYTE_NUM,							// W vector byte number
		input		[31:0]													AXI_ADDR_RD_MATB,						// B matrix read initial address
		input		[31:0]													AXI_ADDR_RD_MATE,						// E matrix read initial address
		input		[31:0]													AXI_ADDR_RD_MATC,						// C matrix read initial address
		input		[31:0]													AXI_ADDR_RD_VECV,						// V vector read initial address
		input		[31:0]													AXI_ADDR_RD_VECW,						// W vector read initial address
		// AXI Control IF
		input																		axi_rd_start,
		output	reg															axi_rd_finish,
		// AXI Read Ports
		output                            			axi_arreq,									// Read data request
		output 	[AXI_INFO_WIDTH-1:0]      			axi_arinfo,									// Read data information
		input			                       				axi_arvalid,								// Read data valid
		input			                       				axi_arlast,									// Read data last, sync with valid
		input  	[AXI_DATA_WIDTH-1:0]   					axi_ardata,									// Read data
		// AXI Data Output
		output 																	mat_c_rvalid,
		output	[287:0]													mat_c_rdata,								// One 3x3 matrix, 9 data per matrix, 32bit per data
		output 	[9:0]														mat_e_rvalid,
		output 																	mat_e_rlast,
		output																	mat_e_reol,
		output	[575:0]													mat_e_rdata,								// One 6x3 matrix, 18 data per matrix, 32bit per data
		output 																	mat_b_rvalid,
		output	[127:0]													mat_b_rdata,								// One 6x6 matrix, 36 data per matrix, 32bit per data
		output 																	vec_v_rvalid,
		output	[127:0]													vec_v_rdata,								// One 6x1 matrix, 6 data per matrix, 32bit per data
		output 																	vec_w_rvalid,
		output	[127:0]													vec_w_rdata									// One 3x1 matrix, 3 data per matrix, 32bit per data
);


	localparam	READ_IDLE				= 4'd0;
	localparam 	READ_START			= 4'd1;
	localparam 	READ_MATRIX_C0	= 4'd2;
	localparam 	READ_MATRIX_C1	= 4'd3;
	localparam 	READ_MATRIX_B0	= 4'd4;
	localparam 	READ_MATRIX_B1	= 4'd5;
	localparam 	READ_VECTOR_V0	= 4'd6;
	localparam 	READ_VECTOR_V1	= 4'd7;
	localparam 	READ_VECTOR_W0	= 4'd8;
	localparam 	READ_VECTOR_W1	= 4'd9;
	localparam 	READ_MATRIX_E0	= 4'd10;
	localparam 	READ_MATRIX_E1	= 4'd11;
	localparam 	READ_FINISH			= 4'd12;


	// 1	Word count calculation for reading
	reg																					rd_start_d1,rd_start_d2,rd_start_d3,rd_start_d4,rd_start_d5;
	wire	[15:0]																add_b,add_e,add_c,add_v,add_w;
	wire	[15:0]																rd_word_adda,rd_word_addb,rd_word_addp;
	reg		[6:0]																	rd_word_b;
	reg		[15:0]																rd_word_e;
	reg		[11:0]																rd_word_c;
	reg		[3:0]																	rd_word_v;
	reg		[9:0]																	rd_word_w;
	reg																					ba_ardone_d1,ba_ardone_d2;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  begin
			rd_start_d1 <= 1'b0;
			rd_start_d2 <= 1'b0;
			rd_start_d3 <= 1'b0;
			rd_start_d4 <= 1'b0;
			rd_start_d5 <= 1'b0;
		end
		else
		begin
		  rd_start_d1 <= axi_rd_start;
			rd_start_d2 <= rd_start_d1;
			rd_start_d3 <= rd_start_d2;
			rd_start_d4 <= rd_start_d3;
			rd_start_d5 <= rd_start_d4;
		end
	end

	assign	add_b = MATB_BYTE_NUM[3:0] != 4'd0 ? 16'd1 : 16'd0;
	assign	add_e = MATE_BYTE_NUM[3:0] != 4'd0 ? 16'd1 : 16'd0;
	assign	add_c = MATC_BYTE_NUM[3:0] != 4'd0 ? 16'd1 : 16'd0;
	assign	add_v = VECV_BYTE_NUM[3:0] != 4'd0 ? 16'd1 : 16'd0;
	assign	add_w = VECW_BYTE_NUM[3:0] != 4'd0 ? 16'd1 : 16'd0;

	assign	rd_word_adda = rd_start_d1 ? {4'd0,MATB_BYTE_NUM[15:4]} : rd_start_d2 ? MATE_BYTE_NUM[19:4] : rd_start_d3 ? {4'd0,MATC_BYTE_NUM[15:4]} : 
												 rd_start_d4 ? {4'd0,VECV_BYTE_NUM[15:4]} : rd_start_d5 ? {4'd0,VECW_BYTE_NUM[15:4]} : 16'd0;
	assign	rd_word_addb = rd_start_d1 ? add_b : rd_start_d2 ? add_e : rd_start_d3 ? add_c : rd_start_d4 ? add_v : rd_start_d5 ? add_w : 16'd0;
	assign	rd_word_addp = rd_word_adda + rd_word_addb;

	always @(posedge aclk)
	begin
	  if(rd_start_d1)
	  	rd_word_b <= rd_word_addp[6:0];

	  if(rd_start_d2)
	  	rd_word_e <= rd_word_addp[15:0];

	  if(rd_start_d3)
	  	rd_word_c <= rd_word_addp[11:0];

	  if(rd_start_d4)
	  	rd_word_v <= rd_word_addp[3:0];

	  if(rd_start_d5)
	  	rd_word_w <= rd_word_addp[9:0];
	end


	// 2	FSM
  reg		[3:0]                    							read_cstate;
  reg  	[3:0]                    							read_nstate;

	always @(posedge aclk)
	begin
	  if(!aresetn)
			read_cstate <= READ_IDLE;
		else
		  read_cstate <= read_nstate;
	end

  always @(*)
	begin
		case(read_cstate)
			READ_IDLE :
			begin
				if(axi_rd_start)
				  read_nstate = READ_START;
				else
				  read_nstate = READ_IDLE;
      end
      READ_START:
			begin
				if(rd_start_d5)
				  read_nstate = READ_MATRIX_C0;
				else
				  read_nstate = READ_START;
      end
      READ_MATRIX_C0:
      		read_nstate = READ_MATRIX_C1;
			READ_MATRIX_C1 :
			begin
				if(ba_ardone_d1)
					read_nstate = READ_MATRIX_B0;
				else
					read_nstate = READ_MATRIX_C1;
      end
      READ_MATRIX_B0 :
      		read_nstate = READ_MATRIX_B1;
      READ_MATRIX_B1 :
			begin
				if(ba_ardone_d1)
				  read_nstate = READ_VECTOR_V0;
				else
				  read_nstate = READ_MATRIX_B1;
      end
      READ_VECTOR_V0 :
      		read_nstate = READ_VECTOR_V1;
      READ_VECTOR_V1 :
			begin
				if(ba_ardone_d1)
				  read_nstate = READ_VECTOR_W0;
				else
				  read_nstate = READ_VECTOR_V1;
      end
      READ_VECTOR_W0 :
      		read_nstate = READ_VECTOR_W1;
      READ_VECTOR_W1 :
			begin
				if(ba_ardone_d1)
				  read_nstate = READ_MATRIX_E0;
				else
				  read_nstate = READ_VECTOR_W1;
      end
      READ_MATRIX_E0:
      		read_nstate = READ_MATRIX_E1;
      READ_MATRIX_E1 :
			begin
				if(ba_ardone_d1)
				  read_nstate = READ_FINISH;
				else
				  read_nstate = READ_MATRIX_E1;
      end
      READ_FINISH :
			begin
				if(ba_ardone_d2)
				  read_nstate = READ_IDLE;
				else
				  read_nstate = READ_FINISH;
      end
      default : read_nstate = READ_IDLE;
		endcase
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	axi_rd_finish <= 1'b0;
	  else
	  	axi_rd_finish <= (read_cstate == READ_FINISH) && ba_ardone_d2;
	end


	// 3	AXI read information
		// Read control
	wire																				rd_done;
	wire																				st_mat_c,st_mat_e,st_mat_b,st_vec_v,st_vec_w;
	wire																				ba_arreq;
	wire																				ba_arresp;
	wire																				ba_ardone;
	reg																					mat_c_read,mat_e_read,mat_b_read,vec_v_read,vec_w_read;

	assign	st_mat_c = read_cstate == READ_MATRIX_C0;
	assign	st_mat_e = read_cstate == READ_MATRIX_E0;
	assign	st_mat_b = read_cstate == READ_MATRIX_B0;
	assign	st_vec_v = read_cstate == READ_VECTOR_V0;
	assign	st_vec_w = read_cstate == READ_VECTOR_W0;

	assign	ba_arreq = st_mat_c | st_mat_e | st_mat_b | st_vec_v | st_vec_w;
	assign	ba_arresp = axi_arlast & !rd_done;
	assign	ba_ardone = axi_arlast &  rd_done;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  begin
	  	ba_ardone_d1 <= 1'b0;
	  	ba_ardone_d2 <= 1'b0;
	  end
	  else
	  begin
	  	ba_ardone_d1 <= ba_ardone;
	  	ba_ardone_d2 <= ba_ardone_d1;
	  end
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	mat_c_read <= 1'b0;
	  else if(st_mat_c)
	  	mat_c_read <= 1'b1;
	  else if(ba_ardone_d1)
	  	mat_c_read <= 1'b0;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	mat_e_read <= 1'b0;
	  else if(st_mat_e)
	  	mat_e_read <= 1'b1;
	  else if(ba_ardone_d1)
	  	mat_e_read <= 1'b0;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	mat_b_read <= 1'b0;
	  else if(st_mat_b)
	  	mat_b_read <= 1'b1;
	  else if(ba_ardone_d1)
	  	mat_b_read <= 1'b0;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	vec_v_read <= 1'b0;
	  else if(st_vec_v)
	  	vec_v_read <= 1'b1;
	  else if(ba_ardone_d1)
	  	vec_v_read <= 1'b0;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	vec_w_read <= 1'b0;
	  else if(st_vec_w)
	  	vec_w_read <= 1'b1;
	  else if(ba_ardone_d1)
	  	vec_w_read <= 1'b0;
	end

		// Burst length
	reg																					rd_tri1,rd_tri2;
	wire	[15:0]																rd_word_mux;
	reg		[15:0]																rd_word;
	wire																				rd_comp;
	wire	[12:0]																rd_blen_mux;
	wire	[12:0]																rd_blen_sub;
	reg		[AXI_BBYTE_WIDTH-1:0]									rd_blen;
	reg		[8:0]																	rd_blen_ad1;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  begin
	  	rd_tri1 <= 1'b0;
	  	rd_tri2 <= 1'b0;
	  end
	  else
	  begin
	  	rd_tri1 <= ba_arreq | ba_arresp;
	  	rd_tri2 <= rd_tri1;
	  end
	end

	assign	rd_word_mux = st_mat_c ? {4'd0,rd_word_c} : st_mat_e ? rd_word_e : st_mat_b ? {9'd0,rd_word_b} : st_vec_v ? {12'd0,rd_word_v} : st_vec_w ? {6'd0,rd_word_w} : 16'd0;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	rd_word <= {16{1'b0}};
	  else if(ba_arreq)
	  	rd_word <= rd_word_mux;
	  else if(rd_tri1)
	  begin
	  	if(rd_comp)
	  		rd_word <= rd_word - AXI_BLEN_R;
	  	else
	  		rd_word <= {16{1'b0}};
		end
	end

	assign	rd_comp = (rd_word >= AXI_BLEN_R) ? 1'b1 : 1'b0;
	assign	rd_done = (rd_word == {16{1'b0}}) ? 1'b1 : 1'b0;

	assign	rd_blen_mux = rd_comp ? {AXI_BLEN_R,4'h0} : {rd_word,4'h0};
	assign	rd_blen_sub = rd_blen_mux - 1'b1;

	always @(posedge aclk)
	begin
	  if(rd_tri1)
	  begin
	  	rd_blen 		<= rd_blen_sub[AXI_BBYTE_WIDTH-1:0];
	  	rd_blen_ad1	<= rd_blen_mux[12:4];
	  end
	end

		// Read Address
	wire	[31:0]																rd_addr_init;
	reg		[27:0]																rd_addr;

	assign	rd_addr_init = st_mat_c ? AXI_ADDR_RD_MATC : st_mat_e ? AXI_ADDR_RD_MATE : st_mat_b ? AXI_ADDR_RD_MATB : st_vec_v ? AXI_ADDR_RD_VECV : st_vec_w ? AXI_ADDR_RD_VECW : 32'd0;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	rd_addr <= {28{1'b0}};
	  else if(ba_arreq)
	  	rd_addr <= rd_addr_init[31:4];
	  else if(ba_arresp)
	  	rd_addr <= rd_addr + {{19{1'b0}},rd_blen_ad1};
	end

		// Read information
	assign	axi_arreq  = rd_tri2;
	assign	axi_arinfo = {rd_blen,rd_addr,4'd0};


	// 4	AXI read data
	reg		[8:0]																	rd_mux;
	reg																					rd_valid_c0,rd_valid_c1,rd_valid_c2,rd_valid_c3;
	reg																					rd_valid_e0,rd_valid_e1;
	reg		[127:0]   														rd_data0,rd_data1,rd_data2,rd_data3,rd_data4,rd_data5,rd_data6,rd_data7,rd_data8;
	wire	[287:0]																rd_data_c;
	wire	[575:0]																rd_data_e;
	wire																				mat_e_vld;
	reg		[10:0]																rd_e_cnt;
	reg		[9:0]																	rd_mux_e;
	reg																					rd_last_e;
	reg		[3:0]																	rd_e_row;
	reg																					rd_eol_e;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	rd_mux <= 9'd1;
	  else if(ba_arreq)
	  	rd_mux <= 9'd1;
	  else if(axi_arvalid & (mat_c_read | mat_e_read))
	  	rd_mux <= {rd_mux[7:0],rd_mux[8]};
	end

	always @(posedge aclk)
	begin
	  if(axi_arvalid & rd_mux[0])
	  	rd_data0 <= axi_ardata;
	  if(axi_arvalid & rd_mux[1])
	  	rd_data1 <= axi_ardata;
	  if(axi_arvalid & rd_mux[2])
	  	rd_data2 <= axi_ardata;
	  if(axi_arvalid & rd_mux[3])
	  	rd_data3 <= axi_ardata;
	  if(axi_arvalid & rd_mux[4])
	  	rd_data4 <= axi_ardata;
	  if(axi_arvalid & rd_mux[5])
	  	rd_data5 <= axi_ardata;
	  if(axi_arvalid & rd_mux[6])
	  	rd_data6 <= axi_ardata;
	  if(axi_arvalid & rd_mux[7])
	  	rd_data7 <= axi_ardata;
	  if(axi_arvalid & rd_mux[8])
	  	rd_data8 <= axi_ardata;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  begin
	  	rd_valid_c0 <= 1'b0;
	  	rd_valid_c1 <= 1'b0;
	  	rd_valid_c2 <= 1'b0;
	  	rd_valid_c3 <= 1'b0;
	  	rd_valid_e0 <= 1'b0;
	  	rd_valid_e1 <= 1'b0;
	  end
	  else
	  begin
	  	rd_valid_c0 <= mat_c_read & axi_arvalid & rd_mux[2];
	  	rd_valid_c1 <= mat_c_read & axi_arvalid & rd_mux[4];
	  	rd_valid_c2 <= mat_c_read & axi_arvalid & rd_mux[6];
	  	rd_valid_c3 <= mat_c_read & axi_arvalid & rd_mux[8];
	  	rd_valid_e0 <= mat_e_read & axi_arvalid & rd_mux[4] | axi_arvalid & (mat_b_read | vec_v_read | vec_w_read);
	  	rd_valid_e1 <= mat_e_read & axi_arvalid & rd_mux[8];
	  end
	end

	assign	rd_data_c = rd_valid_c0 ? {rd_data2[31:0],rd_data1,rd_data0} : rd_valid_c1 ? {rd_data4[63:0],rd_data3,rd_data2[127:32]} : rd_valid_c2 ? {rd_data6[95:0],rd_data5,rd_data4[127:64]} : {rd_data8,rd_data7,rd_data6[127:96]};
	assign	rd_data_e = rd_valid_e0 ? {rd_data4[63:0],rd_data3,rd_data2,rd_data1,rd_data0} : {rd_data8,rd_data7,rd_data6,rd_data5,rd_data4[127:64]};

		// Processing of multi row matrix E data
	assign	mat_e_vld = rd_valid_e0 | rd_valid_e1;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	rd_e_cnt <= 11'd0;
	  else if(st_mat_e)
	  	rd_e_cnt <= 11'd0;
	  else if(mat_e_read & axi_arvalid & (rd_mux[4] | rd_mux[8]))
	  	rd_e_cnt <= rd_e_cnt + 1'b1;
	  else if(mat_e_vld && (rd_e_cnt == LANDMARK_NUM))
	  	rd_e_cnt <= 11'd0;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	rd_mux_e <= 10'd0;
	  else if(st_mat_e)
	  	rd_mux_e <= 10'd1;
	  else if(mat_e_vld && (rd_e_cnt == LANDMARK_NUM))
	  	rd_mux_e <= {rd_mux_e[8:0],1'b0};
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	rd_last_e <= 1'b0;
	  else
	  	rd_last_e <= mat_e_vld && (rd_e_cnt == LANDMARK_NUM);
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	rd_e_row <= 4'd0;
	  else if(st_mat_e)
	  	rd_e_row <= 4'd0;
	  else if(mat_e_vld && (rd_e_cnt == LANDMARK_NUM))
	  	rd_e_row <= rd_e_row + 1'b1;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	rd_eol_e <= 1'b0;
	  else
	  	rd_eol_e <= rd_last_e && (rd_e_row == POSE_NUM);
	end

		// Data output
	assign	mat_c_rvalid = rd_valid_c0 | rd_valid_c1 | rd_valid_c2 | rd_valid_c3;
	assign	mat_c_rdata	 = rd_data_c;

	assign	mat_e_rvalid = {10{mat_e_vld}} & rd_mux_e;
	assign	mat_e_rlast	 = rd_last_e;
	assign	mat_e_rdata	 = rd_data_e;
	assign	mat_e_reol 	 = rd_eol_e;

	assign	mat_b_rvalid = rd_valid_e0 & mat_b_read;
	assign	mat_b_rdata	 = rd_data0;

	assign	vec_v_rvalid = rd_valid_e0 & vec_v_read;
	assign	vec_v_rdata	 = rd_data0;

	assign	vec_w_rvalid = rd_valid_e0 & vec_w_read;
	assign	vec_w_rdata	 = rd_data0;

endmodule
