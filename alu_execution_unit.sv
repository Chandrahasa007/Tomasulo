`timescale 1ns / 1ps

module alu_execution_unit #(
    parameter DATA_W = 32,
    parameter PHYS_REG_W = 6
)(
    input  logic                  clk,
    input  logic                  rst_n,

    // 1. Issue Interface (From the Reservation Station)
    input  logic                  issue_valid,    // RS says: "I am firing an instruction at you"
    input  logic [DATA_W-1:0]     issue_vj,       // Operand 1 Data
    input  logic [DATA_W-1:0]     issue_vk,       // Operand 2 Data
    input  logic [PHYS_REG_W-1:0] issue_dest_tag, // The physical register this ALU will write to

    // 2. The Common Data Bus (CDB) Interface (Broadcast to entire chip)
    output logic                  cdb_valid,
    output logic [PHYS_REG_W-1:0] cdb_tag,
    output logic [DATA_W-1:0]     cdb_data
);

    // ==========================================
    // 1-Cycle Execution Pipeline
    // ==========================================
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cdb_valid <= 1'b0;
            cdb_tag   <= '0;
            cdb_data  <= '0;
        end else begin
            // The ALU is a pipeline. If something is issued this cycle, 
            // it broadcasts on the CDB on the *next* clock cycle.
            cdb_valid <= issue_valid;
            
            if (issue_valid) begin
                cdb_tag  <= issue_dest_tag;
                
                // For simplicity in our first pass, we are hardcoding this ALU 
                // to just be an ADDER. In a full CPU, you would pass an 'opcode' 
                // from the RS to select ADD, SUB, XOR, etc.
                cdb_data <= issue_vj + issue_vk; 
            end
        end
    end

endmodule