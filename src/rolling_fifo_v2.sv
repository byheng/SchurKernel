// ----------------------------------------------------------------------------
// ---------------- FIFO over Rolling Addressed Register Words ----------------
// ----------------------------------------------------------------------------
// ---- NOTE      : ONE or TWO clocks latency from push to pop for 1st data.
// ----------------------------------------------------------------------------
// ---- ATTENTION : dout may be combinational output from DataDepth-to-1 MUX w/o Prefetching
// ----------------------------------------------------------------------------
module   rolling_fifo_v2  #(parameter DataWidth = 8   // word bits
                                 , DataDepth = 8   // word number
                                 , PrefetchingFlag = DataDepth > 4    // buffered output if more than 4 words
                                 )
// ----------------------------------------------------------------------------
(input   nreset     // ASynchronous Reset
,input   clock
,input   clear      // Synchronous  Reset, tie to 1'b0 for optimization if not used
,input   push
,input   pop
,output  empty
,output  reg full
,input  [DataWidth-1:0] din
,output [DataWidth-1:0] dout    // ATTENTION : combinational output from DataDepth-to-1 MUX w/o Prefetching
,output  reg [$clog2(DataDepth):0] level   // i.e., [AddrWidth:0], could be used for almost control
);
// ---------------------------------------------------------------------------
localparam AddrWidth       = $clog2(DataDepth)  // clog2 defined by Verilog-2005, but tools only support it in SystemVerilog mode
         , DataDepthMinus1 = DataDepth - 1
         ;
// ---------------------------------------------------------------------------
// Note : by instantiation, Exponential_Full_Flag and Word_Prefetching_Flag should be constant 0 or 1,
//        and expected to be optimized away after synthesis
// ---------------------------------------------------------------------------
wire  Exponential_Full_Flag = DataDepth == 2 ** AddrWidth;
wire  Word_Prefetching_Flag = PrefetchingFlag;
// ----------------------------------------------------------------------------
reg   prefetched, empty_flag;
// ----------------------------------------------------------------------------
wire   read  = (Word_Prefetching_Flag) ? !empty_flag && (pop || !prefetched) : pop;
assign empty = (Word_Prefetching_Flag) ? !prefetched : empty_flag;
// ----------------------------------------------------------------------------
reg  [AddrWidth - 1 : 0] raddr, waddr;
reg  [AddrWidth     : 0] next_level;
// ----------------------------------------------------------------------------
always @ (*) 
    case ({read, push})
        2'b01   : next_level = level + 1;
        2'b10   : next_level = level - 1;
        default : next_level = level;
    endcase // case {read, push}
// ----------------------------------------------------------------------------
always @ (posedge clock)
    if (~nreset) begin
        empty_flag <= 1;
        prefetched <= 0;
    end else if (clear) begin
        empty_flag <= 1;
        prefetched <= 0;
    end else begin
        empty_flag <= (next_level==0);
        case ({pop, read})
            2'b01 : prefetched <= 1;
            2'b10 : prefetched <= 0;
            default : ;
        endcase // {pop, read}
    end
// ----------------------------------------------------------------------------
always @ (posedge clock) 
    if(~nreset) begin
        waddr <= 0;
        raddr <= 0;
        level <= 0;
        full  <= 0;
    end else if (clear) begin
        waddr <= 0;
        raddr <= 0;
        level <= 0;
        full  <= 0;
    end else begin
        level <= next_level;
        full <= (Exponential_Full_Flag) ? next_level[AddrWidth] : DataDepth == next_level;
        if (push) waddr <= (Exponential_Full_Flag) ? waddr + 1 : (DataDepthMinus1 == waddr ? 0 : waddr + 1);
        if (read) raddr <= (Exponential_Full_Flag) ? raddr + 1 : (DataDepthMinus1 == raddr ? 0 : raddr + 1);
    end
// ----------------------------------------------------------------------------
reg  [DataWidth * DataDepth - 1 : 0] rff_data;
reg  [DataWidth - 1 : 0] rdata, rd_data;
// ----------------------------------------------------------------------------
assign  dout = (Word_Prefetching_Flag) ? rd_data : rdata;
// ----------------------------------------------------------------------------
always @ (posedge clock) if (read) rd_data <= rdata;
always @ (posedge clock) if (push) rff_data[DataWidth * waddr + DataWidth - 1 -: DataWidth] <= din;
// ----------------------------------------------------------------------------
always @ (*) rdata = rff_data[DataWidth * raddr + DataWidth - 1 -: DataWidth];
// ----------------------------------------------------------------------------
`ifdef CVPE_RTL_SIMULATION_
// ----------------------------------------------------------------------------
reg [1:0] violation_idc = 0;
// ----------------------------------------------------------------------------
initial begin
    @ (posedge(|violation_idc)) repeat (16) @(clock);
    $display(" rolling_fifo %m stopped with violation @ %8.4f ..", $time / 1e6);
    $stop;
end
// ----------------------------------------------------------------------------
always @(posedge clock) violation_idc <= violation_idc | {push & full, pop & empty};
// ----------------------------------------------------------------------------
always @(posedge clock) if (push & full) $display(" rolling_fifo %m  OverFlow @ %8.4f ..", $time / 1e6);
always @(posedge clock) if (pop & empty) $display(" rolling_fifo %m UnderFlow @ %8.4f ..", $time / 1e6);
// ----------------------------------------------------------------------------
`endif
// ----------------------------------------------------------------------------
endmodule // rolling_fifo

