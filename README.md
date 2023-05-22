# Simple 8-bit CPU (Verilog)

A small single-cycle CPU built from separate, reusable modules used in different lab lectures:

| File | Purpose |
|---|---|
| `program_counter.v` | 8-bit PC, counts up each clock, resets to 0, halts on `HALT` |
| `rom.v` | 256 x 16-bit instruction memory, preloaded with a demo program |
| `ram.v` | 256 x 8-bit data memory for `LOAD` / `STORE` |
| `register_file.v` | 8 general-purpose 8-bit registers (R0-R7) |
| `alu.v` | 8 arithmetic/logic operations + register pass-through |
| `control_unit.v` | Decodes the opcode into datapath control signals |
| `cpu_top.v` | Wires everything together — this is the synthesizable CPU |
| `cpu_tb.v` | Testbench — runs the demo program and prints results |

## Instruction set

16-bit instructions, two formats:

**R-type** (`ADD SUB AND OR XOR NOT SHL SHR MOV`)
```
[15:12] opcode
[11:9]  Rd    destination register
[8:6]   Rs1   source register 1
[5:3]   Rs2   source register 2 (unused by NOT / SHL / SHR)
[2:0]   unused
```

**I-type** (`LOADI LOAD STORE HALT`)
```
[15:12] opcode
[11:9]  Rd    dest reg (LOADI/LOAD) or source reg to store (STORE)
[8]     unused
[7:0]   imm   immediate value, or RAM address for LOAD/STORE
```

| Opcode | Mnemonic | Effect |
|---|---|---|
| 0000 | ADD | Rd = Rs1 + Rs2 |
| 0001 | SUB | Rd = Rs1 - Rs2 |
| 0010 | AND | Rd = Rs1 & Rs2 |
| 0011 | OR  | Rd = Rs1 \| Rs2 |
| 0100 | XOR | Rd = Rs1 ^ Rs2 |
| 0101 | NOT | Rd = ~Rs1 |
| 0110 | SHL | Rd = Rs1 << 1 |
| 0111 | SHR | Rd = Rs1 >> 1 |
| 1000 | MOV | Rd = Rs1 (register-to-register transfer) |
| 1001 | LOAD | Rd = MEM[imm] |
| 1010 | STORE | MEM[imm] = R(rd-field) |
| 1011 | LOADI | Rd = imm |
| 1111 | HALT | Stop the PC and freeze all writes |

That's the 8 required arithmetic/logic operations plus 4 data-transfer
operations (`MOV`, `LOAD`, `STORE`, `LOADI`).

## Integration of seprate modules

`cpu_top.v` reads the current instruction from `rom.v` at the address
given by `program_counter.v`, decodes it in `control_unit.v`, reads
operands from `register_file.v`, computes a result in `alu.v`, and
either writes that result back to a register, writes it out to
`ram.v`, or reads `ram.v` back into a register — selected by the
`wb_sel` writeback mux in `cpu_top.v`.

Note: the ROM and RAM are read *synchronously* (registered output),
which is what lets Vivado map them onto Block RAM instead of
distributed logic — the standard approach for FPGA memories.

## How to run and verify on Vivado?

1. Create a new RTL project.
2. Add all seven `.v` design files (`program_counter.v`, `rom.v`,
   `ram.v`, `register_file.v`, `alu.v`, `control_unit.v`, `cpu_top.v`)
   as **design sources**, with `cpu_top` as the top module.
3. Add `cpu_tb.v` as a **simulation source** and set it as the
   simulation top.
4. Run Behavioral Simulation — the console will print the final
   register/RAM values once the program hits `HALT`.
5. For synthesis on real hardware, add an XDC constraints file
   mapping `clk` to your board clock pin and `rst` to a button/switch
   (not included here, since it's board-specific).

## Changing the program

Edit the `initial` block in `rom.v`, or swap it out for
`$readmemb("program.mem", mem);` and supply your own `program.mem`
file with one 16-bit binary instruction per line.
