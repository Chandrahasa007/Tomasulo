`timescale 1ns / 1ps

module register_alias_table #(
    parameter ARCH_REG_W = 5,
    parameter PHYS_REG_W = 6
)(
    input  logic                  clk,
    input  logic                  rst_n,

    input  logic                  decode_valid,
    input  logic [ARCH_REG_W-1:0] rs1_addr,
    input  logic [ARCH_REG_W-1:0] rs2_addr,
    input  logic [ARCH_REG_W-1:0] rd_addr,
    input  logic                  we,

    input  logic [PHYS_REG_W-1:0] free_pr,

    output logic [PHYS_REG_W-1:0] prs1_addr,
    output logic [PHYS_REG_W-1:0] prs2_addr,
    output logic [PHYS_REG_W-1:0] old_pr
);

    logic [PHYS_REG_W-1:0] rat [0:(1<<ARCH_REG_W)-1];

    assign prs1_addr = (rs1_addr == '0) ? '0 : rat[rs1_addr];
    assign prs2_addr = (rs2_addr == '0) ? '0 : rat[rs2_addr];
    assign old_pr    = (rd_addr  == '0) ? '0 : rat[rd_addr];

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (int i = 0; i < (1<<ARCH_REG_W); i++) begin
                rat[i] <= PHYS_REG_W'(i);
            end
        end else if (decode_valid && we && (rd_addr != '0)) begin
            rat[rd_addr] <= free_pr;
        end
    end
endmodule