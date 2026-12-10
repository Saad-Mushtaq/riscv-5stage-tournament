#!/usr/bin/env python3
"""Compare the core's register writes with Spike's, in order (pc, register, value).
Usage: compare.py <spike.log> <core_trace.log>"""
import re
import sys

COMMIT = re.compile(r"core\s+0: \d 0x([0-9a-f]+) \(0x([0-9a-f]+)\)(?: x\s*(\d+)\s+0x([0-9a-f]+))?")


def spike_writes(path):
    """Register writes from _start up to the final ecall. CSR reads are skipped: the core has no CSRs."""
    writes, started, ended = [], False, False
    for line in open(path):
        if re.match(r"core\s+0: 0x[0-9a-f]+ \(0x00000073\)", line):
            ended = True
            break
        m = COMMIT.match(line)
        if not m:
            continue
        pc, insn = int(m[1], 16), int(m[2], 16)
        started = started or pc == 0x80000000
        if started and m[3] and m[3] != "0" and insn & 0x7F != 0x73:
            writes.append((pc, int(m[3]), int(m[4], 16)))
    return writes, ended


def core_writes(path):
    out = []
    for line in open(path):
        pc, rd, val = line.split()
        out.append((int(pc, 16), int(rd[1:]), int(val, 16)))
    return out


def show(w):
    return "pc=%08x x%-2d = %08x" % w if w else "(nothing: trace ended)"


ref, ended = spike_writes(sys.argv[1])
core = core_writes(sys.argv[2])
if not ref or not ended:
    sys.exit("ERROR: Spike log is incomplete (%d writes, reached ecall: %s)" % (len(ref), ended))
for i in range(max(len(ref), len(core))):
    r = ref[i] if i < len(ref) else None
    c = core[i] if i < len(core) else None
    if r != c:
        print("FAILED at register write %d of %d" % (i + 1, len(ref)))
        for j in range(max(0, i - 3), i):
            print("   both   %s" % show(ref[j]))
        print("   spike  %s" % show(r))
        print("   core   %s" % show(c))
        sys.exit(1)
print("PASSED: all %d register writes match Spike" % len(ref))
