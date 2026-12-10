#include "lib.h"
int a[300];
__attribute__((noinline)) void qs(int l,int r){ if(l>=r)return; int p=a[(l+r)>>1],i=l,j=r; while(i<=j){ while(a[i]<p)i++; while(a[j]>p)j--; if(i<=j){int t=a[i];a[i]=a[j];a[j]=t;i++;j--;} } qs(l,j); qs(i,r); }
int main(){ for(int i=0;i<300;i++)a[i]=rnd()&0xffff; qs(0,299); for(int i=0;i<300;i++) sink=a[i]; return 0; }
