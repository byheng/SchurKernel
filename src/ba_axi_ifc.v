//----------------------------------------------------------------------------------------
// File Name		      : ba_axi_ifc.v
// Author		        	: Yihua Luo
// Description		    : AXI master interface control.
// Revision History		: 
// Date        	Description
// 2025-07-11 	1.0, Initial release.
//----------------------------------------------------------------------------------------

module ba_axi_ifc #(
		parameter AXI_DATA_WIDTH		= 128,		// Width of AXI Data

		parameter AXI_ADDR_WIDTH 		= 32,			// Width of AXI Address

		parameter AXI_BBYTE_WIDTH		= 12,			// Width of Burst Byte

		parameter	AXI_INFO_WIDTH 		=  AXI_ADDR_WIDTH + AXI_BBYTE_WIDTH
)
(
		input 																	aclk,
		input																		aresetn,
		// BA Parameters
		input		[3:0]														POSE_NUM,
		input		[10:0]													LANDMARK_NUM,
		// AXI Parameters
		input		[8:0]														AXI_BLEN_R,									// Burst length
		input		[8:0]														AXI_BLEN_W,									// Burst length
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
		input		[31:0]													AXI_ADDR_WR_VECXC,					// Xc vector write initial address
		input		[31:0]													AXI_ADDR_WR_VECXP,					// Xp vector write initial address
		// AXI Control IF
		input																		axi_rw_set,
		input																		axi_rd_start,
		output																	axi_rd_finish,
		output																	axi_wr_finish,
		// AXI Data Input
		input   																mat_xc_wvalid,
		input 																	mat_xc_wlast,
		input 	[31:0] 													mat_xc_wdata,
		input   																mat_xp_wvalid,
		input 																	mat_xp_wlast,
		input 	[95:0] 													mat_xp_wdata,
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
		output	[127:0]													vec_w_rdata,								// One 3x1 matrix, 3 data per matrix, 32bit per data
		// AXI4 IF
			// AXI Read
		input                            				axi_rreq_pop,								// Indicates the command has been accepted, high is active
		output		                       				axi_rreq_empty,							// Asserted to indicate a valid command and address, low is active
		output 	[AXI_INFO_WIDTH-1:0]      			axi_rreq_info,							// Burst byte length and Address for the read transaction
		input  	[AXI_DATA_WIDTH-1:0]   					axi_rd_data,								// Read data
		input                           				axi_rdata_push,							// Indicates a valid read data available, high is active
		output  	                      				axi_rdata_full,							// Data ready to be accepted, low is active
			// AXI Write
		input	                  								axi_wreq_pop,								// Indicates the command has been accepted, high is active
		output																	axi_wreq_empty,							// Asserted to indicate a valid command and address, low is active
		output 	[AXI_INFO_WIDTH-1:0]      			axi_wreq_info,							// Burst byte length and Address for the write transaction
		output	[AXI_DATA_WIDTH-1:0]      			axi_wr_data,								// Write data
		input                           				axi_wdata_pop,							// Indicates that the write data is ready to be accepted, high is active
		output  		                      			axi_wdata_empty 						// Asserted to indicate a valid write data, low is active
);


	// Read
	wire																				axi_arreq;
	wire	[AXI_INFO_WIDTH-1:0]									axi_arinfo;
	wire																				axi_arvalid;
	wire																				axi_arlast;
	wire	[AXI_DATA_WIDTH-1:0]									axi_ardata;

	// Write
	wire																				axi_awreq;
	wire	[AXI_INFO_WIDTH-1:0]									axi_awinfo;
	wire																				axi_awresp;
	wire																				axi_awvalid;
	wire																				axi_awlast;
	wire	[AXI_DATA_WIDTH-1:0]									axi_awdata;


	ba_axi_read #(
		.AXI_DATA_WIDTH	 (AXI_DATA_WIDTH),
		.AXI_ADDR_WIDTH	 (AXI_ADDR_WIDTH),
		.AXI_BBYTE_WIDTH (AXI_BBYTE_WIDTH)
	) if_rd (
	  .aclk											(aclk),      									//	input 			 														aclk,
	  .aresetn									(aresetn),     								// 	input 				 													aresetn,
		// BA Parameters
		.POSE_NUM									(POSE_NUM),										//	input		[3:0]														POSE_NUM,
		.LANDMARK_NUM							(LANDMARK_NUM),								//	input		[10:0]													LANDMARK_NUM,
		// AXI Parameters
		.AXI_BLEN_R								(AXI_BLEN_R),									//	input		[8:0]														AXI_BLEN_R,
		.MATB_BYTE_NUM						(MATB_BYTE_NUM),							//	input		[15:0]													MATB_BYTE_NUM,
		.MATE_BYTE_NUM						(MATE_BYTE_NUM),							//	input		[19:0]													MATE_BYTE_NUM,
		.MATC_BYTE_NUM						(MATC_BYTE_NUM),							//	input		[15:0]													MATC_BYTE_NUM,
		.VECV_BYTE_NUM						(VECV_BYTE_NUM),							//	input		[15:0]													VECV_BYTE_NUM,
		.VECW_BYTE_NUM						(VECW_BYTE_NUM),							//	input		[15:0]													VECW_BYTE_NUM,
		.AXI_ADDR_RD_MATB					(AXI_ADDR_RD_MATB),						//	input		[31:0]													AXI_ADDR_RD_MATB,
		.AXI_ADDR_RD_MATE					(AXI_ADDR_RD_MATE),						//	input		[31:0]													AXI_ADDR_RD_MATE,
		.AXI_ADDR_RD_MATC					(AXI_ADDR_RD_MATC),						//	input		[31:0]													AXI_ADDR_RD_MATC,
		.AXI_ADDR_RD_VECV					(AXI_ADDR_RD_VECV),						//	input		[31:0]													AXI_ADDR_RD_VECV,
		.AXI_ADDR_RD_VECW					(AXI_ADDR_RD_VECW),						//	input		[31:0]													AXI_ADDR_RD_VECW,
		// AXI Control IF
		.axi_rd_start							(axi_rd_start),								//	input																		axi_rd_start,
		.axi_rd_finish						(axi_rd_finish),							//	output	reg															axi_rd_finish,
		// AXI Read Ports
		.axi_arreq								(axi_arreq),									//	output                            			axi_arreq,
		.axi_arinfo								(axi_arinfo),									//	output 	[AXI_INFO_WIDTH-1:0]      			axi_arinfo,
		.axi_arvalid							(axi_arvalid),								//	input			                       				axi_arvalid,
		.axi_arlast								(axi_arlast),									//	input			                       				axi_arlast,
		.axi_ardata								(axi_ardata),									//	input  	[AXI_DATA_WIDTH-1:0]   					axi_ardata,
		// AXI Data Output
		.mat_c_rvalid							(mat_c_rvalid),								//	output 																	mat_c_rvalid,
		.mat_c_rdata							(mat_c_rdata),								//	output	[287:0]													mat_c_rdata,
		.mat_e_rvalid							(mat_e_rvalid),								//	output 	[9:0]														mat_e_rvalid,
		.mat_e_rlast							(mat_e_rlast),								//	output 																	mat_e_rlast,
		.mat_e_reol								(mat_e_reol),									//	output																	mat_e_reol,
		.mat_e_rdata							(mat_e_rdata),								//	output	[575:0]													mat_e_rdata,
		.mat_b_rvalid							(mat_b_rvalid),								//	output 																	mat_b_rvalid,
		.mat_b_rdata							(mat_b_rdata),								//	output	[127:0]													mat_b_rdata,
		.vec_v_rvalid							(vec_v_rvalid),								//	output 																	vec_v_rvalid,
		.vec_v_rdata							(vec_v_rdata),								//	output	[127:0]													vec_v_rdata,
		.vec_w_rvalid							(vec_w_rvalid),								//	output 																	vec_w_rvalid,
		.vec_w_rdata							(vec_w_rdata) 								//	output	[127:0]													vec_w_rdata
	);


	ba_axi_write #(
		.AXI_DATA_WIDTH	(AXI_DATA_WIDTH),
		.AXI_ADDR_WIDTH	(AXI_ADDR_WIDTH),
		.AXI_BBYTE_WIDTH(AXI_BBYTE_WIDTH)
	) if_wr (
	  .aclk											(aclk),      									//	input 			 														aclk,
	  .aresetn									(aresetn),     								// 	input 				 													aresetn,
		// AXI Parameters
		.AXI_BLEN_W								(AXI_BLEN_W),									//	input		[8:0]														AXI_BLEN_W,
		.AXI_ADDR_WR_VECXC				(AXI_ADDR_WR_VECXC),					//	input		[31:0]													AXI_ADDR_WR_VECXC,
		.AXI_ADDR_WR_VECXP				(AXI_ADDR_WR_VECXP),					//	input		[31:0]													AXI_ADDR_WR_VECXP,
		// AXI Control IF
		.axi_wr_start							(axi_rw_set),									//	input																		axi_wr_start,
		.axi_wr_finish						(axi_wr_finish),							//	output	reg															axi_wr_finish,
		// AXI Write Ports
		.axi_awreq								(axi_awreq),									//	output                            			axi_awreq,
		.axi_awinfo								(axi_awinfo),									//	output 	[AXI_INFO_WIDTH-1:0]      			axi_awinfo,
		.axi_awresp								(axi_awresp),									//	input			                       				axi_awresp,
		.axi_awvalid							(axi_awvalid),								//	input			                       				axi_awvalid,
		.axi_awlast								(axi_awlast),									//	input			                       				axi_awlast,
		.axi_awdata								(axi_awdata),									//	output 	[AXI_DATA_WIDTH-1:0]   					axi_awdata,
		// AXI Data Input
		.mat_xc_wvalid						(mat_xc_wvalid),							//	input   																mat_xc_wvalid,
		.mat_xc_wlast							(mat_xc_wlast),								//	input 																	mat_xc_wlast,
		.mat_xc_wdata							(mat_xc_wdata),								//	input 	[31:0] 													mat_xc_wdata,
		.mat_xp_wvalid						(mat_xp_wvalid),							//	input   																mat_xp_wvalid,
		.mat_xp_wlast							(mat_xp_wlast),								//	input 																	mat_xp_wlast,
		.mat_xp_wdata							(mat_xp_wdata) 								//	input 	[95:0] 													mat_xp_wdata
	);


	ba_axi_ctrl #(
		.AXI_DATA_WIDTH	(AXI_DATA_WIDTH),
		.AXI_ADDR_WIDTH	(AXI_ADDR_WIDTH),
		.AXI_BBYTE_WIDTH(AXI_BBYTE_WIDTH)
	) if_ctl (
	  .aclk											(aclk),      									//	input 			 														aclk,
	  .aresetn									(aresetn),     								// 	input 				 													aresetn,
		// AXI Read Ports
			// Read
		.axi_arreq								(axi_arreq),									//	input	                            			axi_arreq,
		.axi_arinfo								(axi_arinfo),									//	input 	[AXI_INFO_WIDTH-1:0]      			axi_arinfo,
		.axi_arvalid							(axi_arvalid),								//	output		                       				axi_arvalid,
		.axi_arlast								(axi_arlast),									//	output		                       				axi_arlast,
		.axi_ardata								(axi_ardata),									//	output 	[AXI_DATA_WIDTH-1:0]   					axi_ardata,
		// AXI Write Ports
			// Write
		.axi_awreq								(axi_awreq),									//	input	                            			axi_awreq,
		.axi_awinfo								(axi_awinfo),									//	input 	[AXI_INFO_WIDTH-1:0]      			axi_awinfo,
		.axi_awresp								(axi_awresp),									//	output		                       				axi_awresp,
		.axi_awvalid							(axi_awvalid),								//	output		                       				axi_awvalid,
		.axi_awlast								(axi_awlast),									//	output		                       				axi_awlast,
		.axi_awdata								(axi_awdata),									//	input 	[AXI_DATA_WIDTH-1:0]   					axi_awdata,
		// AXI4 IF
			// AXI Read
		.axi_rreq_pop							(axi_rreq_pop),								//	input                            				axi_rreq_pop,
		.axi_rreq_empty						(axi_rreq_empty),							//	output	reg                      				axi_rreq_empty,
		.axi_rreq_info						(axi_rreq_info),							//	output 	reg	[AXI_INFO_WIDTH-1:0]  			axi_rreq_info,
		.axi_rd_data							(axi_rd_data),								//	input  	[AXI_DATA_WIDTH-1:0]   					axi_rd_data,
		.axi_rdata_push						(axi_rdata_push),							//	input                           				axi_rdata_push,
		.axi_rdata_full						(axi_rdata_full),							//	output  	                      				axi_rdata_full,
			// AXI Write
		.axi_wreq_pop							(axi_wreq_pop),								//	input	                  								axi_wreq_pop,
		.axi_wreq_empty						(axi_wreq_empty),							//	output	reg															axi_wreq_empty,
		.axi_wreq_info						(axi_wreq_info),							//	output 	reg	[AXI_INFO_WIDTH-1:0]  			axi_wreq_info,
		.axi_wr_data							(axi_wr_data),								//	output	[AXI_DATA_WIDTH-1:0]      			axi_wr_data,
		.axi_wdata_pop						(axi_wdata_pop),							//	input                           				axi_wdata_pop,
		.axi_wdata_empty					(axi_wdata_empty) 						//	output  		                      			axi_wdata_empty
	);

endmodule
