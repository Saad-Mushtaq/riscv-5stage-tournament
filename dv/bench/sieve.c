#include "lib.h"
char f[1000];
int main(){ int n=0; for(int i=2;i<1000;i++) if(!f[i]){ n++; for(int j=i+i;j<1000;j+=i) f[j]=1; } sink=n; return 0; }
