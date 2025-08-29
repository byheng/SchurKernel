//----------------------------------------------------------------------------------------
// File Name		      : apb_if_ba.v
// Author		        	: Yihua Luo
// Description		    : APB interface
// Revision History		: 
// Date        	Description
// 2026-06-17 	1.0, Initial release.
//----------------------------------------------------------------------------------------

module apb_if_ba (
		// Clock and Reset
		input     															pclk,
   	input     															presetn,
		input 																	aclk,
		input																		aresetn,
		// APB IF Signals
   	input                										apb_psel,
   	input                										apb_penable,
   	input		[7:0]        										apb_paddr,
   	input  	[2:0]         									apb_pprot,
   	input  	[3:0]         									apb_pstrb,
   	input                										apb_pwrite,
   	input  	[31:0] 													apb_pwdata,
   	output			           									apb_pready,
   	output               										apb_pslverr,
   	output  [31:0] 													apb_prdata,
		// IP Control
		output	reg															ba_running,
		input																		ba_finished,
		output	reg															IP_INT_CLEAR,
		// BA Parameters
		output	reg	[3:0]												POSE_NUM,
		output	reg	[10:0]											LANDMARK_NUM,
		output	[5:0]														mat_dim,										// POSE_NUM*6-2
		output	[5:0]														mat_dim_m,									// POSE_NUM*6-1
		output	reg	[5:0]												mat_dim_n,									// POSE_NUM*6
		// AXI Parameters
		output	[8:0]														AXI_BLEN_R,
		output	[8:0]														AXI_BLEN_W,
		output	reg	[15:0]											MATB_BYTE_NUM,							// B matrix byte number
		output	reg	[19:0]											MATE_BYTE_NUM,              // E matrix byte number
		output	reg	[15:0]											MATC_BYTE_NUM,              // C matrix byte number
		output	reg	[15:0]											VECV_BYTE_NUM,              // V vector byte number
		output	reg	[15:0]											VECW_BYTE_NUM,              // W vector byte number
		output	reg	[31:0]											AXI_ADDR_RD_MATB,           // B matrix read initial address
		output	reg	[31:0]											AXI_ADDR_RD_MATE,           // E matrix read initial address
		output	reg	[31:0]											AXI_ADDR_RD_MATC,           // C matrix read initial address
		output	reg	[31:0]											AXI_ADDR_RD_VECV,						// V vector read initial address
		output	reg	[31:0]											AXI_ADDR_RD_VECW,						// W vector read initial address
		output	reg	[31:0]											AXI_ADDR_WR_VECXC,					// Xc vector write initial address
		output	reg	[31:0]											AXI_ADDR_WR_VECXP						// Xp vector write initial address
);


	// 1	APB Control
	wire																				pif_we;
	wire																				pif_re;
	wire 	[5:0]								     							pif_addr;
	wire																				prdy_wr;
	wire																				prdy_rd;

	reg																					apb_we_rdy;
	wire            														apb_we;
	wire 	[31:0] 																apb_wd;
	wire            														apb_re;
	wire 	[31:0]  															apb_rd;
	wire	[5:0]																	apb_ad;

	assign	pif_we 	 = apb_psel &  apb_penable &  apb_pwrite & apb_pready;
	assign	pif_re 	 = apb_psel & ~apb_penable & ~apb_pwrite;
	assign  pif_addr = apb_paddr[7:2];
	assign	apb_prdata	= apb_rd;
	assign 	apb_pslverr = 1'b0;
	assign	apb_pready	= prdy_wr | prdy_rd;

	always @(posedge pclk or negedge presetn)
	begin
	  if(~presetn)
	    apb_we_rdy <= 1'b0;
	  else if(apb_psel & ~apb_penable & apb_pwrite & !apb_we_rdy)
	    apb_we_rdy <= 1'b1;
	  else if(prdy_wr)
	    apb_we_rdy <= 1'b0;
	end

	assign	apb_we = pif_we;
	assign	apb_wd = apb_pwdata;
	assign	apb_re = pif_re;
	assign	apb_ad = pif_addr;


	// 2	FIFO Memory
	wire																				fifo0_we;
	wire	[39:0]																fifo0_wd;
	wire																				fifo0_re;
	wire	[39:0]																fifo0_rd;
	wire																				fifo0_full;
	wire																				fifo0_empty;

	assign	fifo0_we = (apb_we | apb_re) & !fifo0_full;
	assign	fifo0_wd = {apb_re,apb_we,apb_ad,apb_wd};
	assign	fifo0_re = !fifo0_empty;

	assign	prdy_wr = apb_we_rdy & !fifo0_full;

	afifo_s1_ff #(
		.DSIZE(40)
	) afifo0 (
		.rst						(!presetn),						//	input             											rst,
		.wr_clk					(pclk),								//	input             											wr_clk,
		.wr_en					(fifo0_we),						//	input             											wr_en,
		.din						(fifo0_wd),						//	input 	[DSIZE-1:0]  										din,
		.full						(fifo0_full),					//	output 			         										full,
		.rd_clk					(aclk),								//	input             											rd_clk,
		.rd_en					(fifo0_re),						//	input              											rd_en,
		.dout						(fifo0_rd),						//	output	[DSIZE-1:0] 										dout,
		.empty					(fifo0_empty)					//	output 			         										empty
 );


	// 3	Parameters assignment
	wire	[31:0]																fifo_data;
	wire	[5:0]																	fifo_addr;
	wire	[1:0]																	fifo_flag;	//[0]=1,write; [1]=1,read

	reg																					prmt_wr;
	reg																					prmt_rd;
	reg		[31:0]																prmt_data;
	reg		[4:0]																	prmt_addr;
	wire																				add00,add01,add02,add03,add04,add05,add06,add07;
	wire																				add08,add09,add10,add11,add12,add13,add14,add15;

	assign	fifo_data = fifo0_rd[31:0];
	assign	fifo_addr = fifo0_rd[37:32];
	assign	fifo_flag = fifo0_rd[39:38];

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  begin
	  	prmt_wr <= 1'b0;
	  	prmt_rd <= 1'b0;
	  end
	  else
	  begin
	  	prmt_wr <= fifo0_re & fifo_flag[0];
	  	prmt_rd <= fifo0_re & fifo_flag[1];
	  end
	end

	always @(posedge aclk)
	begin
	  if(fifo0_re)
	  begin
	  	prmt_data <= fifo_data;
	  	prmt_addr <= fifo_addr[4:0];
	  end
	end

	assign	add00 = prmt_addr == 6'd0;
	assign	add01 = prmt_addr == 6'd1;
	assign	add02 = prmt_addr == 6'd2;
	assign	add03 = prmt_addr == 6'd3;
	assign	add04 = prmt_addr == 6'd4;
	assign	add05 = prmt_addr == 6'd5;
	assign	add06 = prmt_addr == 6'd6;
	assign	add07 = prmt_addr == 6'd7;
	assign	add08 = prmt_addr == 6'd8;
	assign	add09 = prmt_addr == 6'd9;
	assign	add10 = prmt_addr == 6'd10;
	assign	add11 = prmt_addr == 6'd11;
	assign	add12 = prmt_addr == 6'd12;
	assign	add13 = prmt_addr == 6'd13;
	assign	add14 = prmt_addr == 6'd14;
	assign	add15 = prmt_addr == 6'd15;

	// 0x000h-0x030h
	wire																				addr_000,addr_004,addr_008,addr_00c,addr_010,addr_014,addr_018,addr_01c;
	wire																				addr_020,addr_024,addr_028,addr_02c,addr_030,addr_034,addr_038,addr_03c;
	reg																					addr_008_d1;

	reg																					IP_OPEN;
	reg																					IP_WORK;
	wire	[5:0]																	pose_numx6;

	assign	addr_000 = prmt_wr && prmt_rd && add00;
	assign	addr_004 = prmt_wr && prmt_rd && add01;
	assign	addr_008 = prmt_wr && prmt_rd && add02;
	assign	addr_00c = prmt_wr && prmt_rd && add03;
	assign	addr_010 = prmt_wr && prmt_rd && add04;
	assign	addr_014 = prmt_wr && prmt_rd && add05;
	assign	addr_018 = prmt_wr && prmt_rd && add06;
	assign	addr_01c = prmt_wr && prmt_rd && add07;
	assign	addr_020 = prmt_wr && prmt_rd && add08;
	assign	addr_024 = prmt_wr && prmt_rd && add09;
	assign	addr_028 = prmt_wr && prmt_rd && add10;
	assign	addr_02c = prmt_wr && prmt_rd && add11;
	assign	addr_030 = prmt_wr && prmt_rd && add12;
	assign	addr_034 = prmt_wr && prmt_rd && add13;
	assign	addr_038 = prmt_wr && prmt_rd && add14;
	assign	addr_03c = prmt_wr && prmt_rd && add15;

	// 0x000h
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	IP_OPEN <= 1'b0;
	  else if(addr_000)
	  	IP_OPEN <= prmt_data[0];
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	IP_WORK <= 1'b0;
	  else if(addr_000)
	  	IP_WORK <= prmt_data[1];
	  else
	  	IP_WORK <= 1'b0;
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	ba_running <= 1'b0;
	  else if(ba_finished)
	  	ba_running <= 1'b0;
	  else if(IP_OPEN & IP_WORK)
	  	ba_running <= 1'b1;
	end

	// 0x004h
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	IP_INT_CLEAR <= 1'b0;
	  else if(addr_004)
	  	IP_INT_CLEAR <= prmt_data[0];
	  else
	  	IP_INT_CLEAR <= 1'b0;
	end

	// 0x008h
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	POSE_NUM <= {4{1'b0}};
	  else if(addr_008)
	  	POSE_NUM <= prmt_data[3:0];
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	addr_008_d1 <= 1'b0;
	  else
	  	addr_008_d1 <= addr_008;
	end

	assign	pose_numx6 = POSE_NUM == 4'd1 ? 6'd6  : POSE_NUM == 4'd2 ? 6'd12 : POSE_NUM == 4'd3 ? 6'd18 : POSE_NUM == 4'd4 ? 6'd24 : POSE_NUM == 4'd5  ? 6'd30 :
											 POSE_NUM == 4'd6 ? 6'd36 : POSE_NUM == 4'd7 ? 6'd42 : POSE_NUM == 4'd8 ? 6'd48 : POSE_NUM == 4'd9 ? 6'd54 : POSE_NUM == 4'd10 ? 6'd60 : 6'd0;

	always @(posedge aclk)
	begin
	  if(addr_008_d1)
	  	mat_dim_n <= pose_numx6;
	end

	assign	mat_dim 	= mat_dim_n	- 6'd2;
	assign	mat_dim_m = mat_dim_n	- 6'd1;

	// 0x00ch
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	LANDMARK_NUM <= {11{1'b0}};
	  else if(addr_00c)
	  	LANDMARK_NUM <= prmt_data[10:0];
	end

	// 0x010h
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	MATB_BYTE_NUM <= {16{1'b0}};
	  else if(addr_010)
	  	MATB_BYTE_NUM <= prmt_data[15:0];
	end

	// 0x014h
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	MATE_BYTE_NUM <= {20{1'b0}};
	  else if(addr_014)
	  	MATE_BYTE_NUM <= prmt_data[19:0];
	end

	// 0x018h
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	MATC_BYTE_NUM <= {16{1'b0}};
	  else if(addr_018)
	  	MATC_BYTE_NUM <= prmt_data[15:0];
	end

	// 0x01ch
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	VECV_BYTE_NUM <= {16{1'b0}};
	  else if(addr_01c)
	  	VECV_BYTE_NUM <= prmt_data[15:0];
	end

	// 0x020h
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	VECW_BYTE_NUM <= {16{1'b0}};
	  else if(addr_020)
	  	VECW_BYTE_NUM <= prmt_data[15:0];
	end

	// 0x024h
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	AXI_ADDR_RD_MATB <= {32{1'b0}};
	  else if(addr_024)
	  	AXI_ADDR_RD_MATB <= prmt_data;
	end

	// 0x028h
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	AXI_ADDR_RD_MATE <= {32{1'b0}};
	  else if(addr_028)
	  	AXI_ADDR_RD_MATE <= prmt_data;
	end

	// 0x02ch
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	AXI_ADDR_RD_MATC <= {32{1'b0}};
	  else if(addr_02c)
	  	AXI_ADDR_RD_MATC <= prmt_data;
	end

	// 0x030h
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	AXI_ADDR_RD_VECV <= {32{1'b0}};
	  else if(addr_030)
	  	AXI_ADDR_RD_VECV <= prmt_data;
	end

	// 0x034h
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	AXI_ADDR_RD_VECW <= {32{1'b0}};
	  else if(addr_034)
	  	AXI_ADDR_RD_VECW <= prmt_data;
	end

	// 0x038h
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	AXI_ADDR_WR_VECXC <= {32{1'b0}};
	  else if(addr_038)
	  	AXI_ADDR_WR_VECXC <= prmt_data;
	end

	// 0x03ch
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	AXI_ADDR_WR_VECXP <= {32{1'b0}};
	  else if(addr_03c)
	  	AXI_ADDR_WR_VECXP <= prmt_data;
	end

	assign	AXI_BLEN_R = 9'd192;
	assign	AXI_BLEN_W = 9'd128;


	// 4	Register Read
	reg																					pif_wen;
	reg		[31:0]																pif_rdata;
	wire																				fifo1_we;
	reg		[31:0]																fifo1_wd;
	wire																				fifo1_re;
	wire	[31:0]																fifo1_rd;
	wire																				fifo1_full;
	wire																				fifo1_empty;

	reg																					apb_read;
	reg		[31:0]																apb_data;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	pif_wen <= 1'b0;
	  else
	  	pif_wen <= prmt_rd;
	end

	always @(posedge aclk)
	begin
	  if(prmt_rd)
	  	fifo1_wd <= pif_rdata;
	end

	assign	fifo1_we = pif_wen & !fifo1_full;

	assign	fifo1_re = !fifo1_empty;

	afifo_s1_ff #(
		.DSIZE(32)
	) afifo1 (
		.rst						(!presetn),						//	input             											rst,
		.wr_clk					(pclk),								//	input             											wr_clk,
		.wr_en					(fifo1_we),						//	input             											wr_en,
		.din						(fifo1_wd),						//	input 	[DSIZE-1:0]  										din,
		.full						(fifo1_full),					//	output 			         										full,
		.rd_clk					(aclk),								//	input             											rd_clk,
		.rd_en					(fifo1_re),						//	input              											rd_en,
		.dout						(fifo1_rd),						//	output	[DSIZE-1:0] 										dout,
		.empty					(fifo1_empty)					//	output 			         										empty
 );

	always @(posedge pclk or negedge presetn)
	begin
	  if(!presetn)
	  	apb_read <= 1'b0;
	  else
	  	apb_read <= fifo1_re;
	end

	always @(posedge pclk)
	begin
	  if(fifo1_re)
	  	apb_data <= fifo1_rd;
	end

	assign	prdy_rd = apb_read;
	assign	apb_rd  = apb_data;

		// Read mux
	always @(*) 
	begin
		if(prmt_rd & add00)
	    pif_rdata = {31'd0,IP_OPEN};
	  else if(prmt_rd & add02)
	  	pif_rdata = {24'd0,POSE_NUM};
	  else if(prmt_rd & add03)
	    pif_rdata = {21'd0,LANDMARK_NUM};
	  else if(prmt_rd & add04)
	    pif_rdata = {16'd0,MATB_BYTE_NUM};
		else if(prmt_rd & add05)
	    pif_rdata = {12'd0,MATE_BYTE_NUM};
	  else if(prmt_rd & add06)
	    pif_rdata = {16'd0,MATC_BYTE_NUM};
	  else if(prmt_rd & add07)
	    pif_rdata = {16'd0,VECV_BYTE_NUM};
	  else if(prmt_rd & add08)
	    pif_rdata = {16'd0,VECW_BYTE_NUM};
	  else if(prmt_rd & add09)
	    pif_rdata = AXI_ADDR_RD_MATB;
	  else if(prmt_rd & add10)
	    pif_rdata = AXI_ADDR_RD_MATE;
	  else if(prmt_rd & add11)
	    pif_rdata = AXI_ADDR_RD_MATC;
	  else if(prmt_rd & add12)
	    pif_rdata = AXI_ADDR_RD_VECV;
	  else if(prmt_rd & add13)
	    pif_rdata = AXI_ADDR_RD_VECW;
	  else if(prmt_rd & add14)
	    pif_rdata = AXI_ADDR_WR_VECXC;
	  else if(prmt_rd & add15)
	    pif_rdata = AXI_ADDR_WR_VECXP;
	  else
	  	pif_rdata = 32'd0;
	end

endmodule
