//----------------------------------------------------------------------------------------
// File Name		      : ba_axi_ctrl.v
// Author		        	: Yihua Luo
// Description		    : Bundle Adjustment Data AXI Read/Write Control.
// Revision History		:
// Date        	Description
// 2025-06-19 	1.0, Initial release.
//----------------------------------------------------------------------------------------

module ba_axi_ctrl #(
		parameter AXI_DATA_WIDTH		= 128,		// Width of AXI Data

		parameter AXI_ADDR_WIDTH 		= 32,			// Width of AXI Address

		parameter AXI_BBYTE_WIDTH		= 12,			// Width of Burst Byte

		parameter	AXI_INFO_WIDTH		= AXI_ADDR_WIDTH + AXI_BBYTE_WIDTH
)
(
		input 																	aclk,
		input																		aresetn,
		// AXI Read Ports
			// Read
		input	                            			axi_arreq,
		input 	[AXI_INFO_WIDTH-1:0]      			axi_arinfo,
		output		                       				axi_arvalid,
		output		                       				axi_arlast,
		output 	[AXI_DATA_WIDTH-1:0]   					axi_ardata,
		// AXI Write Ports
			// Write
		input	                            			axi_awreq,
		input 	[AXI_INFO_WIDTH-1:0]      			axi_awinfo,
		output		                       				axi_awresp,
		output		                       				axi_awvalid,
		output		                       				axi_awlast,
		input 	[AXI_DATA_WIDTH-1:0]   					axi_awdata,
		// AXI4 IF
			// AXI Read
		input                            				axi_rreq_pop,								// Indicates the command has been accepted, high is active
		output	reg                      				axi_rreq_empty,							// Asserted to indicate a valid command and address, low is active
		output 	reg	[AXI_INFO_WIDTH-1:0]  			axi_rreq_info,							// Burst byte length and Address for the read transaction
		input  	[AXI_DATA_WIDTH-1:0]   					axi_rd_data,								// Read data
		input                           				axi_rdata_push,							// Indicates a valid read data available, high is active
		output  	                      				axi_rdata_full,							// Data ready to be accepted, low is active
			// AXI Write
		input	                  								axi_wreq_pop,								// Indicates the command has been accepted, high is active
		output	reg															axi_wreq_empty,							// Asserted to indicate a valid command and address, low is active
		output 	reg	[AXI_INFO_WIDTH-1:0]  			axi_wreq_info,							// Burst byte length and Address for the write transaction
		output	[AXI_DATA_WIDTH-1:0]      			axi_wr_data,								// Write data
		input                           				axi_wdata_pop,							// Indicates that the write data is ready to be accepted, high is active
		output  		                      			axi_wdata_empty							// Asserted to indicate a valid write data, low is active
);


	localparam READ_IDLE	= 2'd0;
	localparam READ_INFO	= 2'd1;
	localparam READ_COMD	= 2'd2;
	localparam READ_DATA	= 2'd3;

	localparam WRITE_IDLE	= 2'd0;
	localparam WRITE_INFO	= 2'd1;
	localparam WRITE_COMD	= 2'd2;
	localparam WRITE_DATA	= 2'd3;


	// 1	AXI Read
  reg		[1:0]                    							read_cstate;
  reg  	[1:0]                    							read_nstate;

	wire																				read_fifo;
	wire																				read_comd;
	wire																				read_valid;
	wire																				read_cmptd;

		// 1.1	Read request priority
	reg																					rreq_feedback;

	wire																				dpr_re;
	wire	[AXI_INFO_WIDTH-1:0]									dpr_rdata;
	wire																				dpr_empty;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	rreq_feedback <= 1'b0;
	  else if(dpr_re)
	  	rreq_feedback <= 1'b0;
	  else if(axi_arreq)
	  	rreq_feedback <= 1'b1;
	end

		// 1.2	Read request fifo
	assign	dpr_empty = rreq_feedback;
	assign	dpr_re = read_fifo;
	assign	dpr_rdata = axi_arinfo;

		// 1.3	Read fsm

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
				if(dpr_empty)
				  read_nstate = READ_INFO;
				else
				  read_nstate = READ_IDLE;
      end
      READ_INFO :
				read_nstate = READ_COMD;
			READ_COMD :
			begin
				if(axi_rreq_pop)
					read_nstate = READ_DATA;
				else
					read_nstate = READ_COMD;
			end
			READ_DATA :
			begin
				if(read_cmptd)
					read_nstate = READ_IDLE;
				else
					read_nstate = READ_DATA;
			end
		endcase
	end

		// 1.4	Read IF
	reg		[7:0]																	rd_burst_cnt_s1;
	reg		[7:0]																	rd_burst_cnt;
	reg																					read_data_rdy;

	assign	read_fifo  = (read_cstate == READ_INFO);
	assign	read_comd	 = axi_rreq_pop && (read_cstate == READ_COMD);
	assign	read_valid = read_data_rdy && axi_rdata_push && (read_cstate == READ_DATA);
	assign	read_cmptd = read_valid && (rd_burst_cnt == rd_burst_cnt_s1);

	always @(posedge aclk)
	begin
	  if(!aresetn)
    begin
      axi_rreq_info 	<= {AXI_INFO_WIDTH{1'b0}};
      rd_burst_cnt_s1	<= {8{1'b0}};
    end
    else if(read_fifo)
    begin
      axi_rreq_info 	<= dpr_rdata[AXI_INFO_WIDTH-1:0];
      rd_burst_cnt_s1	<= dpr_rdata[AXI_INFO_WIDTH-1:36];
    end
  end

	always @(posedge aclk)
	begin
	  if(!aresetn)
      rd_burst_cnt <= {8{1'b0}};
    else if(read_fifo)
      rd_burst_cnt <= {8{1'b0}};
    else if(read_valid)
    	rd_burst_cnt <= rd_burst_cnt + 1'b1;
  end

	always @(posedge aclk)
	begin
	  if(!aresetn)
      axi_rreq_empty <= 1'b1;
    else if(read_fifo)
      axi_rreq_empty <= 1'b0;
    else if(read_comd)
      axi_rreq_empty <= 1'b1;
  end

	always @(posedge aclk)
	begin
	  if(!aresetn)
			read_data_rdy <= 1'b0;
		else if(read_comd)
			read_data_rdy <= 1'b1;
	  else if(read_cmptd)
			read_data_rdy <= 1'b0;
	end

	assign	axi_rdata_full = !read_data_rdy;

	assign	axi_arvalid = read_valid;
	assign	axi_arlast	= read_cmptd;
	assign	axi_ardata	= axi_rd_data;


	// 2	AXI Write
  reg		[1:0]                    							write_cstate;
  reg  	[1:0]                    							write_nstate;

	wire																				write_fifo;
	wire																				write_comd;
	wire																				write_valid;
	wire																				write_cmptd;

		// 2.1	Write request priority
	reg																					wreq_feedback;

	wire																				dpw_re;
	wire	[AXI_INFO_WIDTH-1:0]									dpw_rdata;
	wire																				dpw_empty;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	wreq_feedback <= 1'b0;
	  else if(dpw_re)
	  	wreq_feedback <= 1'b0;
	  else if(axi_awreq)
	  	wreq_feedback <= 1'b1;
	end

	assign	axi_awresp = wreq_feedback & dpw_re;

		// 2.2	Write request fifo
	assign	dpw_empty = wreq_feedback;
	assign	dpw_re = write_fifo;
	assign	dpw_rdata = axi_awinfo;

		// 2.3	Write fsm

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
				if(dpw_empty)
				  write_nstate = WRITE_INFO;
				else
				  write_nstate = WRITE_IDLE;
      end
      WRITE_INFO :
				write_nstate = WRITE_COMD;
			WRITE_COMD :
			begin
				if(axi_wreq_pop)
					write_nstate = WRITE_DATA;
				else
					write_nstate = WRITE_COMD;
			end
			WRITE_DATA :
			begin
				if(write_cmptd)
					write_nstate = WRITE_IDLE;
				else
					write_nstate = WRITE_DATA;
			end
		endcase
	end

		// 2.4	Write IF
	reg		[7:0]																	wr_burst_cnt_s1;
	reg		[7:0]																	wr_burst_cnt;
	reg																					write_data_rdy;

	assign	write_fifo  = (write_cstate == WRITE_INFO);
	assign	write_comd	= axi_wreq_pop && (write_cstate == WRITE_COMD);
	assign	write_valid = write_data_rdy && axi_wdata_pop && (write_cstate == WRITE_DATA);
	assign	write_cmptd = write_valid && (wr_burst_cnt == wr_burst_cnt_s1);

	always @(posedge aclk)
	begin
	  if(!aresetn)
    begin
      axi_wreq_info 	<= {AXI_INFO_WIDTH{1'b0}};
      wr_burst_cnt_s1	<= {8{1'b0}};
    end
    else if(write_fifo)
    begin
      axi_wreq_info 	<= dpw_rdata[AXI_INFO_WIDTH-1:0];
      wr_burst_cnt_s1	<= dpw_rdata[AXI_INFO_WIDTH-1:36];
    end
  end

	always @(posedge aclk)
	begin
	  if(!aresetn)
      wr_burst_cnt <= {8{1'b0}};
    else if(write_fifo)
      wr_burst_cnt <= {8{1'b0}};
    else if(write_valid)
    	wr_burst_cnt <= wr_burst_cnt + 1'b1;
  end

	always @(posedge aclk)
	begin
	  if(!aresetn)
      axi_wreq_empty <= 1'b1;
    else if(write_fifo)
      axi_wreq_empty <= 1'b0;
    else if(write_comd)
      axi_wreq_empty <= 1'b1;
  end

	always @(posedge aclk)
	begin
	  if(!aresetn)
			write_data_rdy <= 1'b0;
		else if(write_comd)
			write_data_rdy <= 1'b1;
	  else if(write_cmptd)
			write_data_rdy <= 1'b0;
	end

	assign	axi_wdata_empty = !write_data_rdy;

	assign	axi_awvalid = write_valid;
	assign	axi_awlast	= write_cmptd;
	assign	axi_wr_data = axi_awdata;

endmodule
