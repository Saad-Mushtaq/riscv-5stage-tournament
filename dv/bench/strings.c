#include "lib.h"
char t[400]; const char p[]="abca";
__attribute__((noinline)) int len(const char*s){int n=0;while(*s++)n++;return n;}
__attribute__((noinline)) int cmpn(const char*a,const char*b,int n){ for(int i=0;i<n;i++) if(a[i]!=b[i]) return a[i]-b[i]; return 0; }
int main(){ for(int i=0;i<399;i++)t[i]='a'+(rnd()%3); int hits=0,L=len(t),m=len(p); for(int i=0;i+m<=L;i++) if(!cmpn(t+i,p,m)) hits++; sink=hits; return 0; }
