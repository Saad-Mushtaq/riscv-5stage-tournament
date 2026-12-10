#include "lib.h"
int a[8][8],b[8][8],c[8][8];
int main(){ for(int i=0;i<8;i++)for(int j=0;j<8;j++){a[i][j]=rnd()&15;b[i][j]=rnd()&15;} for(int i=0;i<8;i++)for(int j=0;j<8;j++){int s=0;for(int k=0;k<8;k++)s+=a[i][k]*b[k][j];c[i][j]=s;} sink=c[3][4]; return 0; }
