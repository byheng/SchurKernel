//----------------------------------------------------------------------------------------
// File Name		      : BA_top.v
// Author		        	: Yihua Luo
// Description		    : Bundle Adjustment(BA).
// Revision History		:
// Date        	Description
// 2025-07-14 	1.0, Initial release.
//----------------------------------------------------------------------------------------

module BA_top #(
        parameter AXI_WRID_WIDTH		= 3				// Width of ID Length
    )
    (
        // Clock and Reset
        input                										pclk,
        input                										presetn,
        input 																	aclk,
        input																		aresetn,
        // APB Slave
        input                										apb_psel,
        input                										apb_penable,
        input		[15:0]        									apb_paddr,
        input  	[2:0]         									apb_pprot,
        input  	[3:0]         									apb_pstrb,
        input                										apb_pwrite,
        input  	[31:0] 													apb_pwdata,
        output 		           										apb_pready,
        output               										apb_pslverr,
        output  [31:0] 													apb_prdata,
        // AXI Master
        // AXI Read Address
        output	[7:0] 													axi_arlen,									// Read burst length
        output	[31:0] 													axi_araddr,     						// Read address
        output                  								axi_arvalid,    						// Read address valid
        input                   								axi_arready,    						// Read address ready
        output	[AXI_WRID_WIDTH-1:0]						axi_arid,										// Read address ID
        output	[2:0]														axi_arsize,									// Read burst size
        output	[1:0]														axi_arburst,								// Read burst type
        output	[3:0]														axi_arcache,								// Read cache type
        output	[2:0]														axi_arprot,									// Read protection type
        output	[3:0]														axi_arqos,									// Read quality of service
        // AXI Read Data
        input  	[127:0] 												axi_rdata,									// Read data
        input  	[1:0]            								axi_rresp,									// Read response
        input                   								axi_rlast,      						// Read last data in burst
        input                   								axi_rvalid,     						// Read response valid
        output                  								axi_rready,     						// Read response ready
        input		[AXI_WRID_WIDTH-1:0]						axi_rid,										// Read response ID
        // AXI Write Address
        output 	[7:0] 													axi_awlen,									// Write burst length
        output 	[31:0] 													axi_awaddr,   							// Write address
        output                  								axi_awvalid,    						// Write address valid
        input                   								axi_awready,    						// Write address ready
        output	[AXI_WRID_WIDTH-1:0]						axi_awid,										// Write address ID
        output	[2:0]														axi_awsize,									// Write burst size
        output	[1:0]														axi_awburst,								// Write burst type
        output	[3:0]														axi_awcache,								// Write cache type
        output	[2:0]														axi_awprot,									// Write protection type
        output	[3:0]														axi_awqos,									// Write quality of service
        // AXI Write Data
        output 	[127:0] 												axi_wdata,									// Write data
        output 	[15:0] 													axi_wstrb,      						// Write strobes
        output                  								axi_wlast,      						// Write last data in burst
        output                  								axi_wvalid,     						// Write data valid
        input                   								axi_wready,     						// Write data ready
        // AXI Write Response
        input  	[1:0]            								axi_bresp,									// Write response
        input                   								axi_bvalid,     						// Write response valid
        output  	             									axi_bready,     						// Write response ready
        input		[AXI_WRID_WIDTH-1:0]						axi_bid,										// Write response ID
        // Interrupt
        output																	IRQ
    );


    //*****************************************************************************
    // Internal Parameters
    //*****************************************************************************
    localparam	AXI_DATA_WIDTH		= 128;																// Width of AXI Data
    localparam	AXI_ADDR_WIDTH 		= 32;																	// Width of AXI Address
    localparam	AXI_STAND_SCALE		= 3;  																// Scale of Standing Transactions
    localparam	AXI_DATA_SCALE		= 4;  																// Width of Scale Data
    localparam	AXI_BBYTE_WIDTH		= 12;																	// Width of Burst Byte
    localparam	AXI_LENG_WIDTH		= 8;																	// Width of Burst Length
    localparam	AXI_INFO_WIDTH		= AXI_ADDR_WIDTH + AXI_BBYTE_WIDTH;		// Width of AXI Information Length
    localparam	AXI_MASK_WIDTH		= AXI_DATA_WIDTH / 8;									// Width of Write Strobes


    //*****************************************************************************
    // Internal Register and Wire Declarations
    //*****************************************************************************
    wire	ba_running;
    wire	ba_finished;
    wire	IP_INT_CLEAR;

    // BA Parameters
    wire	[3:0]		POSE_NUM;
    wire	[10:0]		LANDMARK_NUM;
    wire	[5:0]		mat_dim;			// POSE_NUM*6-2
    wire	[5:0]		mat_dim_m;			// POSE_NUM*6-1
    wire	[5:0]		mat_dim_n;			// POSE_NUM*6

    // AXI
    wire	[8:0]		AXI_BLEN_R;
    wire	[8:0]		AXI_BLEN_W;
    wire	[15:0]		MATB_BYTE_NUM;			  	// B matrix byte number
    wire	[19:0]		MATE_BYTE_NUM;            	// E matrix byte number
    wire	[15:0]		MATC_BYTE_NUM;            	// C matrix byte number
    wire	[15:0]		VECV_BYTE_NUM;            	// V vector byte number
    wire	[15:0]		VECW_BYTE_NUM;            	// W vector byte number
    wire	[31:0]		AXI_ADDR_RD_MATB;         	// B matrix read initial address
    wire	[31:0]		AXI_ADDR_RD_MATE;         	// E matrix read initial address
    wire	[31:0]		AXI_ADDR_RD_MATC;         	// C matrix read initial address
    wire	[31:0]		AXI_ADDR_RD_VECV;			// V vector read initial address
    wire	[31:0]		AXI_ADDR_RD_VECW;			// W vector read initial address
    wire	[31:0]		AXI_ADDR_WR_VECXC;			// Xc vector write initial address
    wire	[31:0]		AXI_ADDR_WR_VECXP;			// Xp vector write initial address

    wire															axi_rreq_pop;
    wire															axi_rreq_empty;
    wire 	[AXI_INFO_WIDTH-1:0]    	axi_rreq_info;
    wire 	[AXI_DATA_WIDTH-1:0]   		axi_rd_data;
    wire															axi_rdata_push;
    wire															axi_rdata_full;
    wire															axi_wreq_pop;
    wire															axi_wreq_empty;
    wire 	[AXI_INFO_WIDTH-1:0]    	axi_wreq_info;
    wire	[AXI_DATA_WIDTH-1:0]    	axi_wr_data;
    wire															axi_wdata_pop;
    wire															axi_wdata_empty;

    wire															ba_set;
    wire															axi_rd_start;
    wire															axi_rd_finish;
    wire															axi_wr_finish;
    wire															xc_finish;
    wire															xp_finish;

    wire															mat_xc_wvalid;
    wire															mat_xc_wlast;
    wire 	[31:0] 											mat_xc_wdata;
    wire															mat_xp_wvalid;
    wire															mat_xp_wlast;
    wire 	[95:0] 											mat_xp_wdata;

    wire															mat_c_rvalid;
    wire 	[287:0]											mat_c_rdata;								// One 3x3 matrix, 9 data per matrix, 32bit per data
    wire 	[9:0]												mat_e_rvalid;
    wire															mat_e_rlast;
    wire															mat_e_reol;
    wire 	[575:0]											mat_e_rdata;								// One 6x3 matrix, 18 data per matrix, 32bit per data
    wire															mat_b_rvalid;
    wire 	[127:0]											mat_b_rdata;								// One 6x6 matrix, 36 data per matrix, 32bit per data
    wire															vec_v_rvalid;
    wire 	[127:0]											vec_v_rdata;								// One 6x1 matrix, 6 data per matrix, 32bit per data
    wire															vec_w_rvalid;
    wire 	[127:0]											vec_w_rdata;								// One 3x1 matrix, 3 data per matrix, 32bit per data

    wire															mat_dec_done;
    wire 	[3:0]																	axi_state_port;




    //*****************************************************************************
    // APB Slave IF
    //*****************************************************************************

    apb_if_ba apb (
                  // Clock and Reset
                  .pclk											(pclk),												//	input     															pclk,
                  .presetn									(presetn),										//	input     															presetn,
                  .aclk											(aclk),												//	input 																	aclk,
                  .aresetn									(aresetn),										//	input																		aresetn,
                  // APB IF Signals
                  .apb_psel									(apb_psel),										//	input                										apb_psel,
                  .apb_penable							(apb_penable),								//	input                										apb_penable,
                  .apb_paddr								(apb_paddr),									//	input		[15:0]        									apb_paddr,
                  .apb_pprot								(apb_pprot),									//	input  	[2:0]         									apb_pprot,
                  .apb_pstrb								(apb_pstrb),									//	input  	[3:0]         									apb_pstrb,
                  .apb_pwrite								(apb_pwrite),									//	input                										apb_pwrite,
                  .apb_pwdata								(apb_pwdata),									//	input  	[31:0] 													apb_pwdata,
                  .apb_pready								(apb_pready),									//	output 			           									apb_pready,
                  .apb_pslverr							(apb_pslverr),								//	output               										apb_pslverr,
                  .apb_prdata								(apb_prdata),									//	output  [31:0] 													apb_prdata,
                  // IP Control
                  .ba_running								(ba_running),									//	output	reg															ba_running,
                  .ba_finished							(ba_finished),								//	input																		ba_finished,
                  .IP_INT_CLEAR							(IP_INT_CLEAR),								//	output	reg															IP_INT_CLEAR,
                  // BA Parameters
                  .POSE_NUM									(POSE_NUM),										//	output	reg	[3:0]												POSE_NUM,
                  .LANDMARK_NUM							(LANDMARK_NUM),								//	output	reg	[10:0]											LANDMARK_NUM,
                  .mat_dim									(mat_dim),										//	output	[5:0]														mat_dim,
                  .mat_dim_m								(mat_dim_m),									//	output	[5:0]														mat_dim_m,
                  .mat_dim_n								(mat_dim_n),									//	output	reg	[5:0]												mat_dim_n,
                  // AXI Parameters
                  .AXI_BLEN_R								(AXI_BLEN_R),									//	output	[8:0]														AXI_BLEN_R,
                  .AXI_BLEN_W								(AXI_BLEN_W),									//	output	[8:0]														AXI_BLEN_W,
                  .MATB_BYTE_NUM						(MATB_BYTE_NUM),							//	output	reg	[15:0]											MATB_BYTE_NUM,
                  .MATE_BYTE_NUM						(MATE_BYTE_NUM),							//	output	reg	[19:0]											MATE_BYTE_NUM,
                  .MATC_BYTE_NUM						(MATC_BYTE_NUM),							//	output	reg	[15:0]											MATC_BYTE_NUM,
                  .VECV_BYTE_NUM						(VECV_BYTE_NUM),							//	output	reg	[15:0]											VECV_BYTE_NUM,
                  .VECW_BYTE_NUM						(VECW_BYTE_NUM),							//	output	reg	[15:0]											VECW_BYTE_NUM,
                  .AXI_ADDR_RD_MATB					(AXI_ADDR_RD_MATB),						//	output	reg	[31:0]											AXI_ADDR_RD_MATB,
                  .AXI_ADDR_RD_MATE					(AXI_ADDR_RD_MATE),						//	output	reg	[31:0]											AXI_ADDR_RD_MATE,
                  .AXI_ADDR_RD_MATC					(AXI_ADDR_RD_MATC),						//	output	reg	[31:0]											AXI_ADDR_RD_MATC,
                  .AXI_ADDR_RD_VECV					(AXI_ADDR_RD_VECV),						//	output	reg	[31:0]											AXI_ADDR_RD_VECV,
                  .AXI_ADDR_RD_VECW					(AXI_ADDR_RD_VECW),						//	output	reg	[31:0]											AXI_ADDR_RD_VECW,
                  .AXI_ADDR_WR_VECXC				(AXI_ADDR_WR_VECXC),					//	output	reg	[31:0]											AXI_ADDR_WR_VECXC,
                  .AXI_ADDR_WR_VECXP				(AXI_ADDR_WR_VECXP) 					//	output	reg	[31:0]											AXI_ADDR_WR_VECXP
              );


    //*****************************************************************************
    // AXI Master IF
    //*****************************************************************************

    axi4_if #(
                .AXI_DATA_WIDTH	(AXI_DATA_WIDTH),
                .AXI_ADDR_WIDTH	(AXI_ADDR_WIDTH),
                .AXI_STAND_SCALE(AXI_STAND_SCALE),
                .AXI_DATA_SCALE	(AXI_DATA_SCALE),
                .AXI_BBYTE_WIDTH(AXI_BBYTE_WIDTH),
                .AXI_LENG_WIDTH	(AXI_LENG_WIDTH),
                .AXI_WRID_WIDTH	(AXI_WRID_WIDTH)
            ) axi (
                .aclk											(aclk),												//	input 			 														aclk,
                .aresetn									(aresetn),										//	input 			 														aresetn,
                // AXI IF
                // AXI Read
                .axi_rreq_pop							(axi_rreq_pop),								//	output                            			axi_rreq_pop,
                .axi_rreq_empty						(axi_rreq_empty),							//	input		                       					axi_rreq_empty,
                .axi_rreq_info						(axi_rreq_info),							//	input 	[AXI_INFO_WIDTH-1:0]      			axi_rreq_info,
                .axi_rd_data							(axi_rd_data),								//	output  [AXI_DATA_WIDTH-1:0]   					axi_rd_data,
                .axi_rdata_push						(axi_rdata_push),							//	output                           				axi_rdata_push,
                .axi_rdata_full						(axi_rdata_full),							//	input  	                      					axi_rdata_full,
                // AXI Write
                .axi_wreq_pop							(axi_wreq_pop),								//	output	                  							axi_wreq_pop,
                .axi_wreq_empty						(axi_wreq_empty),							//	input																		axi_wreq_empty,
                .axi_wreq_info						(axi_wreq_info),							//	input 	[AXI_INFO_WIDTH-1:0]      			axi_wreq_info,
                .axi_wr_data							(axi_wr_data),								//	input		[AXI_DATA_WIDTH-1:0]      			axi_wr_data,
                .axi_wdata_pop						(axi_wdata_pop),							//	output                           				axi_wdata_pop,
                .axi_wdata_empty					(axi_wdata_empty),						//	input  		                      				axi_wdata_empty,
                // AXI Ports
                // AXI Read Address
                .axi_arlen								(axi_arlen),									//	output 	[AXI_LENG_WIDTH-1:0] 						axi_arlen,
                .axi_araddr								(axi_araddr),									//	output 	[AXI_ADDR_WIDTH-1:0] 						axi_araddr,
                .axi_arvalid							(axi_arvalid),								//	output                  								axi_arvalid,
                .axi_arready							(axi_arready),								//	input                   								axi_arready,
                .axi_arid									(axi_arid),										//	output	[AXI_WRID_WIDTH-1:0]						axi_arid,
                .axi_arsize								(axi_arsize),									//	output	[2:0]														axi_arsize,
                .axi_arburst							(axi_arburst),								//	output	[1:0]														axi_arburst,
                .axi_arcache							(axi_arcache),								//	output	[3:0]														axi_arcache,
                .axi_arprot								(axi_arprot),									//	output	[2:0]														axi_arprot,
                .axi_arqos								(axi_arqos),									//	output	[3:0]														axi_arqos,
                // AXI Read Data
                .axi_rdata								(axi_rdata),									//	input  	[AXI_DATA_WIDTH-1:0] 						axi_rdata,
                .axi_rresp								(axi_rresp),									//	input  	[1:0]            								axi_rresp,
                .axi_rlast								(axi_rlast),									//	input                   								axi_rlast,
                .axi_rvalid								(axi_rvalid),									//	input                   								axi_rvalid,
                .axi_rready								(axi_rready),									//	output                  								axi_rready,
                .axi_rid									(axi_rid),										//	input		[AXI_WRID_WIDTH-1:0]						axi_rid,
                // AXI Write Address
                .axi_awlen								(axi_awlen),									//	output 	[AXI_LENG_WIDTH-1:0] 						axi_awlen,
                .axi_awaddr								(axi_awaddr),									//	output 	[AXI_ADDR_WIDTH-1:0] 						axi_awaddr,
                .axi_awvalid							(axi_awvalid),								//	output                  								axi_awvalid,
                .axi_awready							(axi_awready),								//	input                   								axi_awready,
                .axi_awid									(axi_awid),										//	output	[AXI_WRID_WIDTH-1:0]						axi_awid,
                .axi_awsize								(axi_awsize),									//	output	[2:0]														axi_awsize,
                .axi_awburst							(axi_awburst),								//	output	[1:0]														axi_awburst,
                .axi_awcache							(axi_awcache),								//	output	[3:0]														axi_awcache,
                .axi_awprot								(axi_awprot),									//	output	[2:0]														axi_awprot,
                .axi_awqos								(axi_awqos),									//	output	[3:0]														axi_awqos,
                // AXI Write Data
                .axi_wdata								(axi_wdata),									//	output 	[AXI_DATA_WIDTH-1:0] 						axi_wdata,
                .axi_wstrb								(axi_wstrb),									//	output 	[AXI_MASK_WIDTH-1:0] 						axi_wstrb,
                .axi_wlast								(axi_wlast),									//	output                  								axi_wlast,
                .axi_wvalid								(axi_wvalid),									//	output                  								axi_wvalid,
                .axi_wready								(axi_wready),									//	input                   								axi_wready,
                // AXI Write Response
                .axi_bresp								(axi_bresp),									//	input  	[1:0]            								axi_bresp,
                .axi_bvalid								(axi_bvalid),									//	input                   								axi_bvalid,
                .axi_bready								(axi_bready),									//	output  	             									axi_bready,
                .axi_bid									(axi_bid),										//	input		[AXI_WRID_WIDTH-1:0]						axi_bid,
                // State Message
                .state_port								(axi_state_port)							//	output	[3:0]														state_port
            );


    //*****************************************************************************
    // AXI Master Interface Control
    //*****************************************************************************

    ba_axi_ifc #(
                   .AXI_DATA_WIDTH	(AXI_DATA_WIDTH),
                   .AXI_ADDR_WIDTH	(AXI_ADDR_WIDTH),
                   .AXI_BBYTE_WIDTH(AXI_BBYTE_WIDTH)
               ) axi_ifc (
                   .aclk											(aclk),												//	input 																	aclk,
                   .aresetn									(aresetn),										//	input																		aresetn,
                   // BA Parameters
                   .POSE_NUM									(POSE_NUM),										//	input		[3:0]														POSE_NUM,
                   .LANDMARK_NUM							(LANDMARK_NUM),								//	input		[10:0]													LANDMARK_NUM,
                   // AXI Parameters
                   .AXI_BLEN_R								(AXI_BLEN_R),									//	input		[8:0]														AXI_BLEN_R,
                   .AXI_BLEN_W								(AXI_BLEN_W),									//	input		[8:0]														AXI_BLEN_W,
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
                   .AXI_ADDR_WR_VECXC				(AXI_ADDR_WR_VECXC),					//	input		[31:0]													AXI_ADDR_WR_VECXC,
                   .AXI_ADDR_WR_VECXP				(AXI_ADDR_WR_VECXP),					//	input		[31:0]													AXI_ADDR_WR_VECXP,
                   // AXI Control IF
                   .axi_rw_set								(ba_set),											//	input																		axi_rw_set,
                   .axi_rd_start							(axi_rd_start),								//	input																		axi_rd_start,
                   .axi_rd_finish						(axi_rd_finish),							//	output																	axi_rd_finish,
                   .axi_wr_finish						(axi_wr_finish),							//	output																	axi_wr_finish,
                   // AXI Data Input
                   .mat_xc_wvalid						(mat_xc_wvalid),							//	input   																mat_xc_wvalid,
                   .mat_xc_wlast							(mat_xc_wlast),								//	input 																	mat_xc_wlast,
                   .mat_xc_wdata							(mat_xc_wdata),								//	input 	[31:0] 													mat_xc_wdata,
                   .mat_xp_wvalid						(mat_xp_wvalid),							//	input   																mat_xp_wvalid,
                   .mat_xp_wlast							(mat_xp_wlast),								//	input 																	mat_xp_wlast,
                   .mat_xp_wdata							(mat_xp_wdata),								//	input 	[95:0] 													mat_xp_wdata,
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
                   .vec_w_rdata							(vec_w_rdata),								//	output	[127:0]													vec_w_rdata,
                   // AXI4 IF
                   // AXI Read
                   .axi_rreq_pop							(axi_rreq_pop),								//	input                            				axi_rreq_pop,
                   .axi_rreq_empty						(axi_rreq_empty),							//	output		                       				axi_rreq_empty,
                   .axi_rreq_info						(axi_rreq_info),							//	output 	[AXI_INFO_WIDTH-1:0]      			axi_rreq_info,
                   .axi_rd_data							(axi_rd_data),								//	input  	[AXI_DATA_WIDTH-1:0]   					axi_rd_data,
                   .axi_rdata_push						(axi_rdata_push),							//	input                           				axi_rdata_push,
                   .axi_rdata_full						(axi_rdata_full),							//	output  	                      				axi_rdata_full,
                   // AXI Write
                   .axi_wreq_pop							(axi_wreq_pop),								//	input	                  								axi_wreq_pop,
                   .axi_wreq_empty						(axi_wreq_empty),							//	output																	axi_wreq_empty,
                   .axi_wreq_info						(axi_wreq_info),							//	output 	[AXI_INFO_WIDTH-1:0]      			axi_wreq_info,
                   .axi_wr_data							(axi_wr_data),								//	output	[AXI_DATA_WIDTH-1:0]      			axi_wr_data,
                   .axi_wdata_pop						(axi_wdata_pop),							//	input                           				axi_wdata_pop,
                   .axi_wdata_empty					(axi_wdata_empty) 						//	output  		                      			axi_wdata_empty
               );


    //*****************************************************************************
    // Bundle Adjustment Core
    //*****************************************************************************

    ba_core core (
                .aclk											(aclk),												//	input 																	aclk,
                .aresetn									(aresetn),										//	input																		aresetn,
                // BA Parameters
                .POSE_NUM									(POSE_NUM),										//	input		[3:0]														POSE_NUM,
                .LANDMARK_NUM							(LANDMARK_NUM),								//	input		[10:0]													LANDMARK_NUM,
                .mat_dim									(mat_dim),										//	input		[5:0]														mat_dim,
                .mat_dim_m								(mat_dim_m),									//	input		[5:0]														mat_dim_m,
                .mat_dim_n								(mat_dim_n),									//	input		[5:0]														mat_dim_n,
                // BA Control
                .ba_set										(ba_set),											//	input																		ba_set,
                .mat_dec_done							(mat_dec_done),								//	output																	mat_dec_done,
                // Matrix and Vector Source Data Input
                .mat_c_rvalid							(mat_c_rvalid),								//	input																		mat_c_rvalid,
                .mat_c_rdata							(mat_c_rdata),								//	input		[287:0]													mat_c_rdata,
                .mat_e_rvalid							(mat_e_rvalid),								//	input		[9:0]														mat_e_rvalid,
                .mat_e_rlast							(mat_e_rlast),								//	input																		mat_e_rlast,
                .mat_e_reol								(mat_e_reol),									//	input																		mat_e_reol,
                .mat_e_rdata							(mat_e_rdata),								//	input		[575:0]													mat_e_rdata,
                .mat_b_rvalid							(mat_b_rvalid),								//	input																		mat_b_rvalid,
                .mat_b_rdata							(mat_b_rdata),								//	input		[127:0]													mat_b_rdata,
                .vec_v_rvalid							(vec_v_rvalid),								//	input																		vec_v_rvalid,
                .vec_v_rdata							(vec_v_rdata),								//	input		[127:0]													vec_v_rdata,
                .vec_w_rvalid							(vec_w_rvalid),								//	input																		vec_w_rvalid,
                .vec_w_rdata							(vec_w_rdata),								//	input		[127:0]													vec_w_rdata,
                // Delta xc Data AXI Push
                .mat_xc_valid							(mat_xc_wvalid),							//	output																	mat_xc_valid,
                .mat_xc_last							(mat_xc_wlast),								//	output																	mat_xc_last,
                .mat_xc_data							(mat_xc_wdata),								//	output	[31:0]													mat_xc_data,
                // Delta xp Data AXI Push
                .mat_xp_valid							(mat_xp_wvalid),							//	output																	mat_xp_valid,
                .mat_xp_last							(mat_xp_wlast),								//	output																	mat_xp_last,
                .mat_xp_data							(mat_xp_wdata) 								//	output	[95:0]													mat_xp_data
            );


    //*****************************************************************************
    // BA Control
    //*****************************************************************************

    ba_ctrl ctrl (
                .aclk											(aclk),												//	input 																	aclk,
                .aresetn									(aresetn),										//	input																		aresetn,
                // IP Control
                .ba_running								(ba_running),									//	input																		ba_running,
                .ba_finished							(ba_finished),								//	output	reg															ba_finished,
                // BA Control
                .IP_INT_CLEAR							(IP_INT_CLEAR),								//	input																		IP_INT_CLEAR,
                .ba_set										(ba_set),											//	output																	ba_set,
                .axi_rd_start							(axi_rd_start),								//	output																	axi_rd_start,
                .axi_rd_finish						(axi_rd_finish),							//	input																		axi_rd_finish,
                .axi_wr_finish						(axi_wr_finish),							//	input																		axi_wr_finish,
                .xc_finish								(xc_finish),									//	input																		xc_finish,
                .xp_finish								(xp_finish),									//	input																		xp_finish,
                // IP Interrupt
                .IRQ											(IRQ)													//	output	reg															IRQ
            );

endmodule
