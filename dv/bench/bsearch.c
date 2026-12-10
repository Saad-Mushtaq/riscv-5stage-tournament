#include "lib.h"
int a[256];
__attribute__((noinline)) int bs(int k){ int l=0,h=255; while(l<=h){ int m=(l+h)>>1; if(a[m]==k) return m; if(a[m]<k) l=m+1; else h=m-1; } return -1; }
int main(){ for(int i=0;i<256;i++)a[i]=i*3; int s=0; for(int i=0;i<200;i++) s+=bs(rnd()&767); sink=s; return 0; }
