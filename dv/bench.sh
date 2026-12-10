#!/bin/bash
# Measures branch prediction accuracy on real programs, and checks their results against Spike.
# Usage: ./bench.sh [rtl folder]      (default ../rtl)
set -euo pipefail
cd "$(dirname "$(realpath "$0")")"
[ -e tools/verilator.done ] || { echo "Run ./setup.sh first."; exit 2; }
RTL=${1:-../rtl}
GCC=${RISCV_GCC:-/opt/riscv/bin/riscv32-unknown-elf-gcc}
CFLAGS="-march=rv32i_zicsr -mabi=ilp32 -O2 -ffreestanding -fno-builtin -fno-tree-loop-distribute-patterns -nostdlib -nostartfiles -mcmodel=medany"
W=$PWD/build/bench
PROGS="bubble64 quicksort matmul8 sieve fib crc32 queens vm strings collatz bsearch"
rm -rf "$W" && mkdir -p "$W"

# Build the core from a patched copy, the same way as run.sh
cp -r "$RTL" "$W/rtl"
sed -i "s/adress<=32'h00000000;/adress<=32'h80000000;/" "$W/rtl/program_counter.sv"
sed -i 's/data_mem #(32,2048)/data_mem #(32,131072)/' "$W/rtl/top.sv"
VERILATOR_ROOT=$PWD/tools/verilator tools/verilator/bin/verilator --cc --exe --build -j 4 -O3 \
    --public-flat-rw -Wno-fatal -Wno-lint -Wno-style -Wno-BLKANDNBLK -Wno-MULTIDRIVEN \
    --top-module top --Mdir "$W/obj" "$W"/rtl/*.sv bench/bench_tb.cpp > "$W/verilator.log" 2>&1 \
    || { grep -E '%Error|error:' "$W/verilator.log" | head; exit 2; }

# Compile each program, plus "all": every program in one, run three times
objs=""
{
    for p in $PROGS; do echo "int main_$p(void);"; done
    echo 'int main(void) { for (int i = 0; i < 3; i++) {'
    for p in $PROGS; do echo "main_$p();"; done
    echo '} return 0; }'
} > "$W/all.c"
for p in $PROGS; do
    $GCC $CFLAGS -T bench/link.ld bench/crt.S "bench/$p.c" -lgcc -o "$W/$p.elf"
    $GCC $CFLAGS -Dmain="main_$p" -c "bench/$p.c" -o "$W/$p.o"
    "${GCC%gcc}objcopy" --keep-global-symbol="main_$p" "$W/$p.o"
    objs="$objs $W/$p.o"
done
$GCC $CFLAGS -T bench/link.ld bench/crt.S "$W/all.c" $objs -lgcc -o "$W/all.elf"

report() {  # report <name> <result check>   (reads bench_tb's numbers from $STATS)
    echo "$STATS" | awk -v n="$1" -v r="$2" '{ t = $3+$5+$7; m = $4+$6+$8
        printf "%-12s %9d %6.2f %9d %7d %6.1f%% %9.1f%%   %s\n", n, $1, $1/$2, t, m, 100*m/t, $3 ? 100*$4/$3 : 0, r }'
}
printf "%-12s %9s %6s %9s %7s %7s %10s   %s\n" program cycles CPI branches missed "miss%" "cond-miss%" "vs Spike"
for p in simple_loop matrix_2x2 bubble_sort matrix_3x3; do
    STATS=$("$W/obj/Vtop" "../sim/seed/$p.hex" - hand) || true
    report "$p" "-"
done
for p in $PROGS all; do
    "${GCC%gcc}objcopy" -O binary "$W/$p.elf" "$W/$p.bin"
    hexdump -v -e '1/4 "%08X\n"' "$W/$p.bin" > "$W/$p.hex"
    if STATS=$("$W/obj/Vtop" "$W/$p.hex" "$W/core.log"); then
        timeout 100 tools/spike/bin/spike --isa=rv32i_zicsr_zifencei --priv=m -l --log-commits \
            --log=/dev/stdout "$W/$p.elf" 2> /dev/null | head -c 300M > "$W/spike.log" || true
        check=$(python3 compare.py "$W/spike.log" "$W/core.log" | head -1) || true
        check=${check%%[: ]*}
    else
        check="HUNG"
    fi
    report "$p" "$check"
done
rm -f "$W/spike.log" "$W/core.log"
