# UART Verification

I built a UART in SystemVerilog and tested it. A UART sends bytes from one device to another over one wire, one bit at a time.

Right now it works in simulation. Next I want to run it on my DE10-Lite board.

![Test passing](screenshots/uart_pass.png)

## Files

| File | What it does |
|---|---|
| `bit_timer.sv` | Keeps track of how long each bit lasts |
| `transmitter.sv` | Sends a byte |
| `receiver.sv` | Reads the wire and puts the byte back together |

It runs at 115200 bits per second on a 50 MHz clock. The receiver reads every bit in the middle, since that's where the value is steady.

## Testing

I have two tests, and both check themselves:

- `tb_transmitter.sv` sends all 256 possible bytes and checks each bit
- `tb_uart.sv` connects the transmitter to the receiver and makes sure all 256 bytes come out the same. It also checks that the receiver ignores noise and catches a bad stop bit

I also broke the design on purpose to make sure the tests notice. When I made the receiver save the bits backwards, 240 bytes failed. The other 16 are the same both ways. 

![Bits saved backwards](screenshots/bit_order_bug.png)

My favourite bug was a missing default case in the transmitter. It made the stop bit wrong on exactly half the bytes. I wrote about it in the [bug log](docs/bug_log.md).

![The bug getting caught](screenshots/latch_bug.png)

## Running it

You need Icarus Verilog.

```bash
iverilog -g2012 -o sim designs/*.sv testbenches/tb_transmitter.sv && vvp sim
iverilog -g2012 -o sim designs/*.sv testbenches/tb_uart.sv && vvp sim
```

## What's next

- Run it on the board
- See what happens if the two sides run at slightly different speeds