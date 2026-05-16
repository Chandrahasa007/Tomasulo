`timescale 1ns / 1ps

module reservation_station #(
    parameter DATA_W = 32,
    parameter PHYS_REG_W = 6
)(
    input  logic                  clk,
    input  logic                  rst_n,

    input  logic                  alloc_req,
    input  logic [PHYS_REG_W-1:0] alloc_dest_tag,
    input  logic [DATA_W-1:0]     alloc_vj,
    input  logic [PHYS_REG_W-1:0] alloc_qj,
    input  logic [DATA_W-1:0]     alloc_vk,
    input  logic [PHYS_REG_W-1:0] alloc_qk,

    input  logic                  cdb_valid,
    input  logic [PHYS_REG_W-1:0] cdb_tag,
    input  logic [DATA_W-1:0]     cdb_data,

    output logic                  ready_to_issue,
    output logic [DATA_W-1:0]     issue_vj,
    output logic [DATA_W-1:0]     issue_vk,
    output logic [PHYS_REG_W-1:0] issue_dest_tag,
    input  logic                  issue_ack
);

    logic                  busy;
    logic [PHYS_REG_W-1:0] dest_tag;
    logic [DATA_W-1:0]     vj, vk;
    logic [PHYS_REG_W-1:0] qj, qk;

    assign ready_to_issue = busy && (qj == '0) && (qk == '0);
    assign issue_vj       = vj;
    assign issue_vk       = vk;
    assign issue_dest_tag = dest_tag;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            busy <= 0; dest_tag <= 0; vj <= 0; vk <= 0; qj <= 0; qk <= 0;
        end else if (ready_to_issue && issue_ack) begin
            busy <= 0;
        end else if (alloc_req && !busy) begin
            busy <= 1; dest_tag <= alloc_dest_tag;
            
            if (alloc_qj != '0 && cdb_valid && (cdb_tag == alloc_qj)) begin
                vj <= cdb_data; qj <= '0;
            end else begin
                vj <= alloc_vj; qj <= alloc_qj;
            end

            if (alloc_qk != '0 && cdb_valid && (cdb_tag == alloc_qk)) begin
                vk <= cdb_data; qk <= '0;
            end else begin
                vk <= alloc_vk; qk <= alloc_qk;
            end
        end else if (busy) begin
            if (qj != '0 && cdb_valid && (cdb_tag == qj)) begin
                vj <= cdb_data; qj <= '0;
            end
            if (qk != '0 && cdb_valid && (cdb_tag == qk)) begin
                vk <= cdb_data; qk <= '0;
            end
        end
    end
endmodule