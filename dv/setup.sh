#!/bin/bash
# Installs riscv-dv, Spike and Verilator into dv/tools (about 300 MB). No sudo needed.
# Spike and Verilator need several GB while compiling, so they are built in /tmp and removed after.
# Safe to rerun: finished steps are skipped. To uninstall, delete dv/tools.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p tools && cd tools
TOOLS=$PWD
JOBS=${JOBS:-4}
BUILD=$(mktemp -d /tmp/riscv-dv-setup.XXXXXX)
trap 'rm -rf "$BUILD"' EXIT

RISCV_DV_REV=f557b89ed6881a20515481a2585e9d004cd9642b
SPIKE_REV=d1295e88118bbe4a568f823c376ad56534ace7cb
VERILATOR_REV=v5.054

fetch() {  # fetch <dir> <url> <revision>
    [ -d "$1/.git" ] || git init -q "$1"
    git -C "$1" fetch -q --depth 1 "$2" "$3"
    git -C "$1" checkout -q FETCH_HEAD
    git -C "$1" submodule --quiet update --init --depth 1
}

run_logged() {  # run_logged <log> <command...>
    local log=$1; shift
    "$@" > "$log" 2>&1 || { tail -5 "$log"; echo "Failed. Full log: $log"; exit 1; }
}

if [ ! -e riscv-dv.done ]; then
    echo "== riscv-dv"
    fetch riscv-dv https://github.com/chipsalliance/riscv-dv.git $RISCV_DV_REV
    python3 -m venv venv
    venv/bin/pip install -q --no-cache-dir PyYAML bitstring tabulate 'pandas<=2.2.3' \
        pyvsc==0.9.1.10086043874 pyucis==0.1.3.7162246580 pyboolector==3.2.4.20240823.1
    touch riscv-dv.done
fi

if [ ! -e spike.done ]; then
    echo "== Spike (several minutes)"
    fetch "$BUILD/spike" https://github.com/riscv-software-src/riscv-isa-sim.git $SPIKE_REV
    mkdir -p "$BUILD/spike/build" && cd "$BUILD/spike/build"
    run_logged "$TOOLS/spike.log" ../configure --with-boost=no --with-boost-asio=no --with-boost-regex=no
    # -w: GCC 11 gives a false warning, and Spike treats warnings as errors
    run_logged "$TOOLS/spike.log" make -j$JOBS CXX="g++ -w" spike
    cd "$TOOLS"
    mkdir -p spike/bin && strip -o spike/bin/spike "$BUILD/spike/build/spike"
    touch spike.done
fi

if [ ! -e verilator.done ]; then
    echo "== Verilator (several minutes)"
    fetch "$BUILD/verilator" https://github.com/verilator/verilator.git $VERILATOR_REV
    cd "$BUILD/verilator"
    run_logged "$TOOLS/verilator.log" autoconf
    run_logged "$TOOLS/verilator.log" ./configure
    run_logged "$TOOLS/verilator.log" make -j$JOBS -C src opt
    strip bin/verilator_bin
    cd "$TOOLS"
    rm -rf verilator && mkdir verilator && cp -r "$BUILD/verilator/bin" "$BUILD/verilator/include" verilator/
    touch verilator.done
fi

echo "Setup done."
