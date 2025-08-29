//----------------------------------------------------------------------------------------
// File Name		      : ba_axi_write.v
// Author		        	: Yihua Luo
// Description		    : Bundle Adjustment Write Matrix Data by AXI Interface.
// Revision History		: 
// Date        	Description
// 2025-07-11 	1.0, Initial release.
//----------------------------------------------------------------------------------------

module ba_axi_write #(
		parameter AXI_DATA_WIDTH		= 128,		// Width of AXI Data

		parameter AXI_ADDR_WIDTH 		= 32,			// Width of AXI Address

		parameter AXI_BBYTE_WIDTH		= 12,			// Width of Burst Byte

		parameter	AXI_INFO_WIDTH 		= AXI_ADDR_WIDTH + AXI_BBYTE_WIDTH
)
(
		input 																	aclk,
		input																		aresetn,
		// AXI Parameters
		input		[8:0]														AXI_BLEN_W,									// Burst length
		input		[31:0]													AXI_ADDR_WR_VECXC,					// Xc vector write initial address
		input		[31:0]													AXI_ADDR_WR_VECXP,					// Xp vector write initial address
		// AXI Control IF
		input																		axi_wr_start,
		output	reg															axi_wr_finish,
		// AXI Write Ports
		output                            			axi_awreq,									// Write data request
		output 	[AXI_INFO_WIDTH-1:0]      			axi_awinfo,									// Write data information
		input			                       				axi_awresp,									// Write data response
		input			                       				axi_awvalid,								// Write data valid
		input			                       				axi_awlast,									// Write data last, sync with valid
		output 	[AXI_DATA_WIDTH-1:0]   					axi_awdata,									// Write data
		// AXI Data Input
		input   																mat_xc_wvalid,
		input 																	mat_xc_wlast,
		input 	[31:0] 													mat_xc_wdata,
		input   																mat_xp_wvalid,
		input 																	mat_xp_wlast,
		input 	[95:0] 													mat_xp_wdata
);


	localparam	DSIZE	= 128;								// Width of FIFO Data
	localparam	ASIZE	= 10;									// Width of RAM Address

	localparam	WRITE_IDLE				= 3'd0;
	localparam 	WRITE_MATRIX_XC0	= 3'd1;
	localparam 	WRITE_MATRIX_XC1	= 3'd2;
	localparam 	WRITE_MATRIX_XP0	= 3'd3;
	localparam 	WRITE_MATRIX_XP1	= 3'd4;
	localparam 	WRITE_FINISH			= 3'd5;


	wire																				dp_we;
	wire	[127:0]																dp_wdata;
	wire																				dp_full;
	wire																				dp_re;
	wire	[127:0]																dp_rdata;
	wire																				dp_empty;

	reg																					wr_xc;
	wire																				wr_xp;


	// 1	AXI write data fsm
  reg		[2:0]                    							write_cstate;
  reg  	[2:0]                    							write_nstate;

	wire																				st_mat_xc0,st_mat_xp0;
	wire																				st_mat_xc1,st_mat_xp1;
	wire																				ba_awreq;
	wire																				ba_awdone;

	always @(posedge aclk)
	begin
	  if(!aresetn)
			write_cstate <= WRITE_IDLE;
		else
		  write_cstate <= write_nstate;
	end

  always @(*)
	begin
		case(write_cstate)
			WRITE_IDLE :
			begin
				if(mat_xc_wlast)
				  write_nstate = WRITE_MATRIX_XC0;
				else
				  write_nstate = WRITE_IDLE;
      end
      WRITE_MATRIX_XC0:
      		write_nstate = WRITE_MATRIX_XC1;
			WRITE_MATRIX_XC1 :
			begin
				if(ba_awdone)
					write_nstate = WRITE_MATRIX_XP0;
				else
					write_nstate = WRITE_MATRIX_XC1;
      end
      WRITE_MATRIX_XP0 :
      		write_nstate = WRITE_MATRIX_XP1;
      WRITE_MATRIX_XP1 :
			begin
				if(ba_awdone)
				  write_nstate = WRITE_FINISH;
				else
				  write_nstate = WRITE_MATRIX_XP1;
      end
      WRITE_FINISH :
				  write_nstate = WRITE_FINISH;
      default : write_nstate = WRITE_IDLE;
		endcase
	end

	assign	st_mat_xc0 = write_cstate == WRITE_MATRIX_XC0;
	assign	st_mat_xp0 = write_cstate == WRITE_MATRIX_XP0;
	assign	st_mat_xc1 = write_cstate == WRITE_MATRIX_XC1;
	assign	st_mat_xp1 = write_cstate == WRITE_MATRIX_XP1;

	assign	ba_awreq = st_mat_xc0 | st_mat_xp0;


	// 2	AXI write data preparation
	reg		[3:0]																	xc_addr_diff;
	reg		[10:0]																xp_addr_diff;
	wire																				wr_comp_xc,wr_comp_xp;
	wire																				wr_ready;
	reg																					wr_last_xc,wr_last_xp;
	reg																					wr_prog,wr_prog_d1;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	xc_addr_diff <= {4{1'b0}};
	  else if(axi_wr_start)
	  	xc_addr_diff <= {4{1'b0}};
	  else if(wr_xc)
	  	xc_addr_diff <= xc_addr_diff + 1'b1;
	  else if(st_mat_xc1 & dp_re)
	  	xc_addr_diff <= xc_addr_diff - 1'b1;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	xp_addr_diff <= {11{1'b0}};
	  else if(axi_wr_start)
	  	xp_addr_diff <= {11{1'b0}};
	  else if(wr_xp)
	  begin
	  	if(st_mat_xp1 & dp_re)
	  		xp_addr_diff <= xp_addr_diff;
	  	else
	  		xp_addr_diff <= xp_addr_diff + 1'b1;
	  end
	  else if(st_mat_xp1 & dp_re)
	  	xp_addr_diff <= xp_addr_diff - 1'b1;
	end

	assign	wr_comp_xc = (xc_addr_diff >= AXI_BLEN_W) ? 1'b1 : 1'b0;
	assign	wr_comp_xp = (xp_addr_diff >= AXI_BLEN_W) ? 1'b1 : 1'b0;
	assign	wr_ready = st_mat_xc1 & wr_comp_xc | st_mat_xp1 & wr_comp_xp;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	wr_last_xc <= 1'b0;
	  else if(ba_awdone & st_mat_xc1)
	  	wr_last_xc <= 1'b0;
	  else if(mat_xc_wlast)
	  	wr_last_xc <= 1'b1;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	wr_last_xp <= 1'b0;
	  else if(ba_awdone & st_mat_xp1)
	  	wr_last_xp <= 1'b0;
	  else if(mat_xp_wlast)
	  	wr_last_xp <= 1'b1;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	wr_prog <= 1'b0;
	  else if(!wr_prog & (wr_ready | (wr_last_xc | wr_last_xp) & !dp_empty))
	  	wr_prog <= 1'b1;
	  else if( wr_prog & axi_awlast)	//If it's stop axi, need to send awlast signal to each module
	  	wr_prog <= 1'b0;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	wr_prog_d1 <= 1'b0;
	  else
	  	wr_prog_d1 <= wr_prog;
	end


	// 3	AXI write information
		// Burst length
	wire																				wr_tri1;
	reg																					wr_tri2;
	wire	[12:0]																wr_blen_mux;
	wire	[12:0]																wr_blen_dbl;
	wire	[12:0]																wr_blen_sub;
	reg		[AXI_BBYTE_WIDTH-1:0]									wr_blen;
	reg		[8:0]																	wr_blen_ad1;

	assign	wr_tri1 = wr_prog & !wr_prog_d1;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	wr_tri2 <= 1'b0;
	  else
	  	wr_tri2 <= wr_tri1;
	end

	assign	wr_blen_mux = st_mat_xc1 & wr_comp_xc ? {AXI_BLEN_W,4'h0} : st_mat_xc1 & !wr_comp_xc ? {5'd0,xc_addr_diff,4'h0} : 
												st_mat_xp1 & wr_comp_xp ? {AXI_BLEN_W,4'h0} : st_mat_xp1 & !wr_comp_xp ? {xp_addr_diff[8:0],4'h0} : 13'd0;
	assign	wr_blen_dbl = wr_blen_mux;
	assign	wr_blen_sub = wr_blen_dbl - 1'b1;

	always @(posedge aclk)
	begin
	  if(wr_tri1)
	  begin
	  	wr_blen 		<= wr_blen_sub[AXI_BBYTE_WIDTH-1:0];
	  	wr_blen_ad1	<= wr_blen_dbl[12:4];
	  end
	end

		// Write Address
	wire	[31:0]																wr_addr_init;
	reg		[27:0]																wr_addr;

	assign	wr_addr_init = st_mat_xc0 ? AXI_ADDR_WR_VECXC : st_mat_xp0 ? AXI_ADDR_WR_VECXP : 32'd0;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	wr_addr <= {28{1'b0}};
	  else if(ba_awreq)
	  	wr_addr <= wr_addr_init[31:4];
	  else if(axi_awresp)
	  	wr_addr <= wr_addr + {{19{1'b0}},wr_blen_ad1};
	end

		// Write information
	reg																					awlast_r;

	assign	axi_awreq  = wr_tri2;
	assign	axi_awinfo = {wr_blen,wr_addr,4'd0};

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	awlast_r <= 1'b0;
	  else if((wr_last_xc | wr_last_xp) & axi_awlast)
	  	awlast_r <= 1'b1;
	  else if(dp_empty)
	  	awlast_r <= 1'b0;
	end

	assign	ba_awdone = (wr_last_xc | wr_last_xp) & awlast_r & dp_empty;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	axi_wr_finish <= 1'b0;
	  else
	  	axi_wr_finish <= ba_awdone & st_mat_xp1;
	end


	// 4	AXI write data

	assign	axi_awdata = dp_rdata;


	// 5	FIFO read/write
		// Data merge
	reg		[3:0]																	wr_mux;
	wire	[31:0]																xp_data0,xp_data1,xp_data2;
	reg		[31:0]																wr_data00,wr_data01,wr_data02,wr_data03;
	reg		[31:0]																wr_data10,wr_data11,wr_data12;

	always @(posedge aclk)
	begin
	  if(!aresetn)
			wr_mux <= 4'd1;
		else if(axi_wr_start | mat_xc_wlast | mat_xp_wlast)
			wr_mux <= 4'd1;
		else if(mat_xc_wvalid | mat_xp_wvalid)
		  wr_mux <= {wr_mux[2:0],wr_mux[3]};
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
			wr_xc <= 1'b0;
		else
			wr_xc <= mat_xc_wvalid & (wr_mux[3] | mat_xc_wlast);
	end

	assign	wr_xp = mat_xp_wvalid & (wr_mux[1] | wr_mux[2] | wr_mux[3] | mat_xp_wlast);

	assign	xp_data0 = mat_xp_wdata[32*1-1:32*0];
	assign	xp_data1 = mat_xp_wdata[32*2-1:32*1];
	assign	xp_data2 = mat_xp_wdata[32*3-1:32*2];

	always @(posedge aclk)
	begin
	  if(mat_xc_wvalid & wr_mux[0])
	  	wr_data00 <= mat_xc_wdata;
	  if(mat_xc_wvalid & wr_mux[1])
	  	wr_data01 <= mat_xc_wdata;
	  if(mat_xc_wvalid & wr_mux[2])
	  	wr_data02 <= mat_xc_wdata;
	  if(mat_xc_wvalid & wr_mux[3])
	  	wr_data03 <= mat_xc_wdata;

	  if(mat_xp_wvalid & wr_mux[0])
	  begin
	  	wr_data10 <= xp_data0;
	  	wr_data11 <= xp_data1;
	  	wr_data12 <= xp_data2;
	  end
	  if(mat_xp_wvalid & wr_mux[1])
	  begin
	  	wr_data10 <= xp_data1;
	  	wr_data11 <= xp_data2;
	  end
	  if(mat_xp_wvalid & wr_mux[2])
	  begin
	  	wr_data10 <= xp_data2;
	  end
	end

	assign	dp_we = (wr_xc | wr_xp) & !dp_full;
	assign	dp_wdata = wr_xc ? {wr_data03,wr_data02,wr_data01,wr_data00} :
										 wr_xp & wr_mux[1] ? {xp_data0,wr_data12,wr_data11,wr_data10} : 
										 wr_xp & wr_mux[2] ? {xp_data1,xp_data0,wr_data11,wr_data10}  : 
										 wr_xp & wr_mux[3] ? {xp_data2,xp_data1,xp_data0,wr_data10}	  : 128'd0;

	assign	dp_re = axi_awvalid & !dp_empty;

	sfifo_s1_bram #(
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


	// 6	State messages

endmodule
