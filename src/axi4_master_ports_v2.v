module  axi4_master_ports_v2  #(parameter MAddrWidth  = 32   // Addr Width , MLengWidth  = 8
                                     , MStandScale = 3    // Scale of Standing Transactions
                                     , MDataScale  = 4    // Scale of Data Width
                                     , BurstWidth  = 12
                                     , ReqWidth    = MAddrWidth + BurstWidth
                                     , MLengWidth  = 8
                                     , MDataWidth  = 8 << MDataScale // Data Width 
                                     , MaskWidth   = MDataWidth / 8
                                     )
(input   										aclk
,input   										aresetn    
// -------------------------readying port-------------------------------------
,output		[1:0]     				rerror_idc  // bit-1: rlast Error; bit-0: rresp Error
// --------------------------------------------------------------------------
,output                  		rreq_pop
,input  	[ReqWidth - 1:0]	rreq_info   // 4-bit BurstSizeMinus1 + addr
,input                   		rreq_empty  // request ready if !rd_req_empty
// ----------------------------------------------------------------------------
,output 	[MDataWidth-1:0] 	rd_data    	// data
,output                  		rdata_push
,input                   		rdata_full  // data buffer ready for next data if !data_full
// ----------------------------------------------------------------------------
,output 	[MLengWidth-1:0] 	arlen
,output 	[MAddrWidth-1:0] 	araddr     	// 
,output                  		arvalid    	// master request pending (FIFO not empty)
,input                   		arready    	// request accepted by BUS
// ----------------------------------------------------------------------------
,input  	[MDataWidth-1:0] 	rdata
,input  	[1:0]            	rresp
,input                   		rlast      	// last data in burst
,input                   		rvalid     	// data fetched by BUS
,output                  		rready     	// data buffer ready for receiving (FIFO not full)
//---------------------------writing port-------------------------------------
,output  	             			werror_idc  // bit-0: bresp Error
,output  	             			wtrans_ack
,output                  		wresp_stand // just for bresp timeout reporting
// ---------------------w------------------------------------------------------
,output                 		wreq_pop
,input  	[ReqWidth - 1:0] 	wreq_info   // 4-bit BurstSizeMinus1 + addr
,input                   		wreq_empty  // request pending if !req_empty (FIFO not empty)
// ----------------------------------------------------------------------------
,input  	[MDataWidth-1:0] 	wr_data    	// data
,output                  		wdata_pop
,input                   		wdata_empty // data buffer ready if !data_empty (FIFO not empty)
// ----------------------------------------------------------------------------
,output 	[MLengWidth-1:0] 	awlen
,output 	[MAddrWidth-1:0] 	awaddr     	// 
,output                  		awvalid    	// master request pending (FIFO not empty)
,input                   		awready    	// request accepted by BUS
// ----------------------------------------------------------------------------
,output 	[MDataWidth-1:0] 	wdata
,output 	[MaskWidth -1:0] 	wstrb      	// 
,output                  		wlast      	// last data in burst
,output                  		wvalid     	// data buffer ready (FIFO not empty)
,input                   		wready     	// data fetched by BUS
// ----------------------------------------------------------------------------
,input  	[1:0]            	bresp
,input                   		bvalid     	// transaction acknowledged
,output  	             			bready     	// standing transactions

);

wire 		[15:0]  wwstrb;

assign wstrb[15:0] = {
						wwstrb[ 0],wwstrb[ 1],wwstrb[ 2],wwstrb[ 3],
						wwstrb[ 4],wwstrb[ 5],wwstrb[ 6],wwstrb[ 7],
						wwstrb[ 8],wwstrb[ 9],wwstrb[10],wwstrb[11],
						wwstrb[12],wwstrb[13],wwstrb[14],wwstrb[15]};

axi_mst_reading_port_v2 #( MAddrWidth, MLengWidth,MStandScale, MDataScale, MDataWidth, BurstWidth, ReqWidth) read_port
(.aclk      (aclk )
,.aresetn   (aresetn) 
,.error_idc (rerror_idc) 
,.req_pop   (rreq_pop)
,.req_info  (rreq_info) 
,.req_empty (rreq_empty) 
,.rd_data   (rd_data  ) 
,.data_push (rdata_push)
,.data_full (rdata_full) 
,.arlen     (arlen    )
,.araddr    (araddr   ) 
,.arvalid   (arvalid  ) 
,.arready   (arready  ) 
,.rdata     (rdata    )
,.rresp     (rresp    )
,.rlast     (rlast    ) 
,.rvalid    (rvalid   ) 
,.rready    (rready   ) 
);

axi_mst_writing_port_v2  #( MAddrWidth, MLengWidth, MStandScale, MDataScale, MDataWidth, MaskWidth, BurstWidth, ReqWidth) write_port
(.aclk       (aclk      )
,.aresetn    (aresetn   ) 
,.error_idc  (werror_idc )
,.trans_ack  (wtrans_ack )
,.resp_stand (wresp_stand)
,.req_pop    (wreq_pop   )
,.req_info   (wreq_info  )
,.req_empty  (wreq_empty )
,.wr_data    (wr_data   )
,.data_pop   (wdata_pop  )
,.data_empty (wdata_empty)
,.awlen      (awlen     )
,.awaddr     (awaddr    )
,.awvalid    (awvalid   )
,.awready    (awready   ) 
,.wdata      (wdata     )
,.wstrb      (wwstrb     ) 
,.wlast      (wlast     ) 
,.wvalid     (wvalid    ) 
,.wready     (wready    ) 
,.bresp      (bresp     )
,.bvalid     (bvalid    ) 
,.bready     (bready    ) 
);

endmodule
// ----------------------------------------------------------------------------
// ------------------------- AXI Master Reading Port --------------------------
// ----------------------------------------------------------------------------
module  axi_mst_reading_port_v2  #(parameter MAddrWidth  = 32   // Addr Width , MLengWidth  = 8
                                        , MLengWidth  = 8
                                        , MStandScale = 3    // Scale of Standing Transactions
                                        , MDataScale  = 4    // Scale of Data Width
                                        , MDataWidth  = 8 << MDataScale // Data Width 
                                        , BurstWidth  = 12
                                        , ReqWidth    = MAddrWidth + BurstWidth
                                        )
// ----------------------------------------------------------------------------
(input   										aclk
,input   										aresetn    
// ----------------------------------------------------------------------------
,output		reg   [1:0]     	error_idc  	// bit-1: rlast Error; bit-0: rresp Error
// ----------------------------------------------------------------------------
,output                  		req_pop
,input		[ReqWidth - 1:0] 	req_info   	// 4-bit BurstSizeMinus1 + addr
,input                   		req_empty  	// request ready if !rd_req_empty
// ----------------------------------------------------------------------------
,output 	[MDataWidth-1:0] 	rd_data    	// data
,output                  		data_push
,input                   		data_full  	// data buffer ready for next data if !data_full
// ----------------------------------------------------------------------------
,output 	[MLengWidth-1:0] 	arlen
,output 	[MAddrWidth-1:0] 	araddr     	// 
,output                  		arvalid    	// master request pending (FIFO not empty)
,input                   		arready    	// request accepted by BUS
// ----------------------------------------------------------------------------
,input  	[MDataWidth-1:0] 	rdata
,input  	[1:0]            	rresp
,input                   		rlast      	// last data in burst
,input                   		rvalid     	// data fetched by BUS
,output                  		rready     	// data buffer ready for receiving (FIFO not full)
);
// ----------------------------------------------------------------------------
// --------------------- Burst Splitting over 4K Boundary ---------------------
// ----------------------------------------------------------------------------
localparam  MaskWidth = MDataWidth / 8;
// ----------------------------------------------------------------------------
wire [MaskWidth  : 0] data_idc;     // {data_last, data_mask}
wire [BurstWidth-1:0] burst_span;

wire burst_valid;
wire burst_fetch;
wire data_run;
wire data_valid;
// ----------------------------------------------------------------------------
axi_burst_counting_v2  #(MDataScale, MAddrWidth, BurstWidth, MStandScale, MaskWidth, ReqWidth) i_burst_counting
(.aresetn     (aresetn     )
,.aclk        (aclk        )
,.req_pop     (req_pop     )
,.req_info    (req_info    )
,.req_empty   (req_empty   )
,.burst_valid (burst_valid )
,.burst_fetch (burst_fetch )
,.burst_span  (burst_span  )
,.head_addr   (araddr      )
,.data_run    (data_run    )
,.data_idc    (data_idc    )
,.data_valid  (data_valid  )
);
// ----------------------------------------------------------------------------
// -------------------- Data Buffer for better port timing --------------------
// ----------------------------------------------------------------------------
wire   dbuf_full, dbuf_empty;
// ----------------------------------------------------------------------------
assign data_push = !dbuf_empty && !data_full;
// -----------------------------------------------------------------------------
rolling_fifo_v2  #(MDataWidth, 2, 0) i_rff_rdata
(.nreset  (aresetn   )
,.clock   (aclk      )
,.clear   (1'b0      )
,.push    (data_valid)
,.pop     (data_push )
,.full    (dbuf_full )
,.empty   (dbuf_empty)
,.dout    (rd_data   )
,.din     (rdata     )
);
// ----------------------------------------------------------------------------
reg  [MStandScale:0] standing_trans;  
// ----------------------------------------------------------------------------
always @ (posedge aclk)
    if (~aresetn) begin
        standing_trans <= 0;
    end else begin
        case ({rready && rvalid && rlast, burst_fetch})
            2'b01   : standing_trans <= standing_trans + 1;
            2'b10   : standing_trans <= standing_trans - 1;
            default : ;
        endcase // {rready && rvalid && rlast, burst_fetch}
    end
// ----------------------------------------------------------------------------
// --------------------------- AXI Response Coding ----------------------------
// ----------------------------------------------------------------------------
localparam  RESP_OKAY   = 2'b00    // Normal access ok, or Exclusive access failure
         ,  RESP_EXOKAY = 2'b01    // Exclusive access ok
         ,  RESP_SLVERR = 2'b10    // Slave error
         ,  RESP_DECERR = 2'b11    // Decode error by interconnect
         ;
// ----------------------------------------------------------------------------
// ----------------------- ERROR Detection & Reporting ------------------------
// ----------------------------------------------------------------------------
wire  data_last = data_idc[MaskWidth];
// ----------------------------------------------------------------------------
always @ (posedge aclk)
    if (~aresetn) begin
        error_idc <= 0; 
    end else if (data_valid) begin
        error_idc[1] <= error_idc[1] || rlast != data_last;
        error_idc[0] <= error_idc[0] || rresp[1]; // if not RESP_OKAY / RESP_EXOKAY 
    end
// ----------------------------------------------------------------------------
assign  arlen   = burst_span[BurstWidth-1:MDataScale];
assign  arvalid = burst_valid && ~&standing_trans;    // closed @ maximum standing_trans
assign  rready  = data_run    &&  !dbuf_full;
// ----------------------------------------------------------------------------
assign  burst_fetch = arready && arvalid;
assign  data_valid  =  rready &&  rvalid;
// ----------------------------------------------------------------------------
endmodule // axi_mst_reading_port_v2
// ----------------------------------------------------------------------------
// ------------------------- AXI Master Writing Port --------------------------
// ----------------------------------------------------------------------------
module  axi_mst_writing_port_v2  #(parameter MAddrWidth  = 32   // Addr Width
                                        , MLengWidth  = 8
                                        , MStandScale = 3    // Scale of Standing Transactions
                                        , MDataScale  = 4    // Scale of Data Width
                                        , MDataWidth  = 8 << MDataScale // Data Width 
                                        , MaskWidth   = MDataWidth / 8
                                        , BurstWidth  = 12
                                        , ReqWidth    = MAddrWidth + BurstWidth
                                        )
// ----------------------------------------------------------------------------
(input   										aclk
,input   										aresetn    
// ----------------------------------------------------------------------------
,output		reg             	error_idc  	// bit-0: bresp Error
,output		reg             	trans_ack
,output                  		resp_stand 	// just for bresp timeout reporting
// ----------------------------------------------------------------------------
,output                 	 	req_pop
,input		[ReqWidth - 1:0] 	req_info   	// 4-bit BurstSizeMinus1 + addr
,input                   		req_empty  	// request pending if !req_empty (FIFO not empty)
// ----------------------------------------------------------------------------
,input  	[MDataWidth-1:0] 	wr_data    	// data
,output                  		data_pop
,input                   		data_empty 	// data buffer ready if !data_empty (FIFO not empty)
// ----------------------------------------------------------------------------
,output 	[MLengWidth-1:0] 	awlen
,output 	[MAddrWidth-1:0] 	awaddr     	// 
,output                  		awvalid    	// master request pending (FIFO not empty)
,input                   		awready    	// request accepted by BUS
// ----------------------------------------------------------------------------
,output 	[MDataWidth-1:0] 	wdata
,output 	[MaskWidth -1:0] 	wstrb      	// 
,output                  		wlast      	// last data in burst
,output                  		wvalid     	// data buffer ready (FIFO not empty)
,input                   		wready     	// data fetched by BUS
// ----------------------------------------------------------------------------
,input  	[1:0]            	bresp
,input                   		bvalid     	// transaction acknowledged
,output  	reg             	bready     	// standing transactions
);
// ----------------------------------------------------------------------------
// --------------------- Burst Splitting over 4K Boundary ---------------------
// ----------------------------------------------------------------------------
wire [MaskWidth  : 0] data_idc;     // {data_last, data_mask}
wire [MAddrWidth-1:0] head_addr;
wire [BurstWidth-1:0] burst_span;
wire 				  	burst_valid;
wire					bst_prefetch;
wire 					data_run;
wire 					extra_burst;
wire 					data_valid;
// ----------------------------------------------------------------------------
axi_burst_counting_v2  #(MDataScale, MAddrWidth, BurstWidth, MStandScale, MaskWidth, ReqWidth) i_burst_counting
(.aresetn     (aresetn     )
,.aclk        (aclk        )
,.req_pop     (req_pop     )
,.req_info    (req_info    )
,.req_empty   (req_empty   )
,.burst_valid (burst_valid )
,.burst_fetch (bst_prefetch)
,.extra_burst (extra_burst )
,.burst_span  (burst_span  )
,.head_addr   (head_addr   )
,.data_run    (data_run    )
,.data_idc    (data_idc    )
,.data_valid  (data_valid  )
);
// ----------------------------------------------------------------------------
// ---------------- Burst Info Buffer to Avoid wvalid Deadlock ----------------
// ----------------------------------------------------------------------------
wire  [MLengWidth+MAddrWidth-1:0] burst_info;   // {word_span, head_addr}
wire  [MLengWidth+MAddrWidth-1:0] bst_info = {burst_span[BurstWidth-1:MDataScale], head_addr};
wire 	burst_fetch;
wire 	burst_full;
wire 	burst_empty;
// ----------------------------------------------------------------------------
rolling_fifo_v2 #(MLengWidth + MAddrWidth, 2, 0) i_rff_waddr
(.nreset      (aresetn     )
,.clock       (aclk        )
,.clear       (1'b0        )
,.push        (bst_prefetch)
,.pop         (burst_fetch )
,.full        (burst_full  )
,.empty       (burst_empty )
,.dout        (burst_info  )
,.din         (bst_info    )
);
// ----------------------------------------------------------------------------
assign  bst_prefetch = !burst_full && burst_valid;
// ----------------------------------------------------------------------------
// -------------------- Data Buffer for better port timing --------------------
// ----------------------------------------------------------------------------
wire   dbuf_empty, dbuf_full;
// ----------------------------------------------------------------------------
assign data_pop = !dbuf_full && !data_empty;
// ----------------------------------------------------------------------------
rolling_fifo_v2 #(MDataWidth, 2, 0) i_rff_wdata
(.nreset      (aresetn    )
,.clock       (aclk       )
,.clear       (1'b0       )
,.push        (data_pop   )
,.pop         (data_valid )
,.full        (dbuf_full  )
,.empty       (dbuf_empty )
,.dout        (wdata      )
,.din         (wr_data    )
);
// ----------------------------------------------------------------------------
// ------------------------- RESP Channel Handshaking -------------------------
// ----------------------------------------------------------------------------
reg   [MStandScale:0] standing_trans, standing_next, extra_standing;
// ----------------------------------------------------------------------------
assign resp_stand = |standing_trans;
// ----------------------------------------------------------------------------
always @ (*) 
    case ({bready && bvalid, burst_fetch})
        2'b01   : standing_next = standing_trans + 1;
        2'b10   : standing_next = standing_trans - 1;
        default : standing_next = standing_trans;
    endcase // {bready && bvalid, burst_fetch}
// ----------------------------------------------------------------------------
always @ (posedge aclk)
    if (~aresetn) begin
        bready <= 0;
        trans_ack <= 0;
        standing_trans <= 0;
    end else begin
        bready <= |standing_next;
        trans_ack <= bvalid && bready && !extra_standing;
        standing_trans <= standing_next;
    end
// ----------------------------------------------------------------------------
always @ (posedge aclk)
    if (~aresetn) begin
        extra_standing <= 0;
    end else if (extra_standing) begin
        case ({bvalid && bready, extra_burst})
            2'b01 : extra_standing <= extra_standing + 1;
            2'b10 : extra_standing <= extra_standing - 1;
        endcase
    end else begin  //
        extra_standing <= extra_standing + extra_burst;
    end
// ----------------------------------------------------------------------------
// --------------------------- AXI Response Coding ----------------------------
// ----------------------------------------------------------------------------
localparam  RESP_OKAY   = 2'b00    // Normal access ok, or Exclusive access failure
         ,  RESP_EXOKAY = 2'b01    // Exclusive access ok
         ,  RESP_SLVERR = 2'b10    // Slave error
         ,  RESP_DECERR = 2'b11    // Decode error by interconnect
         ;
// ----------------------------------------------------------------------------
always @ (posedge aclk)
    if (~aresetn) begin
        error_idc <= 0; 
    end else if (bready && bvalid) begin
        error_idc <= error_idc || bresp[1];  
    end
// ----------------------------------------------------------------------------
assign {wlast, wstrb } =  data_idc;
assign {awlen, awaddr} = burst_info;
// ----------------------------------------------------------------------------
assign  awvalid = !burst_empty && ~&standing_trans;
assign  wvalid  = !dbuf_empty  && data_run;
// ----------------------------------------------------------------------------
assign  burst_fetch = awready  && awvalid;
assign  data_valid  =  wready  &&  wvalid;
// ----------------------------------------------------------------------------
endmodule // axi_mst_writing_port_v2
// ----------------------------------------------------------------------------
// --------------------- Burst Splitting & Data Counting ----------------------
// ----------------------------------------------------------------------------
module   axi_burst_counting_v2  #(parameter MDataScale = 4
                                       , MAddrWidth = 32
                                       , BurstWidth = 12   // <= 12, 4K
                                       , StandScale = 2
                                       , MaskWidth  = 1 << MDataScale
                                       , ReqWidth   = MAddrWidth + BurstWidth
                                       )
// ----------------------------------------------------------------------------
(input   										aresetn
,input   										aclk
,output  										req_pop
,input   										req_empty
,output  										burst_valid	// !burst_empty && !mask_full
,input   										burst_fetch	//  valid burst request issued to BUS
,output  										extra_burst
,input   										data_valid
,output  	reg  							data_run   	// data pending
,output 	[MaskWidth  : 0] 	data_idc   	// {data_last, data_mask}
,input  	[ReqWidth - 1:0] 	req_info   	// 
,output 	[MAddrWidth-1:0] 	head_addr  	// word aligned
,output 	[BurstWidth-1:0] 	burst_span 	// word_num_minus_1
);
// ----------------------------------------------------------------------------
// --------------------- Burst Splitting over 4K Boundary ---------------------
// ----------------------------------------------------------------------------
reg  [ 1:0] split_idc;
reg  [11:0] split_span;
reg  [MAddrWidth-1:0] split_addr;
// ----------------------------------------------------------------------------
wire [BurstWidth-1:0] req_span    = req_info[ReqWidth-1:MAddrWidth];
wire [MAddrWidth-1:0] addr_last   = req_info[MAddrWidth-1:0] + req_span;
wire [BurstWidth-1:0] offset_span = req_info[MDataScale-1:0] + req_span;
// ----------------------------------------------------------------------------
wire [BurstWidth+MAddrWidth-1:0] burst_split = (split_idc) ? {split_span, split_addr} : {offset_span, req_info[MAddrWidth-1:0]};
// ----------------------------------------------------------------------------
wire   burst_full, burst_empty, burst_push, mask_full, mask_empty;
// ----------------------------------------------------------------------------
assign burst_valid = !burst_empty && !mask_full;    // burst 
wire   split_ready = !burst_full  && !req_empty;    // split 
wire   split_flag  =  addr_last[12] ^ req_info[12]; // burst over 4K Boundary detected
// ----------------------------------------------------------------------------
assign extra_burst = !burst_full &&  split_idc[0];
assign burst_push  = split_ready && (split_idc    || !split_flag);
assign   req_pop   = split_ready && (split_idc[1] || !split_flag);
// ----------------------------------------------------------------------------
// leading   burst: req_addr ==> 'hFFF (4K Boundary - 1), split_span = 'hFFF - req_addr[11:0]
// remaining burst: 'h000(4K Boundary)  ==>  addr_last  , split_span =        addr_last[11:0]
// ----------------------------------------------------------------------------
always @ (posedge aclk)
    if (~aresetn) begin
        split_idc  <= 0;
        split_addr <= 0;
        split_span <= 0;
    end else if (split_idc) begin
        split_span <=  addr_last[11:0];    // remaining burst after 4K Boundary
        split_addr <= {addr_last[MAddrWidth-1:12], 12'h0};    // the remaining burst starting from 4K Boundary
        if (!burst_full) split_idc <= {split_idc,  1'b0};
    end else if (split_ready && split_flag) begin
        split_span <= req_info[MDataScale-1:0] + ~req_info[11:0]; 
        split_addr <= req_info[MAddrWidth-1:0];
        split_idc  <= 1;
    end
// ----------------------------------------------------------------------------
wire  [BurstWidth+MAddrWidth-1:0] burst_info;
// ----------------------------------------------------------------------------
assign {burst_span, head_addr} = {burst_info[BurstWidth+MAddrWidth-1:MDataScale], {MDataScale{1'b0}}};
// ----------------------------------------------------------------------------
rolling_fifo_v2  #(MAddrWidth + BurstWidth, 2, 1) i_rff_burst    // {burst_span, head_addr}
(.nreset  (aresetn    )
,.clock   (aclk       )
,.clear   (1'b0       )
,.push    (burst_push )
,.pop     (burst_fetch)
,.full    (burst_full )
,.empty   (burst_empty)
,.dout    (burst_info )
,.din     (burst_split)
);
// ----------------------------------------------------------------------------
// ------------------------------ Data Counting -------------------------------
// ----------------------------------------------------------------------------
localparam  StandingNumber = 2 ** StandScale
         ,  MaskInfoWidth  = MaskWidth * 2 + BurstWidth - MDataScale
         ;
// ----------------------------------------------------------------------------
wire   [MaskInfoWidth-1:0] wd_info, word_info;
wire   [MaskWidth-1:0] full_word_mask = {MaskWidth{1'b1}};
// ----------------------------------------------------------------------------
assign  wd_info[MaskInfoWidth-1:2*MaskWidth] = burst_span[BurstWidth-1:MDataScale];              // word_span
assign  wd_info[MaskWidth*2-1  :  MaskWidth] = full_word_mask << ~burst_span[MDataScale-1:0];    // tail_mask
assign  wd_info[MaskWidth - 1  :          0] = full_word_mask >>  burst_info[MDataScale-1:0];    // head_mask
// ----------------------------------------------------------------------------
wire  [BurstWidth-MDataScale-1:0] word_span;
wire  [MaskWidth-1:0] tail_mask, head_mask;
// ----------------------------------------------------------------------------
assign {word_span, tail_mask, head_mask} = word_info;
// ----------------------------------------------------------------------------
reg   [BurstWidth-MDataScale-1:0] data_count;      // from BurstSizeMinus1 down to 0
reg   [MaskWidth-1:0] data_mask;
// ----------------------------------------------------------------------------
wire   data_last = !data_count;
wire   mask_pop  =  data_last && data_valid;
// ----------------------------------------------------------------------------
assign data_idc  = {data_last, data_mask};
// ----------------------------------------------------------------------------
rolling_fifo_v2  #(MaskInfoWidth, StandingNumber, 1)  i_rff_mask
(.nreset  (aresetn    )
,.clock   (aclk       )
,.clear   (1'b0       )
,.push    (burst_fetch)
,.pop     (mask_pop   )
,.full    (mask_full  )
,.empty   (mask_empty )
,.dout    (word_info  )
,.din     (wd_info    )
);
// ----------------------------------------------------------------------------
always @ (posedge aclk)
    if (~aresetn) begin
        data_count <= -1;
        data_mask  <= -1;
        data_run   <=  0;
    end else if (data_run) begin
        if (data_valid) begin
            data_count <=  data_count - 1;
            data_mask  <= (data_count == 1) ? tail_mask : -1;
            data_run   <= |data_count;
        end
    end else if (!mask_empty) begin
        data_count <=  word_span;
        data_mask  <= (word_span) ? head_mask : head_mask & tail_mask;
        data_run   <=  1;
    end
// ----------------------------------------------------------------------------
`ifdef CVPE_RTL_SIMULATION_
// ----------------------------------------------------------------------------
reg  [1:0] violation_idc = 0;
// ----------------------------------------------------------------------------
initial begin
    @ (posedge(|violation_idc)) repeat (16) @(aclk);
    $display(" axi_burst_counting %m stopped with violation @ %8.4f ms ..", $time / 1e6);
    $stop;
end
// ----------------------------------------------------------------------------
always @(posedge aclk)
    if (req_pop) begin
        //violation_idc[0] <= violation_idc[0] || req_info[2:0]; // any non-alignment address
        case (^req_info)
            0,  1   : ;
            default : violation_idc[1] <= 1;
        endcase // ^req_info
    end
// ----------------------------------------------------------------------------
`endif
// ----------------------------------------------------------------------------
endmodule // axi_burst_counting_v2
// ----------------------------------------------------------------------------

