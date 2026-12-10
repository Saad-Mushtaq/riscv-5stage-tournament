#!/usr/bin/env python3
"""Repair the load/store streams in a riscv-dv program.
riscv-dv's Python generator emits misaligned accesses, and bases them on a register it never set up.
Every stream gets a valid base (the middle of its 4 KB data page) and aligned offsets.
Usage: fix_mem.py <program.S>"""
import re
import sys

ABI = ["zero", "ra", "sp", "gp", "tp", "t0", "t1", "t2", "s0", "s1"] + ["a%d" % i for i in range(8)] \
    + ["s%d" % i for i in range(2, 12)] + ["t%d" % i for i in range(3, 7)]
SIZE = {"lb": 1, "lbu": 1, "lh": 2, "lhu": 2, "lw": 4, "sb": 1, "sh": 2, "sw": 4}
BRANCHES = ("beq", "bne", "blt", "bge")          # bltu/bgeu included by prefix
START = re.compile(r"^(.*\bla\s+)\w+(, \w+)\+\d+( #start riscv_load_store_\w+)")
ACCESS = re.compile(r"^(.*?\b(lbu?|lhu?|lw|sb|sh|sw)\s+\w+, )(-?\d+) \(\w+\)(.*)$")

path = sys.argv[1]
lines = open(path).read().split("\n")
main = next(i for i, l in enumerate(lines) if l.startswith("main:"))
stop = next(i for i in range(main, len(lines)) if re.search(r"\bla x\d+, test_done", lines[i]))

fixed = 0
i = main
while i < stop:
    start = START.match(lines[i])
    if not start:
        if ACCESS.match(lines[i]):
            sys.exit("fix_mem.py: load/store outside a stream, line %d: %s" % (i + 1, lines[i]))
        i += 1
        continue
    end = next(j for j in range(i, stop) if "#end riscv_load_store" in lines[j])
    written = set()
    for line in lines[i + 1:end + 1]:
        m = re.match(r"\s*(?:\w+:)?\s*(\w+)\s+(\w+)", line)
        if m and not m[1].startswith(BRANCHES) and m[1] not in ("sb", "sh", "sw"):
            written.add(m[2])
    base = next((r for r in ABI[5:] if r not in written), None)
    if base is None:
        sys.exit("fix_mem.py: no free base register, try another seed")
    lines[i] = "%s%s%s+2048%s" % (start[1], base, start[2], start[3])
    for j in range(i + 1, end + 1):
        m = ACCESS.match(lines[j])
        if m:
            size = SIZE[m[2]]
            lines[j] = "%s%d (%s)%s" % (m[1], int(m[3]) // size * size, base, m[4])
            fixed += 1
    i = end + 1
open(path, "w").write("\n".join(lines))
print("fix_mem.py: %d loads/stores repaired" % fixed)
