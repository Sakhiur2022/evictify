// Timing driver: runs the SAME bcache_bench() repeatedly in one process.
// usage: bctime WARMUP REPS workload scan hot interval passes rounds
// Every repetition does its own identical cold start, so the repetitions are directly comparable.
// stdout of all but the last repetition goes to /dev/null; the last one prints the normal CSV line.
// Then: TIMES,<cycles of rep 1>,<rep 2>,...   (cycles = TSC ticks of the live request loop only)
#include <stdlib.h>
#include <stdio.h>
#include <unistd.h>
extern int open(const char *, int, ...);   /* xv6 fcntl.h shadows the system one */
#include "types.h"
#include "defs.h"
unsigned long long host_timer_last(void);
const char *host_timer_backend(void);
int main(int argc, char **argv){
  int a[8] = {0, 5, 2, 120, 4, 40, 3, 5};
  int i, r, sv, dn, warm, reps;
  unsigned long long *t;
  for(i = 0; i < 8 && i + 1 < argc; i++) a[i] = atoi(argv[i+1]);
  warm = a[0]; reps = a[1];
  if(reps < 1 || reps > 1000) return 1;
  t = malloc(sizeof(*t) * (size_t)reps);
  binit();
  fflush(stdout);
  sv = dup(1); dn = open("/dev/null", 1 /* O_WRONLY */); dup2(dn, 1);
  for(r = 0; r < warm + reps; r++){
    if(bcache_bench(a[2], a[3], a[4], a[5], a[6], a[7], 0) < 0){ fflush(stdout); dup2(sv, 1); fprintf(stderr, "invalid parameters\n"); return 1; }
    if(r >= warm) t[r - warm] = host_timer_last();
  }
  fflush(stdout); dup2(sv, 1);
  bcache_bench(a[2], a[3], a[4], a[5], a[6], a[7], 0);        // printed run: CSV line for exact counters
  printf("BACKEND,%s\n", host_timer_backend());
  printf("TIMES");
  for(r = 0; r < reps; r++) printf(",%llu", t[r]);
  printf("\n");
  return 0;
}
