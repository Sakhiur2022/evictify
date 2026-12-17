// Host-only tick counter for the pareto (no cost model) evaluation.
// bio.c is patched at build time (harness.build_timed) to call these around the LIVE request loop only
// (cold start, dry run, consistency checks and printing are NOT timed).
//
// Backends, chosen at run time (env XV6_EVO_TICKS = auto | perf | thread | tsc ; default auto = first that works):
//   perf   CPU cycles counted by the kernel for THIS thread, user mode only (perf_event_open, cycles:u).
//          Not wall time: time spent descheduled / in interrupts / on other processes is NOT counted, and the result does
//          not depend on the clock frequency.  Least noisy.  Needs kernel.perf_event_paranoid <= 2 (and a PMU: not in most VMs).
//   thread CLOCK_THREAD_CPUTIME_ID: CPU time of this thread in ns.  Excludes time descheduled, still affected by frequency.
//   tsc    serialised rdtsc: wall-clock ticks (includes everything that steals the CPU).  Noisiest; only if nothing else works.
#define _GNU_SOURCE
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>
#if defined(__linux__)
#include <linux/perf_event.h>
#include <sys/syscall.h>
#endif

enum { B_PERF, B_THREAD, B_TSC };
static int backend = -1, pfd = -1;
static uint64_t t_start, t_last;

static uint64_t tsc_now(void){
#if defined(__x86_64__) || defined(__i386__)
  uint32_t lo, hi;
  __asm__ volatile("lfence\n\trdtsc\n\tlfence" : "=a"(lo), "=d"(hi) :: "memory");
  return ((uint64_t)hi << 32) | lo;
#else
  struct timespec ts;
  clock_gettime(CLOCK_MONOTONIC_RAW, &ts);
  return (uint64_t)ts.tv_sec * 1000000000ull + (uint64_t)ts.tv_nsec;
#endif
}
static uint64_t thread_now(void){
  struct timespec ts;
  clock_gettime(CLOCK_THREAD_CPUTIME_ID, &ts);
  return (uint64_t)ts.tv_sec * 1000000000ull + (uint64_t)ts.tv_nsec;
}
static uint64_t perf_now(void){
  uint64_t v = 0;
  if(read(pfd, &v, sizeof v) != (ssize_t)sizeof v) return 0;
  return v;
}
static int perf_open(void){
#if defined(__linux__) && defined(__NR_perf_event_open)
  struct perf_event_attr a;
  memset(&a, 0, sizeof a);
  a.type = PERF_TYPE_HARDWARE;
  a.size = sizeof a;
  a.config = PERF_COUNT_HW_CPU_CYCLES;
  a.exclude_kernel = 1;
  a.exclude_hv = 1;
  pfd = (int)syscall(__NR_perf_event_open, &a, 0, -1, -1, 0);   // this thread, any cpu
  if(pfd < 0) return -1;
  { uint64_t t0 = perf_now(), t1 = perf_now(); if(t1 == 0 || t1 < t0){ close(pfd); pfd = -1; return -1; } }   // sanity: counter ticks
  return 0;
#else
  return -1;
#endif
}
static void pick(void){
  const char *w = getenv("XV6_EVO_TICKS");
  if(!w || !*w) w = "auto";
  if(!strcmp(w, "tsc")) backend = B_TSC;
  else if(!strcmp(w, "thread")) backend = B_THREAD;
  else if(!strcmp(w, "perf") || !strcmp(w, "auto")){
    if(perf_open() == 0) backend = B_PERF;
    else backend = !strcmp(w, "perf") ? B_TSC : B_THREAD;       // "perf" requested but unavailable: tsc (reported), auto: thread
  } else backend = B_TSC;
}
static uint64_t now(void){
  if(backend < 0) pick();
  return backend == B_PERF ? perf_now() : backend == B_THREAD ? thread_now() : tsc_now();
}
void host_timer_start(void){ t_start = now(); }
void host_timer_stop(void){ t_last = now() - t_start; }
unsigned long long host_timer_last(void){ return (unsigned long long)t_last; }
const char *host_timer_backend(void){
  if(backend < 0) pick();
  return backend == B_PERF ? "perf-cycles-user" : backend == B_THREAD ? "thread-cpu-time" : "tsc-wall";
}
