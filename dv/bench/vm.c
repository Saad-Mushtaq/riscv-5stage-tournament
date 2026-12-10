#include "lib.h"
/* bytecode interpreter: switch -> jump table -> jalr */
const unsigned char prog[]={0,40,1,3,2,0,3,0,4,0,5,0,6,0,7,14, 8,4,9,0};
__attribute__((noinline,optimize("jump-tables"))) int step(int op,int arg,int acc){ switch(op){case 0:return acc+arg;case 1:return acc^arg;case 2:return acc<<1;case 3:return acc>>2;case 4:return acc+7;case 5:return acc|1;case 6:return acc-3;case 7:return acc&0xffff;case 8:return acc^(acc>>3);default:return acc+1;} }
int main(){ int acc=0; for(int it=0;it<60;it++) for(int pc=0;pc<20;pc+=2) acc=step(prog[pc],prog[pc+1],acc); sink=acc; return 0; }
