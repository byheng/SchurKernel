//----------------------------------------------------------------------------------------
// File Name		      : axi4_if.v
// Author		        	: Yihua Luo
// Description		    : AXI4 Master Ports.
// Revision History		: 
// Date        	Description
// 2023-03-21 	1.0, Initial release.
//----------------------------------------------------------------------------------------

module axi4_if #(
		parameter AXI_DATA_WIDTH		= 128,		// Width of AXI Data

		parameter AXI_ADDR_WIDTH  	= 32,			// Addr Width

		parameter AXI_STAND_SCALE 	= 3,    	// Scale of Standing Transactions

		parameter AXI_DATA_SCALE  	= 4,    	// Scale of Data Width

		parameter AXI_BBYTE_WIDTH 	= 12,			// Burst of Byte Width

		parameter AXI_INFO_WIDTH  	= AXI_ADDR_WIDTH + AXI_BBYTE_WIDTH,

		parameter AXI_LENG_WIDTH  	= 8,			// Burst Length Width

		parameter AXI_WRID_WIDTH		= 3,			// Width of ID Length

		parameter AXI_MASK_WIDTH  	= AXI_DATA_WIDTH / 8
)
(
		input 																	aclk,
		input																		aresetn,
		// AXI IF 1
			// AXI Read
		output                            			axi_rreq_pop,
		input		                       					axi_rreq_empty,
		input 	[AXI_INFO_WIDTH-1:0]      			axi_rreq_info,
		output  [AXI_DATA_WIDTH-1:0]   					axi_rd_data,
		output                           				axi_rdata_push,
		input  	                      					axi_rdata_full,
			// AXI Write
		output	                  							axi_wreq_pop,
		input																		axi_wreq_empty,
		input 	[AXI_INFO_WIDTH-1:0]      			axi_wreq_info,
		input		[AXI_DATA_WIDTH-1:0]      			axi_wr_data,
		output                           				axi_wdata_pop,
		input  		                      				axi_wdata_empty,
		// AXI Ports 1
			// AXI Read Address
		output 	[AXI_LENG_WIDTH-1:0] 						axi_arlen,									// Read burst length
		output 	[AXI_ADDR_WIDTH-1:0] 						axi_araddr,     						// Read address
		output                  								axi_arvalid,    						// Read address valid (FIFO not empty)
		input                   								axi_arready,    						// Read address ready
		output	[AXI_WRID_WIDTH-1:0]						axi_arid,										// Read address ID
		output	[2:0]														axi_arsize,									// Read burst size
		output	[1:0]														axi_arburst,								// Read burst type
		output	[3:0]														axi_arcache,								// Read cache type
		output	[2:0]														axi_arprot,									// Read protection type
		output	[3:0]														axi_arqos,									// Read quality of service
			// AXI Read Data
		input  	[AXI_DATA_WIDTH-1:0] 						axi_rdata,									// Read data
		input  	[1:0]            								axi_rresp,									// Read response
		input                   								axi_rlast,      						// Read last data in burst
		input                   								axi_rvalid,     						// Read response valid
		output                  								axi_rready,     						// Read response ready (FIFO not full)
		input		[AXI_WRID_WIDTH-1:0]						axi_rid,										// Read response ID
			// AXI Write Address
		output 	[AXI_LENG_WIDTH-1:0] 						axi_awlen,									// Write burst length
		output 	[AXI_ADDR_WIDTH-1:0] 						axi_awaddr,   							// Write address
		output                  								axi_awvalid,    						// Write address valid (FIFO not empty)
		input                   								axi_awready,    						// Write address ready
		output	[AXI_WRID_WIDTH-1:0]						axi_awid,										// Write address ID
		output	[2:0]														axi_awsize,									// Write burst size
		output	[1:0]														axi_awburst,								// Write burst type
		output	[3:0]														axi_awcache,								// Write cache type
		output	[2:0]														axi_awprot,									// Write protection type
		output	[3:0]														axi_awqos,									// Write quality of service
			// AXI Write Data
		output 	[AXI_DATA_WIDTH-1:0] 						axi_wdata,									// Write data
		output 	[AXI_MASK_WIDTH-1:0] 						axi_wstrb,      						// Write strobes
		output                  								axi_wlast,      						// Write last data in burst
		output                  								axi_wvalid,     						// Write data valid (FIFO not empty)
		input                   								axi_wready,     						// Write data ready
			// AXI Write Response
		input  	[1:0]            								axi_bresp,									// Write response
		input                   								axi_bvalid,     						// Write response valid
		output  	             									axi_bready,     						// Write response ready
		input		[AXI_WRID_WIDTH-1:0]						axi_bid,										// Write response ID
		// State Messages
		output	[3:0]														state_port									// bit-3: wresp; bit-2: BRESP Error; bit-1: RLAST Error; bit-0: RRESP Error
);


	// Register and Wire Declarations
	wire	[1:0]     														axi_rerror_idc;		// bit-1: RLAST Error; bit-0: RRESP Error
	wire																				axi_werror_idc;		// bit-0: BRESP Error
	wire																				axi_wtrans_ack;
	wire																				axi_wresp_stand;
	reg																					axi_ack_wresp;


	// AXI Configuration
	assign	axi_arid 		= {AXI_WRID_WIDTH{1'b0}};
	assign	axi_awid 		= {AXI_WRID_WIDTH{1'b0}};
	assign	axi_arsize 	= 3'h4;
	assign 	axi_awsize 	= 3'h4;
	assign	axi_arburst	= 2'h1;
	assign	axi_awburst	= 2'h1;
	assign 	axi_arcache	= 4'h0;
	assign 	axi_awcache	= 4'h0;
	assign	axi_arprot 	= 3'h0;
	assign	axi_awprot 	= 3'h0;
	assign	axi_arqos 	= 4'h0;
	assign	axi_awqos 	= 4'h0;


	// Ports
	axi4_master_ports_v2 #(
		.MAddrWidth (AXI_ADDR_WIDTH),
    .MStandScale(AXI_STAND_SCALE),
    .MDataScale (AXI_DATA_SCALE),
    .BurstWidth (AXI_BBYTE_WIDTH),
    .MLengWidth (AXI_LENG_WIDTH)
    ) axi (
	 	.aclk											(aclk),												//	input 			 														aclk,
		.aresetn									(aresetn),										//	input 			 														aresetn,
		// -------------------------readying port--------------------------------------
		.rerror_idc								(axi_rerror_idc),  						//	output	[1:0]     											rerror_idc,
		// ----------------------------------------------------------------------------
	 	.rreq_pop									(axi_rreq_pop),								// 	output                  								rreq_pop,
	 	.rreq_info 								(axi_rreq_info),  						// 	input  	[ReqWidth - 1:0] 								rreq_info,
	 	.rreq_empty								(axi_rreq_empty),							// 	input                   								rreq_empty,
		// ----------------------------------------------------------------------------
		.rd_data									(axi_rd_data),   							// 	output 	[MDataWidth-1:0] 								rd_data,
		.rdata_push								(axi_rdata_push),							// 	output                  								rdata_push,
		.rdata_full								(axi_rdata_full),  						// 	input                   								rdata_full,
		// ----------------------------------------------------------------------------
		.arlen										(axi_arlen),									//	output 	[MLengWidth-1:0] 								arlen,
		.araddr     							(axi_araddr),									//	output 	[MAddrWidth-1:0] 								araddr,
		.arvalid									(axi_arvalid),    						//	output                  								arvalid,
		.arready									(axi_arready),   							//	input                   								arready,
		// ----------------------------------------------------------------------------
		.rdata										(axi_rdata),									//	input		[MDataWidth-1:0] 								rdata,
		.rresp										(axi_rresp),									//	input  	[1:0]            								rresp,
		.rlast										(axi_rlast),      						//	input                   								rlast,
		.rvalid										(axi_rvalid),     						//	input                   								rvalid,
		.rready										(axi_rready),									//	output                  								rready,
		//---------------------------writing port--------------------------------------
		.werror_idc								(axi_werror_idc),  						//	output  	             									werror_idc,
		.wtrans_ack								(axi_wtrans_ack),							//	output  	             									wtrans_ack,
		.wresp_stand							(axi_wresp_stand), 						//	output                  								wresp_stand,
		// ----------------------------------------------------------------------------
		.wreq_pop									(axi_wreq_pop),								//	output                  								wreq_pop,
		.wreq_info								(axi_wreq_info),   						//	input		[ReqWidth - 1:0] 								wreq_info,
		.wreq_empty 							(axi_wreq_empty),  						//	input                   								wreq_empty,
		// ----------------------------------------------------------------------------
		.wr_data									(axi_wr_data),	    					//	input  	[MDataWidth-1:0] 								wr_data,
		.wdata_pop								(axi_wdata_pop),							//	output                  								wdata_pop,
		.wdata_empty    					(axi_wdata_empty), 						//	input                   								wdata_empty,
		// ----------------------------------------------------------------------------
		.awlen										(axi_awlen),									//	output 	[MLengWidth-1:0] 								awlen,
		.awaddr		 								(axi_awaddr),	    						//	output 	[MAddrWidth-1:0] 								awaddr,
		.awvalid									(axi_awvalid),								//	output                  								awvalid,
		.awready        					(axi_awready),								//	input                   								awready,
		// ----------------------------------------------------------------------------
		.wdata										(axi_wdata),									//	output 	[MDataWidth-1:0] 								wdata,
		.wstrb										(axi_wstrb),									//	output 	[MaskWidth -1:0] 								wstrb,
		.wlast										(axi_wlast),									//	output                  								wlast,
		.wvalid										(axi_wvalid),    							//	output                  								wvalid,
		.wready										(axi_wready),									//	input                   								wready,
		// ----------------------------------------------------------------------------
		.bresp										(axi_bresp),									//	input  	[1:0]            								bresp,
		.bvalid										(axi_bvalid),									//	input                   								bvalid,
		.bready										(axi_bready)									//	output  	             									bready
	);


	// State Messages
	always @(posedge aclk)
	begin
	  if(~aresetn)
	  	axi_ack_wresp <= 1'b0;
	  else if(axi_wtrans_ack)
	  	axi_ack_wresp <= axi_wresp_stand;
	end

	assign	state_port = {axi_ack_wresp,axi_werror_idc,axi_rerror_idc};

endmodule
