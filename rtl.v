module UART(
    input clk,
    input reset,
    input tr_start,
    input [7:0] data_in,

    output wire tx_done,
    output wire rx_done,
    output wire [7:0] rx_data
);

wire tx_wire;

UART_Transmitter A(
    .clk(clk),
    .reset(reset),
    .tr_start(tr_start),
    .data_in(data_in),
    .tx_done(tx_done),
    .tx(tx_wire)
);

UART_Receiver B(
    .clk(clk),
    .reset(reset),
    .rx(tx_wire),
    .rx_data(rx_data),
    .rx_done(rx_done)
);

endmodule


//====================================================
// UART TRANSMITTER
//====================================================

module UART_Transmitter(

    input wire clk,
    input wire reset,
    input wire tr_start,
    input wire [7:0] data_in,

    output reg tx_done,
    output reg tx

);

reg [2:0] state;
reg [2:0] count;
reg [7:0] shfreg;

parameter S0 = 3'd0,
          S1 = 3'd1,
          S2 = 3'd2,
          S3 = 3'd3;

always @(posedge clk or posedge reset)
begin

    if(reset)
    begin
        tx      <= 1'b1;
        tx_done <= 1'b0;
        count   <= 3'd0;
        shfreg  <= 8'd0;
        state   <= S0;
    end

    else
    begin

        case(state)

        S0:
        begin
            tx      <= 1'b1;
            tx_done <= 1'b0;

            if(tr_start)
                state <= S1;
        end

        S1:
        begin
            tx     <= 1'b0;      // Start bit
            count  <= 3'd0;
            shfreg <= data_in;
            state  <= S2;
        end

        S2:
        begin
            tx     <= shfreg[0];
            shfreg <= shfreg >> 1;

            if(count == 3'd7)
                state <= S3;
            else
                count <= count + 1;
        end

        S3:
        begin
            tx      <= 1'b1;     // Stop bit
            tx_done <= 1'b1;
            state   <= S0;
        end

        default:
            state <= S0;

        endcase

    end

end

endmodule


//====================================================
// UART RECEIVER
//====================================================

module UART_Receiver(

    input clk,
    input reset,
    input rx,

    output reg [7:0] rx_data,
    output reg rx_done

);

reg [7:0] shreg;
reg [2:0] count;
reg [2:0] state;

parameter IDLE  = 3'd0,
          START = 3'd1,
          DATA  = 3'd2,
          STOP  = 3'd3,
          DONE  = 3'd4;

always @(posedge clk or posedge reset)
begin

    if(reset)
    begin
        state   <= IDLE;
        count   <= 3'd0;
        shreg   <= 8'd0;
        rx_data <= 8'd0;
        rx_done <= 1'b0;
    end

    else
    begin

        case(state)

        IDLE:
        begin
            rx_done <= 1'b0;

            if(rx == 1'b0)
                state <= START;
        end

        START:
        begin
            shreg[0] <= rx;
            count    <= 3'd1;
            state    <= DATA;
        end

        DATA:
        begin
            shreg[count] <= rx;

            if(count == 3'd7)
                state <= STOP;
            else
                count <= count + 1;
        end

        STOP:
        begin
            if(rx == 1'b1)
            begin
                rx_data <= shreg;
                state   <= DONE;
            end
            else
                state <= IDLE;
        end

        DONE:
        begin
            rx_done <= 1'b1;
            state   <= IDLE;
        end

        default:
            state <= IDLE;

        endcase

    end

end

endmodule