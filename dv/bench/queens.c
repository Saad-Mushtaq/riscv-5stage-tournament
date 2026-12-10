#include "lib.h"
int col[8]; 
__attribute__((noinline)) int ok(int r){ for(int i=0;i<r;i++){ int d=col[r]-col[i]; if(d<0)d=-d; if(d==0||d==r-i) return 0;} return 1; }
__attribute__((noinline)) int place(int r,int n){ if(r==n) return 1; int s=0; for(int c=0;c<n;c++){ col[r]=c; if(ok(r)) s+=place(r+1,n);} return s; }
int main(){ sink=place(0,6); return 0; }
