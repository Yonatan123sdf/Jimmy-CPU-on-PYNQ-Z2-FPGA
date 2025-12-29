`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// ========================================================
// AXI4-Lite wrapper for Jimmy CPU
// Maps LEDs to AXI registers
// ========================================================
module jimmy_axi_wrapper #(
    parameter C_S_AXI_DATA_WIDTH = 32,
    parameter C_S_AXI_ADDR_WIDTH = 4
)(
    // AXI4-Lite signals
    input wire s_axi_aclk,
    input wire s_axi_aresetn,
    input wire [C_S_AXI_ADDR_WIDTH-1:0] s_axi_awaddr,
    input wire s_axi_awvalid,
    output wire s_axi_awready,
    input wire [C_S_AXI_DATA_WIDTH-1:0] s_axi_wdata,
    input wire [(C_S_AXI_DATA_WIDTH/8)-1:0] s_axi_wstrb,
    input wire s_axi_wvalid,
    output wire s_axi_wready,
    output wire [1:0] s_axi_bresp,
    output wire s_axi_bvalid,
    input wire s_axi_bready,
    input wire [C_S_AXI_ADDR_WIDTH-1:0] s_axi_araddr,
    input wire s_axi_arvalid,
    output wire s_axi_arready,
    output wire [C_S_AXI_DATA_WIDTH-1:0] s_axi_rdata,
    output wire [1:0] s_axi_rresp,
    output wire s_axi_rvalid,
    input wire s_axi_rready,

    // Jimmy inputs/outputs
    input wire jimmy_clk,
    input wire reset,
    output wire [3:0] led
);

    // ========================================
    // Internal registers for LEDs
    // ========================================
    reg [3:0] led_reg;

    // ========================================
    // AXI Lite signals (simplest write/read)
    // ========================================
    assign s_axi_awready = 1'b1;
    assign s_axi_wready  = 1'b1;
    assign s_axi_bresp   = 2'b00;
    assign s_axi_bvalid  = s_axi_wvalid & s_axi_awvalid;

    assign s_axi_arready = 1'b1;
    assign s_axi_rdata   = {28'b0, led_reg};
    assign s_axi_rresp   = 2'b00;
    assign s_axi_rvalid  = s_axi_arvalid;

    // ========================================
    // Write logic: write to LED register
    // ========================================
    always @(posedge s_axi_aclk) begin
        if(!s_axi_aresetn) begin
            led_reg <= 4'b0000;
        end else if(s_axi_wvalid & s_axi_awvalid) begin
            led_reg <= s_axi_wdata[3:0];
        end
    end

    // Connect Jimmy out_port[0:3] to LEDs
    assign led = led_reg;

    // ========================================
    // Instantiate Jimmy
    // ========================================
    wire [7:0] out_port0;
    wire [7:0] out_port1;
    wire [7:0] out_port2;
    wire [7:0] out_port3;

    jimmy u_jimmy (
        .jimmy_clk(jimmy_clk),
        .reset(reset),
        .in_port_0(8'b0),
        .in_port_1(8'b0),
        .in_port_2(8'b0),
        .in_port_3(8'b0),
        .out_port_0(out_port0),
        .out_port_1(out_port1),
        .out_port_2(out_port2),
        .out_port_3(out_port3),
        .in_strobe(),
        .out_strobe(),
        .inst_data_bus(8'b0),
        .inst_address_bus()
    );

endmodule
