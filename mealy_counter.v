`timescale 1ns/1ps
`include "counter_defs.vh"
module mealy_counter(
    input                        clk,        //clock positive edge
    input                        areset,     //async positive reset
    input                        i_run,      //1bit run signal
    input [`TIMER_BIT_WIDTH-1:0] i_num_cnt,  //Number of timer counts to generate done signal
    output                       o_idle,     //idle state: State where input (i_run, i_num_cnt) can be received
    output                       o_run,      //run state: counting cycle
    output                       o_done      //done pulse, asserted the cycle the last count is reached
);
 
reg [1:0] c_state;
reg [1:0] n_state;
reg [`TIMER_BIT_WIDTH-1:0] timer, n_timer;
 
//flip-flop stage -- state only, no output registers in a Mealy machine
always @(posedge clk or posedge areset) begin
    if (areset) begin
        c_state <= `S_IDLE;
        timer   <= {`TIMER_BIT_WIDTH{1'b0}};
    end else begin
        c_state <= n_state;
        timer   <= n_timer;
    end
end
 
//combinational logic for next state (unchanged from Moore version)
always @(*) begin
    //initialize to prevent latch
    n_state = c_state;
    n_timer = timer;
    case (c_state)
        `S_IDLE : if (i_run) begin
            n_state = `S_RUN;
            n_timer = i_num_cnt;
        end
        `S_RUN  : if (timer == 1) begin
            n_state = `S_DONE;
        end else begin
            n_timer = timer - 1;
        end
        `S_DONE : begin
            n_state = `S_IDLE;
            n_timer = 0;
        end
        default : n_state = `S_IDLE;
    endcase
end
 
//Mealy output logic: decode n_state (not c_state).
//n_state = f(c_state, i_run, timer), so this is still combinationally
//dependent on the current inputs (true Mealy), but because it decodes a
//single state variable, exactly one of o_idle/o_run/o_done is ever true --
//fully mutually exclusive, with correct IDLE -> RUN -> DONE -> IDLE ordering.
assign o_idle = (n_state == `S_IDLE);
assign o_run  = (n_state == `S_RUN);
assign o_done = (n_state == `S_DONE);
 
endmodule
 