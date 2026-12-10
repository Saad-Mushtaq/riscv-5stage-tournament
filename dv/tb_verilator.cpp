// Runs a hex program on the core and logs every register write at the WB stage.
// Usage: Vtop <program.hex> <core_trace.log> [max_cycles]
// Log format: <pc> <rd> <value>
#include "Vtop.h"
#include "Vtop___024root.h"
#include "verilated.h"
#include <cstdio>
#include <cstdlib>
#include <vector>

#define SIG(name) top->rootp->top__DOT__##name

static const size_t IMEM_WORDS = 131072;
static const size_t DMEM_WORDS = 131072;   // see the DMEM patch in run.sh

double sc_time_stamp() { return 0; }

int main(int argc, char **argv) {
    if (argc < 3) { fprintf(stderr, "usage: %s program.hex trace.log [max_cycles]\n", argv[0]); return 2; }
    long max_cycles = argc > 3 ? atol(argv[3]) : 1000000;

    std::vector<unsigned> image;
    FILE *hex = fopen(argv[1], "r");
    if (!hex) { perror(argv[1]); return 2; }
    for (unsigned w; fscanf(hex, "%x", &w) == 1;) image.push_back(w);
    fclose(hex);
    if (image.size() > IMEM_WORDS) { fprintf(stderr, "program too big: %zu words\n", image.size()); return 2; }

    FILE *trace = fopen(argv[2], "w");
    if (!trace) { perror(argv[2]); return 2; }

    Vtop *top = new Vtop;
    top->clk = 0; top->reset = 0; top->eval();
    for (size_t i = 0; i < image.size(); i++) {
        SIG(IMEM__DOT__instr_mem)[i] = image[i];
        if (i < DMEM_WORDS) SIG(DMEM__DOT__data_memory)[i] = image[i];
    }
    for (int i = 0; i < 4; i++) { top->clk = 1; top->eval(); top->clk = 0; top->eval(); }
    top->reset = 1; top->eval();

    long cycles = 0, branches = 0, mispredicts = 0;
    int drain = -1;                        // cycles left once ecall is in ID: it reaches WB in 3
    while (cycles < max_cycles && drain != 0) {
        if (SIG(RegWEn_reg_wb) && SIG(rsw_reg_wb) != 0)
            fprintf(trace, "%08x x%d %08x\n", SIG(pc_reg_wb) - 4, SIG(rsw_reg_wb), SIG(dataW));
        unsigned op = SIG(opcode_reg_id);
        if (op == 0x63 || op == 0x6f || op == 0x67) { branches++; mispredicts += SIG(mispredict_i); }
        if (drain > 0) drain--;
        else if (SIG(instruction_reg_if) == 0x73 && !SIG(flush) && !SIG(stall)) drain = 3;
        top->clk = 1; top->eval();
        top->clk = 0; top->eval();
        cycles++;
    }
    fclose(trace);
    printf("cycles=%ld branches=%ld mispredicts=%ld%s\n", cycles, branches, mispredicts,
           drain == 0 ? "" : "  TIMEOUT: never reached ecall");
    return drain == 0 ? 0 : 1;
}
