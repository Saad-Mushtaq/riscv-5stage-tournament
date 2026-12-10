#include "lib.h"
int a[64];
int main(){ for(int i=0;i<64;i++)a[i]=rnd()&1023; for(int i=0;i<64;i++)for(int j=0;j<63-i;j++)if(a[j]>a[j+1]){int t=a[j];a[j]=a[j+1];a[j+1]=t;} sink=a[10]; return 0; }
