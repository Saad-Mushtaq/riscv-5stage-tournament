#include "lib.h"
__attribute__((noinline,optimize("O1"))) int fib(int n){ return n<2?n:fib(n-1)+fib(n-2); }
int main(){ sink=fib(13); return 0; }
