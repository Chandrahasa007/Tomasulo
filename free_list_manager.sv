`timescale 1ns / 1ps

module free_list_manager #(
    parameter PHYS_REG_W = 6,
    parameter ARCH_REG_W = 5
)(
    input  logic                  clk,
    input  logic                  rst_n,

    input  logic                  pop_req,
    output logic [PHYS_REG_W-1:0] free_pr,
    output logic                  empty,

    input  logic                  push_req,
    input  logic [PHYS_REG_W-1:0] retired_pr,
    output logic                  full
);

    localparam NUM_FREE_REGS = (1 << PHYS_REG_W) - (1 << ARCH_REG_W);
    localparam PTR_W         = $clog2(NUM_FREE_REGS);

    logic [PHYS_REG_W-1:0] fifo [0:NUM_FREE_REGS-1];
    logic [PTR_W:0] head;
    logic [PTR_W:0] tail;

    assign empty   = (head == tail);
    assign full    = (head[PTR_W] != tail[PTR_W]) && (head[PTR_W-1:0] == tail[PTR_W-1:0]);
    assign free_pr = fifo[head[PTR_W-1:0]];

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            head <= '0;
            tail <= {1'b1, {PTR_W{1'b0}}}; 
            for (int i = 0; i < NUM_FREE_REGS; i++) begin
                fifo[i] <= PHYS_REG_W'(i + (1 << ARCH_REG_W)); 
            end
        end else begin
            if (pop_req && !empty) head <= head + 1;
            if (push_req && !full) begin
                fifo[tail[PTR_W-1:0]] <= retired_pr;
                tail <= tail + 1;
            end
        end
    end
endmodule