#include "lib.h"
int main(){ int best=0; for(u32 n=1;n<60;n++){ u32 x=n; int k=0; while(x!=1){ if(x&1)x=x+x+x+1; else x>>=1; k++; } if(k>best)best=k; } sink=best; return 0; }
