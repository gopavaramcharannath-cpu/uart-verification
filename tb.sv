`timescale 1ns/1ps
module uart_test;
  bit clk,reset,start,rx=1;
  logic [7:0] data;
  wire [7:0] received,external_data;
  wire tx_done,rx_done,valid;
  UART dut(clk,reset,start,data,tx_done,rx_done,received);
  wire tx=dut.tx_wire;
  UART_Receiver probe(clk,reset,rx,external_data,valid);
  always #5 clk=~clk;
  integer i,k;
  task automatic frame(input [7:0] value);
    begin
      data=value; start=1;
      @(negedge clk); start=0;
      for(integer j=0;j<13;j++) begin
        @(negedge clk);
        if(tx !== (j==0 ? 1'b0 : j<=8 ? value[j-1] : 1'b1))
          $fatal(1,"serial mismatch byte=%h slot=%0d",value,j);
        if(tx_done!==(j==9) || rx_done!==(j==11))
          $fatal(1,"completion timing byte=%h slot=%0d",value,j);
        if(rx_done && received!==value) $fatal(1,"loopback %h",value);
      end
    end
  endtask
  initial begin
    reset=1; repeat(2) @(negedge clk); reset=0;
    for(i=0;i<256;i++) frame(i^8'ha5);
    $display("PASS 256 unique bytes: 8N1 wire, loopback and completion timing");
    // Drive an independent receiver with a low stop bit.
    rx=0; @(negedge clk);
    for(k=0;k<8;k++) begin rx=1; @(negedge clk); end
    rx=0; @(negedge clk); rx=1;
    repeat(3) begin
      @(negedge clk);
      if(valid!==0 || external_data!==0) $fatal(1,"invalid frame accepted");
    end
    $display("PASS invalid stop bit rejected (0xFF)");
    $finish;
  end
  initial begin
    $dumpfile("trace.vcd");
    $dumpvars(0,clk,start,tx,tx_done,rx_done,data,received);
    #160 $dumpoff;
  end
endmodule
