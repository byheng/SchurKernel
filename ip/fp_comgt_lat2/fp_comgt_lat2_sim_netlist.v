// Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
// --------------------------------------------------------------------------------
// Tool Version: Vivado v.2022.2 (win64) Build 3671981 Fri Oct 14 05:00:03 MDT 2022
// Date        : Tue Aug 19 14:00:18 2025
// Host        : DESKTOP-VV9IV1M running 64-bit major release  (build 9200)
// Command     : write_verilog -force -mode funcsim
//               d:/work2024/Temp1/FL_DIV_IP/IP.gen/sources_1/ip/fp_comgt_lat2/fp_comgt_lat2_sim_netlist.v
// Design      : fp_comgt_lat2
// Purpose     : This verilog netlist is a functional simulation representation of the design and should not be modified
//               or synthesized. This netlist cannot be used for SDF annotated simulation.
// Device      : xczu19eg-ffvc1760-2L-e
// --------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

(* CHECK_LICENSE_TYPE = "fp_comgt_lat2,floating_point_v7_1_15,{}" *) (* DowngradeIPIdentifiedWarnings = "yes" *) (* X_CORE_INFO = "floating_point_v7_1_15,Vivado 2022.2" *) 
(* NotValidForBitStream *)
module fp_comgt_lat2
   (aclk,
    aresetn,
    s_axis_a_tvalid,
    s_axis_a_tdata,
    s_axis_b_tvalid,
    s_axis_b_tdata,
    m_axis_result_tvalid,
    m_axis_result_tdata);
  (* X_INTERFACE_INFO = "xilinx.com:signal:clock:1.0 aclk_intf CLK" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME aclk_intf, ASSOCIATED_BUSIF S_AXIS_OPERATION:M_AXIS_RESULT:S_AXIS_C:S_AXIS_B:S_AXIS_A, ASSOCIATED_RESET aresetn, ASSOCIATED_CLKEN aclken, FREQ_HZ 10000000, FREQ_TOLERANCE_HZ 0, PHASE 0.0, INSERT_VIP 0" *) input aclk;
  (* X_INTERFACE_INFO = "xilinx.com:signal:reset:1.0 aresetn_intf RST" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME aresetn_intf, POLARITY ACTIVE_LOW, INSERT_VIP 0" *) input aresetn;
  (* X_INTERFACE_INFO = "xilinx.com:interface:axis:1.0 S_AXIS_A TVALID" *) input s_axis_a_tvalid;
  (* X_INTERFACE_INFO = "xilinx.com:interface:axis:1.0 S_AXIS_A TDATA" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME S_AXIS_A, TDATA_NUM_BYTES 4, TDEST_WIDTH 0, TID_WIDTH 0, TUSER_WIDTH 0, HAS_TREADY 0, HAS_TSTRB 0, HAS_TKEEP 0, HAS_TLAST 0, FREQ_HZ 100000000, PHASE 0.0, LAYERED_METADATA undef, INSERT_VIP 0" *) input [31:0]s_axis_a_tdata;
  (* X_INTERFACE_INFO = "xilinx.com:interface:axis:1.0 S_AXIS_B TVALID" *) input s_axis_b_tvalid;
  (* X_INTERFACE_INFO = "xilinx.com:interface:axis:1.0 S_AXIS_B TDATA" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME S_AXIS_B, TDATA_NUM_BYTES 4, TDEST_WIDTH 0, TID_WIDTH 0, TUSER_WIDTH 0, HAS_TREADY 0, HAS_TSTRB 0, HAS_TKEEP 0, HAS_TLAST 0, FREQ_HZ 100000000, PHASE 0.0, LAYERED_METADATA undef, INSERT_VIP 0" *) input [31:0]s_axis_b_tdata;
  (* X_INTERFACE_INFO = "xilinx.com:interface:axis:1.0 M_AXIS_RESULT TVALID" *) output m_axis_result_tvalid;
  (* X_INTERFACE_INFO = "xilinx.com:interface:axis:1.0 M_AXIS_RESULT TDATA" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME M_AXIS_RESULT, TDATA_NUM_BYTES 1, TDEST_WIDTH 0, TID_WIDTH 0, TUSER_WIDTH 0, HAS_TREADY 0, HAS_TSTRB 0, HAS_TKEEP 0, HAS_TLAST 0, FREQ_HZ 100000000, PHASE 0.0, LAYERED_METADATA undef, INSERT_VIP 0" *) output [7:0]m_axis_result_tdata;

  wire \<const0> ;
  wire aclk;
  wire aresetn;
  wire [0:0]\^m_axis_result_tdata ;
  wire m_axis_result_tvalid;
  wire [31:0]s_axis_a_tdata;
  wire s_axis_a_tvalid;
  wire [31:0]s_axis_b_tdata;
  wire s_axis_b_tvalid;
  wire NLW_inst_m_axis_result_tlast_UNCONNECTED;
  wire NLW_inst_s_axis_a_tready_UNCONNECTED;
  wire NLW_inst_s_axis_b_tready_UNCONNECTED;
  wire NLW_inst_s_axis_c_tready_UNCONNECTED;
  wire NLW_inst_s_axis_operation_tready_UNCONNECTED;
  wire [7:1]NLW_inst_m_axis_result_tdata_UNCONNECTED;
  wire [0:0]NLW_inst_m_axis_result_tuser_UNCONNECTED;

  assign m_axis_result_tdata[7] = \<const0> ;
  assign m_axis_result_tdata[6] = \<const0> ;
  assign m_axis_result_tdata[5] = \<const0> ;
  assign m_axis_result_tdata[4] = \<const0> ;
  assign m_axis_result_tdata[3] = \<const0> ;
  assign m_axis_result_tdata[2] = \<const0> ;
  assign m_axis_result_tdata[1] = \<const0> ;
  assign m_axis_result_tdata[0] = \^m_axis_result_tdata [0];
  GND GND
       (.G(\<const0> ));
  (* C_ACCUM_INPUT_MSB = "32" *) 
  (* C_ACCUM_LSB = "-31" *) 
  (* C_ACCUM_MSB = "32" *) 
  (* C_A_FRACTION_WIDTH = "24" *) 
  (* C_A_TDATA_WIDTH = "32" *) 
  (* C_A_TUSER_WIDTH = "1" *) 
  (* C_A_WIDTH = "32" *) 
  (* C_BRAM_USAGE = "0" *) 
  (* C_B_FRACTION_WIDTH = "24" *) 
  (* C_B_TDATA_WIDTH = "32" *) 
  (* C_B_TUSER_WIDTH = "1" *) 
  (* C_B_WIDTH = "32" *) 
  (* C_COMPARE_OPERATION = "4" *) 
  (* C_C_FRACTION_WIDTH = "24" *) 
  (* C_C_TDATA_WIDTH = "32" *) 
  (* C_C_TUSER_WIDTH = "1" *) 
  (* C_C_WIDTH = "32" *) 
  (* C_FIXED_DATA_UNSIGNED = "0" *) 
  (* C_HAS_ABSOLUTE = "0" *) 
  (* C_HAS_ACCUMULATOR_A = "0" *) 
  (* C_HAS_ACCUMULATOR_PRIMITIVE_A = "0" *) 
  (* C_HAS_ACCUMULATOR_PRIMITIVE_S = "0" *) 
  (* C_HAS_ACCUMULATOR_S = "0" *) 
  (* C_HAS_ACCUM_INPUT_OVERFLOW = "0" *) 
  (* C_HAS_ACCUM_OVERFLOW = "0" *) 
  (* C_HAS_ACLKEN = "0" *) 
  (* C_HAS_ADD = "0" *) 
  (* C_HAS_ARESETN = "1" *) 
  (* C_HAS_A_TLAST = "0" *) 
  (* C_HAS_A_TUSER = "0" *) 
  (* C_HAS_B = "1" *) 
  (* C_HAS_B_TLAST = "0" *) 
  (* C_HAS_B_TUSER = "0" *) 
  (* C_HAS_C = "0" *) 
  (* C_HAS_COMPARE = "1" *) 
  (* C_HAS_C_TLAST = "0" *) 
  (* C_HAS_C_TUSER = "0" *) 
  (* C_HAS_DIVIDE = "0" *) 
  (* C_HAS_DIVIDE_BY_ZERO = "0" *) 
  (* C_HAS_EXPONENTIAL = "0" *) 
  (* C_HAS_FIX_TO_FLT = "0" *) 
  (* C_HAS_FLT_TO_FIX = "0" *) 
  (* C_HAS_FLT_TO_FLT = "0" *) 
  (* C_HAS_FMA = "0" *) 
  (* C_HAS_FMS = "0" *) 
  (* C_HAS_INVALID_OP = "0" *) 
  (* C_HAS_LOGARITHM = "0" *) 
  (* C_HAS_MULTIPLY = "0" *) 
  (* C_HAS_OPERATION = "0" *) 
  (* C_HAS_OPERATION_TLAST = "0" *) 
  (* C_HAS_OPERATION_TUSER = "0" *) 
  (* C_HAS_OVERFLOW = "0" *) 
  (* C_HAS_RECIP = "0" *) 
  (* C_HAS_RECIP_SQRT = "0" *) 
  (* C_HAS_RESULT_TLAST = "0" *) 
  (* C_HAS_RESULT_TUSER = "0" *) 
  (* C_HAS_SQRT = "0" *) 
  (* C_HAS_SUBTRACT = "0" *) 
  (* C_HAS_UNDERFLOW = "0" *) 
  (* C_HAS_UNFUSED_MULTIPLY_ACCUMULATOR_A = "0" *) 
  (* C_HAS_UNFUSED_MULTIPLY_ACCUMULATOR_S = "0" *) 
  (* C_HAS_UNFUSED_MULTIPLY_ADD = "0" *) 
  (* C_HAS_UNFUSED_MULTIPLY_SUB = "0" *) 
  (* C_LATENCY = "2" *) 
  (* C_MULT_USAGE = "0" *) 
  (* C_OPERATION_TDATA_WIDTH = "8" *) 
  (* C_OPERATION_TUSER_WIDTH = "1" *) 
  (* C_OPTIMIZATION = "1" *) 
  (* C_PART = "xczu19eg-ffvc1760-2L-e" *) 
  (* C_RATE = "1" *) 
  (* C_RESULT_FRACTION_WIDTH = "0" *) 
  (* C_RESULT_TDATA_WIDTH = "8" *) 
  (* C_RESULT_TUSER_WIDTH = "1" *) 
  (* C_RESULT_WIDTH = "1" *) 
  (* C_THROTTLE_SCHEME = "3" *) 
  (* C_TLAST_RESOLUTION = "0" *) 
  (* C_XDEVICEFAMILY = "zynquplus" *) 
  (* downgradeipidentifiedwarnings = "yes" *) 
  (* is_du_within_envelope = "true" *) 
  fp_comgt_lat2_floating_point_v7_1_15 inst
       (.aclk(aclk),
        .aclken(1'b1),
        .aresetn(aresetn),
        .m_axis_result_tdata({NLW_inst_m_axis_result_tdata_UNCONNECTED[7:1],\^m_axis_result_tdata }),
        .m_axis_result_tlast(NLW_inst_m_axis_result_tlast_UNCONNECTED),
        .m_axis_result_tready(1'b0),
        .m_axis_result_tuser(NLW_inst_m_axis_result_tuser_UNCONNECTED[0]),
        .m_axis_result_tvalid(m_axis_result_tvalid),
        .s_axis_a_tdata(s_axis_a_tdata),
        .s_axis_a_tlast(1'b0),
        .s_axis_a_tready(NLW_inst_s_axis_a_tready_UNCONNECTED),
        .s_axis_a_tuser(1'b0),
        .s_axis_a_tvalid(s_axis_a_tvalid),
        .s_axis_b_tdata(s_axis_b_tdata),
        .s_axis_b_tlast(1'b0),
        .s_axis_b_tready(NLW_inst_s_axis_b_tready_UNCONNECTED),
        .s_axis_b_tuser(1'b0),
        .s_axis_b_tvalid(s_axis_b_tvalid),
        .s_axis_c_tdata({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .s_axis_c_tlast(1'b0),
        .s_axis_c_tready(NLW_inst_s_axis_c_tready_UNCONNECTED),
        .s_axis_c_tuser(1'b0),
        .s_axis_c_tvalid(1'b0),
        .s_axis_operation_tdata({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .s_axis_operation_tlast(1'b0),
        .s_axis_operation_tready(NLW_inst_s_axis_operation_tready_UNCONNECTED),
        .s_axis_operation_tuser(1'b0),
        .s_axis_operation_tvalid(1'b0));
endmodule
`pragma protect begin_protected
`pragma protect version = 1
`pragma protect encrypt_agent = "XILINX"
`pragma protect encrypt_agent_info = "Xilinx Encryption Tool 2022.2"
`pragma protect key_keyowner="Synopsys", key_keyname="SNPS-VCS-RSA-2", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=128)
`pragma protect key_block
mmOvRnJo0hx7+PqMGu3YoWxrEBYAxAdZi1zk+yzEFiZIJMjePV38Oa31uE0BaogpqUs7AS9njISN
GZXX2Xcd9eCF9tXyfpnThXpwLDha12v0ZRAsGKJHWGpBuDMZg6FXSDy2oeRxKIQMa0luoKI0vLk0
yZbC4dlqmTYczcsfIuQ=

`pragma protect key_keyowner="Aldec", key_keyname="ALDEC15_001", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
fc8cpYYv5vI/H3z7pnHmVqePZADreJdu3RKVQcBi8nZYms7mT9oN5x0NgM+DUuXRd1Z7x8HYKYeE
kFyxlHaCo/HIJiqVA+2bOXqsng8BbIFNN+FiN3UgJaewkE9dTJVd/ROEVhqxJON57Tx6IVhV0WmJ
cWPYhMeEYFid4FpJ0H3xsk+KcoW4L+xz+/UK9Z+xiowEJep7aUN038Ga9jglCTb40A35B8+G1HZS
h9D3sOXIpp8/2ejcwVIcjIhUkppN+xHEnunW6OkL9vh91/NWQS/u+lphwOKOX+WDuHIngd1xnvKt
+i5AmVHnptjvzDMKlW6nFgNnkugxOVQma/k9HQ==

`pragma protect key_keyowner="Mentor Graphics Corporation", key_keyname="MGC-VELOCE-RSA", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=128)
`pragma protect key_block
DUm+EfBkI7e/sY7EMLDsRVZLuEfIgjt3sfz7ShHtswxkS45dBAv5l/yiKPu9/6DM/iz80pGT45/K
2/hjeTM9CVgsalBokhtLjhdSW6RJFxVp6ZKD9jR7RvDnnrEaAJd+02jPK9YzTdRbTzm0sMHn5mLU
ztqja0MbixEZImt/93U=

`pragma protect key_keyowner="Mentor Graphics Corporation", key_keyname="MGC-VERIF-SIM-RSA-2", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
L0pKmZTGbWTdrIwcHYZ2dWbmD42xIJQXnGlG8XhayhBFtlOYgMREvK9vlHyPS4Isiz6mTW2yh6Qv
OPeDuapEOxbUo7SjK03RgNomPPKnMz5ZpZ4FfhJ56GCAA426m/cAckB5Ni0EugOisw15S0O3/HKb
qWmEcBkcQksqvkCitstRfS8T9LvOXQXTpDNIeo+gEPlQmIe7mfCp8xAJ5TzZDXLLRsK7lSeDj6qp
FCzCOerPsmRxTazCLJBRiRlMrDyjDjq2SYXmTSicf939s/rv31mpdYo4WdsKpJp1c9z8BxTjK1/x
pFKn1uL9i5TBnnp2PTTzxJgbND1J9nSw36/6CQ==

`pragma protect key_keyowner="Real Intent", key_keyname="RI-RSA-KEY-1", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
4qHn9m5I5jLdIM/fNCqj608HG58k8mMnLL06oke1tI/TPvZ4Kl/RtSd3S+PLIQKxCTyojQBz/kAO
QIzZweo20v/r7iTHLCrsHEXDtFvI78WHwMbz9lg9BDszKLVO+U7VGTdmQrQC9aeYX/M0r/2qDSi1
WycGOpmo3WneDM6hA+pcMjs+byYGYKKNcRISNPkEblobug+u53AdSy7+DOQmJrXef1lUjI6L7/HK
hUtNHd3Qx/d5CwEC58xLAeM2kn57vUXKlTSUsUjVVEol3T7lv84kKHb5yrrcb8lHxV2IojdMO2o1
n9v7EbOJK/7G3Osc9osF+JcJad6wPIsa46INFw==

`pragma protect key_keyowner="Xilinx", key_keyname="xilinxt_2021_07", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
ETbRXS7YQk/Ygxv+Qi9wEi7T+hk+MEMZI95u/c2eFw/pb27fXDUGP48hiMfCyAWlfuwwUH3fQPbz
khlm0LIUo6Xael/yAbJaAcaV66Am02ja53+YiCngXT9RVFQyefaIP/7YcAcFRYW3SxQK5rpXQeBK
Mj9avK2LlvOh+LjIUDQUUQnoZ0qftB72dPfopDt7GDpONMtf8aFY7I2aMTiQLt6NDkPJ5avK+R1b
rLXyWH898NyGxmRWkl0zw0637JVrYNxDIRPMv0uA3ujUDE5JX4TnBweHtgPk6MyO2/pikczw2iP3
l9uU2u8K1wHGqYv32+CcE2yLLNDxLF+4zBT/8g==

`pragma protect key_keyowner="Metrics Technologies Inc.", key_keyname="DSim", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
DGTJq6GIxpJpCyrcF3lPti11wrEojytsyrjbNsuQDbI/UwSi2ip7dvKR7MkXC8HGDqQ5vPbQSOuR
UY3Xniav28PBFc2qZMK07SKE02Z5QhaTju1tIy6ACa8GVuTGGquCC58NNupc4u/zPB+HeQTXDlrW
r3YrSeCS3VSSwjICQ8HL9+z9e4LSbJtq65BiAlS8V7qn/ENrhwkPWY5FPdBs9Y+C3UdMV/xI5IAA
a8hqPWQswv9vZDRxH/dXI+eklyMbwzbwRZCV1KTx5P5t5VUhFXDehns8OcYJoO7M8kmK7MIpsw2P
2diAjrDolQU/urY1X7gEiYnz3/3fdkLF9ARawQ==

`pragma protect key_keyowner="Atrenta", key_keyname="ATR-SG-RSA-1", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=384)
`pragma protect key_block
MqYYWpi5cUKxeqegUOZ/FE71PbGIeBKRaebYLZrsAQMHxp7rX2HLBfghj8DkaLpBvFZsRe3QHQKz
7J1EMjkJRnAZ99lDMCh1BUBj9yoG3aflK5SgQS3f8wlsLqzxJQbBRYVv77/LYvZT2OjIBhwl+6FU
aRzgPT7kw+CouWg5nRmaPHQpuF7RDIGYw3iAEgHi5JqIhbys9ADrgHdVkby+d1nfJ1QzimhoiEDF
nR2tfpELYmQO6yMjac1NMKwqamfGQ7sv7BCChIwYRvW9l2fN2Yp+2i05nuVSfAyEHC9Z7nSdSPmO
kwN5VI8z8fnBCE/0cAwavWW8BKo3rvlv6KOQXDuNYHOmb8oArzgg3a5htizGcx9BfdyK/+3Pd7u5
iNn4SGpLSWsRwMYQcGbNHsXPsWpEiVtHxs06Tc1S9Arn09eWIggn++2/3CDDG+nYQrcSlMaKtTmX
rbG7zsJpirzPDalNQh3HiAK+ZU+lVyaiMY86sPq6VhY43uq9Z78kF01R

`pragma protect key_keyowner="Cadence Design Systems.", key_keyname="CDS_RSA_KEY_VER_1", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
j8OUn7H0onPT0+ubA7jLFo+cW7C6hcKI39ZZ2/bHcowL1pbZqDp3KOJxwRqSNOB7aXQ3QKJvcel+
COdVz2X4+AsoLGzifagtsIFiRDNQ2ivmE7jUyJmsfO8F1cLTi2Ezd8szMAP9Q4wvU8Vazm4bGNLk
NceiyiGaMhtt4pPVY4RvuoRdCt3Ic9/usyfgfyjZSgIqc+oT36/FtQPznhXEiWcoc3P3rILT1LfZ
lFz11X3JH70rU3hNTPjhbmy4OtvUpx0hqViwWvMIOHoDuS1aqZegrgD/qnOb+XPD4U3gzoaEu1oj
KOFl4N48DoB8AvG8tlxSJLWw7OYcwucfAsGsGw==

`pragma protect key_keyowner="Mentor Graphics Corporation", key_keyname="MGC-PREC-RSA", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
D0xniJ3iYtJJ/kiQLODjXiD4Puln6OVJCKlTsFOwfRTJSISWu/68NjrbPfzOdDf91mtEInUuGGAn
Y3oGROWIrnC6h/OXBQ1n6ee8Kl3nZuKSBoRRB9mnz1gPbm2COBH2+Z8zenowpxinNM28+uIt3r/F
j4835jeA4IbuoYNoPMkDHkU7cBa6EL31FkyASb8VIuMTvhO/CWD3nCKjBqDi3AJrXIvJ/g6ct9Pv
clJwJM+1k4cYJyxOBV3txyUNA8ru3YkwjpXsqL9ZOC6HLu8r6kEGcZDseVdsT5bqlCPiovv/HNu1
gg0OeNVWBQAhhK26xsV+NHnMG2SuBI35Fo1dtw==

`pragma protect key_keyowner="Synplicity", key_keyname="SYNP15_1", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
1scZlHlFDOHZJjbIF4aqomuEP83YUOzZzQ/JRqE0eNrYq+KYdVFRstxgKngWGovZSnzZ547zxs+y
yZUsxFY8/eXOR6k1hlY+vz/OJwyAr8cSPzFd61LhvWtik3r6hz5gJaRmKmEsNMJ4GKqhuDL7GO1V
ZeXQV4tTWglONaLGfzusn8B23Bv9LzCeVmykp9b1546Pr8qIAtbcCT5fSSNrKWUTljjn+Zp08wIM
0IhJlzdIoJnru9aT0HLzBqFfv0uiO4RjD7Jqb3uwrQzlft9KG1zMBAzKIBAww0Srwku/+ENTtMCt
ac/jEY/qfAOmSViF9436iTMfYZrmwBSWPnGwXA==

`pragma protect data_method = "AES128-CBC"
`pragma protect encoding = (enctype = "BASE64", line_length = 76, bytes = 57312)
`pragma protect data_block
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
wRS+7xbG8LezgzIL4fUIRA6doSRfXVjnnspL
`pragma protect end_protected
`ifndef GLBL
`define GLBL
`timescale  1 ps / 1 ps

module glbl ();

    parameter ROC_WIDTH = 100000;
    parameter TOC_WIDTH = 0;
    parameter GRES_WIDTH = 10000;
    parameter GRES_START = 10000;

//--------   STARTUP Globals --------------
    wire GSR;
    wire GTS;
    wire GWE;
    wire PRLD;
    wire GRESTORE;
    tri1 p_up_tmp;
    tri (weak1, strong0) PLL_LOCKG = p_up_tmp;

    wire PROGB_GLBL;
    wire CCLKO_GLBL;
    wire FCSBO_GLBL;
    wire [3:0] DO_GLBL;
    wire [3:0] DI_GLBL;
   
    reg GSR_int;
    reg GTS_int;
    reg PRLD_int;
    reg GRESTORE_int;

//--------   JTAG Globals --------------
    wire JTAG_TDO_GLBL;
    wire JTAG_TCK_GLBL;
    wire JTAG_TDI_GLBL;
    wire JTAG_TMS_GLBL;
    wire JTAG_TRST_GLBL;

    reg JTAG_CAPTURE_GLBL;
    reg JTAG_RESET_GLBL;
    reg JTAG_SHIFT_GLBL;
    reg JTAG_UPDATE_GLBL;
    reg JTAG_RUNTEST_GLBL;

    reg JTAG_SEL1_GLBL = 0;
    reg JTAG_SEL2_GLBL = 0 ;
    reg JTAG_SEL3_GLBL = 0;
    reg JTAG_SEL4_GLBL = 0;

    reg JTAG_USER_TDO1_GLBL = 1'bz;
    reg JTAG_USER_TDO2_GLBL = 1'bz;
    reg JTAG_USER_TDO3_GLBL = 1'bz;
    reg JTAG_USER_TDO4_GLBL = 1'bz;

    assign (strong1, weak0) GSR = GSR_int;
    assign (strong1, weak0) GTS = GTS_int;
    assign (weak1, weak0) PRLD = PRLD_int;
    assign (strong1, weak0) GRESTORE = GRESTORE_int;

    initial begin
	GSR_int = 1'b1;
	PRLD_int = 1'b1;
	#(ROC_WIDTH)
	GSR_int = 1'b0;
	PRLD_int = 1'b0;
    end

    initial begin
	GTS_int = 1'b1;
	#(TOC_WIDTH)
	GTS_int = 1'b0;
    end

    initial begin 
	GRESTORE_int = 1'b0;
	#(GRES_START);
	GRESTORE_int = 1'b1;
	#(GRES_WIDTH);
	GRESTORE_int = 1'b0;
    end

endmodule
`endif
