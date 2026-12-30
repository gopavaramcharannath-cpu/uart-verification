# UART loopback verification

**256 / 256 byte values passed** the wire and loopback checks. An independent receiver rejected a frame with a low stop bit.

## How the test works

The transmitter and receiver share one clock with one clock cycle per bit. The bench checks the start bit, eight LSB-first data bits, stop bit and both completion pulses independently of the received byte. It also compares that byte with the input.

A second receiver gets `0xFF` with an invalid stop bit. The bench checks that the output remains zero and completion stays low for three cycles after stop. This synchronous model excludes baud-rate drift and asynchronous sampling.

## Timing diagram

![UART loopback verification control signals](waveform.svg)

The first frame carries `0xA5`. The line goes low for start, sends `1 0 1 0 0 1 0 1`, then goes high for stop. RX completion follows TX completion by two clocks.

[Simulation log](results.txt) · [VCD trace](trace.vcd) · [RTL](rtl.v) · [Self-checking testbench](tb.sv)

## Reproduce the run

Run from the repository root with Icarus Verilog. Python 3 is only needed to redraw the diagram.

```sh
iverilog -g2012 -s uart_test -o sim.vvp rtl.v tb.sv
vvp sim.vvp
python render.py 150
```

A failed check stops the simulation with a fatal error. The VCD captures the opening transactions. Open it in GTKWave for bus values. The diagram shows single-bit signals for the first 150 ns.

