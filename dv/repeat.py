#!/usr/bin/env python3
"""Edit a riscv-dv program so its main section runs N times.
Usage: repeat.py <program.S> <N>"""
import re
import sys

ABI = ["zero", "ra", "sp", "gp", "tp", "t0", "t1", "t2", "s0", "s1"] + ["a%d" % i for i in range(8)] \
    + ["s%d" % i for i in range(2, 12)] + ["t%d" % i for i in range(3, 7)]
BRANCHES = ("beq", "bne", "blt", "bge")          # bltu/bgeu included by prefix
STORES = ("sb", "sh", "sw")

path, count = sys.argv[1], int(sys.argv[2])
lines = open(path).read().split("\n")
start = next(i for i, l in enumerate(lines) if l.startswith("main:"))
end = next(i for i in range(start, len(lines)) if re.search(r"\bla x\d+, test_done", lines[i]))

# The loop counter must be a register that main never writes.
written = set()
for line in lines[start:end]:
    m = re.match(r"\s*(?:\w+:)?\s*(\w+)\s+(\w+)", line)
    if m and not m[1].startswith(BRANCHES) and m[1] not in STORES:
        written.add(m[2])
exit_reg = re.search(r"la (x\d+)", lines[end])[1]
free = [a for i, a in enumerate(ABI) if i and a not in written and "x%d" % i not in written and "x%d" % i != exit_reg]
if not free:
    sys.exit("repeat.py: no free register for the loop counter, try another seed")
reg = free[0]

lines[end:end] = ["addi %s, %s, -1" % (reg, reg), "beqz %s, repeat_done" % reg, "j main", "repeat_done:"]
lines[start:start] = ["li %s, %d" % (reg, count)]
open(path, "w").write("\n".join(lines))
