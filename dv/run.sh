#!/bin/bash
# Generates a random program with riscv-dv, runs it on Spike and on the core, and compares the two.
# Usage: ./run.sh <test> [seed]      (tests are listed in testlist.yaml)
#        ./run.sh directed/<name>.S  (runs a hand-written program instead of generating one)
set -euo pipefail
cd "$(dirname "$(realpath "$0")")"
[ $# -ge 1 ] || { sed -n '3,4s/^# //p' "$0"; grep -E '^- test:|description:' testlist.yaml; exit 2; }
TEST=$(basename "$1" .S)
SEED=${2:-$RANDOM}
[[ $1 != *.S ]] || SEED=directed
[ -e tools/verilator.done ] || { echo "Run ./setup.sh first."; exit 2; }

export PATH=$PWD/tools/venv/bin:$PATH
export PYTHONPATH=$PWD/tools/riscv-dv/pygen        # riscv-dv only finds its own modules when run from its folder
export RISCV_GCC=${RISCV_GCC:-/opt/riscv/bin/riscv32-unknown-elf-gcc}
export RISCV_OBJCOPY=${RISCV_OBJCOPY:-${RISCV_GCC%gcc}objcopy}
OUT=$PWD/build/${TEST}_$SEED
PROG=$OUT/asm_test/${TEST}_0
mkdir -p build

# 1. Build the core from a patched copy, so ../rtl is never changed:
#    reset PC 0x80000000 (where Spike starts) and a data memory big enough for riscv-dv.
if [ ! -x build/obj/Vtop ] || [ -n "$(find ../rtl tb_verilator.cpp run.sh -newer build/obj/Vtop)" ]; then
    echo "== building core"
    rm -rf build/rtl build/obj && cp -r ../rtl build/rtl
    sed -i "s/adress<=32'h00000000;/adress<=32'h80000000;/" build/rtl/program_counter.sv
    sed -i 's/data_mem #(32,2048)/data_mem #(32,131072)/' build/rtl/top.sv
    grep -q "32'h80000000" build/rtl/program_counter.sv && grep -q '#(32,131072) DMEM' build/rtl/top.sv \
        || { echo "The RTL changed, so the patches in run.sh no longer apply."; exit 2; }
    VERILATOR_ROOT=$PWD/tools/verilator tools/verilator/bin/verilator --cc --exe --build -j 4 -O3 \
        --public-flat-rw -Wno-fatal -Wno-lint -Wno-style -Wno-BLKANDNBLK -Wno-MULTIDRIVEN \
        --top-module top --Mdir build/obj build/rtl/*.sv tb_verilator.cpp > build/verilator.log 2>&1 \
        || { grep -E '%Error|error:' build/verilator.log | head; echo "See dv/build/verilator.log"; exit 2; }
fi

# 2. Generate and compile the program
if [ $SEED = directed ]; then
    mkdir -p "$OUT/asm_test" && cp "$1" "$PROG.S"
else
    echo "== generating $TEST, seed $SEED"
    python tools/riscv-dv/run.py --test "$TEST" --testlist testlist.yaml --target rv32i --simulator pyflow \
        --seed "$SEED" --steps gen -o "$OUT" > "build/${TEST}_$SEED.gen.log" 2>&1 \
        || { tail -5 "build/${TEST}_$SEED.gen.log"; exit 2; }
    [ -s "$PROG.S" ] || { echo "No program was generated. See $OUT"; exit 2; }
    [[ $TEST != loadstore && $TEST != mixed ]] || python fix_mem.py "$PROG.S"
    [[ $TEST != *_loop ]] || python repeat.py "$PROG.S" 20
fi
"$RISCV_GCC" -march=rv32i_zicsr_zifencei -mabi=ilp32 -static -mcmodel=medany -nostdlib -nostartfiles \
    -Itools/riscv-dv/user_extension -Idirected -Ttools/riscv-dv/scripts/link.ld "$PROG.S" -o "$PROG.elf"
"$RISCV_OBJCOPY" -O binary "$PROG.elf" "$PROG.bin"
hexdump -v -e '1/4 "%08X\n"' "$PROG.bin" > "$PROG.hex"

# 3. Run it on both, then compare
#    riscv-dv's trap handler can loop forever after the test's final ecall, filling the disk with log.
#    Capping the log at 20 MB stops that. compare.py only needs it up to the ecall, and checks it got there.
timeout 60 tools/spike/bin/spike --isa=rv32i_zicsr_zifencei --priv=m -l --log-commits \
    --log=/dev/stdout "$PROG.elf" 2> /dev/null | head -c 20M > "$OUT/spike.log" || true
build/obj/Vtop "$PROG.hex" "$OUT/core.log" || true
python compare.py "$OUT/spike.log" "$OUT/core.log"
