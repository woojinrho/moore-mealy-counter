`timescale 1ns/1ps
`include "counter_defs.vh"

`define MOORE
// `define MEALY

`ifdef MOORE
module tb_moorecounter;
reg clk, areset;
reg i_run;
reg [`TIMER_BIT_WIDTH-1:0] i_num_cnt;
wire o_idle;
wire o_run;
wire o_done;

integer start_time, end_time;

localparam TIMER_CNT = 100; //timer should run 100 cycles

moore_counter DUT(
    .clk(clk),
    .areset(areset),
    .i_run(i_run),
    .i_num_cnt(i_num_cnt),
    .o_idle(o_idle),
    .o_run(o_run),
    .o_done(o_done)
);

//clk gen
always #5 clk = ~clk;

initial begin
    clk = 1;
    areset = 0;
    i_run = 0;
    i_num_cnt = 0;

    #10 areset = 1;
    #10 areset = 0;

    @(posedge clk);
    i_num_cnt = TIMER_CNT;
    i_run = 1;
    @(posedge clk);
    i_run = 0;
    start_time = $time;
    $display("Start time: [%0d]", start_time);

    wait(o_done);
    end_time = $time;
    $display("End time: [%0d]", end_time);

    if((end_time - start_time) !== (TIMER_CNT*10)) begin
        $display("ERROR: Expected %0d cycles, but elapsed time is %0d time units", TIMER_CNT, end_time-start_time);
    end else begin
        $display("SUCCESS!");
    end

    #100;
    $display("finished simulation at [%0d]", $time);
    $finish;
end

endmodule
`endif

`ifdef MEALY
module tb_mealycounter;
reg clk, areset;
reg i_run;
reg [`TIMER_BIT_WIDTH-1:0] i_num_cnt;
wire o_idle;
wire o_run;
wire o_done;

integer start_time, end_time;

localparam TIMER_CNT = 100; //timer should run 101 cycles

mealy_counter DUT(
    .clk(clk),
    .areset(areset),
    .i_run(i_run),
    .i_num_cnt(i_num_cnt),
    .o_idle(o_idle),
    .o_run(o_run),
    .o_done(o_done)
);

//clk gen
always #5 clk = ~clk;

initial begin
    clk = 1;
    areset = 0;
    i_run = 0;
    i_num_cnt = 0;

    #10 
    areset = 1;
    #10
    areset = 0;

    @(posedge clk);
    i_run = 1;
    i_num_cnt = 100;
    start_time = $time;
    @(posedge clk);
    i_run = 0; 

    $display("Start time: [%0d]", start_time);

    wait(o_done)
    end_time = $time;
    $display("End time: [%0d]", end_time);

    if((end_time - start_time) !== (TIMER_CNT*10)) begin
        $display("ERROR: Expected %0d cycles, but elapsed time is %0d time units", TIMER_CNT, end_time-start_time);
    end else begin
        $display("SUCCESS!");
    end

    #100;
    $display("finished simulation at [%0d]", $time);
    $finish;

end
endmodule
`endif
