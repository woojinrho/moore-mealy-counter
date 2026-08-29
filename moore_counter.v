`timescale 1ns/1ps
`include "counter_defs.vh"

module moore_counter(
    input                        clk,        //clock positive edge
    input                        areset,     //async positive reset
    input                        i_run,      //1bit run signal
    input [`TIMER_BIT_WIDTH-1:0] i_num_cnt,  //NUmber of timer counts to generate done signal
    output reg                   o_idle,     //idle state: State where input (i_run, i_num_cnt) can be received
    output reg                   o_run,      //run state: counting cycle
    output reg                   o_done      //done state after i_num_cnt cycle
);

reg [1:0] c_state;
reg [1:0] n_state;
reg n_idle, n_run, n_done;
reg [`TIMER_BIT_WIDTH-1:0] timer, n_timer;

//flip-flop stage
always @(posedge clk or posedge areset) begin
    if(areset) begin
        c_state <= `S_IDLE;
        timer <= {`TIMER_BIT_WIDTH{1'b0}};
        o_idle <= 1'b1;
        o_run <= 1'b0;
        o_done <= 1'b0;
    end else begin
        c_state <= n_state;
        timer <= n_timer;
        o_idle <= n_idle;
        o_run <= n_run;
        o_done <= n_done;
    end
end

//combinational logic for next state
always @(*)
begin
    //initialize to prevent latch
    n_state = c_state;
    n_idle = o_idle;
    n_run = o_run;
    n_done = o_done;
    n_timer = timer;
    case(c_state)
    `S_IDLE : if(i_run) begin
        n_state = `S_RUN;
        n_idle = 0;
        n_run = 1;
        n_done = 0;
        n_timer = i_num_cnt;
    end
    `S_RUN : if(n_timer == 1) begin
        n_state = `S_DONE;
        n_idle = 0;
        n_run = 0;
        n_done = 1;
    end else begin
        n_timer = timer - 1;
    end
    `S_DONE : begin
        n_state = `S_IDLE;
        n_idle = 1;
        n_run = 0;
        n_done = 0;
        n_timer = 0;
    end
    endcase
end

//output stage


endmodule
