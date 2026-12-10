#include "lib.h"
int main(){ u32 c=~0u; for(int i=0;i<200;i++){ c^=rnd()&255; for(int k=0;k<8;k++) if(c&1)c=(c>>1)^0xEDB88320u; else c>>=1; } sink=c; return 0; }
