//----------------------------------------------------------------------------------------
// File Name		      : ba_ctrl.v
// Author		        	: Yihua Luo
// Description		    : Bundle Adjustment Computing Control.
// Revision History		: 
// Date        	Description
// 2026-06-17 	1.0, Initial release.
//----------------------------------------------------------------------------------------

module ba_ctrl 
(
		input 																	aclk,
		input																		aresetn,
		// IP Control
		input																		ba_running,
		output	reg															ba_finished,
		// BA Control
		input																		IP_INT_CLEAR,
		output																	ba_set,
		output																	axi_rd_start,
		input																		axi_rd_finish,
		input																		axi_wr_finish,
		input																		xc_finish,
		input																		xp_finish,
		// IP Interrupt
		output	reg															IRQ
);


	localparam	CORE_IDLE				= 3'h0;
	localparam 	CORE_DDR_GOTO		= 3'h1;
	localparam 	CORE_DDR_READ		= 3'h2;
	localparam 	CORE_DXC_CALC		= 3'h3;
	localparam 	CORE_DXP_CALC		= 3'h4;
	localparam 	CORE_DDR_WRITE	= 3'h5;
	localparam 	CORE_FINISHED		= 3'h6;


	// 1	FSM
  reg		[2:0]                    							core_cstate;
  reg  	[2:0]                    							core_nstate;
  reg		[3:0]																	set_cnt;

	always @(posedge aclk)
	begin
	  if(!aresetn)
			core_cstate <= CORE_IDLE;
		else
		  core_cstate <= core_nstate;
	end

  always @(*)
	begin
		case(core_cstate)
			CORE_IDLE :
			begin
				if(ba_running)
				  core_nstate = CORE_DDR_GOTO;
				else
				  core_nstate = CORE_IDLE;
      end
      CORE_DDR_GOTO:
      begin
      	if(set_cnt == 4'd15)
      		core_nstate = CORE_DDR_READ;
      	else
      		core_nstate = CORE_DDR_GOTO;
			end
			CORE_DDR_READ :
			begin
				if(axi_rd_finish)
					core_nstate = CORE_DXC_CALC;
				else
					core_nstate = CORE_DDR_READ;
      end
      CORE_DXC_CALC :
			begin
				if(xc_finish)
				  core_nstate = CORE_DXP_CALC;
				else
				  core_nstate = CORE_DXC_CALC;
      end
      CORE_DXP_CALC :
			begin
				if(xp_finish)
				  core_nstate = CORE_DDR_WRITE;
				else
				  core_nstate = CORE_DXP_CALC;
			end
			CORE_DDR_WRITE :
			begin
				if(axi_wr_finish)
				  core_nstate = CORE_FINISHED;
				else
				  core_nstate = CORE_DDR_WRITE;
			end
      CORE_FINISHED :
			begin
				if(set_cnt == 4'd15)
				  core_nstate = CORE_IDLE;
				else
				  core_nstate = CORE_FINISHED;
      end
      default : core_nstate = CORE_IDLE;
		endcase
	end

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	set_cnt <= 4'd0;
	  else if((core_cstate == CORE_DDR_GOTO) || (core_cstate == CORE_FINISHED))
	  	set_cnt <= set_cnt + 1'b1;
	  else
	  	set_cnt <= 4'd0;
	end

	assign	ba_set = core_cstate == CORE_DDR_GOTO;
	assign	axi_rd_start = core_cstate == CORE_DDR_GOTO && set_cnt == 4'd15;

	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	ba_finished <= 1'b0;
	  else
	  	ba_finished <= (core_cstate == CORE_FINISHED) && (set_cnt == 4'd7);
	end


	// 2	Interrupt Processing
	always @(posedge aclk)
	begin
	  if(!aresetn)
	  	IRQ <= 1'b0;
	  else if(ba_finished)
	  	IRQ <= 1'b1;
	  else if(IP_INT_CLEAR)
	  	IRQ <= 1'b0;
	end

endmodule
