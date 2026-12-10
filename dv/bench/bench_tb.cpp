// Runs a hex program and counts branches and mispredictions.
// Usage: Vtop <program.hex> <core_trace.log or -> [hand]
//   hand: a program from sim/seed, which ends by writing 0x32B1ADCF to 0x7FC instead of with ecall.
// Prints: cycles instructions, then total and mispredicted for branches, jal, jalr
#include "Vtop.h"
#include "Vtop___024root.h"
#include "verilated.h"
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <vector>
#define SIG(n) top->rootp->top__DOT__##n
double sc_time_stamp(){return 0;}
int main(int c,char**v){
  bool hand=c>3; std::vector<unsigned> im; FILE*h=fopen(v[1],"r"); for(unsigned w;fscanf(h,"%x",&w)==1;)im.push_back(w); fclose(h);
  FILE*t=(c>2&&strcmp(v[2],"-"))?fopen(v[2],"w"):0;
  Vtop*top=new Vtop; top->clk=0;top->reset=0;top->eval();
  for(size_t i=0;i<im.size();i++){SIG(IMEM__DOT__instr_mem)[i]=im[i]; if(!hand)SIG(DMEM__DOT__data_memory)[i]=im[i];}
  for(int i=0;i<4;i++){top->clk=1;top->eval();top->clk=0;top->eval();} top->reset=1;top->eval();
  long cyc=0,ins=0,n[3]={0},m[3]={0}; int drain=-1;
  while(cyc<5000000&&drain!=0){
    if(t&&SIG(RegWEn_reg_wb)&&SIG(rsw_reg_wb))fprintf(t,"%08x x%d %08x\n",SIG(pc_reg_wb)-4,SIG(rsw_reg_wb),SIG(dataW));
    unsigned op=SIG(opcode_reg_id); if(op)ins++;
    int k=op==0x63?0:op==0x6f?1:op==0x67?2:-1;
    if(k>=0){n[k]++;m[k]+=SIG(mispredict_i); }
    if(hand&&SIG(DMEM__DOT__data_memory)[0x7fc>>2]==0x32B1ADCF)break;
    if(drain>0)drain--; else if(!hand&&SIG(instruction_reg_if)==0x73&&!SIG(flush)&&!SIG(stall))drain=3;
    top->clk=1;top->eval();top->clk=0;top->eval();cyc++;}
  if(t)fclose(t);
  printf("%ld %ld %ld %ld %ld %ld %ld %ld\n",cyc,ins,n[0],m[0],n[1],m[1],n[2],m[2]);
  return cyc>=5000000;
}
