`timescale 1ns / 1ps

module reorder_buffer #(
    parameter ROB_DEPTH  = 16,
    parameter PHYS_REG_W = 6,
    parameter ARCH_REG_W = 5
)(
    input  logic                  clk,
    input  logic                  rst_n,

    input  logic                  dispatch_req,
    input  logic [PHYS_REG_W-1:0] dispatch_new_pr,
    input  logic [PHYS_REG_W-1:0] dispatch_old_pr,
    output logic                  rob_full,

    input  logic                  complete_req,
    input  logic [$clog2(ROB_DEPTH)-1:0] complete_rob_tag,

    output logic                  commit_valid,
    output logic [PHYS_REG_W-1:0] commit_freed_pr
);

    localparam PTR_W = $clog2(ROB_DEPTH);

    typedef struct packed {
        logic                  valid;
        logic                  done;
        logic [PHYS_REG_W-1:0] new_pr;  
        logic [PHYS_REG_W-1:0] old_pr;  
    } rob_entry_t;

    rob_entry_t rob [0:ROB_DEPTH-1];
    logic [PTR_W:0] head;
    logic [PTR_W:0] tail;

    logic empty;
    assign empty    = (head == tail);
    assign rob_full = (head[PTR_W] != tail[PTR_W]) && (head[PTR_W-1:0] == tail[PTR_W-1:0]);

    assign commit_valid    = !empty && rob[head[PTR_W-1:0]].done;
    assign commit_freed_pr = rob[head[PTR_W-1:0]].old_pr;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            head <= '0; tail <= '0;
            for (int i = 0; i < ROB_DEPTH; i++) rob[i] <= '0;
        end else begin
            if (dispatch_req && !rob_full) begin
                rob[tail[PTR_W-1:0]].valid  <= 1'b1;
                rob[tail[PTR_W-1:0]].done   <= 1'b0;
                rob[tail[PTR_W-1:0]].new_pr <= dispatch_new_pr;
                rob[tail[PTR_W-1:0]].old_pr <= dispatch_old_pr;
                tail <= tail + 1;
            end
            if (complete_req) begin
                rob[complete_rob_tag].done <= 1'b1; 
            end
            if (commit_valid) begin
                rob[head[PTR_W-1:0]].valid <= 1'b0;
                head <= head + 1;
            end
        end
    end
endmodule