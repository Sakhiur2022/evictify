// Host-only cycle timer for the pareto (no cost model) evaluation.
// bio.c is patched at build time (harness.build_timed) to call these around the LIVE request loop only
// (cold start, dry run, consistency checks and printing are NOT timed).
#include <stdint.h>
#include <time.h>

static uint64_t t_start, t_last;

static inline uint64_t now_ticks(void){
#if defined(__x86_64__) || defined(__i386__)
  uint32_t lo, hi;
  __asm__ volatile("lfence\n\trdtsc\n\tlfence" : "=a"(lo), "=d"(hi) :: "memory");   // serialised TSC read
  return ((uint64_t)hi << 32) | lo;
#else
  struct timespec ts;                                                                   // fallback: ns
  clock_gettime(CLOCK_MONOTONIC_RAW, &ts);
  return (uint64_t)ts.tv_sec * 1000000000ull + (uint64_t)ts.tv_nsec;
#endif
}
void host_timer_start(void){ t_start = now_ticks(); }
void host_timer_stop(void){ t_last = now_ticks() - t_start; }
unsigned long long host_timer_last(void){ return (unsigned long long)t_last; }
