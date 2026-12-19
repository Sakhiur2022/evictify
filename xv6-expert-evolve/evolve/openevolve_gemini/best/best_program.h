// policy_evolve.h -- buffer-cache replacement policy (target of OpenEvolve).
//
// HOW THIS FILE IS USED
//   bio.c includes this file when built with -DBCACHE_EVOLVED -DBCACHE_LOOKUP_HASH.
//   Lookup, locking, hit/miss accounting and safety checks are done by bio.c and are
//   NOT part of the policy.  The policy decides only WHICH buffer to recycle.
//
// HOOKS (all run with bcache.lock held; never sleep, never allocate, no I/O)
//   pol_init()                       reset your state (storage is already zeroed).
//   pol_on_hit(i)                    block cached in buffer i was requested again.
//   pol_on_load(i, blockno, old)     buffer i now holds `blockno`; `old` was its previous
//                                    block (0xffffffff if it held nothing): ghost-list hook.
//   pol_on_release(i)                buffer i was released (refcnt reached 0).
//   pol_victim(blockno)              a miss on `blockno`: return the index (0..NBUF-1) of a
//                                    buffer to recycle.  The returned buffer MUST be free:
//                                    call pol_cand_ok(i) on candidates; it returns 1 only if
//                                    buffer i has refcnt==0 and is not dirty.  Returning a
//                                    busy or dirty buffer is a fatal error.
//
// ALLOWED INTERFACE (everything else is rejected by the evaluator)
//   pol_cand_ok(i)    inspect candidate i                      cost: 1 inspection
//   pol_now()         logical time = number of requests so far  cost: free
//   P_GET(i, f)       read field f of per-buffer state i        cost: 1 read
//   P_SET(i, f, v)    write field f of per-buffer state i       cost: 1 write
//   G_GET(f)          read global policy field f                cost: 1 read
//   G_SET(f, v)       write global policy field f               cost: 1 write
//   ALL persistent policy state must live in struct pol_meta (one per buffer) and
//   struct pol_global (one per cache), accessed ONLY through the macros above.
//   Memory used by these two structs is measured and reported.
//   NBUF (compile-time constant, 30..120 in tests) is available.
//   Use only 32-bit integer types (int, uint, unsigned char, short): the code must
//   also compile into the 32-bit xv6 kernel with -Wall -Werror (no unused functions).
//
// COST MODEL (identical for every policy; see BCBENCH_USAGE.txt)
//   miss = 4000us, hit = 10us, each inspection/read = 1us, each write = 1us.
//   So avoiding a miss is worth ~4000 operations of bookkeeping.

#define P_GET(i, f)    (pol_ops.reads++,  pol_pm[(i)].f)
#define P_SET(i, f, v) (pol_ops.writes++, pol_pm[(i)].f = (v))
#define G_GET(f)       (pol_ops.reads++,  pol_pg.f)
#define G_SET(f, v)    (pol_ops.writes++, pol_pg.f = (v))

// EVOLVE-BLOCK-START
struct pol_meta {
  unsigned char ref;
};
struct pol_global {
  int hand;
  uint last_blk;
  int regret;
  int last_evicted_idx;
  uint ghost[128];
};
// EVOLVE-BLOCK-END

static struct pol_meta   pol_pm[NBUF];
static struct pol_global pol_pg;

// EVOLVE-BLOCK-START
static void
pol_init(void)
{
  G_SET(hand, 0);
  G_SET(regret, 0);
  G_SET(last_evicted_idx, -1);
  for(int i = 0; i < 128; i++) G_SET(ghost[i], 0xffffffff);
}

static void
pol_on_hit(int i)
{
  int r = P_GET(i, ref);
  if(r < 8)
    P_SET(i, ref, r + 1);
}

static void
pol_on_load(int i, uint blockno, uint old)
{
  uint last = G_GET(last_blk);
  int rgt = G_GET(regret);

  // Sequential scan detection: decrement regret (lean towards GCLOCK).
  if(blockno == last + 1){
    if(rgt > -128) G_SET(regret, rgt - 1);
  }
  G_SET(last_blk, blockno);

  // Ghost table: direct-mapped.
  // A ghost hit means we evicted a block that we needed again soon.
  // This happens in loops larger than the cache size.
  uint hash = blockno & 127;
  if(G_GET(ghost[hash]) == blockno){
    // Give it a higher starting frequency.
    P_SET(i, ref, 2);
    // Increase regret to switch towards MRU behavior for loop-thrashing protection.
    if(rgt < 128) G_SET(regret, rgt + 12);
  } else {
    P_SET(i, ref, 0);
  }

  // Record eviction in ghost table.
  if(old != 0xffffffff) {
    G_SET(ghost[old & 127], old);
  }
}

static void
pol_on_release(int i)
{
  (void)i;
}

static int
pol_victim(uint blockno)
{
  int h = G_GET(hand);
  int rgt = G_GET(regret);
  int last_idx = G_GET(last_evicted_idx);
  int n, i, r;

  (void)blockno;

  // LOOP PROTECTION (MRU-like):
  // If regret is high, we are likely thrashing on a cyclic loop.
  // In a cyclic loop of size N+1, the best strategy is to keep N-1 blocks
  // and constantly evict the most recently loaded block.
  if(rgt > 32 && last_idx >= 0 && last_idx < NBUF) {
    if(pol_cand_ok(last_idx)) {
      // Evict the same slot we just used (effectively cycling only 1 slot).
      // Decay regret slowly to eventually re-test GCLOCK.
      G_SET(regret, rgt - 1);
      return last_idx;
    }
  }

  // PRIMARY POLICY: GCLOCK (Generalized Second Chance)
  // Provides robust frequency/recency balance.
  for(n = 0; n < 4 * NBUF; n++){
    i = h;
    h = (h + 1) % NBUF;
    if(!pol_cand_ok(i))
      continue;
    
    r = P_GET(i, ref);
    if(r > 0){
      P_SET(i, ref, r - 1);
      continue;
    }
    
    G_SET(hand, h);
    G_SET(last_evicted_idx, i);
    return i;
  }

  // Emergency fallback.
  for(i = 0; i < NBUF; i++) {
    if(pol_cand_ok(i)) {
      G_SET(last_evicted_idx, i);
      return i;
    }
  }
  return 0;
}
// EVOLVE-BLOCK-END
