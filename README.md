# RV32I 5-stage pipeline with a tournament branch predictor

A 5-stage in-order RISC-V core (RV32I) in SystemVerilog, with forwarding, hazard detection and a
tournament branch predictor. Every register write is checked against
[Spike](https://github.com/riscv-software-src/riscv-isa-sim), the RISC-V reference simulator, on random
programs from [riscv-dv](https://github.com/chipsalliance/riscv-dv).

## The core

| | |
|---|---|
| Pipeline | Fetch, decode, execute, memory, write-back |
| Data hazards | Forwarding from MEM and WB, with a one-cycle stall for load-use |
| Branches | Resolved in EX; a misprediction costs two cycles |
| Global predictor | gshare: 8 bits of history XORed with the PC |
| Local predictor | Last 2 outcomes of each branch, combined with the PC |
| Counters | 256 two-bit counters for each predictor, and for the selector that picks between them |
| Branch target buffer | 64 sets, 8 ways |

Not supported: CSRs, interrupts, exceptions and misaligned memory accesses.

## Folders

| Folder | Contents |
|---|---|
| `rtl/` | The core; the top module is `top.sv` |
| `tb/` | Testbench for Xcelium |
| `sim/` | Xcelium setup, and hand-written programs in `sim/seed/` |
| `dv/` | Verification with Verilator, Spike and riscv-dv |

## Running the tests

You need Linux, Python 3, the usual C++ build tools (g++, make, autoconf, flex, bison, dtc) and a
RISC-V GCC. The scripts look for `/opt/riscv/bin/riscv32-unknown-elf-gcc`; set `RISCV_GCC` to use another.

```
cd dv
./setup.sh                  # once: installs Verilator, Spike and riscv-dv into dv/tools, without sudo
./run.sh                    # list the random tests
./run.sh branch 1           # run one: test name, then seed
./run.sh directed/return.S  # run a hand-written test
./bench.sh                  # measure prediction accuracy
```

Each run generates a program, executes it on Spike and on the core, and compares every register write.

To simulate in Xcelium, copy a program from `sim/seed/` to `sim/test3.mem` and run `make xlm_sim` in `sim/`.

## Prediction accuracy

Mispredicted branches and jumps, measured with `dv/bench.sh`:

| Program | Mispredicted |
|---|---|
| bubble_sort (10 elements) | 16.2% |
| matrix_3x3 | 39.7% |
| quicksort | 23.6% |
| matmul8 | 18.4% |
| queens | 14.0% |
| sieve | 5.5% |
| all (11 programs in one) | 14.5% |

## Credits

The core was designed by Saad Mushtaq in 2024. The branch predictor was designed by Saad Mushtaq and
Yumna Qamar.

`sim/tracer_core/` (lowRISC, ETH Zurich, Lampro Mellon), the Python files in `sim/scripts/` and `dv/bench/link.ld`
(Google, lowRISC) come from other projects under the Apache License 2.0, in `sim/LICENSE-APACHE-2.0.txt`.
