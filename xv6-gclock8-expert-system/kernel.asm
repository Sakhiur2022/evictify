
kernel:     file format elf32-i386


Disassembly of section .text:

80100000 <multiboot_header>:
80100000:	02 b0 ad 1b 00 00    	add    0x1bad(%eax),%dh
80100006:	00 00                	add    %al,(%eax)
80100008:	fe 4f 52             	decb   0x52(%edi)
8010000b:	e4                   	.byte 0xe4

8010000c <entry>:

# Entering xv6 on boot processor, with paging off.
.globl entry
entry:
  # Turn on page size extension for 4Mbyte pages
  movl    %cr4, %eax
8010000c:	0f 20 e0             	mov    %cr4,%eax
  orl     $(CR4_PSE), %eax
8010000f:	83 c8 10             	or     $0x10,%eax
  movl    %eax, %cr4
80100012:	0f 22 e0             	mov    %eax,%cr4
  # Set page directory
  movl    $(V2P_WO(entrypgdir)), %eax
80100015:	b8 00 c0 10 00       	mov    $0x10c000,%eax
  movl    %eax, %cr3
8010001a:	0f 22 d8             	mov    %eax,%cr3
  # Turn on paging.
  movl    %cr0, %eax
8010001d:	0f 20 c0             	mov    %cr0,%eax
  orl     $(CR0_PG|CR0_WP), %eax
80100020:	0d 00 00 01 80       	or     $0x80010000,%eax
  movl    %eax, %cr0
80100025:	0f 22 c0             	mov    %eax,%cr0

  # Set up the stack pointer.
  movl $(stack + KSTACKSIZE), %esp
80100028:	bc b0 85 11 80       	mov    $0x801185b0,%esp

  # Jump to main(), and switch to executing at
  # high addresses. The indirect call is needed because
  # the assembler produces a PC-relative instruction
  # for a direct jump.
  mov $main, %eax
8010002d:	b8 90 4f 10 80       	mov    $0x80104f90,%eax
  jmp *%eax
80100032:	ff e0                	jmp    *%eax
80100034:	66 90                	xchg   %ax,%ax
80100036:	66 90                	xchg   %ax,%ax
80100038:	66 90                	xchg   %ax,%ax
8010003a:	66 90                	xchg   %ax,%ax
8010003c:	66 90                	xchg   %ax,%ax
8010003e:	66 90                	xchg   %ax,%ax

80100040 <bcache_check>:
  return p >= bcache.buf && p < bcache.buf + NBUF;
}

static void
bcache_check(void)
{
80100040:	55                   	push   %ebp
80100041:	89 e5                	mov    %esp,%ebp
80100043:	53                   	push   %ebx
80100044:	83 ec 10             	sub    $0x10,%esp
  struct buf *b, *c2;
  int n, hashed = 0, valid_ids = 0;

  acquire(&bcache.lock);
80100047:	68 20 d5 10 80       	push   $0x8010d520
8010004c:	e8 6f 65 00 00       	call   801065c0 <acquire>

#ifdef BCACHE_POL_CLOCK
  BCHK(bcache.hand >= 0 && bcache.hand < NBUF, "Clock hand out of range");
80100051:	83 c4 10             	add    $0x10,%esp
80100054:	83 3d 1c 1c 11 80 1d 	cmpl   $0x1d,0x80111c1c
8010005b:	0f 87 3d 01 00 00    	ja     8010019e <bcache_check+0x15e>
#endif

  // doubly-linked list integrity (valid for both policies)
  n = 0;
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
80100061:	a1 74 1c 11 80       	mov    0x80111c74,%eax
80100066:	3d 20 1c 11 80       	cmp    $0x80111c20,%eax
8010006b:	0f 84 84 01 00 00    	je     801001f5 <bcache_check+0x1b5>
  n = 0;
80100071:	31 d2                	xor    %edx,%edx
  return p >= bcache.buf && p < bcache.buf + NBUF;
80100073:	3d 1c 1c 11 80       	cmp    $0x80111c1c,%eax
80100078:	73 07                	jae    80100081 <bcache_check+0x41>
8010007a:	3d 54 d5 10 80       	cmp    $0x8010d554,%eax
8010007f:	73 1f                	jae    801000a0 <bcache_check+0x60>
    BCHK(inbuf(b), "list node outside buf[]");
80100081:	83 ec 08             	sub    $0x8,%esp
80100084:	68 be 92 10 80       	push   $0x801092be
80100089:	68 98 92 10 80       	push   $0x80109298
8010008e:	e8 fd 23 00 00       	call   80102490 <cprintf>
80100093:	c7 04 24 b1 92 10 80 	movl   $0x801092b1,(%esp)
8010009a:	e8 c1 20 00 00       	call   80102160 <panic>
8010009f:	90                   	nop
    BCHK(b->prev->next == b, "list prev/next mismatch");
801000a0:	8b 48 50             	mov    0x50(%eax),%ecx
801000a3:	39 41 54             	cmp    %eax,0x54(%ecx)
801000a6:	0f 85 66 01 00 00    	jne    80100212 <bcache_check+0x1d2>
    n++;
801000ac:	83 c2 01             	add    $0x1,%edx
    BCHK(n <= NBUF, "list cycle or too long");
801000af:	83 fa 1f             	cmp    $0x1f,%edx
801000b2:	0f 84 c8 00 00 00    	je     80100180 <bcache_check+0x140>
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
801000b8:	8b 40 54             	mov    0x54(%eax),%eax
801000bb:	3d 20 1c 11 80       	cmp    $0x80111c20,%eax
801000c0:	75 b1                	jne    80100073 <bcache_check+0x33>
  }
  BCHK(n == NBUF, "list does not contain every buffer exactly once");
801000c2:	83 fa 1e             	cmp    $0x1e,%edx
801000c5:	0f 85 2a 01 00 00    	jne    801001f5 <bcache_check+0x1b5>
  BCHK(bcache.head.prev->next == &bcache.head, "list tail not linked to head");
801000cb:	a1 70 1c 11 80       	mov    0x80111c70,%eax
801000d0:	81 78 54 20 1c 11 80 	cmpl   $0x80111c20,0x54(%eax)
801000d7:	0f 85 fb 00 00 00    	jne    801001d8 <bcache_check+0x198>

  for(b = bcache.buf; b < bcache.buf + NBUF; b++){
801000dd:	b9 54 d5 10 80       	mov    $0x8010d554,%ecx
801000e2:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
801000e8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801000ef:	00 
    BCHK(b->refcnt <= NPROC, "refcnt out of range");
801000f0:	83 79 4c 40          	cmpl   $0x40,0x4c(%ecx)
801000f4:	0f 87 c1 00 00 00    	ja     801001bb <bcache_check+0x17b>
#if defined(BCACHE_LRU) || defined(BCACHE_POL_EVOLVED)
    BCHK((b->flags & B_REF) == 0, "B_REF set under LRU/evolved");
#endif
    if(b->dev != INVALID_DEV){
801000fa:	8b 51 04             	mov    0x4(%ecx),%edx
      valid_ids++;
      for(c2 = b + 1; c2 < bcache.buf + NBUF; c2++)
801000fd:	81 c1 5c 02 00 00    	add    $0x25c,%ecx
    if(b->dev != INVALID_DEV){
80100103:	83 fa ff             	cmp    $0xffffffff,%edx
80100106:	75 20                	jne    80100128 <bcache_check+0xe8>
  for(b = bcache.buf; b < bcache.buf + NBUF; b++){
80100108:	81 f9 1c 1c 11 80    	cmp    $0x80111c1c,%ecx
8010010e:	75 e0                	jne    801000f0 <bcache_check+0xb0>
  }
#else
  (void)hashed;
  (void)valid_ids;
#endif
  release(&bcache.lock);
80100110:	83 ec 0c             	sub    $0xc,%esp
80100113:	68 20 d5 10 80       	push   $0x8010d520
80100118:	e8 43 64 00 00       	call   80106560 <release>
}
8010011d:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80100120:	83 c4 10             	add    $0x10,%esp
80100123:	c9                   	leave
80100124:	c3                   	ret
80100125:	8d 76 00             	lea    0x0(%esi),%esi
      for(c2 = b + 1; c2 < bcache.buf + NBUF; c2++)
80100128:	81 f9 1c 1c 11 80    	cmp    $0x80111c1c,%ecx
8010012e:	73 e0                	jae    80100110 <bcache_check+0xd0>
80100130:	89 c8                	mov    %ecx,%eax
80100132:	eb 18                	jmp    8010014c <bcache_check+0x10c>
80100134:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
80100138:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010013f:	00 
80100140:	05 5c 02 00 00       	add    $0x25c,%eax
80100145:	3d 1c 1c 11 80       	cmp    $0x80111c1c,%eax
8010014a:	73 a4                	jae    801000f0 <bcache_check+0xb0>
        BCHK(!(c2->dev == b->dev && c2->blockno == b->blockno),
8010014c:	3b 50 04             	cmp    0x4(%eax),%edx
8010014f:	75 ef                	jne    80100140 <bcache_check+0x100>
80100151:	8b 99 ac fd ff ff    	mov    -0x254(%ecx),%ebx
80100157:	39 58 08             	cmp    %ebx,0x8(%eax)
8010015a:	75 e4                	jne    80100140 <bcache_check+0x100>
8010015c:	50                   	push   %eax
8010015d:	50                   	push   %eax
8010015e:	68 50 9d 10 80       	push   $0x80109d50
80100163:	68 98 92 10 80       	push   $0x80109298
80100168:	e8 23 23 00 00       	call   80102490 <cprintf>
8010016d:	c7 04 24 b1 92 10 80 	movl   $0x801092b1,(%esp)
80100174:	e8 e7 1f 00 00       	call   80102160 <panic>
80100179:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
    BCHK(n <= NBUF, "list cycle or too long");
80100180:	83 ec 08             	sub    $0x8,%esp
80100183:	68 ee 92 10 80       	push   $0x801092ee
80100188:	68 98 92 10 80       	push   $0x80109298
8010018d:	e8 fe 22 00 00       	call   80102490 <cprintf>
80100192:	c7 04 24 b1 92 10 80 	movl   $0x801092b1,(%esp)
80100199:	e8 c2 1f 00 00       	call   80102160 <panic>
  BCHK(bcache.hand >= 0 && bcache.hand < NBUF, "Clock hand out of range");
8010019e:	50                   	push   %eax
8010019f:	50                   	push   %eax
801001a0:	68 80 92 10 80       	push   $0x80109280
801001a5:	68 98 92 10 80       	push   $0x80109298
801001aa:	e8 e1 22 00 00       	call   80102490 <cprintf>
801001af:	c7 04 24 b1 92 10 80 	movl   $0x801092b1,(%esp)
801001b6:	e8 a5 1f 00 00       	call   80102160 <panic>
    BCHK(b->refcnt <= NPROC, "refcnt out of range");
801001bb:	52                   	push   %edx
801001bc:	52                   	push   %edx
801001bd:	68 22 93 10 80       	push   $0x80109322
801001c2:	68 98 92 10 80       	push   $0x80109298
801001c7:	e8 c4 22 00 00       	call   80102490 <cprintf>
801001cc:	c7 04 24 b1 92 10 80 	movl   $0x801092b1,(%esp)
801001d3:	e8 88 1f 00 00       	call   80102160 <panic>
  BCHK(bcache.head.prev->next == &bcache.head, "list tail not linked to head");
801001d8:	51                   	push   %ecx
801001d9:	51                   	push   %ecx
801001da:	68 05 93 10 80       	push   $0x80109305
801001df:	68 98 92 10 80       	push   $0x80109298
801001e4:	e8 a7 22 00 00       	call   80102490 <cprintf>
801001e9:	c7 04 24 b1 92 10 80 	movl   $0x801092b1,(%esp)
801001f0:	e8 6b 1f 00 00       	call   80102160 <panic>
  BCHK(n == NBUF, "list does not contain every buffer exactly once");
801001f5:	53                   	push   %ebx
801001f6:	53                   	push   %ebx
801001f7:	68 20 9d 10 80       	push   $0x80109d20
801001fc:	68 98 92 10 80       	push   $0x80109298
80100201:	e8 8a 22 00 00       	call   80102490 <cprintf>
80100206:	c7 04 24 b1 92 10 80 	movl   $0x801092b1,(%esp)
8010020d:	e8 4e 1f 00 00       	call   80102160 <panic>
    BCHK(b->prev->next == b, "list prev/next mismatch");
80100212:	50                   	push   %eax
80100213:	50                   	push   %eax
80100214:	68 d6 92 10 80       	push   $0x801092d6
80100219:	68 98 92 10 80       	push   $0x80109298
8010021e:	e8 6d 22 00 00       	call   80102490 <cprintf>
80100223:	c7 04 24 b1 92 10 80 	movl   $0x801092b1,(%esp)
8010022a:	e8 31 1f 00 00       	call   80102160 <panic>
8010022f:	90                   	nop

80100230 <bread_ex>:
{
80100230:	55                   	push   %ebp
80100231:	89 e5                	mov    %esp,%ebp
80100233:	57                   	push   %edi
80100234:	89 d7                	mov    %edx,%edi
80100236:	56                   	push   %esi
80100237:	89 c6                	mov    %eax,%esi
80100239:	53                   	push   %ebx
8010023a:	83 ec 38             	sub    $0x38,%esp
8010023d:	89 4d e4             	mov    %ecx,-0x1c(%ebp)
  acquire(&bcache.lock);
80100240:	68 20 d5 10 80       	push   $0x8010d520
80100245:	e8 76 63 00 00       	call   801065c0 <acquire>
  c = count && bench_running;
8010024a:	8b 45 e4             	mov    -0x1c(%ebp),%eax
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
8010024d:	8b 1d 74 1c 11 80    	mov    0x80111c74,%ebx
  c = count && bench_running;
80100253:	83 c4 10             	add    $0x10,%esp
80100256:	85 c0                	test   %eax,%eax
80100258:	74 0e                	je     80100268 <bread_ex+0x38>
8010025a:	8b 15 bc 1e 11 80    	mov    0x80111ebc,%edx
80100260:	85 d2                	test   %edx,%edx
80100262:	0f 85 e8 00 00 00    	jne    80100350 <bread_ex+0x120>
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
80100268:	81 fb 20 1c 11 80    	cmp    $0x80111c20,%ebx
8010026e:	0f 84 7c 03 00 00    	je     801005f0 <bread_ex+0x3c0>
  c = count && bench_running;
80100274:	31 d2                	xor    %edx,%edx
  uint steps = 0;
80100276:	31 c0                	xor    %eax,%eax
80100278:	eb 15                	jmp    8010028f <bread_ex+0x5f>
8010027a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
80100280:	8b 5b 54             	mov    0x54(%ebx),%ebx
80100283:	81 fb 20 1c 11 80    	cmp    $0x80111c20,%ebx
80100289:	0f 84 59 03 00 00    	je     801005e8 <bread_ex+0x3b8>
    steps++;
8010028f:	83 c0 01             	add    $0x1,%eax
    if(b->dev == dev && b->blockno == blockno)
80100292:	3b 73 04             	cmp    0x4(%ebx),%esi
80100295:	75 e9                	jne    80100280 <bread_ex+0x50>
80100297:	3b 7b 08             	cmp    0x8(%ebx),%edi
8010029a:	75 e4                	jne    80100280 <bread_ex+0x50>
  if(b == &bcache.head)
8010029c:	81 fb 20 1c 11 80    	cmp    $0x80111c20,%ebx
801002a2:	0f 84 40 03 00 00    	je     801005e8 <bread_ex+0x3b8>
  if(c){
801002a8:	85 d2                	test   %edx,%edx
801002aa:	0f 84 98 00 00 00    	je     80100348 <bread_ex+0x118>
    bench_stats.lookup_insp += steps;
801002b0:	01 05 20 1f 11 80    	add    %eax,0x80111f20
    b->flags |= B_REF;              // Clock: mark as recently used
801002b6:	83 0b 08             	orl    $0x8,(%ebx)
      bench_stats.ref_sets_hit++;
801002b9:	83 05 50 1f 11 80 01 	addl   $0x1,0x80111f50
      bench_stats.hits++;
801002c0:	83 05 04 1f 11 80 01 	addl   $0x1,0x80111f04
    bench_last.lookup = steps;
801002c7:	a3 c4 1e 11 80       	mov    %eax,0x80111ec4
      bench_last.hit = 1;
801002cc:	c7 05 c0 1e 11 80 01 	movl   $0x1,0x80111ec0
801002d3:	00 00 00 
    release(&bcache.lock);
801002d6:	83 ec 0c             	sub    $0xc,%esp
    b->refcnt++;
801002d9:	83 43 4c 01          	addl   $0x1,0x4c(%ebx)
    release(&bcache.lock);
801002dd:	68 20 d5 10 80       	push   $0x8010d520
801002e2:	e8 79 62 00 00       	call   80106560 <release>
    acquiresleep(&b->lock);
801002e7:	8d 43 0c             	lea    0xc(%ebx),%eax
801002ea:	89 04 24             	mov    %eax,(%esp)
801002ed:	e8 be 5f 00 00       	call   801062b0 <acquiresleep>
  valid = (b->flags & B_VALID) != 0;
801002f2:	8b 03                	mov    (%ebx),%eax
  if(count && bench_running){
801002f4:	8b 4d e4             	mov    -0x1c(%ebp),%ecx
    return b;
801002f7:	83 c4 10             	add    $0x10,%esp
  valid = (b->flags & B_VALID) != 0;
801002fa:	83 e0 02             	and    $0x2,%eax
  if(count && bench_running){
801002fd:	85 c9                	test   %ecx,%ecx
801002ff:	0f 84 6d 02 00 00    	je     80100572 <bread_ex+0x342>
80100305:	8b 15 bc 1e 11 80    	mov    0x80111ebc,%edx
8010030b:	85 d2                	test   %edx,%edx
8010030d:	0f 84 5f 02 00 00    	je     80100572 <bread_ex+0x342>
  valid = (b->flags & B_VALID) != 0;
80100313:	89 c2                	mov    %eax,%edx
80100315:	d1 ea                	shr    $1,%edx
    BCHK(valid == bench_last.hit, "hit/miss accounting mismatch");
80100317:	39 15 c0 1e 11 80    	cmp    %edx,0x80111ec0
8010031d:	0f 85 ee 02 00 00    	jne    80100611 <bread_ex+0x3e1>
    if(!valid)
80100323:	85 c0                	test   %eax,%eax
80100325:	75 13                	jne    8010033a <bread_ex+0x10a>
      bench_stats.disk_reads++;
80100327:	83 05 0c 1f 11 80 01 	addl   $0x1,0x80111f0c
    iderw(b);
8010032e:	83 ec 0c             	sub    $0xc,%esp
80100331:	53                   	push   %ebx
80100332:	e8 49 3e 00 00       	call   80104180 <iderw>
80100337:	83 c4 10             	add    $0x10,%esp
}
8010033a:	8d 65 f4             	lea    -0xc(%ebp),%esp
8010033d:	89 d8                	mov    %ebx,%eax
8010033f:	5b                   	pop    %ebx
80100340:	5e                   	pop    %esi
80100341:	5f                   	pop    %edi
80100342:	5d                   	pop    %ebp
80100343:	c3                   	ret
80100344:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
    b->flags |= B_REF;              // Clock: mark as recently used
80100348:	83 0b 08             	orl    $0x8,(%ebx)
    if(c)
8010034b:	eb 89                	jmp    801002d6 <bread_ex+0xa6>
8010034d:	8d 76 00             	lea    0x0(%esi),%esi
  c = count && bench_running;
80100350:	89 c2                	mov    %eax,%edx
  uint steps = 0;
80100352:	31 c0                	xor    %eax,%eax
    bench_stats.requests++;
80100354:	83 05 00 1f 11 80 01 	addl   $0x1,0x80111f00
    bench_last.hit = 0;
8010035b:	c7 05 c0 1e 11 80 00 	movl   $0x0,0x80111ec0
80100362:	00 00 00 
    bench_last.lookup = 0;
80100365:	c7 05 c4 1e 11 80 00 	movl   $0x0,0x80111ec4
8010036c:	00 00 00 
    bench_last.victim = -1;
8010036f:	c7 05 c8 1e 11 80 ff 	movl   $0xffffffff,0x80111ec8
80100376:	ff ff ff 
    bench_last.old_blk = -1;
80100379:	c7 05 cc 1e 11 80 ff 	movl   $0xffffffff,0x80111ecc
80100380:	ff ff ff 
    bench_last.hot_evict = 0;
80100383:	c7 05 d0 1e 11 80 00 	movl   $0x0,0x80111ed0
8010038a:	00 00 00 
    bench_last.insp = 0;
8010038d:	c7 05 d4 1e 11 80 00 	movl   $0x0,0x80111ed4
80100394:	00 00 00 
    bench_last.hand0 = -1;
80100397:	c7 05 d8 1e 11 80 ff 	movl   $0xffffffff,0x80111ed8
8010039e:	ff ff ff 
    bench_last.hand1 = -1;
801003a1:	c7 05 dc 1e 11 80 ff 	movl   $0xffffffff,0x80111edc
801003a8:	ff ff ff 
    bench_last.chances = 0;
801003ab:	c7 05 e0 1e 11 80 00 	movl   $0x0,0x80111ee0
801003b2:	00 00 00 
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
801003b5:	81 fb 20 1c 11 80    	cmp    $0x80111c20,%ebx
801003bb:	0f 85 b5 fe ff ff    	jne    80100276 <bread_ex+0x46>
    bench_stats.lookup_insp += steps;
801003c1:	01 05 20 1f 11 80    	add    %eax,0x80111f20
    bench_stats.misses++;
801003c7:	83 05 08 1f 11 80 01 	addl   $0x1,0x80111f08
    bench_last.lookup = steps;
801003ce:	a3 c4 1e 11 80       	mov    %eax,0x80111ec4
    bench_stats.misses++;
801003d3:	c7 45 dc 01 00 00 00 	movl   $0x1,-0x24(%ebp)
    int h = bcache.hand, h0 = h, n;
801003da:	a1 1c 1c 11 80       	mov    0x80111c1c,%eax
    uint chances = 0;
801003df:	c7 45 e0 00 00 00 00 	movl   $0x0,-0x20(%ebp)
  uint insp = 0;
801003e6:	31 db                	xor    %ebx,%ebx
      h = (h + 1) % NBUF;
801003e8:	89 75 d8             	mov    %esi,-0x28(%ebp)
    int h = bcache.hand, h0 = h, n;
801003eb:	89 45 cc             	mov    %eax,-0x34(%ebp)
      h = (h + 1) % NBUF;
801003ee:	89 7d d4             	mov    %edi,-0x2c(%ebp)
801003f1:	8d 48 01             	lea    0x1(%eax),%ecx
801003f4:	89 c6                	mov    %eax,%esi
801003f6:	b8 89 88 88 88       	mov    $0x88888889,%eax
      insp++;
801003fb:	83 c3 01             	add    $0x1,%ebx
      h = (h + 1) % NBUF;
801003fe:	f7 e9                	imul   %ecx
80100400:	89 cf                	mov    %ecx,%edi
80100402:	c1 ff 1f             	sar    $0x1f,%edi
80100405:	8d 04 0a             	lea    (%edx,%ecx,1),%eax
80100408:	c1 f8 04             	sar    $0x4,%eax
8010040b:	29 f8                	sub    %edi,%eax
8010040d:	6b d0 1e             	imul   $0x1e,%eax,%edx
80100410:	89 c8                	mov    %ecx,%eax
80100412:	29 d0                	sub    %edx,%eax
      if(b->refcnt != 0 || (b->flags & B_DIRTY) != 0)
80100414:	69 d6 5c 02 00 00    	imul   $0x25c,%esi,%edx
8010041a:	8b ba a0 d5 10 80    	mov    -0x7fef2a60(%edx),%edi
80100420:	8d 8a 20 d5 10 80    	lea    -0x7fef2ae0(%edx),%ecx
80100426:	85 ff                	test   %edi,%edi
80100428:	0f 85 72 01 00 00    	jne    801005a0 <bread_ex+0x370>
8010042e:	8b 79 34             	mov    0x34(%ecx),%edi
80100431:	f7 c7 04 00 00 00    	test   $0x4,%edi
80100437:	0f 85 63 01 00 00    	jne    801005a0 <bread_ex+0x370>
      if(c)
8010043d:	83 7d dc 00          	cmpl   $0x0,-0x24(%ebp)
80100441:	0f 84 79 01 00 00    	je     801005c0 <bread_ex+0x390>
        bench_stats.ref_checks++;
80100447:	83 05 44 1f 11 80 01 	addl   $0x1,0x80111f44
      if(b->flags & B_REF){
8010044e:	f7 c7 08 00 00 00    	test   $0x8,%edi
80100454:	0f 85 2a 01 00 00    	jne    80100584 <bread_ex+0x354>
      bcache.hand = h;                // hand moves past the victim
8010045a:	a3 1c 1c 11 80       	mov    %eax,0x80111c1c
      b = &bcache.buf[h];
8010045f:	8b 7d d4             	mov    -0x2c(%ebp),%edi
        bench_last.hand1 = h;
80100462:	a3 dc 1e 11 80       	mov    %eax,0x80111edc
    bench_last.victim = b - bcache.buf;
80100467:	89 d0                	mov    %edx,%eax
80100469:	c1 f8 02             	sar    $0x2,%eax
      b = &bcache.buf[h];
8010046c:	89 5d dc             	mov    %ebx,-0x24(%ebp)
8010046f:	8d 9a 54 d5 10 80    	lea    -0x7fef2aac(%edx),%ebx
    bench_last.victim = b - bcache.buf;
80100475:	69 c0 27 7f 93 bf    	imul   $0xbf937f27,%eax,%eax
      b = &bcache.buf[h];
8010047b:	89 4d c8             	mov    %ecx,-0x38(%ebp)
        bench_stats.victim_insp += insp;
8010047e:	8b 4d dc             	mov    -0x24(%ebp),%ecx
80100481:	01 0d 28 1f 11 80    	add    %ecx,0x80111f28
        bench_stats.hand_adv += insp;
80100487:	01 0d 3c 1f 11 80    	add    %ecx,0x80111f3c
        bench_stats.second_chances += chances;
8010048d:	8b 4d e0             	mov    -0x20(%ebp),%ecx
80100490:	01 0d 4c 1f 11 80    	add    %ecx,0x80111f4c
        bench_last.insp = insp;
80100496:	8b 4d dc             	mov    -0x24(%ebp),%ecx
    bench_last.victim = b - bcache.buf;
80100499:	a3 c8 1e 11 80       	mov    %eax,0x80111ec8
    if(b->dev != INVALID_DEV)
8010049e:	8b 45 c8             	mov    -0x38(%ebp),%eax
        bench_last.insp = insp;
801004a1:	89 0d d4 1e 11 80    	mov    %ecx,0x80111ed4
        bench_last.hand0 = h0;
801004a7:	8b 4d cc             	mov    -0x34(%ebp),%ecx
    if(b->dev != INVALID_DEV)
801004aa:	8b 40 38             	mov    0x38(%eax),%eax
      b = &bcache.buf[h];
801004ad:	89 75 d0             	mov    %esi,-0x30(%ebp)
        bench_last.hand0 = h0;
801004b0:	89 0d d8 1e 11 80    	mov    %ecx,0x80111ed8
        bench_last.chances = chances;
801004b6:	8b 4d e0             	mov    -0x20(%ebp),%ecx
        bench_stats.victim_searches++;
801004b9:	83 05 24 1f 11 80 01 	addl   $0x1,0x80111f24
      b = &bcache.buf[h];
801004c0:	8b 75 d8             	mov    -0x28(%ebp),%esi
        bench_stats.hand_writes++;
801004c3:	83 05 40 1f 11 80 01 	addl   $0x1,0x80111f40
        bench_last.chances = chances;
801004ca:	89 0d e0 1e 11 80    	mov    %ecx,0x80111ee0
    if(b->dev != INVALID_DEV)
801004d0:	83 f8 ff             	cmp    $0xffffffff,%eax
801004d3:	74 3b                	je     80100510 <bread_ex+0x2e0>
      bench_last.old_blk = (int)b->blockno;
801004d5:	8b 4d c8             	mov    -0x38(%ebp),%ecx
801004d8:	8b 49 3c             	mov    0x3c(%ecx),%ecx
801004db:	89 0d cc 1e 11 80    	mov    %ecx,0x80111ecc
    if(b->dev == ROOTDEV && b->blockno >= BENCH_HOT_START &&
801004e1:	83 f8 01             	cmp    $0x1,%eax
801004e4:	75 2a                	jne    80100510 <bread_ex+0x2e0>
801004e6:	81 f9 f3 01 00 00    	cmp    $0x1f3,%ecx
801004ec:	76 22                	jbe    80100510 <bread_ex+0x2e0>
       b->blockno < BENCH_HOT_START + bench_hot_count){
801004ee:	a1 b4 1e 11 80       	mov    0x80111eb4,%eax
801004f3:	05 f4 01 00 00       	add    $0x1f4,%eax
    if(b->dev == ROOTDEV && b->blockno >= BENCH_HOT_START &&
801004f8:	39 c1                	cmp    %eax,%ecx
801004fa:	73 14                	jae    80100510 <bread_ex+0x2e0>
      bench_stats.hot_evictions++;
801004fc:	83 05 2c 1f 11 80 01 	addl   $0x1,0x80111f2c
      bench_last.hot_evict = 1;
80100503:	c7 05 d0 1e 11 80 01 	movl   $0x1,0x80111ed0
8010050a:	00 00 00 
8010050d:	8d 76 00             	lea    0x0(%esi),%esi
      bench_stats.ref_sets_load++;
80100510:	83 05 54 1f 11 80 01 	addl   $0x1,0x80111f54
  b->dev = dev;
80100517:	69 45 d0 5c 02 00 00 	imul   $0x25c,-0x30(%ebp),%eax
  release(&bcache.lock);
8010051e:	83 ec 0c             	sub    $0xc,%esp
80100521:	89 55 e0             	mov    %edx,-0x20(%ebp)
  b->dev = dev;
80100524:	89 b0 58 d5 10 80    	mov    %esi,-0x7fef2aa8(%eax)
  b->blockno = blockno;
8010052a:	89 b8 5c d5 10 80    	mov    %edi,-0x7fef2aa4(%eax)
  b->flags = flags;
80100530:	c7 80 54 d5 10 80 08 	movl   $0x8,-0x7fef2aac(%eax)
80100537:	00 00 00 
  b->refcnt = 1;
8010053a:	c7 80 a0 d5 10 80 01 	movl   $0x1,-0x7fef2a60(%eax)
80100541:	00 00 00 
  release(&bcache.lock);
80100544:	68 20 d5 10 80       	push   $0x8010d520
80100549:	e8 12 60 00 00       	call   80106560 <release>
  acquiresleep(&b->lock);
8010054e:	8b 55 e0             	mov    -0x20(%ebp),%edx
80100551:	81 c2 60 d5 10 80    	add    $0x8010d560,%edx
80100557:	89 14 24             	mov    %edx,(%esp)
8010055a:	e8 51 5d 00 00       	call   801062b0 <acquiresleep>
  valid = (b->flags & B_VALID) != 0;
8010055f:	8b 03                	mov    (%ebx),%eax
  if(count && bench_running){
80100561:	8b 4d e4             	mov    -0x1c(%ebp),%ecx
  return b;
80100564:	83 c4 10             	add    $0x10,%esp
  valid = (b->flags & B_VALID) != 0;
80100567:	83 e0 02             	and    $0x2,%eax
  if(count && bench_running){
8010056a:	85 c9                	test   %ecx,%ecx
8010056c:	0f 85 93 fd ff ff    	jne    80100305 <bread_ex+0xd5>
  if(!valid)
80100572:	85 c0                	test   %eax,%eax
80100574:	0f 84 b4 fd ff ff    	je     8010032e <bread_ex+0xfe>
}
8010057a:	8d 65 f4             	lea    -0xc(%ebp),%esp
8010057d:	89 d8                	mov    %ebx,%eax
8010057f:	5b                   	pop    %ebx
80100580:	5e                   	pop    %esi
80100581:	5f                   	pop    %edi
80100582:	5d                   	pop    %ebp
80100583:	c3                   	ret
        b->flags &= ~B_REF;           // second chance
80100584:	83 e7 f7             	and    $0xfffffff7,%edi
        chances++;
80100587:	83 45 e0 01          	addl   $0x1,-0x20(%ebp)
          bench_stats.ref_clears++;
8010058b:	83 05 48 1f 11 80 01 	addl   $0x1,0x80111f48
        b->flags &= ~B_REF;           // second chance
80100592:	89 79 34             	mov    %edi,0x34(%ecx)
          bench_stats.ref_clears++;
80100595:	8d 76 00             	lea    0x0(%esi),%esi
80100598:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010059f:	00 
    for(n = 0; n < 2*NBUF; n++){
801005a0:	83 fb 3c             	cmp    $0x3c,%ebx
801005a3:	0f 85 48 fe ff ff    	jne    801003f1 <bread_ex+0x1c1>
  panic("bget: no buffers");
801005a9:	83 ec 0c             	sub    $0xc,%esp
801005ac:	68 36 93 10 80       	push   $0x80109336
801005b1:	e8 aa 1b 00 00       	call   80102160 <panic>
801005b6:	66 90                	xchg   %ax,%ax
801005b8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801005bf:	00 
      if(b->flags & B_REF){
801005c0:	f7 c7 08 00 00 00    	test   $0x8,%edi
801005c6:	75 34                	jne    801005fc <bread_ex+0x3cc>
      b = &bcache.buf[h];
801005c8:	89 75 d0             	mov    %esi,-0x30(%ebp)
801005cb:	8b 7d d4             	mov    -0x2c(%ebp),%edi
801005ce:	8d 9a 54 d5 10 80    	lea    -0x7fef2aac(%edx),%ebx
      bcache.hand = h;                // hand moves past the victim
801005d4:	a3 1c 1c 11 80       	mov    %eax,0x80111c1c
      b = &bcache.buf[h];
801005d9:	8b 75 d8             	mov    -0x28(%ebp),%esi
801005dc:	e9 36 ff ff ff       	jmp    80100517 <bread_ex+0x2e7>
801005e1:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  if(c){
801005e8:	85 d2                	test   %edx,%edx
801005ea:	0f 85 d1 fd ff ff    	jne    801003c1 <bread_ex+0x191>
  c = count && bench_running;
801005f0:	c7 45 dc 00 00 00 00 	movl   $0x0,-0x24(%ebp)
801005f7:	e9 de fd ff ff       	jmp    801003da <bread_ex+0x1aa>
        b->flags &= ~B_REF;           // second chance
801005fc:	83 e7 f7             	and    $0xfffffff7,%edi
        chances++;
801005ff:	83 45 e0 01          	addl   $0x1,-0x20(%ebp)
        b->flags &= ~B_REF;           // second chance
80100603:	89 79 34             	mov    %edi,0x34(%ecx)
    for(n = 0; n < 2*NBUF; n++){
80100606:	83 fb 3c             	cmp    $0x3c,%ebx
80100609:	0f 85 e2 fd ff ff    	jne    801003f1 <bread_ex+0x1c1>
8010060f:	eb 98                	jmp    801005a9 <bread_ex+0x379>
    BCHK(valid == bench_last.hit, "hit/miss accounting mismatch");
80100611:	50                   	push   %eax
80100612:	50                   	push   %eax
80100613:	68 47 93 10 80       	push   $0x80109347
80100618:	68 98 92 10 80       	push   $0x80109298
8010061d:	e8 6e 1e 00 00       	call   80102490 <cprintf>
80100622:	c7 04 24 b1 92 10 80 	movl   $0x801092b1,(%esp)
80100629:	e8 32 1b 00 00       	call   80102160 <panic>
8010062e:	66 90                	xchg   %ax,%ax

80100630 <bench_req>:
// ---------------------------------------------------------------------
static uint bench_scan_blocks, bench_hot_interval, bench_hot_passes, bench_rounds_g;

static void
bench_req(uint blk, int hot)
{
80100630:	55                   	push   %ebp
80100631:	89 e5                	mov    %esp,%ebp
80100633:	57                   	push   %edi
80100634:	56                   	push   %esi
80100635:	53                   	push   %ebx
80100636:	89 c3                	mov    %eax,%ebx
80100638:	83 ec 1c             	sub    $0x1c,%esp
  struct buf *b;

  bench_req_total++;
  bench_seq_hash = (bench_seq_hash ^ blk) * 16777619u;
8010063b:	33 05 a8 1e 11 80    	xor    0x80111ea8,%eax
  bench_req_total++;
80100641:	83 05 ac 1e 11 80 01 	addl   $0x1,0x80111eac
  bench_seq_hash = (bench_seq_hash ^ blk) * 16777619u;
80100648:	69 c0 93 01 00 01    	imul   $0x1000193,%eax,%eax
8010064e:	a3 a8 1e 11 80       	mov    %eax,0x80111ea8
  if(bench_dry)
80100653:	a1 b8 1e 11 80       	mov    0x80111eb8,%eax
80100658:	85 c0                	test   %eax,%eax
8010065a:	74 0c                	je     80100668 <bench_req+0x38>
      if(bench_last.hot_evict)
        cprintf(" HOT-EVICT");
    }
    cprintf("\n");
  }
}
8010065c:	8d 65 f4             	lea    -0xc(%ebp),%esp
8010065f:	5b                   	pop    %ebx
80100660:	5e                   	pop    %esi
80100661:	5f                   	pop    %edi
80100662:	5d                   	pop    %ebp
80100663:	c3                   	ret
80100664:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  b = bread_ex(ROOTDEV, blk, 1);
80100668:	b9 01 00 00 00       	mov    $0x1,%ecx
8010066d:	89 d6                	mov    %edx,%esi
8010066f:	b8 01 00 00 00       	mov    $0x1,%eax
80100674:	89 da                	mov    %ebx,%edx
80100676:	e8 b5 fb ff ff       	call   80100230 <bread_ex>
  if(!holdingsleep(&b->lock))
8010067b:	83 ec 0c             	sub    $0xc,%esp
8010067e:	8d 50 0c             	lea    0xc(%eax),%edx
  b = bread_ex(ROOTDEV, blk, 1);
80100681:	89 c7                	mov    %eax,%edi
  if(!holdingsleep(&b->lock))
80100683:	52                   	push   %edx
80100684:	89 55 e4             	mov    %edx,-0x1c(%ebp)
80100687:	e8 c4 5c 00 00       	call   80106350 <holdingsleep>
8010068c:	83 c4 10             	add    $0x10,%esp
8010068f:	8b 55 e4             	mov    -0x1c(%ebp),%edx
80100692:	85 c0                	test   %eax,%eax
80100694:	0f 84 2f 01 00 00    	je     801007c9 <bench_req+0x199>
  releasesleep(&b->lock);
8010069a:	83 ec 0c             	sub    $0xc,%esp
8010069d:	52                   	push   %edx
8010069e:	e8 6d 5c 00 00       	call   80106310 <releasesleep>
  acquire(&bcache.lock);
801006a3:	c7 04 24 20 d5 10 80 	movl   $0x8010d520,(%esp)
801006aa:	e8 11 5f 00 00       	call   801065c0 <acquire>
  b->refcnt--;
801006af:	83 6f 4c 01          	subl   $0x1,0x4c(%edi)
  release(&bcache.lock);
801006b3:	c7 04 24 20 d5 10 80 	movl   $0x8010d520,(%esp)
801006ba:	e8 a1 5e 00 00       	call   80106560 <release>
  if(hot){
801006bf:	83 c4 10             	add    $0x10,%esp
801006c2:	85 f6                	test   %esi,%esi
801006c4:	74 15                	je     801006db <bench_req+0xab>
    if(bench_last.hit)
801006c6:	8b 3d c0 1e 11 80    	mov    0x80111ec0,%edi
    bench_stats.hot_requests++;
801006cc:	83 05 10 1f 11 80 01 	addl   $0x1,0x80111f10
    if(bench_last.hit)
801006d3:	85 ff                	test   %edi,%edi
801006d5:	0f 85 85 00 00 00    	jne    80100760 <bench_req+0x130>
  bcache_check();
801006db:	e8 60 f9 ff ff       	call   80100040 <bcache_check>
  if(bench_trace_left > 0){
801006e0:	a1 b0 1e 11 80       	mov    0x80111eb0,%eax
801006e5:	85 c0                	test   %eax,%eax
801006e7:	0f 8e 6f ff ff ff    	jle    8010065c <bench_req+0x2c>
    cprintf("T%d blk=%d%s %s lk=%d", bench_req_total, blk, hot ? "(H)" : "",
801006ed:	8b 15 c0 1e 11 80    	mov    0x80111ec0,%edx
    bench_trace_left--;
801006f3:	83 e8 01             	sub    $0x1,%eax
    cprintf("T%d blk=%d%s %s lk=%d", bench_req_total, blk, hot ? "(H)" : "",
801006f6:	b9 6e 93 10 80       	mov    $0x8010936e,%ecx
    bench_trace_left--;
801006fb:	a3 b0 1e 11 80       	mov    %eax,0x80111eb0
    cprintf("T%d blk=%d%s %s lk=%d", bench_req_total, blk, hot ? "(H)" : "",
80100700:	b8 64 93 10 80       	mov    $0x80109364,%eax
80100705:	85 d2                	test   %edx,%edx
80100707:	ba 69 93 10 80       	mov    $0x80109369,%edx
8010070c:	0f 45 d0             	cmovne %eax,%edx
8010070f:	85 f6                	test   %esi,%esi
80100711:	b8 9e 95 10 80       	mov    $0x8010959e,%eax
80100716:	0f 45 c1             	cmovne %ecx,%eax
80100719:	83 ec 08             	sub    $0x8,%esp
8010071c:	ff 35 c4 1e 11 80    	push   0x80111ec4
80100722:	52                   	push   %edx
80100723:	50                   	push   %eax
80100724:	53                   	push   %ebx
80100725:	ff 35 ac 1e 11 80    	push   0x80111eac
8010072b:	68 79 93 10 80       	push   $0x80109379
80100730:	e8 5b 1d 00 00       	call   80102490 <cprintf>
    if(!bench_last.hit){
80100735:	8b 0d c0 1e 11 80    	mov    0x80111ec0,%ecx
8010073b:	83 c4 20             	add    $0x20,%esp
8010073e:	85 c9                	test   %ecx,%ecx
80100740:	74 2e                	je     80100770 <bench_req+0x140>
    cprintf("\n");
80100742:	83 ec 0c             	sub    $0xc,%esp
80100745:	68 9d 95 10 80       	push   $0x8010959d
8010074a:	e8 41 1d 00 00       	call   80102490 <cprintf>
8010074f:	83 c4 10             	add    $0x10,%esp
}
80100752:	8d 65 f4             	lea    -0xc(%ebp),%esp
80100755:	5b                   	pop    %ebx
80100756:	5e                   	pop    %esi
80100757:	5f                   	pop    %edi
80100758:	5d                   	pop    %ebp
80100759:	c3                   	ret
8010075a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
      bench_stats.hot_hits++;
80100760:	83 05 14 1f 11 80 01 	addl   $0x1,0x80111f14
80100767:	e9 6f ff ff ff       	jmp    801006db <bench_req+0xab>
8010076c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
      cprintf(" victim=buf%d old=%d insp=%d", bench_last.victim,
80100770:	ff 35 d4 1e 11 80    	push   0x80111ed4
80100776:	ff 35 cc 1e 11 80    	push   0x80111ecc
8010077c:	ff 35 c8 1e 11 80    	push   0x80111ec8
80100782:	68 8f 93 10 80       	push   $0x8010938f
80100787:	e8 04 1d 00 00       	call   80102490 <cprintf>
      cprintf(" hand=%d->%d chances=%d", bench_last.hand0, bench_last.hand1,
8010078c:	ff 35 e0 1e 11 80    	push   0x80111ee0
80100792:	ff 35 dc 1e 11 80    	push   0x80111edc
80100798:	ff 35 d8 1e 11 80    	push   0x80111ed8
8010079e:	68 ac 93 10 80       	push   $0x801093ac
801007a3:	e8 e8 1c 00 00       	call   80102490 <cprintf>
      if(bench_last.hot_evict)
801007a8:	a1 d0 1e 11 80       	mov    0x80111ed0,%eax
801007ad:	83 c4 20             	add    $0x20,%esp
801007b0:	85 c0                	test   %eax,%eax
801007b2:	74 8e                	je     80100742 <bench_req+0x112>
        cprintf(" HOT-EVICT");
801007b4:	83 ec 0c             	sub    $0xc,%esp
801007b7:	68 c4 93 10 80       	push   $0x801093c4
801007bc:	e8 cf 1c 00 00       	call   80102490 <cprintf>
801007c1:	83 c4 10             	add    $0x10,%esp
801007c4:	e9 79 ff ff ff       	jmp    80100742 <bench_req+0x112>
    panic("brelse");
801007c9:	83 ec 0c             	sub    $0xc,%esp
801007cc:	68 72 93 10 80       	push   $0x80109372
801007d1:	e8 8a 19 00 00       	call   80102160 <panic>
801007d6:	66 90                	xchg   %ax,%ax
801007d8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801007df:	00 

801007e0 <bench_hot_phase>:

static void
bench_hot_phase(uint passes)
{
801007e0:	55                   	push   %ebp
801007e1:	89 e5                	mov    %esp,%ebp
801007e3:	57                   	push   %edi
801007e4:	56                   	push   %esi
801007e5:	89 c6                	mov    %eax,%esi
801007e7:	53                   	push   %ebx
801007e8:	83 ec 0c             	sub    $0xc,%esp
  uint p, j, n = 0;

  // Retention probe: how many hot blocks survived since the last phase?
  // Skipped for the very first phase (cold cache by construction).
  if(!bench_dry && bench_hot_phases > 0){
801007eb:	8b 0d b8 1e 11 80    	mov    0x80111eb8,%ecx
801007f1:	a1 a0 1e 11 80       	mov    0x80111ea0,%eax
801007f6:	85 c9                	test   %ecx,%ecx
801007f8:	0f 85 a2 00 00 00    	jne    801008a0 <bench_hot_phase+0xc0>
801007fe:	85 c0                	test   %eax,%eax
80100800:	0f 84 9a 00 00 00    	je     801008a0 <bench_hot_phase+0xc0>
    for(j = 0; j < bench_hot_count; j++)
80100806:	a1 b4 1e 11 80       	mov    0x80111eb4,%eax
8010080b:	85 c0                	test   %eax,%eax
8010080d:	74 6f                	je     8010087e <bench_hot_phase+0x9e>
8010080f:	bf f4 01 00 00       	mov    $0x1f4,%edi
  uint p, j, n = 0;
80100814:	31 db                	xor    %ebx,%ebx
80100816:	66 90                	xchg   %ax,%ax
80100818:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010081f:	00 
  acquire(&bcache.lock);
80100820:	83 ec 0c             	sub    $0xc,%esp
80100823:	68 20 d5 10 80       	push   $0x8010d520
80100828:	e8 93 5d 00 00       	call   801065c0 <acquire>
8010082d:	83 c4 10             	add    $0x10,%esp
  for(b = bcache.buf; b < bcache.buf + NBUF; b++){
80100830:	b8 54 d5 10 80       	mov    $0x8010d554,%eax
80100835:	eb 15                	jmp    8010084c <bench_hot_phase+0x6c>
80100837:	90                   	nop
80100838:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010083f:	00 
80100840:	05 5c 02 00 00       	add    $0x25c,%eax
80100845:	3d 1c 1c 11 80       	cmp    $0x80111c1c,%eax
8010084a:	74 0e                	je     8010085a <bench_hot_phase+0x7a>
    if(b->dev == ROOTDEV && b->blockno == blk){
8010084c:	83 78 04 01          	cmpl   $0x1,0x4(%eax)
80100850:	75 ee                	jne    80100840 <bench_hot_phase+0x60>
80100852:	3b 78 08             	cmp    0x8(%eax),%edi
80100855:	75 e9                	jne    80100840 <bench_hot_phase+0x60>
      if(bench_peek(BENCH_HOT_START + j, 0, 0))
80100857:	83 c3 01             	add    $0x1,%ebx
  release(&bcache.lock);
8010085a:	83 ec 0c             	sub    $0xc,%esp
8010085d:	68 20 d5 10 80       	push   $0x8010d520
80100862:	e8 f9 5c 00 00       	call   80106560 <release>
    for(j = 0; j < bench_hot_count; j++)
80100867:	a1 b4 1e 11 80       	mov    0x80111eb4,%eax
8010086c:	8d 97 0d fe ff ff    	lea    -0x1f3(%edi),%edx
80100872:	83 c4 10             	add    $0x10,%esp
80100875:	39 c2                	cmp    %eax,%edx
80100877:	73 07                	jae    80100880 <bench_hot_phase+0xa0>
80100879:	83 c7 01             	add    $0x1,%edi
8010087c:	eb a2                	jmp    80100820 <bench_hot_phase+0x40>
  uint p, j, n = 0;
8010087e:	31 db                	xor    %ebx,%ebx
        n++;
    bench_stats.ws_probes += bench_hot_count;
    bench_stats.ws_resident += n;
    if(bench_trace_left > 0)
80100880:	8b 15 b0 1e 11 80    	mov    0x80111eb0,%edx
    bench_stats.ws_probes += bench_hot_count;
80100886:	01 05 18 1f 11 80    	add    %eax,0x80111f18
    bench_stats.ws_resident += n;
8010088c:	01 1d 1c 1f 11 80    	add    %ebx,0x80111f1c
    if(bench_trace_left > 0)
80100892:	85 d2                	test   %edx,%edx
80100894:	7f 54                	jg     801008ea <bench_hot_phase+0x10a>
      cprintf("-- hot phase: %d/%d hot blocks resident\n", n, bench_hot_count);
  }
  bench_hot_phases++;
80100896:	a1 a0 1e 11 80       	mov    0x80111ea0,%eax
8010089b:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
801008a0:	83 c0 01             	add    $0x1,%eax
  for(p = 0; p < passes; p++)
801008a3:	31 ff                	xor    %edi,%edi
  bench_hot_phases++;
801008a5:	a3 a0 1e 11 80       	mov    %eax,0x80111ea0
  for(p = 0; p < passes; p++)
801008aa:	85 f6                	test   %esi,%esi
801008ac:	74 34                	je     801008e2 <bench_hot_phase+0x102>
801008ae:	66 90                	xchg   %ax,%ax
    for(j = 0; j < bench_hot_count; j++)
801008b0:	a1 b4 1e 11 80       	mov    0x80111eb4,%eax
801008b5:	31 db                	xor    %ebx,%ebx
801008b7:	85 c0                	test   %eax,%eax
801008b9:	74 20                	je     801008db <bench_hot_phase+0xfb>
801008bb:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
      bench_req(BENCH_HOT_START + j, 1);
801008c0:	8d 83 f4 01 00 00    	lea    0x1f4(%ebx),%eax
801008c6:	ba 01 00 00 00       	mov    $0x1,%edx
    for(j = 0; j < bench_hot_count; j++)
801008cb:	83 c3 01             	add    $0x1,%ebx
      bench_req(BENCH_HOT_START + j, 1);
801008ce:	e8 5d fd ff ff       	call   80100630 <bench_req>
    for(j = 0; j < bench_hot_count; j++)
801008d3:	3b 1d b4 1e 11 80    	cmp    0x80111eb4,%ebx
801008d9:	72 e5                	jb     801008c0 <bench_hot_phase+0xe0>
  for(p = 0; p < passes; p++)
801008db:	83 c7 01             	add    $0x1,%edi
801008de:	39 fe                	cmp    %edi,%esi
801008e0:	75 ce                	jne    801008b0 <bench_hot_phase+0xd0>
}
801008e2:	8d 65 f4             	lea    -0xc(%ebp),%esp
801008e5:	5b                   	pop    %ebx
801008e6:	5e                   	pop    %esi
801008e7:	5f                   	pop    %edi
801008e8:	5d                   	pop    %ebp
801008e9:	c3                   	ret
      cprintf("-- hot phase: %d/%d hot blocks resident\n", n, bench_hot_count);
801008ea:	83 ec 04             	sub    $0x4,%esp
801008ed:	50                   	push   %eax
801008ee:	53                   	push   %ebx
801008ef:	68 70 9d 10 80       	push   $0x80109d70
801008f4:	e8 97 1b 00 00       	call   80102490 <cprintf>
  bench_hot_phases++;
801008f9:	a1 a0 1e 11 80       	mov    0x80111ea0,%eax
801008fe:	83 c4 10             	add    $0x10,%esp
80100901:	eb 9d                	jmp    801008a0 <bench_hot_phase+0xc0>
80100903:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
80100908:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010090f:	00 

80100910 <generate>:
static void
generate(int w)
{
  uint r, i, j, base, reuse;

  switch(w){
80100910:	83 f8 08             	cmp    $0x8,%eax
80100913:	0f 87 bb 07 00 00    	ja     801010d4 <generate+0x7c4>
{
80100919:	55                   	push   %ebp
8010091a:	89 e5                	mov    %esp,%ebp
8010091c:	57                   	push   %edi
8010091d:	56                   	push   %esi
8010091e:	53                   	push   %ebx
8010091f:	83 ec 1c             	sub    $0x1c,%esp
  switch(w){
80100922:	ff 24 85 d0 a7 10 80 	jmp    *-0x7fef5830(,%eax,4)
80100929:	bb 58 02 00 00       	mov    $0x258,%ebx
8010092e:	66 90                	xchg   %ax,%ax
    bench_req(T + i, 0);
80100930:	89 d8                	mov    %ebx,%eax
80100932:	31 d2                	xor    %edx,%edx
  for(i = 0; i < NBUF; i++)          // 1. fill the cache with T..T+NBUF-1
80100934:	83 c3 01             	add    $0x1,%ebx
    bench_req(T + i, 0);
80100937:	e8 f4 fc ff ff       	call   80100630 <bench_req>
  for(i = 0; i < NBUF; i++)          // 1. fill the cache with T..T+NBUF-1
8010093c:	81 fb 76 02 00 00    	cmp    $0x276,%ebx
80100942:	75 ec                	jne    80100930 <generate+0x20>
  bench_req(T, 0);                   // 2. re-reference T (hit)
80100944:	31 d2                	xor    %edx,%edx
80100946:	b8 58 02 00 00       	mov    $0x258,%eax
8010094b:	e8 e0 fc ff ff       	call   80100630 <bench_req>
  bench_req(T + NBUF, 0);            // 3. one miss: somebody is evicted
80100950:	31 d2                	xor    %edx,%edx
80100952:	b8 76 02 00 00       	mov    $0x276,%eax
  insp0 = bench_stats.victim_insp;
80100957:	8b 3d 28 1f 11 80    	mov    0x80111f28,%edi
  ch0 = bench_stats.second_chances;
8010095d:	8b 35 4c 1f 11 80    	mov    0x80111f4c,%esi
  bench_req(T + NBUF, 0);            // 3. one miss: somebody is evicted
80100963:	e8 c8 fc ff ff       	call   80100630 <bench_req>
  if(!bench_dry){
80100968:	8b 1d b8 1e 11 80    	mov    0x80111eb8,%ebx
8010096e:	85 db                	test   %ebx,%ebx
80100970:	0f 84 01 06 00 00    	je     80100f77 <generate+0x667>
    for(r = 0; r < bench_rounds_g; r++)
      for(i = 0; i < bench_scan_blocks; i++)
        bench_req(BENCH_SCAN_START + i, 0);
    break;
  }
}
80100976:	8d 65 f4             	lea    -0xc(%ebp),%esp
  bench_req(T, 0);                   // 4. is T still cached?
80100979:	31 d2                	xor    %edx,%edx
8010097b:	b8 58 02 00 00       	mov    $0x258,%eax
}
80100980:	5b                   	pop    %ebx
80100981:	5e                   	pop    %esi
80100982:	5f                   	pop    %edi
80100983:	5d                   	pop    %ebp
  bench_req(T, 0);                   // 4. is T still cached?
80100984:	e9 a7 fc ff ff       	jmp    80100630 <bench_req>
    for(r = 0; r < bench_rounds_g; r++)
80100989:	8b 15 8c 1e 11 80    	mov    0x80111e8c,%edx
8010098f:	31 f6                	xor    %esi,%esi
  return BENCH_SCAN_START + (bench_scan_seq++ % BENCH_SCAN_REGION);
80100991:	bb 1f 85 eb 51       	mov    $0x51eb851f,%ebx
    for(r = 0; r < bench_rounds_g; r++)
80100996:	85 d2                	test   %edx,%edx
80100998:	74 53                	je     801009ed <generate+0xdd>
8010099a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
      for(i = 0; i < bench_scan_blocks; i++)
801009a0:	a1 98 1e 11 80       	mov    0x80111e98,%eax
801009a5:	31 ff                	xor    %edi,%edi
801009a7:	85 c0                	test   %eax,%eax
801009a9:	74 37                	je     801009e2 <generate+0xd2>
801009ab:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  return BENCH_SCAN_START + (bench_scan_seq++ % BENCH_SCAN_REGION);
801009b0:	8b 0d a4 1e 11 80    	mov    0x80111ea4,%ecx
      for(i = 0; i < bench_scan_blocks; i++)
801009b6:	83 c7 01             	add    $0x1,%edi
  return BENCH_SCAN_START + (bench_scan_seq++ % BENCH_SCAN_REGION);
801009b9:	8d 41 01             	lea    0x1(%ecx),%eax
801009bc:	a3 a4 1e 11 80       	mov    %eax,0x80111ea4
801009c1:	89 c8                	mov    %ecx,%eax
801009c3:	f7 e3                	mul    %ebx
801009c5:	c1 ea 07             	shr    $0x7,%edx
801009c8:	69 d2 90 01 00 00    	imul   $0x190,%edx,%edx
801009ce:	29 d1                	sub    %edx,%ecx
        bench_req(bench_next_scan_blk(), 0);
801009d0:	31 d2                	xor    %edx,%edx
  return BENCH_SCAN_START + (bench_scan_seq++ % BENCH_SCAN_REGION);
801009d2:	8d 41 64             	lea    0x64(%ecx),%eax
        bench_req(bench_next_scan_blk(), 0);
801009d5:	e8 56 fc ff ff       	call   80100630 <bench_req>
      for(i = 0; i < bench_scan_blocks; i++)
801009da:	3b 3d 98 1e 11 80    	cmp    0x80111e98,%edi
801009e0:	72 ce                	jb     801009b0 <generate+0xa0>
    for(r = 0; r < bench_rounds_g; r++)
801009e2:	83 c6 01             	add    $0x1,%esi
801009e5:	3b 35 8c 1e 11 80    	cmp    0x80111e8c,%esi
801009eb:	72 b3                	jb     801009a0 <generate+0x90>
}
801009ed:	8d 65 f4             	lea    -0xc(%ebp),%esp
801009f0:	5b                   	pop    %ebx
801009f1:	5e                   	pop    %esi
801009f2:	5f                   	pop    %edi
801009f3:	5d                   	pop    %ebp
801009f4:	c3                   	ret
    for(r = 0; r < bench_rounds_g; r++){
801009f5:	a1 8c 1e 11 80       	mov    0x80111e8c,%eax
801009fa:	c7 45 e0 00 00 00 00 	movl   $0x0,-0x20(%ebp)
  return BENCH_SCAN_START + (bench_scan_seq++ % BENCH_SCAN_REGION);
80100a01:	bf 1f 85 eb 51       	mov    $0x51eb851f,%edi
    for(r = 0; r < bench_rounds_g; r++){
80100a06:	85 c0                	test   %eax,%eax
80100a08:	74 e3                	je     801009ed <generate+0xdd>
80100a0a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
      bench_hot_phase(bench_hot_passes);
80100a10:	a1 90 1e 11 80       	mov    0x80111e90,%eax
80100a15:	e8 c6 fd ff ff       	call   801007e0 <bench_hot_phase>
      for(i = 0; i < bench_scan_blocks; i++){
80100a1a:	a1 98 1e 11 80       	mov    0x80111e98,%eax
80100a1f:	85 c0                	test   %eax,%eax
80100a21:	0f 84 b5 00 00 00    	je     80100adc <generate+0x1cc>
      base = bench_scan_seq;
80100a27:	8b 35 a4 1e 11 80    	mov    0x80111ea4,%esi
      for(i = 0; i < bench_scan_blocks; i++){
80100a2d:	31 db                	xor    %ebx,%ebx
      base = bench_scan_seq;
80100a2f:	89 f1                	mov    %esi,%ecx
80100a31:	eb 14                	jmp    80100a47 <generate+0x137>
80100a33:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
      for(i = 0; i < bench_scan_blocks; i++){
80100a38:	a1 98 1e 11 80       	mov    0x80111e98,%eax
80100a3d:	39 c3                	cmp    %eax,%ebx
80100a3f:	73 4b                	jae    80100a8c <generate+0x17c>
  return BENCH_SCAN_START + (bench_scan_seq++ % BENCH_SCAN_REGION);
80100a41:	8b 0d a4 1e 11 80    	mov    0x80111ea4,%ecx
80100a47:	8d 41 01             	lea    0x1(%ecx),%eax
        if((i + 1) % bench_hot_interval == 0)
80100a4a:	83 c3 01             	add    $0x1,%ebx
  return BENCH_SCAN_START + (bench_scan_seq++ % BENCH_SCAN_REGION);
80100a4d:	a3 a4 1e 11 80       	mov    %eax,0x80111ea4
80100a52:	89 c8                	mov    %ecx,%eax
80100a54:	f7 e7                	mul    %edi
80100a56:	c1 ea 07             	shr    $0x7,%edx
80100a59:	69 d2 90 01 00 00    	imul   $0x190,%edx,%edx
80100a5f:	29 d1                	sub    %edx,%ecx
        bench_req(bench_next_scan_blk(), 0);
80100a61:	31 d2                	xor    %edx,%edx
  return BENCH_SCAN_START + (bench_scan_seq++ % BENCH_SCAN_REGION);
80100a63:	8d 41 64             	lea    0x64(%ecx),%eax
        bench_req(bench_next_scan_blk(), 0);
80100a66:	e8 c5 fb ff ff       	call   80100630 <bench_req>
        if((i + 1) % bench_hot_interval == 0)
80100a6b:	89 d8                	mov    %ebx,%eax
80100a6d:	31 d2                	xor    %edx,%edx
80100a6f:	f7 35 94 1e 11 80    	divl   0x80111e94
80100a75:	85 d2                	test   %edx,%edx
80100a77:	75 bf                	jne    80100a38 <generate+0x128>
          bench_hot_phase(1);
80100a79:	b8 01 00 00 00       	mov    $0x1,%eax
80100a7e:	e8 5d fd ff ff       	call   801007e0 <bench_hot_phase>
      for(i = 0; i < bench_scan_blocks; i++){
80100a83:	a1 98 1e 11 80       	mov    0x80111e98,%eax
80100a88:	39 c3                	cmp    %eax,%ebx
80100a8a:	72 b5                	jb     80100a41 <generate+0x131>
                                                  : bench_scan_blocks;
80100a8c:	8b 15 b4 1e 11 80    	mov    0x80111eb4,%edx
      reuse = bench_hot_count < bench_scan_blocks ? bench_hot_count
80100a92:	39 d0                	cmp    %edx,%eax
80100a94:	89 d1                	mov    %edx,%ecx
80100a96:	0f 46 c8             	cmovbe %eax,%ecx
80100a99:	89 4d e4             	mov    %ecx,-0x1c(%ebp)
      for(j = 0; j < reuse; j++)
80100a9c:	85 c9                	test   %ecx,%ecx
80100a9e:	74 42                	je     80100ae2 <generate+0x1d2>
                  ((base + bench_scan_blocks - reuse + j) % BENCH_SCAN_REGION), 0);
80100aa0:	29 ce                	sub    %ecx,%esi
      for(j = 0; j < reuse; j++)
80100aa2:	31 db                	xor    %ebx,%ebx
                  ((base + bench_scan_blocks - reuse + j) % BENCH_SCAN_REGION), 0);
80100aa4:	89 c1                	mov    %eax,%ecx
80100aa6:	eb 0e                	jmp    80100ab6 <generate+0x1a6>
80100aa8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80100aaf:	00 
80100ab0:	8b 0d 98 1e 11 80    	mov    0x80111e98,%ecx
80100ab6:	8d 04 1e             	lea    (%esi,%ebx,1),%eax
      for(j = 0; j < reuse; j++)
80100ab9:	83 c3 01             	add    $0x1,%ebx
                  ((base + bench_scan_blocks - reuse + j) % BENCH_SCAN_REGION), 0);
80100abc:	01 c1                	add    %eax,%ecx
80100abe:	89 c8                	mov    %ecx,%eax
80100ac0:	f7 e7                	mul    %edi
80100ac2:	c1 ea 07             	shr    $0x7,%edx
80100ac5:	69 d2 90 01 00 00    	imul   $0x190,%edx,%edx
80100acb:	29 d1                	sub    %edx,%ecx
        bench_req(BENCH_SCAN_START +
80100acd:	31 d2                	xor    %edx,%edx
80100acf:	8d 41 64             	lea    0x64(%ecx),%eax
80100ad2:	e8 59 fb ff ff       	call   80100630 <bench_req>
      for(j = 0; j < reuse; j++)
80100ad7:	39 5d e4             	cmp    %ebx,-0x1c(%ebp)
80100ada:	75 d4                	jne    80100ab0 <generate+0x1a0>
      for(j = 0; j < 2 * bench_hot_count; j++)
80100adc:	8b 15 b4 1e 11 80    	mov    0x80111eb4,%edx
80100ae2:	31 db                	xor    %ebx,%ebx
80100ae4:	01 d2                	add    %edx,%edx
80100ae6:	74 23                	je     80100b0b <generate+0x1fb>
80100ae8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80100aef:	00 
        bench_req(BENCH_WARM_START + j, 0);
80100af0:	8d 83 58 02 00 00    	lea    0x258(%ebx),%eax
80100af6:	31 d2                	xor    %edx,%edx
      for(j = 0; j < 2 * bench_hot_count; j++)
80100af8:	83 c3 01             	add    $0x1,%ebx
        bench_req(BENCH_WARM_START + j, 0);
80100afb:	e8 30 fb ff ff       	call   80100630 <bench_req>
      for(j = 0; j < 2 * bench_hot_count; j++)
80100b00:	a1 b4 1e 11 80       	mov    0x80111eb4,%eax
80100b05:	01 c0                	add    %eax,%eax
80100b07:	39 c3                	cmp    %eax,%ebx
80100b09:	72 e5                	jb     80100af0 <generate+0x1e0>
    for(r = 0; r < bench_rounds_g; r++){
80100b0b:	83 45 e0 01          	addl   $0x1,-0x20(%ebp)
80100b0f:	8b 45 e0             	mov    -0x20(%ebp),%eax
80100b12:	3b 05 8c 1e 11 80    	cmp    0x80111e8c,%eax
80100b18:	0f 82 f2 fe ff ff    	jb     80100a10 <generate+0x100>
80100b1e:	e9 ca fe ff ff       	jmp    801009ed <generate+0xdd>
  if(!bench_dry){
80100b23:	a1 b8 1e 11 80       	mov    0x80111eb8,%eax
  struct buf *pb = 0, *db;
80100b28:	31 f6                	xor    %esi,%esi
  if(!bench_dry){
80100b2a:	85 c0                	test   %eax,%eax
80100b2c:	0f 84 d8 03 00 00    	je     80100f0a <generate+0x5fa>
  struct buf *pb = 0, *db;
80100b32:	bb 5a 02 00 00       	mov    $0x25a,%ebx
80100b37:	90                   	nop
80100b38:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80100b3f:	00 
    bench_req(T + 2 + i, 0);
80100b40:	89 d8                	mov    %ebx,%eax
80100b42:	31 d2                	xor    %edx,%edx
  for(i = 0; i < 2*NBUF + 5; i++)    // flood: every other buffer recycled
80100b44:	83 c3 01             	add    $0x1,%ebx
    bench_req(T + 2 + i, 0);
80100b47:	e8 e4 fa ff ff       	call   80100630 <bench_req>
  for(i = 0; i < 2*NBUF + 5; i++)    // flood: every other buffer recycled
80100b4c:	81 fb 9b 02 00 00    	cmp    $0x29b,%ebx
80100b52:	75 ec                	jne    80100b40 <generate+0x230>
  if(!bench_dry){
80100b54:	8b 3d b8 1e 11 80    	mov    0x80111eb8,%edi
80100b5a:	85 ff                	test   %edi,%edi
80100b5c:	0f 85 8b fe ff ff    	jne    801009ed <generate+0xdd>
  acquire(&bcache.lock);
80100b62:	83 ec 0c             	sub    $0xc,%esp
80100b65:	68 20 d5 10 80       	push   $0x8010d520
80100b6a:	e8 51 5a 00 00       	call   801065c0 <acquire>
80100b6f:	83 c4 10             	add    $0x10,%esp
  for(b = bcache.buf; b < bcache.buf + NBUF; b++){
80100b72:	b8 54 d5 10 80       	mov    $0x8010d554,%eax
80100b77:	eb 17                	jmp    80100b90 <generate+0x280>
80100b79:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
80100b80:	05 5c 02 00 00       	add    $0x25c,%eax
80100b85:	3d 1c 1c 11 80       	cmp    $0x80111c1c,%eax
80100b8a:	0f 84 cb 04 00 00    	je     8010105b <generate+0x74b>
    if(b->dev == ROOTDEV && b->blockno == blk){
80100b90:	83 78 04 01          	cmpl   $0x1,0x4(%eax)
80100b94:	75 ea                	jne    80100b80 <generate+0x270>
80100b96:	81 78 08 58 02 00 00 	cmpl   $0x258,0x8(%eax)
80100b9d:	75 e1                	jne    80100b80 <generate+0x270>
  release(&bcache.lock);
80100b9f:	83 ec 0c             	sub    $0xc,%esp
      if(refcnt) *refcnt = b->refcnt;
80100ba2:	8b 58 4c             	mov    0x4c(%eax),%ebx
  release(&bcache.lock);
80100ba5:	68 20 d5 10 80       	push   $0x8010d520
80100baa:	e8 b1 59 00 00       	call   80106560 <release>
    BCHK(bench_peek(T, &rc, &fl) && rc == 1, "pinned buffer was evicted");
80100baf:	83 c4 10             	add    $0x10,%esp
80100bb2:	83 fb 01             	cmp    $0x1,%ebx
80100bb5:	0f 85 b0 04 00 00    	jne    8010106b <generate+0x75b>
  acquire(&bcache.lock);
80100bbb:	83 ec 0c             	sub    $0xc,%esp
80100bbe:	68 20 d5 10 80       	push   $0x8010d520
80100bc3:	e8 f8 59 00 00       	call   801065c0 <acquire>
80100bc8:	83 c4 10             	add    $0x10,%esp
  for(b = bcache.buf; b < bcache.buf + NBUF; b++){
80100bcb:	b8 54 d5 10 80       	mov    $0x8010d554,%eax
80100bd0:	eb 1e                	jmp    80100bf0 <generate+0x2e0>
80100bd2:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
80100bd8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80100bdf:	00 
80100be0:	05 5c 02 00 00       	add    $0x25c,%eax
80100be5:	3d 1c 1c 11 80       	cmp    $0x80111c1c,%eax
80100bea:	0f 84 a0 04 00 00    	je     80101090 <generate+0x780>
    if(b->dev == ROOTDEV && b->blockno == blk){
80100bf0:	83 78 04 01          	cmpl   $0x1,0x4(%eax)
80100bf4:	75 ea                	jne    80100be0 <generate+0x2d0>
80100bf6:	81 78 08 59 02 00 00 	cmpl   $0x259,0x8(%eax)
80100bfd:	75 e1                	jne    80100be0 <generate+0x2d0>
  release(&bcache.lock);
80100bff:	83 ec 0c             	sub    $0xc,%esp
      if(refcnt) *refcnt = b->refcnt;
80100c02:	8b 78 4c             	mov    0x4c(%eax),%edi
      if(flags) *flags = b->flags;
80100c05:	8b 18                	mov    (%eax),%ebx
  release(&bcache.lock);
80100c07:	68 20 d5 10 80       	push   $0x8010d520
80100c0c:	e8 4f 59 00 00       	call   80106560 <release>
    BCHK(bench_peek(T + 1, &rc, &fl) && rc == 0 && (fl & B_DIRTY),
80100c11:	83 c4 10             	add    $0x10,%esp
80100c14:	85 ff                	test   %edi,%edi
80100c16:	0f 85 84 04 00 00    	jne    801010a0 <generate+0x790>
80100c1c:	83 e3 04             	and    $0x4,%ebx
80100c1f:	0f 84 7b 04 00 00    	je     801010a0 <generate+0x790>
  if(!holdingsleep(&b->lock))
80100c25:	83 ec 0c             	sub    $0xc,%esp
80100c28:	8d 5e 0c             	lea    0xc(%esi),%ebx
80100c2b:	53                   	push   %ebx
80100c2c:	e8 1f 57 00 00       	call   80106350 <holdingsleep>
80100c31:	83 c4 10             	add    $0x10,%esp
80100c34:	85 c0                	test   %eax,%eax
80100c36:	0f 84 8b 04 00 00    	je     801010c7 <generate+0x7b7>
  releasesleep(&b->lock);
80100c3c:	83 ec 0c             	sub    $0xc,%esp
80100c3f:	53                   	push   %ebx
80100c40:	e8 cb 56 00 00       	call   80106310 <releasesleep>
  acquire(&bcache.lock);
80100c45:	c7 04 24 20 d5 10 80 	movl   $0x8010d520,(%esp)
80100c4c:	e8 6f 59 00 00       	call   801065c0 <acquire>
  b->refcnt--;
80100c51:	83 6e 4c 01          	subl   $0x1,0x4c(%esi)
  release(&bcache.lock);
80100c55:	c7 04 24 20 d5 10 80 	movl   $0x8010d520,(%esp)
80100c5c:	e8 ff 58 00 00       	call   80106560 <release>
    acquire(&bcache.lock);           // un-dirty it (data was never modified)
80100c61:	c7 04 24 20 d5 10 80 	movl   $0x8010d520,(%esp)
80100c68:	e8 53 59 00 00       	call   801065c0 <acquire>
80100c6d:	83 c4 10             	add    $0x10,%esp
    for(pb = bcache.buf; pb < bcache.buf + NBUF; pb++)
80100c70:	b8 54 d5 10 80       	mov    $0x8010d554,%eax
80100c75:	eb 19                	jmp    80100c90 <generate+0x380>
80100c77:	90                   	nop
80100c78:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80100c7f:	00 
80100c80:	05 5c 02 00 00       	add    $0x25c,%eax
80100c85:	3d 1c 1c 11 80       	cmp    $0x80111c1c,%eax
80100c8a:	0f 84 65 02 00 00    	je     80100ef5 <generate+0x5e5>
      if(pb->dev == ROOTDEV && pb->blockno == T + 1)
80100c90:	83 78 04 01          	cmpl   $0x1,0x4(%eax)
80100c94:	75 ea                	jne    80100c80 <generate+0x370>
80100c96:	81 78 08 59 02 00 00 	cmpl   $0x259,0x8(%eax)
80100c9d:	75 e1                	jne    80100c80 <generate+0x370>
        pb->flags &= ~B_DIRTY;
80100c9f:	83 20 fb             	andl   $0xfffffffb,(%eax)
80100ca2:	eb dc                	jmp    80100c80 <generate+0x370>
    for(r = 0; r < bench_rounds_g; r++)
80100ca4:	8b 15 8c 1e 11 80    	mov    0x80111e8c,%edx
80100caa:	85 d2                	test   %edx,%edx
80100cac:	0f 84 3b fd ff ff    	je     801009ed <generate+0xdd>
    uint x = bench_hot_interval * 2654435761u + 12345u, v, k, idx;
80100cb2:	69 1d 94 1e 11 80 b1 	imul   $0x9e3779b1,0x80111e94,%ebx
80100cb9:	79 37 9e 
80100cbc:	8b 15 98 1e 11 80    	mov    0x80111e98,%edx
    for(r = 0; r < bench_rounds_g; r++)
80100cc2:	31 ff                	xor    %edi,%edi
    uint x = bench_hot_interval * 2654435761u + 12345u, v, k, idx;
80100cc4:	81 c3 39 30 00 00    	add    $0x3039,%ebx
80100cca:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
      for(i = 0; i < bench_scan_blocks; i++){
80100cd0:	85 d2                	test   %edx,%edx
80100cd2:	0f 84 97 00 00 00    	je     80100d6f <generate+0x45f>
80100cd8:	89 7d e0             	mov    %edi,-0x20(%ebp)
80100cdb:	c7 45 e4 00 00 00 00 	movl   $0x0,-0x1c(%ebp)
80100ce2:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
80100ce8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80100cef:	00 
        x = x * 1664525u + 1013904223u;
80100cf0:	69 db 0d 66 19 00    	imul   $0x19660d,%ebx,%ebx
        for(k = 1; k < bench_hot_passes; k++){      // product of `passes` uniforms: low ids are hot
80100cf6:	8b 3d 90 1e 11 80    	mov    0x80111e90,%edi
        x = x * 1664525u + 1013904223u;
80100cfc:	81 c3 5f f3 6e 3c    	add    $0x3c6ef35f,%ebx
        v = x >> 16;                  // uniform in [0, 65536)
80100d02:	89 d8                	mov    %ebx,%eax
80100d04:	c1 e8 10             	shr    $0x10,%eax
        for(k = 1; k < bench_hot_passes; k++){      // product of `passes` uniforms: low ids are hot
80100d07:	83 ff 01             	cmp    $0x1,%edi
80100d0a:	76 34                	jbe    80100d40 <generate+0x430>
80100d0c:	be 01 00 00 00       	mov    $0x1,%esi
80100d11:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
80100d18:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80100d1f:	00 
          x = x * 1664525u + 1013904223u;
80100d20:	69 db 0d 66 19 00    	imul   $0x19660d,%ebx,%ebx
        for(k = 1; k < bench_hot_passes; k++){      // product of `passes` uniforms: low ids are hot
80100d26:	83 c6 01             	add    $0x1,%esi
          x = x * 1664525u + 1013904223u;
80100d29:	81 c3 5f f3 6e 3c    	add    $0x3c6ef35f,%ebx
          v = (v * (x >> 16)) >> 16;
80100d2f:	89 d9                	mov    %ebx,%ecx
80100d31:	c1 e9 10             	shr    $0x10,%ecx
80100d34:	0f af c8             	imul   %eax,%ecx
80100d37:	89 c8                	mov    %ecx,%eax
80100d39:	c1 e8 10             	shr    $0x10,%eax
        for(k = 1; k < bench_hot_passes; k++){      // product of `passes` uniforms: low ids are hot
80100d3c:	39 fe                	cmp    %edi,%esi
80100d3e:	75 e0                	jne    80100d20 <generate+0x410>
        idx = (v * bench_scan_blocks) >> 16;
80100d40:	0f af c2             	imul   %edx,%eax
        bench_req(BENCH_SCAN_START + idx, idx < bench_hot_count);
80100d43:	31 d2                	xor    %edx,%edx
        idx = (v * bench_scan_blocks) >> 16;
80100d45:	c1 e8 10             	shr    $0x10,%eax
        bench_req(BENCH_SCAN_START + idx, idx < bench_hot_count);
80100d48:	3b 05 b4 1e 11 80    	cmp    0x80111eb4,%eax
80100d4e:	0f 92 c2             	setb   %dl
80100d51:	83 c0 64             	add    $0x64,%eax
80100d54:	e8 d7 f8 ff ff       	call   80100630 <bench_req>
      for(i = 0; i < bench_scan_blocks; i++){
80100d59:	83 45 e4 01          	addl   $0x1,-0x1c(%ebp)
80100d5d:	8b 15 98 1e 11 80    	mov    0x80111e98,%edx
80100d63:	39 55 e4             	cmp    %edx,-0x1c(%ebp)
80100d66:	0f 82 84 ff ff ff    	jb     80100cf0 <generate+0x3e0>
80100d6c:	8b 7d e0             	mov    -0x20(%ebp),%edi
    for(r = 0; r < bench_rounds_g; r++)
80100d6f:	83 c7 01             	add    $0x1,%edi
80100d72:	3b 3d 8c 1e 11 80    	cmp    0x80111e8c,%edi
80100d78:	0f 82 52 ff ff ff    	jb     80100cd0 <generate+0x3c0>
80100d7e:	e9 6a fc ff ff       	jmp    801009ed <generate+0xdd>
    for(r = 0; r < bench_rounds_g; r++)
80100d83:	8b 35 8c 1e 11 80    	mov    0x80111e8c,%esi
80100d89:	31 db                	xor    %ebx,%ebx
80100d8b:	85 f6                	test   %esi,%esi
80100d8d:	0f 84 5a fc ff ff    	je     801009ed <generate+0xdd>
80100d93:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
80100d98:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80100d9f:	00 
      bench_hot_phase(bench_hot_passes);
80100da0:	a1 90 1e 11 80       	mov    0x80111e90,%eax
    for(r = 0; r < bench_rounds_g; r++)
80100da5:	83 c3 01             	add    $0x1,%ebx
      bench_hot_phase(bench_hot_passes);
80100da8:	e8 33 fa ff ff       	call   801007e0 <bench_hot_phase>
    for(r = 0; r < bench_rounds_g; r++)
80100dad:	3b 1d 8c 1e 11 80    	cmp    0x80111e8c,%ebx
80100db3:	72 eb                	jb     80100da0 <generate+0x490>
80100db5:	e9 33 fc ff ff       	jmp    801009ed <generate+0xdd>
    for(r = 0; r < bench_rounds_g; r++){
80100dba:	8b 3d 8c 1e 11 80    	mov    0x80111e8c,%edi
80100dc0:	31 f6                	xor    %esi,%esi
  return BENCH_SCAN_START + (bench_scan_seq++ % BENCH_SCAN_REGION);
80100dc2:	bb 1f 85 eb 51       	mov    $0x51eb851f,%ebx
    for(r = 0; r < bench_rounds_g; r++){
80100dc7:	85 ff                	test   %edi,%edi
80100dc9:	74 62                	je     80100e2d <generate+0x51d>
80100dcb:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
      bench_hot_phase(bench_hot_passes);
80100dd0:	a1 90 1e 11 80       	mov    0x80111e90,%eax
      for(i = 0; i < bench_scan_blocks; i++)
80100dd5:	31 ff                	xor    %edi,%edi
      bench_hot_phase(bench_hot_passes);
80100dd7:	e8 04 fa ff ff       	call   801007e0 <bench_hot_phase>
      for(i = 0; i < bench_scan_blocks; i++)
80100ddc:	a1 98 1e 11 80       	mov    0x80111e98,%eax
80100de1:	85 c0                	test   %eax,%eax
80100de3:	74 3d                	je     80100e22 <generate+0x512>
80100de5:	8d 76 00             	lea    0x0(%esi),%esi
80100de8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80100def:	00 
  return BENCH_SCAN_START + (bench_scan_seq++ % BENCH_SCAN_REGION);
80100df0:	8b 0d a4 1e 11 80    	mov    0x80111ea4,%ecx
      for(i = 0; i < bench_scan_blocks; i++)
80100df6:	83 c7 01             	add    $0x1,%edi
  return BENCH_SCAN_START + (bench_scan_seq++ % BENCH_SCAN_REGION);
80100df9:	8d 41 01             	lea    0x1(%ecx),%eax
80100dfc:	a3 a4 1e 11 80       	mov    %eax,0x80111ea4
80100e01:	89 c8                	mov    %ecx,%eax
80100e03:	f7 e3                	mul    %ebx
80100e05:	c1 ea 07             	shr    $0x7,%edx
80100e08:	69 d2 90 01 00 00    	imul   $0x190,%edx,%edx
80100e0e:	29 d1                	sub    %edx,%ecx
        bench_req(bench_next_scan_blk(), 0);
80100e10:	31 d2                	xor    %edx,%edx
  return BENCH_SCAN_START + (bench_scan_seq++ % BENCH_SCAN_REGION);
80100e12:	8d 41 64             	lea    0x64(%ecx),%eax
        bench_req(bench_next_scan_blk(), 0);
80100e15:	e8 16 f8 ff ff       	call   80100630 <bench_req>
      for(i = 0; i < bench_scan_blocks; i++)
80100e1a:	3b 3d 98 1e 11 80    	cmp    0x80111e98,%edi
80100e20:	72 ce                	jb     80100df0 <generate+0x4e0>
    for(r = 0; r < bench_rounds_g; r++){
80100e22:	83 c6 01             	add    $0x1,%esi
80100e25:	3b 35 8c 1e 11 80    	cmp    0x80111e8c,%esi
80100e2b:	72 a3                	jb     80100dd0 <generate+0x4c0>
    bench_hot_phase(bench_hot_passes);
80100e2d:	a1 90 1e 11 80       	mov    0x80111e90,%eax
}
80100e32:	8d 65 f4             	lea    -0xc(%ebp),%esp
80100e35:	5b                   	pop    %ebx
80100e36:	5e                   	pop    %esi
80100e37:	5f                   	pop    %edi
80100e38:	5d                   	pop    %ebp
    bench_hot_phase(bench_hot_passes);
80100e39:	e9 a2 f9 ff ff       	jmp    801007e0 <bench_hot_phase>
    for(r = 0; r < bench_rounds_g; r++)
80100e3e:	8b 0d 8c 1e 11 80    	mov    0x80111e8c,%ecx
80100e44:	31 f6                	xor    %esi,%esi
80100e46:	85 c9                	test   %ecx,%ecx
80100e48:	0f 84 9f fb ff ff    	je     801009ed <generate+0xdd>
80100e4e:	66 90                	xchg   %ax,%ax
      for(i = 0; i < bench_scan_blocks; i++){
80100e50:	a1 98 1e 11 80       	mov    0x80111e98,%eax
80100e55:	31 db                	xor    %ebx,%ebx
80100e57:	85 c0                	test   %eax,%eax
80100e59:	75 0d                	jne    80100e68 <generate+0x558>
80100e5b:	eb 38                	jmp    80100e95 <generate+0x585>
80100e5d:	8d 76 00             	lea    0x0(%esi),%esi
80100e60:	3b 1d 98 1e 11 80    	cmp    0x80111e98,%ebx
80100e66:	73 2d                	jae    80100e95 <generate+0x585>
        bench_req(BENCH_SCAN_START + i, 0);
80100e68:	8d 43 64             	lea    0x64(%ebx),%eax
80100e6b:	31 d2                	xor    %edx,%edx
        if((i + 1) % bench_hot_interval == 0)
80100e6d:	83 c3 01             	add    $0x1,%ebx
        bench_req(BENCH_SCAN_START + i, 0);
80100e70:	e8 bb f7 ff ff       	call   80100630 <bench_req>
        if((i + 1) % bench_hot_interval == 0)
80100e75:	89 d8                	mov    %ebx,%eax
80100e77:	31 d2                	xor    %edx,%edx
80100e79:	f7 35 94 1e 11 80    	divl   0x80111e94
80100e7f:	85 d2                	test   %edx,%edx
80100e81:	75 dd                	jne    80100e60 <generate+0x550>
          bench_hot_phase(bench_hot_passes);
80100e83:	a1 90 1e 11 80       	mov    0x80111e90,%eax
80100e88:	e8 53 f9 ff ff       	call   801007e0 <bench_hot_phase>
      for(i = 0; i < bench_scan_blocks; i++){
80100e8d:	3b 1d 98 1e 11 80    	cmp    0x80111e98,%ebx
80100e93:	72 d3                	jb     80100e68 <generate+0x558>
    for(r = 0; r < bench_rounds_g; r++)
80100e95:	83 c6 01             	add    $0x1,%esi
80100e98:	3b 35 8c 1e 11 80    	cmp    0x80111e8c,%esi
80100e9e:	72 b0                	jb     80100e50 <generate+0x540>
80100ea0:	e9 48 fb ff ff       	jmp    801009ed <generate+0xdd>
    for(r = 0; r < bench_rounds_g; r++)
80100ea5:	a1 8c 1e 11 80       	mov    0x80111e8c,%eax
80100eaa:	31 f6                	xor    %esi,%esi
80100eac:	85 c0                	test   %eax,%eax
80100eae:	0f 84 39 fb ff ff    	je     801009ed <generate+0xdd>
80100eb4:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
80100eb8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80100ebf:	00 
      for(i = 0; i < bench_scan_blocks; i++)
80100ec0:	a1 98 1e 11 80       	mov    0x80111e98,%eax
80100ec5:	31 db                	xor    %ebx,%ebx
80100ec7:	85 c0                	test   %eax,%eax
80100ec9:	74 1a                	je     80100ee5 <generate+0x5d5>
80100ecb:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
        bench_req(BENCH_SCAN_START + i, 0);
80100ed0:	8d 43 64             	lea    0x64(%ebx),%eax
80100ed3:	31 d2                	xor    %edx,%edx
      for(i = 0; i < bench_scan_blocks; i++)
80100ed5:	83 c3 01             	add    $0x1,%ebx
        bench_req(BENCH_SCAN_START + i, 0);
80100ed8:	e8 53 f7 ff ff       	call   80100630 <bench_req>
      for(i = 0; i < bench_scan_blocks; i++)
80100edd:	3b 1d 98 1e 11 80    	cmp    0x80111e98,%ebx
80100ee3:	72 eb                	jb     80100ed0 <generate+0x5c0>
    for(r = 0; r < bench_rounds_g; r++)
80100ee5:	83 c6 01             	add    $0x1,%esi
80100ee8:	3b 35 8c 1e 11 80    	cmp    0x80111e8c,%esi
80100eee:	72 d0                	jb     80100ec0 <generate+0x5b0>
80100ef0:	e9 f8 fa ff ff       	jmp    801009ed <generate+0xdd>
    release(&bcache.lock);
80100ef5:	83 ec 0c             	sub    $0xc,%esp
80100ef8:	68 20 d5 10 80       	push   $0x8010d520
80100efd:	e8 5e 56 00 00       	call   80106560 <release>
80100f02:	83 c4 10             	add    $0x10,%esp
80100f05:	e9 e3 fa ff ff       	jmp    801009ed <generate+0xdd>
  return bread_ex(dev, blockno, 0);
80100f0a:	31 c9                	xor    %ecx,%ecx
80100f0c:	ba 58 02 00 00       	mov    $0x258,%edx
80100f11:	b8 01 00 00 00       	mov    $0x1,%eax
80100f16:	e8 15 f3 ff ff       	call   80100230 <bread_ex>
80100f1b:	31 c9                	xor    %ecx,%ecx
80100f1d:	ba 59 02 00 00       	mov    $0x259,%edx
80100f22:	89 c6                	mov    %eax,%esi
80100f24:	b8 01 00 00 00       	mov    $0x1,%eax
80100f29:	e8 02 f3 ff ff       	call   80100230 <bread_ex>
  if(!holdingsleep(&b->lock))
80100f2e:	83 ec 0c             	sub    $0xc,%esp
    db->flags |= B_DIRTY;
80100f31:	83 08 04             	orl    $0x4,(%eax)
  if(!holdingsleep(&b->lock))
80100f34:	8d 78 0c             	lea    0xc(%eax),%edi
  return bread_ex(dev, blockno, 0);
80100f37:	89 c3                	mov    %eax,%ebx
  if(!holdingsleep(&b->lock))
80100f39:	57                   	push   %edi
80100f3a:	e8 11 54 00 00       	call   80106350 <holdingsleep>
80100f3f:	83 c4 10             	add    $0x10,%esp
80100f42:	85 c0                	test   %eax,%eax
80100f44:	0f 84 7d 01 00 00    	je     801010c7 <generate+0x7b7>
  releasesleep(&b->lock);
80100f4a:	83 ec 0c             	sub    $0xc,%esp
80100f4d:	57                   	push   %edi
80100f4e:	e8 bd 53 00 00       	call   80106310 <releasesleep>
  acquire(&bcache.lock);
80100f53:	c7 04 24 20 d5 10 80 	movl   $0x8010d520,(%esp)
80100f5a:	e8 61 56 00 00       	call   801065c0 <acquire>
  b->refcnt--;
80100f5f:	83 6b 4c 01          	subl   $0x1,0x4c(%ebx)
  release(&bcache.lock);
80100f63:	c7 04 24 20 d5 10 80 	movl   $0x8010d520,(%esp)
80100f6a:	e8 f1 55 00 00       	call   80106560 <release>
}
80100f6f:	83 c4 10             	add    $0x10,%esp
80100f72:	e9 bb fb ff ff       	jmp    80100b32 <generate+0x222>
    toy_insp = bench_stats.victim_insp - insp0;
80100f77:	a1 28 1f 11 80       	mov    0x80111f28,%eax
  acquire(&bcache.lock);
80100f7c:	83 ec 0c             	sub    $0xc,%esp
    toy_insp = bench_stats.victim_insp - insp0;
80100f7f:	29 f8                	sub    %edi,%eax
80100f81:	a3 80 1e 11 80       	mov    %eax,0x80111e80
    toy_chances = bench_stats.second_chances - ch0;
80100f86:	a1 4c 1f 11 80       	mov    0x80111f4c,%eax
80100f8b:	29 f0                	sub    %esi,%eax
80100f8d:	a3 7c 1e 11 80       	mov    %eax,0x80111e7c
  acquire(&bcache.lock);
80100f92:	68 20 d5 10 80       	push   $0x8010d520
80100f97:	e8 24 56 00 00       	call   801065c0 <acquire>
80100f9c:	83 c4 10             	add    $0x10,%esp
  for(b = bcache.buf; b < bcache.buf + NBUF; b++){
80100f9f:	b8 54 d5 10 80       	mov    $0x8010d554,%eax
80100fa4:	eb 2a                	jmp    80100fd0 <generate+0x6c0>
80100fa6:	eb 18                	jmp    80100fc0 <generate+0x6b0>
80100fa8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80100faf:	00 
80100fb0:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80100fb7:	00 
80100fb8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80100fbf:	00 
80100fc0:	05 5c 02 00 00       	add    $0x25c,%eax
80100fc5:	3d 1c 1c 11 80       	cmp    $0x80111c1c,%eax
80100fca:	0f 84 f0 00 00 00    	je     801010c0 <generate+0x7b0>
    if(b->dev == ROOTDEV && b->blockno == blk){
80100fd0:	83 78 04 01          	cmpl   $0x1,0x4(%eax)
80100fd4:	75 ea                	jne    80100fc0 <generate+0x6b0>
80100fd6:	81 78 08 58 02 00 00 	cmpl   $0x258,0x8(%eax)
80100fdd:	75 e1                	jne    80100fc0 <generate+0x6b0>
      found = 1;
80100fdf:	be 01 00 00 00       	mov    $0x1,%esi
  release(&bcache.lock);
80100fe4:	83 ec 0c             	sub    $0xc,%esp
80100fe7:	68 20 d5 10 80       	push   $0x8010d520
80100fec:	e8 6f 55 00 00       	call   80106560 <release>
    toy_r0 = bench_peek(T, 0, 0);
80100ff1:	89 35 88 1e 11 80    	mov    %esi,0x80111e88
  acquire(&bcache.lock);
80100ff7:	c7 04 24 20 d5 10 80 	movl   $0x8010d520,(%esp)
80100ffe:	e8 bd 55 00 00       	call   801065c0 <acquire>
80101003:	83 c4 10             	add    $0x10,%esp
  for(b = bcache.buf; b < bcache.buf + NBUF; b++){
80101006:	b8 54 d5 10 80       	mov    $0x8010d554,%eax
8010100b:	eb 1f                	jmp    8010102c <generate+0x71c>
8010100d:	8d 76 00             	lea    0x0(%esi),%esi
80101010:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80101017:	00 
80101018:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010101f:	00 
80101020:	05 5c 02 00 00       	add    $0x25c,%eax
80101025:	3d 1c 1c 11 80       	cmp    $0x80111c1c,%eax
8010102a:	74 14                	je     80101040 <generate+0x730>
    if(b->dev == ROOTDEV && b->blockno == blk){
8010102c:	83 78 04 01          	cmpl   $0x1,0x4(%eax)
80101030:	75 ee                	jne    80101020 <generate+0x710>
80101032:	81 78 08 59 02 00 00 	cmpl   $0x259,0x8(%eax)
80101039:	75 e5                	jne    80101020 <generate+0x710>
      found = 1;
8010103b:	bb 01 00 00 00       	mov    $0x1,%ebx
  release(&bcache.lock);
80101040:	83 ec 0c             	sub    $0xc,%esp
80101043:	68 20 d5 10 80       	push   $0x8010d520
80101048:	e8 13 55 00 00       	call   80106560 <release>
    toy_r1 = bench_peek(T + 1, 0, 0);
8010104d:	89 1d 84 1e 11 80    	mov    %ebx,0x80111e84
80101053:	83 c4 10             	add    $0x10,%esp
80101056:	e9 1b f9 ff ff       	jmp    80100976 <generate+0x66>
  release(&bcache.lock);
8010105b:	83 ec 0c             	sub    $0xc,%esp
8010105e:	68 20 d5 10 80       	push   $0x8010d520
80101063:	e8 f8 54 00 00       	call   80106560 <release>
  return found;
80101068:	83 c4 10             	add    $0x10,%esp
    BCHK(bench_peek(T, &rc, &fl) && rc == 1, "pinned buffer was evicted");
8010106b:	53                   	push   %ebx
8010106c:	53                   	push   %ebx
8010106d:	68 cf 93 10 80       	push   $0x801093cf
80101072:	68 98 92 10 80       	push   $0x80109298
80101077:	e8 14 14 00 00       	call   80102490 <cprintf>
8010107c:	c7 04 24 b1 92 10 80 	movl   $0x801092b1,(%esp)
80101083:	e8 d8 10 00 00       	call   80102160 <panic>
80101088:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010108f:	00 
  release(&bcache.lock);
80101090:	83 ec 0c             	sub    $0xc,%esp
80101093:	68 20 d5 10 80       	push   $0x8010d520
80101098:	e8 c3 54 00 00       	call   80106560 <release>
  return found;
8010109d:	83 c4 10             	add    $0x10,%esp
    BCHK(bench_peek(T + 1, &rc, &fl) && rc == 0 && (fl & B_DIRTY),
801010a0:	51                   	push   %ecx
801010a1:	51                   	push   %ecx
801010a2:	68 e9 93 10 80       	push   $0x801093e9
801010a7:	68 98 92 10 80       	push   $0x80109298
801010ac:	e8 df 13 00 00       	call   80102490 <cprintf>
801010b1:	c7 04 24 b1 92 10 80 	movl   $0x801092b1,(%esp)
801010b8:	e8 a3 10 00 00       	call   80102160 <panic>
801010bd:	8d 76 00             	lea    0x0(%esi),%esi
  int found = 0;
801010c0:	31 f6                	xor    %esi,%esi
801010c2:	e9 1d ff ff ff       	jmp    80100fe4 <generate+0x6d4>
    panic("brelse");
801010c7:	83 ec 0c             	sub    $0xc,%esp
801010ca:	68 72 93 10 80       	push   $0x80109372
801010cf:	e8 8c 10 00 00       	call   80102160 <panic>
801010d4:	c3                   	ret
801010d5:	8d 76 00             	lea    0x0(%esi),%esi
801010d8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801010df:	00 

801010e0 <binit>:
{
801010e0:	55                   	push   %ebp
801010e1:	89 e5                	mov    %esp,%ebp
801010e3:	53                   	push   %ebx
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
801010e4:	bb 54 d5 10 80       	mov    $0x8010d554,%ebx
{
801010e9:	83 ec 0c             	sub    $0xc,%esp
  initlock(&bcache.lock, "bcache");
801010ec:	68 02 94 10 80       	push   $0x80109402
801010f1:	68 20 d5 10 80       	push   $0x8010d520
801010f6:	e8 a5 52 00 00       	call   801063a0 <initlock>
  bcache.hand = 0;
801010fb:	83 c4 10             	add    $0x10,%esp
801010fe:	b8 20 1c 11 80       	mov    $0x80111c20,%eax
  bcache.head.prev = &bcache.head;
80101103:	c7 05 70 1c 11 80 20 	movl   $0x80111c20,0x80111c70
8010110a:	1c 11 80 
  bcache.head.next = &bcache.head;
8010110d:	c7 05 74 1c 11 80 20 	movl   $0x80111c20,0x80111c74
80101114:	1c 11 80 
  bcache.hand = 0;
80101117:	c7 05 1c 1c 11 80 00 	movl   $0x0,0x80111c1c
8010111e:	00 00 00 
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
80101121:	eb 0b                	jmp    8010112e <binit+0x4e>
80101123:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
80101128:	81 c3 5c 02 00 00    	add    $0x25c,%ebx
    b->next = bcache.head.next;
8010112e:	89 43 54             	mov    %eax,0x54(%ebx)
    initsleeplock(&b->lock, "buffer");
80101131:	83 ec 08             	sub    $0x8,%esp
80101134:	8d 43 0c             	lea    0xc(%ebx),%eax
    b->prev = &bcache.head;
80101137:	c7 43 50 20 1c 11 80 	movl   $0x80111c20,0x50(%ebx)
    b->dev = INVALID_DEV;        // holds nothing (was (0,0) for all buffers)
8010113e:	c7 43 04 ff ff ff ff 	movl   $0xffffffff,0x4(%ebx)
    b->blockno = INVALID_DEV;
80101145:	c7 43 08 ff ff ff ff 	movl   $0xffffffff,0x8(%ebx)
    initsleeplock(&b->lock, "buffer");
8010114c:	68 09 94 10 80       	push   $0x80109409
80101151:	50                   	push   %eax
80101152:	e8 19 51 00 00       	call   80106270 <initsleeplock>
    bcache.head.next->prev = b;
80101157:	a1 74 1c 11 80       	mov    0x80111c74,%eax
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
8010115c:	83 c4 10             	add    $0x10,%esp
    bcache.head.next->prev = b;
8010115f:	89 58 50             	mov    %ebx,0x50(%eax)
    bcache.head.next = b;
80101162:	89 d8                	mov    %ebx,%eax
80101164:	89 1d 74 1c 11 80    	mov    %ebx,0x80111c74
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
8010116a:	81 fb c0 19 11 80    	cmp    $0x801119c0,%ebx
80101170:	75 b6                	jne    80101128 <binit+0x48>
}
80101172:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80101175:	c9                   	leave
80101176:	c3                   	ret
80101177:	90                   	nop
80101178:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010117f:	00 

80101180 <bread>:
{
80101180:	55                   	push   %ebp
  return bread_ex(dev, blockno, 0);
80101181:	31 c9                	xor    %ecx,%ecx
{
80101183:	89 e5                	mov    %esp,%ebp
  return bread_ex(dev, blockno, 0);
80101185:	8b 55 0c             	mov    0xc(%ebp),%edx
80101188:	8b 45 08             	mov    0x8(%ebp),%eax
}
8010118b:	5d                   	pop    %ebp
  return bread_ex(dev, blockno, 0);
8010118c:	e9 9f f0 ff ff       	jmp    80100230 <bread_ex>
80101191:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
80101198:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010119f:	00 

801011a0 <bwrite>:
{
801011a0:	55                   	push   %ebp
801011a1:	89 e5                	mov    %esp,%ebp
801011a3:	53                   	push   %ebx
801011a4:	83 ec 10             	sub    $0x10,%esp
801011a7:	8b 5d 08             	mov    0x8(%ebp),%ebx
  if(!holdingsleep(&b->lock))
801011aa:	8d 43 0c             	lea    0xc(%ebx),%eax
801011ad:	50                   	push   %eax
801011ae:	e8 9d 51 00 00       	call   80106350 <holdingsleep>
801011b3:	83 c4 10             	add    $0x10,%esp
801011b6:	85 c0                	test   %eax,%eax
801011b8:	74 0f                	je     801011c9 <bwrite+0x29>
  b->flags |= B_DIRTY;
801011ba:	83 0b 04             	orl    $0x4,(%ebx)
  iderw(b);
801011bd:	89 5d 08             	mov    %ebx,0x8(%ebp)
}
801011c0:	8b 5d fc             	mov    -0x4(%ebp),%ebx
801011c3:	c9                   	leave
  iderw(b);
801011c4:	e9 b7 2f 00 00       	jmp    80104180 <iderw>
    panic("bwrite");
801011c9:	83 ec 0c             	sub    $0xc,%esp
801011cc:	68 10 94 10 80       	push   $0x80109410
801011d1:	e8 8a 0f 00 00       	call   80102160 <panic>
801011d6:	66 90                	xchg   %ax,%ax
801011d8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801011df:	00 

801011e0 <brelse>:
{
801011e0:	55                   	push   %ebp
801011e1:	89 e5                	mov    %esp,%ebp
801011e3:	56                   	push   %esi
801011e4:	53                   	push   %ebx
801011e5:	8b 5d 08             	mov    0x8(%ebp),%ebx
  if(!holdingsleep(&b->lock))
801011e8:	8d 73 0c             	lea    0xc(%ebx),%esi
801011eb:	83 ec 0c             	sub    $0xc,%esp
801011ee:	56                   	push   %esi
801011ef:	e8 5c 51 00 00       	call   80106350 <holdingsleep>
801011f4:	83 c4 10             	add    $0x10,%esp
801011f7:	85 c0                	test   %eax,%eax
801011f9:	74 2e                	je     80101229 <brelse+0x49>
  releasesleep(&b->lock);
801011fb:	83 ec 0c             	sub    $0xc,%esp
801011fe:	56                   	push   %esi
801011ff:	e8 0c 51 00 00       	call   80106310 <releasesleep>
  acquire(&bcache.lock);
80101204:	c7 04 24 20 d5 10 80 	movl   $0x8010d520,(%esp)
8010120b:	e8 b0 53 00 00       	call   801065c0 <acquire>
  b->refcnt--;
80101210:	83 6b 4c 01          	subl   $0x1,0x4c(%ebx)
  release(&bcache.lock);
80101214:	83 c4 10             	add    $0x10,%esp
80101217:	c7 45 08 20 d5 10 80 	movl   $0x8010d520,0x8(%ebp)
}
8010121e:	8d 65 f8             	lea    -0x8(%ebp),%esp
80101221:	5b                   	pop    %ebx
80101222:	5e                   	pop    %esi
80101223:	5d                   	pop    %ebp
  release(&bcache.lock);
80101224:	e9 37 53 00 00       	jmp    80106560 <release>
    panic("brelse");
80101229:	83 ec 0c             	sub    $0xc,%esp
8010122c:	68 72 93 10 80       	push   $0x80109372
80101231:	e8 2a 0f 00 00       	call   80102160 <panic>
80101236:	66 90                	xchg   %ax,%ax
80101238:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010123f:	00 

80101240 <bcache_bench>:

// Returns 0 on success, -1 on invalid parameters.
int
bcache_bench(int workload, int scan_blocks, int hot_count, int hot_interval,
             int hot_passes, int rounds, int trace)
{
80101240:	55                   	push   %ebp
80101241:	89 e5                	mov    %esp,%ebp
80101243:	57                   	push   %edi
80101244:	56                   	push   %esi
80101245:	53                   	push   %ebx
80101246:	83 ec 2c             	sub    $0x2c,%esp
  uint mem_data, mem_meta, mem_policy, mem_lookup, mem_total;
  uint io_us, hit_us, lookup_us, repl_us, repl_writes, repl_reads = 0;
  struct buf *b;

  if(workload < 0 || workload > W_MAX ||
     scan_blocks < 1 || scan_blocks > BENCH_MAX_SCAN ||
80101249:	8b 45 0c             	mov    0xc(%ebp),%eax
{
8010124c:	8b 7d 20             	mov    0x20(%ebp),%edi
     scan_blocks < 1 || scan_blocks > BENCH_MAX_SCAN ||
8010124f:	83 e8 01             	sub    $0x1,%eax
80101252:	3d 8f 01 00 00       	cmp    $0x18f,%eax
80101257:	0f 97 c2             	seta   %dl
  if(workload < 0 || workload > W_MAX ||
8010125a:	83 7d 08 08          	cmpl   $0x8,0x8(%ebp)
8010125e:	0f 97 c0             	seta   %al
80101261:	08 c2                	or     %al,%dl
80101263:	0f 85 ab 0b 00 00    	jne    80101e14 <bcache_bench+0xbd4>
     hot_count < 1 || hot_count > BENCH_MAX_HOT ||
80101269:	8b 45 10             	mov    0x10(%ebp),%eax
8010126c:	83 e8 01             	sub    $0x1,%eax
     scan_blocks < 1 || scan_blocks > BENCH_MAX_SCAN ||
8010126f:	83 f8 3f             	cmp    $0x3f,%eax
80101272:	0f 87 9c 0b 00 00    	ja     80101e14 <bcache_bench+0xbd4>
     hot_interval < 1 || hot_interval > BENCH_MAX_SCAN ||
80101278:	8b 45 14             	mov    0x14(%ebp),%eax
8010127b:	83 e8 01             	sub    $0x1,%eax
     hot_count < 1 || hot_count > BENCH_MAX_HOT ||
8010127e:	3d 8f 01 00 00       	cmp    $0x18f,%eax
80101283:	0f 87 8b 0b 00 00    	ja     80101e14 <bcache_bench+0xbd4>
     hot_passes < 1 || hot_passes > 20 ||
80101289:	8b 45 18             	mov    0x18(%ebp),%eax
8010128c:	83 e8 01             	sub    $0x1,%eax
     hot_interval < 1 || hot_interval > BENCH_MAX_SCAN ||
8010128f:	83 f8 13             	cmp    $0x13,%eax
80101292:	0f 87 7c 0b 00 00    	ja     80101e14 <bcache_bench+0xbd4>
     rounds < 1 || rounds > 100 || trace < 0 || trace > 5000 ||
80101298:	8b 45 1c             	mov    0x1c(%ebp),%eax
8010129b:	83 e8 01             	sub    $0x1,%eax
     hot_passes < 1 || hot_passes > 20 ||
8010129e:	83 f8 63             	cmp    $0x63,%eax
801012a1:	0f 87 6d 0b 00 00    	ja     80101e14 <bcache_bench+0xbd4>
     rounds < 1 || rounds > 100 || trace < 0 || trace > 5000 ||
801012a7:	81 ff 88 13 00 00    	cmp    $0x1388,%edi
801012ad:	0f 87 61 0b 00 00    	ja     80101e14 <bcache_bench+0xbd4>
  bench_hot_passes = hot_passes;
  bench_rounds_g = rounds;

  // Dry run: the SAME generator, no cache access.  Gives the expected request
  // count and sequence checksum (policy independent by construction).
  bench_dry = 1;
801012b3:	c7 05 b8 1e 11 80 01 	movl   $0x1,0x80111eb8
801012ba:	00 00 00 
  bench_scan_blocks = scan_blocks;
801012bd:	8b 45 0c             	mov    0xc(%ebp),%eax
801012c0:	89 d6                	mov    %edx,%esi
  bench_req_total = 0; bench_seq_hash = 2166136261u;
801012c2:	c7 05 ac 1e 11 80 00 	movl   $0x0,0x80111eac
801012c9:	00 00 00 
  bench_scan_blocks = scan_blocks;
801012cc:	a3 98 1e 11 80       	mov    %eax,0x80111e98
  bench_hot_count = hot_count;
801012d1:	8b 45 10             	mov    0x10(%ebp),%eax
  bench_req_total = 0; bench_seq_hash = 2166136261u;
801012d4:	c7 05 a8 1e 11 80 c5 	movl   $0x811c9dc5,0x80111ea8
801012db:	9d 1c 81 
  bench_hot_count = hot_count;
801012de:	a3 b4 1e 11 80       	mov    %eax,0x80111eb4
  bench_hot_interval = hot_interval;
801012e3:	8b 45 14             	mov    0x14(%ebp),%eax
  bench_scan_seq = 0; bench_hot_phases = 0;
801012e6:	c7 05 a4 1e 11 80 00 	movl   $0x0,0x80111ea4
801012ed:	00 00 00 
  bench_hot_interval = hot_interval;
801012f0:	a3 94 1e 11 80       	mov    %eax,0x80111e94
  bench_hot_passes = hot_passes;
801012f5:	8b 45 18             	mov    0x18(%ebp),%eax
  bench_scan_seq = 0; bench_hot_phases = 0;
801012f8:	c7 05 a0 1e 11 80 00 	movl   $0x0,0x80111ea0
801012ff:	00 00 00 
  bench_hot_passes = hot_passes;
80101302:	a3 90 1e 11 80       	mov    %eax,0x80111e90
  bench_rounds_g = rounds;
80101307:	8b 45 1c             	mov    0x1c(%ebp),%eax
8010130a:	a3 8c 1e 11 80       	mov    %eax,0x80111e8c
  generate(workload);
8010130f:	8b 45 08             	mov    0x8(%ebp),%eax
80101312:	e8 f9 f5 ff ff       	call   80100910 <generate>
  exp_req = bench_req_total;
  exp_hash = bench_seq_hash;
80101317:	a1 a8 1e 11 80       	mov    0x80111ea8,%eax
  exp_req = bench_req_total;
8010131c:	8b 1d ac 1e 11 80    	mov    0x80111eac,%ebx
  bench_dry = 0;
80101322:	c7 05 b8 1e 11 80 00 	movl   $0x0,0x80111eb8
80101329:	00 00 00 
  exp_hash = bench_seq_hash;
8010132c:	89 45 e4             	mov    %eax,-0x1c(%ebp)
  if(exp_req > BENCH_MAX_REQUESTS || exp_req == 0)
8010132f:	8d 43 ff             	lea    -0x1(%ebx),%eax
80101332:	3d 9f 86 01 00       	cmp    $0x1869f,%eax
80101337:	0f 87 d7 0a 00 00    	ja     80101e14 <bcache_bench+0xbd4>
    return -1;

  bench_req_total = 0; bench_seq_hash = 2166136261u;
8010133d:	c7 05 ac 1e 11 80 00 	movl   $0x0,0x80111eac
80101344:	00 00 00 
  acquire(&bcache.lock);
80101347:	83 ec 0c             	sub    $0xc,%esp
  bench_req_total = 0; bench_seq_hash = 2166136261u;
8010134a:	c7 05 a8 1e 11 80 c5 	movl   $0x811c9dc5,0x80111ea8
80101351:	9d 1c 81 
  bench_scan_seq = 0; bench_hot_phases = 0;
80101354:	c7 05 a4 1e 11 80 00 	movl   $0x0,0x80111ea4
8010135b:	00 00 00 
8010135e:	c7 05 a0 1e 11 80 00 	movl   $0x0,0x80111ea0
80101365:	00 00 00 
  acquire(&bcache.lock);
80101368:	68 20 d5 10 80       	push   $0x8010d520
8010136d:	e8 4e 52 00 00       	call   801065c0 <acquire>
  bench_cold_pinned = 0;
80101372:	83 c4 10             	add    $0x10,%esp
80101375:	31 d2                	xor    %edx,%edx
  for(b = bcache.buf; b < bcache.buf + NBUF; b++){
80101377:	89 5d e0             	mov    %ebx,-0x20(%ebp)
  bench_running = 0;
8010137a:	c7 05 bc 1e 11 80 00 	movl   $0x0,0x80111ebc
80101381:	00 00 00 
  for(b = bcache.buf; b < bcache.buf + NBUF; b++){
80101384:	b8 54 d5 10 80       	mov    $0x8010d554,%eax
  bench_cold_pinned = 0;
80101389:	c7 05 9c 1e 11 80 00 	movl   $0x0,0x80111e9c
80101390:	00 00 00 
  for(b = bcache.buf; b < bcache.buf + NBUF; b++){
80101393:	eb 55                	jmp    801013ea <bcache_bench+0x1aa>
80101395:	8d 76 00             	lea    0x0(%esi),%esi
    if(b->refcnt == 0 && (b->flags & B_DIRTY) == 0){
80101398:	f6 00 04             	testb  $0x4,(%eax)
8010139b:	75 54                	jne    801013f1 <bcache_bench+0x1b1>
      b->next->prev = b->prev;
8010139d:	8b 48 50             	mov    0x50(%eax),%ecx
801013a0:	8b 58 54             	mov    0x54(%eax),%ebx
      b->flags = 0;
801013a3:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
      b->dev = INVALID_DEV;
801013a9:	c7 40 04 ff ff ff ff 	movl   $0xffffffff,0x4(%eax)
      b->blockno = INVALID_DEV;
801013b0:	c7 40 08 ff ff ff ff 	movl   $0xffffffff,0x8(%eax)
      b->next->prev = b->prev;
801013b7:	89 4b 50             	mov    %ecx,0x50(%ebx)
      b->prev->next = b->next;
801013ba:	8b 58 54             	mov    0x54(%eax),%ebx
801013bd:	89 59 54             	mov    %ebx,0x54(%ecx)
      b->next = bcache.head.next;
801013c0:	8b 0d 74 1c 11 80    	mov    0x80111c74,%ecx
      b->prev = &bcache.head;
801013c6:	c7 40 50 20 1c 11 80 	movl   $0x80111c20,0x50(%eax)
      b->next = bcache.head.next;
801013cd:	89 48 54             	mov    %ecx,0x54(%eax)
      bcache.head.next->prev = b;
801013d0:	8b 0d 74 1c 11 80    	mov    0x80111c74,%ecx
801013d6:	89 41 50             	mov    %eax,0x50(%ecx)
      bcache.head.next = b;
801013d9:	a3 74 1c 11 80       	mov    %eax,0x80111c74
  for(b = bcache.buf; b < bcache.buf + NBUF; b++){
801013de:	05 5c 02 00 00       	add    $0x25c,%eax
801013e3:	3d 1c 1c 11 80       	cmp    $0x80111c1c,%eax
801013e8:	74 1b                	je     80101405 <bcache_bench+0x1c5>
    if(b->refcnt == 0 && (b->flags & B_DIRTY) == 0){
801013ea:	8b 48 4c             	mov    0x4c(%eax),%ecx
801013ed:	85 c9                	test   %ecx,%ecx
801013ef:	74 a7                	je     80101398 <bcache_bench+0x158>
  for(b = bcache.buf; b < bcache.buf + NBUF; b++){
801013f1:	05 5c 02 00 00       	add    $0x25c,%eax
      bench_cold_pinned++;
801013f6:	83 c2 01             	add    $0x1,%edx
801013f9:	be 01 00 00 00       	mov    $0x1,%esi
  for(b = bcache.buf; b < bcache.buf + NBUF; b++){
801013fe:	3d 1c 1c 11 80       	cmp    $0x80111c1c,%eax
80101403:	75 e5                	jne    801013ea <bcache_bench+0x1aa>
80101405:	89 f0                	mov    %esi,%eax
80101407:	8b 5d e0             	mov    -0x20(%ebp),%ebx
8010140a:	84 c0                	test   %al,%al
8010140c:	74 06                	je     80101414 <bcache_bench+0x1d4>
8010140e:	89 15 9c 1e 11 80    	mov    %edx,0x80111e9c
  bcache.hand = 0;
80101414:	c7 05 1c 1c 11 80 00 	movl   $0x0,0x80111c1c
8010141b:	00 00 00 
    for(k = 0; k < sizeof(bench_stats)/sizeof(uint); k++)
8010141e:	31 c0                	xor    %eax,%eax
      p[k] = 0;
80101420:	c7 04 85 00 1f 11 80 	movl   $0x0,-0x7feee100(,%eax,4)
80101427:	00 00 00 00 
8010142b:	c7 04 85 04 1f 11 80 	movl   $0x0,-0x7feee0fc(,%eax,4)
80101432:	00 00 00 00 
    for(k = 0; k < sizeof(bench_stats)/sizeof(uint); k++)
80101436:	83 c0 02             	add    $0x2,%eax
80101439:	83 f8 18             	cmp    $0x18,%eax
8010143c:	75 e2                	jne    80101420 <bcache_bench+0x1e0>
  release(&bcache.lock);
8010143e:	83 ec 0c             	sub    $0xc,%esp
80101441:	68 20 d5 10 80       	push   $0x8010d520
80101446:	e8 15 51 00 00       	call   80106560 <release>
  bench_cold_start();
  bcache_check();
8010144b:	e8 f0 eb ff ff       	call   80100040 <bcache_check>
  acquire(&tickslock);
80101450:	c7 04 24 60 6d 11 80 	movl   $0x80116d60,(%esp)
80101457:	e8 64 51 00 00       	call   801065c0 <acquire>
  t = ticks;
8010145c:	8b 35 40 6d 11 80    	mov    0x80116d40,%esi
  release(&tickslock);
80101462:	c7 04 24 60 6d 11 80 	movl   $0x80116d60,(%esp)
80101469:	e8 f2 50 00 00       	call   80106560 <release>

  // Tick-align the start (informational wall-clock only).
  start_ticks = bench_ticks();
  while(bench_ticks() == start_ticks)
8010146e:	83 c4 10             	add    $0x10,%esp
80101471:	89 5d e0             	mov    %ebx,-0x20(%ebp)
80101474:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
80101478:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010147f:	00 
  acquire(&tickslock);
80101480:	83 ec 0c             	sub    $0xc,%esp
80101483:	68 60 6d 11 80       	push   $0x80116d60
80101488:	e8 33 51 00 00       	call   801065c0 <acquire>
  t = ticks;
8010148d:	8b 1d 40 6d 11 80    	mov    0x80116d40,%ebx
  release(&tickslock);
80101493:	c7 04 24 60 6d 11 80 	movl   $0x80116d60,(%esp)
8010149a:	e8 c1 50 00 00       	call   80106560 <release>
  while(bench_ticks() == start_ticks)
8010149f:	83 c4 10             	add    $0x10,%esp
801014a2:	39 de                	cmp    %ebx,%esi
801014a4:	74 da                	je     80101480 <bcache_bench+0x240>
  acquire(&tickslock);
801014a6:	83 ec 0c             	sub    $0xc,%esp
801014a9:	8b 5d e0             	mov    -0x20(%ebp),%ebx
801014ac:	68 60 6d 11 80       	push   $0x80116d60
801014b1:	e8 0a 51 00 00       	call   801065c0 <acquire>
  t = ticks;
801014b6:	a1 40 6d 11 80       	mov    0x80116d40,%eax
801014bb:	89 45 e0             	mov    %eax,-0x20(%ebp)
  release(&tickslock);
801014be:	c7 04 24 60 6d 11 80 	movl   $0x80116d60,(%esp)
801014c5:	e8 96 50 00 00       	call   80106560 <release>
    ;
  start_ticks = bench_ticks();

  bench_trace_left = trace;
801014ca:	89 3d b0 1e 11 80    	mov    %edi,0x80111eb0
  if(trace)
801014d0:	83 c4 10             	add    $0x10,%esp
801014d3:	85 ff                	test   %edi,%edi
801014d5:	0f 85 55 08 00 00    	jne    80101d30 <bcache_bench+0xaf0>
    cprintf("--- trace (first %d requests; H = hot-set block) ---\n", trace);
  acquire(&bcache.lock);
801014db:	83 ec 0c             	sub    $0xc,%esp
801014de:	68 20 d5 10 80       	push   $0x8010d520
801014e3:	e8 d8 50 00 00       	call   801065c0 <acquire>
  bench_running = 1;
801014e8:	c7 05 bc 1e 11 80 01 	movl   $0x1,0x80111ebc
801014ef:	00 00 00 
  release(&bcache.lock);
801014f2:	c7 04 24 20 d5 10 80 	movl   $0x8010d520,(%esp)
801014f9:	e8 62 50 00 00       	call   80106560 <release>

  generate(workload);
801014fe:	8b 45 08             	mov    0x8(%ebp),%eax
80101501:	e8 0a f4 ff ff       	call   80100910 <generate>

  acquire(&bcache.lock);
80101506:	c7 04 24 20 d5 10 80 	movl   $0x8010d520,(%esp)
8010150d:	e8 ae 50 00 00       	call   801065c0 <acquire>
  bench_running = 0;
80101512:	c7 05 bc 1e 11 80 00 	movl   $0x0,0x80111ebc
80101519:	00 00 00 
  release(&bcache.lock);
8010151c:	c7 04 24 20 d5 10 80 	movl   $0x8010d520,(%esp)
80101523:	e8 38 50 00 00       	call   80106560 <release>
  acquire(&tickslock);
80101528:	c7 04 24 60 6d 11 80 	movl   $0x80116d60,(%esp)
8010152f:	e8 8c 50 00 00       	call   801065c0 <acquire>
  t = ticks;
80101534:	a1 40 6d 11 80       	mov    0x80116d40,%eax
80101539:	89 45 dc             	mov    %eax,-0x24(%ebp)
  release(&tickslock);
8010153c:	c7 04 24 60 6d 11 80 	movl   $0x80116d60,(%esp)
80101543:	e8 18 50 00 00       	call   80106560 <release>
  end_ticks = bench_ticks();
  wall_ticks = end_ticks - start_ticks;
  bench_trace_left = 0;
80101548:	c7 05 b0 1e 11 80 00 	movl   $0x0,0x80111eb0
8010154f:	00 00 00 
  bcache_check();
80101552:	e8 e9 ea ff ff       	call   80100040 <bcache_check>

  // ---- consistency checks on the counters ----
  BCHK(bench_stats.hits + bench_stats.misses == bench_stats.requests,
80101557:	8b 15 04 1f 11 80    	mov    0x80111f04,%edx
8010155d:	8b 0d 08 1f 11 80    	mov    0x80111f08,%ecx
80101563:	83 c4 10             	add    $0x10,%esp
80101566:	8d 04 0a             	lea    (%edx,%ecx,1),%eax
80101569:	3b 05 00 1f 11 80    	cmp    0x80111f00,%eax
8010156f:	0f 85 05 0a 00 00    	jne    80101f7a <bcache_bench+0xd3a>
       "hits + misses != requests");
  BCHK(bench_stats.requests == bench_req_total, "cache and driver disagree on requests");
80101575:	3b 05 ac 1e 11 80    	cmp    0x80111eac,%eax
8010157b:	0f 85 dc 09 00 00    	jne    80101f5d <bcache_bench+0xd1d>
  BCHK(bench_req_total == exp_req && bench_seq_hash == exp_hash,
80101581:	39 d8                	cmp    %ebx,%eax
80101583:	0f 85 b7 09 00 00    	jne    80101f40 <bcache_bench+0xd00>
80101589:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010158c:	39 05 a8 1e 11 80    	cmp    %eax,0x80111ea8
80101592:	0f 85 a8 09 00 00    	jne    80101f40 <bcache_bench+0xd00>
       "live request sequence differs from generator dry run");
  BCHK(bench_stats.disk_reads == bench_stats.misses, "disk_reads != misses");
80101598:	3b 0d 0c 1f 11 80    	cmp    0x80111f0c,%ecx
8010159e:	0f 85 7f 09 00 00    	jne    80101f23 <bcache_bench+0xce3>
  BCHK(bench_stats.victim_searches == bench_stats.misses, "victim searches != misses");
801015a4:	8b 3d 24 1f 11 80    	mov    0x80111f24,%edi
801015aa:	39 f9                	cmp    %edi,%ecx
801015ac:	0f 85 54 09 00 00    	jne    80101f06 <bcache_bench+0xcc6>
  BCHK(bench_stats.victim_insp >= bench_stats.victim_searches, "victim_insp too small");
801015b2:	8b 35 28 1f 11 80    	mov    0x80111f28,%esi
801015b8:	39 ce                	cmp    %ecx,%esi
801015ba:	0f 82 29 09 00 00    	jb     80101ee9 <bcache_bench+0xca9>
  BCHK(bench_stats.hot_hits <= bench_stats.hot_requests, "hot hits > hot requests");
801015c0:	a1 14 1f 11 80       	mov    0x80111f14,%eax
801015c5:	39 05 10 1f 11 80    	cmp    %eax,0x80111f10
801015cb:	0f 82 fb 08 00 00    	jb     80101ecc <bcache_bench+0xc8c>
  BCHK(bench_stats.ws_resident <= bench_stats.ws_probes, "retention counters");
801015d1:	a1 1c 1f 11 80       	mov    0x80111f1c,%eax
801015d6:	39 05 18 1f 11 80    	cmp    %eax,0x80111f18
801015dc:	0f 82 cd 08 00 00    	jb     80101eaf <bcache_bench+0xc6f>
  BCHK(bench_stats.lru_unlinks == 0 && bench_stats.lru_links == 0 && bench_stats.lru_ptr_writes == 0 &&
       bench_stats.hand_adv == 0 && bench_stats.ref_checks == 0 && bench_stats.ref_clears == 0 &&
       bench_stats.ref_sets_hit == 0 && bench_stats.ref_sets_load == 0 && bench_stats.hand_writes == 0,
       "LRU/Clock counters nonzero under evolved policy");
#else
  BCHK(bench_stats.second_chances == bench_stats.ref_clears, "second chances != ref clears");
801015e2:	a1 48 1f 11 80       	mov    0x80111f48,%eax
801015e7:	89 45 e4             	mov    %eax,-0x1c(%ebp)
801015ea:	39 05 4c 1f 11 80    	cmp    %eax,0x80111f4c
801015f0:	0f 85 9c 08 00 00    	jne    80101e92 <bcache_bench+0xc52>
  BCHK(bench_stats.ref_clears <= bench_stats.ref_checks, "ref clears > ref checks");
801015f6:	8b 45 e4             	mov    -0x1c(%ebp),%eax
801015f9:	39 05 44 1f 11 80    	cmp    %eax,0x80111f44
801015ff:	0f 82 70 08 00 00    	jb     80101e75 <bcache_bench+0xc35>
  BCHK(bench_stats.hand_adv == bench_stats.victim_insp, "hand advances != victim inspections");
80101605:	3b 35 3c 1f 11 80    	cmp    0x80111f3c,%esi
8010160b:	0f 85 47 08 00 00    	jne    80101e58 <bcache_bench+0xc18>
  BCHK(bench_stats.hand_writes == bench_stats.victim_searches, "hand writes != searches");
80101611:	3b 3d 40 1f 11 80    	cmp    0x80111f40,%edi
80101617:	0f 85 1e 08 00 00    	jne    80101e3b <bcache_bench+0xbfb>
  BCHK(bench_stats.ref_sets_hit == bench_stats.hits, "ref sets != hits");
8010161d:	3b 15 50 1f 11 80    	cmp    0x80111f50,%edx
80101623:	0f 85 8c 09 00 00    	jne    80101fb5 <bcache_bench+0xd75>
  BCHK(bench_stats.lru_unlinks == 0 && bench_stats.lru_links == 0 &&
80101629:	8b 1d 30 1f 11 80    	mov    0x80111f30,%ebx
8010162f:	0b 1d 34 1f 11 80    	or     0x80111f34,%ebx
80101635:	0b 1d 38 1f 11 80    	or     0x80111f38,%ebx
8010163b:	0f 85 56 09 00 00    	jne    80101f97 <bcache_bench+0xd57>
       bench_stats.lru_ptr_writes == 0, "LRU counters nonzero under Clock");
  BCHK(bench_stats.pol_reads == 0 && bench_stats.pol_writes == 0, "policy counters nonzero under Clock");
80101641:	8b 1d 58 1f 11 80    	mov    0x80111f58,%ebx
80101647:	0b 1d 5c 1f 11 80    	or     0x80111f5c,%ebx
8010164d:	0f 85 7f 09 00 00    	jne    80101fd2 <bcache_bench+0xd92>
  repl_writes = bench_stats.pol_writes;
  repl_reads = bench_stats.pol_reads;
#elif defined(BCACHE_LRU)
  repl_writes = bench_stats.lru_ptr_writes;
#else
  repl_writes = bench_stats.ref_clears + bench_stats.ref_sets_hit +
80101653:	8b 45 e4             	mov    -0x1c(%ebp),%eax
  wall_ticks = end_ticks - start_ticks;
80101656:	8b 5d dc             	mov    -0x24(%ebp),%ebx
#ifdef BCACHE_LOOKUP_HASH
  mem_lookup = NBUF * (sizeof(bcache.buf[0].hnext) + sizeof(bcache.buf[0].hashed)) + sizeof(bcache.hbucket);
#else
  mem_lookup = 0;
#endif
  cprintf("\n=== xv6 Buffer Cache Benchmark ===\n");
80101659:	83 ec 0c             	sub    $0xc,%esp
  wall_ticks = end_ticks - start_ticks;
8010165c:	2b 5d e0             	sub    -0x20(%ebp),%ebx
  repl_writes = bench_stats.ref_clears + bench_stats.ref_sets_hit +
8010165f:	01 f8                	add    %edi,%eax
  wall_ticks = end_ticks - start_ticks;
80101661:	89 5d dc             	mov    %ebx,-0x24(%ebp)
  io_us     = bench_stats.misses * BENCH_US_MISS;
80101664:	69 d9 a0 0f 00 00    	imul   $0xfa0,%ecx,%ebx
  repl_writes = bench_stats.ref_clears + bench_stats.ref_sets_hit +
8010166a:	01 d0                	add    %edx,%eax
8010166c:	03 05 54 1f 11 80    	add    0x80111f54,%eax
  repl_us   = (bench_stats.victim_insp + repl_reads) * BENCH_US_INSP + repl_writes * BENCH_US_WRITE;
80101672:	8d 3c 06             	lea    (%esi,%eax,1),%edi
  repl_writes = bench_stats.ref_clears + bench_stats.ref_sets_hit +
80101675:	89 45 d8             	mov    %eax,-0x28(%ebp)
  hit_us    = bench_stats.hits * BENCH_US_HIT;
80101678:	8d 04 92             	lea    (%edx,%edx,4),%eax
  lookup_us = bench_stats.lookup_insp * BENCH_US_INSP;
8010167b:	8b 15 20 1f 11 80    	mov    0x80111f20,%edx
  hit_us    = bench_stats.hits * BENCH_US_HIT;
80101681:	01 c0                	add    %eax,%eax
  io_us     = bench_stats.misses * BENCH_US_MISS;
80101683:	89 5d e4             	mov    %ebx,-0x1c(%ebp)
  hit_us    = bench_stats.hits * BENCH_US_HIT;
80101686:	89 45 e0             	mov    %eax,-0x20(%ebp)
  delay_us  = io_us + hit_us + lookup_us + repl_us;
80101689:	01 d8                	add    %ebx,%eax
8010168b:	01 d0                	add    %edx,%eax
  lookup_us = bench_stats.lookup_insp * BENCH_US_INSP;
8010168d:	89 55 d4             	mov    %edx,-0x2c(%ebp)
  ticks_model = delay_us / 10000;
80101690:	ba 59 17 b7 d1       	mov    $0xd1b71759,%edx
  delay_us  = io_us + hit_us + lookup_us + repl_us;
80101695:	01 f8                	add    %edi,%eax
  repl_us   = (bench_stats.victim_insp + repl_reads) * BENCH_US_INSP + repl_writes * BENCH_US_WRITE;
80101697:	89 7d d0             	mov    %edi,-0x30(%ebp)
  delay_us  = io_us + hit_us + lookup_us + repl_us;
8010169a:	89 45 cc             	mov    %eax,-0x34(%ebp)
  ticks_model = delay_us / 10000;
8010169d:	f7 e2                	mul    %edx
8010169f:	c1 ea 0d             	shr    $0xd,%edx
801016a2:	89 55 c8             	mov    %edx,-0x38(%ebp)
  cprintf("\n=== xv6 Buffer Cache Benchmark ===\n");
801016a5:	68 a0 9e 10 80       	push   $0x80109ea0
801016aa:	e8 e1 0d 00 00       	call   80102490 <cprintf>
  cprintf("Policy: %s\n", BCACHE_POLICY_NAME);
801016af:	5e                   	pop    %esi
801016b0:	5f                   	pop    %edi
801016b1:	68 c8 9e 10 80       	push   $0x80109ec8
801016b6:	68 ff 94 10 80       	push   $0x801094ff
801016bb:	e8 d0 0d 00 00       	call   80102490 <cprintf>
  cprintf("Lookup structure: %s\n", BCACHE_LOOKUP_NAME);
801016c0:	58                   	pop    %eax
801016c1:	5a                   	pop    %edx
801016c2:	68 0b 95 10 80       	push   $0x8010950b
801016c7:	68 10 95 10 80       	push   $0x80109510
801016cc:	e8 bf 0d 00 00       	call   80102490 <cprintf>
  cprintf("Cache capacity: %d buffers\n", NBUF);
801016d1:	59                   	pop    %ecx
801016d2:	5b                   	pop    %ebx
801016d3:	6a 1e                	push   $0x1e
801016d5:	68 26 95 10 80       	push   $0x80109526
801016da:	e8 b1 0d 00 00       	call   80102490 <cprintf>
  cprintf("Buffer structure size: %d bytes\n", (int)sizeof(struct buf));
801016df:	5e                   	pop    %esi
801016e0:	5f                   	pop    %edi
801016e1:	68 5c 02 00 00       	push   $0x25c
801016e6:	68 f4 9e 10 80       	push   $0x80109ef4
801016eb:	e8 a0 0d 00 00       	call   80102490 <cprintf>
  cprintf("Total Mem (buffer cache): %d bytes\n", (int)sizeof(bcache.buf));
801016f0:	58                   	pop    %eax
801016f1:	5a                   	pop    %edx
801016f2:	68 c8 46 00 00       	push   $0x46c8
801016f7:	68 18 9f 10 80       	push   $0x80109f18
801016fc:	e8 8f 0d 00 00       	call   80102490 <cprintf>
  cprintf("-- Memory overhead (bytes; from sizeof, so it tracks the real layout) --\n");
80101701:	c7 04 24 3c 9f 10 80 	movl   $0x80109f3c,(%esp)
80101708:	e8 83 0d 00 00       	call   80102490 <cprintf>
  cprintf("Block data (NBUF*BSIZE): %d\n", mem_data);
8010170d:	59                   	pop    %ecx
8010170e:	5b                   	pop    %ebx
8010170f:	68 00 3c 00 00       	push   $0x3c00
80101714:	68 42 95 10 80       	push   $0x80109542
80101719:	e8 72 0d 00 00       	call   80102490 <cprintf>
  cprintf("Per-buffer metadata (NBUF*(sizeof(buf)-BSIZE)): %d\n", mem_meta);
8010171e:	5e                   	pop    %esi
8010171f:	5f                   	pop    %edi
80101720:	68 c8 0a 00 00       	push   $0xac8
80101725:	68 88 9f 10 80       	push   $0x80109f88
8010172a:	e8 61 0d 00 00       	call   80102490 <cprintf>
  cprintf("Policy-specific state: %d\n", mem_policy);
8010172f:	58                   	pop    %eax
80101730:	5a                   	pop    %edx
80101731:	6a 04                	push   $0x4
80101733:	68 5f 95 10 80       	push   $0x8010955f
80101738:	e8 53 0d 00 00       	call   80102490 <cprintf>
  cprintf("Lookup-structure state (hash only): %d\n", mem_lookup);
8010173d:	59                   	pop    %ecx
8010173e:	5b                   	pop    %ebx
8010173f:	6a 00                	push   $0x0
80101741:	68 bc 9f 10 80       	push   $0x80109fbc
80101746:	e8 45 0d 00 00       	call   80102490 <cprintf>
  cprintf("Total cache memory sizeof(bcache): %d\n", mem_total);
8010174b:	5e                   	pop    %esi
8010174c:	5f                   	pop    %edi
8010174d:	68 5c 49 00 00       	push   $0x495c
80101752:	68 e4 9f 10 80       	push   $0x80109fe4
80101757:	e8 34 0d 00 00       	call   80102490 <cprintf>
  cprintf("%s: %d.%d%%\n", label, t / 10, t % 10);
8010175c:	6a 02                	push   $0x2
8010175e:	6a 16                	push   $0x16
80101760:	68 7a 95 10 80       	push   $0x8010957a
80101765:	68 92 95 10 80       	push   $0x80109592
8010176a:	e8 21 0d 00 00       	call   80102490 <cprintf>
  print_pct("Overhead vs. block data", mem_total - mem_data, mem_data);
  cprintf("Workload id: %d  scan=%d hot=%d interval=%d passes=%d rounds=%d\n",
8010176f:	83 c4 1c             	add    $0x1c,%esp
80101772:	ff 75 1c             	push   0x1c(%ebp)
80101775:	ff 75 18             	push   0x18(%ebp)
80101778:	ff 75 14             	push   0x14(%ebp)
8010177b:	ff 75 10             	push   0x10(%ebp)
8010177e:	ff 75 0c             	push   0xc(%ebp)
80101781:	ff 75 08             	push   0x8(%ebp)
80101784:	68 0c a0 10 80       	push   $0x8010a00c
80101789:	e8 02 0d 00 00       	call   80102490 <cprintf>
          workload, scan_blocks, hot_count, hot_interval, hot_passes, rounds);
  cprintf("Cold start: pinned/dirty buffers not reset: %d\n", bench_cold_pinned);
8010178e:	83 c4 18             	add    $0x18,%esp
80101791:	ff 35 9c 1e 11 80    	push   0x80111e9c
80101797:	68 50 a0 10 80       	push   $0x8010a050
8010179c:	e8 ef 0c 00 00       	call   80102490 <cprintf>
  cprintf("Request sequence checksum: %x\n", bench_seq_hash);
801017a1:	58                   	pop    %eax
801017a2:	5a                   	pop    %edx
801017a3:	ff 35 a8 1e 11 80    	push   0x80111ea8
801017a9:	68 80 a0 10 80       	push   $0x8010a080
801017ae:	e8 dd 0c 00 00       	call   80102490 <cprintf>
  cprintf("Cost model (us): miss=%d hit=%d inspect=%d write=%d\n",
801017b3:	c7 04 24 01 00 00 00 	movl   $0x1,(%esp)
801017ba:	6a 01                	push   $0x1
801017bc:	6a 0a                	push   $0xa
801017be:	68 a0 0f 00 00       	push   $0xfa0
801017c3:	68 a0 a0 10 80       	push   $0x8010a0a0
801017c8:	e8 c3 0c 00 00       	call   80102490 <cprintf>
          BENCH_US_MISS, BENCH_US_HIT, BENCH_US_INSP, BENCH_US_WRITE);

  cprintf("-- 1. Cache effectiveness --\n");
801017cd:	83 c4 14             	add    $0x14,%esp
801017d0:	68 9f 95 10 80       	push   $0x8010959f
801017d5:	e8 b6 0c 00 00       	call   80102490 <cprintf>
  cprintf("Requests: %d\n", bench_stats.requests);
801017da:	59                   	pop    %ecx
801017db:	5b                   	pop    %ebx
801017dc:	ff 35 00 1f 11 80    	push   0x80111f00
801017e2:	68 bd 95 10 80       	push   $0x801095bd
801017e7:	e8 a4 0c 00 00       	call   80102490 <cprintf>
  cprintf("Cache hits: %d\n", bench_stats.hits);
801017ec:	5e                   	pop    %esi
801017ed:	5f                   	pop    %edi
801017ee:	ff 35 04 1f 11 80    	push   0x80111f04
801017f4:	68 cb 95 10 80       	push   $0x801095cb
801017f9:	e8 92 0c 00 00       	call   80102490 <cprintf>
  cprintf("Cache misses: %d\n", bench_stats.misses);
801017fe:	58                   	pop    %eax
801017ff:	5a                   	pop    %edx
80101800:	ff 35 08 1f 11 80    	push   0x80111f08
80101806:	68 db 95 10 80       	push   $0x801095db
8010180b:	e8 80 0c 00 00       	call   80102490 <cprintf>
  print_pct("Hit rate", bench_stats.hits, bench_stats.requests);
80101810:	8b 0d 00 1f 11 80    	mov    0x80111f00,%ecx
  if(y == 0)
80101816:	83 c4 10             	add    $0x10,%esp
80101819:	31 c0                	xor    %eax,%eax
8010181b:	85 c9                	test   %ecx,%ecx
8010181d:	74 33                	je     80101852 <bcache_bench+0x612>
  return (x / y) * scale + ((x % y) * scale) / y;
8010181f:	a1 04 1f 11 80       	mov    0x80111f04,%eax
80101824:	31 d2                	xor    %edx,%edx
80101826:	f7 f1                	div    %ecx
80101828:	69 f0 e8 03 00 00    	imul   $0x3e8,%eax,%esi
8010182e:	69 c2 e8 03 00 00    	imul   $0x3e8,%edx,%eax
80101834:	31 d2                	xor    %edx,%edx
80101836:	f7 f1                	div    %ecx
80101838:	8d 1c 30             	lea    (%eax,%esi,1),%ebx
  cprintf("%s: %d.%d%%\n", label, t / 10, t % 10);
8010183b:	b8 cd cc cc cc       	mov    $0xcccccccd,%eax
80101840:	f7 e3                	mul    %ebx
80101842:	89 d1                	mov    %edx,%ecx
80101844:	c1 e9 03             	shr    $0x3,%ecx
80101847:	8d 14 89             	lea    (%ecx,%ecx,4),%edx
8010184a:	89 c8                	mov    %ecx,%eax
8010184c:	89 d9                	mov    %ebx,%ecx
8010184e:	01 d2                	add    %edx,%edx
80101850:	29 d1                	sub    %edx,%ecx
80101852:	51                   	push   %ecx
80101853:	50                   	push   %eax
80101854:	68 ed 95 10 80       	push   $0x801095ed
80101859:	68 92 95 10 80       	push   $0x80109592
8010185e:	e8 2d 0c 00 00       	call   80102490 <cprintf>
  cprintf("Hot-set requests: %d\n", bench_stats.hot_requests);
80101863:	58                   	pop    %eax
80101864:	5a                   	pop    %edx
80101865:	ff 35 10 1f 11 80    	push   0x80111f10
8010186b:	68 f6 95 10 80       	push   $0x801095f6
80101870:	e8 1b 0c 00 00       	call   80102490 <cprintf>
  cprintf("Hot-set hits: %d\n", bench_stats.hot_hits);
80101875:	59                   	pop    %ecx
80101876:	5b                   	pop    %ebx
80101877:	ff 35 14 1f 11 80    	push   0x80111f14
8010187d:	68 0c 96 10 80       	push   $0x8010960c
80101882:	e8 09 0c 00 00       	call   80102490 <cprintf>
  print_pct("Hot-set hit rate", bench_stats.hot_hits, bench_stats.hot_requests);
80101887:	8b 0d 10 1f 11 80    	mov    0x80111f10,%ecx
  if(y == 0)
8010188d:	83 c4 10             	add    $0x10,%esp
80101890:	31 c0                	xor    %eax,%eax
80101892:	85 c9                	test   %ecx,%ecx
80101894:	74 33                	je     801018c9 <bcache_bench+0x689>
  return (x / y) * scale + ((x % y) * scale) / y;
80101896:	a1 14 1f 11 80       	mov    0x80111f14,%eax
8010189b:	31 d2                	xor    %edx,%edx
8010189d:	f7 f1                	div    %ecx
8010189f:	69 f0 e8 03 00 00    	imul   $0x3e8,%eax,%esi
801018a5:	69 c2 e8 03 00 00    	imul   $0x3e8,%edx,%eax
801018ab:	31 d2                	xor    %edx,%edx
801018ad:	f7 f1                	div    %ecx
801018af:	8d 1c 30             	lea    (%eax,%esi,1),%ebx
  cprintf("%s: %d.%d%%\n", label, t / 10, t % 10);
801018b2:	b8 cd cc cc cc       	mov    $0xcccccccd,%eax
801018b7:	f7 e3                	mul    %ebx
801018b9:	89 d1                	mov    %edx,%ecx
801018bb:	c1 e9 03             	shr    $0x3,%ecx
801018be:	8d 14 89             	lea    (%ecx,%ecx,4),%edx
801018c1:	89 c8                	mov    %ecx,%eax
801018c3:	89 d9                	mov    %ebx,%ecx
801018c5:	01 d2                	add    %edx,%edx
801018c7:	29 d1                	sub    %edx,%ecx
801018c9:	51                   	push   %ecx
801018ca:	50                   	push   %eax
801018cb:	68 1e 96 10 80       	push   $0x8010961e
801018d0:	68 92 95 10 80       	push   $0x80109592
801018d5:	e8 b6 0b 00 00       	call   80102490 <cprintf>
  cprintf("Hot-set blocks evicted: %d\n", bench_stats.hot_evictions);
801018da:	58                   	pop    %eax
801018db:	5a                   	pop    %edx
801018dc:	ff 35 2c 1f 11 80    	push   0x80111f2c
801018e2:	68 2f 96 10 80       	push   $0x8010962f
801018e7:	e8 a4 0b 00 00       	call   80102490 <cprintf>
  cprintf("Working-set probes (hot blocks checked at phase start): %d\n", bench_stats.ws_probes);
801018ec:	59                   	pop    %ecx
801018ed:	5b                   	pop    %ebx
801018ee:	ff 35 18 1f 11 80    	push   0x80111f18
801018f4:	68 d8 a0 10 80       	push   $0x8010a0d8
801018f9:	e8 92 0b 00 00       	call   80102490 <cprintf>
  cprintf("Working-set blocks still resident: %d\n", bench_stats.ws_resident);
801018fe:	5e                   	pop    %esi
801018ff:	5f                   	pop    %edi
80101900:	ff 35 1c 1f 11 80    	push   0x80111f1c
80101906:	68 14 a1 10 80       	push   $0x8010a114
8010190b:	e8 80 0b 00 00       	call   80102490 <cprintf>
  print_pct("Working-set retention", bench_stats.ws_resident, bench_stats.ws_probes);
80101910:	8b 0d 18 1f 11 80    	mov    0x80111f18,%ecx
  if(y == 0)
80101916:	83 c4 10             	add    $0x10,%esp
80101919:	31 c0                	xor    %eax,%eax
8010191b:	85 c9                	test   %ecx,%ecx
8010191d:	74 33                	je     80101952 <bcache_bench+0x712>
  return (x / y) * scale + ((x % y) * scale) / y;
8010191f:	a1 1c 1f 11 80       	mov    0x80111f1c,%eax
80101924:	31 d2                	xor    %edx,%edx
80101926:	f7 f1                	div    %ecx
80101928:	69 f0 e8 03 00 00    	imul   $0x3e8,%eax,%esi
8010192e:	69 c2 e8 03 00 00    	imul   $0x3e8,%edx,%eax
80101934:	31 d2                	xor    %edx,%edx
80101936:	f7 f1                	div    %ecx
80101938:	8d 1c 30             	lea    (%eax,%esi,1),%ebx
  cprintf("%s: %d.%d%%\n", label, t / 10, t % 10);
8010193b:	b8 cd cc cc cc       	mov    $0xcccccccd,%eax
80101940:	f7 e3                	mul    %ebx
80101942:	89 d1                	mov    %edx,%ecx
80101944:	c1 e9 03             	shr    $0x3,%ecx
80101947:	8d 14 89             	lea    (%ecx,%ecx,4),%edx
8010194a:	89 c8                	mov    %ecx,%eax
8010194c:	89 d9                	mov    %ebx,%ecx
8010194e:	01 d2                	add    %edx,%edx
80101950:	29 d1                	sub    %edx,%ecx
80101952:	51                   	push   %ecx
80101953:	50                   	push   %eax
80101954:	68 4b 96 10 80       	push   $0x8010964b
80101959:	68 92 95 10 80       	push   $0x80109592
8010195e:	e8 2d 0b 00 00       	call   80102490 <cprintf>

  cprintf("-- 2. Lookup cost --\n");
80101963:	c7 04 24 61 96 10 80 	movl   $0x80109661,(%esp)
8010196a:	e8 21 0b 00 00       	call   80102490 <cprintf>
  cprintf("Lookup inspections: %d\n", bench_stats.lookup_insp);
8010196f:	5e                   	pop    %esi
80101970:	5f                   	pop    %edi
80101971:	ff 35 20 1f 11 80    	push   0x80111f20
80101977:	68 77 96 10 80       	push   $0x80109677
8010197c:	e8 0f 0b 00 00       	call   80102490 <cprintf>
  print_avg("Lookup inspections per request", bench_stats.lookup_insp, bench_stats.requests);
80101981:	8b 0d 00 1f 11 80    	mov    0x80111f00,%ecx
  if(y == 0)
80101987:	83 c4 10             	add    $0x10,%esp
8010198a:	85 c9                	test   %ecx,%ecx
8010198c:	0f 84 7e 03 00 00    	je     80101d10 <bcache_bench+0xad0>
  return (x / y) * scale + ((x % y) * scale) / y;
80101992:	a1 20 1f 11 80       	mov    0x80111f20,%eax
80101997:	31 d2                	xor    %edx,%edx
80101999:	f7 f1                	div    %ecx
8010199b:	6b d8 64             	imul   $0x64,%eax,%ebx
8010199e:	6b c2 64             	imul   $0x64,%edx,%eax
801019a1:	31 d2                	xor    %edx,%edx
801019a3:	f7 f1                	div    %ecx
801019a5:	8d 34 18             	lea    (%eax,%ebx,1),%esi
  cprintf("%s: %d.%d%d\n", label, t / 100, (t / 10) % 10, t % 10);
801019a8:	bb cd cc cc cc       	mov    $0xcccccccd,%ebx
801019ad:	89 f0                	mov    %esi,%eax
801019af:	89 f1                	mov    %esi,%ecx
801019b1:	f7 e3                	mul    %ebx
801019b3:	c1 ea 03             	shr    $0x3,%edx
801019b6:	8d 04 92             	lea    (%edx,%edx,4),%eax
801019b9:	89 d7                	mov    %edx,%edi
801019bb:	01 c0                	add    %eax,%eax
801019bd:	29 c1                	sub    %eax,%ecx
801019bf:	89 d0                	mov    %edx,%eax
801019c1:	f7 e3                	mul    %ebx
801019c3:	89 d3                	mov    %edx,%ebx
801019c5:	c1 eb 03             	shr    $0x3,%ebx
801019c8:	8d 04 9b             	lea    (%ebx,%ebx,4),%eax
801019cb:	01 c0                	add    %eax,%eax
801019cd:	29 c7                	sub    %eax,%edi
801019cf:	b8 1f 85 eb 51       	mov    $0x51eb851f,%eax
801019d4:	f7 e6                	mul    %esi
801019d6:	89 fb                	mov    %edi,%ebx
801019d8:	c1 ea 05             	shr    $0x5,%edx
801019db:	83 ec 0c             	sub    $0xc,%esp
801019de:	51                   	push   %ecx
801019df:	53                   	push   %ebx
801019e0:	52                   	push   %edx
801019e1:	68 3c a1 10 80       	push   $0x8010a13c
801019e6:	68 8f 96 10 80       	push   $0x8010968f
801019eb:	e8 a0 0a 00 00       	call   80102490 <cprintf>

  cprintf("-- 3. Replacement cost --\n");
801019f0:	83 c4 14             	add    $0x14,%esp
801019f3:	68 9c 96 10 80       	push   $0x8010969c
801019f8:	e8 93 0a 00 00       	call   80102490 <cprintf>
  cprintf("Victim searches: %d\n", bench_stats.victim_searches);
801019fd:	58                   	pop    %eax
801019fe:	5a                   	pop    %edx
801019ff:	ff 35 24 1f 11 80    	push   0x80111f24
80101a05:	68 b7 96 10 80       	push   $0x801096b7
80101a0a:	e8 81 0a 00 00       	call   80102490 <cprintf>
  cprintf("Victim inspections: %d\n", bench_stats.victim_insp);
80101a0f:	59                   	pop    %ecx
80101a10:	5b                   	pop    %ebx
80101a11:	ff 35 28 1f 11 80    	push   0x80111f28
80101a17:	68 cc 96 10 80       	push   $0x801096cc
80101a1c:	e8 6f 0a 00 00       	call   80102490 <cprintf>
  print_avg("Victim inspections per miss", bench_stats.victim_insp, bench_stats.victim_searches);
80101a21:	8b 0d 24 1f 11 80    	mov    0x80111f24,%ecx
  if(y == 0)
80101a27:	83 c4 10             	add    $0x10,%esp
80101a2a:	85 c9                	test   %ecx,%ecx
80101a2c:	0f 84 ee 02 00 00    	je     80101d20 <bcache_bench+0xae0>
  return (x / y) * scale + ((x % y) * scale) / y;
80101a32:	a1 28 1f 11 80       	mov    0x80111f28,%eax
80101a37:	31 d2                	xor    %edx,%edx
80101a39:	f7 f1                	div    %ecx
80101a3b:	6b d8 64             	imul   $0x64,%eax,%ebx
80101a3e:	6b c2 64             	imul   $0x64,%edx,%eax
80101a41:	31 d2                	xor    %edx,%edx
80101a43:	f7 f1                	div    %ecx
80101a45:	8d 34 18             	lea    (%eax,%ebx,1),%esi
  cprintf("%s: %d.%d%d\n", label, t / 100, (t / 10) % 10, t % 10);
80101a48:	bb cd cc cc cc       	mov    $0xcccccccd,%ebx
80101a4d:	89 f0                	mov    %esi,%eax
80101a4f:	89 f1                	mov    %esi,%ecx
80101a51:	f7 e3                	mul    %ebx
80101a53:	c1 ea 03             	shr    $0x3,%edx
80101a56:	8d 04 92             	lea    (%edx,%edx,4),%eax
80101a59:	89 d7                	mov    %edx,%edi
80101a5b:	01 c0                	add    %eax,%eax
80101a5d:	29 c1                	sub    %eax,%ecx
80101a5f:	89 d0                	mov    %edx,%eax
80101a61:	f7 e3                	mul    %ebx
80101a63:	89 d3                	mov    %edx,%ebx
80101a65:	c1 eb 03             	shr    $0x3,%ebx
80101a68:	8d 04 9b             	lea    (%ebx,%ebx,4),%eax
80101a6b:	01 c0                	add    %eax,%eax
80101a6d:	29 c7                	sub    %eax,%edi
80101a6f:	b8 1f 85 eb 51       	mov    $0x51eb851f,%eax
80101a74:	f7 e6                	mul    %esi
80101a76:	89 fb                	mov    %edi,%ebx
80101a78:	c1 ea 05             	shr    $0x5,%edx
80101a7b:	83 ec 0c             	sub    $0xc,%esp
80101a7e:	51                   	push   %ecx
80101a7f:	53                   	push   %ebx
80101a80:	52                   	push   %edx
80101a81:	68 e4 96 10 80       	push   $0x801096e4
80101a86:	68 8f 96 10 80       	push   $0x8010968f
80101a8b:	e8 00 0a 00 00       	call   80102490 <cprintf>
  cprintf("LRU list unlinks: %d\n", bench_stats.lru_unlinks);
80101a90:	83 c4 18             	add    $0x18,%esp
80101a93:	ff 35 30 1f 11 80    	push   0x80111f30
80101a99:	68 00 97 10 80       	push   $0x80109700
80101a9e:	e8 ed 09 00 00       	call   80102490 <cprintf>
  cprintf("LRU list links: %d\n", bench_stats.lru_links);
80101aa3:	58                   	pop    %eax
80101aa4:	5a                   	pop    %edx
80101aa5:	ff 35 34 1f 11 80    	push   0x80111f34
80101aab:	68 16 97 10 80       	push   $0x80109716
80101ab0:	e8 db 09 00 00       	call   80102490 <cprintf>
  cprintf("LRU pointer writes: %d\n", bench_stats.lru_ptr_writes);
80101ab5:	59                   	pop    %ecx
80101ab6:	5b                   	pop    %ebx
80101ab7:	ff 35 38 1f 11 80    	push   0x80111f38
80101abd:	68 2a 97 10 80       	push   $0x8010972a
80101ac2:	e8 c9 09 00 00       	call   80102490 <cprintf>
  cprintf("Clock hand advances: %d\n", bench_stats.hand_adv);
80101ac7:	5e                   	pop    %esi
80101ac8:	5f                   	pop    %edi
80101ac9:	ff 35 3c 1f 11 80    	push   0x80111f3c
80101acf:	68 42 97 10 80       	push   $0x80109742
80101ad4:	e8 b7 09 00 00       	call   80102490 <cprintf>
  cprintf("Clock reference-bit checks: %d\n", bench_stats.ref_checks);
80101ad9:	58                   	pop    %eax
80101ada:	5a                   	pop    %edx
80101adb:	ff 35 44 1f 11 80    	push   0x80111f44
80101ae1:	68 5c a1 10 80       	push   $0x8010a15c
80101ae6:	e8 a5 09 00 00       	call   80102490 <cprintf>
  cprintf("Clock reference-bit clears: %d\n", bench_stats.ref_clears);
80101aeb:	59                   	pop    %ecx
80101aec:	5b                   	pop    %ebx
80101aed:	ff 35 48 1f 11 80    	push   0x80111f48
80101af3:	68 7c a1 10 80       	push   $0x8010a17c
80101af8:	e8 93 09 00 00       	call   80102490 <cprintf>
  cprintf("Clock second-chance events: %d\n", bench_stats.second_chances);
80101afd:	5e                   	pop    %esi
80101afe:	5f                   	pop    %edi
80101aff:	ff 35 4c 1f 11 80    	push   0x80111f4c
80101b05:	68 9c a1 10 80       	push   $0x8010a19c
80101b0a:	e8 81 09 00 00       	call   80102490 <cprintf>
  cprintf("Clock reference-bit sets (hit): %d\n", bench_stats.ref_sets_hit);
80101b0f:	58                   	pop    %eax
80101b10:	5a                   	pop    %edx
80101b11:	ff 35 50 1f 11 80    	push   0x80111f50
80101b17:	68 bc a1 10 80       	push   $0x8010a1bc
80101b1c:	e8 6f 09 00 00       	call   80102490 <cprintf>
  cprintf("Clock reference-bit sets (load): %d\n", bench_stats.ref_sets_load);
80101b21:	59                   	pop    %ecx
80101b22:	5b                   	pop    %ebx
80101b23:	ff 35 54 1f 11 80    	push   0x80111f54
80101b29:	68 e0 a1 10 80       	push   $0x8010a1e0
80101b2e:	e8 5d 09 00 00       	call   80102490 <cprintf>
  cprintf("Clock hand writes: %d\n", bench_stats.hand_writes);
80101b33:	5e                   	pop    %esi
80101b34:	5f                   	pop    %edi
80101b35:	ff 35 40 1f 11 80    	push   0x80111f40
80101b3b:	68 5b 97 10 80       	push   $0x8010975b
80101b40:	e8 4b 09 00 00       	call   80102490 <cprintf>
  cprintf("Replacement bookkeeping writes: %d\n", repl_writes);
80101b45:	58                   	pop    %eax
80101b46:	5a                   	pop    %edx
80101b47:	ff 75 d8             	push   -0x28(%ebp)
80101b4a:	68 08 a2 10 80       	push   $0x8010a208
80101b4f:	e8 3c 09 00 00       	call   80102490 <cprintf>
  cprintf("Policy state reads (evolved only): %d\n", bench_stats.pol_reads);
80101b54:	59                   	pop    %ecx
80101b55:	5b                   	pop    %ebx
80101b56:	ff 35 58 1f 11 80    	push   0x80111f58
80101b5c:	68 2c a2 10 80       	push   $0x8010a22c
80101b61:	e8 2a 09 00 00       	call   80102490 <cprintf>
  cprintf("Policy state writes (evolved only): %d\n", bench_stats.pol_writes);
80101b66:	5e                   	pop    %esi
80101b67:	5f                   	pop    %edi
80101b68:	ff 35 5c 1f 11 80    	push   0x80111f5c
80101b6e:	68 54 a2 10 80       	push   $0x8010a254
80101b73:	e8 18 09 00 00       	call   80102490 <cprintf>

  cprintf("-- 4. Modeled total cost (us) --\n");
80101b78:	c7 04 24 7c a2 10 80 	movl   $0x8010a27c,(%esp)
80101b7f:	e8 0c 09 00 00       	call   80102490 <cprintf>
  cprintf("I/O cost (misses): %d\n", io_us);
80101b84:	58                   	pop    %eax
80101b85:	5a                   	pop    %edx
80101b86:	ff 75 e4             	push   -0x1c(%ebp)
80101b89:	68 72 97 10 80       	push   $0x80109772
80101b8e:	e8 fd 08 00 00       	call   80102490 <cprintf>
  cprintf("Hit cost: %d\n", hit_us);
80101b93:	59                   	pop    %ecx
80101b94:	5b                   	pop    %ebx
80101b95:	ff 75 e0             	push   -0x20(%ebp)
80101b98:	68 89 97 10 80       	push   $0x80109789
80101b9d:	e8 ee 08 00 00       	call   80102490 <cprintf>
  cprintf("Lookup cost: %d\n", lookup_us);
80101ba2:	5e                   	pop    %esi
80101ba3:	5f                   	pop    %edi
80101ba4:	8b 7d d4             	mov    -0x2c(%ebp),%edi
80101ba7:	57                   	push   %edi
80101ba8:	68 97 97 10 80       	push   $0x80109797
80101bad:	e8 de 08 00 00       	call   80102490 <cprintf>
  cprintf("Replacement cost: %d\n", repl_us);
80101bb2:	8b 75 d0             	mov    -0x30(%ebp),%esi
80101bb5:	58                   	pop    %eax
80101bb6:	5a                   	pop    %edx
80101bb7:	56                   	push   %esi
80101bb8:	68 a8 97 10 80       	push   $0x801097a8
80101bbd:	e8 ce 08 00 00       	call   80102490 <cprintf>
  cprintf("Management cost (lookup+replacement): %d\n", lookup_us + repl_us);
80101bc2:	8d 04 37             	lea    (%edi,%esi,1),%eax
80101bc5:	59                   	pop    %ecx
80101bc6:	5b                   	pop    %ebx
80101bc7:	50                   	push   %eax
80101bc8:	68 a0 a2 10 80       	push   $0x8010a2a0
80101bcd:	e8 be 08 00 00       	call   80102490 <cprintf>
  cprintf("Total modeled cost: %d\n", delay_us);
80101bd2:	8b 5d cc             	mov    -0x34(%ebp),%ebx
80101bd5:	58                   	pop    %eax
80101bd6:	5a                   	pop    %edx
80101bd7:	53                   	push   %ebx
80101bd8:	68 be 97 10 80       	push   $0x801097be
80101bdd:	e8 ae 08 00 00       	call   80102490 <cprintf>
  cprintf("Delay: %d timer ticks (deterministic model)\n", ticks_model);
80101be2:	59                   	pop    %ecx
80101be3:	58                   	pop    %eax
80101be4:	ff 75 c8             	push   -0x38(%ebp)
80101be7:	68 cc a2 10 80       	push   $0x8010a2cc
80101bec:	e8 9f 08 00 00       	call   80102490 <cprintf>
  cprintf("Wall-clock ticks (informational, varies): %d\n", wall_ticks);
80101bf1:	58                   	pop    %eax
80101bf2:	5a                   	pop    %edx
80101bf3:	ff 75 dc             	push   -0x24(%ebp)
80101bf6:	68 fc a2 10 80       	push   $0x8010a2fc
80101bfb:	e8 90 08 00 00       	call   80102490 <cprintf>

  cprintf("CSVH,policy,lookup,nbuf,workload,scan,hot,interval,passes,rounds,requests,hits,misses,hot_req,hot_hits,ws_probes,ws_res,lookup_insp,vic_searches,vic_insp,lru_unlink,lru_link,lru_ptrw,hand_adv,ref_checks,ref_clears,second_chances,ref_set_hit,ref_set_load,hand_writes,hot_evict,io_us,hit_us,lookup_us,repl_us,total_us,seqhash,mem_total,mem_policy,mem_lookup,pol_reads,pol_writes\n");
80101c00:	c7 04 24 2c a3 10 80 	movl   $0x8010a32c,(%esp)
80101c07:	e8 84 08 00 00       	call   80102490 <cprintf>
  cprintf("CSV,%s,%s,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%x,%d,%d,%d,%d,%d\n",
80101c0c:	59                   	pop    %ecx
80101c0d:	58                   	pop    %eax
80101c0e:	ff 35 5c 1f 11 80    	push   0x80111f5c
80101c14:	ff 35 58 1f 11 80    	push   0x80111f58
80101c1a:	6a 00                	push   $0x0
80101c1c:	6a 04                	push   $0x4
80101c1e:	68 5c 49 00 00       	push   $0x495c
80101c23:	ff 35 a8 1e 11 80    	push   0x80111ea8
80101c29:	53                   	push   %ebx
80101c2a:	56                   	push   %esi
80101c2b:	57                   	push   %edi
80101c2c:	ff 75 e0             	push   -0x20(%ebp)
80101c2f:	ff 75 e4             	push   -0x1c(%ebp)
80101c32:	ff 35 2c 1f 11 80    	push   0x80111f2c
80101c38:	ff 35 40 1f 11 80    	push   0x80111f40
80101c3e:	ff 35 54 1f 11 80    	push   0x80111f54
80101c44:	ff 35 50 1f 11 80    	push   0x80111f50
80101c4a:	ff 35 4c 1f 11 80    	push   0x80111f4c
80101c50:	ff 35 48 1f 11 80    	push   0x80111f48
80101c56:	ff 35 44 1f 11 80    	push   0x80111f44
80101c5c:	ff 35 3c 1f 11 80    	push   0x80111f3c
80101c62:	ff 35 38 1f 11 80    	push   0x80111f38
80101c68:	ff 35 34 1f 11 80    	push   0x80111f34
80101c6e:	ff 35 30 1f 11 80    	push   0x80111f30
80101c74:	ff 35 28 1f 11 80    	push   0x80111f28
80101c7a:	ff 35 24 1f 11 80    	push   0x80111f24
80101c80:	ff 35 20 1f 11 80    	push   0x80111f20
80101c86:	ff 35 1c 1f 11 80    	push   0x80111f1c
80101c8c:	ff 35 18 1f 11 80    	push   0x80111f18
80101c92:	ff 35 14 1f 11 80    	push   0x80111f14
80101c98:	ff 35 10 1f 11 80    	push   0x80111f10
80101c9e:	ff 35 08 1f 11 80    	push   0x80111f08
80101ca4:	ff 35 04 1f 11 80    	push   0x80111f04
80101caa:	ff 35 00 1f 11 80    	push   0x80111f00
80101cb0:	ff 75 1c             	push   0x1c(%ebp)
80101cb3:	ff 75 18             	push   0x18(%ebp)
80101cb6:	ff 75 14             	push   0x14(%ebp)
80101cb9:	ff 75 10             	push   0x10(%ebp)
80101cbc:	ff 75 0c             	push   0xc(%ebp)
80101cbf:	ff 75 08             	push   0x8(%ebp)
80101cc2:	6a 1e                	push   $0x1e
80101cc4:	68 0b 95 10 80       	push   $0x8010950b
80101cc9:	68 d6 97 10 80       	push   $0x801097d6
80101cce:	68 a8 a4 10 80       	push   $0x8010a4a8
80101cd3:	e8 b8 07 00 00       	call   80102490 <cprintf>
          bench_stats.second_chances, bench_stats.ref_sets_hit, bench_stats.ref_sets_load,
          bench_stats.hand_writes, bench_stats.hot_evictions,
          io_us, hit_us, lookup_us, repl_us, delay_us, bench_seq_hash,
          mem_total, mem_policy, mem_lookup, bench_stats.pol_reads, bench_stats.pol_writes);

  if(workload == W_TOY)
80101cd8:	8b 45 08             	mov    0x8(%ebp),%eax
80101cdb:	81 c4 b0 00 00 00    	add    $0xb0,%esp
80101ce1:	85 c0                	test   %eax,%eax
80101ce3:	74 6b                	je     80101d50 <bcache_bench+0xb10>
    toy_verify();
  cprintf("Verification: all invariants and counter checks PASSED\n");
80101ce5:	83 ec 0c             	sub    $0xc,%esp
80101ce8:	68 04 a6 10 80       	push   $0x8010a604
80101ced:	e8 9e 07 00 00       	call   80102490 <cprintf>
  cprintf("==================================\n");
80101cf2:	c7 04 24 3c a6 10 80 	movl   $0x8010a63c,(%esp)
80101cf9:	e8 92 07 00 00       	call   80102490 <cprintf>
  return 0;
80101cfe:	83 c4 10             	add    $0x10,%esp
80101d01:	31 c0                	xor    %eax,%eax
}
80101d03:	8d 65 f4             	lea    -0xc(%ebp),%esp
80101d06:	5b                   	pop    %ebx
80101d07:	5e                   	pop    %esi
80101d08:	5f                   	pop    %edi
80101d09:	5d                   	pop    %ebp
80101d0a:	c3                   	ret
80101d0b:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
80101d10:	31 d2                	xor    %edx,%edx
80101d12:	31 db                	xor    %ebx,%ebx
80101d14:	e9 c2 fc ff ff       	jmp    801019db <bcache_bench+0x79b>
80101d19:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
80101d20:	31 d2                	xor    %edx,%edx
80101d22:	31 db                	xor    %ebx,%ebx
80101d24:	e9 52 fd ff ff       	jmp    80101a7b <bcache_bench+0x83b>
80101d29:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
    cprintf("--- trace (first %d requests; H = hot-set block) ---\n", trace);
80101d30:	83 ec 08             	sub    $0x8,%esp
80101d33:	57                   	push   %edi
80101d34:	68 9c 9d 10 80       	push   $0x80109d9c
80101d39:	e8 52 07 00 00       	call   80102490 <cprintf>
80101d3e:	83 c4 10             	add    $0x10,%esp
80101d41:	e9 95 f7 ff ff       	jmp    801014db <bcache_bench+0x29b>
80101d46:	66 90                	xchg   %ax,%ax
80101d48:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80101d4f:	00 
  if(bench_cold_pinned){
80101d50:	8b 3d 9c 1e 11 80    	mov    0x80111e9c,%edi
80101d56:	85 ff                	test   %edi,%edi
80101d58:	0f 85 a1 00 00 00    	jne    80101dff <bcache_bench+0xbbf>
  cprintf("TOY: T resident=%d (expect %d), T+1 resident=%d (expect %d)\n",
80101d5e:	83 ec 0c             	sub    $0xc,%esp
80101d61:	6a 01                	push   $0x1
80101d63:	ff 35 84 1e 11 80    	push   0x80111e84
80101d69:	6a 00                	push   $0x0
80101d6b:	ff 35 88 1e 11 80    	push   0x80111e88
80101d71:	68 58 a5 10 80       	push   $0x8010a558
80101d76:	e8 15 07 00 00       	call   80102490 <cprintf>
  cprintf("TOY: victim search inspected %d (expect %d), second chances %d (expect %d)\n",
80101d7b:	83 c4 14             	add    $0x14,%esp
80101d7e:	6a 1e                	push   $0x1e
80101d80:	ff 35 7c 1e 11 80    	push   0x80111e7c
80101d86:	6a 1f                	push   $0x1f
80101d88:	ff 35 80 1e 11 80    	push   0x80111e80
80101d8e:	68 98 a5 10 80       	push   $0x8010a598
80101d93:	e8 f8 06 00 00       	call   80102490 <cprintf>
  cprintf("TOY: hits %d (expect %d)\n", bench_stats.hits, e_hits);
80101d98:	83 c4 1c             	add    $0x1c,%esp
80101d9b:	6a 01                	push   $0x1
80101d9d:	ff 35 04 1f 11 80    	push   0x80111f04
80101da3:	68 dc 97 10 80       	push   $0x801097dc
80101da8:	e8 e3 06 00 00       	call   80102490 <cprintf>
  BCHK(toy_r0 == e_r0 && toy_r1 == e_r1, "toy: wrong victim");
80101dad:	8b 35 88 1e 11 80    	mov    0x80111e88,%esi
80101db3:	83 c4 10             	add    $0x10,%esp
80101db6:	85 f6                	test   %esi,%esi
80101db8:	75 64                	jne    80101e1e <bcache_bench+0xbde>
80101dba:	83 3d 84 1e 11 80 01 	cmpl   $0x1,0x80111e84
80101dc1:	75 5b                	jne    80101e1e <bcache_bench+0xbde>
  BCHK(toy_insp == e_insp, "toy: wrong inspection count");
80101dc3:	83 3d 80 1e 11 80 1f 	cmpl   $0x1f,0x80111e80
80101dca:	0f 85 59 02 00 00    	jne    80102029 <bcache_bench+0xde9>
  BCHK(toy_chances == e_chances, "toy: wrong second-chance count");
80101dd0:	83 3d 7c 1e 11 80 1e 	cmpl   $0x1e,0x80111e7c
80101dd7:	0f 85 2f 02 00 00    	jne    8010200c <bcache_bench+0xdcc>
  BCHK(bench_stats.hits == e_hits, "toy: wrong hit count");
80101ddd:	83 3d 04 1f 11 80 01 	cmpl   $0x1,0x80111f04
80101de4:	0f 85 05 02 00 00    	jne    80101fef <bcache_bench+0xdaf>
  cprintf("TOY CHECK: PASS\n");
80101dea:	83 ec 0c             	sub    $0xc,%esp
80101ded:	68 39 98 10 80       	push   $0x80109839
80101df2:	e8 99 06 00 00       	call   80102490 <cprintf>
80101df7:	83 c4 10             	add    $0x10,%esp
80101dfa:	e9 e6 fe ff ff       	jmp    80101ce5 <bcache_bench+0xaa5>
    cprintf("TOY: skipped (pinned/dirty buffers at start)\n");
80101dff:	83 ec 0c             	sub    $0xc,%esp
80101e02:	68 28 a5 10 80       	push   $0x8010a528
80101e07:	e8 84 06 00 00       	call   80102490 <cprintf>
    return;
80101e0c:	83 c4 10             	add    $0x10,%esp
80101e0f:	e9 d1 fe ff ff       	jmp    80101ce5 <bcache_bench+0xaa5>
    return -1;
80101e14:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80101e19:	e9 e5 fe ff ff       	jmp    80101d03 <bcache_bench+0xac3>
  BCHK(toy_r0 == e_r0 && toy_r1 == e_r1, "toy: wrong victim");
80101e1e:	53                   	push   %ebx
80101e1f:	53                   	push   %ebx
80101e20:	68 f6 97 10 80       	push   $0x801097f6
80101e25:	68 98 92 10 80       	push   $0x80109298
80101e2a:	e8 61 06 00 00       	call   80102490 <cprintf>
80101e2f:	c7 04 24 b1 92 10 80 	movl   $0x801092b1,(%esp)
80101e36:	e8 25 03 00 00       	call   80102160 <panic>
  BCHK(bench_stats.hand_writes == bench_stats.victim_searches, "hand writes != searches");
80101e3b:	56                   	push   %esi
80101e3c:	56                   	push   %esi
80101e3d:	68 d6 94 10 80       	push   $0x801094d6
80101e42:	68 98 92 10 80       	push   $0x80109298
80101e47:	e8 44 06 00 00       	call   80102490 <cprintf>
80101e4c:	c7 04 24 b1 92 10 80 	movl   $0x801092b1,(%esp)
80101e53:	e8 08 03 00 00       	call   80102160 <panic>
  BCHK(bench_stats.hand_adv == bench_stats.victim_insp, "hand advances != victim inspections");
80101e58:	57                   	push   %edi
80101e59:	57                   	push   %edi
80101e5a:	68 34 9e 10 80       	push   $0x80109e34
80101e5f:	68 98 92 10 80       	push   $0x80109298
80101e64:	e8 27 06 00 00       	call   80102490 <cprintf>
80101e69:	c7 04 24 b1 92 10 80 	movl   $0x801092b1,(%esp)
80101e70:	e8 eb 02 00 00       	call   80102160 <panic>
  BCHK(bench_stats.ref_clears <= bench_stats.ref_checks, "ref clears > ref checks");
80101e75:	50                   	push   %eax
80101e76:	50                   	push   %eax
80101e77:	68 be 94 10 80       	push   $0x801094be
80101e7c:	68 98 92 10 80       	push   $0x80109298
80101e81:	e8 0a 06 00 00       	call   80102490 <cprintf>
80101e86:	c7 04 24 b1 92 10 80 	movl   $0x801092b1,(%esp)
80101e8d:	e8 ce 02 00 00       	call   80102160 <panic>
  BCHK(bench_stats.second_chances == bench_stats.ref_clears, "second chances != ref clears");
80101e92:	50                   	push   %eax
80101e93:	50                   	push   %eax
80101e94:	68 a1 94 10 80       	push   $0x801094a1
80101e99:	68 98 92 10 80       	push   $0x80109298
80101e9e:	e8 ed 05 00 00       	call   80102490 <cprintf>
80101ea3:	c7 04 24 b1 92 10 80 	movl   $0x801092b1,(%esp)
80101eaa:	e8 b1 02 00 00       	call   80102160 <panic>
  BCHK(bench_stats.ws_resident <= bench_stats.ws_probes, "retention counters");
80101eaf:	50                   	push   %eax
80101eb0:	50                   	push   %eax
80101eb1:	68 8e 94 10 80       	push   $0x8010948e
80101eb6:	68 98 92 10 80       	push   $0x80109298
80101ebb:	e8 d0 05 00 00       	call   80102490 <cprintf>
80101ec0:	c7 04 24 b1 92 10 80 	movl   $0x801092b1,(%esp)
80101ec7:	e8 94 02 00 00       	call   80102160 <panic>
  BCHK(bench_stats.hot_hits <= bench_stats.hot_requests, "hot hits > hot requests");
80101ecc:	50                   	push   %eax
80101ecd:	50                   	push   %eax
80101ece:	68 76 94 10 80       	push   $0x80109476
80101ed3:	68 98 92 10 80       	push   $0x80109298
80101ed8:	e8 b3 05 00 00       	call   80102490 <cprintf>
80101edd:	c7 04 24 b1 92 10 80 	movl   $0x801092b1,(%esp)
80101ee4:	e8 77 02 00 00       	call   80102160 <panic>
  BCHK(bench_stats.victim_insp >= bench_stats.victim_searches, "victim_insp too small");
80101ee9:	50                   	push   %eax
80101eea:	50                   	push   %eax
80101eeb:	68 60 94 10 80       	push   $0x80109460
80101ef0:	68 98 92 10 80       	push   $0x80109298
80101ef5:	e8 96 05 00 00       	call   80102490 <cprintf>
80101efa:	c7 04 24 b1 92 10 80 	movl   $0x801092b1,(%esp)
80101f01:	e8 5a 02 00 00       	call   80102160 <panic>
  BCHK(bench_stats.victim_searches == bench_stats.misses, "victim searches != misses");
80101f06:	52                   	push   %edx
80101f07:	52                   	push   %edx
80101f08:	68 46 94 10 80       	push   $0x80109446
80101f0d:	68 98 92 10 80       	push   $0x80109298
80101f12:	e8 79 05 00 00       	call   80102490 <cprintf>
80101f17:	c7 04 24 b1 92 10 80 	movl   $0x801092b1,(%esp)
80101f1e:	e8 3d 02 00 00       	call   80102160 <panic>
  BCHK(bench_stats.disk_reads == bench_stats.misses, "disk_reads != misses");
80101f23:	51                   	push   %ecx
80101f24:	51                   	push   %ecx
80101f25:	68 31 94 10 80       	push   $0x80109431
80101f2a:	68 98 92 10 80       	push   $0x80109298
80101f2f:	e8 5c 05 00 00       	call   80102490 <cprintf>
80101f34:	c7 04 24 b1 92 10 80 	movl   $0x801092b1,(%esp)
80101f3b:	e8 20 02 00 00       	call   80102160 <panic>
  BCHK(bench_req_total == exp_req && bench_seq_hash == exp_hash,
80101f40:	53                   	push   %ebx
80101f41:	53                   	push   %ebx
80101f42:	68 fc 9d 10 80       	push   $0x80109dfc
80101f47:	68 98 92 10 80       	push   $0x80109298
80101f4c:	e8 3f 05 00 00       	call   80102490 <cprintf>
80101f51:	c7 04 24 b1 92 10 80 	movl   $0x801092b1,(%esp)
80101f58:	e8 03 02 00 00       	call   80102160 <panic>
  BCHK(bench_stats.requests == bench_req_total, "cache and driver disagree on requests");
80101f5d:	56                   	push   %esi
80101f5e:	56                   	push   %esi
80101f5f:	68 d4 9d 10 80       	push   $0x80109dd4
80101f64:	68 98 92 10 80       	push   $0x80109298
80101f69:	e8 22 05 00 00       	call   80102490 <cprintf>
80101f6e:	c7 04 24 b1 92 10 80 	movl   $0x801092b1,(%esp)
80101f75:	e8 e6 01 00 00       	call   80102160 <panic>
  BCHK(bench_stats.hits + bench_stats.misses == bench_stats.requests,
80101f7a:	57                   	push   %edi
80101f7b:	57                   	push   %edi
80101f7c:	68 17 94 10 80       	push   $0x80109417
80101f81:	68 98 92 10 80       	push   $0x80109298
80101f86:	e8 05 05 00 00       	call   80102490 <cprintf>
80101f8b:	c7 04 24 b1 92 10 80 	movl   $0x801092b1,(%esp)
80101f92:	e8 c9 01 00 00       	call   80102160 <panic>
  BCHK(bench_stats.lru_unlinks == 0 && bench_stats.lru_links == 0 &&
80101f97:	83 ec 08             	sub    $0x8,%esp
80101f9a:	68 58 9e 10 80       	push   $0x80109e58
80101f9f:	68 98 92 10 80       	push   $0x80109298
80101fa4:	e8 e7 04 00 00       	call   80102490 <cprintf>
80101fa9:	c7 04 24 b1 92 10 80 	movl   $0x801092b1,(%esp)
80101fb0:	e8 ab 01 00 00       	call   80102160 <panic>
  BCHK(bench_stats.ref_sets_hit == bench_stats.hits, "ref sets != hits");
80101fb5:	53                   	push   %ebx
80101fb6:	53                   	push   %ebx
80101fb7:	68 ee 94 10 80       	push   $0x801094ee
80101fbc:	68 98 92 10 80       	push   $0x80109298
80101fc1:	e8 ca 04 00 00       	call   80102490 <cprintf>
80101fc6:	c7 04 24 b1 92 10 80 	movl   $0x801092b1,(%esp)
80101fcd:	e8 8e 01 00 00       	call   80102160 <panic>
  BCHK(bench_stats.pol_reads == 0 && bench_stats.pol_writes == 0, "policy counters nonzero under Clock");
80101fd2:	51                   	push   %ecx
80101fd3:	51                   	push   %ecx
80101fd4:	68 7c 9e 10 80       	push   $0x80109e7c
80101fd9:	68 98 92 10 80       	push   $0x80109298
80101fde:	e8 ad 04 00 00       	call   80102490 <cprintf>
80101fe3:	c7 04 24 b1 92 10 80 	movl   $0x801092b1,(%esp)
80101fea:	e8 71 01 00 00       	call   80102160 <panic>
  BCHK(bench_stats.hits == e_hits, "toy: wrong hit count");
80101fef:	50                   	push   %eax
80101ff0:	50                   	push   %eax
80101ff1:	68 24 98 10 80       	push   $0x80109824
80101ff6:	68 98 92 10 80       	push   $0x80109298
80101ffb:	e8 90 04 00 00       	call   80102490 <cprintf>
80102000:	c7 04 24 b1 92 10 80 	movl   $0x801092b1,(%esp)
80102007:	e8 54 01 00 00       	call   80102160 <panic>
  BCHK(toy_chances == e_chances, "toy: wrong second-chance count");
8010200c:	52                   	push   %edx
8010200d:	52                   	push   %edx
8010200e:	68 e4 a5 10 80       	push   $0x8010a5e4
80102013:	68 98 92 10 80       	push   $0x80109298
80102018:	e8 73 04 00 00       	call   80102490 <cprintf>
8010201d:	c7 04 24 b1 92 10 80 	movl   $0x801092b1,(%esp)
80102024:	e8 37 01 00 00       	call   80102160 <panic>
  BCHK(toy_insp == e_insp, "toy: wrong inspection count");
80102029:	51                   	push   %ecx
8010202a:	51                   	push   %ecx
8010202b:	68 08 98 10 80       	push   $0x80109808
80102030:	68 98 92 10 80       	push   $0x80109298
80102035:	e8 56 04 00 00       	call   80102490 <cprintf>
8010203a:	c7 04 24 b1 92 10 80 	movl   $0x801092b1,(%esp)
80102041:	e8 1a 01 00 00       	call   80102160 <panic>
80102046:	66 90                	xchg   %ax,%ax
80102048:	66 90                	xchg   %ax,%ax
8010204a:	66 90                	xchg   %ax,%ax
8010204c:	66 90                	xchg   %ax,%ax
8010204e:	66 90                	xchg   %ax,%ax
80102050:	66 90                	xchg   %ax,%ax
80102052:	66 90                	xchg   %ax,%ax
80102054:	66 90                	xchg   %ax,%ax
80102056:	66 90                	xchg   %ax,%ax
80102058:	66 90                	xchg   %ax,%ax
8010205a:	66 90                	xchg   %ax,%ax
8010205c:	66 90                	xchg   %ax,%ax
8010205e:	66 90                	xchg   %ax,%ax

80102060 <consoleread>:
  }
}

int
consoleread(struct inode *ip, char *dst, int n)
{
80102060:	55                   	push   %ebp
80102061:	89 e5                	mov    %esp,%ebp
80102063:	57                   	push   %edi
80102064:	56                   	push   %esi
80102065:	53                   	push   %ebx
80102066:	83 ec 18             	sub    $0x18,%esp
80102069:	8b 5d 10             	mov    0x10(%ebp),%ebx
8010206c:	8b 75 0c             	mov    0xc(%ebp),%esi
  uint target;
  int c;

  iunlock(ip);
8010206f:	ff 75 08             	push   0x8(%ebp)
  target = n;
80102072:	89 df                	mov    %ebx,%edi
  iunlock(ip);
80102074:	e8 97 16 00 00       	call   80103710 <iunlock>
  acquire(&cons.lock);
80102079:	c7 04 24 00 20 11 80 	movl   $0x80112000,(%esp)
80102080:	e8 3b 45 00 00       	call   801065c0 <acquire>
  while(n > 0){
80102085:	83 c4 10             	add    $0x10,%esp
80102088:	85 db                	test   %ebx,%ebx
8010208a:	0f 8e 94 00 00 00    	jle    80102124 <consoleread+0xc4>
    while(input.r == input.w){
80102090:	a1 e0 1f 11 80       	mov    0x80111fe0,%eax
80102095:	39 05 e4 1f 11 80    	cmp    %eax,0x80111fe4
8010209b:	74 25                	je     801020c2 <consoleread+0x62>
8010209d:	eb 59                	jmp    801020f8 <consoleread+0x98>
8010209f:	90                   	nop
      if(myproc()->killed){
        release(&cons.lock);
        ilock(ip);
        return -1;
      }
      sleep(&input.r, &cons.lock);
801020a0:	83 ec 08             	sub    $0x8,%esp
801020a3:	68 00 20 11 80       	push   $0x80112000
801020a8:	68 e0 1f 11 80       	push   $0x80111fe0
801020ad:	e8 4e 3f 00 00       	call   80106000 <sleep>
    while(input.r == input.w){
801020b2:	a1 e0 1f 11 80       	mov    0x80111fe0,%eax
801020b7:	83 c4 10             	add    $0x10,%esp
801020ba:	3b 05 e4 1f 11 80    	cmp    0x80111fe4,%eax
801020c0:	75 36                	jne    801020f8 <consoleread+0x98>
      if(myproc()->killed){
801020c2:	e8 59 38 00 00       	call   80105920 <myproc>
801020c7:	8b 48 24             	mov    0x24(%eax),%ecx
801020ca:	85 c9                	test   %ecx,%ecx
801020cc:	74 d2                	je     801020a0 <consoleread+0x40>
        release(&cons.lock);
801020ce:	83 ec 0c             	sub    $0xc,%esp
801020d1:	68 00 20 11 80       	push   $0x80112000
801020d6:	e8 85 44 00 00       	call   80106560 <release>
        ilock(ip);
801020db:	5a                   	pop    %edx
801020dc:	ff 75 08             	push   0x8(%ebp)
801020df:	e8 4c 15 00 00       	call   80103630 <ilock>
        return -1;
801020e4:	83 c4 10             	add    $0x10,%esp
  }
  release(&cons.lock);
  ilock(ip);

  return target - n;
}
801020e7:	8d 65 f4             	lea    -0xc(%ebp),%esp
        return -1;
801020ea:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
801020ef:	5b                   	pop    %ebx
801020f0:	5e                   	pop    %esi
801020f1:	5f                   	pop    %edi
801020f2:	5d                   	pop    %ebp
801020f3:	c3                   	ret
801020f4:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
    c = input.buf[input.r++ % INPUT_BUF];
801020f8:	8d 50 01             	lea    0x1(%eax),%edx
801020fb:	89 15 e0 1f 11 80    	mov    %edx,0x80111fe0
80102101:	89 c2                	mov    %eax,%edx
80102103:	83 e2 7f             	and    $0x7f,%edx
80102106:	0f be 8a 60 1f 11 80 	movsbl -0x7feee0a0(%edx),%ecx
    if(c == C('D')){  // EOF
8010210d:	80 f9 04             	cmp    $0x4,%cl
80102110:	74 37                	je     80102149 <consoleread+0xe9>
    *dst++ = c;
80102112:	83 c6 01             	add    $0x1,%esi
    --n;
80102115:	83 eb 01             	sub    $0x1,%ebx
    *dst++ = c;
80102118:	88 4e ff             	mov    %cl,-0x1(%esi)
    if(c == '\n')
8010211b:	83 f9 0a             	cmp    $0xa,%ecx
8010211e:	0f 85 64 ff ff ff    	jne    80102088 <consoleread+0x28>
  release(&cons.lock);
80102124:	83 ec 0c             	sub    $0xc,%esp
80102127:	68 00 20 11 80       	push   $0x80112000
8010212c:	e8 2f 44 00 00       	call   80106560 <release>
  ilock(ip);
80102131:	58                   	pop    %eax
80102132:	ff 75 08             	push   0x8(%ebp)
80102135:	e8 f6 14 00 00       	call   80103630 <ilock>
  return target - n;
8010213a:	89 f8                	mov    %edi,%eax
8010213c:	83 c4 10             	add    $0x10,%esp
}
8010213f:	8d 65 f4             	lea    -0xc(%ebp),%esp
  return target - n;
80102142:	29 d8                	sub    %ebx,%eax
}
80102144:	5b                   	pop    %ebx
80102145:	5e                   	pop    %esi
80102146:	5f                   	pop    %edi
80102147:	5d                   	pop    %ebp
80102148:	c3                   	ret
      if(n < target){
80102149:	39 fb                	cmp    %edi,%ebx
8010214b:	73 d7                	jae    80102124 <consoleread+0xc4>
        input.r--;
8010214d:	a3 e0 1f 11 80       	mov    %eax,0x80111fe0
80102152:	eb d0                	jmp    80102124 <consoleread+0xc4>
80102154:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
80102158:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010215f:	00 

80102160 <panic>:
{
80102160:	55                   	push   %ebp
80102161:	89 e5                	mov    %esp,%ebp
80102163:	53                   	push   %ebx
80102164:	83 ec 34             	sub    $0x34,%esp
}

static inline void
cli(void)
{
  asm volatile("cli");
80102167:	fa                   	cli
  cons.locking = 0;
80102168:	c7 05 34 20 11 80 00 	movl   $0x0,0x80112034
8010216f:	00 00 00 
  getcallerpcs(&s, pcs);
80102172:	8d 5d d0             	lea    -0x30(%ebp),%ebx
  cprintf("lapicid %d: panic: ", lapicid());
80102175:	e8 46 26 00 00       	call   801047c0 <lapicid>
8010217a:	83 ec 08             	sub    $0x8,%esp
8010217d:	50                   	push   %eax
8010217e:	68 4a 98 10 80       	push   $0x8010984a
80102183:	e8 08 03 00 00       	call   80102490 <cprintf>
  cprintf(s);
80102188:	58                   	pop    %eax
80102189:	ff 75 08             	push   0x8(%ebp)
8010218c:	e8 ff 02 00 00       	call   80102490 <cprintf>
  cprintf("\n");
80102191:	c7 04 24 9d 95 10 80 	movl   $0x8010959d,(%esp)
80102198:	e8 f3 02 00 00       	call   80102490 <cprintf>
  getcallerpcs(&s, pcs);
8010219d:	8d 45 08             	lea    0x8(%ebp),%eax
801021a0:	5a                   	pop    %edx
801021a1:	59                   	pop    %ecx
801021a2:	53                   	push   %ebx
801021a3:	50                   	push   %eax
801021a4:	e8 17 42 00 00       	call   801063c0 <getcallerpcs>
  for(i=0; i<10; i++)
801021a9:	83 c4 10             	add    $0x10,%esp
801021ac:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
    cprintf(" %p", pcs[i]);
801021b0:	83 ec 08             	sub    $0x8,%esp
801021b3:	ff 33                	push   (%ebx)
  for(i=0; i<10; i++)
801021b5:	83 c3 04             	add    $0x4,%ebx
    cprintf(" %p", pcs[i]);
801021b8:	68 5e 98 10 80       	push   $0x8010985e
801021bd:	e8 ce 02 00 00       	call   80102490 <cprintf>
  for(i=0; i<10; i++)
801021c2:	8d 45 f8             	lea    -0x8(%ebp),%eax
801021c5:	83 c4 10             	add    $0x10,%esp
801021c8:	39 c3                	cmp    %eax,%ebx
801021ca:	75 e4                	jne    801021b0 <panic+0x50>
  panicked = 1; // freeze other CPU
801021cc:	c7 05 38 20 11 80 01 	movl   $0x1,0x80112038
801021d3:	00 00 00 
  for(;;)
801021d6:	eb fe                	jmp    801021d6 <panic+0x76>
801021d8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801021df:	00 

801021e0 <consputc.part.0>:
consputc(int c)
801021e0:	55                   	push   %ebp
801021e1:	89 e5                	mov    %esp,%ebp
801021e3:	57                   	push   %edi
801021e4:	56                   	push   %esi
801021e5:	53                   	push   %ebx
801021e6:	83 ec 0c             	sub    $0xc,%esp
  if(c == BACKSPACE){
801021e9:	3d 00 01 00 00       	cmp    $0x100,%eax
801021ee:	0f 84 cc 00 00 00    	je     801022c0 <consputc.part.0+0xe0>
    uartputc(c);
801021f4:	83 ec 0c             	sub    $0xc,%esp
801021f7:	89 c3                	mov    %eax,%ebx
801021f9:	50                   	push   %eax
801021fa:	e8 e1 5b 00 00       	call   80107de0 <uartputc>
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
801021ff:	b8 0e 00 00 00       	mov    $0xe,%eax
80102204:	ba d4 03 00 00       	mov    $0x3d4,%edx
80102209:	ee                   	out    %al,(%dx)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
8010220a:	ba d5 03 00 00       	mov    $0x3d5,%edx
8010220f:	ec                   	in     (%dx),%al
  pos = inb(CRTPORT+1) << 8;
80102210:	0f b6 c8             	movzbl %al,%ecx
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
80102213:	ba d4 03 00 00       	mov    $0x3d4,%edx
80102218:	b8 0f 00 00 00       	mov    $0xf,%eax
8010221d:	c1 e1 08             	shl    $0x8,%ecx
80102220:	ee                   	out    %al,(%dx)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
80102221:	ba d5 03 00 00       	mov    $0x3d5,%edx
80102226:	ec                   	in     (%dx),%al
  pos |= inb(CRTPORT+1);
80102227:	0f b6 c0             	movzbl %al,%eax
  if(c == '\n')
8010222a:	83 c4 10             	add    $0x10,%esp
  pos |= inb(CRTPORT+1);
8010222d:	09 c8                	or     %ecx,%eax
  if(c == '\n')
8010222f:	83 fb 0a             	cmp    $0xa,%ebx
80102232:	75 74                	jne    801022a8 <consputc.part.0+0xc8>
    pos += 80 - pos%80;
80102234:	ba cd cc cc cc       	mov    $0xcccccccd,%edx
80102239:	f7 e2                	mul    %edx
8010223b:	c1 ea 06             	shr    $0x6,%edx
8010223e:	8d 04 92             	lea    (%edx,%edx,4),%eax
80102241:	c1 e0 04             	shl    $0x4,%eax
80102244:	8d 78 50             	lea    0x50(%eax),%edi
  if(pos < 0 || pos > 25*80)
80102247:	81 ff d0 07 00 00    	cmp    $0x7d0,%edi
8010224d:	0f 8f 23 01 00 00    	jg     80102376 <consputc.part.0+0x196>
  if((pos/80) >= 24){  // Scroll up.
80102253:	81 ff 7f 07 00 00    	cmp    $0x77f,%edi
80102259:	0f 8f c1 00 00 00    	jg     80102320 <consputc.part.0+0x140>
  outb(CRTPORT+1, pos>>8);
8010225f:	89 f8                	mov    %edi,%eax
  outb(CRTPORT+1, pos);
80102261:	89 fb                	mov    %edi,%ebx
  crt[pos] = ' ' | 0x0700;
80102263:	8d bc 3f 00 80 0b 80 	lea    -0x7ff48000(%edi,%edi,1),%edi
  outb(CRTPORT+1, pos>>8);
8010226a:	0f b6 f4             	movzbl %ah,%esi
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
8010226d:	b8 0e 00 00 00       	mov    $0xe,%eax
80102272:	ba d4 03 00 00       	mov    $0x3d4,%edx
80102277:	ee                   	out    %al,(%dx)
80102278:	ba d5 03 00 00       	mov    $0x3d5,%edx
8010227d:	89 f0                	mov    %esi,%eax
8010227f:	ee                   	out    %al,(%dx)
80102280:	b8 0f 00 00 00       	mov    $0xf,%eax
80102285:	ba d4 03 00 00       	mov    $0x3d4,%edx
8010228a:	ee                   	out    %al,(%dx)
8010228b:	ba d5 03 00 00       	mov    $0x3d5,%edx
80102290:	89 d8                	mov    %ebx,%eax
80102292:	ee                   	out    %al,(%dx)
  crt[pos] = ' ' | 0x0700;
80102293:	b8 20 07 00 00       	mov    $0x720,%eax
80102298:	66 89 07             	mov    %ax,(%edi)
}
8010229b:	8d 65 f4             	lea    -0xc(%ebp),%esp
8010229e:	5b                   	pop    %ebx
8010229f:	5e                   	pop    %esi
801022a0:	5f                   	pop    %edi
801022a1:	5d                   	pop    %ebp
801022a2:	c3                   	ret
801022a3:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
    crt[pos++] = (c&0xff) | 0x0700;  // black on white
801022a8:	0f b6 db             	movzbl %bl,%ebx
801022ab:	8d 78 01             	lea    0x1(%eax),%edi
801022ae:	80 cf 07             	or     $0x7,%bh
801022b1:	66 89 9c 00 00 80 0b 	mov    %bx,-0x7ff48000(%eax,%eax,1)
801022b8:	80 
801022b9:	eb 8c                	jmp    80102247 <consputc.part.0+0x67>
801022bb:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
    uartputc('\b'); uartputc(' '); uartputc('\b');
801022c0:	83 ec 0c             	sub    $0xc,%esp
801022c3:	6a 08                	push   $0x8
801022c5:	e8 16 5b 00 00       	call   80107de0 <uartputc>
801022ca:	c7 04 24 20 00 00 00 	movl   $0x20,(%esp)
801022d1:	e8 0a 5b 00 00       	call   80107de0 <uartputc>
801022d6:	c7 04 24 08 00 00 00 	movl   $0x8,(%esp)
801022dd:	e8 fe 5a 00 00       	call   80107de0 <uartputc>
801022e2:	b8 0e 00 00 00       	mov    $0xe,%eax
801022e7:	ba d4 03 00 00       	mov    $0x3d4,%edx
801022ec:	ee                   	out    %al,(%dx)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
801022ed:	ba d5 03 00 00       	mov    $0x3d5,%edx
801022f2:	ec                   	in     (%dx),%al
  pos = inb(CRTPORT+1) << 8;
801022f3:	0f b6 d8             	movzbl %al,%ebx
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
801022f6:	ba d4 03 00 00       	mov    $0x3d4,%edx
801022fb:	b8 0f 00 00 00       	mov    $0xf,%eax
80102300:	c1 e3 08             	shl    $0x8,%ebx
80102303:	ee                   	out    %al,(%dx)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
80102304:	ba d5 03 00 00       	mov    $0x3d5,%edx
80102309:	ec                   	in     (%dx),%al
  pos |= inb(CRTPORT+1);
8010230a:	0f b6 c8             	movzbl %al,%ecx
    if(pos > 0) --pos;
8010230d:	83 c4 10             	add    $0x10,%esp
80102310:	09 d9                	or     %ebx,%ecx
80102312:	74 54                	je     80102368 <consputc.part.0+0x188>
80102314:	8d 79 ff             	lea    -0x1(%ecx),%edi
80102317:	e9 2b ff ff ff       	jmp    80102247 <consputc.part.0+0x67>
8010231c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
    memmove(crt, crt+80, sizeof(crt[0])*23*80);
80102320:	83 ec 04             	sub    $0x4,%esp
    pos -= 80;
80102323:	8d 5f b0             	lea    -0x50(%edi),%ebx
    memset(crt+pos, 0, sizeof(crt[0])*(24*80 - pos));
80102326:	8d bc 3f 60 7f 0b 80 	lea    -0x7ff480a0(%edi,%edi,1),%edi
  outb(CRTPORT+1, pos);
8010232d:	be 07 00 00 00       	mov    $0x7,%esi
    memmove(crt, crt+80, sizeof(crt[0])*23*80);
80102332:	68 60 0e 00 00       	push   $0xe60
80102337:	68 a0 80 0b 80       	push   $0x800b80a0
8010233c:	68 00 80 0b 80       	push   $0x800b8000
80102341:	e8 2a 44 00 00       	call   80106770 <memmove>
    memset(crt+pos, 0, sizeof(crt[0])*(24*80 - pos));
80102346:	b8 80 07 00 00       	mov    $0x780,%eax
8010234b:	83 c4 0c             	add    $0xc,%esp
8010234e:	29 d8                	sub    %ebx,%eax
80102350:	01 c0                	add    %eax,%eax
80102352:	50                   	push   %eax
80102353:	6a 00                	push   $0x0
80102355:	57                   	push   %edi
80102356:	e8 85 43 00 00       	call   801066e0 <memset>
  outb(CRTPORT+1, pos);
8010235b:	83 c4 10             	add    $0x10,%esp
8010235e:	e9 0a ff ff ff       	jmp    8010226d <consputc.part.0+0x8d>
80102363:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
80102368:	bf 00 80 0b 80       	mov    $0x800b8000,%edi
8010236d:	31 db                	xor    %ebx,%ebx
8010236f:	31 f6                	xor    %esi,%esi
80102371:	e9 f7 fe ff ff       	jmp    8010226d <consputc.part.0+0x8d>
    panic("pos under/overflow");
80102376:	83 ec 0c             	sub    $0xc,%esp
80102379:	68 62 98 10 80       	push   $0x80109862
8010237e:	e8 dd fd ff ff       	call   80102160 <panic>
80102383:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
80102388:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010238f:	00 

80102390 <consolewrite>:

int
consolewrite(struct inode *ip, char *buf, int n)
{
80102390:	55                   	push   %ebp
80102391:	89 e5                	mov    %esp,%ebp
80102393:	57                   	push   %edi
80102394:	56                   	push   %esi
80102395:	53                   	push   %ebx
80102396:	83 ec 18             	sub    $0x18,%esp
80102399:	8b 75 10             	mov    0x10(%ebp),%esi
  int i;

  iunlock(ip);
8010239c:	ff 75 08             	push   0x8(%ebp)
8010239f:	e8 6c 13 00 00       	call   80103710 <iunlock>
  acquire(&cons.lock);
801023a4:	c7 04 24 00 20 11 80 	movl   $0x80112000,(%esp)
801023ab:	e8 10 42 00 00       	call   801065c0 <acquire>
  for(i = 0; i < n; i++)
801023b0:	83 c4 10             	add    $0x10,%esp
801023b3:	85 f6                	test   %esi,%esi
801023b5:	7e 28                	jle    801023df <consolewrite+0x4f>
801023b7:	8b 5d 0c             	mov    0xc(%ebp),%ebx
801023ba:	8d 3c 33             	lea    (%ebx,%esi,1),%edi
  if(panicked){
801023bd:	8b 15 38 20 11 80    	mov    0x80112038,%edx
801023c3:	85 d2                	test   %edx,%edx
801023c5:	74 09                	je     801023d0 <consolewrite+0x40>
  asm volatile("cli");
801023c7:	fa                   	cli
    for(;;)
801023c8:	eb fe                	jmp    801023c8 <consolewrite+0x38>
801023ca:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
    consputc(buf[i] & 0xff);
801023d0:	0f b6 03             	movzbl (%ebx),%eax
  for(i = 0; i < n; i++)
801023d3:	83 c3 01             	add    $0x1,%ebx
801023d6:	e8 05 fe ff ff       	call   801021e0 <consputc.part.0>
801023db:	39 fb                	cmp    %edi,%ebx
801023dd:	75 de                	jne    801023bd <consolewrite+0x2d>
  release(&cons.lock);
801023df:	83 ec 0c             	sub    $0xc,%esp
801023e2:	68 00 20 11 80       	push   $0x80112000
801023e7:	e8 74 41 00 00       	call   80106560 <release>
  ilock(ip);
801023ec:	58                   	pop    %eax
801023ed:	ff 75 08             	push   0x8(%ebp)
801023f0:	e8 3b 12 00 00       	call   80103630 <ilock>

  return n;
}
801023f5:	8d 65 f4             	lea    -0xc(%ebp),%esp
801023f8:	89 f0                	mov    %esi,%eax
801023fa:	5b                   	pop    %ebx
801023fb:	5e                   	pop    %esi
801023fc:	5f                   	pop    %edi
801023fd:	5d                   	pop    %ebp
801023fe:	c3                   	ret
801023ff:	90                   	nop

80102400 <printint>:
{
80102400:	55                   	push   %ebp
80102401:	89 e5                	mov    %esp,%ebp
80102403:	57                   	push   %edi
80102404:	56                   	push   %esi
80102405:	53                   	push   %ebx
80102406:	89 d3                	mov    %edx,%ebx
80102408:	83 ec 2c             	sub    $0x2c,%esp
  if(sign && (sign = xx < 0))
8010240b:	85 c0                	test   %eax,%eax
8010240d:	79 05                	jns    80102414 <printint+0x14>
8010240f:	83 e1 01             	and    $0x1,%ecx
80102412:	75 5d                	jne    80102471 <printint+0x71>
80102414:	c7 45 d4 00 00 00 00 	movl   $0x0,-0x2c(%ebp)
8010241b:	89 c1                	mov    %eax,%ecx
  i = 0;
8010241d:	31 f6                	xor    %esi,%esi
8010241f:	90                   	nop
    buf[i++] = digits[x % base];
80102420:	89 c8                	mov    %ecx,%eax
80102422:	31 d2                	xor    %edx,%edx
80102424:	89 f7                	mov    %esi,%edi
80102426:	f7 f3                	div    %ebx
80102428:	8d 76 01             	lea    0x1(%esi),%esi
  }while((x /= base) != 0);
8010242b:	39 d9                	cmp    %ebx,%ecx
    buf[i++] = digits[x % base];
8010242d:	0f b6 92 f4 a7 10 80 	movzbl -0x7fef580c(%edx),%edx
  }while((x /= base) != 0);
80102434:	89 c1                	mov    %eax,%ecx
    buf[i++] = digits[x % base];
80102436:	88 54 35 d7          	mov    %dl,-0x29(%ebp,%esi,1)
  }while((x /= base) != 0);
8010243a:	73 e4                	jae    80102420 <printint+0x20>
  if(sign)
8010243c:	8b 55 d4             	mov    -0x2c(%ebp),%edx
8010243f:	85 d2                	test   %edx,%edx
80102441:	74 07                	je     8010244a <printint+0x4a>
    buf[i++] = '-';
80102443:	c6 44 35 d8 2d       	movb   $0x2d,-0x28(%ebp,%esi,1)
80102448:	89 f7                	mov    %esi,%edi
  while(--i >= 0)
8010244a:	8d 5d d8             	lea    -0x28(%ebp),%ebx
8010244d:	01 df                	add    %ebx,%edi
  if(panicked){
8010244f:	a1 38 20 11 80       	mov    0x80112038,%eax
80102454:	85 c0                	test   %eax,%eax
80102456:	74 08                	je     80102460 <printint+0x60>
80102458:	fa                   	cli
    for(;;)
80102459:	eb fe                	jmp    80102459 <printint+0x59>
8010245b:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
    consputc(buf[i]);
80102460:	0f be 07             	movsbl (%edi),%eax
80102463:	e8 78 fd ff ff       	call   801021e0 <consputc.part.0>
  while(--i >= 0)
80102468:	39 fb                	cmp    %edi,%ebx
8010246a:	74 10                	je     8010247c <printint+0x7c>
8010246c:	83 ef 01             	sub    $0x1,%edi
8010246f:	eb de                	jmp    8010244f <printint+0x4f>
  if(sign && (sign = xx < 0))
80102471:	c7 45 d4 01 00 00 00 	movl   $0x1,-0x2c(%ebp)
    x = -xx;
80102478:	f7 d8                	neg    %eax
8010247a:	eb 9f                	jmp    8010241b <printint+0x1b>
}
8010247c:	83 c4 2c             	add    $0x2c,%esp
8010247f:	5b                   	pop    %ebx
80102480:	5e                   	pop    %esi
80102481:	5f                   	pop    %edi
80102482:	5d                   	pop    %ebp
80102483:	c3                   	ret
80102484:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
80102488:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010248f:	00 

80102490 <cprintf>:
{
80102490:	55                   	push   %ebp
80102491:	89 e5                	mov    %esp,%ebp
80102493:	57                   	push   %edi
80102494:	56                   	push   %esi
80102495:	53                   	push   %ebx
80102496:	83 ec 1c             	sub    $0x1c,%esp
  locking = cons.locking;
80102499:	8b 15 34 20 11 80    	mov    0x80112034,%edx
  if (fmt == 0)
8010249f:	8b 75 08             	mov    0x8(%ebp),%esi
  if(locking)
801024a2:	85 d2                	test   %edx,%edx
801024a4:	0f 85 06 01 00 00    	jne    801025b0 <cprintf+0x120>
  if (fmt == 0)
801024aa:	85 f6                	test   %esi,%esi
801024ac:	0f 84 c2 01 00 00    	je     80102674 <cprintf+0x1e4>
  for(i = 0; (c = fmt[i] & 0xff) != 0; i++){
801024b2:	0f b6 06             	movzbl (%esi),%eax
801024b5:	85 c0                	test   %eax,%eax
801024b7:	74 57                	je     80102510 <cprintf+0x80>
801024b9:	89 55 e4             	mov    %edx,-0x1c(%ebp)
  argp = (uint*)(void*)(&fmt + 1);
801024bc:	8d 7d 0c             	lea    0xc(%ebp),%edi
  for(i = 0; (c = fmt[i] & 0xff) != 0; i++){
801024bf:	31 db                	xor    %ebx,%ebx
    if(c != '%'){
801024c1:	83 f8 25             	cmp    $0x25,%eax
801024c4:	75 5a                	jne    80102520 <cprintf+0x90>
    c = fmt[++i] & 0xff;
801024c6:	83 c3 01             	add    $0x1,%ebx
801024c9:	0f b6 14 1e          	movzbl (%esi,%ebx,1),%edx
    if(c == 0)
801024cd:	85 d2                	test   %edx,%edx
801024cf:	74 34                	je     80102505 <cprintf+0x75>
    switch(c){
801024d1:	83 fa 70             	cmp    $0x70,%edx
801024d4:	0f 84 b6 00 00 00    	je     80102590 <cprintf+0x100>
801024da:	7f 74                	jg     80102550 <cprintf+0xc0>
801024dc:	83 fa 25             	cmp    $0x25,%edx
801024df:	74 4f                	je     80102530 <cprintf+0xa0>
801024e1:	83 fa 64             	cmp    $0x64,%edx
801024e4:	75 78                	jne    8010255e <cprintf+0xce>
      printint(*argp++, 10, 1);
801024e6:	8b 07                	mov    (%edi),%eax
801024e8:	b9 01 00 00 00       	mov    $0x1,%ecx
801024ed:	ba 0a 00 00 00       	mov    $0xa,%edx
801024f2:	83 c7 04             	add    $0x4,%edi
801024f5:	e8 06 ff ff ff       	call   80102400 <printint>
  for(i = 0; (c = fmt[i] & 0xff) != 0; i++){
801024fa:	83 c3 01             	add    $0x1,%ebx
801024fd:	0f b6 04 1e          	movzbl (%esi,%ebx,1),%eax
80102501:	85 c0                	test   %eax,%eax
80102503:	75 bc                	jne    801024c1 <cprintf+0x31>
80102505:	8b 55 e4             	mov    -0x1c(%ebp),%edx
  if(locking)
80102508:	85 d2                	test   %edx,%edx
8010250a:	0f 85 c9 00 00 00    	jne    801025d9 <cprintf+0x149>
}
80102510:	8d 65 f4             	lea    -0xc(%ebp),%esp
80102513:	5b                   	pop    %ebx
80102514:	5e                   	pop    %esi
80102515:	5f                   	pop    %edi
80102516:	5d                   	pop    %ebp
80102517:	c3                   	ret
80102518:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010251f:	00 
  if(panicked){
80102520:	8b 0d 38 20 11 80    	mov    0x80112038,%ecx
80102526:	85 c9                	test   %ecx,%ecx
80102528:	74 18                	je     80102542 <cprintf+0xb2>
8010252a:	fa                   	cli
    for(;;)
8010252b:	eb fe                	jmp    8010252b <cprintf+0x9b>
8010252d:	8d 76 00             	lea    0x0(%esi),%esi
  if(panicked){
80102530:	a1 38 20 11 80       	mov    0x80112038,%eax
80102535:	85 c0                	test   %eax,%eax
80102537:	0f 85 1b 01 00 00    	jne    80102658 <cprintf+0x1c8>
8010253d:	b8 25 00 00 00       	mov    $0x25,%eax
80102542:	e8 99 fc ff ff       	call   801021e0 <consputc.part.0>
      break;
80102547:	eb b1                	jmp    801024fa <cprintf+0x6a>
80102549:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
    switch(c){
80102550:	83 fa 73             	cmp    $0x73,%edx
80102553:	0f 84 95 00 00 00    	je     801025ee <cprintf+0x15e>
80102559:	83 fa 78             	cmp    $0x78,%edx
8010255c:	74 32                	je     80102590 <cprintf+0x100>
  if(panicked){
8010255e:	8b 0d 38 20 11 80    	mov    0x80112038,%ecx
80102564:	85 c9                	test   %ecx,%ecx
80102566:	0f 85 e5 00 00 00    	jne    80102651 <cprintf+0x1c1>
8010256c:	b8 25 00 00 00       	mov    $0x25,%eax
80102571:	89 55 e0             	mov    %edx,-0x20(%ebp)
80102574:	e8 67 fc ff ff       	call   801021e0 <consputc.part.0>
80102579:	a1 38 20 11 80       	mov    0x80112038,%eax
8010257e:	85 c0                	test   %eax,%eax
80102580:	0f 84 da 00 00 00    	je     80102660 <cprintf+0x1d0>
80102586:	fa                   	cli
    for(;;)
80102587:	eb fe                	jmp    80102587 <cprintf+0xf7>
80102589:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
      printint(*argp++, 16, 0);
80102590:	8b 07                	mov    (%edi),%eax
80102592:	31 c9                	xor    %ecx,%ecx
80102594:	ba 10 00 00 00       	mov    $0x10,%edx
80102599:	83 c7 04             	add    $0x4,%edi
8010259c:	e8 5f fe ff ff       	call   80102400 <printint>
      break;
801025a1:	e9 54 ff ff ff       	jmp    801024fa <cprintf+0x6a>
801025a6:	66 90                	xchg   %ax,%ax
801025a8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801025af:	00 
    acquire(&cons.lock);
801025b0:	83 ec 0c             	sub    $0xc,%esp
801025b3:	89 55 e4             	mov    %edx,-0x1c(%ebp)
801025b6:	68 00 20 11 80       	push   $0x80112000
801025bb:	e8 00 40 00 00       	call   801065c0 <acquire>
  if (fmt == 0)
801025c0:	83 c4 10             	add    $0x10,%esp
801025c3:	85 f6                	test   %esi,%esi
801025c5:	0f 84 a9 00 00 00    	je     80102674 <cprintf+0x1e4>
  for(i = 0; (c = fmt[i] & 0xff) != 0; i++){
801025cb:	0f b6 06             	movzbl (%esi),%eax
801025ce:	8b 55 e4             	mov    -0x1c(%ebp),%edx
801025d1:	85 c0                	test   %eax,%eax
801025d3:	0f 85 e0 fe ff ff    	jne    801024b9 <cprintf+0x29>
    release(&cons.lock);
801025d9:	83 ec 0c             	sub    $0xc,%esp
801025dc:	68 00 20 11 80       	push   $0x80112000
801025e1:	e8 7a 3f 00 00       	call   80106560 <release>
801025e6:	83 c4 10             	add    $0x10,%esp
801025e9:	e9 22 ff ff ff       	jmp    80102510 <cprintf+0x80>
      if((s = (char*)*argp++) == 0)
801025ee:	8d 57 04             	lea    0x4(%edi),%edx
801025f1:	8b 3f                	mov    (%edi),%edi
801025f3:	85 ff                	test   %edi,%edi
801025f5:	74 21                	je     80102618 <cprintf+0x188>
      for(; *s; s++)
801025f7:	0f be 07             	movsbl (%edi),%eax
801025fa:	84 c0                	test   %al,%al
801025fc:	74 6f                	je     8010266d <cprintf+0x1dd>
801025fe:	89 5d e0             	mov    %ebx,-0x20(%ebp)
80102601:	89 fb                	mov    %edi,%ebx
80102603:	89 f7                	mov    %esi,%edi
80102605:	89 d6                	mov    %edx,%esi
  if(panicked){
80102607:	8b 15 38 20 11 80    	mov    0x80112038,%edx
8010260d:	85 d2                	test   %edx,%edx
8010260f:	74 22                	je     80102633 <cprintf+0x1a3>
80102611:	fa                   	cli
    for(;;)
80102612:	eb fe                	jmp    80102612 <cprintf+0x182>
80102614:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
        s = "(null)";
80102618:	89 f7                	mov    %esi,%edi
8010261a:	89 d6                	mov    %edx,%esi
  if(panicked){
8010261c:	8b 15 38 20 11 80    	mov    0x80112038,%edx
        s = "(null)";
80102622:	89 5d e0             	mov    %ebx,-0x20(%ebp)
80102625:	b8 28 00 00 00       	mov    $0x28,%eax
8010262a:	bb 75 98 10 80       	mov    $0x80109875,%ebx
  if(panicked){
8010262f:	85 d2                	test   %edx,%edx
80102631:	75 de                	jne    80102611 <cprintf+0x181>
80102633:	e8 a8 fb ff ff       	call   801021e0 <consputc.part.0>
      for(; *s; s++)
80102638:	0f be 43 01          	movsbl 0x1(%ebx),%eax
8010263c:	83 c3 01             	add    $0x1,%ebx
8010263f:	84 c0                	test   %al,%al
80102641:	75 c4                	jne    80102607 <cprintf+0x177>
      if((s = (char*)*argp++) == 0)
80102643:	89 f2                	mov    %esi,%edx
80102645:	8b 5d e0             	mov    -0x20(%ebp),%ebx
80102648:	89 fe                	mov    %edi,%esi
8010264a:	89 d7                	mov    %edx,%edi
8010264c:	e9 a9 fe ff ff       	jmp    801024fa <cprintf+0x6a>
80102651:	fa                   	cli
    for(;;)
80102652:	eb fe                	jmp    80102652 <cprintf+0x1c2>
80102654:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
80102658:	fa                   	cli
80102659:	eb fe                	jmp    80102659 <cprintf+0x1c9>
8010265b:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
80102660:	8b 45 e0             	mov    -0x20(%ebp),%eax
80102663:	e8 78 fb ff ff       	call   801021e0 <consputc.part.0>
      break;
80102668:	e9 8d fe ff ff       	jmp    801024fa <cprintf+0x6a>
      if((s = (char*)*argp++) == 0)
8010266d:	89 d7                	mov    %edx,%edi
8010266f:	e9 86 fe ff ff       	jmp    801024fa <cprintf+0x6a>
    panic("null fmt");
80102674:	83 ec 0c             	sub    $0xc,%esp
80102677:	68 7c 98 10 80       	push   $0x8010987c
8010267c:	e8 df fa ff ff       	call   80102160 <panic>
80102681:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
80102688:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010268f:	00 

80102690 <consoleintr>:
{
80102690:	55                   	push   %ebp
80102691:	89 e5                	mov    %esp,%ebp
80102693:	57                   	push   %edi
80102694:	56                   	push   %esi
  int c, doprocdump = 0;
80102695:	31 f6                	xor    %esi,%esi
{
80102697:	53                   	push   %ebx
80102698:	83 ec 28             	sub    $0x28,%esp
8010269b:	8b 5d 08             	mov    0x8(%ebp),%ebx
  acquire(&cons.lock);
8010269e:	68 00 20 11 80       	push   $0x80112000
801026a3:	e8 18 3f 00 00       	call   801065c0 <acquire>
  while((c = getc()) >= 0){
801026a8:	83 c4 10             	add    $0x10,%esp
801026ab:	ff d3                	call   *%ebx
801026ad:	85 c0                	test   %eax,%eax
801026af:	78 20                	js     801026d1 <consoleintr+0x41>
    switch(c){
801026b1:	83 f8 15             	cmp    $0x15,%eax
801026b4:	74 42                	je     801026f8 <consoleintr+0x68>
801026b6:	7f 78                	jg     80102730 <consoleintr+0xa0>
801026b8:	83 f8 08             	cmp    $0x8,%eax
801026bb:	74 78                	je     80102735 <consoleintr+0xa5>
801026bd:	83 f8 10             	cmp    $0x10,%eax
801026c0:	0f 85 37 01 00 00    	jne    801027fd <consoleintr+0x16d>
801026c6:	be 01 00 00 00       	mov    $0x1,%esi
  while((c = getc()) >= 0){
801026cb:	ff d3                	call   *%ebx
801026cd:	85 c0                	test   %eax,%eax
801026cf:	79 e0                	jns    801026b1 <consoleintr+0x21>
  release(&cons.lock);
801026d1:	83 ec 0c             	sub    $0xc,%esp
801026d4:	68 00 20 11 80       	push   $0x80112000
801026d9:	e8 82 3e 00 00       	call   80106560 <release>
  if(doprocdump) {
801026de:	83 c4 10             	add    $0x10,%esp
801026e1:	85 f6                	test   %esi,%esi
801026e3:	0f 85 7a 01 00 00    	jne    80102863 <consoleintr+0x1d3>
}
801026e9:	8d 65 f4             	lea    -0xc(%ebp),%esp
801026ec:	5b                   	pop    %ebx
801026ed:	5e                   	pop    %esi
801026ee:	5f                   	pop    %edi
801026ef:	5d                   	pop    %ebp
801026f0:	c3                   	ret
801026f1:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
      while(input.e != input.w &&
801026f8:	a1 e8 1f 11 80       	mov    0x80111fe8,%eax
801026fd:	39 05 e4 1f 11 80    	cmp    %eax,0x80111fe4
80102703:	74 a6                	je     801026ab <consoleintr+0x1b>
            input.buf[(input.e-1) % INPUT_BUF] != '\n'){
80102705:	83 e8 01             	sub    $0x1,%eax
80102708:	89 c2                	mov    %eax,%edx
8010270a:	83 e2 7f             	and    $0x7f,%edx
      while(input.e != input.w &&
8010270d:	80 ba 60 1f 11 80 0a 	cmpb   $0xa,-0x7feee0a0(%edx)
80102714:	74 95                	je     801026ab <consoleintr+0x1b>
  if(panicked){
80102716:	8b 15 38 20 11 80    	mov    0x80112038,%edx
        input.e--;
8010271c:	a3 e8 1f 11 80       	mov    %eax,0x80111fe8
  if(panicked){
80102721:	85 d2                	test   %edx,%edx
80102723:	74 3b                	je     80102760 <consoleintr+0xd0>
80102725:	fa                   	cli
    for(;;)
80102726:	eb fe                	jmp    80102726 <consoleintr+0x96>
80102728:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010272f:	00 
    switch(c){
80102730:	83 f8 7f             	cmp    $0x7f,%eax
80102733:	75 4b                	jne    80102780 <consoleintr+0xf0>
      if(input.e != input.w){
80102735:	a1 e8 1f 11 80       	mov    0x80111fe8,%eax
8010273a:	3b 05 e4 1f 11 80    	cmp    0x80111fe4,%eax
80102740:	0f 84 65 ff ff ff    	je     801026ab <consoleintr+0x1b>
        input.e--;
80102746:	83 e8 01             	sub    $0x1,%eax
80102749:	a3 e8 1f 11 80       	mov    %eax,0x80111fe8
  if(panicked){
8010274e:	a1 38 20 11 80       	mov    0x80112038,%eax
80102753:	85 c0                	test   %eax,%eax
80102755:	0f 84 f9 00 00 00    	je     80102854 <consoleintr+0x1c4>
8010275b:	fa                   	cli
    for(;;)
8010275c:	eb fe                	jmp    8010275c <consoleintr+0xcc>
8010275e:	66 90                	xchg   %ax,%ax
80102760:	b8 00 01 00 00       	mov    $0x100,%eax
80102765:	e8 76 fa ff ff       	call   801021e0 <consputc.part.0>
      while(input.e != input.w &&
8010276a:	a1 e8 1f 11 80       	mov    0x80111fe8,%eax
8010276f:	3b 05 e4 1f 11 80    	cmp    0x80111fe4,%eax
80102775:	75 8e                	jne    80102705 <consoleintr+0x75>
80102777:	e9 2f ff ff ff       	jmp    801026ab <consoleintr+0x1b>
8010277c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
      if(c != 0 && input.e-input.r < INPUT_BUF){
80102780:	8b 15 e8 1f 11 80    	mov    0x80111fe8,%edx
80102786:	89 d1                	mov    %edx,%ecx
80102788:	2b 0d e0 1f 11 80    	sub    0x80111fe0,%ecx
8010278e:	83 f9 7f             	cmp    $0x7f,%ecx
80102791:	0f 87 14 ff ff ff    	ja     801026ab <consoleintr+0x1b>
  if(panicked){
80102797:	8b 3d 38 20 11 80    	mov    0x80112038,%edi
        input.buf[input.e++ % INPUT_BUF] = c;
8010279d:	8d 4a 01             	lea    0x1(%edx),%ecx
801027a0:	83 e2 7f             	and    $0x7f,%edx
801027a3:	89 0d e8 1f 11 80    	mov    %ecx,0x80111fe8
801027a9:	88 82 60 1f 11 80    	mov    %al,-0x7feee0a0(%edx)
  if(panicked){
801027af:	85 ff                	test   %edi,%edi
801027b1:	0f 85 b8 00 00 00    	jne    8010286f <consoleintr+0x1df>
801027b7:	89 45 e4             	mov    %eax,-0x1c(%ebp)
801027ba:	e8 21 fa ff ff       	call   801021e0 <consputc.part.0>
        if(c == '\n' || c == C('D') || input.e == input.r+INPUT_BUF){
801027bf:	8b 45 e4             	mov    -0x1c(%ebp),%eax
801027c2:	8b 15 e8 1f 11 80    	mov    0x80111fe8,%edx
801027c8:	83 f8 0a             	cmp    $0xa,%eax
801027cb:	74 15                	je     801027e2 <consoleintr+0x152>
801027cd:	83 f8 04             	cmp    $0x4,%eax
801027d0:	74 10                	je     801027e2 <consoleintr+0x152>
801027d2:	a1 e0 1f 11 80       	mov    0x80111fe0,%eax
801027d7:	83 e8 80             	sub    $0xffffff80,%eax
801027da:	39 d0                	cmp    %edx,%eax
801027dc:	0f 85 c9 fe ff ff    	jne    801026ab <consoleintr+0x1b>
          wakeup(&input.r);
801027e2:	83 ec 0c             	sub    $0xc,%esp
          input.w = input.e;
801027e5:	89 15 e4 1f 11 80    	mov    %edx,0x80111fe4
          wakeup(&input.r);
801027eb:	68 e0 1f 11 80       	push   $0x80111fe0
801027f0:	e8 cb 38 00 00       	call   801060c0 <wakeup>
801027f5:	83 c4 10             	add    $0x10,%esp
801027f8:	e9 ae fe ff ff       	jmp    801026ab <consoleintr+0x1b>
      if(c != 0 && input.e-input.r < INPUT_BUF){
801027fd:	85 c0                	test   %eax,%eax
801027ff:	0f 84 a6 fe ff ff    	je     801026ab <consoleintr+0x1b>
80102805:	8b 15 e8 1f 11 80    	mov    0x80111fe8,%edx
8010280b:	89 d1                	mov    %edx,%ecx
8010280d:	2b 0d e0 1f 11 80    	sub    0x80111fe0,%ecx
80102813:	83 f9 7f             	cmp    $0x7f,%ecx
80102816:	0f 87 8f fe ff ff    	ja     801026ab <consoleintr+0x1b>
        input.buf[input.e++ % INPUT_BUF] = c;
8010281c:	8d 4a 01             	lea    0x1(%edx),%ecx
  if(panicked){
8010281f:	8b 3d 38 20 11 80    	mov    0x80112038,%edi
        input.buf[input.e++ % INPUT_BUF] = c;
80102825:	83 e2 7f             	and    $0x7f,%edx
        c = (c == '\r') ? '\n' : c;
80102828:	83 f8 0d             	cmp    $0xd,%eax
8010282b:	0f 85 72 ff ff ff    	jne    801027a3 <consoleintr+0x113>
        input.buf[input.e++ % INPUT_BUF] = c;
80102831:	89 0d e8 1f 11 80    	mov    %ecx,0x80111fe8
80102837:	c6 82 60 1f 11 80 0a 	movb   $0xa,-0x7feee0a0(%edx)
  if(panicked){
8010283e:	85 ff                	test   %edi,%edi
80102840:	75 2d                	jne    8010286f <consoleintr+0x1df>
80102842:	b8 0a 00 00 00       	mov    $0xa,%eax
80102847:	e8 94 f9 ff ff       	call   801021e0 <consputc.part.0>
          input.w = input.e;
8010284c:	8b 15 e8 1f 11 80    	mov    0x80111fe8,%edx
80102852:	eb 8e                	jmp    801027e2 <consoleintr+0x152>
80102854:	b8 00 01 00 00       	mov    $0x100,%eax
80102859:	e8 82 f9 ff ff       	call   801021e0 <consputc.part.0>
8010285e:	e9 48 fe ff ff       	jmp    801026ab <consoleintr+0x1b>
}
80102863:	8d 65 f4             	lea    -0xc(%ebp),%esp
80102866:	5b                   	pop    %ebx
80102867:	5e                   	pop    %esi
80102868:	5f                   	pop    %edi
80102869:	5d                   	pop    %ebp
    procdump();  // now call procdump() wo. cons.lock held
8010286a:	e9 31 39 00 00       	jmp    801061a0 <procdump>
8010286f:	fa                   	cli
    for(;;)
80102870:	eb fe                	jmp    80102870 <consoleintr+0x1e0>
80102872:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
80102878:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010287f:	00 

80102880 <consoleinit>:

void
consoleinit(void)
{
80102880:	55                   	push   %ebp
80102881:	89 e5                	mov    %esp,%ebp
80102883:	83 ec 10             	sub    $0x10,%esp
  initlock(&cons.lock, "console");
80102886:	68 85 98 10 80       	push   $0x80109885
8010288b:	68 00 20 11 80       	push   $0x80112000
80102890:	e8 0b 3b 00 00       	call   801063a0 <initlock>

  devsw[CONSOLE].write = consolewrite;
  devsw[CONSOLE].read = consoleread;
  cons.locking = 1;

  ioapicenable(IRQ_KBD, 0);
80102895:	58                   	pop    %eax
80102896:	5a                   	pop    %edx
80102897:	6a 00                	push   $0x0
80102899:	6a 01                	push   $0x1
  devsw[CONSOLE].write = consolewrite;
8010289b:	c7 05 ec 29 11 80 90 	movl   $0x80102390,0x801129ec
801028a2:	23 10 80 
  devsw[CONSOLE].read = consoleread;
801028a5:	c7 05 e8 29 11 80 60 	movl   $0x80102060,0x801129e8
801028ac:	20 10 80 
  cons.locking = 1;
801028af:	c7 05 34 20 11 80 01 	movl   $0x1,0x80112034
801028b6:	00 00 00 
  ioapicenable(IRQ_KBD, 0);
801028b9:	e8 82 1a 00 00       	call   80104340 <ioapicenable>
}
801028be:	83 c4 10             	add    $0x10,%esp
801028c1:	c9                   	leave
801028c2:	c3                   	ret
801028c3:	66 90                	xchg   %ax,%ax
801028c5:	66 90                	xchg   %ax,%ax
801028c7:	66 90                	xchg   %ax,%ax
801028c9:	66 90                	xchg   %ax,%ax
801028cb:	66 90                	xchg   %ax,%ax
801028cd:	66 90                	xchg   %ax,%ax
801028cf:	90                   	nop

801028d0 <exec>:
#include "x86.h"
#include "elf.h"

int
exec(char *path, char **argv)
{
801028d0:	55                   	push   %ebp
801028d1:	89 e5                	mov    %esp,%ebp
801028d3:	57                   	push   %edi
801028d4:	56                   	push   %esi
801028d5:	53                   	push   %ebx
801028d6:	81 ec 0c 01 00 00    	sub    $0x10c,%esp
  uint argc, sz, sp, ustack[3+MAXARG+1];
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pde_t *pgdir, *oldpgdir;
  struct proc *curproc = myproc();
801028dc:	e8 3f 30 00 00       	call   80105920 <myproc>
801028e1:	89 85 ec fe ff ff    	mov    %eax,-0x114(%ebp)

  begin_op();
801028e7:	e8 b4 23 00 00       	call   80104ca0 <begin_op>

  if((ip = namei(path)) == 0){
801028ec:	83 ec 0c             	sub    $0xc,%esp
801028ef:	ff 75 08             	push   0x8(%ebp)
801028f2:	e8 59 16 00 00       	call   80103f50 <namei>
801028f7:	83 c4 10             	add    $0x10,%esp
801028fa:	85 c0                	test   %eax,%eax
801028fc:	0f 84 30 03 00 00    	je     80102c32 <exec+0x362>
    end_op();
    cprintf("exec: fail\n");
    return -1;
  }
  ilock(ip);
80102902:	83 ec 0c             	sub    $0xc,%esp
80102905:	89 c7                	mov    %eax,%edi
80102907:	50                   	push   %eax
80102908:	e8 23 0d 00 00       	call   80103630 <ilock>
  pgdir = 0;

  // Check ELF header
  if(readi(ip, (char*)&elf, 0, sizeof(elf)) != sizeof(elf))
8010290d:	8d 85 24 ff ff ff    	lea    -0xdc(%ebp),%eax
80102913:	6a 34                	push   $0x34
80102915:	6a 00                	push   $0x0
80102917:	50                   	push   %eax
80102918:	57                   	push   %edi
80102919:	e8 32 10 00 00       	call   80103950 <readi>
8010291e:	83 c4 20             	add    $0x20,%esp
80102921:	83 f8 34             	cmp    $0x34,%eax
80102924:	0f 85 01 01 00 00    	jne    80102a2b <exec+0x15b>
    goto bad;
  if(elf.magic != ELF_MAGIC)
8010292a:	81 bd 24 ff ff ff 7f 	cmpl   $0x464c457f,-0xdc(%ebp)
80102931:	45 4c 46 
80102934:	0f 85 f1 00 00 00    	jne    80102a2b <exec+0x15b>
    goto bad;

  if((pgdir = setupkvm()) == 0)
8010293a:	e8 01 66 00 00       	call   80108f40 <setupkvm>
8010293f:	89 85 f4 fe ff ff    	mov    %eax,-0x10c(%ebp)
80102945:	85 c0                	test   %eax,%eax
80102947:	0f 84 de 00 00 00    	je     80102a2b <exec+0x15b>
    goto bad;

  // Load program into memory.
  sz = 0;
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
8010294d:	66 83 bd 50 ff ff ff 	cmpw   $0x0,-0xb0(%ebp)
80102954:	00 
80102955:	0f 84 a7 02 00 00    	je     80102c02 <exec+0x332>
  sz = 0;
8010295b:	c7 85 f0 fe ff ff 00 	movl   $0x0,-0x110(%ebp)
80102962:	00 00 00 
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
80102965:	8b 9d 40 ff ff ff    	mov    -0xc0(%ebp),%ebx
8010296b:	31 f6                	xor    %esi,%esi
8010296d:	e9 8c 00 00 00       	jmp    801029fe <exec+0x12e>
80102972:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
    if(readi(ip, (char*)&ph, off, sizeof(ph)) != sizeof(ph))
      goto bad;
    if(ph.type != ELF_PROG_LOAD)
80102978:	83 bd 04 ff ff ff 01 	cmpl   $0x1,-0xfc(%ebp)
8010297f:	75 6c                	jne    801029ed <exec+0x11d>
      continue;
    if(ph.memsz < ph.filesz)
80102981:	8b 85 18 ff ff ff    	mov    -0xe8(%ebp),%eax
80102987:	3b 85 14 ff ff ff    	cmp    -0xec(%ebp),%eax
8010298d:	0f 82 87 00 00 00    	jb     80102a1a <exec+0x14a>
      goto bad;
    if(ph.vaddr + ph.memsz < ph.vaddr)
80102993:	03 85 0c ff ff ff    	add    -0xf4(%ebp),%eax
80102999:	72 7f                	jb     80102a1a <exec+0x14a>
      goto bad;
    if((sz = allocuvm(pgdir, sz, ph.vaddr + ph.memsz)) == 0)
8010299b:	83 ec 04             	sub    $0x4,%esp
8010299e:	50                   	push   %eax
8010299f:	ff b5 f0 fe ff ff    	push   -0x110(%ebp)
801029a5:	ff b5 f4 fe ff ff    	push   -0x10c(%ebp)
801029ab:	e8 c0 63 00 00       	call   80108d70 <allocuvm>
801029b0:	83 c4 10             	add    $0x10,%esp
801029b3:	89 85 f0 fe ff ff    	mov    %eax,-0x110(%ebp)
801029b9:	85 c0                	test   %eax,%eax
801029bb:	74 5d                	je     80102a1a <exec+0x14a>
      goto bad;
    if(ph.vaddr % PGSIZE != 0)
801029bd:	8b 85 0c ff ff ff    	mov    -0xf4(%ebp),%eax
801029c3:	a9 ff 0f 00 00       	test   $0xfff,%eax
801029c8:	75 50                	jne    80102a1a <exec+0x14a>
      goto bad;
    if(loaduvm(pgdir, (char*)ph.vaddr, ip, ph.off, ph.filesz) < 0)
801029ca:	83 ec 0c             	sub    $0xc,%esp
801029cd:	ff b5 14 ff ff ff    	push   -0xec(%ebp)
801029d3:	ff b5 08 ff ff ff    	push   -0xf8(%ebp)
801029d9:	57                   	push   %edi
801029da:	50                   	push   %eax
801029db:	ff b5 f4 fe ff ff    	push   -0x10c(%ebp)
801029e1:	e8 ba 62 00 00       	call   80108ca0 <loaduvm>
801029e6:	83 c4 20             	add    $0x20,%esp
801029e9:	85 c0                	test   %eax,%eax
801029eb:	78 2d                	js     80102a1a <exec+0x14a>
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
801029ed:	0f b7 85 50 ff ff ff 	movzwl -0xb0(%ebp),%eax
801029f4:	83 c6 01             	add    $0x1,%esi
801029f7:	83 c3 20             	add    $0x20,%ebx
801029fa:	39 f0                	cmp    %esi,%eax
801029fc:	7e 52                	jle    80102a50 <exec+0x180>
    if(readi(ip, (char*)&ph, off, sizeof(ph)) != sizeof(ph))
801029fe:	8d 85 04 ff ff ff    	lea    -0xfc(%ebp),%eax
80102a04:	6a 20                	push   $0x20
80102a06:	53                   	push   %ebx
80102a07:	50                   	push   %eax
80102a08:	57                   	push   %edi
80102a09:	e8 42 0f 00 00       	call   80103950 <readi>
80102a0e:	83 c4 10             	add    $0x10,%esp
80102a11:	83 f8 20             	cmp    $0x20,%eax
80102a14:	0f 84 5e ff ff ff    	je     80102978 <exec+0xa8>
  freevm(oldpgdir);
  return 0;

 bad:
  if(pgdir)
    freevm(pgdir);
80102a1a:	83 ec 0c             	sub    $0xc,%esp
80102a1d:	ff b5 f4 fe ff ff    	push   -0x10c(%ebp)
80102a23:	e8 98 64 00 00       	call   80108ec0 <freevm>
  if(ip){
80102a28:	83 c4 10             	add    $0x10,%esp
    iunlockput(ip);
80102a2b:	83 ec 0c             	sub    $0xc,%esp
80102a2e:	57                   	push   %edi
80102a2f:	e8 9c 0e 00 00       	call   801038d0 <iunlockput>
    end_op();
80102a34:	e8 d7 22 00 00       	call   80104d10 <end_op>
80102a39:	83 c4 10             	add    $0x10,%esp
    return -1;
80102a3c:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  }
  return -1;
}
80102a41:	8d 65 f4             	lea    -0xc(%ebp),%esp
80102a44:	5b                   	pop    %ebx
80102a45:	5e                   	pop    %esi
80102a46:	5f                   	pop    %edi
80102a47:	5d                   	pop    %ebp
80102a48:	c3                   	ret
80102a49:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  sz = PGROUNDUP(sz);
80102a50:	8b b5 f0 fe ff ff    	mov    -0x110(%ebp),%esi
80102a56:	81 c6 ff 0f 00 00    	add    $0xfff,%esi
80102a5c:	81 e6 00 f0 ff ff    	and    $0xfffff000,%esi
  if((sz = allocuvm(pgdir, sz, sz + 2*PGSIZE)) == 0)
80102a62:	8d 9e 00 20 00 00    	lea    0x2000(%esi),%ebx
  iunlockput(ip);
80102a68:	83 ec 0c             	sub    $0xc,%esp
80102a6b:	57                   	push   %edi
80102a6c:	e8 5f 0e 00 00       	call   801038d0 <iunlockput>
  end_op();
80102a71:	e8 9a 22 00 00       	call   80104d10 <end_op>
  if((sz = allocuvm(pgdir, sz, sz + 2*PGSIZE)) == 0)
80102a76:	83 c4 0c             	add    $0xc,%esp
80102a79:	53                   	push   %ebx
80102a7a:	56                   	push   %esi
80102a7b:	8b b5 f4 fe ff ff    	mov    -0x10c(%ebp),%esi
80102a81:	56                   	push   %esi
80102a82:	e8 e9 62 00 00       	call   80108d70 <allocuvm>
80102a87:	83 c4 10             	add    $0x10,%esp
80102a8a:	89 c7                	mov    %eax,%edi
80102a8c:	85 c0                	test   %eax,%eax
80102a8e:	0f 84 86 00 00 00    	je     80102b1a <exec+0x24a>
  clearpteu(pgdir, (char*)(sz - 2*PGSIZE));
80102a94:	83 ec 08             	sub    $0x8,%esp
80102a97:	8d 80 00 e0 ff ff    	lea    -0x2000(%eax),%eax
  sp = sz;
80102a9d:	89 fb                	mov    %edi,%ebx
  clearpteu(pgdir, (char*)(sz - 2*PGSIZE));
80102a9f:	50                   	push   %eax
80102aa0:	56                   	push   %esi
  for(argc = 0; argv[argc]; argc++) {
80102aa1:	31 f6                	xor    %esi,%esi
  clearpteu(pgdir, (char*)(sz - 2*PGSIZE));
80102aa3:	e8 38 65 00 00       	call   80108fe0 <clearpteu>
  for(argc = 0; argv[argc]; argc++) {
80102aa8:	8b 45 0c             	mov    0xc(%ebp),%eax
80102aab:	83 c4 10             	add    $0x10,%esp
80102aae:	8b 10                	mov    (%eax),%edx
80102ab0:	85 d2                	test   %edx,%edx
80102ab2:	0f 84 56 01 00 00    	je     80102c0e <exec+0x33e>
80102ab8:	89 bd f0 fe ff ff    	mov    %edi,-0x110(%ebp)
80102abe:	8b 7d 0c             	mov    0xc(%ebp),%edi
80102ac1:	eb 23                	jmp    80102ae6 <exec+0x216>
80102ac3:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
80102ac8:	8d 46 01             	lea    0x1(%esi),%eax
    ustack[3+argc] = sp;
80102acb:	89 9c b5 64 ff ff ff 	mov    %ebx,-0x9c(%ebp,%esi,4)
80102ad2:	8d 8d 58 ff ff ff    	lea    -0xa8(%ebp),%ecx
  for(argc = 0; argv[argc]; argc++) {
80102ad8:	8b 14 87             	mov    (%edi,%eax,4),%edx
80102adb:	85 d2                	test   %edx,%edx
80102add:	74 51                	je     80102b30 <exec+0x260>
    if(argc >= MAXARG)
80102adf:	83 f8 20             	cmp    $0x20,%eax
80102ae2:	74 36                	je     80102b1a <exec+0x24a>
80102ae4:	89 c6                	mov    %eax,%esi
    sp = (sp - (strlen(argv[argc]) + 1)) & ~3;
80102ae6:	83 ec 0c             	sub    $0xc,%esp
80102ae9:	52                   	push   %edx
80102aea:	e8 f1 3d 00 00       	call   801068e0 <strlen>
80102aef:	29 c3                	sub    %eax,%ebx
    if(copyout(pgdir, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
80102af1:	58                   	pop    %eax
80102af2:	ff 34 b7             	push   (%edi,%esi,4)
    sp = (sp - (strlen(argv[argc]) + 1)) & ~3;
80102af5:	83 eb 01             	sub    $0x1,%ebx
80102af8:	83 e3 fc             	and    $0xfffffffc,%ebx
    if(copyout(pgdir, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
80102afb:	e8 e0 3d 00 00       	call   801068e0 <strlen>
80102b00:	83 c0 01             	add    $0x1,%eax
80102b03:	50                   	push   %eax
80102b04:	ff 34 b7             	push   (%edi,%esi,4)
80102b07:	53                   	push   %ebx
80102b08:	ff b5 f4 fe ff ff    	push   -0x10c(%ebp)
80102b0e:	e8 8d 66 00 00       	call   801091a0 <copyout>
80102b13:	83 c4 20             	add    $0x20,%esp
80102b16:	85 c0                	test   %eax,%eax
80102b18:	79 ae                	jns    80102ac8 <exec+0x1f8>
    freevm(pgdir);
80102b1a:	83 ec 0c             	sub    $0xc,%esp
80102b1d:	ff b5 f4 fe ff ff    	push   -0x10c(%ebp)
80102b23:	e8 98 63 00 00       	call   80108ec0 <freevm>
80102b28:	83 c4 10             	add    $0x10,%esp
80102b2b:	e9 0c ff ff ff       	jmp    80102a3c <exec+0x16c>
  ustack[2] = sp - (argc+1)*4;  // argv pointer
80102b30:	8d 14 b5 08 00 00 00 	lea    0x8(,%esi,4),%edx
  ustack[3+argc] = 0;
80102b37:	8b bd f0 fe ff ff    	mov    -0x110(%ebp),%edi
80102b3d:	89 85 e8 fe ff ff    	mov    %eax,-0x118(%ebp)
80102b43:	8d 46 04             	lea    0x4(%esi),%eax
  sp -= (3+argc+1) * 4;
80102b46:	8d 72 0c             	lea    0xc(%edx),%esi
  ustack[3+argc] = 0;
80102b49:	c7 84 85 58 ff ff ff 	movl   $0x0,-0xa8(%ebp,%eax,4)
80102b50:	00 00 00 00 
  ustack[1] = argc;
80102b54:	8b 85 e8 fe ff ff    	mov    -0x118(%ebp),%eax
  ustack[0] = 0xffffffff;  // fake return PC
80102b5a:	c7 85 58 ff ff ff ff 	movl   $0xffffffff,-0xa8(%ebp)
80102b61:	ff ff ff 
  ustack[1] = argc;
80102b64:	89 85 5c ff ff ff    	mov    %eax,-0xa4(%ebp)
  ustack[2] = sp - (argc+1)*4;  // argv pointer
80102b6a:	89 d8                	mov    %ebx,%eax
  sp -= (3+argc+1) * 4;
80102b6c:	29 f3                	sub    %esi,%ebx
  ustack[2] = sp - (argc+1)*4;  // argv pointer
80102b6e:	29 d0                	sub    %edx,%eax
80102b70:	89 85 60 ff ff ff    	mov    %eax,-0xa0(%ebp)
  if(copyout(pgdir, sp, ustack, (3+argc+1)*4) < 0)
80102b76:	56                   	push   %esi
80102b77:	51                   	push   %ecx
80102b78:	53                   	push   %ebx
80102b79:	ff b5 f4 fe ff ff    	push   -0x10c(%ebp)
80102b7f:	e8 1c 66 00 00       	call   801091a0 <copyout>
80102b84:	83 c4 10             	add    $0x10,%esp
80102b87:	85 c0                	test   %eax,%eax
80102b89:	78 8f                	js     80102b1a <exec+0x24a>
  for(last=s=path; *s; s++)
80102b8b:	8b 45 08             	mov    0x8(%ebp),%eax
80102b8e:	8b 55 08             	mov    0x8(%ebp),%edx
80102b91:	0f b6 00             	movzbl (%eax),%eax
80102b94:	84 c0                	test   %al,%al
80102b96:	74 17                	je     80102baf <exec+0x2df>
80102b98:	89 d1                	mov    %edx,%ecx
80102b9a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
      last = s+1;
80102ba0:	83 c1 01             	add    $0x1,%ecx
80102ba3:	3c 2f                	cmp    $0x2f,%al
  for(last=s=path; *s; s++)
80102ba5:	0f b6 01             	movzbl (%ecx),%eax
      last = s+1;
80102ba8:	0f 44 d1             	cmove  %ecx,%edx
  for(last=s=path; *s; s++)
80102bab:	84 c0                	test   %al,%al
80102bad:	75 f1                	jne    80102ba0 <exec+0x2d0>
  safestrcpy(curproc->name, last, sizeof(curproc->name));
80102baf:	83 ec 04             	sub    $0x4,%esp
80102bb2:	6a 10                	push   $0x10
80102bb4:	52                   	push   %edx
80102bb5:	8b b5 ec fe ff ff    	mov    -0x114(%ebp),%esi
80102bbb:	8d 46 6c             	lea    0x6c(%esi),%eax
80102bbe:	50                   	push   %eax
80102bbf:	e8 cc 3c 00 00       	call   80106890 <safestrcpy>
  curproc->pgdir = pgdir;
80102bc4:	8b 8d f4 fe ff ff    	mov    -0x10c(%ebp),%ecx
  oldpgdir = curproc->pgdir;
80102bca:	89 f0                	mov    %esi,%eax
80102bcc:	8b 76 04             	mov    0x4(%esi),%esi
  curproc->sz = sz;
80102bcf:	89 38                	mov    %edi,(%eax)
  curproc->pgdir = pgdir;
80102bd1:	89 48 04             	mov    %ecx,0x4(%eax)
  curproc->tf->eip = elf.entry;  // main
80102bd4:	89 c1                	mov    %eax,%ecx
80102bd6:	8b 95 3c ff ff ff    	mov    -0xc4(%ebp),%edx
80102bdc:	8b 40 18             	mov    0x18(%eax),%eax
80102bdf:	89 50 38             	mov    %edx,0x38(%eax)
  curproc->tf->esp = sp;
80102be2:	8b 41 18             	mov    0x18(%ecx),%eax
80102be5:	89 58 44             	mov    %ebx,0x44(%eax)
  switchuvm(curproc);
80102be8:	89 0c 24             	mov    %ecx,(%esp)
80102beb:	e8 20 5f 00 00       	call   80108b10 <switchuvm>
  freevm(oldpgdir);
80102bf0:	89 34 24             	mov    %esi,(%esp)
80102bf3:	e8 c8 62 00 00       	call   80108ec0 <freevm>
  return 0;
80102bf8:	83 c4 10             	add    $0x10,%esp
80102bfb:	31 c0                	xor    %eax,%eax
80102bfd:	e9 3f fe ff ff       	jmp    80102a41 <exec+0x171>
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
80102c02:	bb 00 20 00 00       	mov    $0x2000,%ebx
80102c07:	31 f6                	xor    %esi,%esi
80102c09:	e9 5a fe ff ff       	jmp    80102a68 <exec+0x198>
  for(argc = 0; argv[argc]; argc++) {
80102c0e:	be 10 00 00 00       	mov    $0x10,%esi
80102c13:	ba 04 00 00 00       	mov    $0x4,%edx
80102c18:	b8 03 00 00 00       	mov    $0x3,%eax
80102c1d:	c7 85 e8 fe ff ff 00 	movl   $0x0,-0x118(%ebp)
80102c24:	00 00 00 
80102c27:	8d 8d 58 ff ff ff    	lea    -0xa8(%ebp),%ecx
80102c2d:	e9 17 ff ff ff       	jmp    80102b49 <exec+0x279>
    end_op();
80102c32:	e8 d9 20 00 00       	call   80104d10 <end_op>
    cprintf("exec: fail\n");
80102c37:	83 ec 0c             	sub    $0xc,%esp
80102c3a:	68 8d 98 10 80       	push   $0x8010988d
80102c3f:	e8 4c f8 ff ff       	call   80102490 <cprintf>
    return -1;
80102c44:	83 c4 10             	add    $0x10,%esp
80102c47:	e9 f0 fd ff ff       	jmp    80102a3c <exec+0x16c>
80102c4c:	66 90                	xchg   %ax,%ax
80102c4e:	66 90                	xchg   %ax,%ax
80102c50:	66 90                	xchg   %ax,%ax
80102c52:	66 90                	xchg   %ax,%ax
80102c54:	66 90                	xchg   %ax,%ax
80102c56:	66 90                	xchg   %ax,%ax
80102c58:	66 90                	xchg   %ax,%ax
80102c5a:	66 90                	xchg   %ax,%ax
80102c5c:	66 90                	xchg   %ax,%ax
80102c5e:	66 90                	xchg   %ax,%ax

80102c60 <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
80102c60:	55                   	push   %ebp
80102c61:	89 e5                	mov    %esp,%ebp
80102c63:	83 ec 10             	sub    $0x10,%esp
  initlock(&ftable.lock, "ftable");
80102c66:	68 99 98 10 80       	push   $0x80109899
80102c6b:	68 40 20 11 80       	push   $0x80112040
80102c70:	e8 2b 37 00 00       	call   801063a0 <initlock>
}
80102c75:	83 c4 10             	add    $0x10,%esp
80102c78:	c9                   	leave
80102c79:	c3                   	ret
80102c7a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi

80102c80 <filealloc>:

// Allocate a file structure.
struct file*
filealloc(void)
{
80102c80:	55                   	push   %ebp
80102c81:	89 e5                	mov    %esp,%ebp
80102c83:	53                   	push   %ebx
  struct file *f;

  acquire(&ftable.lock);
  for(f = ftable.file; f < ftable.file + NFILE; f++){
80102c84:	bb 74 20 11 80       	mov    $0x80112074,%ebx
{
80102c89:	83 ec 10             	sub    $0x10,%esp
  acquire(&ftable.lock);
80102c8c:	68 40 20 11 80       	push   $0x80112040
80102c91:	e8 2a 39 00 00       	call   801065c0 <acquire>
80102c96:	83 c4 10             	add    $0x10,%esp
80102c99:	eb 10                	jmp    80102cab <filealloc+0x2b>
80102c9b:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  for(f = ftable.file; f < ftable.file + NFILE; f++){
80102ca0:	83 c3 18             	add    $0x18,%ebx
80102ca3:	81 fb d4 29 11 80    	cmp    $0x801129d4,%ebx
80102ca9:	74 25                	je     80102cd0 <filealloc+0x50>
    if(f->ref == 0){
80102cab:	8b 43 04             	mov    0x4(%ebx),%eax
80102cae:	85 c0                	test   %eax,%eax
80102cb0:	75 ee                	jne    80102ca0 <filealloc+0x20>
      f->ref = 1;
      release(&ftable.lock);
80102cb2:	83 ec 0c             	sub    $0xc,%esp
      f->ref = 1;
80102cb5:	c7 43 04 01 00 00 00 	movl   $0x1,0x4(%ebx)
      release(&ftable.lock);
80102cbc:	68 40 20 11 80       	push   $0x80112040
80102cc1:	e8 9a 38 00 00       	call   80106560 <release>
      return f;
    }
  }
  release(&ftable.lock);
  return 0;
}
80102cc6:	89 d8                	mov    %ebx,%eax
      return f;
80102cc8:	83 c4 10             	add    $0x10,%esp
}
80102ccb:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80102cce:	c9                   	leave
80102ccf:	c3                   	ret
  release(&ftable.lock);
80102cd0:	83 ec 0c             	sub    $0xc,%esp
  return 0;
80102cd3:	31 db                	xor    %ebx,%ebx
  release(&ftable.lock);
80102cd5:	68 40 20 11 80       	push   $0x80112040
80102cda:	e8 81 38 00 00       	call   80106560 <release>
}
80102cdf:	89 d8                	mov    %ebx,%eax
  return 0;
80102ce1:	83 c4 10             	add    $0x10,%esp
}
80102ce4:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80102ce7:	c9                   	leave
80102ce8:	c3                   	ret
80102ce9:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi

80102cf0 <filedup>:

// Increment ref count for file f.
struct file*
filedup(struct file *f)
{
80102cf0:	55                   	push   %ebp
80102cf1:	89 e5                	mov    %esp,%ebp
80102cf3:	53                   	push   %ebx
80102cf4:	83 ec 10             	sub    $0x10,%esp
80102cf7:	8b 5d 08             	mov    0x8(%ebp),%ebx
  acquire(&ftable.lock);
80102cfa:	68 40 20 11 80       	push   $0x80112040
80102cff:	e8 bc 38 00 00       	call   801065c0 <acquire>
  if(f->ref < 1)
80102d04:	8b 43 04             	mov    0x4(%ebx),%eax
80102d07:	83 c4 10             	add    $0x10,%esp
80102d0a:	85 c0                	test   %eax,%eax
80102d0c:	7e 1a                	jle    80102d28 <filedup+0x38>
    panic("filedup");
  f->ref++;
80102d0e:	83 c0 01             	add    $0x1,%eax
  release(&ftable.lock);
80102d11:	83 ec 0c             	sub    $0xc,%esp
  f->ref++;
80102d14:	89 43 04             	mov    %eax,0x4(%ebx)
  release(&ftable.lock);
80102d17:	68 40 20 11 80       	push   $0x80112040
80102d1c:	e8 3f 38 00 00       	call   80106560 <release>
  return f;
}
80102d21:	89 d8                	mov    %ebx,%eax
80102d23:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80102d26:	c9                   	leave
80102d27:	c3                   	ret
    panic("filedup");
80102d28:	83 ec 0c             	sub    $0xc,%esp
80102d2b:	68 a0 98 10 80       	push   $0x801098a0
80102d30:	e8 2b f4 ff ff       	call   80102160 <panic>
80102d35:	8d 76 00             	lea    0x0(%esi),%esi
80102d38:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80102d3f:	00 

80102d40 <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
80102d40:	55                   	push   %ebp
80102d41:	89 e5                	mov    %esp,%ebp
80102d43:	57                   	push   %edi
80102d44:	56                   	push   %esi
80102d45:	53                   	push   %ebx
80102d46:	83 ec 28             	sub    $0x28,%esp
80102d49:	8b 5d 08             	mov    0x8(%ebp),%ebx
  struct file ff;

  acquire(&ftable.lock);
80102d4c:	68 40 20 11 80       	push   $0x80112040
80102d51:	e8 6a 38 00 00       	call   801065c0 <acquire>
  if(f->ref < 1)
80102d56:	8b 43 04             	mov    0x4(%ebx),%eax
80102d59:	83 c4 10             	add    $0x10,%esp
80102d5c:	85 c0                	test   %eax,%eax
80102d5e:	0f 8e a8 00 00 00    	jle    80102e0c <fileclose+0xcc>
    panic("fileclose");
  if(--f->ref > 0){
80102d64:	83 e8 01             	sub    $0x1,%eax
80102d67:	89 43 04             	mov    %eax,0x4(%ebx)
80102d6a:	75 44                	jne    80102db0 <fileclose+0x70>
    release(&ftable.lock);
    return;
  }
  ff = *f;
80102d6c:	8b 43 0c             	mov    0xc(%ebx),%eax
  f->ref = 0;
  f->type = FD_NONE;
  release(&ftable.lock);
80102d6f:	83 ec 0c             	sub    $0xc,%esp
  ff = *f;
80102d72:	8b 33                	mov    (%ebx),%esi
  f->type = FD_NONE;
80102d74:	c7 03 00 00 00 00    	movl   $0x0,(%ebx)
  ff = *f;
80102d7a:	0f b6 7b 09          	movzbl 0x9(%ebx),%edi
80102d7e:	89 45 e4             	mov    %eax,-0x1c(%ebp)
80102d81:	8b 43 10             	mov    0x10(%ebx),%eax
80102d84:	89 45 e0             	mov    %eax,-0x20(%ebp)
  release(&ftable.lock);
80102d87:	68 40 20 11 80       	push   $0x80112040
80102d8c:	e8 cf 37 00 00       	call   80106560 <release>

  if(ff.type == FD_PIPE)
80102d91:	83 c4 10             	add    $0x10,%esp
80102d94:	83 fe 01             	cmp    $0x1,%esi
80102d97:	74 57                	je     80102df0 <fileclose+0xb0>
    pipeclose(ff.pipe, ff.writable);
  else if(ff.type == FD_INODE){
80102d99:	83 fe 02             	cmp    $0x2,%esi
80102d9c:	74 2a                	je     80102dc8 <fileclose+0x88>
    begin_op();
    iput(ff.ip);
    end_op();
  }
}
80102d9e:	8d 65 f4             	lea    -0xc(%ebp),%esp
80102da1:	5b                   	pop    %ebx
80102da2:	5e                   	pop    %esi
80102da3:	5f                   	pop    %edi
80102da4:	5d                   	pop    %ebp
80102da5:	c3                   	ret
80102da6:	66 90                	xchg   %ax,%ax
80102da8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80102daf:	00 
    release(&ftable.lock);
80102db0:	c7 45 08 40 20 11 80 	movl   $0x80112040,0x8(%ebp)
}
80102db7:	8d 65 f4             	lea    -0xc(%ebp),%esp
80102dba:	5b                   	pop    %ebx
80102dbb:	5e                   	pop    %esi
80102dbc:	5f                   	pop    %edi
80102dbd:	5d                   	pop    %ebp
    release(&ftable.lock);
80102dbe:	e9 9d 37 00 00       	jmp    80106560 <release>
80102dc3:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
    begin_op();
80102dc8:	e8 d3 1e 00 00       	call   80104ca0 <begin_op>
    iput(ff.ip);
80102dcd:	83 ec 0c             	sub    $0xc,%esp
80102dd0:	ff 75 e0             	push   -0x20(%ebp)
80102dd3:	e8 88 09 00 00       	call   80103760 <iput>
    end_op();
80102dd8:	83 c4 10             	add    $0x10,%esp
}
80102ddb:	8d 65 f4             	lea    -0xc(%ebp),%esp
80102dde:	5b                   	pop    %ebx
80102ddf:	5e                   	pop    %esi
80102de0:	5f                   	pop    %edi
80102de1:	5d                   	pop    %ebp
    end_op();
80102de2:	e9 29 1f 00 00       	jmp    80104d10 <end_op>
80102de7:	90                   	nop
80102de8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80102def:	00 
    pipeclose(ff.pipe, ff.writable);
80102df0:	89 f8                	mov    %edi,%eax
80102df2:	83 ec 08             	sub    $0x8,%esp
80102df5:	0f be c0             	movsbl %al,%eax
80102df8:	50                   	push   %eax
80102df9:	ff 75 e4             	push   -0x1c(%ebp)
80102dfc:	e8 6f 26 00 00       	call   80105470 <pipeclose>
80102e01:	83 c4 10             	add    $0x10,%esp
}
80102e04:	8d 65 f4             	lea    -0xc(%ebp),%esp
80102e07:	5b                   	pop    %ebx
80102e08:	5e                   	pop    %esi
80102e09:	5f                   	pop    %edi
80102e0a:	5d                   	pop    %ebp
80102e0b:	c3                   	ret
    panic("fileclose");
80102e0c:	83 ec 0c             	sub    $0xc,%esp
80102e0f:	68 a8 98 10 80       	push   $0x801098a8
80102e14:	e8 47 f3 ff ff       	call   80102160 <panic>
80102e19:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi

80102e20 <filestat>:

// Get metadata about file f.
int
filestat(struct file *f, struct stat *st)
{
80102e20:	55                   	push   %ebp
80102e21:	89 e5                	mov    %esp,%ebp
80102e23:	53                   	push   %ebx
80102e24:	83 ec 04             	sub    $0x4,%esp
80102e27:	8b 5d 08             	mov    0x8(%ebp),%ebx
  if(f->type == FD_INODE){
80102e2a:	83 3b 02             	cmpl   $0x2,(%ebx)
80102e2d:	75 31                	jne    80102e60 <filestat+0x40>
    ilock(f->ip);
80102e2f:	83 ec 0c             	sub    $0xc,%esp
80102e32:	ff 73 10             	push   0x10(%ebx)
80102e35:	e8 f6 07 00 00       	call   80103630 <ilock>
    stati(f->ip, st);
80102e3a:	58                   	pop    %eax
80102e3b:	5a                   	pop    %edx
80102e3c:	ff 75 0c             	push   0xc(%ebp)
80102e3f:	ff 73 10             	push   0x10(%ebx)
80102e42:	e8 d9 0a 00 00       	call   80103920 <stati>
    iunlock(f->ip);
80102e47:	59                   	pop    %ecx
80102e48:	ff 73 10             	push   0x10(%ebx)
80102e4b:	e8 c0 08 00 00       	call   80103710 <iunlock>
    return 0;
  }
  return -1;
}
80102e50:	8b 5d fc             	mov    -0x4(%ebp),%ebx
    return 0;
80102e53:	83 c4 10             	add    $0x10,%esp
80102e56:	31 c0                	xor    %eax,%eax
}
80102e58:	c9                   	leave
80102e59:	c3                   	ret
80102e5a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
80102e60:	8b 5d fc             	mov    -0x4(%ebp),%ebx
  return -1;
80102e63:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
80102e68:	c9                   	leave
80102e69:	c3                   	ret
80102e6a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi

80102e70 <fileread>:

// Read from file f.
int
fileread(struct file *f, char *addr, int n)
{
80102e70:	55                   	push   %ebp
80102e71:	89 e5                	mov    %esp,%ebp
80102e73:	57                   	push   %edi
80102e74:	56                   	push   %esi
80102e75:	53                   	push   %ebx
80102e76:	83 ec 0c             	sub    $0xc,%esp
80102e79:	8b 5d 08             	mov    0x8(%ebp),%ebx
80102e7c:	8b 75 0c             	mov    0xc(%ebp),%esi
80102e7f:	8b 7d 10             	mov    0x10(%ebp),%edi
  int r;

  if(f->readable == 0)
80102e82:	80 7b 08 00          	cmpb   $0x0,0x8(%ebx)
80102e86:	74 60                	je     80102ee8 <fileread+0x78>
    return -1;
  if(f->type == FD_PIPE)
80102e88:	8b 03                	mov    (%ebx),%eax
80102e8a:	83 f8 01             	cmp    $0x1,%eax
80102e8d:	74 41                	je     80102ed0 <fileread+0x60>
    return piperead(f->pipe, addr, n);
  if(f->type == FD_INODE){
80102e8f:	83 f8 02             	cmp    $0x2,%eax
80102e92:	75 5b                	jne    80102eef <fileread+0x7f>
    ilock(f->ip);
80102e94:	83 ec 0c             	sub    $0xc,%esp
80102e97:	ff 73 10             	push   0x10(%ebx)
80102e9a:	e8 91 07 00 00       	call   80103630 <ilock>
    if((r = readi(f->ip, addr, f->off, n)) > 0)
80102e9f:	57                   	push   %edi
80102ea0:	ff 73 14             	push   0x14(%ebx)
80102ea3:	56                   	push   %esi
80102ea4:	ff 73 10             	push   0x10(%ebx)
80102ea7:	e8 a4 0a 00 00       	call   80103950 <readi>
80102eac:	83 c4 20             	add    $0x20,%esp
80102eaf:	89 c6                	mov    %eax,%esi
80102eb1:	85 c0                	test   %eax,%eax
80102eb3:	7e 03                	jle    80102eb8 <fileread+0x48>
      f->off += r;
80102eb5:	01 43 14             	add    %eax,0x14(%ebx)
    iunlock(f->ip);
80102eb8:	83 ec 0c             	sub    $0xc,%esp
80102ebb:	ff 73 10             	push   0x10(%ebx)
80102ebe:	e8 4d 08 00 00       	call   80103710 <iunlock>
    return r;
80102ec3:	83 c4 10             	add    $0x10,%esp
  }
  panic("fileread");
}
80102ec6:	8d 65 f4             	lea    -0xc(%ebp),%esp
80102ec9:	89 f0                	mov    %esi,%eax
80102ecb:	5b                   	pop    %ebx
80102ecc:	5e                   	pop    %esi
80102ecd:	5f                   	pop    %edi
80102ece:	5d                   	pop    %ebp
80102ecf:	c3                   	ret
    return piperead(f->pipe, addr, n);
80102ed0:	8b 43 0c             	mov    0xc(%ebx),%eax
80102ed3:	89 45 08             	mov    %eax,0x8(%ebp)
}
80102ed6:	8d 65 f4             	lea    -0xc(%ebp),%esp
80102ed9:	5b                   	pop    %ebx
80102eda:	5e                   	pop    %esi
80102edb:	5f                   	pop    %edi
80102edc:	5d                   	pop    %ebp
    return piperead(f->pipe, addr, n);
80102edd:	e9 3e 27 00 00       	jmp    80105620 <piperead>
80102ee2:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
    return -1;
80102ee8:	be ff ff ff ff       	mov    $0xffffffff,%esi
80102eed:	eb d7                	jmp    80102ec6 <fileread+0x56>
  panic("fileread");
80102eef:	83 ec 0c             	sub    $0xc,%esp
80102ef2:	68 b2 98 10 80       	push   $0x801098b2
80102ef7:	e8 64 f2 ff ff       	call   80102160 <panic>
80102efc:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi

80102f00 <filewrite>:

//PAGEBREAK!
// Write to file f.
int
filewrite(struct file *f, char *addr, int n)
{
80102f00:	55                   	push   %ebp
80102f01:	89 e5                	mov    %esp,%ebp
80102f03:	57                   	push   %edi
80102f04:	56                   	push   %esi
80102f05:	53                   	push   %ebx
80102f06:	83 ec 1c             	sub    $0x1c,%esp
80102f09:	8b 45 0c             	mov    0xc(%ebp),%eax
80102f0c:	8b 7d 08             	mov    0x8(%ebp),%edi
80102f0f:	89 45 dc             	mov    %eax,-0x24(%ebp)
80102f12:	8b 45 10             	mov    0x10(%ebp),%eax
80102f15:	89 45 e4             	mov    %eax,-0x1c(%ebp)
  int r;

  if(f->writable == 0)
80102f18:	80 7f 09 00          	cmpb   $0x0,0x9(%edi)
80102f1c:	0f 84 b3 00 00 00    	je     80102fd5 <filewrite+0xd5>
    return -1;
  if(f->type == FD_PIPE)
80102f22:	8b 17                	mov    (%edi),%edx
80102f24:	83 fa 01             	cmp    $0x1,%edx
80102f27:	0f 84 b7 00 00 00    	je     80102fe4 <filewrite+0xe4>
    return pipewrite(f->pipe, addr, n);
  if(f->type == FD_INODE){
80102f2d:	83 fa 02             	cmp    $0x2,%edx
80102f30:	0f 85 c0 00 00 00    	jne    80102ff6 <filewrite+0xf6>
    // and 2 blocks of slop for non-aligned writes.
    // this really belongs lower down, since writei()
    // might be writing a device like the console.
    int max = ((MAXOPBLOCKS-1-1-2) / 2) * 512;
    int i = 0;
    while(i < n){
80102f36:	8b 55 e4             	mov    -0x1c(%ebp),%edx
    int i = 0;
80102f39:	31 f6                	xor    %esi,%esi
    while(i < n){
80102f3b:	85 d2                	test   %edx,%edx
80102f3d:	7f 2e                	jg     80102f6d <filewrite+0x6d>
80102f3f:	e9 8c 00 00 00       	jmp    80102fd0 <filewrite+0xd0>
80102f44:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
        n1 = max;

      begin_op();
      ilock(f->ip);
      if ((r = writei(f->ip, addr + i, f->off, n1)) > 0)
        f->off += r;
80102f48:	01 47 14             	add    %eax,0x14(%edi)
      iunlock(f->ip);
80102f4b:	83 ec 0c             	sub    $0xc,%esp
        f->off += r;
80102f4e:	89 45 e0             	mov    %eax,-0x20(%ebp)
      iunlock(f->ip);
80102f51:	51                   	push   %ecx
80102f52:	e8 b9 07 00 00       	call   80103710 <iunlock>
      end_op();
80102f57:	e8 b4 1d 00 00       	call   80104d10 <end_op>

      if(r < 0)
        break;
      if(r != n1)
80102f5c:	8b 45 e0             	mov    -0x20(%ebp),%eax
80102f5f:	83 c4 10             	add    $0x10,%esp
80102f62:	39 d8                	cmp    %ebx,%eax
80102f64:	75 5d                	jne    80102fc3 <filewrite+0xc3>
        panic("short filewrite");
      i += r;
80102f66:	01 c6                	add    %eax,%esi
    while(i < n){
80102f68:	39 75 e4             	cmp    %esi,-0x1c(%ebp)
80102f6b:	7e 63                	jle    80102fd0 <filewrite+0xd0>
      int n1 = n - i;
80102f6d:	8b 5d e4             	mov    -0x1c(%ebp),%ebx
      if(n1 > max)
80102f70:	b8 00 06 00 00       	mov    $0x600,%eax
      int n1 = n - i;
80102f75:	29 f3                	sub    %esi,%ebx
      if(n1 > max)
80102f77:	39 c3                	cmp    %eax,%ebx
80102f79:	0f 4f d8             	cmovg  %eax,%ebx
      begin_op();
80102f7c:	e8 1f 1d 00 00       	call   80104ca0 <begin_op>
      ilock(f->ip);
80102f81:	83 ec 0c             	sub    $0xc,%esp
80102f84:	ff 77 10             	push   0x10(%edi)
80102f87:	e8 a4 06 00 00       	call   80103630 <ilock>
      if ((r = writei(f->ip, addr + i, f->off, n1)) > 0)
80102f8c:	53                   	push   %ebx
80102f8d:	ff 77 14             	push   0x14(%edi)
80102f90:	8b 45 dc             	mov    -0x24(%ebp),%eax
80102f93:	01 f0                	add    %esi,%eax
80102f95:	50                   	push   %eax
80102f96:	ff 77 10             	push   0x10(%edi)
80102f99:	e8 b2 0a 00 00       	call   80103a50 <writei>
      iunlock(f->ip);
80102f9e:	8b 4f 10             	mov    0x10(%edi),%ecx
      if ((r = writei(f->ip, addr + i, f->off, n1)) > 0)
80102fa1:	83 c4 20             	add    $0x20,%esp
80102fa4:	85 c0                	test   %eax,%eax
80102fa6:	7f a0                	jg     80102f48 <filewrite+0x48>
      iunlock(f->ip);
80102fa8:	83 ec 0c             	sub    $0xc,%esp
80102fab:	89 45 e0             	mov    %eax,-0x20(%ebp)
80102fae:	51                   	push   %ecx
80102faf:	e8 5c 07 00 00       	call   80103710 <iunlock>
      end_op();
80102fb4:	e8 57 1d 00 00       	call   80104d10 <end_op>
      if(r < 0)
80102fb9:	8b 45 e0             	mov    -0x20(%ebp),%eax
80102fbc:	83 c4 10             	add    $0x10,%esp
80102fbf:	85 c0                	test   %eax,%eax
80102fc1:	75 0d                	jne    80102fd0 <filewrite+0xd0>
        panic("short filewrite");
80102fc3:	83 ec 0c             	sub    $0xc,%esp
80102fc6:	68 bb 98 10 80       	push   $0x801098bb
80102fcb:	e8 90 f1 ff ff       	call   80102160 <panic>
    }
    return i == n ? n : -1;
80102fd0:	39 75 e4             	cmp    %esi,-0x1c(%ebp)
80102fd3:	74 05                	je     80102fda <filewrite+0xda>
    return -1;
80102fd5:	be ff ff ff ff       	mov    $0xffffffff,%esi
  }
  panic("filewrite");
}
80102fda:	8d 65 f4             	lea    -0xc(%ebp),%esp
80102fdd:	89 f0                	mov    %esi,%eax
80102fdf:	5b                   	pop    %ebx
80102fe0:	5e                   	pop    %esi
80102fe1:	5f                   	pop    %edi
80102fe2:	5d                   	pop    %ebp
80102fe3:	c3                   	ret
    return pipewrite(f->pipe, addr, n);
80102fe4:	8b 47 0c             	mov    0xc(%edi),%eax
80102fe7:	89 45 08             	mov    %eax,0x8(%ebp)
}
80102fea:	8d 65 f4             	lea    -0xc(%ebp),%esp
80102fed:	5b                   	pop    %ebx
80102fee:	5e                   	pop    %esi
80102fef:	5f                   	pop    %edi
80102ff0:	5d                   	pop    %ebp
    return pipewrite(f->pipe, addr, n);
80102ff1:	e9 1a 25 00 00       	jmp    80105510 <pipewrite>
  panic("filewrite");
80102ff6:	83 ec 0c             	sub    $0xc,%esp
80102ff9:	68 c1 98 10 80       	push   $0x801098c1
80102ffe:	e8 5d f1 ff ff       	call   80102160 <panic>
80103003:	66 90                	xchg   %ax,%ax
80103005:	66 90                	xchg   %ax,%ax
80103007:	66 90                	xchg   %ax,%ax
80103009:	66 90                	xchg   %ax,%ax
8010300b:	66 90                	xchg   %ax,%ax
8010300d:	66 90                	xchg   %ax,%ax
8010300f:	90                   	nop

80103010 <balloc>:
// Blocks.

// Allocate a zeroed disk block.
static uint
balloc(uint dev)
{
80103010:	55                   	push   %ebp
80103011:	89 e5                	mov    %esp,%ebp
80103013:	57                   	push   %edi
80103014:	56                   	push   %esi
80103015:	53                   	push   %ebx
80103016:	83 ec 1c             	sub    $0x1c,%esp
  int b, bi, m;
  struct buf *bp;

  bp = 0;
  for(b = 0; b < sb.size; b += BPB){
80103019:	8b 0d 94 46 11 80    	mov    0x80114694,%ecx
{
8010301f:	89 45 dc             	mov    %eax,-0x24(%ebp)
  for(b = 0; b < sb.size; b += BPB){
80103022:	85 c9                	test   %ecx,%ecx
80103024:	0f 84 8a 00 00 00    	je     801030b4 <balloc+0xa4>
8010302a:	31 ff                	xor    %edi,%edi
    bp = bread(dev, BBLOCK(b, sb));
8010302c:	89 f8                	mov    %edi,%eax
8010302e:	83 ec 08             	sub    $0x8,%esp
80103031:	89 fe                	mov    %edi,%esi
80103033:	c1 f8 0c             	sar    $0xc,%eax
80103036:	03 05 ac 46 11 80    	add    0x801146ac,%eax
8010303c:	50                   	push   %eax
8010303d:	ff 75 dc             	push   -0x24(%ebp)
80103040:	e8 3b e1 ff ff       	call   80101180 <bread>
80103045:	83 c4 10             	add    $0x10,%esp
80103048:	89 7d d8             	mov    %edi,-0x28(%ebp)
8010304b:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
8010304e:	a1 94 46 11 80       	mov    0x80114694,%eax
80103053:	89 45 e0             	mov    %eax,-0x20(%ebp)
80103056:	31 c0                	xor    %eax,%eax
80103058:	eb 32                	jmp    8010308c <balloc+0x7c>
8010305a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
      m = 1 << (bi % 8);
80103060:	89 c1                	mov    %eax,%ecx
80103062:	bb 01 00 00 00       	mov    $0x1,%ebx
      if((bp->data[bi/8] & m) == 0){  // Is block free?
80103067:	8b 7d e4             	mov    -0x1c(%ebp),%edi
      m = 1 << (bi % 8);
8010306a:	83 e1 07             	and    $0x7,%ecx
8010306d:	d3 e3                	shl    %cl,%ebx
      if((bp->data[bi/8] & m) == 0){  // Is block free?
8010306f:	89 c1                	mov    %eax,%ecx
80103071:	c1 f9 03             	sar    $0x3,%ecx
80103074:	0f b6 7c 0f 5c       	movzbl 0x5c(%edi,%ecx,1),%edi
80103079:	89 fa                	mov    %edi,%edx
8010307b:	85 df                	test   %ebx,%edi
8010307d:	74 49                	je     801030c8 <balloc+0xb8>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
8010307f:	83 c0 01             	add    $0x1,%eax
80103082:	83 c6 01             	add    $0x1,%esi
80103085:	3d 00 10 00 00       	cmp    $0x1000,%eax
8010308a:	74 05                	je     80103091 <balloc+0x81>
8010308c:	3b 75 e0             	cmp    -0x20(%ebp),%esi
8010308f:	72 cf                	jb     80103060 <balloc+0x50>
        brelse(bp);
        bzero(dev, b + bi);
        return b + bi;
      }
    }
    brelse(bp);
80103091:	8b 7d d8             	mov    -0x28(%ebp),%edi
80103094:	83 ec 0c             	sub    $0xc,%esp
80103097:	ff 75 e4             	push   -0x1c(%ebp)
  for(b = 0; b < sb.size; b += BPB){
8010309a:	81 c7 00 10 00 00    	add    $0x1000,%edi
    brelse(bp);
801030a0:	e8 3b e1 ff ff       	call   801011e0 <brelse>
  for(b = 0; b < sb.size; b += BPB){
801030a5:	83 c4 10             	add    $0x10,%esp
801030a8:	3b 3d 94 46 11 80    	cmp    0x80114694,%edi
801030ae:	0f 82 78 ff ff ff    	jb     8010302c <balloc+0x1c>
  }
  panic("balloc: out of blocks");
801030b4:	83 ec 0c             	sub    $0xc,%esp
801030b7:	68 cb 98 10 80       	push   $0x801098cb
801030bc:	e8 9f f0 ff ff       	call   80102160 <panic>
801030c1:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
        bp->data[bi/8] |= m;  // Mark block in use.
801030c8:	8b 7d e4             	mov    -0x1c(%ebp),%edi
        log_write(bp);
801030cb:	83 ec 0c             	sub    $0xc,%esp
        bp->data[bi/8] |= m;  // Mark block in use.
801030ce:	09 da                	or     %ebx,%edx
801030d0:	88 54 0f 5c          	mov    %dl,0x5c(%edi,%ecx,1)
        log_write(bp);
801030d4:	57                   	push   %edi
801030d5:	e8 a6 1d 00 00       	call   80104e80 <log_write>
        brelse(bp);
801030da:	89 3c 24             	mov    %edi,(%esp)
801030dd:	e8 fe e0 ff ff       	call   801011e0 <brelse>
  bp = bread(dev, bno);
801030e2:	58                   	pop    %eax
801030e3:	5a                   	pop    %edx
801030e4:	56                   	push   %esi
801030e5:	ff 75 dc             	push   -0x24(%ebp)
801030e8:	e8 93 e0 ff ff       	call   80101180 <bread>
  memset(bp->data, 0, BSIZE);
801030ed:	83 c4 0c             	add    $0xc,%esp
  bp = bread(dev, bno);
801030f0:	89 c3                	mov    %eax,%ebx
  memset(bp->data, 0, BSIZE);
801030f2:	8d 40 5c             	lea    0x5c(%eax),%eax
801030f5:	68 00 02 00 00       	push   $0x200
801030fa:	6a 00                	push   $0x0
801030fc:	50                   	push   %eax
801030fd:	e8 de 35 00 00       	call   801066e0 <memset>
  log_write(bp);
80103102:	89 1c 24             	mov    %ebx,(%esp)
80103105:	e8 76 1d 00 00       	call   80104e80 <log_write>
  brelse(bp);
8010310a:	89 1c 24             	mov    %ebx,(%esp)
8010310d:	e8 ce e0 ff ff       	call   801011e0 <brelse>
}
80103112:	8d 65 f4             	lea    -0xc(%ebp),%esp
80103115:	89 f0                	mov    %esi,%eax
80103117:	5b                   	pop    %ebx
80103118:	5e                   	pop    %esi
80103119:	5f                   	pop    %edi
8010311a:	5d                   	pop    %ebp
8010311b:	c3                   	ret
8010311c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi

80103120 <iget>:
// Find the inode with number inum on device dev
// and return the in-memory copy. Does not lock
// the inode and does not read it from disk.
static struct inode*
iget(uint dev, uint inum)
{
80103120:	55                   	push   %ebp
80103121:	89 e5                	mov    %esp,%ebp
80103123:	57                   	push   %edi
80103124:	89 d7                	mov    %edx,%edi
80103126:	56                   	push   %esi
  struct inode *ip, *empty;

  acquire(&icache.lock);

  // Is the inode already cached?
  empty = 0;
80103127:	31 f6                	xor    %esi,%esi
{
80103129:	53                   	push   %ebx
8010312a:	89 c3                	mov    %eax,%ebx
8010312c:	83 ec 28             	sub    $0x28,%esp
  acquire(&icache.lock);
8010312f:	68 40 2a 11 80       	push   $0x80112a40
80103134:	e8 87 34 00 00       	call   801065c0 <acquire>
80103139:	83 c4 10             	add    $0x10,%esp
  for(ip = &icache.inode[0]; ip < &icache.inode[NINODE]; ip++){
8010313c:	b8 74 2a 11 80       	mov    $0x80112a74,%eax
80103141:	eb 19                	jmp    8010315c <iget+0x3c>
80103143:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
    if(ip->ref > 0 && ip->dev == dev && ip->inum == inum){
80103148:	39 18                	cmp    %ebx,(%eax)
8010314a:	0f 84 b0 00 00 00    	je     80103200 <iget+0xe0>
  for(ip = &icache.inode[0]; ip < &icache.inode[NINODE]; ip++){
80103150:	05 90 00 00 00       	add    $0x90,%eax
80103155:	3d 94 46 11 80       	cmp    $0x80114694,%eax
8010315a:	74 24                	je     80103180 <iget+0x60>
    if(ip->ref > 0 && ip->dev == dev && ip->inum == inum){
8010315c:	8b 50 08             	mov    0x8(%eax),%edx
8010315f:	85 d2                	test   %edx,%edx
80103161:	7f e5                	jg     80103148 <iget+0x28>
      ip->ref++;
      release(&icache.lock);
      return ip;
    }
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
80103163:	89 c1                	mov    %eax,%ecx
80103165:	85 f6                	test   %esi,%esi
80103167:	75 4f                	jne    801031b8 <iget+0x98>
80103169:	85 d2                	test   %edx,%edx
8010316b:	0f 85 be 00 00 00    	jne    8010322f <iget+0x10f>
      empty = ip;
80103171:	89 c6                	mov    %eax,%esi
  for(ip = &icache.inode[0]; ip < &icache.inode[NINODE]; ip++){
80103173:	05 90 00 00 00       	add    $0x90,%eax
80103178:	3d 94 46 11 80       	cmp    $0x80114694,%eax
8010317d:	75 dd                	jne    8010315c <iget+0x3c>
8010317f:	90                   	nop
  }

  // Recycle an inode cache entry.
  if(empty == 0)
80103180:	85 f6                	test   %esi,%esi
80103182:	0f 84 c3 00 00 00    	je     8010324b <iget+0x12b>
  ip = empty;
  ip->dev = dev;
  ip->inum = inum;
  ip->ref = 1;
  ip->valid = 0;
  release(&icache.lock);
80103188:	83 ec 0c             	sub    $0xc,%esp
  ip->dev = dev;
8010318b:	89 1e                	mov    %ebx,(%esi)
  ip->inum = inum;
8010318d:	89 7e 04             	mov    %edi,0x4(%esi)
  ip->ref = 1;
80103190:	c7 46 08 01 00 00 00 	movl   $0x1,0x8(%esi)
  ip->valid = 0;
80103197:	c7 46 4c 00 00 00 00 	movl   $0x0,0x4c(%esi)
  release(&icache.lock);
8010319e:	68 40 2a 11 80       	push   $0x80112a40
801031a3:	e8 b8 33 00 00       	call   80106560 <release>

  return ip;
801031a8:	83 c4 10             	add    $0x10,%esp
}
801031ab:	8d 65 f4             	lea    -0xc(%ebp),%esp
801031ae:	89 f0                	mov    %esi,%eax
801031b0:	5b                   	pop    %ebx
801031b1:	5e                   	pop    %esi
801031b2:	5f                   	pop    %edi
801031b3:	5d                   	pop    %ebp
801031b4:	c3                   	ret
801031b5:	8d 76 00             	lea    0x0(%esi),%esi
  for(ip = &icache.inode[0]; ip < &icache.inode[NINODE]; ip++){
801031b8:	05 90 00 00 00       	add    $0x90,%eax
801031bd:	3d 94 46 11 80       	cmp    $0x80114694,%eax
801031c2:	74 c4                	je     80103188 <iget+0x68>
    if(ip->ref > 0 && ip->dev == dev && ip->inum == inum){
801031c4:	8b 50 08             	mov    0x8(%eax),%edx
801031c7:	85 d2                	test   %edx,%edx
801031c9:	0f 8f 79 ff ff ff    	jg     80103148 <iget+0x28>
  for(ip = &icache.inode[0]; ip < &icache.inode[NINODE]; ip++){
801031cf:	8d 81 20 01 00 00    	lea    0x120(%ecx),%eax
801031d5:	81 f9 74 45 11 80    	cmp    $0x80114574,%ecx
801031db:	74 a3                	je     80103180 <iget+0x60>
    if(ip->ref > 0 && ip->dev == dev && ip->inum == inum){
801031dd:	8b 50 08             	mov    0x8(%eax),%edx
801031e0:	85 d2                	test   %edx,%edx
801031e2:	0f 8f 60 ff ff ff    	jg     80103148 <iget+0x28>
  for(ip = &icache.inode[0]; ip < &icache.inode[NINODE]; ip++){
801031e8:	89 c1                	mov    %eax,%ecx
801031ea:	05 90 00 00 00       	add    $0x90,%eax
801031ef:	3d 94 46 11 80       	cmp    $0x80114694,%eax
801031f4:	75 ce                	jne    801031c4 <iget+0xa4>
801031f6:	eb 90                	jmp    80103188 <iget+0x68>
801031f8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801031ff:	00 
    if(ip->ref > 0 && ip->dev == dev && ip->inum == inum){
80103200:	39 78 04             	cmp    %edi,0x4(%eax)
80103203:	0f 85 47 ff ff ff    	jne    80103150 <iget+0x30>
      release(&icache.lock);
80103209:	83 ec 0c             	sub    $0xc,%esp
      ip->ref++;
8010320c:	83 c2 01             	add    $0x1,%edx
8010320f:	89 45 e4             	mov    %eax,-0x1c(%ebp)
80103212:	89 50 08             	mov    %edx,0x8(%eax)
      release(&icache.lock);
80103215:	68 40 2a 11 80       	push   $0x80112a40
8010321a:	e8 41 33 00 00       	call   80106560 <release>
      return ip;
8010321f:	8b 75 e4             	mov    -0x1c(%ebp),%esi
80103222:	83 c4 10             	add    $0x10,%esp
}
80103225:	8d 65 f4             	lea    -0xc(%ebp),%esp
80103228:	5b                   	pop    %ebx
80103229:	89 f0                	mov    %esi,%eax
8010322b:	5e                   	pop    %esi
8010322c:	5f                   	pop    %edi
8010322d:	5d                   	pop    %ebp
8010322e:	c3                   	ret
  for(ip = &icache.inode[0]; ip < &icache.inode[NINODE]; ip++){
8010322f:	05 90 00 00 00       	add    $0x90,%eax
80103234:	3d 94 46 11 80       	cmp    $0x80114694,%eax
80103239:	74 10                	je     8010324b <iget+0x12b>
    if(ip->ref > 0 && ip->dev == dev && ip->inum == inum){
8010323b:	8b 50 08             	mov    0x8(%eax),%edx
8010323e:	85 d2                	test   %edx,%edx
80103240:	0f 8f 02 ff ff ff    	jg     80103148 <iget+0x28>
80103246:	e9 1e ff ff ff       	jmp    80103169 <iget+0x49>
    panic("iget: no inodes");
8010324b:	83 ec 0c             	sub    $0xc,%esp
8010324e:	68 e1 98 10 80       	push   $0x801098e1
80103253:	e8 08 ef ff ff       	call   80102160 <panic>
80103258:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010325f:	00 

80103260 <bfree>:
{
80103260:	55                   	push   %ebp
80103261:	89 c1                	mov    %eax,%ecx
  bp = bread(dev, BBLOCK(b, sb));
80103263:	89 d0                	mov    %edx,%eax
80103265:	c1 e8 0c             	shr    $0xc,%eax
{
80103268:	89 e5                	mov    %esp,%ebp
8010326a:	56                   	push   %esi
8010326b:	53                   	push   %ebx
  bp = bread(dev, BBLOCK(b, sb));
8010326c:	03 05 ac 46 11 80    	add    0x801146ac,%eax
{
80103272:	89 d3                	mov    %edx,%ebx
  bp = bread(dev, BBLOCK(b, sb));
80103274:	83 ec 08             	sub    $0x8,%esp
80103277:	50                   	push   %eax
80103278:	51                   	push   %ecx
80103279:	e8 02 df ff ff       	call   80101180 <bread>
  m = 1 << (bi % 8);
8010327e:	89 d9                	mov    %ebx,%ecx
  if((bp->data[bi/8] & m) == 0)
80103280:	c1 fb 03             	sar    $0x3,%ebx
80103283:	83 c4 10             	add    $0x10,%esp
  bp = bread(dev, BBLOCK(b, sb));
80103286:	89 c6                	mov    %eax,%esi
  m = 1 << (bi % 8);
80103288:	83 e1 07             	and    $0x7,%ecx
8010328b:	b8 01 00 00 00       	mov    $0x1,%eax
  if((bp->data[bi/8] & m) == 0)
80103290:	81 e3 ff 01 00 00    	and    $0x1ff,%ebx
  m = 1 << (bi % 8);
80103296:	d3 e0                	shl    %cl,%eax
  if((bp->data[bi/8] & m) == 0)
80103298:	0f b6 4c 1e 5c       	movzbl 0x5c(%esi,%ebx,1),%ecx
8010329d:	85 c1                	test   %eax,%ecx
8010329f:	74 23                	je     801032c4 <bfree+0x64>
  bp->data[bi/8] &= ~m;
801032a1:	f7 d0                	not    %eax
  log_write(bp);
801032a3:	83 ec 0c             	sub    $0xc,%esp
  bp->data[bi/8] &= ~m;
801032a6:	21 c8                	and    %ecx,%eax
801032a8:	88 44 1e 5c          	mov    %al,0x5c(%esi,%ebx,1)
  log_write(bp);
801032ac:	56                   	push   %esi
801032ad:	e8 ce 1b 00 00       	call   80104e80 <log_write>
  brelse(bp);
801032b2:	89 34 24             	mov    %esi,(%esp)
801032b5:	e8 26 df ff ff       	call   801011e0 <brelse>
}
801032ba:	83 c4 10             	add    $0x10,%esp
801032bd:	8d 65 f8             	lea    -0x8(%ebp),%esp
801032c0:	5b                   	pop    %ebx
801032c1:	5e                   	pop    %esi
801032c2:	5d                   	pop    %ebp
801032c3:	c3                   	ret
    panic("freeing free block");
801032c4:	83 ec 0c             	sub    $0xc,%esp
801032c7:	68 f1 98 10 80       	push   $0x801098f1
801032cc:	e8 8f ee ff ff       	call   80102160 <panic>
801032d1:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
801032d8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801032df:	00 

801032e0 <bmap>:

// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
static uint
bmap(struct inode *ip, uint bn)
{
801032e0:	55                   	push   %ebp
801032e1:	89 e5                	mov    %esp,%ebp
801032e3:	56                   	push   %esi
801032e4:	89 c6                	mov    %eax,%esi
801032e6:	53                   	push   %ebx
801032e7:	83 ec 10             	sub    $0x10,%esp
  uint addr, *a;
  struct buf *bp;

  if(bn < NDIRECT){
801032ea:	83 fa 0b             	cmp    $0xb,%edx
801032ed:	0f 86 8d 00 00 00    	jbe    80103380 <bmap+0xa0>
    if((addr = ip->addrs[bn]) == 0)
      ip->addrs[bn] = addr = balloc(ip->dev);
    return addr;
  }
  bn -= NDIRECT;
801032f3:	8d 5a f4             	lea    -0xc(%edx),%ebx

  if(bn < NINDIRECT){
801032f6:	83 fb 7f             	cmp    $0x7f,%ebx
801032f9:	0f 87 a8 00 00 00    	ja     801033a7 <bmap+0xc7>
    // Load indirect block, allocating if necessary.
    if((addr = ip->addrs[NDIRECT]) == 0)
801032ff:	8b 80 8c 00 00 00    	mov    0x8c(%eax),%eax
80103305:	85 c0                	test   %eax,%eax
80103307:	74 67                	je     80103370 <bmap+0x90>
      ip->addrs[NDIRECT] = addr = balloc(ip->dev);
    bp = bread(ip->dev, addr);
80103309:	83 ec 08             	sub    $0x8,%esp
8010330c:	50                   	push   %eax
8010330d:	ff 36                	push   (%esi)
8010330f:	e8 6c de ff ff       	call   80101180 <bread>
    a = (uint*)bp->data;
    if((addr = a[bn]) == 0){
80103314:	83 c4 10             	add    $0x10,%esp
80103317:	8d 4c 98 5c          	lea    0x5c(%eax,%ebx,4),%ecx
    bp = bread(ip->dev, addr);
8010331b:	89 c2                	mov    %eax,%edx
    if((addr = a[bn]) == 0){
8010331d:	8b 19                	mov    (%ecx),%ebx
8010331f:	85 db                	test   %ebx,%ebx
80103321:	74 1d                	je     80103340 <bmap+0x60>
      a[bn] = addr = balloc(ip->dev);
      log_write(bp);
    }
    brelse(bp);
80103323:	83 ec 0c             	sub    $0xc,%esp
80103326:	52                   	push   %edx
80103327:	e8 b4 de ff ff       	call   801011e0 <brelse>
8010332c:	83 c4 10             	add    $0x10,%esp
    return addr;
  }

  panic("bmap: out of range");
}
8010332f:	8d 65 f8             	lea    -0x8(%ebp),%esp
80103332:	89 d8                	mov    %ebx,%eax
80103334:	5b                   	pop    %ebx
80103335:	5e                   	pop    %esi
80103336:	5d                   	pop    %ebp
80103337:	c3                   	ret
80103338:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010333f:	00 
80103340:	89 45 f4             	mov    %eax,-0xc(%ebp)
      a[bn] = addr = balloc(ip->dev);
80103343:	8b 06                	mov    (%esi),%eax
80103345:	89 4d f0             	mov    %ecx,-0x10(%ebp)
80103348:	e8 c3 fc ff ff       	call   80103010 <balloc>
8010334d:	8b 4d f0             	mov    -0x10(%ebp),%ecx
      log_write(bp);
80103350:	8b 55 f4             	mov    -0xc(%ebp),%edx
80103353:	83 ec 0c             	sub    $0xc,%esp
      a[bn] = addr = balloc(ip->dev);
80103356:	89 c3                	mov    %eax,%ebx
80103358:	89 01                	mov    %eax,(%ecx)
      log_write(bp);
8010335a:	52                   	push   %edx
8010335b:	e8 20 1b 00 00       	call   80104e80 <log_write>
80103360:	8b 55 f4             	mov    -0xc(%ebp),%edx
80103363:	83 c4 10             	add    $0x10,%esp
80103366:	eb bb                	jmp    80103323 <bmap+0x43>
80103368:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010336f:	00 
      ip->addrs[NDIRECT] = addr = balloc(ip->dev);
80103370:	8b 06                	mov    (%esi),%eax
80103372:	e8 99 fc ff ff       	call   80103010 <balloc>
80103377:	89 86 8c 00 00 00    	mov    %eax,0x8c(%esi)
8010337d:	eb 8a                	jmp    80103309 <bmap+0x29>
8010337f:	90                   	nop
    if((addr = ip->addrs[bn]) == 0)
80103380:	83 c2 14             	add    $0x14,%edx
80103383:	8b 5c 90 0c          	mov    0xc(%eax,%edx,4),%ebx
80103387:	85 db                	test   %ebx,%ebx
80103389:	75 a4                	jne    8010332f <bmap+0x4f>
      ip->addrs[bn] = addr = balloc(ip->dev);
8010338b:	8b 00                	mov    (%eax),%eax
8010338d:	89 55 f4             	mov    %edx,-0xc(%ebp)
80103390:	e8 7b fc ff ff       	call   80103010 <balloc>
80103395:	8b 55 f4             	mov    -0xc(%ebp),%edx
80103398:	89 c3                	mov    %eax,%ebx
8010339a:	89 44 96 0c          	mov    %eax,0xc(%esi,%edx,4)
}
8010339e:	8d 65 f8             	lea    -0x8(%ebp),%esp
801033a1:	89 d8                	mov    %ebx,%eax
801033a3:	5b                   	pop    %ebx
801033a4:	5e                   	pop    %esi
801033a5:	5d                   	pop    %ebp
801033a6:	c3                   	ret
  panic("bmap: out of range");
801033a7:	83 ec 0c             	sub    $0xc,%esp
801033aa:	68 04 99 10 80       	push   $0x80109904
801033af:	e8 ac ed ff ff       	call   80102160 <panic>
801033b4:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
801033b8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801033bf:	00 

801033c0 <readsb>:
{
801033c0:	55                   	push   %ebp
801033c1:	89 e5                	mov    %esp,%ebp
801033c3:	56                   	push   %esi
801033c4:	53                   	push   %ebx
801033c5:	8b 75 0c             	mov    0xc(%ebp),%esi
  bp = bread(dev, 1);
801033c8:	83 ec 08             	sub    $0x8,%esp
801033cb:	6a 01                	push   $0x1
801033cd:	ff 75 08             	push   0x8(%ebp)
801033d0:	e8 ab dd ff ff       	call   80101180 <bread>
  memmove(sb, bp->data, sizeof(*sb));
801033d5:	83 c4 0c             	add    $0xc,%esp
  bp = bread(dev, 1);
801033d8:	89 c3                	mov    %eax,%ebx
  memmove(sb, bp->data, sizeof(*sb));
801033da:	8d 40 5c             	lea    0x5c(%eax),%eax
801033dd:	6a 1c                	push   $0x1c
801033df:	50                   	push   %eax
801033e0:	56                   	push   %esi
801033e1:	e8 8a 33 00 00       	call   80106770 <memmove>
  brelse(bp);
801033e6:	83 c4 10             	add    $0x10,%esp
801033e9:	89 5d 08             	mov    %ebx,0x8(%ebp)
}
801033ec:	8d 65 f8             	lea    -0x8(%ebp),%esp
801033ef:	5b                   	pop    %ebx
801033f0:	5e                   	pop    %esi
801033f1:	5d                   	pop    %ebp
  brelse(bp);
801033f2:	e9 e9 dd ff ff       	jmp    801011e0 <brelse>
801033f7:	90                   	nop
801033f8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801033ff:	00 

80103400 <iinit>:
{
80103400:	55                   	push   %ebp
80103401:	89 e5                	mov    %esp,%ebp
80103403:	53                   	push   %ebx
80103404:	bb 80 2a 11 80       	mov    $0x80112a80,%ebx
80103409:	83 ec 0c             	sub    $0xc,%esp
  initlock(&icache.lock, "icache");
8010340c:	68 17 99 10 80       	push   $0x80109917
80103411:	68 40 2a 11 80       	push   $0x80112a40
80103416:	e8 85 2f 00 00       	call   801063a0 <initlock>
  for(i = 0; i < NINODE; i++) {
8010341b:	83 c4 10             	add    $0x10,%esp
8010341e:	66 90                	xchg   %ax,%ax
    initsleeplock(&icache.inode[i].lock, "inode");
80103420:	83 ec 08             	sub    $0x8,%esp
80103423:	68 1e 99 10 80       	push   $0x8010991e
80103428:	53                   	push   %ebx
  for(i = 0; i < NINODE; i++) {
80103429:	81 c3 90 00 00 00    	add    $0x90,%ebx
    initsleeplock(&icache.inode[i].lock, "inode");
8010342f:	e8 3c 2e 00 00       	call   80106270 <initsleeplock>
  for(i = 0; i < NINODE; i++) {
80103434:	83 c4 10             	add    $0x10,%esp
80103437:	81 fb a0 46 11 80    	cmp    $0x801146a0,%ebx
8010343d:	75 e1                	jne    80103420 <iinit+0x20>
  bp = bread(dev, 1);
8010343f:	83 ec 08             	sub    $0x8,%esp
80103442:	6a 01                	push   $0x1
80103444:	ff 75 08             	push   0x8(%ebp)
80103447:	e8 34 dd ff ff       	call   80101180 <bread>
  memmove(sb, bp->data, sizeof(*sb));
8010344c:	83 c4 0c             	add    $0xc,%esp
  bp = bread(dev, 1);
8010344f:	89 c3                	mov    %eax,%ebx
  memmove(sb, bp->data, sizeof(*sb));
80103451:	8d 40 5c             	lea    0x5c(%eax),%eax
80103454:	6a 1c                	push   $0x1c
80103456:	50                   	push   %eax
80103457:	68 94 46 11 80       	push   $0x80114694
8010345c:	e8 0f 33 00 00       	call   80106770 <memmove>
  brelse(bp);
80103461:	89 1c 24             	mov    %ebx,(%esp)
80103464:	e8 77 dd ff ff       	call   801011e0 <brelse>
  cprintf("sb: size %d nblocks %d ninodes %d nlog %d logstart %d\
80103469:	ff 35 ac 46 11 80    	push   0x801146ac
8010346f:	ff 35 a8 46 11 80    	push   0x801146a8
80103475:	ff 35 a4 46 11 80    	push   0x801146a4
8010347b:	ff 35 a0 46 11 80    	push   0x801146a0
80103481:	ff 35 9c 46 11 80    	push   0x8011469c
80103487:	ff 35 98 46 11 80    	push   0x80114698
8010348d:	ff 35 94 46 11 80    	push   0x80114694
80103493:	68 60 a6 10 80       	push   $0x8010a660
80103498:	e8 f3 ef ff ff       	call   80102490 <cprintf>
}
8010349d:	8b 5d fc             	mov    -0x4(%ebp),%ebx
801034a0:	83 c4 30             	add    $0x30,%esp
801034a3:	c9                   	leave
801034a4:	c3                   	ret
801034a5:	8d 76 00             	lea    0x0(%esi),%esi
801034a8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801034af:	00 

801034b0 <ialloc>:
{
801034b0:	55                   	push   %ebp
801034b1:	89 e5                	mov    %esp,%ebp
801034b3:	57                   	push   %edi
801034b4:	56                   	push   %esi
801034b5:	53                   	push   %ebx
801034b6:	83 ec 1c             	sub    $0x1c,%esp
801034b9:	8b 45 0c             	mov    0xc(%ebp),%eax
801034bc:	8b 75 08             	mov    0x8(%ebp),%esi
801034bf:	89 45 e4             	mov    %eax,-0x1c(%ebp)
  for(inum = 1; inum < sb.ninodes; inum++){
801034c2:	83 3d 9c 46 11 80 01 	cmpl   $0x1,0x8011469c
801034c9:	0f 86 91 00 00 00    	jbe    80103560 <ialloc+0xb0>
801034cf:	bf 01 00 00 00       	mov    $0x1,%edi
801034d4:	eb 21                	jmp    801034f7 <ialloc+0x47>
801034d6:	66 90                	xchg   %ax,%ax
801034d8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801034df:	00 
    brelse(bp);
801034e0:	83 ec 0c             	sub    $0xc,%esp
  for(inum = 1; inum < sb.ninodes; inum++){
801034e3:	83 c7 01             	add    $0x1,%edi
    brelse(bp);
801034e6:	53                   	push   %ebx
801034e7:	e8 f4 dc ff ff       	call   801011e0 <brelse>
  for(inum = 1; inum < sb.ninodes; inum++){
801034ec:	83 c4 10             	add    $0x10,%esp
801034ef:	3b 3d 9c 46 11 80    	cmp    0x8011469c,%edi
801034f5:	73 69                	jae    80103560 <ialloc+0xb0>
    bp = bread(dev, IBLOCK(inum, sb));
801034f7:	89 f8                	mov    %edi,%eax
801034f9:	83 ec 08             	sub    $0x8,%esp
801034fc:	c1 e8 03             	shr    $0x3,%eax
801034ff:	03 05 a8 46 11 80    	add    0x801146a8,%eax
80103505:	50                   	push   %eax
80103506:	56                   	push   %esi
80103507:	e8 74 dc ff ff       	call   80101180 <bread>
    if(dip->type == 0){  // a free inode
8010350c:	83 c4 10             	add    $0x10,%esp
    bp = bread(dev, IBLOCK(inum, sb));
8010350f:	89 c3                	mov    %eax,%ebx
    dip = (struct dinode*)bp->data + inum%IPB;
80103511:	89 f8                	mov    %edi,%eax
80103513:	83 e0 07             	and    $0x7,%eax
80103516:	c1 e0 06             	shl    $0x6,%eax
80103519:	8d 4c 03 5c          	lea    0x5c(%ebx,%eax,1),%ecx
    if(dip->type == 0){  // a free inode
8010351d:	66 83 39 00          	cmpw   $0x0,(%ecx)
80103521:	75 bd                	jne    801034e0 <ialloc+0x30>
      memset(dip, 0, sizeof(*dip));
80103523:	83 ec 04             	sub    $0x4,%esp
80103526:	6a 40                	push   $0x40
80103528:	6a 00                	push   $0x0
8010352a:	51                   	push   %ecx
8010352b:	89 4d e0             	mov    %ecx,-0x20(%ebp)
8010352e:	e8 ad 31 00 00       	call   801066e0 <memset>
      dip->type = type;
80103533:	0f b7 45 e4          	movzwl -0x1c(%ebp),%eax
80103537:	8b 4d e0             	mov    -0x20(%ebp),%ecx
8010353a:	66 89 01             	mov    %ax,(%ecx)
      log_write(bp);   // mark it allocated on the disk
8010353d:	89 1c 24             	mov    %ebx,(%esp)
80103540:	e8 3b 19 00 00       	call   80104e80 <log_write>
      brelse(bp);
80103545:	89 1c 24             	mov    %ebx,(%esp)
80103548:	e8 93 dc ff ff       	call   801011e0 <brelse>
      return iget(dev, inum);
8010354d:	83 c4 10             	add    $0x10,%esp
}
80103550:	8d 65 f4             	lea    -0xc(%ebp),%esp
      return iget(dev, inum);
80103553:	89 fa                	mov    %edi,%edx
}
80103555:	5b                   	pop    %ebx
      return iget(dev, inum);
80103556:	89 f0                	mov    %esi,%eax
}
80103558:	5e                   	pop    %esi
80103559:	5f                   	pop    %edi
8010355a:	5d                   	pop    %ebp
      return iget(dev, inum);
8010355b:	e9 c0 fb ff ff       	jmp    80103120 <iget>
  panic("ialloc: no inodes");
80103560:	83 ec 0c             	sub    $0xc,%esp
80103563:	68 24 99 10 80       	push   $0x80109924
80103568:	e8 f3 eb ff ff       	call   80102160 <panic>
8010356d:	8d 76 00             	lea    0x0(%esi),%esi

80103570 <iupdate>:
{
80103570:	55                   	push   %ebp
80103571:	89 e5                	mov    %esp,%ebp
80103573:	56                   	push   %esi
80103574:	53                   	push   %ebx
80103575:	8b 5d 08             	mov    0x8(%ebp),%ebx
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
80103578:	8b 43 04             	mov    0x4(%ebx),%eax
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
8010357b:	83 c3 5c             	add    $0x5c,%ebx
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
8010357e:	83 ec 08             	sub    $0x8,%esp
80103581:	c1 e8 03             	shr    $0x3,%eax
80103584:	03 05 a8 46 11 80    	add    0x801146a8,%eax
8010358a:	50                   	push   %eax
8010358b:	ff 73 a4             	push   -0x5c(%ebx)
8010358e:	e8 ed db ff ff       	call   80101180 <bread>
  dip->type = ip->type;
80103593:	0f b7 53 f4          	movzwl -0xc(%ebx),%edx
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
80103597:	83 c4 0c             	add    $0xc,%esp
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
8010359a:	89 c6                	mov    %eax,%esi
  dip = (struct dinode*)bp->data + ip->inum%IPB;
8010359c:	8b 43 a8             	mov    -0x58(%ebx),%eax
8010359f:	83 e0 07             	and    $0x7,%eax
801035a2:	c1 e0 06             	shl    $0x6,%eax
  dip->type = ip->type;
801035a5:	66 89 54 06 5c       	mov    %dx,0x5c(%esi,%eax,1)
  dip->major = ip->major;
801035aa:	0f b7 53 f6          	movzwl -0xa(%ebx),%edx
801035ae:	66 89 54 06 5e       	mov    %dx,0x5e(%esi,%eax,1)
  dip->minor = ip->minor;
801035b3:	0f b7 53 f8          	movzwl -0x8(%ebx),%edx
801035b7:	66 89 54 06 60       	mov    %dx,0x60(%esi,%eax,1)
  dip->nlink = ip->nlink;
801035bc:	0f b7 53 fa          	movzwl -0x6(%ebx),%edx
801035c0:	66 89 54 06 62       	mov    %dx,0x62(%esi,%eax,1)
  dip->size = ip->size;
801035c5:	8b 53 fc             	mov    -0x4(%ebx),%edx
801035c8:	89 54 06 64          	mov    %edx,0x64(%esi,%eax,1)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
801035cc:	8d 44 06 68          	lea    0x68(%esi,%eax,1),%eax
801035d0:	6a 34                	push   $0x34
801035d2:	53                   	push   %ebx
801035d3:	50                   	push   %eax
801035d4:	e8 97 31 00 00       	call   80106770 <memmove>
  log_write(bp);
801035d9:	89 34 24             	mov    %esi,(%esp)
801035dc:	e8 9f 18 00 00       	call   80104e80 <log_write>
  brelse(bp);
801035e1:	83 c4 10             	add    $0x10,%esp
801035e4:	89 75 08             	mov    %esi,0x8(%ebp)
}
801035e7:	8d 65 f8             	lea    -0x8(%ebp),%esp
801035ea:	5b                   	pop    %ebx
801035eb:	5e                   	pop    %esi
801035ec:	5d                   	pop    %ebp
  brelse(bp);
801035ed:	e9 ee db ff ff       	jmp    801011e0 <brelse>
801035f2:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
801035f8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801035ff:	00 

80103600 <idup>:
{
80103600:	55                   	push   %ebp
80103601:	89 e5                	mov    %esp,%ebp
80103603:	53                   	push   %ebx
80103604:	83 ec 10             	sub    $0x10,%esp
80103607:	8b 5d 08             	mov    0x8(%ebp),%ebx
  acquire(&icache.lock);
8010360a:	68 40 2a 11 80       	push   $0x80112a40
8010360f:	e8 ac 2f 00 00       	call   801065c0 <acquire>
  ip->ref++;
80103614:	83 43 08 01          	addl   $0x1,0x8(%ebx)
  release(&icache.lock);
80103618:	c7 04 24 40 2a 11 80 	movl   $0x80112a40,(%esp)
8010361f:	e8 3c 2f 00 00       	call   80106560 <release>
}
80103624:	89 d8                	mov    %ebx,%eax
80103626:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80103629:	c9                   	leave
8010362a:	c3                   	ret
8010362b:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi

80103630 <ilock>:
{
80103630:	55                   	push   %ebp
80103631:	89 e5                	mov    %esp,%ebp
80103633:	53                   	push   %ebx
80103634:	83 ec 14             	sub    $0x14,%esp
80103637:	8b 5d 08             	mov    0x8(%ebp),%ebx
  if(ip == 0 || ip->ref < 1)
8010363a:	85 db                	test   %ebx,%ebx
8010363c:	0f 84 bb 00 00 00    	je     801036fd <ilock+0xcd>
80103642:	8b 53 08             	mov    0x8(%ebx),%edx
80103645:	85 d2                	test   %edx,%edx
80103647:	0f 8e b0 00 00 00    	jle    801036fd <ilock+0xcd>
  acquiresleep(&ip->lock);
8010364d:	83 ec 0c             	sub    $0xc,%esp
80103650:	8d 43 0c             	lea    0xc(%ebx),%eax
80103653:	50                   	push   %eax
80103654:	e8 57 2c 00 00       	call   801062b0 <acquiresleep>
  if(ip->valid == 0){
80103659:	8b 43 4c             	mov    0x4c(%ebx),%eax
8010365c:	83 c4 10             	add    $0x10,%esp
8010365f:	85 c0                	test   %eax,%eax
80103661:	74 0d                	je     80103670 <ilock+0x40>
}
80103663:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80103666:	c9                   	leave
80103667:	c3                   	ret
80103668:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010366f:	00 
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
80103670:	8b 43 04             	mov    0x4(%ebx),%eax
80103673:	83 ec 08             	sub    $0x8,%esp
80103676:	c1 e8 03             	shr    $0x3,%eax
80103679:	03 05 a8 46 11 80    	add    0x801146a8,%eax
8010367f:	50                   	push   %eax
80103680:	ff 33                	push   (%ebx)
80103682:	e8 f9 da ff ff       	call   80101180 <bread>
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
80103687:	83 c4 0c             	add    $0xc,%esp
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
8010368a:	89 c2                	mov    %eax,%edx
    dip = (struct dinode*)bp->data + ip->inum%IPB;
8010368c:	8b 43 04             	mov    0x4(%ebx),%eax
8010368f:	89 55 f4             	mov    %edx,-0xc(%ebp)
80103692:	83 e0 07             	and    $0x7,%eax
80103695:	c1 e0 06             	shl    $0x6,%eax
80103698:	8d 44 02 5c          	lea    0x5c(%edx,%eax,1),%eax
    ip->type = dip->type;
8010369c:	0f b7 08             	movzwl (%eax),%ecx
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
8010369f:	83 c0 0c             	add    $0xc,%eax
    ip->type = dip->type;
801036a2:	66 89 4b 50          	mov    %cx,0x50(%ebx)
    ip->major = dip->major;
801036a6:	0f b7 48 f6          	movzwl -0xa(%eax),%ecx
801036aa:	66 89 4b 52          	mov    %cx,0x52(%ebx)
    ip->minor = dip->minor;
801036ae:	0f b7 48 f8          	movzwl -0x8(%eax),%ecx
801036b2:	66 89 4b 54          	mov    %cx,0x54(%ebx)
    ip->nlink = dip->nlink;
801036b6:	0f b7 48 fa          	movzwl -0x6(%eax),%ecx
801036ba:	66 89 4b 56          	mov    %cx,0x56(%ebx)
    ip->size = dip->size;
801036be:	8b 48 fc             	mov    -0x4(%eax),%ecx
801036c1:	89 4b 58             	mov    %ecx,0x58(%ebx)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
801036c4:	6a 34                	push   $0x34
801036c6:	50                   	push   %eax
801036c7:	8d 43 5c             	lea    0x5c(%ebx),%eax
801036ca:	50                   	push   %eax
801036cb:	e8 a0 30 00 00       	call   80106770 <memmove>
    brelse(bp);
801036d0:	8b 55 f4             	mov    -0xc(%ebp),%edx
801036d3:	89 14 24             	mov    %edx,(%esp)
801036d6:	e8 05 db ff ff       	call   801011e0 <brelse>
    ip->valid = 1;
801036db:	c7 43 4c 01 00 00 00 	movl   $0x1,0x4c(%ebx)
    if(ip->type == 0)
801036e2:	83 c4 10             	add    $0x10,%esp
801036e5:	66 83 7b 50 00       	cmpw   $0x0,0x50(%ebx)
801036ea:	0f 85 73 ff ff ff    	jne    80103663 <ilock+0x33>
      panic("ilock: no type");
801036f0:	83 ec 0c             	sub    $0xc,%esp
801036f3:	68 3c 99 10 80       	push   $0x8010993c
801036f8:	e8 63 ea ff ff       	call   80102160 <panic>
    panic("ilock");
801036fd:	83 ec 0c             	sub    $0xc,%esp
80103700:	68 36 99 10 80       	push   $0x80109936
80103705:	e8 56 ea ff ff       	call   80102160 <panic>
8010370a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi

80103710 <iunlock>:
{
80103710:	55                   	push   %ebp
80103711:	89 e5                	mov    %esp,%ebp
80103713:	56                   	push   %esi
80103714:	53                   	push   %ebx
80103715:	8b 5d 08             	mov    0x8(%ebp),%ebx
  if(ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
80103718:	85 db                	test   %ebx,%ebx
8010371a:	74 28                	je     80103744 <iunlock+0x34>
8010371c:	83 ec 0c             	sub    $0xc,%esp
8010371f:	8d 73 0c             	lea    0xc(%ebx),%esi
80103722:	56                   	push   %esi
80103723:	e8 28 2c 00 00       	call   80106350 <holdingsleep>
80103728:	83 c4 10             	add    $0x10,%esp
8010372b:	85 c0                	test   %eax,%eax
8010372d:	74 15                	je     80103744 <iunlock+0x34>
8010372f:	8b 43 08             	mov    0x8(%ebx),%eax
80103732:	85 c0                	test   %eax,%eax
80103734:	7e 0e                	jle    80103744 <iunlock+0x34>
  releasesleep(&ip->lock);
80103736:	89 75 08             	mov    %esi,0x8(%ebp)
}
80103739:	8d 65 f8             	lea    -0x8(%ebp),%esp
8010373c:	5b                   	pop    %ebx
8010373d:	5e                   	pop    %esi
8010373e:	5d                   	pop    %ebp
  releasesleep(&ip->lock);
8010373f:	e9 cc 2b 00 00       	jmp    80106310 <releasesleep>
    panic("iunlock");
80103744:	83 ec 0c             	sub    $0xc,%esp
80103747:	68 4b 99 10 80       	push   $0x8010994b
8010374c:	e8 0f ea ff ff       	call   80102160 <panic>
80103751:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
80103758:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010375f:	00 

80103760 <iput>:
{
80103760:	55                   	push   %ebp
80103761:	89 e5                	mov    %esp,%ebp
80103763:	57                   	push   %edi
80103764:	56                   	push   %esi
80103765:	53                   	push   %ebx
80103766:	83 ec 28             	sub    $0x28,%esp
80103769:	8b 5d 08             	mov    0x8(%ebp),%ebx
  acquiresleep(&ip->lock);
8010376c:	8d 73 0c             	lea    0xc(%ebx),%esi
8010376f:	56                   	push   %esi
80103770:	e8 3b 2b 00 00       	call   801062b0 <acquiresleep>
  if(ip->valid && ip->nlink == 0){
80103775:	8b 53 4c             	mov    0x4c(%ebx),%edx
80103778:	83 c4 10             	add    $0x10,%esp
8010377b:	85 d2                	test   %edx,%edx
8010377d:	74 07                	je     80103786 <iput+0x26>
8010377f:	66 83 7b 56 00       	cmpw   $0x0,0x56(%ebx)
80103784:	74 32                	je     801037b8 <iput+0x58>
  releasesleep(&ip->lock);
80103786:	83 ec 0c             	sub    $0xc,%esp
80103789:	56                   	push   %esi
8010378a:	e8 81 2b 00 00       	call   80106310 <releasesleep>
  acquire(&icache.lock);
8010378f:	c7 04 24 40 2a 11 80 	movl   $0x80112a40,(%esp)
80103796:	e8 25 2e 00 00       	call   801065c0 <acquire>
  ip->ref--;
8010379b:	83 6b 08 01          	subl   $0x1,0x8(%ebx)
  release(&icache.lock);
8010379f:	83 c4 10             	add    $0x10,%esp
801037a2:	c7 45 08 40 2a 11 80 	movl   $0x80112a40,0x8(%ebp)
}
801037a9:	8d 65 f4             	lea    -0xc(%ebp),%esp
801037ac:	5b                   	pop    %ebx
801037ad:	5e                   	pop    %esi
801037ae:	5f                   	pop    %edi
801037af:	5d                   	pop    %ebp
  release(&icache.lock);
801037b0:	e9 ab 2d 00 00       	jmp    80106560 <release>
801037b5:	8d 76 00             	lea    0x0(%esi),%esi
    acquire(&icache.lock);
801037b8:	83 ec 0c             	sub    $0xc,%esp
801037bb:	68 40 2a 11 80       	push   $0x80112a40
801037c0:	e8 fb 2d 00 00       	call   801065c0 <acquire>
    int r = ip->ref;
801037c5:	8b 7b 08             	mov    0x8(%ebx),%edi
    release(&icache.lock);
801037c8:	c7 04 24 40 2a 11 80 	movl   $0x80112a40,(%esp)
801037cf:	e8 8c 2d 00 00       	call   80106560 <release>
    if(r == 1){
801037d4:	83 c4 10             	add    $0x10,%esp
801037d7:	83 ff 01             	cmp    $0x1,%edi
801037da:	75 aa                	jne    80103786 <iput+0x26>
801037dc:	89 f7                	mov    %esi,%edi
801037de:	89 d9                	mov    %ebx,%ecx
801037e0:	8d b3 8c 00 00 00    	lea    0x8c(%ebx),%esi
801037e6:	83 c3 5c             	add    $0x5c,%ebx
801037e9:	eb 0c                	jmp    801037f7 <iput+0x97>
801037eb:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
{
  int i, j;
  struct buf *bp;
  uint *a;

  for(i = 0; i < NDIRECT; i++){
801037f0:	83 c3 04             	add    $0x4,%ebx
801037f3:	39 f3                	cmp    %esi,%ebx
801037f5:	74 21                	je     80103818 <iput+0xb8>
    if(ip->addrs[i]){
801037f7:	8b 13                	mov    (%ebx),%edx
801037f9:	85 d2                	test   %edx,%edx
801037fb:	74 f3                	je     801037f0 <iput+0x90>
      bfree(ip->dev, ip->addrs[i]);
801037fd:	8b 01                	mov    (%ecx),%eax
801037ff:	89 4d e4             	mov    %ecx,-0x1c(%ebp)
80103802:	e8 59 fa ff ff       	call   80103260 <bfree>
      ip->addrs[i] = 0;
80103807:	c7 03 00 00 00 00    	movl   $0x0,(%ebx)
8010380d:	8b 4d e4             	mov    -0x1c(%ebp),%ecx
80103810:	eb de                	jmp    801037f0 <iput+0x90>
80103812:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
    }
  }

  if(ip->addrs[NDIRECT]){
80103818:	8b 81 8c 00 00 00    	mov    0x8c(%ecx),%eax
8010381e:	89 fe                	mov    %edi,%esi
80103820:	89 cb                	mov    %ecx,%ebx
80103822:	85 c0                	test   %eax,%eax
80103824:	75 2d                	jne    80103853 <iput+0xf3>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
  iupdate(ip);
80103826:	83 ec 0c             	sub    $0xc,%esp
  ip->size = 0;
80103829:	c7 43 58 00 00 00 00 	movl   $0x0,0x58(%ebx)
  iupdate(ip);
80103830:	53                   	push   %ebx
80103831:	e8 3a fd ff ff       	call   80103570 <iupdate>
      ip->type = 0;
80103836:	31 c0                	xor    %eax,%eax
80103838:	66 89 43 50          	mov    %ax,0x50(%ebx)
      iupdate(ip);
8010383c:	89 1c 24             	mov    %ebx,(%esp)
8010383f:	e8 2c fd ff ff       	call   80103570 <iupdate>
      ip->valid = 0;
80103844:	c7 43 4c 00 00 00 00 	movl   $0x0,0x4c(%ebx)
8010384b:	83 c4 10             	add    $0x10,%esp
8010384e:	e9 33 ff ff ff       	jmp    80103786 <iput+0x26>
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
80103853:	83 ec 08             	sub    $0x8,%esp
80103856:	50                   	push   %eax
80103857:	ff 31                	push   (%ecx)
80103859:	e8 22 d9 ff ff       	call   80101180 <bread>
    for(j = 0; j < NINDIRECT; j++){
8010385e:	83 c4 10             	add    $0x10,%esp
80103861:	89 d9                	mov    %ebx,%ecx
80103863:	89 7d e0             	mov    %edi,-0x20(%ebp)
80103866:	89 45 dc             	mov    %eax,-0x24(%ebp)
80103869:	8d 70 5c             	lea    0x5c(%eax),%esi
8010386c:	8d 98 5c 02 00 00    	lea    0x25c(%eax),%ebx
80103872:	eb 13                	jmp    80103887 <iput+0x127>
80103874:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
80103878:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010387f:	00 
80103880:	83 c6 04             	add    $0x4,%esi
80103883:	39 de                	cmp    %ebx,%esi
80103885:	74 15                	je     8010389c <iput+0x13c>
      if(a[j])
80103887:	8b 16                	mov    (%esi),%edx
80103889:	85 d2                	test   %edx,%edx
8010388b:	74 f3                	je     80103880 <iput+0x120>
        bfree(ip->dev, a[j]);
8010388d:	8b 01                	mov    (%ecx),%eax
8010388f:	89 4d e4             	mov    %ecx,-0x1c(%ebp)
80103892:	e8 c9 f9 ff ff       	call   80103260 <bfree>
80103897:	8b 4d e4             	mov    -0x1c(%ebp),%ecx
8010389a:	eb e4                	jmp    80103880 <iput+0x120>
    brelse(bp);
8010389c:	8b 45 dc             	mov    -0x24(%ebp),%eax
8010389f:	83 ec 0c             	sub    $0xc,%esp
801038a2:	8b 75 e0             	mov    -0x20(%ebp),%esi
801038a5:	89 cb                	mov    %ecx,%ebx
801038a7:	50                   	push   %eax
801038a8:	e8 33 d9 ff ff       	call   801011e0 <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
801038ad:	8b 93 8c 00 00 00    	mov    0x8c(%ebx),%edx
801038b3:	8b 03                	mov    (%ebx),%eax
801038b5:	e8 a6 f9 ff ff       	call   80103260 <bfree>
    ip->addrs[NDIRECT] = 0;
801038ba:	83 c4 10             	add    $0x10,%esp
801038bd:	c7 83 8c 00 00 00 00 	movl   $0x0,0x8c(%ebx)
801038c4:	00 00 00 
801038c7:	e9 5a ff ff ff       	jmp    80103826 <iput+0xc6>
801038cc:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi

801038d0 <iunlockput>:
{
801038d0:	55                   	push   %ebp
801038d1:	89 e5                	mov    %esp,%ebp
801038d3:	56                   	push   %esi
801038d4:	53                   	push   %ebx
801038d5:	8b 5d 08             	mov    0x8(%ebp),%ebx
  if(ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
801038d8:	85 db                	test   %ebx,%ebx
801038da:	74 34                	je     80103910 <iunlockput+0x40>
801038dc:	83 ec 0c             	sub    $0xc,%esp
801038df:	8d 73 0c             	lea    0xc(%ebx),%esi
801038e2:	56                   	push   %esi
801038e3:	e8 68 2a 00 00       	call   80106350 <holdingsleep>
801038e8:	83 c4 10             	add    $0x10,%esp
801038eb:	85 c0                	test   %eax,%eax
801038ed:	74 21                	je     80103910 <iunlockput+0x40>
801038ef:	8b 43 08             	mov    0x8(%ebx),%eax
801038f2:	85 c0                	test   %eax,%eax
801038f4:	7e 1a                	jle    80103910 <iunlockput+0x40>
  releasesleep(&ip->lock);
801038f6:	83 ec 0c             	sub    $0xc,%esp
801038f9:	56                   	push   %esi
801038fa:	e8 11 2a 00 00       	call   80106310 <releasesleep>
  iput(ip);
801038ff:	83 c4 10             	add    $0x10,%esp
80103902:	89 5d 08             	mov    %ebx,0x8(%ebp)
}
80103905:	8d 65 f8             	lea    -0x8(%ebp),%esp
80103908:	5b                   	pop    %ebx
80103909:	5e                   	pop    %esi
8010390a:	5d                   	pop    %ebp
  iput(ip);
8010390b:	e9 50 fe ff ff       	jmp    80103760 <iput>
    panic("iunlock");
80103910:	83 ec 0c             	sub    $0xc,%esp
80103913:	68 4b 99 10 80       	push   $0x8010994b
80103918:	e8 43 e8 ff ff       	call   80102160 <panic>
8010391d:	8d 76 00             	lea    0x0(%esi),%esi

80103920 <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
80103920:	55                   	push   %ebp
80103921:	89 e5                	mov    %esp,%ebp
80103923:	8b 55 08             	mov    0x8(%ebp),%edx
80103926:	8b 45 0c             	mov    0xc(%ebp),%eax
  st->dev = ip->dev;
80103929:	8b 0a                	mov    (%edx),%ecx
8010392b:	89 48 04             	mov    %ecx,0x4(%eax)
  st->ino = ip->inum;
8010392e:	8b 4a 04             	mov    0x4(%edx),%ecx
80103931:	89 48 08             	mov    %ecx,0x8(%eax)
  st->type = ip->type;
80103934:	0f b7 4a 50          	movzwl 0x50(%edx),%ecx
80103938:	66 89 08             	mov    %cx,(%eax)
  st->nlink = ip->nlink;
8010393b:	0f b7 4a 56          	movzwl 0x56(%edx),%ecx
8010393f:	66 89 48 0c          	mov    %cx,0xc(%eax)
  st->size = ip->size;
80103943:	8b 52 58             	mov    0x58(%edx),%edx
80103946:	89 50 10             	mov    %edx,0x10(%eax)
}
80103949:	5d                   	pop    %ebp
8010394a:	c3                   	ret
8010394b:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi

80103950 <readi>:
//PAGEBREAK!
// Read data from inode.
// Caller must hold ip->lock.
int
readi(struct inode *ip, char *dst, uint off, uint n)
{
80103950:	55                   	push   %ebp
80103951:	89 e5                	mov    %esp,%ebp
80103953:	57                   	push   %edi
80103954:	56                   	push   %esi
80103955:	53                   	push   %ebx
80103956:	83 ec 1c             	sub    $0x1c,%esp
80103959:	8b 45 0c             	mov    0xc(%ebp),%eax
8010395c:	8b 75 08             	mov    0x8(%ebp),%esi
8010395f:	8b 7d 10             	mov    0x10(%ebp),%edi
80103962:	89 45 e0             	mov    %eax,-0x20(%ebp)
80103965:	8b 45 14             	mov    0x14(%ebp),%eax
80103968:	89 75 d8             	mov    %esi,-0x28(%ebp)
  uint tot, m;
  struct buf *bp;

  if(ip->type == T_DEV){
8010396b:	66 83 7e 50 03       	cmpw   $0x3,0x50(%esi)
80103970:	0f 84 aa 00 00 00    	je     80103a20 <readi+0xd0>
    if(ip->major < 0 || ip->major >= NDEV || !devsw[ip->major].read)
      return -1;
    return devsw[ip->major].read(ip, dst, n);
  }

  if(off > ip->size || off + n < off)
80103976:	8b 75 d8             	mov    -0x28(%ebp),%esi
80103979:	8b 56 58             	mov    0x58(%esi),%edx
8010397c:	39 fa                	cmp    %edi,%edx
8010397e:	0f 82 bd 00 00 00    	jb     80103a41 <readi+0xf1>
80103984:	89 f9                	mov    %edi,%ecx
80103986:	31 db                	xor    %ebx,%ebx
80103988:	01 c1                	add    %eax,%ecx
8010398a:	0f 92 c3             	setb   %bl
8010398d:	89 5d e4             	mov    %ebx,-0x1c(%ebp)
80103990:	0f 82 ab 00 00 00    	jb     80103a41 <readi+0xf1>
    return -1;
  if(off + n > ip->size)
    n = ip->size - off;
80103996:	89 d3                	mov    %edx,%ebx
80103998:	29 fb                	sub    %edi,%ebx
8010399a:	39 ca                	cmp    %ecx,%edx
8010399c:	0f 42 c3             	cmovb  %ebx,%eax

  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
8010399f:	85 c0                	test   %eax,%eax
801039a1:	74 73                	je     80103a16 <readi+0xc6>
    bp = bread(ip->dev, bmap(ip, off/BSIZE));
    m = min(n - tot, BSIZE - off%BSIZE);
801039a3:	8b 75 e4             	mov    -0x1c(%ebp),%esi
801039a6:	89 45 e4             	mov    %eax,-0x1c(%ebp)
801039a9:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
    bp = bread(ip->dev, bmap(ip, off/BSIZE));
801039b0:	8b 5d d8             	mov    -0x28(%ebp),%ebx
801039b3:	89 fa                	mov    %edi,%edx
801039b5:	c1 ea 09             	shr    $0x9,%edx
801039b8:	89 d8                	mov    %ebx,%eax
801039ba:	e8 21 f9 ff ff       	call   801032e0 <bmap>
801039bf:	83 ec 08             	sub    $0x8,%esp
801039c2:	50                   	push   %eax
801039c3:	ff 33                	push   (%ebx)
801039c5:	e8 b6 d7 ff ff       	call   80101180 <bread>
    m = min(n - tot, BSIZE - off%BSIZE);
801039ca:	8b 5d e4             	mov    -0x1c(%ebp),%ebx
801039cd:	b9 00 02 00 00       	mov    $0x200,%ecx
    bp = bread(ip->dev, bmap(ip, off/BSIZE));
801039d2:	89 c2                	mov    %eax,%edx
    m = min(n - tot, BSIZE - off%BSIZE);
801039d4:	89 f8                	mov    %edi,%eax
801039d6:	25 ff 01 00 00       	and    $0x1ff,%eax
801039db:	29 f3                	sub    %esi,%ebx
801039dd:	29 c1                	sub    %eax,%ecx
    memmove(dst, bp->data + off%BSIZE, m);
801039df:	8d 44 02 5c          	lea    0x5c(%edx,%eax,1),%eax
    m = min(n - tot, BSIZE - off%BSIZE);
801039e3:	39 d9                	cmp    %ebx,%ecx
801039e5:	0f 46 d9             	cmovbe %ecx,%ebx
    memmove(dst, bp->data + off%BSIZE, m);
801039e8:	83 c4 0c             	add    $0xc,%esp
801039eb:	53                   	push   %ebx
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
801039ec:	01 de                	add    %ebx,%esi
801039ee:	01 df                	add    %ebx,%edi
    memmove(dst, bp->data + off%BSIZE, m);
801039f0:	89 55 dc             	mov    %edx,-0x24(%ebp)
801039f3:	50                   	push   %eax
801039f4:	ff 75 e0             	push   -0x20(%ebp)
801039f7:	e8 74 2d 00 00       	call   80106770 <memmove>
    brelse(bp);
801039fc:	8b 55 dc             	mov    -0x24(%ebp),%edx
801039ff:	89 14 24             	mov    %edx,(%esp)
80103a02:	e8 d9 d7 ff ff       	call   801011e0 <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
80103a07:	01 5d e0             	add    %ebx,-0x20(%ebp)
80103a0a:	8b 5d e4             	mov    -0x1c(%ebp),%ebx
80103a0d:	83 c4 10             	add    $0x10,%esp
80103a10:	39 de                	cmp    %ebx,%esi
80103a12:	72 9c                	jb     801039b0 <readi+0x60>
80103a14:	89 d8                	mov    %ebx,%eax
  }
  return n;
}
80103a16:	8d 65 f4             	lea    -0xc(%ebp),%esp
80103a19:	5b                   	pop    %ebx
80103a1a:	5e                   	pop    %esi
80103a1b:	5f                   	pop    %edi
80103a1c:	5d                   	pop    %ebp
80103a1d:	c3                   	ret
80103a1e:	66 90                	xchg   %ax,%ax
    if(ip->major < 0 || ip->major >= NDEV || !devsw[ip->major].read)
80103a20:	0f bf 56 52          	movswl 0x52(%esi),%edx
80103a24:	66 83 fa 09          	cmp    $0x9,%dx
80103a28:	77 17                	ja     80103a41 <readi+0xf1>
80103a2a:	8b 14 d5 e0 29 11 80 	mov    -0x7feed620(,%edx,8),%edx
80103a31:	85 d2                	test   %edx,%edx
80103a33:	74 0c                	je     80103a41 <readi+0xf1>
    return devsw[ip->major].read(ip, dst, n);
80103a35:	89 45 10             	mov    %eax,0x10(%ebp)
}
80103a38:	8d 65 f4             	lea    -0xc(%ebp),%esp
80103a3b:	5b                   	pop    %ebx
80103a3c:	5e                   	pop    %esi
80103a3d:	5f                   	pop    %edi
80103a3e:	5d                   	pop    %ebp
    return devsw[ip->major].read(ip, dst, n);
80103a3f:	ff e2                	jmp    *%edx
      return -1;
80103a41:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80103a46:	eb ce                	jmp    80103a16 <readi+0xc6>
80103a48:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80103a4f:	00 

80103a50 <writei>:
// PAGEBREAK!
// Write data to inode.
// Caller must hold ip->lock.
int
writei(struct inode *ip, char *src, uint off, uint n)
{
80103a50:	55                   	push   %ebp
80103a51:	89 e5                	mov    %esp,%ebp
80103a53:	57                   	push   %edi
80103a54:	56                   	push   %esi
80103a55:	53                   	push   %ebx
80103a56:	83 ec 1c             	sub    $0x1c,%esp
80103a59:	8b 7d 0c             	mov    0xc(%ebp),%edi
80103a5c:	8b 75 14             	mov    0x14(%ebp),%esi
80103a5f:	8b 45 08             	mov    0x8(%ebp),%eax
80103a62:	89 7d dc             	mov    %edi,-0x24(%ebp)
80103a65:	8b 7d 10             	mov    0x10(%ebp),%edi
80103a68:	89 75 e0             	mov    %esi,-0x20(%ebp)
  uint tot, m;
  struct buf *bp;

  if(ip->type == T_DEV){
80103a6b:	66 83 78 50 03       	cmpw   $0x3,0x50(%eax)
80103a70:	0f 84 ba 00 00 00    	je     80103b30 <writei+0xe0>
    if(ip->major < 0 || ip->major >= NDEV || !devsw[ip->major].write)
      return -1;
    return devsw[ip->major].write(ip, src, n);
  }

  if(off > ip->size || off + n < off)
80103a76:	39 78 58             	cmp    %edi,0x58(%eax)
80103a79:	0f 82 ea 00 00 00    	jb     80103b69 <writei+0x119>
    return -1;
  if(off + n > MAXFILE*BSIZE)
80103a7f:	8b 75 e0             	mov    -0x20(%ebp),%esi
80103a82:	89 f2                	mov    %esi,%edx
80103a84:	01 fa                	add    %edi,%edx
80103a86:	0f 82 dd 00 00 00    	jb     80103b69 <writei+0x119>
80103a8c:	81 fa 00 18 01 00    	cmp    $0x11800,%edx
80103a92:	0f 87 d1 00 00 00    	ja     80103b69 <writei+0x119>
    return -1;

  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
80103a98:	85 f6                	test   %esi,%esi
80103a9a:	0f 84 81 00 00 00    	je     80103b21 <writei+0xd1>
80103aa0:	c7 45 e4 00 00 00 00 	movl   $0x0,-0x1c(%ebp)
    bp = bread(ip->dev, bmap(ip, off/BSIZE));
    m = min(n - tot, BSIZE - off%BSIZE);
80103aa7:	89 45 d8             	mov    %eax,-0x28(%ebp)
80103aaa:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
    bp = bread(ip->dev, bmap(ip, off/BSIZE));
80103ab0:	8b 75 d8             	mov    -0x28(%ebp),%esi
80103ab3:	89 fa                	mov    %edi,%edx
80103ab5:	c1 ea 09             	shr    $0x9,%edx
80103ab8:	89 f0                	mov    %esi,%eax
80103aba:	e8 21 f8 ff ff       	call   801032e0 <bmap>
80103abf:	83 ec 08             	sub    $0x8,%esp
80103ac2:	50                   	push   %eax
80103ac3:	ff 36                	push   (%esi)
80103ac5:	e8 b6 d6 ff ff       	call   80101180 <bread>
    m = min(n - tot, BSIZE - off%BSIZE);
80103aca:	b9 00 02 00 00       	mov    $0x200,%ecx
80103acf:	8b 5d e0             	mov    -0x20(%ebp),%ebx
80103ad2:	2b 5d e4             	sub    -0x1c(%ebp),%ebx
    bp = bread(ip->dev, bmap(ip, off/BSIZE));
80103ad5:	89 c6                	mov    %eax,%esi
    m = min(n - tot, BSIZE - off%BSIZE);
80103ad7:	89 f8                	mov    %edi,%eax
80103ad9:	25 ff 01 00 00       	and    $0x1ff,%eax
80103ade:	29 c1                	sub    %eax,%ecx
    memmove(bp->data + off%BSIZE, src, m);
80103ae0:	8d 44 06 5c          	lea    0x5c(%esi,%eax,1),%eax
    m = min(n - tot, BSIZE - off%BSIZE);
80103ae4:	39 d9                	cmp    %ebx,%ecx
80103ae6:	0f 46 d9             	cmovbe %ecx,%ebx
    memmove(bp->data + off%BSIZE, src, m);
80103ae9:	83 c4 0c             	add    $0xc,%esp
80103aec:	53                   	push   %ebx
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
80103aed:	01 df                	add    %ebx,%edi
    memmove(bp->data + off%BSIZE, src, m);
80103aef:	ff 75 dc             	push   -0x24(%ebp)
80103af2:	50                   	push   %eax
80103af3:	e8 78 2c 00 00       	call   80106770 <memmove>
    log_write(bp);
80103af8:	89 34 24             	mov    %esi,(%esp)
80103afb:	e8 80 13 00 00       	call   80104e80 <log_write>
    brelse(bp);
80103b00:	89 34 24             	mov    %esi,(%esp)
80103b03:	e8 d8 d6 ff ff       	call   801011e0 <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
80103b08:	01 5d e4             	add    %ebx,-0x1c(%ebp)
80103b0b:	83 c4 10             	add    $0x10,%esp
80103b0e:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80103b11:	01 5d dc             	add    %ebx,-0x24(%ebp)
80103b14:	3b 45 e0             	cmp    -0x20(%ebp),%eax
80103b17:	72 97                	jb     80103ab0 <writei+0x60>
  }

  if(n > 0 && off > ip->size){
80103b19:	8b 45 d8             	mov    -0x28(%ebp),%eax
80103b1c:	39 78 58             	cmp    %edi,0x58(%eax)
80103b1f:	72 37                	jb     80103b58 <writei+0x108>
    ip->size = off;
    iupdate(ip);
  }
  return n;
80103b21:	8b 45 e0             	mov    -0x20(%ebp),%eax
}
80103b24:	8d 65 f4             	lea    -0xc(%ebp),%esp
80103b27:	5b                   	pop    %ebx
80103b28:	5e                   	pop    %esi
80103b29:	5f                   	pop    %edi
80103b2a:	5d                   	pop    %ebp
80103b2b:	c3                   	ret
80103b2c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
    if(ip->major < 0 || ip->major >= NDEV || !devsw[ip->major].write)
80103b30:	0f bf 40 52          	movswl 0x52(%eax),%eax
80103b34:	66 83 f8 09          	cmp    $0x9,%ax
80103b38:	77 2f                	ja     80103b69 <writei+0x119>
80103b3a:	8b 04 c5 e4 29 11 80 	mov    -0x7feed61c(,%eax,8),%eax
80103b41:	85 c0                	test   %eax,%eax
80103b43:	74 24                	je     80103b69 <writei+0x119>
    return devsw[ip->major].write(ip, src, n);
80103b45:	89 75 10             	mov    %esi,0x10(%ebp)
}
80103b48:	8d 65 f4             	lea    -0xc(%ebp),%esp
80103b4b:	5b                   	pop    %ebx
80103b4c:	5e                   	pop    %esi
80103b4d:	5f                   	pop    %edi
80103b4e:	5d                   	pop    %ebp
    return devsw[ip->major].write(ip, src, n);
80103b4f:	ff e0                	jmp    *%eax
80103b51:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
    iupdate(ip);
80103b58:	83 ec 0c             	sub    $0xc,%esp
    ip->size = off;
80103b5b:	89 78 58             	mov    %edi,0x58(%eax)
    iupdate(ip);
80103b5e:	50                   	push   %eax
80103b5f:	e8 0c fa ff ff       	call   80103570 <iupdate>
80103b64:	83 c4 10             	add    $0x10,%esp
80103b67:	eb b8                	jmp    80103b21 <writei+0xd1>
      return -1;
80103b69:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80103b6e:	eb b4                	jmp    80103b24 <writei+0xd4>

80103b70 <namecmp>:
//PAGEBREAK!
// Directories

int
namecmp(const char *s, const char *t)
{
80103b70:	55                   	push   %ebp
80103b71:	89 e5                	mov    %esp,%ebp
80103b73:	83 ec 0c             	sub    $0xc,%esp
  return strncmp(s, t, DIRSIZ);
80103b76:	6a 0e                	push   $0xe
80103b78:	ff 75 0c             	push   0xc(%ebp)
80103b7b:	ff 75 08             	push   0x8(%ebp)
80103b7e:	e8 5d 2c 00 00       	call   801067e0 <strncmp>
}
80103b83:	c9                   	leave
80103b84:	c3                   	ret
80103b85:	8d 76 00             	lea    0x0(%esi),%esi
80103b88:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80103b8f:	00 

80103b90 <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode*
dirlookup(struct inode *dp, char *name, uint *poff)
{
80103b90:	55                   	push   %ebp
80103b91:	89 e5                	mov    %esp,%ebp
80103b93:	57                   	push   %edi
80103b94:	56                   	push   %esi
80103b95:	53                   	push   %ebx
80103b96:	83 ec 1c             	sub    $0x1c,%esp
80103b99:	8b 5d 08             	mov    0x8(%ebp),%ebx
  uint off, inum;
  struct dirent de;

  if(dp->type != T_DIR)
80103b9c:	66 83 7b 50 01       	cmpw   $0x1,0x50(%ebx)
80103ba1:	0f 85 8d 00 00 00    	jne    80103c34 <dirlookup+0xa4>
    panic("dirlookup not DIR");

  for(off = 0; off < dp->size; off += sizeof(de)){
80103ba7:	8b 53 58             	mov    0x58(%ebx),%edx
80103baa:	31 ff                	xor    %edi,%edi
80103bac:	8d 75 d8             	lea    -0x28(%ebp),%esi
80103baf:	85 d2                	test   %edx,%edx
80103bb1:	74 46                	je     80103bf9 <dirlookup+0x69>
80103bb3:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
80103bb8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80103bbf:	00 
    if(readi(dp, (char*)&de, off, sizeof(de)) != sizeof(de))
80103bc0:	6a 10                	push   $0x10
80103bc2:	57                   	push   %edi
80103bc3:	56                   	push   %esi
80103bc4:	53                   	push   %ebx
80103bc5:	e8 86 fd ff ff       	call   80103950 <readi>
80103bca:	83 c4 10             	add    $0x10,%esp
80103bcd:	83 f8 10             	cmp    $0x10,%eax
80103bd0:	75 55                	jne    80103c27 <dirlookup+0x97>
      panic("dirlookup read");
    if(de.inum == 0)
80103bd2:	66 83 7d d8 00       	cmpw   $0x0,-0x28(%ebp)
80103bd7:	74 18                	je     80103bf1 <dirlookup+0x61>
  return strncmp(s, t, DIRSIZ);
80103bd9:	83 ec 04             	sub    $0x4,%esp
80103bdc:	8d 45 da             	lea    -0x26(%ebp),%eax
80103bdf:	6a 0e                	push   $0xe
80103be1:	50                   	push   %eax
80103be2:	ff 75 0c             	push   0xc(%ebp)
80103be5:	e8 f6 2b 00 00       	call   801067e0 <strncmp>
      continue;
    if(namecmp(name, de.name) == 0){
80103bea:	83 c4 10             	add    $0x10,%esp
80103bed:	85 c0                	test   %eax,%eax
80103bef:	74 17                	je     80103c08 <dirlookup+0x78>
  for(off = 0; off < dp->size; off += sizeof(de)){
80103bf1:	83 c7 10             	add    $0x10,%edi
80103bf4:	3b 7b 58             	cmp    0x58(%ebx),%edi
80103bf7:	72 c7                	jb     80103bc0 <dirlookup+0x30>
      return iget(dp->dev, inum);
    }
  }

  return 0;
}
80103bf9:	8d 65 f4             	lea    -0xc(%ebp),%esp
  return 0;
80103bfc:	31 c0                	xor    %eax,%eax
}
80103bfe:	5b                   	pop    %ebx
80103bff:	5e                   	pop    %esi
80103c00:	5f                   	pop    %edi
80103c01:	5d                   	pop    %ebp
80103c02:	c3                   	ret
80103c03:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
      if(poff)
80103c08:	8b 45 10             	mov    0x10(%ebp),%eax
80103c0b:	85 c0                	test   %eax,%eax
80103c0d:	74 05                	je     80103c14 <dirlookup+0x84>
        *poff = off;
80103c0f:	8b 45 10             	mov    0x10(%ebp),%eax
80103c12:	89 38                	mov    %edi,(%eax)
      inum = de.inum;
80103c14:	0f b7 55 d8          	movzwl -0x28(%ebp),%edx
      return iget(dp->dev, inum);
80103c18:	8b 03                	mov    (%ebx),%eax
80103c1a:	e8 01 f5 ff ff       	call   80103120 <iget>
}
80103c1f:	8d 65 f4             	lea    -0xc(%ebp),%esp
80103c22:	5b                   	pop    %ebx
80103c23:	5e                   	pop    %esi
80103c24:	5f                   	pop    %edi
80103c25:	5d                   	pop    %ebp
80103c26:	c3                   	ret
      panic("dirlookup read");
80103c27:	83 ec 0c             	sub    $0xc,%esp
80103c2a:	68 65 99 10 80       	push   $0x80109965
80103c2f:	e8 2c e5 ff ff       	call   80102160 <panic>
    panic("dirlookup not DIR");
80103c34:	83 ec 0c             	sub    $0xc,%esp
80103c37:	68 53 99 10 80       	push   $0x80109953
80103c3c:	e8 1f e5 ff ff       	call   80102160 <panic>
80103c41:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
80103c48:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80103c4f:	00 

80103c50 <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode*
namex(char *path, int nameiparent, char *name)
{
80103c50:	55                   	push   %ebp
80103c51:	89 e5                	mov    %esp,%ebp
80103c53:	57                   	push   %edi
80103c54:	56                   	push   %esi
80103c55:	53                   	push   %ebx
80103c56:	89 c3                	mov    %eax,%ebx
80103c58:	83 ec 1c             	sub    $0x1c,%esp
80103c5b:	89 55 dc             	mov    %edx,-0x24(%ebp)
80103c5e:	89 4d e4             	mov    %ecx,-0x1c(%ebp)
  struct inode *ip, *next;

  if(*path == '/')
80103c61:	80 38 2f             	cmpb   $0x2f,(%eax)
80103c64:	0f 84 bc 01 00 00    	je     80103e26 <namex+0x1d6>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
80103c6a:	e8 b1 1c 00 00       	call   80105920 <myproc>
  acquire(&icache.lock);
80103c6f:	83 ec 0c             	sub    $0xc,%esp
    ip = idup(myproc()->cwd);
80103c72:	8b 70 68             	mov    0x68(%eax),%esi
  acquire(&icache.lock);
80103c75:	68 40 2a 11 80       	push   $0x80112a40
80103c7a:	e8 41 29 00 00       	call   801065c0 <acquire>
  ip->ref++;
80103c7f:	83 46 08 01          	addl   $0x1,0x8(%esi)
  release(&icache.lock);
80103c83:	c7 04 24 40 2a 11 80 	movl   $0x80112a40,(%esp)
80103c8a:	e8 d1 28 00 00       	call   80106560 <release>
80103c8f:	83 c4 10             	add    $0x10,%esp
80103c92:	eb 0f                	jmp    80103ca3 <namex+0x53>
80103c94:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
80103c98:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80103c9f:	00 
    path++;
80103ca0:	83 c3 01             	add    $0x1,%ebx
  while(*path == '/')
80103ca3:	0f b6 03             	movzbl (%ebx),%eax
80103ca6:	3c 2f                	cmp    $0x2f,%al
80103ca8:	74 f6                	je     80103ca0 <namex+0x50>
  if(*path == 0)
80103caa:	84 c0                	test   %al,%al
80103cac:	0f 84 16 01 00 00    	je     80103dc8 <namex+0x178>
  while(*path != '/' && *path != 0)
80103cb2:	0f b6 03             	movzbl (%ebx),%eax
80103cb5:	84 c0                	test   %al,%al
80103cb7:	0f 84 23 01 00 00    	je     80103de0 <namex+0x190>
80103cbd:	89 df                	mov    %ebx,%edi
80103cbf:	3c 2f                	cmp    $0x2f,%al
80103cc1:	0f 84 19 01 00 00    	je     80103de0 <namex+0x190>
80103cc7:	90                   	nop
80103cc8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80103ccf:	00 
80103cd0:	0f b6 47 01          	movzbl 0x1(%edi),%eax
    path++;
80103cd4:	83 c7 01             	add    $0x1,%edi
  while(*path != '/' && *path != 0)
80103cd7:	3c 2f                	cmp    $0x2f,%al
80103cd9:	74 04                	je     80103cdf <namex+0x8f>
80103cdb:	84 c0                	test   %al,%al
80103cdd:	75 f1                	jne    80103cd0 <namex+0x80>
  len = path - s;
80103cdf:	89 f8                	mov    %edi,%eax
80103ce1:	29 d8                	sub    %ebx,%eax
  if(len >= DIRSIZ)
80103ce3:	83 f8 0d             	cmp    $0xd,%eax
80103ce6:	0f 8e b4 00 00 00    	jle    80103da0 <namex+0x150>
    memmove(name, s, DIRSIZ);
80103cec:	83 ec 04             	sub    $0x4,%esp
80103cef:	6a 0e                	push   $0xe
80103cf1:	53                   	push   %ebx
80103cf2:	89 fb                	mov    %edi,%ebx
80103cf4:	ff 75 e4             	push   -0x1c(%ebp)
80103cf7:	e8 74 2a 00 00       	call   80106770 <memmove>
80103cfc:	83 c4 10             	add    $0x10,%esp
  while(*path == '/')
80103cff:	80 3f 2f             	cmpb   $0x2f,(%edi)
80103d02:	75 14                	jne    80103d18 <namex+0xc8>
80103d04:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
80103d08:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80103d0f:	00 
    path++;
80103d10:	83 c3 01             	add    $0x1,%ebx
  while(*path == '/')
80103d13:	80 3b 2f             	cmpb   $0x2f,(%ebx)
80103d16:	74 f8                	je     80103d10 <namex+0xc0>

  while((path = skipelem(path, name)) != 0){
    ilock(ip);
80103d18:	83 ec 0c             	sub    $0xc,%esp
80103d1b:	56                   	push   %esi
80103d1c:	e8 0f f9 ff ff       	call   80103630 <ilock>
    if(ip->type != T_DIR){
80103d21:	83 c4 10             	add    $0x10,%esp
80103d24:	66 83 7e 50 01       	cmpw   $0x1,0x50(%esi)
80103d29:	0f 85 bd 00 00 00    	jne    80103dec <namex+0x19c>
      iunlockput(ip);
      return 0;
    }
    if(nameiparent && *path == '\0'){
80103d2f:	8b 45 dc             	mov    -0x24(%ebp),%eax
80103d32:	85 c0                	test   %eax,%eax
80103d34:	74 09                	je     80103d3f <namex+0xef>
80103d36:	80 3b 00             	cmpb   $0x0,(%ebx)
80103d39:	0f 84 fd 00 00 00    	je     80103e3c <namex+0x1ec>
      // Stop one level early.
      iunlock(ip);
      return ip;
    }
    if((next = dirlookup(ip, name, 0)) == 0){
80103d3f:	83 ec 04             	sub    $0x4,%esp
80103d42:	6a 00                	push   $0x0
80103d44:	ff 75 e4             	push   -0x1c(%ebp)
80103d47:	56                   	push   %esi
80103d48:	e8 43 fe ff ff       	call   80103b90 <dirlookup>
80103d4d:	83 c4 10             	add    $0x10,%esp
80103d50:	89 c7                	mov    %eax,%edi
80103d52:	85 c0                	test   %eax,%eax
80103d54:	0f 84 92 00 00 00    	je     80103dec <namex+0x19c>
  if(ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
80103d5a:	83 ec 0c             	sub    $0xc,%esp
80103d5d:	8d 4e 0c             	lea    0xc(%esi),%ecx
80103d60:	51                   	push   %ecx
80103d61:	89 4d e0             	mov    %ecx,-0x20(%ebp)
80103d64:	e8 e7 25 00 00       	call   80106350 <holdingsleep>
80103d69:	83 c4 10             	add    $0x10,%esp
80103d6c:	85 c0                	test   %eax,%eax
80103d6e:	0f 84 08 01 00 00    	je     80103e7c <namex+0x22c>
80103d74:	8b 56 08             	mov    0x8(%esi),%edx
80103d77:	85 d2                	test   %edx,%edx
80103d79:	0f 8e fd 00 00 00    	jle    80103e7c <namex+0x22c>
  releasesleep(&ip->lock);
80103d7f:	8b 4d e0             	mov    -0x20(%ebp),%ecx
80103d82:	83 ec 0c             	sub    $0xc,%esp
80103d85:	51                   	push   %ecx
80103d86:	e8 85 25 00 00       	call   80106310 <releasesleep>
  iput(ip);
80103d8b:	89 34 24             	mov    %esi,(%esp)
      iunlockput(ip);
      return 0;
    }
    iunlockput(ip);
    ip = next;
80103d8e:	89 fe                	mov    %edi,%esi
  iput(ip);
80103d90:	e8 cb f9 ff ff       	call   80103760 <iput>
80103d95:	83 c4 10             	add    $0x10,%esp
  while(*path == '/')
80103d98:	e9 06 ff ff ff       	jmp    80103ca3 <namex+0x53>
80103d9d:	8d 76 00             	lea    0x0(%esi),%esi
    name[len] = 0;
80103da0:	8b 55 e4             	mov    -0x1c(%ebp),%edx
80103da3:	01 c2                	add    %eax,%edx
80103da5:	89 55 e0             	mov    %edx,-0x20(%ebp)
    memmove(name, s, len);
80103da8:	83 ec 04             	sub    $0x4,%esp
80103dab:	50                   	push   %eax
80103dac:	53                   	push   %ebx
    name[len] = 0;
80103dad:	89 fb                	mov    %edi,%ebx
    memmove(name, s, len);
80103daf:	ff 75 e4             	push   -0x1c(%ebp)
80103db2:	e8 b9 29 00 00       	call   80106770 <memmove>
    name[len] = 0;
80103db7:	8b 45 e0             	mov    -0x20(%ebp),%eax
80103dba:	83 c4 10             	add    $0x10,%esp
80103dbd:	c6 00 00             	movb   $0x0,(%eax)
80103dc0:	e9 3a ff ff ff       	jmp    80103cff <namex+0xaf>
80103dc5:	8d 76 00             	lea    0x0(%esi),%esi
  }
  if(nameiparent){
80103dc8:	8b 45 dc             	mov    -0x24(%ebp),%eax
80103dcb:	85 c0                	test   %eax,%eax
80103dcd:	0f 85 99 00 00 00    	jne    80103e6c <namex+0x21c>
    iput(ip);
    return 0;
  }
  return ip;
}
80103dd3:	8d 65 f4             	lea    -0xc(%ebp),%esp
80103dd6:	89 f0                	mov    %esi,%eax
80103dd8:	5b                   	pop    %ebx
80103dd9:	5e                   	pop    %esi
80103dda:	5f                   	pop    %edi
80103ddb:	5d                   	pop    %ebp
80103ddc:	c3                   	ret
80103ddd:	8d 76 00             	lea    0x0(%esi),%esi
  while(*path != '/' && *path != 0)
80103de0:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80103de3:	89 df                	mov    %ebx,%edi
80103de5:	89 45 e0             	mov    %eax,-0x20(%ebp)
80103de8:	31 c0                	xor    %eax,%eax
80103dea:	eb bc                	jmp    80103da8 <namex+0x158>
  if(ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
80103dec:	83 ec 0c             	sub    $0xc,%esp
80103def:	8d 5e 0c             	lea    0xc(%esi),%ebx
80103df2:	53                   	push   %ebx
80103df3:	e8 58 25 00 00       	call   80106350 <holdingsleep>
80103df8:	83 c4 10             	add    $0x10,%esp
80103dfb:	85 c0                	test   %eax,%eax
80103dfd:	74 7d                	je     80103e7c <namex+0x22c>
80103dff:	8b 4e 08             	mov    0x8(%esi),%ecx
80103e02:	85 c9                	test   %ecx,%ecx
80103e04:	7e 76                	jle    80103e7c <namex+0x22c>
  releasesleep(&ip->lock);
80103e06:	83 ec 0c             	sub    $0xc,%esp
80103e09:	53                   	push   %ebx
80103e0a:	e8 01 25 00 00       	call   80106310 <releasesleep>
  iput(ip);
80103e0f:	89 34 24             	mov    %esi,(%esp)
      return 0;
80103e12:	31 f6                	xor    %esi,%esi
  iput(ip);
80103e14:	e8 47 f9 ff ff       	call   80103760 <iput>
      return 0;
80103e19:	83 c4 10             	add    $0x10,%esp
}
80103e1c:	8d 65 f4             	lea    -0xc(%ebp),%esp
80103e1f:	89 f0                	mov    %esi,%eax
80103e21:	5b                   	pop    %ebx
80103e22:	5e                   	pop    %esi
80103e23:	5f                   	pop    %edi
80103e24:	5d                   	pop    %ebp
80103e25:	c3                   	ret
    ip = iget(ROOTDEV, ROOTINO);
80103e26:	ba 01 00 00 00       	mov    $0x1,%edx
80103e2b:	b8 01 00 00 00       	mov    $0x1,%eax
80103e30:	e8 eb f2 ff ff       	call   80103120 <iget>
80103e35:	89 c6                	mov    %eax,%esi
80103e37:	e9 67 fe ff ff       	jmp    80103ca3 <namex+0x53>
  if(ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
80103e3c:	83 ec 0c             	sub    $0xc,%esp
80103e3f:	8d 5e 0c             	lea    0xc(%esi),%ebx
80103e42:	53                   	push   %ebx
80103e43:	e8 08 25 00 00       	call   80106350 <holdingsleep>
80103e48:	83 c4 10             	add    $0x10,%esp
80103e4b:	85 c0                	test   %eax,%eax
80103e4d:	74 2d                	je     80103e7c <namex+0x22c>
80103e4f:	8b 7e 08             	mov    0x8(%esi),%edi
80103e52:	85 ff                	test   %edi,%edi
80103e54:	7e 26                	jle    80103e7c <namex+0x22c>
  releasesleep(&ip->lock);
80103e56:	83 ec 0c             	sub    $0xc,%esp
80103e59:	53                   	push   %ebx
80103e5a:	e8 b1 24 00 00       	call   80106310 <releasesleep>
}
80103e5f:	83 c4 10             	add    $0x10,%esp
}
80103e62:	8d 65 f4             	lea    -0xc(%ebp),%esp
80103e65:	89 f0                	mov    %esi,%eax
80103e67:	5b                   	pop    %ebx
80103e68:	5e                   	pop    %esi
80103e69:	5f                   	pop    %edi
80103e6a:	5d                   	pop    %ebp
80103e6b:	c3                   	ret
    iput(ip);
80103e6c:	83 ec 0c             	sub    $0xc,%esp
80103e6f:	56                   	push   %esi
      return 0;
80103e70:	31 f6                	xor    %esi,%esi
    iput(ip);
80103e72:	e8 e9 f8 ff ff       	call   80103760 <iput>
    return 0;
80103e77:	83 c4 10             	add    $0x10,%esp
80103e7a:	eb a0                	jmp    80103e1c <namex+0x1cc>
    panic("iunlock");
80103e7c:	83 ec 0c             	sub    $0xc,%esp
80103e7f:	68 4b 99 10 80       	push   $0x8010994b
80103e84:	e8 d7 e2 ff ff       	call   80102160 <panic>
80103e89:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi

80103e90 <dirlink>:
{
80103e90:	55                   	push   %ebp
80103e91:	89 e5                	mov    %esp,%ebp
80103e93:	57                   	push   %edi
80103e94:	56                   	push   %esi
80103e95:	53                   	push   %ebx
80103e96:	83 ec 20             	sub    $0x20,%esp
80103e99:	8b 5d 08             	mov    0x8(%ebp),%ebx
  if((ip = dirlookup(dp, name, 0)) != 0){
80103e9c:	6a 00                	push   $0x0
80103e9e:	ff 75 0c             	push   0xc(%ebp)
80103ea1:	53                   	push   %ebx
80103ea2:	e8 e9 fc ff ff       	call   80103b90 <dirlookup>
80103ea7:	83 c4 10             	add    $0x10,%esp
80103eaa:	85 c0                	test   %eax,%eax
80103eac:	75 67                	jne    80103f15 <dirlink+0x85>
  for(off = 0; off < dp->size; off += sizeof(de)){
80103eae:	8b 7b 58             	mov    0x58(%ebx),%edi
80103eb1:	8d 75 d8             	lea    -0x28(%ebp),%esi
80103eb4:	85 ff                	test   %edi,%edi
80103eb6:	74 29                	je     80103ee1 <dirlink+0x51>
80103eb8:	31 ff                	xor    %edi,%edi
80103eba:	8d 75 d8             	lea    -0x28(%ebp),%esi
80103ebd:	eb 09                	jmp    80103ec8 <dirlink+0x38>
80103ebf:	90                   	nop
80103ec0:	83 c7 10             	add    $0x10,%edi
80103ec3:	3b 7b 58             	cmp    0x58(%ebx),%edi
80103ec6:	73 19                	jae    80103ee1 <dirlink+0x51>
    if(readi(dp, (char*)&de, off, sizeof(de)) != sizeof(de))
80103ec8:	6a 10                	push   $0x10
80103eca:	57                   	push   %edi
80103ecb:	56                   	push   %esi
80103ecc:	53                   	push   %ebx
80103ecd:	e8 7e fa ff ff       	call   80103950 <readi>
80103ed2:	83 c4 10             	add    $0x10,%esp
80103ed5:	83 f8 10             	cmp    $0x10,%eax
80103ed8:	75 4e                	jne    80103f28 <dirlink+0x98>
    if(de.inum == 0)
80103eda:	66 83 7d d8 00       	cmpw   $0x0,-0x28(%ebp)
80103edf:	75 df                	jne    80103ec0 <dirlink+0x30>
  strncpy(de.name, name, DIRSIZ);
80103ee1:	83 ec 04             	sub    $0x4,%esp
80103ee4:	8d 45 da             	lea    -0x26(%ebp),%eax
80103ee7:	6a 0e                	push   $0xe
80103ee9:	ff 75 0c             	push   0xc(%ebp)
80103eec:	50                   	push   %eax
80103eed:	e8 3e 29 00 00       	call   80106830 <strncpy>
  de.inum = inum;
80103ef2:	8b 45 10             	mov    0x10(%ebp),%eax
80103ef5:	66 89 45 d8          	mov    %ax,-0x28(%ebp)
  if(writei(dp, (char*)&de, off, sizeof(de)) != sizeof(de))
80103ef9:	6a 10                	push   $0x10
80103efb:	57                   	push   %edi
80103efc:	56                   	push   %esi
80103efd:	53                   	push   %ebx
80103efe:	e8 4d fb ff ff       	call   80103a50 <writei>
80103f03:	83 c4 20             	add    $0x20,%esp
80103f06:	83 f8 10             	cmp    $0x10,%eax
80103f09:	75 2a                	jne    80103f35 <dirlink+0xa5>
  return 0;
80103f0b:	31 c0                	xor    %eax,%eax
}
80103f0d:	8d 65 f4             	lea    -0xc(%ebp),%esp
80103f10:	5b                   	pop    %ebx
80103f11:	5e                   	pop    %esi
80103f12:	5f                   	pop    %edi
80103f13:	5d                   	pop    %ebp
80103f14:	c3                   	ret
    iput(ip);
80103f15:	83 ec 0c             	sub    $0xc,%esp
80103f18:	50                   	push   %eax
80103f19:	e8 42 f8 ff ff       	call   80103760 <iput>
    return -1;
80103f1e:	83 c4 10             	add    $0x10,%esp
80103f21:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80103f26:	eb e5                	jmp    80103f0d <dirlink+0x7d>
      panic("dirlink read");
80103f28:	83 ec 0c             	sub    $0xc,%esp
80103f2b:	68 74 99 10 80       	push   $0x80109974
80103f30:	e8 2b e2 ff ff       	call   80102160 <panic>
    panic("dirlink");
80103f35:	83 ec 0c             	sub    $0xc,%esp
80103f38:	68 d0 9b 10 80       	push   $0x80109bd0
80103f3d:	e8 1e e2 ff ff       	call   80102160 <panic>
80103f42:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
80103f48:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80103f4f:	00 

80103f50 <namei>:

struct inode*
namei(char *path)
{
80103f50:	55                   	push   %ebp
  char name[DIRSIZ];
  return namex(path, 0, name);
80103f51:	31 d2                	xor    %edx,%edx
{
80103f53:	89 e5                	mov    %esp,%ebp
80103f55:	83 ec 18             	sub    $0x18,%esp
  return namex(path, 0, name);
80103f58:	8b 45 08             	mov    0x8(%ebp),%eax
80103f5b:	8d 4d ea             	lea    -0x16(%ebp),%ecx
80103f5e:	e8 ed fc ff ff       	call   80103c50 <namex>
}
80103f63:	c9                   	leave
80103f64:	c3                   	ret
80103f65:	8d 76 00             	lea    0x0(%esi),%esi
80103f68:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80103f6f:	00 

80103f70 <nameiparent>:

struct inode*
nameiparent(char *path, char *name)
{
80103f70:	55                   	push   %ebp
  return namex(path, 1, name);
80103f71:	ba 01 00 00 00       	mov    $0x1,%edx
{
80103f76:	89 e5                	mov    %esp,%ebp
  return namex(path, 1, name);
80103f78:	8b 4d 0c             	mov    0xc(%ebp),%ecx
80103f7b:	8b 45 08             	mov    0x8(%ebp),%eax
}
80103f7e:	5d                   	pop    %ebp
  return namex(path, 1, name);
80103f7f:	e9 cc fc ff ff       	jmp    80103c50 <namex>
80103f84:	66 90                	xchg   %ax,%ax
80103f86:	66 90                	xchg   %ax,%ax
80103f88:	66 90                	xchg   %ax,%ax
80103f8a:	66 90                	xchg   %ax,%ax
80103f8c:	66 90                	xchg   %ax,%ax
80103f8e:	66 90                	xchg   %ax,%ax

80103f90 <idestart>:
}

// Start the request for b.  Caller must hold idelock.
static void
idestart(struct buf *b)
{
80103f90:	55                   	push   %ebp
80103f91:	89 e5                	mov    %esp,%ebp
80103f93:	57                   	push   %edi
80103f94:	56                   	push   %esi
80103f95:	53                   	push   %ebx
80103f96:	83 ec 0c             	sub    $0xc,%esp
  if(b == 0)
80103f99:	85 c0                	test   %eax,%eax
80103f9b:	0f 84 ac 00 00 00    	je     8010404d <idestart+0xbd>
    panic("idestart");
  if(b->blockno >= FSSIZE)
80103fa1:	8b 70 08             	mov    0x8(%eax),%esi
80103fa4:	89 c3                	mov    %eax,%ebx
80103fa6:	81 fe e7 03 00 00    	cmp    $0x3e7,%esi
80103fac:	0f 87 8e 00 00 00    	ja     80104040 <idestart+0xb0>
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
80103fb2:	b9 f7 01 00 00       	mov    $0x1f7,%ecx
80103fb7:	90                   	nop
80103fb8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80103fbf:	00 
80103fc0:	89 ca                	mov    %ecx,%edx
80103fc2:	ec                   	in     (%dx),%al
  while(((r = inb(0x1f7)) & (IDE_BSY|IDE_DRDY)) != IDE_DRDY)
80103fc3:	83 e0 c0             	and    $0xffffffc0,%eax
80103fc6:	3c 40                	cmp    $0x40,%al
80103fc8:	75 f6                	jne    80103fc0 <idestart+0x30>
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
80103fca:	ba f6 03 00 00       	mov    $0x3f6,%edx
80103fcf:	31 c0                	xor    %eax,%eax
80103fd1:	ee                   	out    %al,(%dx)
80103fd2:	b8 01 00 00 00       	mov    $0x1,%eax
80103fd7:	ba f2 01 00 00       	mov    $0x1f2,%edx
80103fdc:	ee                   	out    %al,(%dx)
80103fdd:	ba f3 01 00 00       	mov    $0x1f3,%edx
80103fe2:	89 f0                	mov    %esi,%eax
80103fe4:	ee                   	out    %al,(%dx)

  idewait(0);
  outb(0x3f6, 0);  // generate interrupt
  outb(0x1f2, sector_per_block);  // number of sectors
  outb(0x1f3, sector & 0xff);
  outb(0x1f4, (sector >> 8) & 0xff);
80103fe5:	89 f0                	mov    %esi,%eax
80103fe7:	ba f4 01 00 00       	mov    $0x1f4,%edx
80103fec:	c1 f8 08             	sar    $0x8,%eax
80103fef:	ee                   	out    %al,(%dx)
80103ff0:	ba f5 01 00 00       	mov    $0x1f5,%edx
80103ff5:	31 c0                	xor    %eax,%eax
80103ff7:	ee                   	out    %al,(%dx)
  outb(0x1f5, (sector >> 16) & 0xff);
  outb(0x1f6, 0xe0 | ((b->dev&1)<<4) | ((sector>>24)&0x0f));
80103ff8:	0f b6 43 04          	movzbl 0x4(%ebx),%eax
80103ffc:	ba f6 01 00 00       	mov    $0x1f6,%edx
80104001:	c1 e0 04             	shl    $0x4,%eax
80104004:	83 e0 10             	and    $0x10,%eax
80104007:	83 c8 e0             	or     $0xffffffe0,%eax
8010400a:	ee                   	out    %al,(%dx)
  if(b->flags & B_DIRTY){
8010400b:	f6 03 04             	testb  $0x4,(%ebx)
8010400e:	75 10                	jne    80104020 <idestart+0x90>
80104010:	b8 20 00 00 00       	mov    $0x20,%eax
80104015:	89 ca                	mov    %ecx,%edx
80104017:	ee                   	out    %al,(%dx)
    outb(0x1f7, write_cmd);
    outsl(0x1f0, b->data, BSIZE/4);
  } else {
    outb(0x1f7, read_cmd);
  }
}
80104018:	8d 65 f4             	lea    -0xc(%ebp),%esp
8010401b:	5b                   	pop    %ebx
8010401c:	5e                   	pop    %esi
8010401d:	5f                   	pop    %edi
8010401e:	5d                   	pop    %ebp
8010401f:	c3                   	ret
80104020:	b8 30 00 00 00       	mov    $0x30,%eax
80104025:	89 ca                	mov    %ecx,%edx
80104027:	ee                   	out    %al,(%dx)
  asm volatile("cld; rep outsl" :
80104028:	b9 80 00 00 00       	mov    $0x80,%ecx
    outsl(0x1f0, b->data, BSIZE/4);
8010402d:	8d 73 5c             	lea    0x5c(%ebx),%esi
80104030:	ba f0 01 00 00       	mov    $0x1f0,%edx
80104035:	fc                   	cld
80104036:	f3 6f                	rep outsl %ds:(%esi),(%dx)
}
80104038:	8d 65 f4             	lea    -0xc(%ebp),%esp
8010403b:	5b                   	pop    %ebx
8010403c:	5e                   	pop    %esi
8010403d:	5f                   	pop    %edi
8010403e:	5d                   	pop    %ebp
8010403f:	c3                   	ret
    panic("incorrect blockno");
80104040:	83 ec 0c             	sub    $0xc,%esp
80104043:	68 8a 99 10 80       	push   $0x8010998a
80104048:	e8 13 e1 ff ff       	call   80102160 <panic>
    panic("idestart");
8010404d:	83 ec 0c             	sub    $0xc,%esp
80104050:	68 81 99 10 80       	push   $0x80109981
80104055:	e8 06 e1 ff ff       	call   80102160 <panic>
8010405a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi

80104060 <ideinit>:
{
80104060:	55                   	push   %ebp
80104061:	89 e5                	mov    %esp,%ebp
80104063:	83 ec 10             	sub    $0x10,%esp
  initlock(&idelock, "ide");
80104066:	68 9c 99 10 80       	push   $0x8010999c
8010406b:	68 e0 46 11 80       	push   $0x801146e0
80104070:	e8 2b 23 00 00       	call   801063a0 <initlock>
  ioapicenable(IRQ_IDE, ncpu - 1);
80104075:	58                   	pop    %eax
80104076:	a1 64 48 11 80       	mov    0x80114864,%eax
8010407b:	5a                   	pop    %edx
8010407c:	83 e8 01             	sub    $0x1,%eax
8010407f:	50                   	push   %eax
80104080:	6a 0e                	push   $0xe
80104082:	e8 b9 02 00 00       	call   80104340 <ioapicenable>
  while(((r = inb(0x1f7)) & (IDE_BSY|IDE_DRDY)) != IDE_DRDY)
80104087:	83 c4 10             	add    $0x10,%esp
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
8010408a:	ba f7 01 00 00       	mov    $0x1f7,%edx
8010408f:	90                   	nop
80104090:	ec                   	in     (%dx),%al
80104091:	83 e0 c0             	and    $0xffffffc0,%eax
80104094:	3c 40                	cmp    $0x40,%al
80104096:	75 f8                	jne    80104090 <ideinit+0x30>
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
80104098:	b8 f0 ff ff ff       	mov    $0xfffffff0,%eax
8010409d:	ba f6 01 00 00       	mov    $0x1f6,%edx
801040a2:	ee                   	out    %al,(%dx)
801040a3:	b9 e8 03 00 00       	mov    $0x3e8,%ecx
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
801040a8:	ba f7 01 00 00       	mov    $0x1f7,%edx
801040ad:	eb 06                	jmp    801040b5 <ideinit+0x55>
801040af:	90                   	nop
  for(i=0; i<1000; i++){
801040b0:	83 e9 01             	sub    $0x1,%ecx
801040b3:	74 0f                	je     801040c4 <ideinit+0x64>
801040b5:	ec                   	in     (%dx),%al
    if(inb(0x1f7) != 0){
801040b6:	84 c0                	test   %al,%al
801040b8:	74 f6                	je     801040b0 <ideinit+0x50>
      havedisk1 = 1;
801040ba:	c7 05 c0 46 11 80 01 	movl   $0x1,0x801146c0
801040c1:	00 00 00 
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
801040c4:	b8 e0 ff ff ff       	mov    $0xffffffe0,%eax
801040c9:	ba f6 01 00 00       	mov    $0x1f6,%edx
801040ce:	ee                   	out    %al,(%dx)
}
801040cf:	c9                   	leave
801040d0:	c3                   	ret
801040d1:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
801040d8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801040df:	00 

801040e0 <ideintr>:

// Interrupt handler.
void
ideintr(void)
{
801040e0:	55                   	push   %ebp
801040e1:	89 e5                	mov    %esp,%ebp
801040e3:	57                   	push   %edi
801040e4:	56                   	push   %esi
801040e5:	53                   	push   %ebx
801040e6:	83 ec 18             	sub    $0x18,%esp
  struct buf *b;

  // First queued buffer is the active request.
  acquire(&idelock);
801040e9:	68 e0 46 11 80       	push   $0x801146e0
801040ee:	e8 cd 24 00 00       	call   801065c0 <acquire>

  if((b = idequeue) == 0){
801040f3:	8b 1d c4 46 11 80    	mov    0x801146c4,%ebx
801040f9:	83 c4 10             	add    $0x10,%esp
801040fc:	85 db                	test   %ebx,%ebx
801040fe:	74 63                	je     80104163 <ideintr+0x83>
    release(&idelock);
    return;
  }
  idequeue = b->qnext;
80104100:	8b 43 58             	mov    0x58(%ebx),%eax
80104103:	a3 c4 46 11 80       	mov    %eax,0x801146c4

  // Read data if needed.
  if(!(b->flags & B_DIRTY) && idewait(1) >= 0)
80104108:	8b 33                	mov    (%ebx),%esi
8010410a:	f7 c6 04 00 00 00    	test   $0x4,%esi
80104110:	75 2f                	jne    80104141 <ideintr+0x61>
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
80104112:	ba f7 01 00 00       	mov    $0x1f7,%edx
80104117:	90                   	nop
80104118:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010411f:	00 
80104120:	ec                   	in     (%dx),%al
  while(((r = inb(0x1f7)) & (IDE_BSY|IDE_DRDY)) != IDE_DRDY)
80104121:	89 c1                	mov    %eax,%ecx
80104123:	83 e1 c0             	and    $0xffffffc0,%ecx
80104126:	80 f9 40             	cmp    $0x40,%cl
80104129:	75 f5                	jne    80104120 <ideintr+0x40>
  if(checkerr && (r & (IDE_DF|IDE_ERR)) != 0)
8010412b:	a8 21                	test   $0x21,%al
8010412d:	75 12                	jne    80104141 <ideintr+0x61>
  asm volatile("cld; rep insl" :
8010412f:	b9 80 00 00 00       	mov    $0x80,%ecx
80104134:	ba f0 01 00 00       	mov    $0x1f0,%edx
80104139:	8d 7b 5c             	lea    0x5c(%ebx),%edi
8010413c:	fc                   	cld
8010413d:	f3 6d                	rep insl (%dx),%es:(%edi)
    insl(0x1f0, b->data, BSIZE/4);

  // Wake process waiting for this buf.
  b->flags |= B_VALID;
8010413f:	8b 33                	mov    (%ebx),%esi
  b->flags &= ~B_DIRTY;
80104141:	83 e6 fb             	and    $0xfffffffb,%esi
  wakeup(b);
80104144:	83 ec 0c             	sub    $0xc,%esp
  b->flags &= ~B_DIRTY;
80104147:	83 ce 02             	or     $0x2,%esi
8010414a:	89 33                	mov    %esi,(%ebx)
  wakeup(b);
8010414c:	53                   	push   %ebx
8010414d:	e8 6e 1f 00 00       	call   801060c0 <wakeup>

  // Start disk on next buf in queue.
  if(idequeue != 0)
80104152:	a1 c4 46 11 80       	mov    0x801146c4,%eax
80104157:	83 c4 10             	add    $0x10,%esp
8010415a:	85 c0                	test   %eax,%eax
8010415c:	74 05                	je     80104163 <ideintr+0x83>
    idestart(idequeue);
8010415e:	e8 2d fe ff ff       	call   80103f90 <idestart>
    release(&idelock);
80104163:	83 ec 0c             	sub    $0xc,%esp
80104166:	68 e0 46 11 80       	push   $0x801146e0
8010416b:	e8 f0 23 00 00       	call   80106560 <release>

  release(&idelock);
}
80104170:	8d 65 f4             	lea    -0xc(%ebp),%esp
80104173:	5b                   	pop    %ebx
80104174:	5e                   	pop    %esi
80104175:	5f                   	pop    %edi
80104176:	5d                   	pop    %ebp
80104177:	c3                   	ret
80104178:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010417f:	00 

80104180 <iderw>:
// Sync buf with disk.
// If B_DIRTY is set, write buf to disk, clear B_DIRTY, set B_VALID.
// Else if B_VALID is not set, read buf from disk, set B_VALID.
void
iderw(struct buf *b)
{
80104180:	55                   	push   %ebp
80104181:	89 e5                	mov    %esp,%ebp
80104183:	53                   	push   %ebx
80104184:	83 ec 10             	sub    $0x10,%esp
80104187:	8b 5d 08             	mov    0x8(%ebp),%ebx
  struct buf **pp;

  if(!holdingsleep(&b->lock))
8010418a:	8d 43 0c             	lea    0xc(%ebx),%eax
8010418d:	50                   	push   %eax
8010418e:	e8 bd 21 00 00       	call   80106350 <holdingsleep>
80104193:	83 c4 10             	add    $0x10,%esp
80104196:	85 c0                	test   %eax,%eax
80104198:	0f 84 c3 00 00 00    	je     80104261 <iderw+0xe1>
    panic("iderw: buf not locked");
  if((b->flags & (B_VALID|B_DIRTY)) == B_VALID)
8010419e:	8b 03                	mov    (%ebx),%eax
801041a0:	83 e0 06             	and    $0x6,%eax
801041a3:	83 f8 02             	cmp    $0x2,%eax
801041a6:	0f 84 a8 00 00 00    	je     80104254 <iderw+0xd4>
    panic("iderw: nothing to do");
  if(b->dev != 0 && !havedisk1)
801041ac:	8b 53 04             	mov    0x4(%ebx),%edx
801041af:	85 d2                	test   %edx,%edx
801041b1:	74 0d                	je     801041c0 <iderw+0x40>
801041b3:	a1 c0 46 11 80       	mov    0x801146c0,%eax
801041b8:	85 c0                	test   %eax,%eax
801041ba:	0f 84 87 00 00 00    	je     80104247 <iderw+0xc7>
    panic("iderw: ide disk 1 not present");

  acquire(&idelock);  //DOC:acquire-lock
801041c0:	83 ec 0c             	sub    $0xc,%esp
801041c3:	68 e0 46 11 80       	push   $0x801146e0
801041c8:	e8 f3 23 00 00       	call   801065c0 <acquire>

  // Append b to idequeue.
  b->qnext = 0;
  for(pp=&idequeue; *pp; pp=&(*pp)->qnext)  //DOC:insert-queue
801041cd:	a1 c4 46 11 80       	mov    0x801146c4,%eax
  b->qnext = 0;
801041d2:	c7 43 58 00 00 00 00 	movl   $0x0,0x58(%ebx)
  for(pp=&idequeue; *pp; pp=&(*pp)->qnext)  //DOC:insert-queue
801041d9:	83 c4 10             	add    $0x10,%esp
801041dc:	85 c0                	test   %eax,%eax
801041de:	74 60                	je     80104240 <iderw+0xc0>
801041e0:	89 c2                	mov    %eax,%edx
801041e2:	8b 40 58             	mov    0x58(%eax),%eax
801041e5:	85 c0                	test   %eax,%eax
801041e7:	75 f7                	jne    801041e0 <iderw+0x60>
801041e9:	83 c2 58             	add    $0x58,%edx
    ;
  *pp = b;
801041ec:	89 1a                	mov    %ebx,(%edx)

  // Start disk if necessary.
  if(idequeue == b)
801041ee:	39 1d c4 46 11 80    	cmp    %ebx,0x801146c4
801041f4:	74 3a                	je     80104230 <iderw+0xb0>
    idestart(b);

  // Wait for request to finish.
  while((b->flags & (B_VALID|B_DIRTY)) != B_VALID){
801041f6:	8b 03                	mov    (%ebx),%eax
801041f8:	83 e0 06             	and    $0x6,%eax
801041fb:	83 f8 02             	cmp    $0x2,%eax
801041fe:	74 1b                	je     8010421b <iderw+0x9b>
    sleep(b, &idelock);
80104200:	83 ec 08             	sub    $0x8,%esp
80104203:	68 e0 46 11 80       	push   $0x801146e0
80104208:	53                   	push   %ebx
80104209:	e8 f2 1d 00 00       	call   80106000 <sleep>
  while((b->flags & (B_VALID|B_DIRTY)) != B_VALID){
8010420e:	8b 03                	mov    (%ebx),%eax
80104210:	83 c4 10             	add    $0x10,%esp
80104213:	83 e0 06             	and    $0x6,%eax
80104216:	83 f8 02             	cmp    $0x2,%eax
80104219:	75 e5                	jne    80104200 <iderw+0x80>
  }


  release(&idelock);
8010421b:	c7 45 08 e0 46 11 80 	movl   $0x801146e0,0x8(%ebp)
}
80104222:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80104225:	c9                   	leave
  release(&idelock);
80104226:	e9 35 23 00 00       	jmp    80106560 <release>
8010422b:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
    idestart(b);
80104230:	89 d8                	mov    %ebx,%eax
80104232:	e8 59 fd ff ff       	call   80103f90 <idestart>
80104237:	eb bd                	jmp    801041f6 <iderw+0x76>
80104239:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  for(pp=&idequeue; *pp; pp=&(*pp)->qnext)  //DOC:insert-queue
80104240:	ba c4 46 11 80       	mov    $0x801146c4,%edx
80104245:	eb a5                	jmp    801041ec <iderw+0x6c>
    panic("iderw: ide disk 1 not present");
80104247:	83 ec 0c             	sub    $0xc,%esp
8010424a:	68 cb 99 10 80       	push   $0x801099cb
8010424f:	e8 0c df ff ff       	call   80102160 <panic>
    panic("iderw: nothing to do");
80104254:	83 ec 0c             	sub    $0xc,%esp
80104257:	68 b6 99 10 80       	push   $0x801099b6
8010425c:	e8 ff de ff ff       	call   80102160 <panic>
    panic("iderw: buf not locked");
80104261:	83 ec 0c             	sub    $0xc,%esp
80104264:	68 a0 99 10 80       	push   $0x801099a0
80104269:	e8 f2 de ff ff       	call   80102160 <panic>
8010426e:	66 90                	xchg   %ax,%ax
80104270:	66 90                	xchg   %ax,%ax
80104272:	66 90                	xchg   %ax,%ax
80104274:	66 90                	xchg   %ax,%ax
80104276:	66 90                	xchg   %ax,%ax
80104278:	66 90                	xchg   %ax,%ax
8010427a:	66 90                	xchg   %ax,%ax
8010427c:	66 90                	xchg   %ax,%ax
8010427e:	66 90                	xchg   %ax,%ax

80104280 <ioapicinit>:
  ioapic->data = data;
}

void
ioapicinit(void)
{
80104280:	55                   	push   %ebp
80104281:	89 e5                	mov    %esp,%ebp
80104283:	56                   	push   %esi
80104284:	53                   	push   %ebx
  int i, id, maxintr;

  ioapic = (volatile struct ioapic*)IOAPIC;
80104285:	c7 05 14 47 11 80 00 	movl   $0xfec00000,0x80114714
8010428c:	00 c0 fe 
  ioapic->reg = reg;
8010428f:	c7 05 00 00 c0 fe 01 	movl   $0x1,0xfec00000
80104296:	00 00 00 
  return ioapic->data;
80104299:	8b 15 14 47 11 80    	mov    0x80114714,%edx
8010429f:	8b 72 10             	mov    0x10(%edx),%esi
  ioapic->reg = reg;
801042a2:	c7 02 00 00 00 00    	movl   $0x0,(%edx)
  return ioapic->data;
801042a8:	8b 1d 14 47 11 80    	mov    0x80114714,%ebx
  maxintr = (ioapicread(REG_VER) >> 16) & 0xFF;
  id = ioapicread(REG_ID) >> 24;
  if(id != ioapicid)
801042ae:	0f b6 15 60 48 11 80 	movzbl 0x80114860,%edx
  maxintr = (ioapicread(REG_VER) >> 16) & 0xFF;
801042b5:	c1 ee 10             	shr    $0x10,%esi
801042b8:	89 f0                	mov    %esi,%eax
801042ba:	0f b6 f0             	movzbl %al,%esi
  return ioapic->data;
801042bd:	8b 43 10             	mov    0x10(%ebx),%eax
  id = ioapicread(REG_ID) >> 24;
801042c0:	c1 e8 18             	shr    $0x18,%eax
  if(id != ioapicid)
801042c3:	39 c2                	cmp    %eax,%edx
801042c5:	74 16                	je     801042dd <ioapicinit+0x5d>
    cprintf("ioapicinit: id isn't equal to ioapicid; not a MP\n");
801042c7:	83 ec 0c             	sub    $0xc,%esp
801042ca:	68 b4 a6 10 80       	push   $0x8010a6b4
801042cf:	e8 bc e1 ff ff       	call   80102490 <cprintf>
  ioapic->reg = reg;
801042d4:	8b 1d 14 47 11 80    	mov    0x80114714,%ebx
801042da:	83 c4 10             	add    $0x10,%esp
{
801042dd:	ba 10 00 00 00       	mov    $0x10,%edx
801042e2:	31 c0                	xor    %eax,%eax
801042e4:	eb 1a                	jmp    80104300 <ioapicinit+0x80>
801042e6:	66 90                	xchg   %ax,%ax
801042e8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801042ef:	00 
801042f0:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801042f7:	00 
801042f8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801042ff:	00 
  ioapic->reg = reg;
80104300:	89 13                	mov    %edx,(%ebx)
80104302:	8d 48 20             	lea    0x20(%eax),%ecx
  ioapic->data = data;
80104305:	8b 1d 14 47 11 80    	mov    0x80114714,%ebx

  // Mark all interrupts edge-triggered, active high, disabled,
  // and not routed to any CPUs.
  for(i = 0; i <= maxintr; i++){
8010430b:	83 c0 01             	add    $0x1,%eax
8010430e:	81 c9 00 00 01 00    	or     $0x10000,%ecx
  ioapic->data = data;
80104314:	89 4b 10             	mov    %ecx,0x10(%ebx)
  ioapic->reg = reg;
80104317:	8d 4a 01             	lea    0x1(%edx),%ecx
  for(i = 0; i <= maxintr; i++){
8010431a:	83 c2 02             	add    $0x2,%edx
  ioapic->reg = reg;
8010431d:	89 0b                	mov    %ecx,(%ebx)
  ioapic->data = data;
8010431f:	8b 1d 14 47 11 80    	mov    0x80114714,%ebx
80104325:	c7 43 10 00 00 00 00 	movl   $0x0,0x10(%ebx)
  for(i = 0; i <= maxintr; i++){
8010432c:	39 c6                	cmp    %eax,%esi
8010432e:	7d d0                	jge    80104300 <ioapicinit+0x80>
    ioapicwrite(REG_TABLE+2*i, INT_DISABLED | (T_IRQ0 + i));
    ioapicwrite(REG_TABLE+2*i+1, 0);
  }
}
80104330:	8d 65 f8             	lea    -0x8(%ebp),%esp
80104333:	5b                   	pop    %ebx
80104334:	5e                   	pop    %esi
80104335:	5d                   	pop    %ebp
80104336:	c3                   	ret
80104337:	90                   	nop
80104338:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010433f:	00 

80104340 <ioapicenable>:

void
ioapicenable(int irq, int cpunum)
{
80104340:	55                   	push   %ebp
  ioapic->reg = reg;
80104341:	8b 0d 14 47 11 80    	mov    0x80114714,%ecx
{
80104347:	89 e5                	mov    %esp,%ebp
80104349:	8b 45 08             	mov    0x8(%ebp),%eax
  // Mark interrupt edge-triggered, active high,
  // enabled, and routed to the given cpunum,
  // which happens to be that cpu's APIC ID.
  ioapicwrite(REG_TABLE+2*irq, T_IRQ0 + irq);
8010434c:	8d 50 20             	lea    0x20(%eax),%edx
8010434f:	8d 44 00 10          	lea    0x10(%eax,%eax,1),%eax
  ioapic->reg = reg;
80104353:	89 01                	mov    %eax,(%ecx)
  ioapic->data = data;
80104355:	8b 0d 14 47 11 80    	mov    0x80114714,%ecx
  ioapicwrite(REG_TABLE+2*irq+1, cpunum << 24);
8010435b:	83 c0 01             	add    $0x1,%eax
  ioapic->data = data;
8010435e:	89 51 10             	mov    %edx,0x10(%ecx)
  ioapicwrite(REG_TABLE+2*irq+1, cpunum << 24);
80104361:	8b 55 0c             	mov    0xc(%ebp),%edx
  ioapic->reg = reg;
80104364:	89 01                	mov    %eax,(%ecx)
  ioapic->data = data;
80104366:	a1 14 47 11 80       	mov    0x80114714,%eax
  ioapicwrite(REG_TABLE+2*irq+1, cpunum << 24);
8010436b:	c1 e2 18             	shl    $0x18,%edx
  ioapic->data = data;
8010436e:	89 50 10             	mov    %edx,0x10(%eax)
}
80104371:	5d                   	pop    %ebp
80104372:	c3                   	ret
80104373:	66 90                	xchg   %ax,%ax
80104375:	66 90                	xchg   %ax,%ax
80104377:	66 90                	xchg   %ax,%ax
80104379:	66 90                	xchg   %ax,%ax
8010437b:	66 90                	xchg   %ax,%ax
8010437d:	66 90                	xchg   %ax,%ax
8010437f:	90                   	nop

80104380 <kfree>:
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree(char *v)
{
80104380:	55                   	push   %ebp
80104381:	89 e5                	mov    %esp,%ebp
80104383:	53                   	push   %ebx
80104384:	83 ec 04             	sub    $0x4,%esp
80104387:	8b 5d 08             	mov    0x8(%ebp),%ebx
  struct run *r;

  if((uint)v % PGSIZE || v < end || V2P(v) >= PHYSTOP)
8010438a:	f7 c3 ff 0f 00 00    	test   $0xfff,%ebx
80104390:	75 76                	jne    80104408 <kfree+0x88>
80104392:	81 fb b0 85 11 80    	cmp    $0x801185b0,%ebx
80104398:	72 6e                	jb     80104408 <kfree+0x88>
8010439a:	8d 83 00 00 00 80    	lea    -0x80000000(%ebx),%eax
801043a0:	3d ff ff ff 0d       	cmp    $0xdffffff,%eax
801043a5:	77 61                	ja     80104408 <kfree+0x88>
    panic("kfree");

  // Fill with junk to catch dangling refs.
  memset(v, 1, PGSIZE);
801043a7:	83 ec 04             	sub    $0x4,%esp
801043aa:	68 00 10 00 00       	push   $0x1000
801043af:	6a 01                	push   $0x1
801043b1:	53                   	push   %ebx
801043b2:	e8 29 23 00 00       	call   801066e0 <memset>

  if(kmem.use_lock)
801043b7:	8b 15 54 47 11 80    	mov    0x80114754,%edx
801043bd:	83 c4 10             	add    $0x10,%esp
801043c0:	85 d2                	test   %edx,%edx
801043c2:	75 1c                	jne    801043e0 <kfree+0x60>
    acquire(&kmem.lock);
  r = (struct run*)v;
  r->next = kmem.freelist;
801043c4:	a1 58 47 11 80       	mov    0x80114758,%eax
801043c9:	89 03                	mov    %eax,(%ebx)
  kmem.freelist = r;
  if(kmem.use_lock)
801043cb:	a1 54 47 11 80       	mov    0x80114754,%eax
  kmem.freelist = r;
801043d0:	89 1d 58 47 11 80    	mov    %ebx,0x80114758
  if(kmem.use_lock)
801043d6:	85 c0                	test   %eax,%eax
801043d8:	75 1e                	jne    801043f8 <kfree+0x78>
    release(&kmem.lock);
}
801043da:	8b 5d fc             	mov    -0x4(%ebp),%ebx
801043dd:	c9                   	leave
801043de:	c3                   	ret
801043df:	90                   	nop
    acquire(&kmem.lock);
801043e0:	83 ec 0c             	sub    $0xc,%esp
801043e3:	68 20 47 11 80       	push   $0x80114720
801043e8:	e8 d3 21 00 00       	call   801065c0 <acquire>
801043ed:	83 c4 10             	add    $0x10,%esp
801043f0:	eb d2                	jmp    801043c4 <kfree+0x44>
801043f2:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
    release(&kmem.lock);
801043f8:	c7 45 08 20 47 11 80 	movl   $0x80114720,0x8(%ebp)
}
801043ff:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80104402:	c9                   	leave
    release(&kmem.lock);
80104403:	e9 58 21 00 00       	jmp    80106560 <release>
    panic("kfree");
80104408:	83 ec 0c             	sub    $0xc,%esp
8010440b:	68 e9 99 10 80       	push   $0x801099e9
80104410:	e8 4b dd ff ff       	call   80102160 <panic>
80104415:	8d 76 00             	lea    0x0(%esi),%esi
80104418:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010441f:	00 

80104420 <freerange>:
{
80104420:	55                   	push   %ebp
80104421:	89 e5                	mov    %esp,%ebp
80104423:	56                   	push   %esi
80104424:	53                   	push   %ebx
  p = (char*)PGROUNDUP((uint)vstart);
80104425:	8b 45 08             	mov    0x8(%ebp),%eax
{
80104428:	8b 75 0c             	mov    0xc(%ebp),%esi
  p = (char*)PGROUNDUP((uint)vstart);
8010442b:	8d 98 ff 0f 00 00    	lea    0xfff(%eax),%ebx
80104431:	81 e3 00 f0 ff ff    	and    $0xfffff000,%ebx
  for(; p + PGSIZE <= (char*)vend; p += PGSIZE)
80104437:	81 c3 00 10 00 00    	add    $0x1000,%ebx
8010443d:	39 de                	cmp    %ebx,%esi
8010443f:	72 2b                	jb     8010446c <freerange+0x4c>
80104441:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
80104448:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010444f:	00 
    kfree(p);
80104450:	83 ec 0c             	sub    $0xc,%esp
80104453:	8d 83 00 f0 ff ff    	lea    -0x1000(%ebx),%eax
  for(; p + PGSIZE <= (char*)vend; p += PGSIZE)
80104459:	81 c3 00 10 00 00    	add    $0x1000,%ebx
    kfree(p);
8010445f:	50                   	push   %eax
80104460:	e8 1b ff ff ff       	call   80104380 <kfree>
  for(; p + PGSIZE <= (char*)vend; p += PGSIZE)
80104465:	83 c4 10             	add    $0x10,%esp
80104468:	39 de                	cmp    %ebx,%esi
8010446a:	73 e4                	jae    80104450 <freerange+0x30>
}
8010446c:	8d 65 f8             	lea    -0x8(%ebp),%esp
8010446f:	5b                   	pop    %ebx
80104470:	5e                   	pop    %esi
80104471:	5d                   	pop    %ebp
80104472:	c3                   	ret
80104473:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
80104478:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010447f:	00 

80104480 <kinit2>:
{
80104480:	55                   	push   %ebp
80104481:	89 e5                	mov    %esp,%ebp
80104483:	56                   	push   %esi
80104484:	53                   	push   %ebx
  p = (char*)PGROUNDUP((uint)vstart);
80104485:	8b 45 08             	mov    0x8(%ebp),%eax
{
80104488:	8b 75 0c             	mov    0xc(%ebp),%esi
  p = (char*)PGROUNDUP((uint)vstart);
8010448b:	8d 98 ff 0f 00 00    	lea    0xfff(%eax),%ebx
80104491:	81 e3 00 f0 ff ff    	and    $0xfffff000,%ebx
  for(; p + PGSIZE <= (char*)vend; p += PGSIZE)
80104497:	81 c3 00 10 00 00    	add    $0x1000,%ebx
8010449d:	39 de                	cmp    %ebx,%esi
8010449f:	72 2b                	jb     801044cc <kinit2+0x4c>
801044a1:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
801044a8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801044af:	00 
    kfree(p);
801044b0:	83 ec 0c             	sub    $0xc,%esp
801044b3:	8d 83 00 f0 ff ff    	lea    -0x1000(%ebx),%eax
  for(; p + PGSIZE <= (char*)vend; p += PGSIZE)
801044b9:	81 c3 00 10 00 00    	add    $0x1000,%ebx
    kfree(p);
801044bf:	50                   	push   %eax
801044c0:	e8 bb fe ff ff       	call   80104380 <kfree>
  for(; p + PGSIZE <= (char*)vend; p += PGSIZE)
801044c5:	83 c4 10             	add    $0x10,%esp
801044c8:	39 de                	cmp    %ebx,%esi
801044ca:	73 e4                	jae    801044b0 <kinit2+0x30>
  kmem.use_lock = 1;
801044cc:	c7 05 54 47 11 80 01 	movl   $0x1,0x80114754
801044d3:	00 00 00 
}
801044d6:	8d 65 f8             	lea    -0x8(%ebp),%esp
801044d9:	5b                   	pop    %ebx
801044da:	5e                   	pop    %esi
801044db:	5d                   	pop    %ebp
801044dc:	c3                   	ret
801044dd:	8d 76 00             	lea    0x0(%esi),%esi

801044e0 <kinit1>:
{
801044e0:	55                   	push   %ebp
801044e1:	89 e5                	mov    %esp,%ebp
801044e3:	56                   	push   %esi
801044e4:	53                   	push   %ebx
801044e5:	8b 75 0c             	mov    0xc(%ebp),%esi
  initlock(&kmem.lock, "kmem");
801044e8:	83 ec 08             	sub    $0x8,%esp
801044eb:	68 ef 99 10 80       	push   $0x801099ef
801044f0:	68 20 47 11 80       	push   $0x80114720
801044f5:	e8 a6 1e 00 00       	call   801063a0 <initlock>
  p = (char*)PGROUNDUP((uint)vstart);
801044fa:	8b 45 08             	mov    0x8(%ebp),%eax
  for(; p + PGSIZE <= (char*)vend; p += PGSIZE)
801044fd:	83 c4 10             	add    $0x10,%esp
  kmem.use_lock = 0;
80104500:	c7 05 54 47 11 80 00 	movl   $0x0,0x80114754
80104507:	00 00 00 
  p = (char*)PGROUNDUP((uint)vstart);
8010450a:	8d 98 ff 0f 00 00    	lea    0xfff(%eax),%ebx
80104510:	81 e3 00 f0 ff ff    	and    $0xfffff000,%ebx
  for(; p + PGSIZE <= (char*)vend; p += PGSIZE)
80104516:	81 c3 00 10 00 00    	add    $0x1000,%ebx
8010451c:	39 de                	cmp    %ebx,%esi
8010451e:	72 1c                	jb     8010453c <kinit1+0x5c>
    kfree(p);
80104520:	83 ec 0c             	sub    $0xc,%esp
80104523:	8d 83 00 f0 ff ff    	lea    -0x1000(%ebx),%eax
  for(; p + PGSIZE <= (char*)vend; p += PGSIZE)
80104529:	81 c3 00 10 00 00    	add    $0x1000,%ebx
    kfree(p);
8010452f:	50                   	push   %eax
80104530:	e8 4b fe ff ff       	call   80104380 <kfree>
  for(; p + PGSIZE <= (char*)vend; p += PGSIZE)
80104535:	83 c4 10             	add    $0x10,%esp
80104538:	39 de                	cmp    %ebx,%esi
8010453a:	73 e4                	jae    80104520 <kinit1+0x40>
}
8010453c:	8d 65 f8             	lea    -0x8(%ebp),%esp
8010453f:	5b                   	pop    %ebx
80104540:	5e                   	pop    %esi
80104541:	5d                   	pop    %ebp
80104542:	c3                   	ret
80104543:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
80104548:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010454f:	00 

80104550 <kalloc>:
char*
kalloc(void)
{
  struct run *r;

  if(kmem.use_lock)
80104550:	a1 54 47 11 80       	mov    0x80114754,%eax
80104555:	85 c0                	test   %eax,%eax
80104557:	75 1f                	jne    80104578 <kalloc+0x28>
    acquire(&kmem.lock);
  r = kmem.freelist;
80104559:	a1 58 47 11 80       	mov    0x80114758,%eax
  if(r)
8010455e:	85 c0                	test   %eax,%eax
80104560:	74 0e                	je     80104570 <kalloc+0x20>
    kmem.freelist = r->next;
80104562:	8b 10                	mov    (%eax),%edx
80104564:	89 15 58 47 11 80    	mov    %edx,0x80114758
  if(kmem.use_lock)
8010456a:	c3                   	ret
8010456b:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
    release(&kmem.lock);
  return (char*)r;
}
80104570:	c3                   	ret
80104571:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
{
80104578:	55                   	push   %ebp
80104579:	89 e5                	mov    %esp,%ebp
8010457b:	83 ec 24             	sub    $0x24,%esp
    acquire(&kmem.lock);
8010457e:	68 20 47 11 80       	push   $0x80114720
80104583:	e8 38 20 00 00       	call   801065c0 <acquire>
  r = kmem.freelist;
80104588:	a1 58 47 11 80       	mov    0x80114758,%eax
  if(kmem.use_lock)
8010458d:	8b 15 54 47 11 80    	mov    0x80114754,%edx
  if(r)
80104593:	83 c4 10             	add    $0x10,%esp
80104596:	85 c0                	test   %eax,%eax
80104598:	74 08                	je     801045a2 <kalloc+0x52>
    kmem.freelist = r->next;
8010459a:	8b 08                	mov    (%eax),%ecx
8010459c:	89 0d 58 47 11 80    	mov    %ecx,0x80114758
  if(kmem.use_lock)
801045a2:	85 d2                	test   %edx,%edx
801045a4:	74 16                	je     801045bc <kalloc+0x6c>
    release(&kmem.lock);
801045a6:	83 ec 0c             	sub    $0xc,%esp
801045a9:	89 45 f4             	mov    %eax,-0xc(%ebp)
801045ac:	68 20 47 11 80       	push   $0x80114720
801045b1:	e8 aa 1f 00 00       	call   80106560 <release>
801045b6:	8b 45 f4             	mov    -0xc(%ebp),%eax
801045b9:	83 c4 10             	add    $0x10,%esp
}
801045bc:	c9                   	leave
801045bd:	c3                   	ret
801045be:	66 90                	xchg   %ax,%ax

801045c0 <kbdgetc>:
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
801045c0:	ba 64 00 00 00       	mov    $0x64,%edx
801045c5:	ec                   	in     (%dx),%al
    normalmap, shiftmap, ctlmap, ctlmap
  };
  uint st, data, c;

  st = inb(KBSTATP);
  if((st & KBS_DIB) == 0)
801045c6:	a8 01                	test   $0x1,%al
801045c8:	0f 84 c2 00 00 00    	je     80104690 <kbdgetc+0xd0>
{
801045ce:	55                   	push   %ebp
801045cf:	ba 60 00 00 00       	mov    $0x60,%edx
801045d4:	89 e5                	mov    %esp,%ebp
801045d6:	53                   	push   %ebx
801045d7:	ec                   	in     (%dx),%al
    return -1;
  data = inb(KBDATAP);

  if(data == 0xE0){
    shift |= E0ESC;
801045d8:	8b 1d 5c 47 11 80    	mov    0x8011475c,%ebx
  data = inb(KBDATAP);
801045de:	0f b6 c8             	movzbl %al,%ecx
  if(data == 0xE0){
801045e1:	3c e0                	cmp    $0xe0,%al
801045e3:	74 53                	je     80104638 <kbdgetc+0x78>
    return 0;
  } else if(data & 0x80){
801045e5:	84 c0                	test   %al,%al
801045e7:	78 67                	js     80104650 <kbdgetc+0x90>
    // Key released
    data = (shift & E0ESC ? data : data & 0x7F);
    shift &= ~(shiftcode[data] | E0ESC);
    return 0;
  } else if(shift & E0ESC){
801045e9:	f6 c3 40             	test   $0x40,%bl
801045ec:	74 09                	je     801045f7 <kbdgetc+0x37>
    // Last character was an E0 escape; or with 0x80
    data |= 0x80;
801045ee:	83 c8 80             	or     $0xffffff80,%eax
    shift &= ~E0ESC;
801045f1:	83 e3 bf             	and    $0xffffffbf,%ebx
    data |= 0x80;
801045f4:	0f b6 c8             	movzbl %al,%ecx
  }

  shift |= shiftcode[data];
801045f7:	0f b6 91 40 a9 10 80 	movzbl -0x7fef56c0(%ecx),%edx
  shift ^= togglecode[data];
801045fe:	0f b6 81 40 a8 10 80 	movzbl -0x7fef57c0(%ecx),%eax
  shift |= shiftcode[data];
80104605:	09 da                	or     %ebx,%edx
  shift ^= togglecode[data];
80104607:	31 c2                	xor    %eax,%edx
  c = charcode[shift & (CTL | SHIFT)][data];
80104609:	89 d0                	mov    %edx,%eax
  shift ^= togglecode[data];
8010460b:	89 15 5c 47 11 80    	mov    %edx,0x8011475c
  c = charcode[shift & (CTL | SHIFT)][data];
80104611:	83 e0 03             	and    $0x3,%eax
  if(shift & CAPSLOCK){
80104614:	83 e2 08             	and    $0x8,%edx
  c = charcode[shift & (CTL | SHIFT)][data];
80104617:	8b 04 85 20 a8 10 80 	mov    -0x7fef57e0(,%eax,4),%eax
8010461e:	0f b6 04 08          	movzbl (%eax,%ecx,1),%eax
  if(shift & CAPSLOCK){
80104622:	74 0b                	je     8010462f <kbdgetc+0x6f>
    if('a' <= c && c <= 'z')
80104624:	8d 50 9f             	lea    -0x61(%eax),%edx
80104627:	83 fa 19             	cmp    $0x19,%edx
8010462a:	77 4c                	ja     80104678 <kbdgetc+0xb8>
      c += 'A' - 'a';
8010462c:	83 e8 20             	sub    $0x20,%eax
    else if('A' <= c && c <= 'Z')
      c += 'a' - 'A';
  }
  return c;
}
8010462f:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80104632:	c9                   	leave
80104633:	c3                   	ret
80104634:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
    shift |= E0ESC;
80104638:	83 cb 40             	or     $0x40,%ebx
    return 0;
8010463b:	31 c0                	xor    %eax,%eax
    shift |= E0ESC;
8010463d:	89 1d 5c 47 11 80    	mov    %ebx,0x8011475c
}
80104643:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80104646:	c9                   	leave
80104647:	c3                   	ret
80104648:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010464f:	00 
    data = (shift & E0ESC ? data : data & 0x7F);
80104650:	83 e0 7f             	and    $0x7f,%eax
80104653:	f6 c3 40             	test   $0x40,%bl
80104656:	0f 44 c8             	cmove  %eax,%ecx
    shift &= ~(shiftcode[data] | E0ESC);
80104659:	0f b6 81 40 a9 10 80 	movzbl -0x7fef56c0(%ecx),%eax
80104660:	83 c8 40             	or     $0x40,%eax
80104663:	0f b6 c0             	movzbl %al,%eax
80104666:	f7 d0                	not    %eax
80104668:	21 d8                	and    %ebx,%eax
8010466a:	a3 5c 47 11 80       	mov    %eax,0x8011475c
    return 0;
8010466f:	31 c0                	xor    %eax,%eax
80104671:	eb d0                	jmp    80104643 <kbdgetc+0x83>
80104673:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
    else if('A' <= c && c <= 'Z')
80104678:	8d 48 bf             	lea    -0x41(%eax),%ecx
      c += 'a' - 'A';
8010467b:	8d 50 20             	lea    0x20(%eax),%edx
}
8010467e:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80104681:	c9                   	leave
      c += 'a' - 'A';
80104682:	83 f9 1a             	cmp    $0x1a,%ecx
80104685:	0f 42 c2             	cmovb  %edx,%eax
}
80104688:	c3                   	ret
80104689:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
    return -1;
80104690:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
80104695:	c3                   	ret
80104696:	66 90                	xchg   %ax,%ax
80104698:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010469f:	00 

801046a0 <kbdintr>:

void
kbdintr(void)
{
801046a0:	55                   	push   %ebp
801046a1:	89 e5                	mov    %esp,%ebp
801046a3:	83 ec 14             	sub    $0x14,%esp
  consoleintr(kbdgetc);
801046a6:	68 c0 45 10 80       	push   $0x801045c0
801046ab:	e8 e0 df ff ff       	call   80102690 <consoleintr>
}
801046b0:	83 c4 10             	add    $0x10,%esp
801046b3:	c9                   	leave
801046b4:	c3                   	ret
801046b5:	66 90                	xchg   %ax,%ax
801046b7:	66 90                	xchg   %ax,%ax
801046b9:	66 90                	xchg   %ax,%ax
801046bb:	66 90                	xchg   %ax,%ax
801046bd:	66 90                	xchg   %ax,%ax
801046bf:	90                   	nop

801046c0 <lapicinit>:
}

void
lapicinit(void)
{
  if(!lapic)
801046c0:	a1 60 47 11 80       	mov    0x80114760,%eax
801046c5:	85 c0                	test   %eax,%eax
801046c7:	0f 84 cb 00 00 00    	je     80104798 <lapicinit+0xd8>
  lapic[index] = value;
801046cd:	c7 80 f0 00 00 00 3f 	movl   $0x13f,0xf0(%eax)
801046d4:	01 00 00 
  lapic[ID];  // wait for write to finish, by reading
801046d7:	8b 50 20             	mov    0x20(%eax),%edx
  lapic[index] = value;
801046da:	c7 80 e0 03 00 00 0b 	movl   $0xb,0x3e0(%eax)
801046e1:	00 00 00 
  lapic[ID];  // wait for write to finish, by reading
801046e4:	8b 50 20             	mov    0x20(%eax),%edx
  lapic[index] = value;
801046e7:	c7 80 20 03 00 00 20 	movl   $0x20020,0x320(%eax)
801046ee:	00 02 00 
  lapic[ID];  // wait for write to finish, by reading
801046f1:	8b 50 20             	mov    0x20(%eax),%edx
  lapic[index] = value;
801046f4:	c7 80 80 03 00 00 80 	movl   $0x989680,0x380(%eax)
801046fb:	96 98 00 
  lapic[ID];  // wait for write to finish, by reading
801046fe:	8b 50 20             	mov    0x20(%eax),%edx
  lapic[index] = value;
80104701:	c7 80 50 03 00 00 00 	movl   $0x10000,0x350(%eax)
80104708:	00 01 00 
  lapic[ID];  // wait for write to finish, by reading
8010470b:	8b 50 20             	mov    0x20(%eax),%edx
  lapic[index] = value;
8010470e:	c7 80 60 03 00 00 00 	movl   $0x10000,0x360(%eax)
80104715:	00 01 00 
  lapic[ID];  // wait for write to finish, by reading
80104718:	8b 50 20             	mov    0x20(%eax),%edx
  lapicw(LINT0, MASKED);
  lapicw(LINT1, MASKED);

  // Disable performance counter overflow interrupts
  // on machines that provide that interrupt entry.
  if(((lapic[VER]>>16) & 0xFF) >= 4)
8010471b:	8b 50 30             	mov    0x30(%eax),%edx
8010471e:	81 e2 00 00 fc 00    	and    $0xfc0000,%edx
80104724:	75 7a                	jne    801047a0 <lapicinit+0xe0>
  lapic[index] = value;
80104726:	c7 80 70 03 00 00 33 	movl   $0x33,0x370(%eax)
8010472d:	00 00 00 
  lapic[ID];  // wait for write to finish, by reading
80104730:	8b 50 20             	mov    0x20(%eax),%edx
  lapic[index] = value;
80104733:	c7 80 80 02 00 00 00 	movl   $0x0,0x280(%eax)
8010473a:	00 00 00 
  lapic[ID];  // wait for write to finish, by reading
8010473d:	8b 50 20             	mov    0x20(%eax),%edx
  lapic[index] = value;
80104740:	c7 80 80 02 00 00 00 	movl   $0x0,0x280(%eax)
80104747:	00 00 00 
  lapic[ID];  // wait for write to finish, by reading
8010474a:	8b 50 20             	mov    0x20(%eax),%edx
  lapic[index] = value;
8010474d:	c7 80 b0 00 00 00 00 	movl   $0x0,0xb0(%eax)
80104754:	00 00 00 
  lapic[ID];  // wait for write to finish, by reading
80104757:	8b 50 20             	mov    0x20(%eax),%edx
  lapic[index] = value;
8010475a:	c7 80 10 03 00 00 00 	movl   $0x0,0x310(%eax)
80104761:	00 00 00 
  lapic[ID];  // wait for write to finish, by reading
80104764:	8b 50 20             	mov    0x20(%eax),%edx
  lapic[index] = value;
80104767:	c7 80 00 03 00 00 00 	movl   $0x88500,0x300(%eax)
8010476e:	85 08 00 
  lapic[ID];  // wait for write to finish, by reading
80104771:	8b 50 20             	mov    0x20(%eax),%edx
  lapicw(EOI, 0);

  // Send an Init Level De-Assert to synchronise arbitration ID's.
  lapicw(ICRHI, 0);
  lapicw(ICRLO, BCAST | INIT | LEVEL);
  while(lapic[ICRLO] & DELIVS)
80104774:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
80104778:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010477f:	00 
80104780:	8b 90 00 03 00 00    	mov    0x300(%eax),%edx
80104786:	80 e6 10             	and    $0x10,%dh
80104789:	75 f5                	jne    80104780 <lapicinit+0xc0>
  lapic[index] = value;
8010478b:	c7 80 80 00 00 00 00 	movl   $0x0,0x80(%eax)
80104792:	00 00 00 
  lapic[ID];  // wait for write to finish, by reading
80104795:	8b 40 20             	mov    0x20(%eax),%eax
    ;

  // Enable interrupts on the APIC (but not on the processor).
  lapicw(TPR, 0);
}
80104798:	c3                   	ret
80104799:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  lapic[index] = value;
801047a0:	c7 80 40 03 00 00 00 	movl   $0x10000,0x340(%eax)
801047a7:	00 01 00 
  lapic[ID];  // wait for write to finish, by reading
801047aa:	8b 50 20             	mov    0x20(%eax),%edx
}
801047ad:	e9 74 ff ff ff       	jmp    80104726 <lapicinit+0x66>
801047b2:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
801047b8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801047bf:	00 

801047c0 <lapicid>:

int
lapicid(void)
{
  if (!lapic)
801047c0:	a1 60 47 11 80       	mov    0x80114760,%eax
801047c5:	85 c0                	test   %eax,%eax
801047c7:	74 07                	je     801047d0 <lapicid+0x10>
    return 0;
  return lapic[ID] >> 24;
801047c9:	8b 40 20             	mov    0x20(%eax),%eax
801047cc:	c1 e8 18             	shr    $0x18,%eax
801047cf:	c3                   	ret
801047d0:	31 c0                	xor    %eax,%eax
}
801047d2:	c3                   	ret
801047d3:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
801047d8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801047df:	00 

801047e0 <lapiceoi>:

// Acknowledge interrupt.
void
lapiceoi(void)
{
  if(lapic)
801047e0:	a1 60 47 11 80       	mov    0x80114760,%eax
801047e5:	85 c0                	test   %eax,%eax
801047e7:	74 0d                	je     801047f6 <lapiceoi+0x16>
  lapic[index] = value;
801047e9:	c7 80 b0 00 00 00 00 	movl   $0x0,0xb0(%eax)
801047f0:	00 00 00 
  lapic[ID];  // wait for write to finish, by reading
801047f3:	8b 40 20             	mov    0x20(%eax),%eax
    lapicw(EOI, 0);
}
801047f6:	c3                   	ret
801047f7:	90                   	nop
801047f8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801047ff:	00 

80104800 <microdelay>:
// Spin for a given number of microseconds.
// On real hardware would want to tune this dynamically.
void
microdelay(int us)
{
}
80104800:	c3                   	ret
80104801:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
80104808:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010480f:	00 

80104810 <lapicstartap>:

// Start additional processor running entry code at addr.
// See Appendix B of MultiProcessor Specification.
void
lapicstartap(uchar apicid, uint addr)
{
80104810:	55                   	push   %ebp
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
80104811:	b8 0f 00 00 00       	mov    $0xf,%eax
80104816:	ba 70 00 00 00       	mov    $0x70,%edx
8010481b:	89 e5                	mov    %esp,%ebp
8010481d:	56                   	push   %esi
8010481e:	8b 4d 0c             	mov    0xc(%ebp),%ecx
80104821:	53                   	push   %ebx
80104822:	8b 5d 08             	mov    0x8(%ebp),%ebx
80104825:	ee                   	out    %al,(%dx)
80104826:	b8 0a 00 00 00       	mov    $0xa,%eax
8010482b:	ba 71 00 00 00       	mov    $0x71,%edx
80104830:	ee                   	out    %al,(%dx)
  // and the warm reset vector (DWORD based at 40:67) to point at
  // the AP startup code prior to the [universal startup algorithm]."
  outb(CMOS_PORT, 0xF);  // offset 0xF is shutdown code
  outb(CMOS_PORT+1, 0x0A);
  wrv = (ushort*)P2V((0x40<<4 | 0x67));  // Warm reset vector
  wrv[0] = 0;
80104831:	31 c0                	xor    %eax,%eax
  lapic[index] = value;
80104833:	c1 e3 18             	shl    $0x18,%ebx
  wrv[0] = 0;
80104836:	66 a3 67 04 00 80    	mov    %ax,0x80000467
  wrv[1] = addr >> 4;
8010483c:	89 c8                	mov    %ecx,%eax
  // when it is in the halted state due to an INIT.  So the second
  // should be ignored, but it is part of the official Intel algorithm.
  // Bochs complains about the second one.  Too bad for Bochs.
  for(i = 0; i < 2; i++){
    lapicw(ICRHI, apicid<<24);
    lapicw(ICRLO, STARTUP | (addr>>12));
8010483e:	c1 e9 0c             	shr    $0xc,%ecx
  wrv[1] = addr >> 4;
80104841:	c1 e8 04             	shr    $0x4,%eax
    lapicw(ICRLO, STARTUP | (addr>>12));
80104844:	80 cd 06             	or     $0x6,%ch
  wrv[1] = addr >> 4;
80104847:	66 a3 69 04 00 80    	mov    %ax,0x80000469
  lapic[index] = value;
8010484d:	a1 60 47 11 80       	mov    0x80114760,%eax
80104852:	89 98 10 03 00 00    	mov    %ebx,0x310(%eax)
  lapic[ID];  // wait for write to finish, by reading
80104858:	8b 50 20             	mov    0x20(%eax),%edx
  lapic[index] = value;
8010485b:	c7 80 00 03 00 00 00 	movl   $0xc500,0x300(%eax)
80104862:	c5 00 00 
  lapic[ID];  // wait for write to finish, by reading
80104865:	8b 50 20             	mov    0x20(%eax),%edx
  lapic[index] = value;
80104868:	c7 80 00 03 00 00 00 	movl   $0x8500,0x300(%eax)
8010486f:	85 00 00 
  lapic[ID];  // wait for write to finish, by reading
80104872:	8b 50 20             	mov    0x20(%eax),%edx
    lapicw(ICRLO, STARTUP | (addr>>12));
80104875:	ba 02 00 00 00       	mov    $0x2,%edx
  lapic[index] = value;
8010487a:	89 98 10 03 00 00    	mov    %ebx,0x310(%eax)
  lapic[ID];  // wait for write to finish, by reading
80104880:	8b 70 20             	mov    0x20(%eax),%esi
  lapic[index] = value;
80104883:	89 88 00 03 00 00    	mov    %ecx,0x300(%eax)
  lapic[ID];  // wait for write to finish, by reading
80104889:	8b 70 20             	mov    0x20(%eax),%esi
  for(i = 0; i < 2; i++){
8010488c:	83 fa 01             	cmp    $0x1,%edx
8010488f:	75 07                	jne    80104898 <lapicstartap+0x88>
    microdelay(200);
  }
}
80104891:	5b                   	pop    %ebx
80104892:	5e                   	pop    %esi
80104893:	5d                   	pop    %ebp
80104894:	c3                   	ret
80104895:	8d 76 00             	lea    0x0(%esi),%esi
80104898:	ba 01 00 00 00       	mov    $0x1,%edx
8010489d:	eb db                	jmp    8010487a <lapicstartap+0x6a>
8010489f:	90                   	nop

801048a0 <cmostime>:
}

// qemu seems to use 24-hour GWT and the values are BCD encoded
void
cmostime(struct rtcdate *r)
{
801048a0:	55                   	push   %ebp
801048a1:	b8 0b 00 00 00       	mov    $0xb,%eax
801048a6:	ba 70 00 00 00       	mov    $0x70,%edx
801048ab:	89 e5                	mov    %esp,%ebp
801048ad:	57                   	push   %edi
801048ae:	56                   	push   %esi
801048af:	53                   	push   %ebx
801048b0:	83 ec 4c             	sub    $0x4c,%esp
801048b3:	ee                   	out    %al,(%dx)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
801048b4:	ba 71 00 00 00       	mov    $0x71,%edx
801048b9:	ec                   	in     (%dx),%al
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
801048ba:	88 45 b4             	mov    %al,-0x4c(%ebp)
801048bd:	8d 76 00             	lea    0x0(%esi),%esi
801048c0:	31 c0                	xor    %eax,%eax
801048c2:	ba 70 00 00 00       	mov    $0x70,%edx
801048c7:	ee                   	out    %al,(%dx)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
801048c8:	ba 71 00 00 00       	mov    $0x71,%edx
801048cd:	ec                   	in     (%dx),%al
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
801048ce:	ba 70 00 00 00       	mov    $0x70,%edx
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
801048d3:	88 45 b7             	mov    %al,-0x49(%ebp)
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
801048d6:	b8 02 00 00 00       	mov    $0x2,%eax
801048db:	ee                   	out    %al,(%dx)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
801048dc:	ba 71 00 00 00       	mov    $0x71,%edx
801048e1:	ec                   	in     (%dx),%al
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
801048e2:	ba 70 00 00 00       	mov    $0x70,%edx
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
801048e7:	88 45 b6             	mov    %al,-0x4a(%ebp)
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
801048ea:	b8 04 00 00 00       	mov    $0x4,%eax
801048ef:	ee                   	out    %al,(%dx)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
801048f0:	ba 71 00 00 00       	mov    $0x71,%edx
801048f5:	ec                   	in     (%dx),%al
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
801048f6:	ba 70 00 00 00       	mov    $0x70,%edx
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
801048fb:	88 45 b5             	mov    %al,-0x4b(%ebp)
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
801048fe:	b8 07 00 00 00       	mov    $0x7,%eax
80104903:	ee                   	out    %al,(%dx)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
80104904:	ba 71 00 00 00       	mov    $0x71,%edx
80104909:	ec                   	in     (%dx),%al
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
8010490a:	ba 70 00 00 00       	mov    $0x70,%edx
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
8010490f:	89 c7                	mov    %eax,%edi
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
80104911:	b8 08 00 00 00       	mov    $0x8,%eax
80104916:	ee                   	out    %al,(%dx)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
80104917:	ba 71 00 00 00       	mov    $0x71,%edx
8010491c:	ec                   	in     (%dx),%al
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
8010491d:	ba 70 00 00 00       	mov    $0x70,%edx
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
80104922:	89 c6                	mov    %eax,%esi
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
80104924:	b8 09 00 00 00       	mov    $0x9,%eax
80104929:	ee                   	out    %al,(%dx)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
8010492a:	ba 71 00 00 00       	mov    $0x71,%edx
8010492f:	ec                   	in     (%dx),%al
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
80104930:	ba 70 00 00 00       	mov    $0x70,%edx
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
80104935:	0f b6 d8             	movzbl %al,%ebx
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
80104938:	b8 0a 00 00 00       	mov    $0xa,%eax
8010493d:	ee                   	out    %al,(%dx)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
8010493e:	ba 71 00 00 00       	mov    $0x71,%edx
80104943:	ec                   	in     (%dx),%al
  bcd = (sb & (1 << 2)) == 0;

  // make sure CMOS doesn't modify time while we read it
  for(;;) {
    fill_rtcdate(&t1);
    if(cmos_read(CMOS_STATA) & CMOS_UIP)
80104944:	84 c0                	test   %al,%al
80104946:	0f 88 74 ff ff ff    	js     801048c0 <cmostime+0x20>
  return inb(CMOS_RETURN);
8010494c:	0f b6 45 b7          	movzbl -0x49(%ebp),%eax
80104950:	89 fa                	mov    %edi,%edx
80104952:	89 5d cc             	mov    %ebx,-0x34(%ebp)
80104955:	0f b6 fa             	movzbl %dl,%edi
80104958:	89 f2                	mov    %esi,%edx
8010495a:	89 45 b8             	mov    %eax,-0x48(%ebp)
8010495d:	0f b6 45 b6          	movzbl -0x4a(%ebp),%eax
80104961:	0f b6 f2             	movzbl %dl,%esi
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
80104964:	ba 70 00 00 00       	mov    $0x70,%edx
80104969:	89 7d c4             	mov    %edi,-0x3c(%ebp)
8010496c:	89 45 bc             	mov    %eax,-0x44(%ebp)
8010496f:	0f b6 45 b5          	movzbl -0x4b(%ebp),%eax
80104973:	89 75 c8             	mov    %esi,-0x38(%ebp)
80104976:	89 45 c0             	mov    %eax,-0x40(%ebp)
80104979:	31 c0                	xor    %eax,%eax
8010497b:	ee                   	out    %al,(%dx)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
8010497c:	ba 71 00 00 00       	mov    $0x71,%edx
80104981:	ec                   	in     (%dx),%al
80104982:	0f b6 c0             	movzbl %al,%eax
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
80104985:	ba 70 00 00 00       	mov    $0x70,%edx
8010498a:	89 45 d0             	mov    %eax,-0x30(%ebp)
8010498d:	b8 02 00 00 00       	mov    $0x2,%eax
80104992:	ee                   	out    %al,(%dx)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
80104993:	ba 71 00 00 00       	mov    $0x71,%edx
80104998:	ec                   	in     (%dx),%al
80104999:	0f b6 c0             	movzbl %al,%eax
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
8010499c:	ba 70 00 00 00       	mov    $0x70,%edx
801049a1:	89 45 d4             	mov    %eax,-0x2c(%ebp)
801049a4:	b8 04 00 00 00       	mov    $0x4,%eax
801049a9:	ee                   	out    %al,(%dx)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
801049aa:	ba 71 00 00 00       	mov    $0x71,%edx
801049af:	ec                   	in     (%dx),%al
801049b0:	0f b6 c0             	movzbl %al,%eax
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
801049b3:	ba 70 00 00 00       	mov    $0x70,%edx
801049b8:	89 45 d8             	mov    %eax,-0x28(%ebp)
801049bb:	b8 07 00 00 00       	mov    $0x7,%eax
801049c0:	ee                   	out    %al,(%dx)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
801049c1:	ba 71 00 00 00       	mov    $0x71,%edx
801049c6:	ec                   	in     (%dx),%al
801049c7:	0f b6 c0             	movzbl %al,%eax
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
801049ca:	ba 70 00 00 00       	mov    $0x70,%edx
801049cf:	89 45 dc             	mov    %eax,-0x24(%ebp)
801049d2:	b8 08 00 00 00       	mov    $0x8,%eax
801049d7:	ee                   	out    %al,(%dx)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
801049d8:	ba 71 00 00 00       	mov    $0x71,%edx
801049dd:	ec                   	in     (%dx),%al
801049de:	0f b6 c0             	movzbl %al,%eax
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
801049e1:	ba 70 00 00 00       	mov    $0x70,%edx
801049e6:	89 45 e0             	mov    %eax,-0x20(%ebp)
801049e9:	b8 09 00 00 00       	mov    $0x9,%eax
801049ee:	ee                   	out    %al,(%dx)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
801049ef:	ba 71 00 00 00       	mov    $0x71,%edx
801049f4:	ec                   	in     (%dx),%al
801049f5:	0f b6 c0             	movzbl %al,%eax
        continue;
    fill_rtcdate(&t2);
    if(memcmp(&t1, &t2, sizeof(t1)) == 0)
801049f8:	83 ec 04             	sub    $0x4,%esp
  return inb(CMOS_RETURN);
801049fb:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    if(memcmp(&t1, &t2, sizeof(t1)) == 0)
801049fe:	8d 45 d0             	lea    -0x30(%ebp),%eax
80104a01:	6a 18                	push   $0x18
80104a03:	50                   	push   %eax
80104a04:	8d 45 b8             	lea    -0x48(%ebp),%eax
80104a07:	50                   	push   %eax
80104a08:	e8 13 1d 00 00       	call   80106720 <memcmp>
80104a0d:	83 c4 10             	add    $0x10,%esp
80104a10:	85 c0                	test   %eax,%eax
80104a12:	0f 85 a8 fe ff ff    	jne    801048c0 <cmostime+0x20>
      break;
  }

  // convert
  if(bcd) {
80104a18:	8b 5d 08             	mov    0x8(%ebp),%ebx
80104a1b:	f6 45 b4 04          	testb  $0x4,-0x4c(%ebp)
80104a1f:	75 78                	jne    80104a99 <cmostime+0x1f9>
#define    CONV(x)     (t1.x = ((t1.x >> 4) * 10) + (t1.x & 0xf))
    CONV(second);
80104a21:	8b 45 b8             	mov    -0x48(%ebp),%eax
80104a24:	89 c2                	mov    %eax,%edx
80104a26:	83 e0 0f             	and    $0xf,%eax
80104a29:	c1 ea 04             	shr    $0x4,%edx
80104a2c:	8d 14 92             	lea    (%edx,%edx,4),%edx
80104a2f:	8d 04 50             	lea    (%eax,%edx,2),%eax
80104a32:	89 45 b8             	mov    %eax,-0x48(%ebp)
    CONV(minute);
80104a35:	8b 45 bc             	mov    -0x44(%ebp),%eax
80104a38:	89 c2                	mov    %eax,%edx
80104a3a:	83 e0 0f             	and    $0xf,%eax
80104a3d:	c1 ea 04             	shr    $0x4,%edx
80104a40:	8d 14 92             	lea    (%edx,%edx,4),%edx
80104a43:	8d 04 50             	lea    (%eax,%edx,2),%eax
80104a46:	89 45 bc             	mov    %eax,-0x44(%ebp)
    CONV(hour  );
80104a49:	8b 45 c0             	mov    -0x40(%ebp),%eax
80104a4c:	89 c2                	mov    %eax,%edx
80104a4e:	83 e0 0f             	and    $0xf,%eax
80104a51:	c1 ea 04             	shr    $0x4,%edx
80104a54:	8d 14 92             	lea    (%edx,%edx,4),%edx
80104a57:	8d 04 50             	lea    (%eax,%edx,2),%eax
80104a5a:	89 45 c0             	mov    %eax,-0x40(%ebp)
    CONV(day   );
80104a5d:	8b 45 c4             	mov    -0x3c(%ebp),%eax
80104a60:	89 c2                	mov    %eax,%edx
80104a62:	83 e0 0f             	and    $0xf,%eax
80104a65:	c1 ea 04             	shr    $0x4,%edx
80104a68:	8d 14 92             	lea    (%edx,%edx,4),%edx
80104a6b:	8d 04 50             	lea    (%eax,%edx,2),%eax
80104a6e:	89 45 c4             	mov    %eax,-0x3c(%ebp)
    CONV(month );
80104a71:	8b 45 c8             	mov    -0x38(%ebp),%eax
80104a74:	89 c2                	mov    %eax,%edx
80104a76:	83 e0 0f             	and    $0xf,%eax
80104a79:	c1 ea 04             	shr    $0x4,%edx
80104a7c:	8d 14 92             	lea    (%edx,%edx,4),%edx
80104a7f:	8d 04 50             	lea    (%eax,%edx,2),%eax
80104a82:	89 45 c8             	mov    %eax,-0x38(%ebp)
    CONV(year  );
80104a85:	8b 45 cc             	mov    -0x34(%ebp),%eax
80104a88:	89 c2                	mov    %eax,%edx
80104a8a:	83 e0 0f             	and    $0xf,%eax
80104a8d:	c1 ea 04             	shr    $0x4,%edx
80104a90:	8d 14 92             	lea    (%edx,%edx,4),%edx
80104a93:	8d 04 50             	lea    (%eax,%edx,2),%eax
80104a96:	89 45 cc             	mov    %eax,-0x34(%ebp)
#undef     CONV
  }

  *r = t1;
80104a99:	8b 45 b8             	mov    -0x48(%ebp),%eax
80104a9c:	89 03                	mov    %eax,(%ebx)
80104a9e:	8b 45 bc             	mov    -0x44(%ebp),%eax
80104aa1:	89 43 04             	mov    %eax,0x4(%ebx)
80104aa4:	8b 45 c0             	mov    -0x40(%ebp),%eax
80104aa7:	89 43 08             	mov    %eax,0x8(%ebx)
80104aaa:	8b 45 c4             	mov    -0x3c(%ebp),%eax
80104aad:	89 43 0c             	mov    %eax,0xc(%ebx)
80104ab0:	8b 45 c8             	mov    -0x38(%ebp),%eax
80104ab3:	89 43 10             	mov    %eax,0x10(%ebx)
80104ab6:	8b 45 cc             	mov    -0x34(%ebp),%eax
80104ab9:	89 43 14             	mov    %eax,0x14(%ebx)
  r->year += 2000;
80104abc:	81 43 14 d0 07 00 00 	addl   $0x7d0,0x14(%ebx)
}
80104ac3:	8d 65 f4             	lea    -0xc(%ebp),%esp
80104ac6:	5b                   	pop    %ebx
80104ac7:	5e                   	pop    %esi
80104ac8:	5f                   	pop    %edi
80104ac9:	5d                   	pop    %ebp
80104aca:	c3                   	ret
80104acb:	66 90                	xchg   %ax,%ax
80104acd:	66 90                	xchg   %ax,%ax
80104acf:	66 90                	xchg   %ax,%ax
80104ad1:	66 90                	xchg   %ax,%ax
80104ad3:	66 90                	xchg   %ax,%ax
80104ad5:	66 90                	xchg   %ax,%ax
80104ad7:	66 90                	xchg   %ax,%ax
80104ad9:	66 90                	xchg   %ax,%ax
80104adb:	66 90                	xchg   %ax,%ax
80104add:	66 90                	xchg   %ax,%ax
80104adf:	90                   	nop

80104ae0 <install_trans>:
static void
install_trans(void)
{
  int tail;

  for (tail = 0; tail < log.lh.n; tail++) {
80104ae0:	8b 0d c8 47 11 80    	mov    0x801147c8,%ecx
80104ae6:	85 c9                	test   %ecx,%ecx
80104ae8:	0f 8e 8a 00 00 00    	jle    80104b78 <install_trans+0x98>
{
80104aee:	55                   	push   %ebp
80104aef:	89 e5                	mov    %esp,%ebp
80104af1:	57                   	push   %edi
  for (tail = 0; tail < log.lh.n; tail++) {
80104af2:	31 ff                	xor    %edi,%edi
{
80104af4:	56                   	push   %esi
80104af5:	53                   	push   %ebx
80104af6:	83 ec 0c             	sub    $0xc,%esp
80104af9:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
80104b00:	a1 b4 47 11 80       	mov    0x801147b4,%eax
80104b05:	83 ec 08             	sub    $0x8,%esp
80104b08:	8d 44 38 01          	lea    0x1(%eax,%edi,1),%eax
80104b0c:	50                   	push   %eax
80104b0d:	ff 35 c4 47 11 80    	push   0x801147c4
80104b13:	e8 68 c6 ff ff       	call   80101180 <bread>
80104b18:	89 c6                	mov    %eax,%esi
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]); // read dst
80104b1a:	58                   	pop    %eax
80104b1b:	5a                   	pop    %edx
80104b1c:	ff 34 bd cc 47 11 80 	push   -0x7feeb834(,%edi,4)
80104b23:	ff 35 c4 47 11 80    	push   0x801147c4
  for (tail = 0; tail < log.lh.n; tail++) {
80104b29:	83 c7 01             	add    $0x1,%edi
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]); // read dst
80104b2c:	e8 4f c6 ff ff       	call   80101180 <bread>
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
80104b31:	83 c4 0c             	add    $0xc,%esp
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]); // read dst
80104b34:	89 c3                	mov    %eax,%ebx
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
80104b36:	8d 46 5c             	lea    0x5c(%esi),%eax
80104b39:	68 00 02 00 00       	push   $0x200
80104b3e:	50                   	push   %eax
80104b3f:	8d 43 5c             	lea    0x5c(%ebx),%eax
80104b42:	50                   	push   %eax
80104b43:	e8 28 1c 00 00       	call   80106770 <memmove>
    bwrite(dbuf);  // write dst to disk
80104b48:	89 1c 24             	mov    %ebx,(%esp)
80104b4b:	e8 50 c6 ff ff       	call   801011a0 <bwrite>
    brelse(lbuf);
80104b50:	89 34 24             	mov    %esi,(%esp)
80104b53:	e8 88 c6 ff ff       	call   801011e0 <brelse>
    brelse(dbuf);
80104b58:	89 1c 24             	mov    %ebx,(%esp)
80104b5b:	e8 80 c6 ff ff       	call   801011e0 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
80104b60:	83 c4 10             	add    $0x10,%esp
80104b63:	39 3d c8 47 11 80    	cmp    %edi,0x801147c8
80104b69:	7f 95                	jg     80104b00 <install_trans+0x20>
  }
}
80104b6b:	8d 65 f4             	lea    -0xc(%ebp),%esp
80104b6e:	5b                   	pop    %ebx
80104b6f:	5e                   	pop    %esi
80104b70:	5f                   	pop    %edi
80104b71:	5d                   	pop    %ebp
80104b72:	c3                   	ret
80104b73:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
80104b78:	c3                   	ret
80104b79:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi

80104b80 <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
80104b80:	55                   	push   %ebp
80104b81:	89 e5                	mov    %esp,%ebp
80104b83:	53                   	push   %ebx
80104b84:	83 ec 0c             	sub    $0xc,%esp
  struct buf *buf = bread(log.dev, log.start);
80104b87:	ff 35 b4 47 11 80    	push   0x801147b4
80104b8d:	ff 35 c4 47 11 80    	push   0x801147c4
80104b93:	e8 e8 c5 ff ff       	call   80101180 <bread>
  struct logheader *hb = (struct logheader *) (buf->data);
  int i;
  hb->n = log.lh.n;
  for (i = 0; i < log.lh.n; i++) {
80104b98:	83 c4 10             	add    $0x10,%esp
  struct buf *buf = bread(log.dev, log.start);
80104b9b:	89 c3                	mov    %eax,%ebx
  hb->n = log.lh.n;
80104b9d:	a1 c8 47 11 80       	mov    0x801147c8,%eax
80104ba2:	89 43 5c             	mov    %eax,0x5c(%ebx)
  for (i = 0; i < log.lh.n; i++) {
80104ba5:	85 c0                	test   %eax,%eax
80104ba7:	7e 29                	jle    80104bd2 <write_head+0x52>
80104ba9:	31 d2                	xor    %edx,%edx
80104bab:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
80104bb0:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80104bb7:	00 
80104bb8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80104bbf:	00 
    hb->block[i] = log.lh.block[i];
80104bc0:	8b 0c 95 cc 47 11 80 	mov    -0x7feeb834(,%edx,4),%ecx
80104bc7:	89 4c 93 60          	mov    %ecx,0x60(%ebx,%edx,4)
  for (i = 0; i < log.lh.n; i++) {
80104bcb:	83 c2 01             	add    $0x1,%edx
80104bce:	39 d0                	cmp    %edx,%eax
80104bd0:	75 ee                	jne    80104bc0 <write_head+0x40>
  }
  bwrite(buf);
80104bd2:	83 ec 0c             	sub    $0xc,%esp
80104bd5:	53                   	push   %ebx
80104bd6:	e8 c5 c5 ff ff       	call   801011a0 <bwrite>
  brelse(buf);
80104bdb:	89 1c 24             	mov    %ebx,(%esp)
80104bde:	e8 fd c5 ff ff       	call   801011e0 <brelse>
}
80104be3:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80104be6:	83 c4 10             	add    $0x10,%esp
80104be9:	c9                   	leave
80104bea:	c3                   	ret
80104beb:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi

80104bf0 <initlog>:
{
80104bf0:	55                   	push   %ebp
80104bf1:	89 e5                	mov    %esp,%ebp
80104bf3:	53                   	push   %ebx
80104bf4:	83 ec 2c             	sub    $0x2c,%esp
80104bf7:	8b 5d 08             	mov    0x8(%ebp),%ebx
  initlock(&log.lock, "log");
80104bfa:	68 f4 99 10 80       	push   $0x801099f4
80104bff:	68 80 47 11 80       	push   $0x80114780
80104c04:	e8 97 17 00 00       	call   801063a0 <initlock>
  readsb(dev, &sb);
80104c09:	58                   	pop    %eax
80104c0a:	8d 45 dc             	lea    -0x24(%ebp),%eax
80104c0d:	5a                   	pop    %edx
80104c0e:	50                   	push   %eax
80104c0f:	53                   	push   %ebx
80104c10:	e8 ab e7 ff ff       	call   801033c0 <readsb>
  log.start = sb.logstart;
80104c15:	8b 45 ec             	mov    -0x14(%ebp),%eax
  struct buf *buf = bread(log.dev, log.start);
80104c18:	59                   	pop    %ecx
  log.dev = dev;
80104c19:	89 1d c4 47 11 80    	mov    %ebx,0x801147c4
  log.size = sb.nlog;
80104c1f:	8b 55 e8             	mov    -0x18(%ebp),%edx
  log.start = sb.logstart;
80104c22:	a3 b4 47 11 80       	mov    %eax,0x801147b4
  log.size = sb.nlog;
80104c27:	89 15 b8 47 11 80    	mov    %edx,0x801147b8
  struct buf *buf = bread(log.dev, log.start);
80104c2d:	5a                   	pop    %edx
80104c2e:	50                   	push   %eax
80104c2f:	53                   	push   %ebx
80104c30:	e8 4b c5 ff ff       	call   80101180 <bread>
  for (i = 0; i < log.lh.n; i++) {
80104c35:	83 c4 10             	add    $0x10,%esp
  log.lh.n = lh->n;
80104c38:	8b 58 5c             	mov    0x5c(%eax),%ebx
80104c3b:	89 1d c8 47 11 80    	mov    %ebx,0x801147c8
  for (i = 0; i < log.lh.n; i++) {
80104c41:	85 db                	test   %ebx,%ebx
80104c43:	7e 2d                	jle    80104c72 <initlog+0x82>
80104c45:	31 d2                	xor    %edx,%edx
80104c47:	eb 17                	jmp    80104c60 <initlog+0x70>
80104c49:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
80104c50:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80104c57:	00 
80104c58:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80104c5f:	00 
    log.lh.block[i] = lh->block[i];
80104c60:	8b 4c 90 60          	mov    0x60(%eax,%edx,4),%ecx
80104c64:	89 0c 95 cc 47 11 80 	mov    %ecx,-0x7feeb834(,%edx,4)
  for (i = 0; i < log.lh.n; i++) {
80104c6b:	83 c2 01             	add    $0x1,%edx
80104c6e:	39 d3                	cmp    %edx,%ebx
80104c70:	75 ee                	jne    80104c60 <initlog+0x70>
  brelse(buf);
80104c72:	83 ec 0c             	sub    $0xc,%esp
80104c75:	50                   	push   %eax
80104c76:	e8 65 c5 ff ff       	call   801011e0 <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(); // if committed, copy from log to disk
80104c7b:	e8 60 fe ff ff       	call   80104ae0 <install_trans>
  log.lh.n = 0;
80104c80:	c7 05 c8 47 11 80 00 	movl   $0x0,0x801147c8
80104c87:	00 00 00 
  write_head(); // clear the log
80104c8a:	e8 f1 fe ff ff       	call   80104b80 <write_head>
}
80104c8f:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80104c92:	83 c4 10             	add    $0x10,%esp
80104c95:	c9                   	leave
80104c96:	c3                   	ret
80104c97:	90                   	nop
80104c98:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80104c9f:	00 

80104ca0 <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
80104ca0:	55                   	push   %ebp
80104ca1:	89 e5                	mov    %esp,%ebp
80104ca3:	83 ec 14             	sub    $0x14,%esp
  acquire(&log.lock);
80104ca6:	68 80 47 11 80       	push   $0x80114780
80104cab:	e8 10 19 00 00       	call   801065c0 <acquire>
80104cb0:	83 c4 10             	add    $0x10,%esp
80104cb3:	eb 18                	jmp    80104ccd <begin_op+0x2d>
80104cb5:	8d 76 00             	lea    0x0(%esi),%esi
  while(1){
    if(log.committing){
      sleep(&log, &log.lock);
80104cb8:	83 ec 08             	sub    $0x8,%esp
80104cbb:	68 80 47 11 80       	push   $0x80114780
80104cc0:	68 80 47 11 80       	push   $0x80114780
80104cc5:	e8 36 13 00 00       	call   80106000 <sleep>
80104cca:	83 c4 10             	add    $0x10,%esp
    if(log.committing){
80104ccd:	a1 c0 47 11 80       	mov    0x801147c0,%eax
80104cd2:	85 c0                	test   %eax,%eax
80104cd4:	75 e2                	jne    80104cb8 <begin_op+0x18>
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGSIZE){
80104cd6:	a1 bc 47 11 80       	mov    0x801147bc,%eax
80104cdb:	8b 15 c8 47 11 80    	mov    0x801147c8,%edx
80104ce1:	83 c0 01             	add    $0x1,%eax
80104ce4:	8d 0c 80             	lea    (%eax,%eax,4),%ecx
80104ce7:	8d 14 4a             	lea    (%edx,%ecx,2),%edx
80104cea:	83 fa 1e             	cmp    $0x1e,%edx
80104ced:	7f c9                	jg     80104cb8 <begin_op+0x18>
      // this op might exhaust log space; wait for commit.
      sleep(&log, &log.lock);
    } else {
      log.outstanding += 1;
      release(&log.lock);
80104cef:	83 ec 0c             	sub    $0xc,%esp
      log.outstanding += 1;
80104cf2:	a3 bc 47 11 80       	mov    %eax,0x801147bc
      release(&log.lock);
80104cf7:	68 80 47 11 80       	push   $0x80114780
80104cfc:	e8 5f 18 00 00       	call   80106560 <release>
      break;
    }
  }
}
80104d01:	83 c4 10             	add    $0x10,%esp
80104d04:	c9                   	leave
80104d05:	c3                   	ret
80104d06:	66 90                	xchg   %ax,%ax
80104d08:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80104d0f:	00 

80104d10 <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
80104d10:	55                   	push   %ebp
80104d11:	89 e5                	mov    %esp,%ebp
80104d13:	57                   	push   %edi
80104d14:	56                   	push   %esi
80104d15:	53                   	push   %ebx
80104d16:	83 ec 18             	sub    $0x18,%esp
  int do_commit = 0;

  acquire(&log.lock);
80104d19:	68 80 47 11 80       	push   $0x80114780
80104d1e:	e8 9d 18 00 00       	call   801065c0 <acquire>
  log.outstanding -= 1;
80104d23:	a1 bc 47 11 80       	mov    0x801147bc,%eax
  if(log.committing)
80104d28:	8b 35 c0 47 11 80    	mov    0x801147c0,%esi
80104d2e:	83 c4 10             	add    $0x10,%esp
  log.outstanding -= 1;
80104d31:	8d 58 ff             	lea    -0x1(%eax),%ebx
80104d34:	89 1d bc 47 11 80    	mov    %ebx,0x801147bc
  if(log.committing)
80104d3a:	85 f6                	test   %esi,%esi
80104d3c:	0f 85 22 01 00 00    	jne    80104e64 <end_op+0x154>
    panic("log.committing");
  if(log.outstanding == 0){
80104d42:	85 db                	test   %ebx,%ebx
80104d44:	0f 85 f6 00 00 00    	jne    80104e40 <end_op+0x130>
    do_commit = 1;
    log.committing = 1;
80104d4a:	c7 05 c0 47 11 80 01 	movl   $0x1,0x801147c0
80104d51:	00 00 00 
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
80104d54:	83 ec 0c             	sub    $0xc,%esp
80104d57:	68 80 47 11 80       	push   $0x80114780
80104d5c:	e8 ff 17 00 00       	call   80106560 <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
80104d61:	8b 0d c8 47 11 80    	mov    0x801147c8,%ecx
80104d67:	83 c4 10             	add    $0x10,%esp
80104d6a:	85 c9                	test   %ecx,%ecx
80104d6c:	7f 42                	jg     80104db0 <end_op+0xa0>
    acquire(&log.lock);
80104d6e:	83 ec 0c             	sub    $0xc,%esp
80104d71:	68 80 47 11 80       	push   $0x80114780
80104d76:	e8 45 18 00 00       	call   801065c0 <acquire>
    log.committing = 0;
80104d7b:	c7 05 c0 47 11 80 00 	movl   $0x0,0x801147c0
80104d82:	00 00 00 
    wakeup(&log);
80104d85:	c7 04 24 80 47 11 80 	movl   $0x80114780,(%esp)
80104d8c:	e8 2f 13 00 00       	call   801060c0 <wakeup>
    release(&log.lock);
80104d91:	c7 04 24 80 47 11 80 	movl   $0x80114780,(%esp)
80104d98:	e8 c3 17 00 00       	call   80106560 <release>
80104d9d:	83 c4 10             	add    $0x10,%esp
}
80104da0:	8d 65 f4             	lea    -0xc(%ebp),%esp
80104da3:	5b                   	pop    %ebx
80104da4:	5e                   	pop    %esi
80104da5:	5f                   	pop    %edi
80104da6:	5d                   	pop    %ebp
80104da7:	c3                   	ret
80104da8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80104daf:	00 
    struct buf *to = bread(log.dev, log.start+tail+1); // log block
80104db0:	a1 b4 47 11 80       	mov    0x801147b4,%eax
80104db5:	83 ec 08             	sub    $0x8,%esp
80104db8:	8d 44 18 01          	lea    0x1(%eax,%ebx,1),%eax
80104dbc:	50                   	push   %eax
80104dbd:	ff 35 c4 47 11 80    	push   0x801147c4
80104dc3:	e8 b8 c3 ff ff       	call   80101180 <bread>
80104dc8:	89 c6                	mov    %eax,%esi
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
80104dca:	58                   	pop    %eax
80104dcb:	5a                   	pop    %edx
80104dcc:	ff 34 9d cc 47 11 80 	push   -0x7feeb834(,%ebx,4)
80104dd3:	ff 35 c4 47 11 80    	push   0x801147c4
  for (tail = 0; tail < log.lh.n; tail++) {
80104dd9:	83 c3 01             	add    $0x1,%ebx
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
80104ddc:	e8 9f c3 ff ff       	call   80101180 <bread>
    memmove(to->data, from->data, BSIZE);
80104de1:	83 c4 0c             	add    $0xc,%esp
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
80104de4:	89 c7                	mov    %eax,%edi
    memmove(to->data, from->data, BSIZE);
80104de6:	8d 40 5c             	lea    0x5c(%eax),%eax
80104de9:	68 00 02 00 00       	push   $0x200
80104dee:	50                   	push   %eax
80104def:	8d 46 5c             	lea    0x5c(%esi),%eax
80104df2:	50                   	push   %eax
80104df3:	e8 78 19 00 00       	call   80106770 <memmove>
    bwrite(to);  // write the log
80104df8:	89 34 24             	mov    %esi,(%esp)
80104dfb:	e8 a0 c3 ff ff       	call   801011a0 <bwrite>
    brelse(from);
80104e00:	89 3c 24             	mov    %edi,(%esp)
80104e03:	e8 d8 c3 ff ff       	call   801011e0 <brelse>
    brelse(to);
80104e08:	89 34 24             	mov    %esi,(%esp)
80104e0b:	e8 d0 c3 ff ff       	call   801011e0 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
80104e10:	83 c4 10             	add    $0x10,%esp
80104e13:	3b 1d c8 47 11 80    	cmp    0x801147c8,%ebx
80104e19:	7c 95                	jl     80104db0 <end_op+0xa0>
    write_log();     // Write modified blocks from cache to log
    write_head();    // Write header to disk -- the real commit
80104e1b:	e8 60 fd ff ff       	call   80104b80 <write_head>
    install_trans(); // Now install writes to home locations
80104e20:	e8 bb fc ff ff       	call   80104ae0 <install_trans>
    log.lh.n = 0;
80104e25:	c7 05 c8 47 11 80 00 	movl   $0x0,0x801147c8
80104e2c:	00 00 00 
    write_head();    // Erase the transaction from the log
80104e2f:	e8 4c fd ff ff       	call   80104b80 <write_head>
80104e34:	e9 35 ff ff ff       	jmp    80104d6e <end_op+0x5e>
80104e39:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
    wakeup(&log);
80104e40:	83 ec 0c             	sub    $0xc,%esp
80104e43:	68 80 47 11 80       	push   $0x80114780
80104e48:	e8 73 12 00 00       	call   801060c0 <wakeup>
  release(&log.lock);
80104e4d:	c7 04 24 80 47 11 80 	movl   $0x80114780,(%esp)
80104e54:	e8 07 17 00 00       	call   80106560 <release>
80104e59:	83 c4 10             	add    $0x10,%esp
}
80104e5c:	8d 65 f4             	lea    -0xc(%ebp),%esp
80104e5f:	5b                   	pop    %ebx
80104e60:	5e                   	pop    %esi
80104e61:	5f                   	pop    %edi
80104e62:	5d                   	pop    %ebp
80104e63:	c3                   	ret
    panic("log.committing");
80104e64:	83 ec 0c             	sub    $0xc,%esp
80104e67:	68 f8 99 10 80       	push   $0x801099f8
80104e6c:	e8 ef d2 ff ff       	call   80102160 <panic>
80104e71:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
80104e78:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80104e7f:	00 

80104e80 <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
80104e80:	55                   	push   %ebp
80104e81:	89 e5                	mov    %esp,%ebp
80104e83:	53                   	push   %ebx
80104e84:	83 ec 04             	sub    $0x4,%esp
  int i;

  if (log.lh.n >= LOGSIZE || log.lh.n >= log.size - 1)
80104e87:	8b 15 c8 47 11 80    	mov    0x801147c8,%edx
{
80104e8d:	8b 5d 08             	mov    0x8(%ebp),%ebx
  if (log.lh.n >= LOGSIZE || log.lh.n >= log.size - 1)
80104e90:	83 fa 1d             	cmp    $0x1d,%edx
80104e93:	7f 7d                	jg     80104f12 <log_write+0x92>
80104e95:	a1 b8 47 11 80       	mov    0x801147b8,%eax
80104e9a:	83 e8 01             	sub    $0x1,%eax
80104e9d:	39 c2                	cmp    %eax,%edx
80104e9f:	7d 71                	jge    80104f12 <log_write+0x92>
    panic("too big a transaction");
  if (log.outstanding < 1)
80104ea1:	a1 bc 47 11 80       	mov    0x801147bc,%eax
80104ea6:	85 c0                	test   %eax,%eax
80104ea8:	7e 75                	jle    80104f1f <log_write+0x9f>
    panic("log_write outside of trans");

  acquire(&log.lock);
80104eaa:	83 ec 0c             	sub    $0xc,%esp
80104ead:	68 80 47 11 80       	push   $0x80114780
80104eb2:	e8 09 17 00 00       	call   801065c0 <acquire>
  for (i = 0; i < log.lh.n; i++) {
    if (log.lh.block[i] == b->blockno)   // log absorbtion
      break;
  }
  log.lh.block[i] = b->blockno;
80104eb7:	8b 4b 08             	mov    0x8(%ebx),%ecx
  for (i = 0; i < log.lh.n; i++) {
80104eba:	83 c4 10             	add    $0x10,%esp
80104ebd:	31 c0                	xor    %eax,%eax
80104ebf:	8b 15 c8 47 11 80    	mov    0x801147c8,%edx
80104ec5:	85 d2                	test   %edx,%edx
80104ec7:	7f 0e                	jg     80104ed7 <log_write+0x57>
80104ec9:	eb 15                	jmp    80104ee0 <log_write+0x60>
80104ecb:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
80104ed0:	83 c0 01             	add    $0x1,%eax
80104ed3:	39 d0                	cmp    %edx,%eax
80104ed5:	74 29                	je     80104f00 <log_write+0x80>
    if (log.lh.block[i] == b->blockno)   // log absorbtion
80104ed7:	39 0c 85 cc 47 11 80 	cmp    %ecx,-0x7feeb834(,%eax,4)
80104ede:	75 f0                	jne    80104ed0 <log_write+0x50>
  log.lh.block[i] = b->blockno;
80104ee0:	89 0c 85 cc 47 11 80 	mov    %ecx,-0x7feeb834(,%eax,4)
  if (i == log.lh.n)
80104ee7:	39 c2                	cmp    %eax,%edx
80104ee9:	74 1c                	je     80104f07 <log_write+0x87>
    log.lh.n++;
  b->flags |= B_DIRTY; // prevent eviction
80104eeb:	83 0b 04             	orl    $0x4,(%ebx)
  release(&log.lock);
}
80104eee:	8b 5d fc             	mov    -0x4(%ebp),%ebx
  release(&log.lock);
80104ef1:	c7 45 08 80 47 11 80 	movl   $0x80114780,0x8(%ebp)
}
80104ef8:	c9                   	leave
  release(&log.lock);
80104ef9:	e9 62 16 00 00       	jmp    80106560 <release>
80104efe:	66 90                	xchg   %ax,%ax
  log.lh.block[i] = b->blockno;
80104f00:	89 0c 95 cc 47 11 80 	mov    %ecx,-0x7feeb834(,%edx,4)
    log.lh.n++;
80104f07:	83 c2 01             	add    $0x1,%edx
80104f0a:	89 15 c8 47 11 80    	mov    %edx,0x801147c8
80104f10:	eb d9                	jmp    80104eeb <log_write+0x6b>
    panic("too big a transaction");
80104f12:	83 ec 0c             	sub    $0xc,%esp
80104f15:	68 07 9a 10 80       	push   $0x80109a07
80104f1a:	e8 41 d2 ff ff       	call   80102160 <panic>
    panic("log_write outside of trans");
80104f1f:	83 ec 0c             	sub    $0xc,%esp
80104f22:	68 1d 9a 10 80       	push   $0x80109a1d
80104f27:	e8 34 d2 ff ff       	call   80102160 <panic>
80104f2c:	66 90                	xchg   %ax,%ax
80104f2e:	66 90                	xchg   %ax,%ax

80104f30 <mpmain>:
}

// Common CPU setup code.
static void
mpmain(void)
{
80104f30:	55                   	push   %ebp
80104f31:	89 e5                	mov    %esp,%ebp
80104f33:	53                   	push   %ebx
80104f34:	83 ec 04             	sub    $0x4,%esp
  cprintf("cpu%d: starting %d\n", cpuid(), cpuid());
80104f37:	e8 c4 09 00 00       	call   80105900 <cpuid>
80104f3c:	89 c3                	mov    %eax,%ebx
80104f3e:	e8 bd 09 00 00       	call   80105900 <cpuid>
80104f43:	83 ec 04             	sub    $0x4,%esp
80104f46:	53                   	push   %ebx
80104f47:	50                   	push   %eax
80104f48:	68 38 9a 10 80       	push   $0x80109a38
80104f4d:	e8 3e d5 ff ff       	call   80102490 <cprintf>
  idtinit();       // load idt register
80104f52:	e8 99 2a 00 00       	call   801079f0 <idtinit>
  xchg(&(mycpu()->started), 1); // tell startothers() we're up
80104f57:	e8 24 09 00 00       	call   80105880 <mycpu>
80104f5c:	89 c2                	mov    %eax,%edx
xchg(volatile uint *addr, uint newval)
{
  uint result;

  // The + in "+m" denotes a read-modify-write operand.
  asm volatile("lock; xchgl %0, %1" :
80104f5e:	b8 01 00 00 00       	mov    $0x1,%eax
80104f63:	f0 87 82 a0 00 00 00 	lock xchg %eax,0xa0(%edx)
  scheduler();     // start running processes
80104f6a:	e8 61 0c 00 00       	call   80105bd0 <scheduler>
80104f6f:	90                   	nop

80104f70 <mpenter>:
{
80104f70:	55                   	push   %ebp
80104f71:	89 e5                	mov    %esp,%ebp
80104f73:	83 ec 08             	sub    $0x8,%esp
  switchkvm();
80104f76:	e8 85 3b 00 00       	call   80108b00 <switchkvm>
  seginit();
80104f7b:	e8 f0 3a 00 00       	call   80108a70 <seginit>
  lapicinit();
80104f80:	e8 3b f7 ff ff       	call   801046c0 <lapicinit>
  mpmain();
80104f85:	e8 a6 ff ff ff       	call   80104f30 <mpmain>
80104f8a:	66 90                	xchg   %ax,%ax
80104f8c:	66 90                	xchg   %ax,%ax
80104f8e:	66 90                	xchg   %ax,%ax

80104f90 <main>:
{
80104f90:	8d 4c 24 04          	lea    0x4(%esp),%ecx
80104f94:	83 e4 f0             	and    $0xfffffff0,%esp
80104f97:	ff 71 fc             	push   -0x4(%ecx)
80104f9a:	55                   	push   %ebp
80104f9b:	89 e5                	mov    %esp,%ebp
80104f9d:	53                   	push   %ebx
80104f9e:	51                   	push   %ecx
  kinit1(end, P2V(4*1024*1024)); // phys page allocator
80104f9f:	83 ec 08             	sub    $0x8,%esp
80104fa2:	68 00 00 40 80       	push   $0x80400000
80104fa7:	68 b0 85 11 80       	push   $0x801185b0
80104fac:	e8 2f f5 ff ff       	call   801044e0 <kinit1>
  kvmalloc();      // kernel page table
80104fb1:	e8 0a 40 00 00       	call   80108fc0 <kvmalloc>
  mpinit();        // detect other processors
80104fb6:	e8 85 01 00 00       	call   80105140 <mpinit>
  lapicinit();     // interrupt controller
80104fbb:	e8 00 f7 ff ff       	call   801046c0 <lapicinit>
  seginit();       // segment descriptors
80104fc0:	e8 ab 3a 00 00       	call   80108a70 <seginit>
  picinit();       // disable pic
80104fc5:	e8 76 03 00 00       	call   80105340 <picinit>
  ioapicinit();    // another interrupt controller
80104fca:	e8 b1 f2 ff ff       	call   80104280 <ioapicinit>
  consoleinit();   // console hardware
80104fcf:	e8 ac d8 ff ff       	call   80102880 <consoleinit>
  uartinit();      // serial port
80104fd4:	e8 17 2d 00 00       	call   80107cf0 <uartinit>
  pinit();         // process table
80104fd9:	e8 82 08 00 00       	call   80105860 <pinit>
  tvinit();        // trap vectors
80104fde:	e8 5d 29 00 00       	call   80107940 <tvinit>
  binit();         // buffer cache
80104fe3:	e8 f8 c0 ff ff       	call   801010e0 <binit>
  fileinit();      // file table
80104fe8:	e8 73 dc ff ff       	call   80102c60 <fileinit>
  ideinit();       // disk 
80104fed:	e8 6e f0 ff ff       	call   80104060 <ideinit>

  // Write entry code to unused memory at 0x7000.
  // The linker has placed the image of entryother.S in
  // _binary_entryother_start.
  code = P2V(0x7000);
  memmove(code, _binary_entryother_start, (uint)_binary_entryother_size);
80104ff2:	83 c4 0c             	add    $0xc,%esp
80104ff5:	68 8a 00 00 00       	push   $0x8a
80104ffa:	68 8c d4 10 80       	push   $0x8010d48c
80104fff:	68 00 70 00 80       	push   $0x80007000
80105004:	e8 67 17 00 00       	call   80106770 <memmove>

  for(c = cpus; c < cpus+ncpu; c++){
80105009:	83 c4 10             	add    $0x10,%esp
8010500c:	69 05 64 48 11 80 b0 	imul   $0xb0,0x80114864,%eax
80105013:	00 00 00 
80105016:	05 80 48 11 80       	add    $0x80114880,%eax
8010501b:	3d 80 48 11 80       	cmp    $0x80114880,%eax
80105020:	76 7e                	jbe    801050a0 <main+0x110>
80105022:	bb 80 48 11 80       	mov    $0x80114880,%ebx
80105027:	eb 20                	jmp    80105049 <main+0xb9>
80105029:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
80105030:	69 05 64 48 11 80 b0 	imul   $0xb0,0x80114864,%eax
80105037:	00 00 00 
8010503a:	81 c3 b0 00 00 00    	add    $0xb0,%ebx
80105040:	05 80 48 11 80       	add    $0x80114880,%eax
80105045:	39 c3                	cmp    %eax,%ebx
80105047:	73 57                	jae    801050a0 <main+0x110>
    if(c == mycpu())  // We've started already.
80105049:	e8 32 08 00 00       	call   80105880 <mycpu>
8010504e:	39 d8                	cmp    %ebx,%eax
80105050:	74 de                	je     80105030 <main+0xa0>
      continue;

    // Tell entryother.S what stack to use, where to enter, and what
    // pgdir to use. We cannot use kpgdir yet, because the AP processor
    // is running in low  memory, so we use entrypgdir for the APs too.
    stack = kalloc();
80105052:	e8 f9 f4 ff ff       	call   80104550 <kalloc>
    *(void**)(code-4) = stack + KSTACKSIZE;
    *(void(**)(void))(code-8) = mpenter;
    *(int**)(code-12) = (void *) V2P(entrypgdir);

    lapicstartap(c->apicid, V2P(code));
80105057:	83 ec 08             	sub    $0x8,%esp
    *(void(**)(void))(code-8) = mpenter;
8010505a:	c7 05 f8 6f 00 80 70 	movl   $0x80104f70,0x80006ff8
80105061:	4f 10 80 
    *(int**)(code-12) = (void *) V2P(entrypgdir);
80105064:	c7 05 f4 6f 00 80 00 	movl   $0x10c000,0x80006ff4
8010506b:	c0 10 00 
    *(void**)(code-4) = stack + KSTACKSIZE;
8010506e:	05 00 10 00 00       	add    $0x1000,%eax
80105073:	a3 fc 6f 00 80       	mov    %eax,0x80006ffc
    lapicstartap(c->apicid, V2P(code));
80105078:	0f b6 03             	movzbl (%ebx),%eax
8010507b:	68 00 70 00 00       	push   $0x7000
80105080:	50                   	push   %eax
80105081:	e8 8a f7 ff ff       	call   80104810 <lapicstartap>

    // wait for cpu to finish mpmain()
    while(c->started == 0)
80105086:	83 c4 10             	add    $0x10,%esp
80105089:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
80105090:	8b 83 a0 00 00 00    	mov    0xa0(%ebx),%eax
80105096:	85 c0                	test   %eax,%eax
80105098:	74 f6                	je     80105090 <main+0x100>
8010509a:	eb 94                	jmp    80105030 <main+0xa0>
8010509c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  kinit2(P2V(4*1024*1024), P2V(PHYSTOP)); // must come after startothers()
801050a0:	83 ec 08             	sub    $0x8,%esp
801050a3:	68 00 00 00 8e       	push   $0x8e000000
801050a8:	68 00 00 40 80       	push   $0x80400000
801050ad:	e8 ce f3 ff ff       	call   80104480 <kinit2>
  userinit();      // first user process
801050b2:	e8 99 08 00 00       	call   80105950 <userinit>
  mpmain();        // finish this processor's setup
801050b7:	e8 74 fe ff ff       	call   80104f30 <mpmain>
801050bc:	66 90                	xchg   %ax,%ax
801050be:	66 90                	xchg   %ax,%ax

801050c0 <mpsearch1>:
}

// Look for an MP structure in the len bytes at addr.
static struct mp*
mpsearch1(uint a, int len)
{
801050c0:	55                   	push   %ebp
801050c1:	89 e5                	mov    %esp,%ebp
801050c3:	57                   	push   %edi
801050c4:	56                   	push   %esi
  uchar *e, *p, *addr;

  addr = P2V(a);
801050c5:	8d b0 00 00 00 80    	lea    -0x80000000(%eax),%esi
{
801050cb:	53                   	push   %ebx
  e = addr+len;
801050cc:	8d 1c 16             	lea    (%esi,%edx,1),%ebx
{
801050cf:	83 ec 0c             	sub    $0xc,%esp
  for(p = addr; p < e; p += sizeof(struct mp))
801050d2:	39 de                	cmp    %ebx,%esi
801050d4:	72 10                	jb     801050e6 <mpsearch1+0x26>
801050d6:	eb 58                	jmp    80105130 <mpsearch1+0x70>
801050d8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801050df:	00 
801050e0:	89 fe                	mov    %edi,%esi
801050e2:	39 df                	cmp    %ebx,%edi
801050e4:	73 4a                	jae    80105130 <mpsearch1+0x70>
    if(memcmp(p, "_MP_", 4) == 0 && sum(p, sizeof(struct mp)) == 0)
801050e6:	83 ec 04             	sub    $0x4,%esp
801050e9:	8d 7e 10             	lea    0x10(%esi),%edi
801050ec:	6a 04                	push   $0x4
801050ee:	68 4c 9a 10 80       	push   $0x80109a4c
801050f3:	56                   	push   %esi
801050f4:	e8 27 16 00 00       	call   80106720 <memcmp>
801050f9:	83 c4 10             	add    $0x10,%esp
801050fc:	85 c0                	test   %eax,%eax
801050fe:	75 e0                	jne    801050e0 <mpsearch1+0x20>
80105100:	89 f2                	mov    %esi,%edx
80105102:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
80105108:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010510f:	00 
    sum += addr[i];
80105110:	0f b6 0a             	movzbl (%edx),%ecx
  for(i=0; i<len; i++)
80105113:	83 c2 01             	add    $0x1,%edx
    sum += addr[i];
80105116:	01 c8                	add    %ecx,%eax
  for(i=0; i<len; i++)
80105118:	39 fa                	cmp    %edi,%edx
8010511a:	75 f4                	jne    80105110 <mpsearch1+0x50>
    if(memcmp(p, "_MP_", 4) == 0 && sum(p, sizeof(struct mp)) == 0)
8010511c:	84 c0                	test   %al,%al
8010511e:	75 c0                	jne    801050e0 <mpsearch1+0x20>
      return (struct mp*)p;
  return 0;
}
80105120:	8d 65 f4             	lea    -0xc(%ebp),%esp
80105123:	89 f0                	mov    %esi,%eax
80105125:	5b                   	pop    %ebx
80105126:	5e                   	pop    %esi
80105127:	5f                   	pop    %edi
80105128:	5d                   	pop    %ebp
80105129:	c3                   	ret
8010512a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
80105130:	8d 65 f4             	lea    -0xc(%ebp),%esp
  return 0;
80105133:	31 f6                	xor    %esi,%esi
}
80105135:	5b                   	pop    %ebx
80105136:	89 f0                	mov    %esi,%eax
80105138:	5e                   	pop    %esi
80105139:	5f                   	pop    %edi
8010513a:	5d                   	pop    %ebp
8010513b:	c3                   	ret
8010513c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi

80105140 <mpinit>:
  return conf;
}

void
mpinit(void)
{
80105140:	55                   	push   %ebp
80105141:	89 e5                	mov    %esp,%ebp
80105143:	57                   	push   %edi
80105144:	56                   	push   %esi
80105145:	53                   	push   %ebx
80105146:	83 ec 1c             	sub    $0x1c,%esp
  if((p = ((bda[0x0F]<<8)| bda[0x0E]) << 4)){
80105149:	0f b6 05 0f 04 00 80 	movzbl 0x8000040f,%eax
80105150:	0f b6 15 0e 04 00 80 	movzbl 0x8000040e,%edx
80105157:	c1 e0 08             	shl    $0x8,%eax
8010515a:	09 d0                	or     %edx,%eax
8010515c:	c1 e0 04             	shl    $0x4,%eax
8010515f:	75 1b                	jne    8010517c <mpinit+0x3c>
    p = ((bda[0x14]<<8)|bda[0x13])*1024;
80105161:	0f b6 05 14 04 00 80 	movzbl 0x80000414,%eax
80105168:	0f b6 15 13 04 00 80 	movzbl 0x80000413,%edx
8010516f:	c1 e0 08             	shl    $0x8,%eax
80105172:	09 d0                	or     %edx,%eax
80105174:	c1 e0 0a             	shl    $0xa,%eax
    if((mp = mpsearch1(p-1024, 1024)))
80105177:	2d 00 04 00 00       	sub    $0x400,%eax
8010517c:	ba 00 04 00 00       	mov    $0x400,%edx
80105181:	e8 3a ff ff ff       	call   801050c0 <mpsearch1>
80105186:	85 c0                	test   %eax,%eax
80105188:	0f 84 5a 01 00 00    	je     801052e8 <mpinit+0x1a8>
  if((mp = mpsearch()) == 0 || mp->physaddr == 0)
8010518e:	89 45 e4             	mov    %eax,-0x1c(%ebp)
80105191:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80105194:	8b 40 04             	mov    0x4(%eax),%eax
80105197:	85 c0                	test   %eax,%eax
80105199:	0f 84 d1 00 00 00    	je     80105270 <mpinit+0x130>
  conf = (struct mpconf*) P2V((uint) mp->physaddr);
8010519f:	8b 45 e4             	mov    -0x1c(%ebp),%eax
  if(memcmp(conf, "PCMP", 4) != 0)
801051a2:	83 ec 04             	sub    $0x4,%esp
  conf = (struct mpconf*) P2V((uint) mp->physaddr);
801051a5:	8b 40 04             	mov    0x4(%eax),%eax
801051a8:	05 00 00 00 80       	add    $0x80000000,%eax
801051ad:	89 45 e0             	mov    %eax,-0x20(%ebp)
  if(memcmp(conf, "PCMP", 4) != 0)
801051b0:	8b 45 e0             	mov    -0x20(%ebp),%eax
801051b3:	6a 04                	push   $0x4
801051b5:	68 69 9a 10 80       	push   $0x80109a69
801051ba:	50                   	push   %eax
801051bb:	e8 60 15 00 00       	call   80106720 <memcmp>
801051c0:	83 c4 10             	add    $0x10,%esp
801051c3:	89 c2                	mov    %eax,%edx
801051c5:	85 c0                	test   %eax,%eax
801051c7:	0f 85 a3 00 00 00    	jne    80105270 <mpinit+0x130>
  if(conf->version != 1 && conf->version != 4)
801051cd:	8b 45 e0             	mov    -0x20(%ebp),%eax
801051d0:	80 78 06 01          	cmpb   $0x1,0x6(%eax)
801051d4:	74 0d                	je     801051e3 <mpinit+0xa3>
801051d6:	8b 45 e0             	mov    -0x20(%ebp),%eax
801051d9:	80 78 06 04          	cmpb   $0x4,0x6(%eax)
801051dd:	0f 85 8d 00 00 00    	jne    80105270 <mpinit+0x130>
  if(sum((uchar*)conf, conf->length) != 0)
801051e3:	8b 45 e0             	mov    -0x20(%ebp),%eax
801051e6:	0f b7 48 04          	movzwl 0x4(%eax),%ecx
801051ea:	8b 45 e0             	mov    -0x20(%ebp),%eax
  for(i=0; i<len; i++)
801051ed:	66 85 c9             	test   %cx,%cx
801051f0:	74 1e                	je     80105210 <mpinit+0xd0>
801051f2:	8d 1c 08             	lea    (%eax,%ecx,1),%ebx
801051f5:	8d 76 00             	lea    0x0(%esi),%esi
801051f8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801051ff:	00 
    sum += addr[i];
80105200:	0f b6 08             	movzbl (%eax),%ecx
  for(i=0; i<len; i++)
80105203:	83 c0 01             	add    $0x1,%eax
    sum += addr[i];
80105206:	01 ca                	add    %ecx,%edx
  for(i=0; i<len; i++)
80105208:	39 d8                	cmp    %ebx,%eax
8010520a:	75 f4                	jne    80105200 <mpinit+0xc0>
  if(sum((uchar*)conf, conf->length) != 0)
8010520c:	84 d2                	test   %dl,%dl
8010520e:	75 60                	jne    80105270 <mpinit+0x130>
  *pmp = mp;
80105210:	8b 5d e4             	mov    -0x1c(%ebp),%ebx
  return conf;
80105213:	8b 4d e0             	mov    -0x20(%ebp),%ecx
  struct mp *mp;
  struct mpconf *conf;
  struct mpproc *proc;
  struct mpioapic *ioapic;

  if((conf = mpconfig(&mp)) == 0)
80105216:	85 c9                	test   %ecx,%ecx
80105218:	74 56                	je     80105270 <mpinit+0x130>
    panic("Expect to run on an SMP");
  ismp = 1;
  lapic = (uint*)conf->lapicaddr;
8010521a:	8b 41 24             	mov    0x24(%ecx),%eax
  for(p=(uchar*)(conf+1), e=(uchar*)conf+conf->length; p<e; ){
8010521d:	0f b7 51 04          	movzwl 0x4(%ecx),%edx
  lapic = (uint*)conf->lapicaddr;
80105221:	a3 60 47 11 80       	mov    %eax,0x80114760
  for(p=(uchar*)(conf+1), e=(uchar*)conf+conf->length; p<e; ){
80105226:	8d 41 2c             	lea    0x2c(%ecx),%eax
80105229:	01 d1                	add    %edx,%ecx
8010522b:	39 c8                	cmp    %ecx,%eax
8010522d:	72 14                	jb     80105243 <mpinit+0x103>
8010522f:	eb 60                	jmp    80105291 <mpinit+0x151>
80105231:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
    switch(*p){
80105238:	84 d2                	test   %dl,%dl
8010523a:	74 7c                	je     801052b8 <mpinit+0x178>
      p += sizeof(struct mpioapic);
      continue;
    case MPBUS:
    case MPIOINTR:
    case MPLINTR:
      p += 8;
8010523c:	83 c0 08             	add    $0x8,%eax
  for(p=(uchar*)(conf+1), e=(uchar*)conf+conf->length; p<e; ){
8010523f:	39 c8                	cmp    %ecx,%eax
80105241:	73 4e                	jae    80105291 <mpinit+0x151>
    switch(*p){
80105243:	0f b6 10             	movzbl (%eax),%edx
80105246:	80 fa 02             	cmp    $0x2,%dl
80105249:	74 35                	je     80105280 <mpinit+0x140>
8010524b:	76 eb                	jbe    80105238 <mpinit+0xf8>
8010524d:	83 ea 03             	sub    $0x3,%edx
80105250:	80 fa 01             	cmp    $0x1,%dl
80105253:	76 e7                	jbe    8010523c <mpinit+0xfc>
80105255:	eb fe                	jmp    80105255 <mpinit+0x115>
80105257:	90                   	nop
80105258:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010525f:	00 
  if((mp = mpsearch()) == 0 || mp->physaddr == 0)
80105260:	c7 45 e4 00 00 00 00 	movl   $0x0,-0x1c(%ebp)
80105267:	90                   	nop
80105268:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010526f:	00 
    panic("Expect to run on an SMP");
80105270:	83 ec 0c             	sub    $0xc,%esp
80105273:	68 51 9a 10 80       	push   $0x80109a51
80105278:	e8 e3 ce ff ff       	call   80102160 <panic>
8010527d:	8d 76 00             	lea    0x0(%esi),%esi
      ioapicid = ioapic->apicno;
80105280:	0f b6 50 01          	movzbl 0x1(%eax),%edx
      p += sizeof(struct mpioapic);
80105284:	83 c0 08             	add    $0x8,%eax
      ioapicid = ioapic->apicno;
80105287:	88 15 60 48 11 80    	mov    %dl,0x80114860
  for(p=(uchar*)(conf+1), e=(uchar*)conf+conf->length; p<e; ){
8010528d:	39 c8                	cmp    %ecx,%eax
8010528f:	72 b2                	jb     80105243 <mpinit+0x103>
    }
  }
  if(!ismp)
    panic("Didn't find a suitable machine");

  if(mp->imcrp){
80105291:	80 7b 0c 00          	cmpb   $0x0,0xc(%ebx)
80105295:	74 15                	je     801052ac <mpinit+0x16c>
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
80105297:	b8 70 00 00 00       	mov    $0x70,%eax
8010529c:	ba 22 00 00 00       	mov    $0x22,%edx
801052a1:	ee                   	out    %al,(%dx)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
801052a2:	ba 23 00 00 00       	mov    $0x23,%edx
801052a7:	ec                   	in     (%dx),%al
    // Bochs doesn't support IMCR, so this doesn't run on Bochs.
    // But it would on real hardware.
    outb(0x22, 0x70);   // Select IMCR
    outb(0x23, inb(0x23) | 1);  // Mask external interrupts.
801052a8:	83 c8 01             	or     $0x1,%eax
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
801052ab:	ee                   	out    %al,(%dx)
  }
}
801052ac:	8d 65 f4             	lea    -0xc(%ebp),%esp
801052af:	5b                   	pop    %ebx
801052b0:	5e                   	pop    %esi
801052b1:	5f                   	pop    %edi
801052b2:	5d                   	pop    %ebp
801052b3:	c3                   	ret
801052b4:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
      if(ncpu < NCPU) {
801052b8:	8b 35 64 48 11 80    	mov    0x80114864,%esi
801052be:	83 fe 07             	cmp    $0x7,%esi
801052c1:	7f 19                	jg     801052dc <mpinit+0x19c>
        cpus[ncpu].apicid = proc->apicid;  // apicid may differ from ncpu
801052c3:	69 fe b0 00 00 00    	imul   $0xb0,%esi,%edi
801052c9:	0f b6 50 01          	movzbl 0x1(%eax),%edx
        ncpu++;
801052cd:	83 c6 01             	add    $0x1,%esi
801052d0:	89 35 64 48 11 80    	mov    %esi,0x80114864
        cpus[ncpu].apicid = proc->apicid;  // apicid may differ from ncpu
801052d6:	88 97 80 48 11 80    	mov    %dl,-0x7feeb780(%edi)
      p += sizeof(struct mpproc);
801052dc:	83 c0 14             	add    $0x14,%eax
      continue;
801052df:	e9 5b ff ff ff       	jmp    8010523f <mpinit+0xff>
801052e4:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
{
801052e8:	bb 00 00 0f 80       	mov    $0x800f0000,%ebx
801052ed:	eb 0f                	jmp    801052fe <mpinit+0x1be>
801052ef:	90                   	nop
  for(p = addr; p < e; p += sizeof(struct mp))
801052f0:	89 f3                	mov    %esi,%ebx
801052f2:	81 fe 00 00 10 80    	cmp    $0x80100000,%esi
801052f8:	0f 84 62 ff ff ff    	je     80105260 <mpinit+0x120>
    if(memcmp(p, "_MP_", 4) == 0 && sum(p, sizeof(struct mp)) == 0)
801052fe:	83 ec 04             	sub    $0x4,%esp
80105301:	8d 73 10             	lea    0x10(%ebx),%esi
80105304:	6a 04                	push   $0x4
80105306:	68 4c 9a 10 80       	push   $0x80109a4c
8010530b:	53                   	push   %ebx
8010530c:	e8 0f 14 00 00       	call   80106720 <memcmp>
80105311:	83 c4 10             	add    $0x10,%esp
80105314:	85 c0                	test   %eax,%eax
80105316:	75 d8                	jne    801052f0 <mpinit+0x1b0>
80105318:	89 da                	mov    %ebx,%edx
8010531a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
    sum += addr[i];
80105320:	0f b6 0a             	movzbl (%edx),%ecx
  for(i=0; i<len; i++)
80105323:	83 c2 01             	add    $0x1,%edx
    sum += addr[i];
80105326:	01 c8                	add    %ecx,%eax
  for(i=0; i<len; i++)
80105328:	39 d6                	cmp    %edx,%esi
8010532a:	75 f4                	jne    80105320 <mpinit+0x1e0>
    if(memcmp(p, "_MP_", 4) == 0 && sum(p, sizeof(struct mp)) == 0)
8010532c:	84 c0                	test   %al,%al
8010532e:	75 c0                	jne    801052f0 <mpinit+0x1b0>
  if((mp = mpsearch()) == 0 || mp->physaddr == 0)
80105330:	89 5d e4             	mov    %ebx,-0x1c(%ebp)
80105333:	e9 59 fe ff ff       	jmp    80105191 <mpinit+0x51>
80105338:	66 90                	xchg   %ax,%ax
8010533a:	66 90                	xchg   %ax,%ax
8010533c:	66 90                	xchg   %ax,%ax
8010533e:	66 90                	xchg   %ax,%ax

80105340 <picinit>:
80105340:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105345:	ba 21 00 00 00       	mov    $0x21,%edx
8010534a:	ee                   	out    %al,(%dx)
8010534b:	ba a1 00 00 00       	mov    $0xa1,%edx
80105350:	ee                   	out    %al,(%dx)
picinit(void)
{
  // mask all interrupts
  outb(IO_PIC1+1, 0xFF);
  outb(IO_PIC2+1, 0xFF);
}
80105351:	c3                   	ret
80105352:	66 90                	xchg   %ax,%ax
80105354:	66 90                	xchg   %ax,%ax
80105356:	66 90                	xchg   %ax,%ax
80105358:	66 90                	xchg   %ax,%ax
8010535a:	66 90                	xchg   %ax,%ax
8010535c:	66 90                	xchg   %ax,%ax
8010535e:	66 90                	xchg   %ax,%ax
80105360:	66 90                	xchg   %ax,%ax
80105362:	66 90                	xchg   %ax,%ax
80105364:	66 90                	xchg   %ax,%ax
80105366:	66 90                	xchg   %ax,%ax
80105368:	66 90                	xchg   %ax,%ax
8010536a:	66 90                	xchg   %ax,%ax
8010536c:	66 90                	xchg   %ax,%ax
8010536e:	66 90                	xchg   %ax,%ax
80105370:	66 90                	xchg   %ax,%ax
80105372:	66 90                	xchg   %ax,%ax
80105374:	66 90                	xchg   %ax,%ax
80105376:	66 90                	xchg   %ax,%ax
80105378:	66 90                	xchg   %ax,%ax
8010537a:	66 90                	xchg   %ax,%ax
8010537c:	66 90                	xchg   %ax,%ax
8010537e:	66 90                	xchg   %ax,%ax

80105380 <pipealloc>:
  int writeopen;  // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
80105380:	55                   	push   %ebp
80105381:	89 e5                	mov    %esp,%ebp
80105383:	57                   	push   %edi
80105384:	56                   	push   %esi
80105385:	53                   	push   %ebx
80105386:	83 ec 0c             	sub    $0xc,%esp
80105389:	8b 75 08             	mov    0x8(%ebp),%esi
8010538c:	8b 7d 0c             	mov    0xc(%ebp),%edi
  struct pipe *p;

  p = 0;
  *f0 = *f1 = 0;
8010538f:	c7 07 00 00 00 00    	movl   $0x0,(%edi)
80105395:	c7 06 00 00 00 00    	movl   $0x0,(%esi)
  if((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
8010539b:	e8 e0 d8 ff ff       	call   80102c80 <filealloc>
801053a0:	89 06                	mov    %eax,(%esi)
801053a2:	85 c0                	test   %eax,%eax
801053a4:	0f 84 a5 00 00 00    	je     8010544f <pipealloc+0xcf>
801053aa:	e8 d1 d8 ff ff       	call   80102c80 <filealloc>
801053af:	89 07                	mov    %eax,(%edi)
801053b1:	85 c0                	test   %eax,%eax
801053b3:	0f 84 84 00 00 00    	je     8010543d <pipealloc+0xbd>
    goto bad;
  if((p = (struct pipe*)kalloc()) == 0)
801053b9:	e8 92 f1 ff ff       	call   80104550 <kalloc>
801053be:	89 c3                	mov    %eax,%ebx
801053c0:	85 c0                	test   %eax,%eax
801053c2:	0f 84 a0 00 00 00    	je     80105468 <pipealloc+0xe8>
    goto bad;
  p->readopen = 1;
801053c8:	c7 80 3c 02 00 00 01 	movl   $0x1,0x23c(%eax)
801053cf:	00 00 00 
  p->writeopen = 1;
  p->nwrite = 0;
  p->nread = 0;
  initlock(&p->lock, "pipe");
801053d2:	83 ec 08             	sub    $0x8,%esp
  p->writeopen = 1;
801053d5:	c7 80 40 02 00 00 01 	movl   $0x1,0x240(%eax)
801053dc:	00 00 00 
  p->nwrite = 0;
801053df:	c7 80 38 02 00 00 00 	movl   $0x0,0x238(%eax)
801053e6:	00 00 00 
  p->nread = 0;
801053e9:	c7 80 34 02 00 00 00 	movl   $0x0,0x234(%eax)
801053f0:	00 00 00 
  initlock(&p->lock, "pipe");
801053f3:	68 6e 9a 10 80       	push   $0x80109a6e
801053f8:	50                   	push   %eax
801053f9:	e8 a2 0f 00 00       	call   801063a0 <initlock>
  (*f0)->type = FD_PIPE;
801053fe:	8b 06                	mov    (%esi),%eax
  (*f0)->pipe = p;
  (*f1)->type = FD_PIPE;
  (*f1)->readable = 0;
  (*f1)->writable = 1;
  (*f1)->pipe = p;
  return 0;
80105400:	83 c4 10             	add    $0x10,%esp
  (*f0)->type = FD_PIPE;
80105403:	c7 00 01 00 00 00    	movl   $0x1,(%eax)
  (*f0)->readable = 1;
80105409:	8b 06                	mov    (%esi),%eax
8010540b:	c6 40 08 01          	movb   $0x1,0x8(%eax)
  (*f0)->writable = 0;
8010540f:	8b 06                	mov    (%esi),%eax
80105411:	c6 40 09 00          	movb   $0x0,0x9(%eax)
  (*f0)->pipe = p;
80105415:	8b 06                	mov    (%esi),%eax
80105417:	89 58 0c             	mov    %ebx,0xc(%eax)
  (*f1)->type = FD_PIPE;
8010541a:	8b 07                	mov    (%edi),%eax
8010541c:	c7 00 01 00 00 00    	movl   $0x1,(%eax)
  (*f1)->readable = 0;
80105422:	8b 07                	mov    (%edi),%eax
80105424:	c6 40 08 00          	movb   $0x0,0x8(%eax)
  (*f1)->writable = 1;
80105428:	8b 07                	mov    (%edi),%eax
8010542a:	c6 40 09 01          	movb   $0x1,0x9(%eax)
  (*f1)->pipe = p;
8010542e:	8b 07                	mov    (%edi),%eax
80105430:	89 58 0c             	mov    %ebx,0xc(%eax)
  return 0;
80105433:	31 c0                	xor    %eax,%eax
  if(*f0)
    fileclose(*f0);
  if(*f1)
    fileclose(*f1);
  return -1;
}
80105435:	8d 65 f4             	lea    -0xc(%ebp),%esp
80105438:	5b                   	pop    %ebx
80105439:	5e                   	pop    %esi
8010543a:	5f                   	pop    %edi
8010543b:	5d                   	pop    %ebp
8010543c:	c3                   	ret
  if(*f0)
8010543d:	8b 06                	mov    (%esi),%eax
8010543f:	85 c0                	test   %eax,%eax
80105441:	74 1e                	je     80105461 <pipealloc+0xe1>
    fileclose(*f0);
80105443:	83 ec 0c             	sub    $0xc,%esp
80105446:	50                   	push   %eax
80105447:	e8 f4 d8 ff ff       	call   80102d40 <fileclose>
8010544c:	83 c4 10             	add    $0x10,%esp
  if(*f1)
8010544f:	8b 07                	mov    (%edi),%eax
80105451:	85 c0                	test   %eax,%eax
80105453:	74 0c                	je     80105461 <pipealloc+0xe1>
    fileclose(*f1);
80105455:	83 ec 0c             	sub    $0xc,%esp
80105458:	50                   	push   %eax
80105459:	e8 e2 d8 ff ff       	call   80102d40 <fileclose>
8010545e:	83 c4 10             	add    $0x10,%esp
  return -1;
80105461:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105466:	eb cd                	jmp    80105435 <pipealloc+0xb5>
  if(*f0)
80105468:	8b 06                	mov    (%esi),%eax
8010546a:	85 c0                	test   %eax,%eax
8010546c:	75 d5                	jne    80105443 <pipealloc+0xc3>
8010546e:	eb df                	jmp    8010544f <pipealloc+0xcf>

80105470 <pipeclose>:

void
pipeclose(struct pipe *p, int writable)
{
80105470:	55                   	push   %ebp
80105471:	89 e5                	mov    %esp,%ebp
80105473:	56                   	push   %esi
80105474:	53                   	push   %ebx
80105475:	8b 5d 08             	mov    0x8(%ebp),%ebx
80105478:	8b 75 0c             	mov    0xc(%ebp),%esi
  acquire(&p->lock);
8010547b:	83 ec 0c             	sub    $0xc,%esp
8010547e:	53                   	push   %ebx
8010547f:	e8 3c 11 00 00       	call   801065c0 <acquire>
  if(writable){
80105484:	83 c4 10             	add    $0x10,%esp
80105487:	85 f6                	test   %esi,%esi
80105489:	74 45                	je     801054d0 <pipeclose+0x60>
    p->writeopen = 0;
    wakeup(&p->nread);
8010548b:	83 ec 0c             	sub    $0xc,%esp
8010548e:	8d 83 34 02 00 00    	lea    0x234(%ebx),%eax
    p->writeopen = 0;
80105494:	c7 83 40 02 00 00 00 	movl   $0x0,0x240(%ebx)
8010549b:	00 00 00 
    wakeup(&p->nread);
8010549e:	50                   	push   %eax
8010549f:	e8 1c 0c 00 00       	call   801060c0 <wakeup>
801054a4:	83 c4 10             	add    $0x10,%esp
  } else {
    p->readopen = 0;
    wakeup(&p->nwrite);
  }
  if(p->readopen == 0 && p->writeopen == 0){
801054a7:	8b 93 3c 02 00 00    	mov    0x23c(%ebx),%edx
801054ad:	85 d2                	test   %edx,%edx
801054af:	75 0a                	jne    801054bb <pipeclose+0x4b>
801054b1:	8b 83 40 02 00 00    	mov    0x240(%ebx),%eax
801054b7:	85 c0                	test   %eax,%eax
801054b9:	74 35                	je     801054f0 <pipeclose+0x80>
    release(&p->lock);
    kfree((char*)p);
  } else
    release(&p->lock);
801054bb:	89 5d 08             	mov    %ebx,0x8(%ebp)
}
801054be:	8d 65 f8             	lea    -0x8(%ebp),%esp
801054c1:	5b                   	pop    %ebx
801054c2:	5e                   	pop    %esi
801054c3:	5d                   	pop    %ebp
    release(&p->lock);
801054c4:	e9 97 10 00 00       	jmp    80106560 <release>
801054c9:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
    wakeup(&p->nwrite);
801054d0:	83 ec 0c             	sub    $0xc,%esp
801054d3:	8d 83 38 02 00 00    	lea    0x238(%ebx),%eax
    p->readopen = 0;
801054d9:	c7 83 3c 02 00 00 00 	movl   $0x0,0x23c(%ebx)
801054e0:	00 00 00 
    wakeup(&p->nwrite);
801054e3:	50                   	push   %eax
801054e4:	e8 d7 0b 00 00       	call   801060c0 <wakeup>
801054e9:	83 c4 10             	add    $0x10,%esp
801054ec:	eb b9                	jmp    801054a7 <pipeclose+0x37>
801054ee:	66 90                	xchg   %ax,%ax
    release(&p->lock);
801054f0:	83 ec 0c             	sub    $0xc,%esp
801054f3:	53                   	push   %ebx
801054f4:	e8 67 10 00 00       	call   80106560 <release>
    kfree((char*)p);
801054f9:	83 c4 10             	add    $0x10,%esp
801054fc:	89 5d 08             	mov    %ebx,0x8(%ebp)
}
801054ff:	8d 65 f8             	lea    -0x8(%ebp),%esp
80105502:	5b                   	pop    %ebx
80105503:	5e                   	pop    %esi
80105504:	5d                   	pop    %ebp
    kfree((char*)p);
80105505:	e9 76 ee ff ff       	jmp    80104380 <kfree>
8010550a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi

80105510 <pipewrite>:

//PAGEBREAK: 40
int
pipewrite(struct pipe *p, char *addr, int n)
{
80105510:	55                   	push   %ebp
80105511:	89 e5                	mov    %esp,%ebp
80105513:	57                   	push   %edi
80105514:	56                   	push   %esi
80105515:	53                   	push   %ebx
80105516:	83 ec 28             	sub    $0x28,%esp
80105519:	8b 5d 08             	mov    0x8(%ebp),%ebx
8010551c:	8b 7d 10             	mov    0x10(%ebp),%edi
  int i;

  acquire(&p->lock);
8010551f:	53                   	push   %ebx
80105520:	e8 9b 10 00 00       	call   801065c0 <acquire>
  for(i = 0; i < n; i++){
80105525:	83 c4 10             	add    $0x10,%esp
80105528:	85 ff                	test   %edi,%edi
8010552a:	0f 8e cc 00 00 00    	jle    801055fc <pipewrite+0xec>
    while(p->nwrite == p->nread + PIPESIZE){  //DOC: pipewrite-full
80105530:	8b 83 38 02 00 00    	mov    0x238(%ebx),%eax
80105536:	8b 4d 0c             	mov    0xc(%ebp),%ecx
80105539:	89 7d 10             	mov    %edi,0x10(%ebp)
8010553c:	89 45 e4             	mov    %eax,-0x1c(%ebp)
8010553f:	8d 34 39             	lea    (%ecx,%edi,1),%esi
80105542:	89 75 e0             	mov    %esi,-0x20(%ebp)
      if(p->readopen == 0 || myproc()->killed){
        release(&p->lock);
        return -1;
      }
      wakeup(&p->nread);
80105545:	8d b3 34 02 00 00    	lea    0x234(%ebx),%esi
    while(p->nwrite == p->nread + PIPESIZE){  //DOC: pipewrite-full
8010554b:	8b 83 34 02 00 00    	mov    0x234(%ebx),%eax
      sleep(&p->nwrite, &p->lock);  //DOC: pipewrite-sleep
80105551:	8d bb 38 02 00 00    	lea    0x238(%ebx),%edi
    while(p->nwrite == p->nread + PIPESIZE){  //DOC: pipewrite-full
80105557:	8d 90 00 02 00 00    	lea    0x200(%eax),%edx
8010555d:	39 55 e4             	cmp    %edx,-0x1c(%ebp)
80105560:	0f 85 b4 00 00 00    	jne    8010561a <pipewrite+0x10a>
80105566:	89 4d e4             	mov    %ecx,-0x1c(%ebp)
80105569:	eb 3b                	jmp    801055a6 <pipewrite+0x96>
8010556b:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
      if(p->readopen == 0 || myproc()->killed){
80105570:	e8 ab 03 00 00       	call   80105920 <myproc>
80105575:	8b 48 24             	mov    0x24(%eax),%ecx
80105578:	85 c9                	test   %ecx,%ecx
8010557a:	75 34                	jne    801055b0 <pipewrite+0xa0>
      wakeup(&p->nread);
8010557c:	83 ec 0c             	sub    $0xc,%esp
8010557f:	56                   	push   %esi
80105580:	e8 3b 0b 00 00       	call   801060c0 <wakeup>
      sleep(&p->nwrite, &p->lock);  //DOC: pipewrite-sleep
80105585:	58                   	pop    %eax
80105586:	5a                   	pop    %edx
80105587:	53                   	push   %ebx
80105588:	57                   	push   %edi
80105589:	e8 72 0a 00 00       	call   80106000 <sleep>
    while(p->nwrite == p->nread + PIPESIZE){  //DOC: pipewrite-full
8010558e:	8b 83 34 02 00 00    	mov    0x234(%ebx),%eax
80105594:	8b 93 38 02 00 00    	mov    0x238(%ebx),%edx
8010559a:	83 c4 10             	add    $0x10,%esp
8010559d:	05 00 02 00 00       	add    $0x200,%eax
801055a2:	39 c2                	cmp    %eax,%edx
801055a4:	75 2a                	jne    801055d0 <pipewrite+0xc0>
      if(p->readopen == 0 || myproc()->killed){
801055a6:	8b 83 3c 02 00 00    	mov    0x23c(%ebx),%eax
801055ac:	85 c0                	test   %eax,%eax
801055ae:	75 c0                	jne    80105570 <pipewrite+0x60>
        release(&p->lock);
801055b0:	83 ec 0c             	sub    $0xc,%esp
801055b3:	53                   	push   %ebx
801055b4:	e8 a7 0f 00 00       	call   80106560 <release>
        return -1;
801055b9:	83 c4 10             	add    $0x10,%esp
801055bc:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
    p->data[p->nwrite++ % PIPESIZE] = addr[i];
  }
  wakeup(&p->nread);  //DOC: pipewrite-wakeup1
  release(&p->lock);
  return n;
}
801055c1:	8d 65 f4             	lea    -0xc(%ebp),%esp
801055c4:	5b                   	pop    %ebx
801055c5:	5e                   	pop    %esi
801055c6:	5f                   	pop    %edi
801055c7:	5d                   	pop    %ebp
801055c8:	c3                   	ret
801055c9:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
801055d0:	8b 4d e4             	mov    -0x1c(%ebp),%ecx
    p->data[p->nwrite++ % PIPESIZE] = addr[i];
801055d3:	8d 42 01             	lea    0x1(%edx),%eax
801055d6:	81 e2 ff 01 00 00    	and    $0x1ff,%edx
  for(i = 0; i < n; i++){
801055dc:	83 c1 01             	add    $0x1,%ecx
    p->data[p->nwrite++ % PIPESIZE] = addr[i];
801055df:	89 83 38 02 00 00    	mov    %eax,0x238(%ebx)
801055e5:	89 45 e4             	mov    %eax,-0x1c(%ebp)
801055e8:	0f b6 41 ff          	movzbl -0x1(%ecx),%eax
801055ec:	88 44 13 34          	mov    %al,0x34(%ebx,%edx,1)
  for(i = 0; i < n; i++){
801055f0:	3b 4d e0             	cmp    -0x20(%ebp),%ecx
801055f3:	0f 85 52 ff ff ff    	jne    8010554b <pipewrite+0x3b>
801055f9:	8b 7d 10             	mov    0x10(%ebp),%edi
  wakeup(&p->nread);  //DOC: pipewrite-wakeup1
801055fc:	83 ec 0c             	sub    $0xc,%esp
801055ff:	8d 83 34 02 00 00    	lea    0x234(%ebx),%eax
80105605:	50                   	push   %eax
80105606:	e8 b5 0a 00 00       	call   801060c0 <wakeup>
  release(&p->lock);
8010560b:	89 1c 24             	mov    %ebx,(%esp)
8010560e:	e8 4d 0f 00 00       	call   80106560 <release>
  return n;
80105613:	83 c4 10             	add    $0x10,%esp
80105616:	89 f8                	mov    %edi,%eax
80105618:	eb a7                	jmp    801055c1 <pipewrite+0xb1>
    while(p->nwrite == p->nread + PIPESIZE){  //DOC: pipewrite-full
8010561a:	8b 55 e4             	mov    -0x1c(%ebp),%edx
8010561d:	eb b4                	jmp    801055d3 <pipewrite+0xc3>
8010561f:	90                   	nop

80105620 <piperead>:

int
piperead(struct pipe *p, char *addr, int n)
{
80105620:	55                   	push   %ebp
80105621:	89 e5                	mov    %esp,%ebp
80105623:	57                   	push   %edi
80105624:	56                   	push   %esi
80105625:	53                   	push   %ebx
80105626:	83 ec 18             	sub    $0x18,%esp
80105629:	8b 75 08             	mov    0x8(%ebp),%esi
8010562c:	8b 7d 0c             	mov    0xc(%ebp),%edi
  int i;

  acquire(&p->lock);
8010562f:	56                   	push   %esi
80105630:	8d 9e 34 02 00 00    	lea    0x234(%esi),%ebx
80105636:	e8 85 0f 00 00       	call   801065c0 <acquire>
  while(p->nread == p->nwrite && p->writeopen){  //DOC: pipe-empty
8010563b:	8b 86 34 02 00 00    	mov    0x234(%esi),%eax
80105641:	83 c4 10             	add    $0x10,%esp
80105644:	3b 86 38 02 00 00    	cmp    0x238(%esi),%eax
8010564a:	74 2f                	je     8010567b <piperead+0x5b>
8010564c:	eb 37                	jmp    80105685 <piperead+0x65>
8010564e:	66 90                	xchg   %ax,%ax
    if(myproc()->killed){
80105650:	e8 cb 02 00 00       	call   80105920 <myproc>
80105655:	8b 40 24             	mov    0x24(%eax),%eax
80105658:	85 c0                	test   %eax,%eax
8010565a:	0f 85 b0 00 00 00    	jne    80105710 <piperead+0xf0>
      release(&p->lock);
      return -1;
    }
    sleep(&p->nread, &p->lock); //DOC: piperead-sleep
80105660:	83 ec 08             	sub    $0x8,%esp
80105663:	56                   	push   %esi
80105664:	53                   	push   %ebx
80105665:	e8 96 09 00 00       	call   80106000 <sleep>
  while(p->nread == p->nwrite && p->writeopen){  //DOC: pipe-empty
8010566a:	8b 86 34 02 00 00    	mov    0x234(%esi),%eax
80105670:	83 c4 10             	add    $0x10,%esp
80105673:	3b 86 38 02 00 00    	cmp    0x238(%esi),%eax
80105679:	75 0a                	jne    80105685 <piperead+0x65>
8010567b:	8b 96 40 02 00 00    	mov    0x240(%esi),%edx
80105681:	85 d2                	test   %edx,%edx
80105683:	75 cb                	jne    80105650 <piperead+0x30>
  }
  for(i = 0; i < n; i++){  //DOC: piperead-copy
80105685:	8b 4d 10             	mov    0x10(%ebp),%ecx
80105688:	31 db                	xor    %ebx,%ebx
8010568a:	85 c9                	test   %ecx,%ecx
8010568c:	7f 56                	jg     801056e4 <piperead+0xc4>
8010568e:	eb 5c                	jmp    801056ec <piperead+0xcc>
80105690:	eb 2e                	jmp    801056c0 <piperead+0xa0>
80105692:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
80105698:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010569f:	00 
801056a0:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801056a7:	00 
801056a8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801056af:	00 
801056b0:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801056b7:	00 
801056b8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801056bf:	00 
    if(p->nread == p->nwrite)
      break;
    addr[i] = p->data[p->nread++ % PIPESIZE];
801056c0:	8d 48 01             	lea    0x1(%eax),%ecx
801056c3:	25 ff 01 00 00       	and    $0x1ff,%eax
801056c8:	89 8e 34 02 00 00    	mov    %ecx,0x234(%esi)
801056ce:	0f b6 44 06 34       	movzbl 0x34(%esi,%eax,1),%eax
801056d3:	88 04 1f             	mov    %al,(%edi,%ebx,1)
  for(i = 0; i < n; i++){  //DOC: piperead-copy
801056d6:	83 c3 01             	add    $0x1,%ebx
801056d9:	39 5d 10             	cmp    %ebx,0x10(%ebp)
801056dc:	74 0e                	je     801056ec <piperead+0xcc>
801056de:	8b 86 34 02 00 00    	mov    0x234(%esi),%eax
    if(p->nread == p->nwrite)
801056e4:	3b 86 38 02 00 00    	cmp    0x238(%esi),%eax
801056ea:	75 d4                	jne    801056c0 <piperead+0xa0>
  }
  wakeup(&p->nwrite);  //DOC: piperead-wakeup
801056ec:	83 ec 0c             	sub    $0xc,%esp
801056ef:	8d 86 38 02 00 00    	lea    0x238(%esi),%eax
801056f5:	50                   	push   %eax
801056f6:	e8 c5 09 00 00       	call   801060c0 <wakeup>
  release(&p->lock);
801056fb:	89 34 24             	mov    %esi,(%esp)
801056fe:	e8 5d 0e 00 00       	call   80106560 <release>
  return i;
80105703:	83 c4 10             	add    $0x10,%esp
}
80105706:	8d 65 f4             	lea    -0xc(%ebp),%esp
80105709:	89 d8                	mov    %ebx,%eax
8010570b:	5b                   	pop    %ebx
8010570c:	5e                   	pop    %esi
8010570d:	5f                   	pop    %edi
8010570e:	5d                   	pop    %ebp
8010570f:	c3                   	ret
      release(&p->lock);
80105710:	83 ec 0c             	sub    $0xc,%esp
      return -1;
80105713:	bb ff ff ff ff       	mov    $0xffffffff,%ebx
      release(&p->lock);
80105718:	56                   	push   %esi
80105719:	e8 42 0e 00 00       	call   80106560 <release>
      return -1;
8010571e:	83 c4 10             	add    $0x10,%esp
}
80105721:	8d 65 f4             	lea    -0xc(%ebp),%esp
80105724:	89 d8                	mov    %ebx,%eax
80105726:	5b                   	pop    %ebx
80105727:	5e                   	pop    %esi
80105728:	5f                   	pop    %edi
80105729:	5d                   	pop    %ebp
8010572a:	c3                   	ret
8010572b:	66 90                	xchg   %ax,%ax
8010572d:	66 90                	xchg   %ax,%ax
8010572f:	66 90                	xchg   %ax,%ax
80105731:	66 90                	xchg   %ax,%ax
80105733:	66 90                	xchg   %ax,%ax
80105735:	66 90                	xchg   %ax,%ax
80105737:	66 90                	xchg   %ax,%ax
80105739:	66 90                	xchg   %ax,%ax
8010573b:	66 90                	xchg   %ax,%ax
8010573d:	66 90                	xchg   %ax,%ax
8010573f:	90                   	nop

80105740 <allocproc>:
// If found, change state to EMBRYO and initialize
// state required to run in the kernel.
// Otherwise return 0.
static struct proc*
allocproc(void)
{
80105740:	55                   	push   %ebp
80105741:	89 e5                	mov    %esp,%ebp
80105743:	53                   	push   %ebx
  struct proc *p;
  char *sp;

  acquire(&ptable.lock);

  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++)
80105744:	bb 34 4e 11 80       	mov    $0x80114e34,%ebx
{
80105749:	83 ec 10             	sub    $0x10,%esp
  acquire(&ptable.lock);
8010574c:	68 00 4e 11 80       	push   $0x80114e00
80105751:	e8 6a 0e 00 00       	call   801065c0 <acquire>
80105756:	83 c4 10             	add    $0x10,%esp
80105759:	eb 10                	jmp    8010576b <allocproc+0x2b>
8010575b:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++)
80105760:	83 c3 7c             	add    $0x7c,%ebx
80105763:	81 fb 34 6d 11 80    	cmp    $0x80116d34,%ebx
80105769:	74 75                	je     801057e0 <allocproc+0xa0>
    if(p->state == UNUSED)
8010576b:	8b 43 0c             	mov    0xc(%ebx),%eax
8010576e:	85 c0                	test   %eax,%eax
80105770:	75 ee                	jne    80105760 <allocproc+0x20>
  release(&ptable.lock);
  return 0;

found:
  p->state = EMBRYO;
  p->pid = nextpid++;
80105772:	a1 04 d0 10 80       	mov    0x8010d004,%eax

  release(&ptable.lock);
80105777:	83 ec 0c             	sub    $0xc,%esp
  p->state = EMBRYO;
8010577a:	c7 43 0c 01 00 00 00 	movl   $0x1,0xc(%ebx)
  p->pid = nextpid++;
80105781:	89 43 10             	mov    %eax,0x10(%ebx)
80105784:	8d 50 01             	lea    0x1(%eax),%edx
  release(&ptable.lock);
80105787:	68 00 4e 11 80       	push   $0x80114e00
  p->pid = nextpid++;
8010578c:	89 15 04 d0 10 80    	mov    %edx,0x8010d004
  release(&ptable.lock);
80105792:	e8 c9 0d 00 00       	call   80106560 <release>

  // Allocate kernel stack.
  if((p->kstack = kalloc()) == 0){
80105797:	e8 b4 ed ff ff       	call   80104550 <kalloc>
8010579c:	83 c4 10             	add    $0x10,%esp
8010579f:	89 43 08             	mov    %eax,0x8(%ebx)
801057a2:	85 c0                	test   %eax,%eax
801057a4:	74 53                	je     801057f9 <allocproc+0xb9>
    return 0;
  }
  sp = p->kstack + KSTACKSIZE;

  // Leave room for trap frame.
  sp -= sizeof *p->tf;
801057a6:	8d 90 b4 0f 00 00    	lea    0xfb4(%eax),%edx
  sp -= 4;
  *(uint*)sp = (uint)trapret;

  sp -= sizeof *p->context;
  p->context = (struct context*)sp;
  memset(p->context, 0, sizeof *p->context);
801057ac:	83 ec 04             	sub    $0x4,%esp
  sp -= sizeof *p->context;
801057af:	05 9c 0f 00 00       	add    $0xf9c,%eax
  sp -= sizeof *p->tf;
801057b4:	89 53 18             	mov    %edx,0x18(%ebx)
  *(uint*)sp = (uint)trapret;
801057b7:	c7 40 14 12 79 10 80 	movl   $0x80107912,0x14(%eax)
  p->context = (struct context*)sp;
801057be:	89 43 1c             	mov    %eax,0x1c(%ebx)
  memset(p->context, 0, sizeof *p->context);
801057c1:	6a 14                	push   $0x14
801057c3:	6a 00                	push   $0x0
801057c5:	50                   	push   %eax
801057c6:	e8 15 0f 00 00       	call   801066e0 <memset>
  p->context->eip = (uint)forkret;
801057cb:	8b 43 1c             	mov    0x1c(%ebx),%eax

  return p;
801057ce:	83 c4 10             	add    $0x10,%esp
  p->context->eip = (uint)forkret;
801057d1:	c7 40 10 10 58 10 80 	movl   $0x80105810,0x10(%eax)
}
801057d8:	89 d8                	mov    %ebx,%eax
801057da:	8b 5d fc             	mov    -0x4(%ebp),%ebx
801057dd:	c9                   	leave
801057de:	c3                   	ret
801057df:	90                   	nop
  release(&ptable.lock);
801057e0:	83 ec 0c             	sub    $0xc,%esp
  return 0;
801057e3:	31 db                	xor    %ebx,%ebx
  release(&ptable.lock);
801057e5:	68 00 4e 11 80       	push   $0x80114e00
801057ea:	e8 71 0d 00 00       	call   80106560 <release>
  return 0;
801057ef:	83 c4 10             	add    $0x10,%esp
}
801057f2:	89 d8                	mov    %ebx,%eax
801057f4:	8b 5d fc             	mov    -0x4(%ebp),%ebx
801057f7:	c9                   	leave
801057f8:	c3                   	ret
    p->state = UNUSED;
801057f9:	c7 43 0c 00 00 00 00 	movl   $0x0,0xc(%ebx)
  return 0;
80105800:	31 db                	xor    %ebx,%ebx
80105802:	eb ee                	jmp    801057f2 <allocproc+0xb2>
80105804:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
80105808:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010580f:	00 

80105810 <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch here.  "Return" to user space.
void
forkret(void)
{
80105810:	55                   	push   %ebp
80105811:	89 e5                	mov    %esp,%ebp
80105813:	83 ec 14             	sub    $0x14,%esp
  static int first = 1;
  // Still holding ptable.lock from scheduler.
  release(&ptable.lock);
80105816:	68 00 4e 11 80       	push   $0x80114e00
8010581b:	e8 40 0d 00 00       	call   80106560 <release>

  if (first) {
80105820:	a1 00 d0 10 80       	mov    0x8010d000,%eax
80105825:	83 c4 10             	add    $0x10,%esp
80105828:	85 c0                	test   %eax,%eax
8010582a:	75 04                	jne    80105830 <forkret+0x20>
    iinit(ROOTDEV);
    initlog(ROOTDEV);
  }

  // Return to "caller", actually trapret (see allocproc).
}
8010582c:	c9                   	leave
8010582d:	c3                   	ret
8010582e:	66 90                	xchg   %ax,%ax
    first = 0;
80105830:	c7 05 00 d0 10 80 00 	movl   $0x0,0x8010d000
80105837:	00 00 00 
    iinit(ROOTDEV);
8010583a:	83 ec 0c             	sub    $0xc,%esp
8010583d:	6a 01                	push   $0x1
8010583f:	e8 bc db ff ff       	call   80103400 <iinit>
    initlog(ROOTDEV);
80105844:	c7 04 24 01 00 00 00 	movl   $0x1,(%esp)
8010584b:	e8 a0 f3 ff ff       	call   80104bf0 <initlog>
}
80105850:	83 c4 10             	add    $0x10,%esp
80105853:	c9                   	leave
80105854:	c3                   	ret
80105855:	8d 76 00             	lea    0x0(%esi),%esi
80105858:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010585f:	00 

80105860 <pinit>:
{
80105860:	55                   	push   %ebp
80105861:	89 e5                	mov    %esp,%ebp
80105863:	83 ec 10             	sub    $0x10,%esp
  initlock(&ptable.lock, "ptable");
80105866:	68 73 9a 10 80       	push   $0x80109a73
8010586b:	68 00 4e 11 80       	push   $0x80114e00
80105870:	e8 2b 0b 00 00       	call   801063a0 <initlock>
}
80105875:	83 c4 10             	add    $0x10,%esp
80105878:	c9                   	leave
80105879:	c3                   	ret
8010587a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi

80105880 <mycpu>:
{
80105880:	55                   	push   %ebp
80105881:	89 e5                	mov    %esp,%ebp
80105883:	56                   	push   %esi
80105884:	53                   	push   %ebx
  asm volatile("pushfl; popl %0" : "=r" (eflags));
80105885:	9c                   	pushf
80105886:	58                   	pop    %eax
  if(readeflags()&FL_IF)
80105887:	f6 c4 02             	test   $0x2,%ah
8010588a:	75 65                	jne    801058f1 <mycpu+0x71>
  apicid = lapicid();
8010588c:	e8 2f ef ff ff       	call   801047c0 <lapicid>
  for (i = 0; i < ncpu; ++i) {
80105891:	8b 1d 64 48 11 80    	mov    0x80114864,%ebx
  apicid = lapicid();
80105897:	89 c6                	mov    %eax,%esi
  for (i = 0; i < ncpu; ++i) {
80105899:	85 db                	test   %ebx,%ebx
8010589b:	7e 47                	jle    801058e4 <mycpu+0x64>
8010589d:	31 d2                	xor    %edx,%edx
8010589f:	eb 26                	jmp    801058c7 <mycpu+0x47>
801058a1:	eb 1d                	jmp    801058c0 <mycpu+0x40>
801058a3:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
801058a8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801058af:	00 
801058b0:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801058b7:	00 
801058b8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801058bf:	00 
801058c0:	83 c2 01             	add    $0x1,%edx
801058c3:	39 da                	cmp    %ebx,%edx
801058c5:	74 1d                	je     801058e4 <mycpu+0x64>
    if (cpus[i].apicid == apicid)
801058c7:	69 c2 b0 00 00 00    	imul   $0xb0,%edx,%eax
801058cd:	0f b6 88 80 48 11 80 	movzbl -0x7feeb780(%eax),%ecx
801058d4:	39 f1                	cmp    %esi,%ecx
801058d6:	75 e8                	jne    801058c0 <mycpu+0x40>
}
801058d8:	8d 65 f8             	lea    -0x8(%ebp),%esp
      return &cpus[i];
801058db:	05 80 48 11 80       	add    $0x80114880,%eax
}
801058e0:	5b                   	pop    %ebx
801058e1:	5e                   	pop    %esi
801058e2:	5d                   	pop    %ebp
801058e3:	c3                   	ret
  panic("unknown apicid\n");
801058e4:	83 ec 0c             	sub    $0xc,%esp
801058e7:	68 7a 9a 10 80       	push   $0x80109a7a
801058ec:	e8 6f c8 ff ff       	call   80102160 <panic>
    panic("mycpu called with interrupts enabled\n");
801058f1:	83 ec 0c             	sub    $0xc,%esp
801058f4:	68 e8 a6 10 80       	push   $0x8010a6e8
801058f9:	e8 62 c8 ff ff       	call   80102160 <panic>
801058fe:	66 90                	xchg   %ax,%ax

80105900 <cpuid>:
cpuid() {
80105900:	55                   	push   %ebp
80105901:	89 e5                	mov    %esp,%ebp
80105903:	83 ec 08             	sub    $0x8,%esp
  return mycpu()-cpus;
80105906:	e8 75 ff ff ff       	call   80105880 <mycpu>
}
8010590b:	c9                   	leave
  return mycpu()-cpus;
8010590c:	2d 80 48 11 80       	sub    $0x80114880,%eax
80105911:	c1 f8 04             	sar    $0x4,%eax
80105914:	69 c0 a3 8b 2e ba    	imul   $0xba2e8ba3,%eax,%eax
}
8010591a:	c3                   	ret
8010591b:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi

80105920 <myproc>:
myproc(void) {
80105920:	55                   	push   %ebp
80105921:	89 e5                	mov    %esp,%ebp
80105923:	53                   	push   %ebx
80105924:	83 ec 04             	sub    $0x4,%esp
  pushcli();
80105927:	e8 34 0b 00 00       	call   80106460 <pushcli>
  c = mycpu();
8010592c:	e8 4f ff ff ff       	call   80105880 <mycpu>
  p = c->proc;
80105931:	8b 98 ac 00 00 00    	mov    0xac(%eax),%ebx
  popcli();
80105937:	e8 74 0b 00 00       	call   801064b0 <popcli>
}
8010593c:	89 d8                	mov    %ebx,%eax
8010593e:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80105941:	c9                   	leave
80105942:	c3                   	ret
80105943:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
80105948:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010594f:	00 

80105950 <userinit>:
{
80105950:	55                   	push   %ebp
80105951:	89 e5                	mov    %esp,%ebp
80105953:	53                   	push   %ebx
80105954:	83 ec 04             	sub    $0x4,%esp
  p = allocproc();
80105957:	e8 e4 fd ff ff       	call   80105740 <allocproc>
8010595c:	89 c3                	mov    %eax,%ebx
  initproc = p;
8010595e:	a3 34 6d 11 80       	mov    %eax,0x80116d34
  if((p->pgdir = setupkvm()) == 0)
80105963:	e8 d8 35 00 00       	call   80108f40 <setupkvm>
80105968:	89 43 04             	mov    %eax,0x4(%ebx)
8010596b:	85 c0                	test   %eax,%eax
8010596d:	0f 84 bd 00 00 00    	je     80105a30 <userinit+0xe0>
  inituvm(p->pgdir, _binary_initcode_start, (int)_binary_initcode_size);
80105973:	83 ec 04             	sub    $0x4,%esp
80105976:	68 2c 00 00 00       	push   $0x2c
8010597b:	68 60 d4 10 80       	push   $0x8010d460
80105980:	50                   	push   %eax
80105981:	e8 9a 32 00 00       	call   80108c20 <inituvm>
  memset(p->tf, 0, sizeof(*p->tf));
80105986:	83 c4 0c             	add    $0xc,%esp
  p->sz = PGSIZE;
80105989:	c7 03 00 10 00 00    	movl   $0x1000,(%ebx)
  memset(p->tf, 0, sizeof(*p->tf));
8010598f:	6a 4c                	push   $0x4c
80105991:	6a 00                	push   $0x0
80105993:	ff 73 18             	push   0x18(%ebx)
80105996:	e8 45 0d 00 00       	call   801066e0 <memset>
  p->tf->cs = (SEG_UCODE << 3) | DPL_USER;
8010599b:	8b 43 18             	mov    0x18(%ebx),%eax
8010599e:	ba 1b 00 00 00       	mov    $0x1b,%edx
  safestrcpy(p->name, "initcode", sizeof(p->name));
801059a3:	83 c4 0c             	add    $0xc,%esp
  p->tf->ds = (SEG_UDATA << 3) | DPL_USER;
801059a6:	b9 23 00 00 00       	mov    $0x23,%ecx
  p->tf->cs = (SEG_UCODE << 3) | DPL_USER;
801059ab:	66 89 50 3c          	mov    %dx,0x3c(%eax)
  p->tf->ds = (SEG_UDATA << 3) | DPL_USER;
801059af:	8b 43 18             	mov    0x18(%ebx),%eax
801059b2:	66 89 48 2c          	mov    %cx,0x2c(%eax)
  p->tf->es = p->tf->ds;
801059b6:	8b 43 18             	mov    0x18(%ebx),%eax
801059b9:	0f b7 50 2c          	movzwl 0x2c(%eax),%edx
801059bd:	66 89 50 28          	mov    %dx,0x28(%eax)
  p->tf->ss = p->tf->ds;
801059c1:	8b 43 18             	mov    0x18(%ebx),%eax
801059c4:	0f b7 50 2c          	movzwl 0x2c(%eax),%edx
801059c8:	66 89 50 48          	mov    %dx,0x48(%eax)
  p->tf->eflags = FL_IF;
801059cc:	8b 43 18             	mov    0x18(%ebx),%eax
801059cf:	c7 40 40 00 02 00 00 	movl   $0x200,0x40(%eax)
  p->tf->esp = PGSIZE;
801059d6:	8b 43 18             	mov    0x18(%ebx),%eax
801059d9:	c7 40 44 00 10 00 00 	movl   $0x1000,0x44(%eax)
  p->tf->eip = 0;  // beginning of initcode.S
801059e0:	8b 43 18             	mov    0x18(%ebx),%eax
801059e3:	c7 40 38 00 00 00 00 	movl   $0x0,0x38(%eax)
  safestrcpy(p->name, "initcode", sizeof(p->name));
801059ea:	8d 43 6c             	lea    0x6c(%ebx),%eax
801059ed:	6a 10                	push   $0x10
801059ef:	68 a3 9a 10 80       	push   $0x80109aa3
801059f4:	50                   	push   %eax
801059f5:	e8 96 0e 00 00       	call   80106890 <safestrcpy>
  p->cwd = namei("/");
801059fa:	c7 04 24 ac 9a 10 80 	movl   $0x80109aac,(%esp)
80105a01:	e8 4a e5 ff ff       	call   80103f50 <namei>
80105a06:	89 43 68             	mov    %eax,0x68(%ebx)
  acquire(&ptable.lock);
80105a09:	c7 04 24 00 4e 11 80 	movl   $0x80114e00,(%esp)
80105a10:	e8 ab 0b 00 00       	call   801065c0 <acquire>
  p->state = RUNNABLE;
80105a15:	c7 43 0c 03 00 00 00 	movl   $0x3,0xc(%ebx)
  release(&ptable.lock);
80105a1c:	c7 04 24 00 4e 11 80 	movl   $0x80114e00,(%esp)
80105a23:	e8 38 0b 00 00       	call   80106560 <release>
}
80105a28:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80105a2b:	83 c4 10             	add    $0x10,%esp
80105a2e:	c9                   	leave
80105a2f:	c3                   	ret
    panic("userinit: out of memory?");
80105a30:	83 ec 0c             	sub    $0xc,%esp
80105a33:	68 8a 9a 10 80       	push   $0x80109a8a
80105a38:	e8 23 c7 ff ff       	call   80102160 <panic>
80105a3d:	8d 76 00             	lea    0x0(%esi),%esi

80105a40 <growproc>:
{
80105a40:	55                   	push   %ebp
80105a41:	89 e5                	mov    %esp,%ebp
80105a43:	53                   	push   %ebx
80105a44:	83 ec 04             	sub    $0x4,%esp
  pushcli();
80105a47:	e8 14 0a 00 00       	call   80106460 <pushcli>
  c = mycpu();
80105a4c:	e8 2f fe ff ff       	call   80105880 <mycpu>
  p = c->proc;
80105a51:	8b 98 ac 00 00 00    	mov    0xac(%eax),%ebx
  popcli();
80105a57:	e8 54 0a 00 00       	call   801064b0 <popcli>
  if(n > 0){
80105a5c:	8b 55 08             	mov    0x8(%ebp),%edx
  sz = curproc->sz;
80105a5f:	8b 03                	mov    (%ebx),%eax
  if(n > 0){
80105a61:	85 d2                	test   %edx,%edx
80105a63:	7f 1b                	jg     80105a80 <growproc+0x40>
  } else if(n < 0){
80105a65:	75 39                	jne    80105aa0 <growproc+0x60>
  switchuvm(curproc);
80105a67:	83 ec 0c             	sub    $0xc,%esp
  curproc->sz = sz;
80105a6a:	89 03                	mov    %eax,(%ebx)
  switchuvm(curproc);
80105a6c:	53                   	push   %ebx
80105a6d:	e8 9e 30 00 00       	call   80108b10 <switchuvm>
  return 0;
80105a72:	83 c4 10             	add    $0x10,%esp
80105a75:	31 c0                	xor    %eax,%eax
}
80105a77:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80105a7a:	c9                   	leave
80105a7b:	c3                   	ret
80105a7c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
    if((sz = allocuvm(curproc->pgdir, sz, sz + n)) == 0)
80105a80:	8b 55 08             	mov    0x8(%ebp),%edx
80105a83:	83 ec 04             	sub    $0x4,%esp
80105a86:	01 c2                	add    %eax,%edx
80105a88:	52                   	push   %edx
80105a89:	50                   	push   %eax
80105a8a:	ff 73 04             	push   0x4(%ebx)
80105a8d:	e8 de 32 00 00       	call   80108d70 <allocuvm>
80105a92:	83 c4 10             	add    $0x10,%esp
80105a95:	85 c0                	test   %eax,%eax
80105a97:	75 ce                	jne    80105a67 <growproc+0x27>
      return -1;
80105a99:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105a9e:	eb d7                	jmp    80105a77 <growproc+0x37>
    if((sz = deallocuvm(curproc->pgdir, sz, sz + n)) == 0)
80105aa0:	8b 55 08             	mov    0x8(%ebp),%edx
80105aa3:	83 ec 04             	sub    $0x4,%esp
80105aa6:	01 c2                	add    %eax,%edx
80105aa8:	52                   	push   %edx
80105aa9:	50                   	push   %eax
80105aaa:	ff 73 04             	push   0x4(%ebx)
80105aad:	e8 de 33 00 00       	call   80108e90 <deallocuvm>
80105ab2:	83 c4 10             	add    $0x10,%esp
80105ab5:	85 c0                	test   %eax,%eax
80105ab7:	75 ae                	jne    80105a67 <growproc+0x27>
80105ab9:	eb de                	jmp    80105a99 <growproc+0x59>
80105abb:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi

80105ac0 <fork>:
{
80105ac0:	55                   	push   %ebp
80105ac1:	89 e5                	mov    %esp,%ebp
80105ac3:	57                   	push   %edi
80105ac4:	56                   	push   %esi
80105ac5:	53                   	push   %ebx
80105ac6:	83 ec 1c             	sub    $0x1c,%esp
  pushcli();
80105ac9:	e8 92 09 00 00       	call   80106460 <pushcli>
  c = mycpu();
80105ace:	e8 ad fd ff ff       	call   80105880 <mycpu>
  p = c->proc;
80105ad3:	8b 98 ac 00 00 00    	mov    0xac(%eax),%ebx
  popcli();
80105ad9:	e8 d2 09 00 00       	call   801064b0 <popcli>
  if((np = allocproc()) == 0){
80105ade:	e8 5d fc ff ff       	call   80105740 <allocproc>
80105ae3:	89 45 e4             	mov    %eax,-0x1c(%ebp)
80105ae6:	85 c0                	test   %eax,%eax
80105ae8:	0f 84 d6 00 00 00    	je     80105bc4 <fork+0x104>
  if((np->pgdir = copyuvm(curproc->pgdir, curproc->sz)) == 0){
80105aee:	83 ec 08             	sub    $0x8,%esp
80105af1:	ff 33                	push   (%ebx)
80105af3:	89 c7                	mov    %eax,%edi
80105af5:	ff 73 04             	push   0x4(%ebx)
80105af8:	e8 33 35 00 00       	call   80109030 <copyuvm>
80105afd:	83 c4 10             	add    $0x10,%esp
80105b00:	89 47 04             	mov    %eax,0x4(%edi)
80105b03:	85 c0                	test   %eax,%eax
80105b05:	0f 84 9a 00 00 00    	je     80105ba5 <fork+0xe5>
  np->sz = curproc->sz;
80105b0b:	8b 03                	mov    (%ebx),%eax
80105b0d:	8b 4d e4             	mov    -0x1c(%ebp),%ecx
80105b10:	89 01                	mov    %eax,(%ecx)
  *np->tf = *curproc->tf;
80105b12:	8b 79 18             	mov    0x18(%ecx),%edi
  np->parent = curproc;
80105b15:	89 c8                	mov    %ecx,%eax
80105b17:	89 59 14             	mov    %ebx,0x14(%ecx)
  *np->tf = *curproc->tf;
80105b1a:	b9 13 00 00 00       	mov    $0x13,%ecx
80105b1f:	8b 73 18             	mov    0x18(%ebx),%esi
80105b22:	f3 a5                	rep movsl %ds:(%esi),%es:(%edi)
  for(i = 0; i < NOFILE; i++)
80105b24:	31 f6                	xor    %esi,%esi
  np->tf->eax = 0;
80105b26:	8b 40 18             	mov    0x18(%eax),%eax
80105b29:	c7 40 1c 00 00 00 00 	movl   $0x0,0x1c(%eax)
    if(curproc->ofile[i])
80105b30:	8b 44 b3 28          	mov    0x28(%ebx,%esi,4),%eax
80105b34:	85 c0                	test   %eax,%eax
80105b36:	74 13                	je     80105b4b <fork+0x8b>
      np->ofile[i] = filedup(curproc->ofile[i]);
80105b38:	83 ec 0c             	sub    $0xc,%esp
80105b3b:	50                   	push   %eax
80105b3c:	e8 af d1 ff ff       	call   80102cf0 <filedup>
80105b41:	8b 55 e4             	mov    -0x1c(%ebp),%edx
80105b44:	83 c4 10             	add    $0x10,%esp
80105b47:	89 44 b2 28          	mov    %eax,0x28(%edx,%esi,4)
  for(i = 0; i < NOFILE; i++)
80105b4b:	83 c6 01             	add    $0x1,%esi
80105b4e:	83 fe 10             	cmp    $0x10,%esi
80105b51:	75 dd                	jne    80105b30 <fork+0x70>
  np->cwd = idup(curproc->cwd);
80105b53:	83 ec 0c             	sub    $0xc,%esp
80105b56:	ff 73 68             	push   0x68(%ebx)
  safestrcpy(np->name, curproc->name, sizeof(curproc->name));
80105b59:	83 c3 6c             	add    $0x6c,%ebx
  np->cwd = idup(curproc->cwd);
80105b5c:	e8 9f da ff ff       	call   80103600 <idup>
80105b61:	8b 7d e4             	mov    -0x1c(%ebp),%edi
  safestrcpy(np->name, curproc->name, sizeof(curproc->name));
80105b64:	83 c4 0c             	add    $0xc,%esp
  np->cwd = idup(curproc->cwd);
80105b67:	89 47 68             	mov    %eax,0x68(%edi)
  safestrcpy(np->name, curproc->name, sizeof(curproc->name));
80105b6a:	8d 47 6c             	lea    0x6c(%edi),%eax
80105b6d:	6a 10                	push   $0x10
80105b6f:	53                   	push   %ebx
80105b70:	50                   	push   %eax
80105b71:	e8 1a 0d 00 00       	call   80106890 <safestrcpy>
  pid = np->pid;
80105b76:	8b 5f 10             	mov    0x10(%edi),%ebx
  acquire(&ptable.lock);
80105b79:	c7 04 24 00 4e 11 80 	movl   $0x80114e00,(%esp)
80105b80:	e8 3b 0a 00 00       	call   801065c0 <acquire>
  np->state = RUNNABLE;
80105b85:	c7 47 0c 03 00 00 00 	movl   $0x3,0xc(%edi)
  release(&ptable.lock);
80105b8c:	c7 04 24 00 4e 11 80 	movl   $0x80114e00,(%esp)
80105b93:	e8 c8 09 00 00       	call   80106560 <release>
  return pid;
80105b98:	83 c4 10             	add    $0x10,%esp
}
80105b9b:	8d 65 f4             	lea    -0xc(%ebp),%esp
80105b9e:	89 d8                	mov    %ebx,%eax
80105ba0:	5b                   	pop    %ebx
80105ba1:	5e                   	pop    %esi
80105ba2:	5f                   	pop    %edi
80105ba3:	5d                   	pop    %ebp
80105ba4:	c3                   	ret
    kfree(np->kstack);
80105ba5:	8b 5d e4             	mov    -0x1c(%ebp),%ebx
80105ba8:	83 ec 0c             	sub    $0xc,%esp
80105bab:	ff 73 08             	push   0x8(%ebx)
80105bae:	e8 cd e7 ff ff       	call   80104380 <kfree>
    np->kstack = 0;
80105bb3:	c7 43 08 00 00 00 00 	movl   $0x0,0x8(%ebx)
    return -1;
80105bba:	83 c4 10             	add    $0x10,%esp
    np->state = UNUSED;
80105bbd:	c7 43 0c 00 00 00 00 	movl   $0x0,0xc(%ebx)
    return -1;
80105bc4:	bb ff ff ff ff       	mov    $0xffffffff,%ebx
80105bc9:	eb d0                	jmp    80105b9b <fork+0xdb>
80105bcb:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi

80105bd0 <scheduler>:
{
80105bd0:	55                   	push   %ebp
80105bd1:	89 e5                	mov    %esp,%ebp
80105bd3:	57                   	push   %edi
80105bd4:	56                   	push   %esi
80105bd5:	53                   	push   %ebx
80105bd6:	83 ec 0c             	sub    $0xc,%esp
  struct cpu *c = mycpu();
80105bd9:	e8 a2 fc ff ff       	call   80105880 <mycpu>
  c->proc = 0;
80105bde:	c7 80 ac 00 00 00 00 	movl   $0x0,0xac(%eax)
80105be5:	00 00 00 
  struct cpu *c = mycpu();
80105be8:	89 c6                	mov    %eax,%esi
  c->proc = 0;
80105bea:	8d 78 04             	lea    0x4(%eax),%edi
80105bed:	8d 76 00             	lea    0x0(%esi),%esi
  asm volatile("sti");
80105bf0:	fb                   	sti
    acquire(&ptable.lock);
80105bf1:	83 ec 0c             	sub    $0xc,%esp
    for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80105bf4:	bb 34 4e 11 80       	mov    $0x80114e34,%ebx
    acquire(&ptable.lock);
80105bf9:	68 00 4e 11 80       	push   $0x80114e00
80105bfe:	e8 bd 09 00 00       	call   801065c0 <acquire>
80105c03:	83 c4 10             	add    $0x10,%esp
80105c06:	66 90                	xchg   %ax,%ax
80105c08:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80105c0f:	00 
      if(p->state != RUNNABLE)
80105c10:	83 7b 0c 03          	cmpl   $0x3,0xc(%ebx)
80105c14:	75 33                	jne    80105c49 <scheduler+0x79>
      switchuvm(p);
80105c16:	83 ec 0c             	sub    $0xc,%esp
      c->proc = p;
80105c19:	89 9e ac 00 00 00    	mov    %ebx,0xac(%esi)
      switchuvm(p);
80105c1f:	53                   	push   %ebx
80105c20:	e8 eb 2e 00 00       	call   80108b10 <switchuvm>
      swtch(&(c->scheduler), p->context);
80105c25:	58                   	pop    %eax
80105c26:	5a                   	pop    %edx
80105c27:	ff 73 1c             	push   0x1c(%ebx)
80105c2a:	57                   	push   %edi
      p->state = RUNNING;
80105c2b:	c7 43 0c 04 00 00 00 	movl   $0x4,0xc(%ebx)
      swtch(&(c->scheduler), p->context);
80105c32:	e8 c4 0c 00 00       	call   801068fb <swtch>
      switchkvm();
80105c37:	e8 c4 2e 00 00       	call   80108b00 <switchkvm>
      c->proc = 0;
80105c3c:	83 c4 10             	add    $0x10,%esp
80105c3f:	c7 86 ac 00 00 00 00 	movl   $0x0,0xac(%esi)
80105c46:	00 00 00 
    for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80105c49:	83 c3 7c             	add    $0x7c,%ebx
80105c4c:	81 fb 34 6d 11 80    	cmp    $0x80116d34,%ebx
80105c52:	75 bc                	jne    80105c10 <scheduler+0x40>
    release(&ptable.lock);
80105c54:	83 ec 0c             	sub    $0xc,%esp
80105c57:	68 00 4e 11 80       	push   $0x80114e00
80105c5c:	e8 ff 08 00 00       	call   80106560 <release>
    sti();
80105c61:	83 c4 10             	add    $0x10,%esp
80105c64:	eb 8a                	jmp    80105bf0 <scheduler+0x20>
80105c66:	66 90                	xchg   %ax,%ax
80105c68:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80105c6f:	00 

80105c70 <sched>:
{
80105c70:	55                   	push   %ebp
80105c71:	89 e5                	mov    %esp,%ebp
80105c73:	56                   	push   %esi
80105c74:	53                   	push   %ebx
  pushcli();
80105c75:	e8 e6 07 00 00       	call   80106460 <pushcli>
  c = mycpu();
80105c7a:	e8 01 fc ff ff       	call   80105880 <mycpu>
  p = c->proc;
80105c7f:	8b 98 ac 00 00 00    	mov    0xac(%eax),%ebx
  popcli();
80105c85:	e8 26 08 00 00       	call   801064b0 <popcli>
  if(!holding(&ptable.lock))
80105c8a:	83 ec 0c             	sub    $0xc,%esp
80105c8d:	68 00 4e 11 80       	push   $0x80114e00
80105c92:	e8 79 08 00 00       	call   80106510 <holding>
80105c97:	83 c4 10             	add    $0x10,%esp
80105c9a:	85 c0                	test   %eax,%eax
80105c9c:	74 4f                	je     80105ced <sched+0x7d>
  if(mycpu()->ncli != 1)
80105c9e:	e8 dd fb ff ff       	call   80105880 <mycpu>
80105ca3:	83 b8 a4 00 00 00 01 	cmpl   $0x1,0xa4(%eax)
80105caa:	75 68                	jne    80105d14 <sched+0xa4>
  if(p->state == RUNNING)
80105cac:	83 7b 0c 04          	cmpl   $0x4,0xc(%ebx)
80105cb0:	74 55                	je     80105d07 <sched+0x97>
  asm volatile("pushfl; popl %0" : "=r" (eflags));
80105cb2:	9c                   	pushf
80105cb3:	58                   	pop    %eax
  if(readeflags()&FL_IF)
80105cb4:	f6 c4 02             	test   $0x2,%ah
80105cb7:	75 41                	jne    80105cfa <sched+0x8a>
  intena = mycpu()->intena;
80105cb9:	e8 c2 fb ff ff       	call   80105880 <mycpu>
  swtch(&p->context, mycpu()->scheduler);
80105cbe:	83 c3 1c             	add    $0x1c,%ebx
  intena = mycpu()->intena;
80105cc1:	8b b0 a8 00 00 00    	mov    0xa8(%eax),%esi
  swtch(&p->context, mycpu()->scheduler);
80105cc7:	e8 b4 fb ff ff       	call   80105880 <mycpu>
80105ccc:	83 ec 08             	sub    $0x8,%esp
80105ccf:	ff 70 04             	push   0x4(%eax)
80105cd2:	53                   	push   %ebx
80105cd3:	e8 23 0c 00 00       	call   801068fb <swtch>
  mycpu()->intena = intena;
80105cd8:	e8 a3 fb ff ff       	call   80105880 <mycpu>
}
80105cdd:	83 c4 10             	add    $0x10,%esp
  mycpu()->intena = intena;
80105ce0:	89 b0 a8 00 00 00    	mov    %esi,0xa8(%eax)
}
80105ce6:	8d 65 f8             	lea    -0x8(%ebp),%esp
80105ce9:	5b                   	pop    %ebx
80105cea:	5e                   	pop    %esi
80105ceb:	5d                   	pop    %ebp
80105cec:	c3                   	ret
    panic("sched ptable.lock");
80105ced:	83 ec 0c             	sub    $0xc,%esp
80105cf0:	68 ae 9a 10 80       	push   $0x80109aae
80105cf5:	e8 66 c4 ff ff       	call   80102160 <panic>
    panic("sched interruptible");
80105cfa:	83 ec 0c             	sub    $0xc,%esp
80105cfd:	68 da 9a 10 80       	push   $0x80109ada
80105d02:	e8 59 c4 ff ff       	call   80102160 <panic>
    panic("sched running");
80105d07:	83 ec 0c             	sub    $0xc,%esp
80105d0a:	68 cc 9a 10 80       	push   $0x80109acc
80105d0f:	e8 4c c4 ff ff       	call   80102160 <panic>
    panic("sched locks");
80105d14:	83 ec 0c             	sub    $0xc,%esp
80105d17:	68 c0 9a 10 80       	push   $0x80109ac0
80105d1c:	e8 3f c4 ff ff       	call   80102160 <panic>
80105d21:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
80105d28:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80105d2f:	00 

80105d30 <exit>:
{
80105d30:	55                   	push   %ebp
80105d31:	89 e5                	mov    %esp,%ebp
80105d33:	57                   	push   %edi
80105d34:	56                   	push   %esi
80105d35:	53                   	push   %ebx
80105d36:	83 ec 0c             	sub    $0xc,%esp
  struct proc *curproc = myproc();
80105d39:	e8 e2 fb ff ff       	call   80105920 <myproc>
  if(curproc == initproc)
80105d3e:	39 05 34 6d 11 80    	cmp    %eax,0x80116d34
80105d44:	0f 84 0d 01 00 00    	je     80105e57 <exit+0x127>
80105d4a:	89 c3                	mov    %eax,%ebx
80105d4c:	8d 70 28             	lea    0x28(%eax),%esi
80105d4f:	8d 78 68             	lea    0x68(%eax),%edi
80105d52:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
80105d58:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80105d5f:	00 
    if(curproc->ofile[fd]){
80105d60:	8b 06                	mov    (%esi),%eax
80105d62:	85 c0                	test   %eax,%eax
80105d64:	74 12                	je     80105d78 <exit+0x48>
      fileclose(curproc->ofile[fd]);
80105d66:	83 ec 0c             	sub    $0xc,%esp
80105d69:	50                   	push   %eax
80105d6a:	e8 d1 cf ff ff       	call   80102d40 <fileclose>
      curproc->ofile[fd] = 0;
80105d6f:	c7 06 00 00 00 00    	movl   $0x0,(%esi)
80105d75:	83 c4 10             	add    $0x10,%esp
  for(fd = 0; fd < NOFILE; fd++){
80105d78:	83 c6 04             	add    $0x4,%esi
80105d7b:	39 f7                	cmp    %esi,%edi
80105d7d:	75 e1                	jne    80105d60 <exit+0x30>
  begin_op();
80105d7f:	e8 1c ef ff ff       	call   80104ca0 <begin_op>
  iput(curproc->cwd);
80105d84:	83 ec 0c             	sub    $0xc,%esp
80105d87:	ff 73 68             	push   0x68(%ebx)
80105d8a:	e8 d1 d9 ff ff       	call   80103760 <iput>
  end_op();
80105d8f:	e8 7c ef ff ff       	call   80104d10 <end_op>
  curproc->cwd = 0;
80105d94:	c7 43 68 00 00 00 00 	movl   $0x0,0x68(%ebx)
  acquire(&ptable.lock);
80105d9b:	c7 04 24 00 4e 11 80 	movl   $0x80114e00,(%esp)
80105da2:	e8 19 08 00 00       	call   801065c0 <acquire>
  wakeup1(curproc->parent);
80105da7:	8b 53 14             	mov    0x14(%ebx),%edx
80105daa:	83 c4 10             	add    $0x10,%esp
static void
wakeup1(void *chan)
{
  struct proc *p;

  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++)
80105dad:	b8 34 4e 11 80       	mov    $0x80114e34,%eax
80105db2:	eb 16                	jmp    80105dca <exit+0x9a>
80105db4:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
80105db8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80105dbf:	00 
80105dc0:	83 c0 7c             	add    $0x7c,%eax
80105dc3:	3d 34 6d 11 80       	cmp    $0x80116d34,%eax
80105dc8:	74 1c                	je     80105de6 <exit+0xb6>
    if(p->state == SLEEPING && p->chan == chan)
80105dca:	83 78 0c 02          	cmpl   $0x2,0xc(%eax)
80105dce:	75 f0                	jne    80105dc0 <exit+0x90>
80105dd0:	3b 50 20             	cmp    0x20(%eax),%edx
80105dd3:	75 eb                	jne    80105dc0 <exit+0x90>
      p->state = RUNNABLE;
80105dd5:	c7 40 0c 03 00 00 00 	movl   $0x3,0xc(%eax)
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++)
80105ddc:	83 c0 7c             	add    $0x7c,%eax
80105ddf:	3d 34 6d 11 80       	cmp    $0x80116d34,%eax
80105de4:	75 e4                	jne    80105dca <exit+0x9a>
      p->parent = initproc;
80105de6:	8b 0d 34 6d 11 80    	mov    0x80116d34,%ecx
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80105dec:	ba 34 4e 11 80       	mov    $0x80114e34,%edx
80105df1:	eb 18                	jmp    80105e0b <exit+0xdb>
80105df3:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
80105df8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80105dff:	00 
80105e00:	83 c2 7c             	add    $0x7c,%edx
80105e03:	81 fa 34 6d 11 80    	cmp    $0x80116d34,%edx
80105e09:	74 33                	je     80105e3e <exit+0x10e>
    if(p->parent == curproc){
80105e0b:	39 5a 14             	cmp    %ebx,0x14(%edx)
80105e0e:	75 f0                	jne    80105e00 <exit+0xd0>
      p->parent = initproc;
80105e10:	89 4a 14             	mov    %ecx,0x14(%edx)
      if(p->state == ZOMBIE)
80105e13:	83 7a 0c 05          	cmpl   $0x5,0xc(%edx)
80105e17:	75 e7                	jne    80105e00 <exit+0xd0>
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++)
80105e19:	b8 34 4e 11 80       	mov    $0x80114e34,%eax
80105e1e:	eb 0a                	jmp    80105e2a <exit+0xfa>
80105e20:	83 c0 7c             	add    $0x7c,%eax
80105e23:	3d 34 6d 11 80       	cmp    $0x80116d34,%eax
80105e28:	74 d6                	je     80105e00 <exit+0xd0>
    if(p->state == SLEEPING && p->chan == chan)
80105e2a:	83 78 0c 02          	cmpl   $0x2,0xc(%eax)
80105e2e:	75 f0                	jne    80105e20 <exit+0xf0>
80105e30:	3b 48 20             	cmp    0x20(%eax),%ecx
80105e33:	75 eb                	jne    80105e20 <exit+0xf0>
      p->state = RUNNABLE;
80105e35:	c7 40 0c 03 00 00 00 	movl   $0x3,0xc(%eax)
80105e3c:	eb e2                	jmp    80105e20 <exit+0xf0>
  curproc->state = ZOMBIE;
80105e3e:	c7 43 0c 05 00 00 00 	movl   $0x5,0xc(%ebx)
  sched();
80105e45:	e8 26 fe ff ff       	call   80105c70 <sched>
  panic("zombie exit");
80105e4a:	83 ec 0c             	sub    $0xc,%esp
80105e4d:	68 fb 9a 10 80       	push   $0x80109afb
80105e52:	e8 09 c3 ff ff       	call   80102160 <panic>
    panic("init exiting");
80105e57:	83 ec 0c             	sub    $0xc,%esp
80105e5a:	68 ee 9a 10 80       	push   $0x80109aee
80105e5f:	e8 fc c2 ff ff       	call   80102160 <panic>
80105e64:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
80105e68:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80105e6f:	00 

80105e70 <wait>:
{
80105e70:	55                   	push   %ebp
80105e71:	89 e5                	mov    %esp,%ebp
80105e73:	56                   	push   %esi
80105e74:	53                   	push   %ebx
  pushcli();
80105e75:	e8 e6 05 00 00       	call   80106460 <pushcli>
  c = mycpu();
80105e7a:	e8 01 fa ff ff       	call   80105880 <mycpu>
  p = c->proc;
80105e7f:	8b b0 ac 00 00 00    	mov    0xac(%eax),%esi
  popcli();
80105e85:	e8 26 06 00 00       	call   801064b0 <popcli>
  acquire(&ptable.lock);
80105e8a:	83 ec 0c             	sub    $0xc,%esp
80105e8d:	68 00 4e 11 80       	push   $0x80114e00
80105e92:	e8 29 07 00 00       	call   801065c0 <acquire>
80105e97:	83 c4 10             	add    $0x10,%esp
    havekids = 0;
80105e9a:	31 c0                	xor    %eax,%eax
    for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80105e9c:	bb 34 4e 11 80       	mov    $0x80114e34,%ebx
80105ea1:	eb 18                	jmp    80105ebb <wait+0x4b>
80105ea3:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
80105ea8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80105eaf:	00 
80105eb0:	83 c3 7c             	add    $0x7c,%ebx
80105eb3:	81 fb 34 6d 11 80    	cmp    $0x80116d34,%ebx
80105eb9:	74 1b                	je     80105ed6 <wait+0x66>
      if(p->parent != curproc)
80105ebb:	39 73 14             	cmp    %esi,0x14(%ebx)
80105ebe:	75 f0                	jne    80105eb0 <wait+0x40>
      if(p->state == ZOMBIE){
80105ec0:	83 7b 0c 05          	cmpl   $0x5,0xc(%ebx)
80105ec4:	74 62                	je     80105f28 <wait+0xb8>
    for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80105ec6:	83 c3 7c             	add    $0x7c,%ebx
      havekids = 1;
80105ec9:	b8 01 00 00 00       	mov    $0x1,%eax
    for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80105ece:	81 fb 34 6d 11 80    	cmp    $0x80116d34,%ebx
80105ed4:	75 e5                	jne    80105ebb <wait+0x4b>
    if(!havekids || curproc->killed){
80105ed6:	85 c0                	test   %eax,%eax
80105ed8:	0f 84 a0 00 00 00    	je     80105f7e <wait+0x10e>
80105ede:	8b 46 24             	mov    0x24(%esi),%eax
80105ee1:	85 c0                	test   %eax,%eax
80105ee3:	0f 85 95 00 00 00    	jne    80105f7e <wait+0x10e>
  pushcli();
80105ee9:	e8 72 05 00 00       	call   80106460 <pushcli>
  c = mycpu();
80105eee:	e8 8d f9 ff ff       	call   80105880 <mycpu>
  p = c->proc;
80105ef3:	8b 98 ac 00 00 00    	mov    0xac(%eax),%ebx
  popcli();
80105ef9:	e8 b2 05 00 00       	call   801064b0 <popcli>
  if(p == 0)
80105efe:	85 db                	test   %ebx,%ebx
80105f00:	0f 84 8f 00 00 00    	je     80105f95 <wait+0x125>
  p->chan = chan;
80105f06:	89 73 20             	mov    %esi,0x20(%ebx)
  p->state = SLEEPING;
80105f09:	c7 43 0c 02 00 00 00 	movl   $0x2,0xc(%ebx)
  sched();
80105f10:	e8 5b fd ff ff       	call   80105c70 <sched>
  p->chan = 0;
80105f15:	c7 43 20 00 00 00 00 	movl   $0x0,0x20(%ebx)
}
80105f1c:	e9 79 ff ff ff       	jmp    80105e9a <wait+0x2a>
80105f21:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
        kfree(p->kstack);
80105f28:	83 ec 0c             	sub    $0xc,%esp
        pid = p->pid;
80105f2b:	8b 73 10             	mov    0x10(%ebx),%esi
        kfree(p->kstack);
80105f2e:	ff 73 08             	push   0x8(%ebx)
80105f31:	e8 4a e4 ff ff       	call   80104380 <kfree>
        p->kstack = 0;
80105f36:	c7 43 08 00 00 00 00 	movl   $0x0,0x8(%ebx)
        freevm(p->pgdir);
80105f3d:	5a                   	pop    %edx
80105f3e:	ff 73 04             	push   0x4(%ebx)
80105f41:	e8 7a 2f 00 00       	call   80108ec0 <freevm>
        p->pid = 0;
80105f46:	c7 43 10 00 00 00 00 	movl   $0x0,0x10(%ebx)
        p->parent = 0;
80105f4d:	c7 43 14 00 00 00 00 	movl   $0x0,0x14(%ebx)
        p->name[0] = 0;
80105f54:	c6 43 6c 00          	movb   $0x0,0x6c(%ebx)
        p->killed = 0;
80105f58:	c7 43 24 00 00 00 00 	movl   $0x0,0x24(%ebx)
        p->state = UNUSED;
80105f5f:	c7 43 0c 00 00 00 00 	movl   $0x0,0xc(%ebx)
        release(&ptable.lock);
80105f66:	c7 04 24 00 4e 11 80 	movl   $0x80114e00,(%esp)
80105f6d:	e8 ee 05 00 00       	call   80106560 <release>
        return pid;
80105f72:	83 c4 10             	add    $0x10,%esp
}
80105f75:	8d 65 f8             	lea    -0x8(%ebp),%esp
80105f78:	89 f0                	mov    %esi,%eax
80105f7a:	5b                   	pop    %ebx
80105f7b:	5e                   	pop    %esi
80105f7c:	5d                   	pop    %ebp
80105f7d:	c3                   	ret
      release(&ptable.lock);
80105f7e:	83 ec 0c             	sub    $0xc,%esp
      return -1;
80105f81:	be ff ff ff ff       	mov    $0xffffffff,%esi
      release(&ptable.lock);
80105f86:	68 00 4e 11 80       	push   $0x80114e00
80105f8b:	e8 d0 05 00 00       	call   80106560 <release>
      return -1;
80105f90:	83 c4 10             	add    $0x10,%esp
80105f93:	eb e0                	jmp    80105f75 <wait+0x105>
    panic("sleep");
80105f95:	83 ec 0c             	sub    $0xc,%esp
80105f98:	68 07 9b 10 80       	push   $0x80109b07
80105f9d:	e8 be c1 ff ff       	call   80102160 <panic>
80105fa2:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
80105fa8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80105faf:	00 

80105fb0 <yield>:
{
80105fb0:	55                   	push   %ebp
80105fb1:	89 e5                	mov    %esp,%ebp
80105fb3:	53                   	push   %ebx
80105fb4:	83 ec 10             	sub    $0x10,%esp
  acquire(&ptable.lock);  //DOC: yieldlock
80105fb7:	68 00 4e 11 80       	push   $0x80114e00
80105fbc:	e8 ff 05 00 00       	call   801065c0 <acquire>
  pushcli();
80105fc1:	e8 9a 04 00 00       	call   80106460 <pushcli>
  c = mycpu();
80105fc6:	e8 b5 f8 ff ff       	call   80105880 <mycpu>
  p = c->proc;
80105fcb:	8b 98 ac 00 00 00    	mov    0xac(%eax),%ebx
  popcli();
80105fd1:	e8 da 04 00 00       	call   801064b0 <popcli>
  myproc()->state = RUNNABLE;
80105fd6:	c7 43 0c 03 00 00 00 	movl   $0x3,0xc(%ebx)
  sched();
80105fdd:	e8 8e fc ff ff       	call   80105c70 <sched>
  release(&ptable.lock);
80105fe2:	c7 04 24 00 4e 11 80 	movl   $0x80114e00,(%esp)
80105fe9:	e8 72 05 00 00       	call   80106560 <release>
}
80105fee:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80105ff1:	83 c4 10             	add    $0x10,%esp
80105ff4:	c9                   	leave
80105ff5:	c3                   	ret
80105ff6:	66 90                	xchg   %ax,%ax
80105ff8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80105fff:	00 

80106000 <sleep>:
{
80106000:	55                   	push   %ebp
80106001:	89 e5                	mov    %esp,%ebp
80106003:	57                   	push   %edi
80106004:	56                   	push   %esi
80106005:	53                   	push   %ebx
80106006:	83 ec 0c             	sub    $0xc,%esp
80106009:	8b 7d 08             	mov    0x8(%ebp),%edi
8010600c:	8b 75 0c             	mov    0xc(%ebp),%esi
  pushcli();
8010600f:	e8 4c 04 00 00       	call   80106460 <pushcli>
  c = mycpu();
80106014:	e8 67 f8 ff ff       	call   80105880 <mycpu>
  p = c->proc;
80106019:	8b 98 ac 00 00 00    	mov    0xac(%eax),%ebx
  popcli();
8010601f:	e8 8c 04 00 00       	call   801064b0 <popcli>
  if(p == 0)
80106024:	85 db                	test   %ebx,%ebx
80106026:	0f 84 87 00 00 00    	je     801060b3 <sleep+0xb3>
  if(lk == 0)
8010602c:	85 f6                	test   %esi,%esi
8010602e:	74 76                	je     801060a6 <sleep+0xa6>
  if(lk != &ptable.lock){  //DOC: sleeplock0
80106030:	81 fe 00 4e 11 80    	cmp    $0x80114e00,%esi
80106036:	74 50                	je     80106088 <sleep+0x88>
    acquire(&ptable.lock);  //DOC: sleeplock1
80106038:	83 ec 0c             	sub    $0xc,%esp
8010603b:	68 00 4e 11 80       	push   $0x80114e00
80106040:	e8 7b 05 00 00       	call   801065c0 <acquire>
    release(lk);
80106045:	89 34 24             	mov    %esi,(%esp)
80106048:	e8 13 05 00 00       	call   80106560 <release>
  p->chan = chan;
8010604d:	89 7b 20             	mov    %edi,0x20(%ebx)
  p->state = SLEEPING;
80106050:	c7 43 0c 02 00 00 00 	movl   $0x2,0xc(%ebx)
  sched();
80106057:	e8 14 fc ff ff       	call   80105c70 <sched>
  p->chan = 0;
8010605c:	c7 43 20 00 00 00 00 	movl   $0x0,0x20(%ebx)
    release(&ptable.lock);
80106063:	c7 04 24 00 4e 11 80 	movl   $0x80114e00,(%esp)
8010606a:	e8 f1 04 00 00       	call   80106560 <release>
    acquire(lk);
8010606f:	83 c4 10             	add    $0x10,%esp
80106072:	89 75 08             	mov    %esi,0x8(%ebp)
}
80106075:	8d 65 f4             	lea    -0xc(%ebp),%esp
80106078:	5b                   	pop    %ebx
80106079:	5e                   	pop    %esi
8010607a:	5f                   	pop    %edi
8010607b:	5d                   	pop    %ebp
    acquire(lk);
8010607c:	e9 3f 05 00 00       	jmp    801065c0 <acquire>
80106081:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  p->chan = chan;
80106088:	89 7b 20             	mov    %edi,0x20(%ebx)
  p->state = SLEEPING;
8010608b:	c7 43 0c 02 00 00 00 	movl   $0x2,0xc(%ebx)
  sched();
80106092:	e8 d9 fb ff ff       	call   80105c70 <sched>
  p->chan = 0;
80106097:	c7 43 20 00 00 00 00 	movl   $0x0,0x20(%ebx)
}
8010609e:	8d 65 f4             	lea    -0xc(%ebp),%esp
801060a1:	5b                   	pop    %ebx
801060a2:	5e                   	pop    %esi
801060a3:	5f                   	pop    %edi
801060a4:	5d                   	pop    %ebp
801060a5:	c3                   	ret
    panic("sleep without lk");
801060a6:	83 ec 0c             	sub    $0xc,%esp
801060a9:	68 0d 9b 10 80       	push   $0x80109b0d
801060ae:	e8 ad c0 ff ff       	call   80102160 <panic>
    panic("sleep");
801060b3:	83 ec 0c             	sub    $0xc,%esp
801060b6:	68 07 9b 10 80       	push   $0x80109b07
801060bb:	e8 a0 c0 ff ff       	call   80102160 <panic>

801060c0 <wakeup>:
}

// Wake up all processes sleeping on chan.
void
wakeup(void *chan)
{
801060c0:	55                   	push   %ebp
801060c1:	89 e5                	mov    %esp,%ebp
801060c3:	53                   	push   %ebx
801060c4:	83 ec 10             	sub    $0x10,%esp
801060c7:	8b 5d 08             	mov    0x8(%ebp),%ebx
  acquire(&ptable.lock);
801060ca:	68 00 4e 11 80       	push   $0x80114e00
801060cf:	e8 ec 04 00 00       	call   801065c0 <acquire>
801060d4:	83 c4 10             	add    $0x10,%esp
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++)
801060d7:	b8 34 4e 11 80       	mov    $0x80114e34,%eax
801060dc:	eb 0c                	jmp    801060ea <wakeup+0x2a>
801060de:	66 90                	xchg   %ax,%ax
801060e0:	83 c0 7c             	add    $0x7c,%eax
801060e3:	3d 34 6d 11 80       	cmp    $0x80116d34,%eax
801060e8:	74 1c                	je     80106106 <wakeup+0x46>
    if(p->state == SLEEPING && p->chan == chan)
801060ea:	83 78 0c 02          	cmpl   $0x2,0xc(%eax)
801060ee:	75 f0                	jne    801060e0 <wakeup+0x20>
801060f0:	3b 58 20             	cmp    0x20(%eax),%ebx
801060f3:	75 eb                	jne    801060e0 <wakeup+0x20>
      p->state = RUNNABLE;
801060f5:	c7 40 0c 03 00 00 00 	movl   $0x3,0xc(%eax)
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++)
801060fc:	83 c0 7c             	add    $0x7c,%eax
801060ff:	3d 34 6d 11 80       	cmp    $0x80116d34,%eax
80106104:	75 e4                	jne    801060ea <wakeup+0x2a>
  wakeup1(chan);
  release(&ptable.lock);
80106106:	c7 45 08 00 4e 11 80 	movl   $0x80114e00,0x8(%ebp)
}
8010610d:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80106110:	c9                   	leave
  release(&ptable.lock);
80106111:	e9 4a 04 00 00       	jmp    80106560 <release>
80106116:	66 90                	xchg   %ax,%ax
80106118:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010611f:	00 

80106120 <kill>:
// Kill the process with the given pid.
// Process won't exit until it returns
// to user space (see trap in trap.c).
int
kill(int pid)
{
80106120:	55                   	push   %ebp
80106121:	89 e5                	mov    %esp,%ebp
80106123:	53                   	push   %ebx
80106124:	83 ec 10             	sub    $0x10,%esp
80106127:	8b 5d 08             	mov    0x8(%ebp),%ebx
  struct proc *p;

  acquire(&ptable.lock);
8010612a:	68 00 4e 11 80       	push   $0x80114e00
8010612f:	e8 8c 04 00 00       	call   801065c0 <acquire>
80106134:	83 c4 10             	add    $0x10,%esp
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80106137:	b8 34 4e 11 80       	mov    $0x80114e34,%eax
8010613c:	eb 0c                	jmp    8010614a <kill+0x2a>
8010613e:	66 90                	xchg   %ax,%ax
80106140:	83 c0 7c             	add    $0x7c,%eax
80106143:	3d 34 6d 11 80       	cmp    $0x80116d34,%eax
80106148:	74 36                	je     80106180 <kill+0x60>
    if(p->pid == pid){
8010614a:	39 58 10             	cmp    %ebx,0x10(%eax)
8010614d:	75 f1                	jne    80106140 <kill+0x20>
      p->killed = 1;
8010614f:	c7 40 24 01 00 00 00 	movl   $0x1,0x24(%eax)
      // Wake process from sleep if necessary.
      if(p->state == SLEEPING)
80106156:	83 78 0c 02          	cmpl   $0x2,0xc(%eax)
8010615a:	75 07                	jne    80106163 <kill+0x43>
        p->state = RUNNABLE;
8010615c:	c7 40 0c 03 00 00 00 	movl   $0x3,0xc(%eax)
      release(&ptable.lock);
80106163:	83 ec 0c             	sub    $0xc,%esp
80106166:	68 00 4e 11 80       	push   $0x80114e00
8010616b:	e8 f0 03 00 00       	call   80106560 <release>
      return 0;
    }
  }
  release(&ptable.lock);
  return -1;
}
80106170:	8b 5d fc             	mov    -0x4(%ebp),%ebx
      return 0;
80106173:	83 c4 10             	add    $0x10,%esp
80106176:	31 c0                	xor    %eax,%eax
}
80106178:	c9                   	leave
80106179:	c3                   	ret
8010617a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  release(&ptable.lock);
80106180:	83 ec 0c             	sub    $0xc,%esp
80106183:	68 00 4e 11 80       	push   $0x80114e00
80106188:	e8 d3 03 00 00       	call   80106560 <release>
}
8010618d:	8b 5d fc             	mov    -0x4(%ebp),%ebx
  return -1;
80106190:	83 c4 10             	add    $0x10,%esp
80106193:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
80106198:	c9                   	leave
80106199:	c3                   	ret
8010619a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi

801061a0 <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
801061a0:	55                   	push   %ebp
801061a1:	89 e5                	mov    %esp,%ebp
801061a3:	57                   	push   %edi
801061a4:	56                   	push   %esi
      state = states[p->state];
    else
      state = "???";
    cprintf("%d %s %s", p->pid, state, p->name);
    if(p->state == SLEEPING){
      getcallerpcs((uint*)p->context->ebp+2, pc);
801061a5:	8d 75 c0             	lea    -0x40(%ebp),%esi
{
801061a8:	53                   	push   %ebx
801061a9:	bb a0 4e 11 80       	mov    $0x80114ea0,%ebx
801061ae:	83 ec 3c             	sub    $0x3c,%esp
801061b1:	eb 24                	jmp    801061d7 <procdump+0x37>
801061b3:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
      for(i=0; i<10 && pc[i] != 0; i++)
        cprintf(" %p", pc[i]);
    }
    cprintf("\n");
801061b8:	83 ec 0c             	sub    $0xc,%esp
801061bb:	68 9d 95 10 80       	push   $0x8010959d
801061c0:	e8 cb c2 ff ff       	call   80102490 <cprintf>
801061c5:	83 c4 10             	add    $0x10,%esp
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
801061c8:	83 c3 7c             	add    $0x7c,%ebx
801061cb:	81 fb a0 6d 11 80    	cmp    $0x80116da0,%ebx
801061d1:	0f 84 89 00 00 00    	je     80106260 <procdump+0xc0>
    if(p->state == UNUSED)
801061d7:	8b 43 a0             	mov    -0x60(%ebx),%eax
801061da:	85 c0                	test   %eax,%eax
801061dc:	74 ea                	je     801061c8 <procdump+0x28>
      state = "???";
801061de:	ba 1e 9b 10 80       	mov    $0x80109b1e,%edx
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
801061e3:	83 f8 05             	cmp    $0x5,%eax
801061e6:	77 11                	ja     801061f9 <procdump+0x59>
801061e8:	8b 14 85 40 aa 10 80 	mov    -0x7fef55c0(,%eax,4),%edx
      state = "???";
801061ef:	b8 1e 9b 10 80       	mov    $0x80109b1e,%eax
801061f4:	85 d2                	test   %edx,%edx
801061f6:	0f 44 d0             	cmove  %eax,%edx
    cprintf("%d %s %s", p->pid, state, p->name);
801061f9:	53                   	push   %ebx
801061fa:	52                   	push   %edx
801061fb:	ff 73 a4             	push   -0x5c(%ebx)
801061fe:	68 22 9b 10 80       	push   $0x80109b22
80106203:	e8 88 c2 ff ff       	call   80102490 <cprintf>
    if(p->state == SLEEPING){
80106208:	83 c4 10             	add    $0x10,%esp
8010620b:	83 7b a0 02          	cmpl   $0x2,-0x60(%ebx)
8010620f:	75 a7                	jne    801061b8 <procdump+0x18>
      getcallerpcs((uint*)p->context->ebp+2, pc);
80106211:	83 ec 08             	sub    $0x8,%esp
80106214:	89 f7                	mov    %esi,%edi
80106216:	56                   	push   %esi
80106217:	8b 43 b0             	mov    -0x50(%ebx),%eax
8010621a:	8b 40 0c             	mov    0xc(%eax),%eax
8010621d:	83 c0 08             	add    $0x8,%eax
80106220:	50                   	push   %eax
80106221:	e8 9a 01 00 00       	call   801063c0 <getcallerpcs>
      for(i=0; i<10 && pc[i] != 0; i++)
80106226:	83 c4 10             	add    $0x10,%esp
80106229:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
80106230:	8b 07                	mov    (%edi),%eax
80106232:	85 c0                	test   %eax,%eax
80106234:	74 82                	je     801061b8 <procdump+0x18>
        cprintf(" %p", pc[i]);
80106236:	83 ec 08             	sub    $0x8,%esp
      for(i=0; i<10 && pc[i] != 0; i++)
80106239:	83 c7 04             	add    $0x4,%edi
        cprintf(" %p", pc[i]);
8010623c:	50                   	push   %eax
8010623d:	68 5e 98 10 80       	push   $0x8010985e
80106242:	e8 49 c2 ff ff       	call   80102490 <cprintf>
      for(i=0; i<10 && pc[i] != 0; i++)
80106247:	8d 45 e8             	lea    -0x18(%ebp),%eax
8010624a:	83 c4 10             	add    $0x10,%esp
8010624d:	39 c7                	cmp    %eax,%edi
8010624f:	75 df                	jne    80106230 <procdump+0x90>
80106251:	e9 62 ff ff ff       	jmp    801061b8 <procdump+0x18>
80106256:	66 90                	xchg   %ax,%ax
80106258:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010625f:	00 
  }
}
80106260:	8d 65 f4             	lea    -0xc(%ebp),%esp
80106263:	5b                   	pop    %ebx
80106264:	5e                   	pop    %esi
80106265:	5f                   	pop    %edi
80106266:	5d                   	pop    %ebp
80106267:	c3                   	ret
80106268:	66 90                	xchg   %ax,%ax
8010626a:	66 90                	xchg   %ax,%ax
8010626c:	66 90                	xchg   %ax,%ax
8010626e:	66 90                	xchg   %ax,%ax

80106270 <initsleeplock>:
#include "spinlock.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
80106270:	55                   	push   %ebp
80106271:	89 e5                	mov    %esp,%ebp
80106273:	53                   	push   %ebx
80106274:	83 ec 0c             	sub    $0xc,%esp
80106277:	8b 5d 08             	mov    0x8(%ebp),%ebx
  initlock(&lk->lk, "sleep lock");
8010627a:	68 55 9b 10 80       	push   $0x80109b55
8010627f:	8d 43 04             	lea    0x4(%ebx),%eax
80106282:	50                   	push   %eax
80106283:	e8 18 01 00 00       	call   801063a0 <initlock>
  lk->name = name;
80106288:	8b 45 0c             	mov    0xc(%ebp),%eax
  lk->locked = 0;
8010628b:	c7 03 00 00 00 00    	movl   $0x0,(%ebx)
  lk->pid = 0;
}
80106291:	83 c4 10             	add    $0x10,%esp
  lk->pid = 0;
80106294:	c7 43 3c 00 00 00 00 	movl   $0x0,0x3c(%ebx)
  lk->name = name;
8010629b:	89 43 38             	mov    %eax,0x38(%ebx)
}
8010629e:	8b 5d fc             	mov    -0x4(%ebp),%ebx
801062a1:	c9                   	leave
801062a2:	c3                   	ret
801062a3:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
801062a8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801062af:	00 

801062b0 <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
801062b0:	55                   	push   %ebp
801062b1:	89 e5                	mov    %esp,%ebp
801062b3:	56                   	push   %esi
801062b4:	53                   	push   %ebx
801062b5:	8b 5d 08             	mov    0x8(%ebp),%ebx
  acquire(&lk->lk);
801062b8:	8d 73 04             	lea    0x4(%ebx),%esi
801062bb:	83 ec 0c             	sub    $0xc,%esp
801062be:	56                   	push   %esi
801062bf:	e8 fc 02 00 00       	call   801065c0 <acquire>
  while (lk->locked) {
801062c4:	8b 13                	mov    (%ebx),%edx
801062c6:	83 c4 10             	add    $0x10,%esp
801062c9:	85 d2                	test   %edx,%edx
801062cb:	74 16                	je     801062e3 <acquiresleep+0x33>
801062cd:	8d 76 00             	lea    0x0(%esi),%esi
    sleep(lk, &lk->lk);
801062d0:	83 ec 08             	sub    $0x8,%esp
801062d3:	56                   	push   %esi
801062d4:	53                   	push   %ebx
801062d5:	e8 26 fd ff ff       	call   80106000 <sleep>
  while (lk->locked) {
801062da:	8b 03                	mov    (%ebx),%eax
801062dc:	83 c4 10             	add    $0x10,%esp
801062df:	85 c0                	test   %eax,%eax
801062e1:	75 ed                	jne    801062d0 <acquiresleep+0x20>
  }
  lk->locked = 1;
801062e3:	c7 03 01 00 00 00    	movl   $0x1,(%ebx)
  lk->pid = myproc()->pid;
801062e9:	e8 32 f6 ff ff       	call   80105920 <myproc>
801062ee:	8b 40 10             	mov    0x10(%eax),%eax
801062f1:	89 43 3c             	mov    %eax,0x3c(%ebx)
  release(&lk->lk);
801062f4:	89 75 08             	mov    %esi,0x8(%ebp)
}
801062f7:	8d 65 f8             	lea    -0x8(%ebp),%esp
801062fa:	5b                   	pop    %ebx
801062fb:	5e                   	pop    %esi
801062fc:	5d                   	pop    %ebp
  release(&lk->lk);
801062fd:	e9 5e 02 00 00       	jmp    80106560 <release>
80106302:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
80106308:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010630f:	00 

80106310 <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
80106310:	55                   	push   %ebp
80106311:	89 e5                	mov    %esp,%ebp
80106313:	56                   	push   %esi
80106314:	53                   	push   %ebx
80106315:	8b 5d 08             	mov    0x8(%ebp),%ebx
  acquire(&lk->lk);
80106318:	8d 73 04             	lea    0x4(%ebx),%esi
8010631b:	83 ec 0c             	sub    $0xc,%esp
8010631e:	56                   	push   %esi
8010631f:	e8 9c 02 00 00       	call   801065c0 <acquire>
  lk->locked = 0;
80106324:	c7 03 00 00 00 00    	movl   $0x0,(%ebx)
  lk->pid = 0;
8010632a:	c7 43 3c 00 00 00 00 	movl   $0x0,0x3c(%ebx)
  wakeup(lk);
80106331:	89 1c 24             	mov    %ebx,(%esp)
80106334:	e8 87 fd ff ff       	call   801060c0 <wakeup>
  release(&lk->lk);
80106339:	83 c4 10             	add    $0x10,%esp
8010633c:	89 75 08             	mov    %esi,0x8(%ebp)
}
8010633f:	8d 65 f8             	lea    -0x8(%ebp),%esp
80106342:	5b                   	pop    %ebx
80106343:	5e                   	pop    %esi
80106344:	5d                   	pop    %ebp
  release(&lk->lk);
80106345:	e9 16 02 00 00       	jmp    80106560 <release>
8010634a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi

80106350 <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
80106350:	55                   	push   %ebp
80106351:	89 e5                	mov    %esp,%ebp
80106353:	57                   	push   %edi
80106354:	31 ff                	xor    %edi,%edi
80106356:	56                   	push   %esi
80106357:	53                   	push   %ebx
80106358:	83 ec 18             	sub    $0x18,%esp
8010635b:	8b 5d 08             	mov    0x8(%ebp),%ebx
  int r;
  
  acquire(&lk->lk);
8010635e:	8d 73 04             	lea    0x4(%ebx),%esi
80106361:	56                   	push   %esi
80106362:	e8 59 02 00 00       	call   801065c0 <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
80106367:	8b 03                	mov    (%ebx),%eax
80106369:	83 c4 10             	add    $0x10,%esp
8010636c:	85 c0                	test   %eax,%eax
8010636e:	75 18                	jne    80106388 <holdingsleep+0x38>
  release(&lk->lk);
80106370:	83 ec 0c             	sub    $0xc,%esp
80106373:	56                   	push   %esi
80106374:	e8 e7 01 00 00       	call   80106560 <release>
  return r;
}
80106379:	8d 65 f4             	lea    -0xc(%ebp),%esp
8010637c:	89 f8                	mov    %edi,%eax
8010637e:	5b                   	pop    %ebx
8010637f:	5e                   	pop    %esi
80106380:	5f                   	pop    %edi
80106381:	5d                   	pop    %ebp
80106382:	c3                   	ret
80106383:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  r = lk->locked && (lk->pid == myproc()->pid);
80106388:	8b 5b 3c             	mov    0x3c(%ebx),%ebx
8010638b:	e8 90 f5 ff ff       	call   80105920 <myproc>
80106390:	39 58 10             	cmp    %ebx,0x10(%eax)
80106393:	0f 94 c0             	sete   %al
80106396:	0f b6 c0             	movzbl %al,%eax
80106399:	89 c7                	mov    %eax,%edi
8010639b:	eb d3                	jmp    80106370 <holdingsleep+0x20>
8010639d:	66 90                	xchg   %ax,%ax
8010639f:	90                   	nop

801063a0 <initlock>:
#include "proc.h"
#include "spinlock.h"

void
initlock(struct spinlock *lk, char *name)
{
801063a0:	55                   	push   %ebp
801063a1:	89 e5                	mov    %esp,%ebp
801063a3:	8b 45 08             	mov    0x8(%ebp),%eax
  lk->name = name;
801063a6:	8b 55 0c             	mov    0xc(%ebp),%edx
  lk->locked = 0;
801063a9:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  lk->name = name;
801063af:	89 50 04             	mov    %edx,0x4(%eax)
  lk->cpu = 0;
801063b2:	c7 40 08 00 00 00 00 	movl   $0x0,0x8(%eax)
}
801063b9:	5d                   	pop    %ebp
801063ba:	c3                   	ret
801063bb:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi

801063c0 <getcallerpcs>:
}

// Record the current call stack in pcs[] by following the %ebp chain.
void
getcallerpcs(void *v, uint pcs[])
{
801063c0:	55                   	push   %ebp
  uint *ebp;
  int i;

  ebp = (uint*)v - 2;
  for(i = 0; i < 10; i++){
801063c1:	31 d2                	xor    %edx,%edx
{
801063c3:	89 e5                	mov    %esp,%ebp
801063c5:	53                   	push   %ebx
  ebp = (uint*)v - 2;
801063c6:	8b 45 08             	mov    0x8(%ebp),%eax
{
801063c9:	8b 4d 0c             	mov    0xc(%ebp),%ecx
  ebp = (uint*)v - 2;
801063cc:	83 e8 08             	sub    $0x8,%eax
  for(i = 0; i < 10; i++){
801063cf:	90                   	nop
801063d0:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801063d7:	00 
801063d8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801063df:	00 
    if(ebp == 0 || ebp < (uint*)KERNBASE || ebp == (uint*)0xffffffff)
801063e0:	8d 98 00 00 00 80    	lea    -0x80000000(%eax),%ebx
801063e6:	81 fb fe ff ff 7f    	cmp    $0x7ffffffe,%ebx
801063ec:	77 1a                	ja     80106408 <getcallerpcs+0x48>
      break;
    pcs[i] = ebp[1];     // saved %eip
801063ee:	8b 58 04             	mov    0x4(%eax),%ebx
801063f1:	89 1c 91             	mov    %ebx,(%ecx,%edx,4)
  for(i = 0; i < 10; i++){
801063f4:	83 c2 01             	add    $0x1,%edx
    ebp = (uint*)ebp[0]; // saved %ebp
801063f7:	8b 00                	mov    (%eax),%eax
  for(i = 0; i < 10; i++){
801063f9:	83 fa 0a             	cmp    $0xa,%edx
801063fc:	75 e2                	jne    801063e0 <getcallerpcs+0x20>
  }
  for(; i < 10; i++)
    pcs[i] = 0;
}
801063fe:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80106401:	c9                   	leave
80106402:	c3                   	ret
80106403:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  for(; i < 10; i++)
80106408:	8d 04 91             	lea    (%ecx,%edx,4),%eax
8010640b:	83 c1 28             	add    $0x28,%ecx
8010640e:	89 ca                	mov    %ecx,%edx
80106410:	29 c2                	sub    %eax,%edx
80106412:	83 e2 04             	and    $0x4,%edx
80106415:	74 29                	je     80106440 <getcallerpcs+0x80>
    pcs[i] = 0;
80106417:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  for(; i < 10; i++)
8010641d:	83 c0 04             	add    $0x4,%eax
80106420:	39 c8                	cmp    %ecx,%eax
80106422:	74 da                	je     801063fe <getcallerpcs+0x3e>
80106424:	eb 1a                	jmp    80106440 <getcallerpcs+0x80>
80106426:	66 90                	xchg   %ax,%ax
80106428:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010642f:	00 
80106430:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80106437:	00 
80106438:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010643f:	00 
    pcs[i] = 0;
80106440:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  for(; i < 10; i++)
80106446:	83 c0 08             	add    $0x8,%eax
    pcs[i] = 0;
80106449:	c7 40 fc 00 00 00 00 	movl   $0x0,-0x4(%eax)
  for(; i < 10; i++)
80106450:	39 c8                	cmp    %ecx,%eax
80106452:	75 ec                	jne    80106440 <getcallerpcs+0x80>
80106454:	eb a8                	jmp    801063fe <getcallerpcs+0x3e>
80106456:	66 90                	xchg   %ax,%ax
80106458:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010645f:	00 

80106460 <pushcli>:
// it takes two popcli to undo two pushcli.  Also, if interrupts
// are off, then pushcli, popcli leaves them off.

void
pushcli(void)
{
80106460:	55                   	push   %ebp
80106461:	89 e5                	mov    %esp,%ebp
80106463:	53                   	push   %ebx
80106464:	83 ec 04             	sub    $0x4,%esp
80106467:	9c                   	pushf
80106468:	5b                   	pop    %ebx
  asm volatile("cli");
80106469:	fa                   	cli
  int eflags;

  eflags = readeflags();
  cli();
  if(mycpu()->ncli == 0)
8010646a:	e8 11 f4 ff ff       	call   80105880 <mycpu>
8010646f:	8b 80 a4 00 00 00    	mov    0xa4(%eax),%eax
80106475:	85 c0                	test   %eax,%eax
80106477:	74 17                	je     80106490 <pushcli+0x30>
    mycpu()->intena = eflags & FL_IF;
  mycpu()->ncli += 1;
80106479:	e8 02 f4 ff ff       	call   80105880 <mycpu>
8010647e:	83 80 a4 00 00 00 01 	addl   $0x1,0xa4(%eax)
}
80106485:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80106488:	c9                   	leave
80106489:	c3                   	ret
8010648a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
    mycpu()->intena = eflags & FL_IF;
80106490:	e8 eb f3 ff ff       	call   80105880 <mycpu>
80106495:	81 e3 00 02 00 00    	and    $0x200,%ebx
8010649b:	89 98 a8 00 00 00    	mov    %ebx,0xa8(%eax)
801064a1:	eb d6                	jmp    80106479 <pushcli+0x19>
801064a3:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
801064a8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801064af:	00 

801064b0 <popcli>:

void
popcli(void)
{
801064b0:	55                   	push   %ebp
801064b1:	89 e5                	mov    %esp,%ebp
801064b3:	83 ec 08             	sub    $0x8,%esp
  asm volatile("pushfl; popl %0" : "=r" (eflags));
801064b6:	9c                   	pushf
801064b7:	58                   	pop    %eax
  if(readeflags()&FL_IF)
801064b8:	f6 c4 02             	test   $0x2,%ah
801064bb:	75 35                	jne    801064f2 <popcli+0x42>
    panic("popcli - interruptible");
  if(--mycpu()->ncli < 0)
801064bd:	e8 be f3 ff ff       	call   80105880 <mycpu>
801064c2:	83 a8 a4 00 00 00 01 	subl   $0x1,0xa4(%eax)
801064c9:	78 34                	js     801064ff <popcli+0x4f>
    panic("popcli");
  if(mycpu()->ncli == 0 && mycpu()->intena)
801064cb:	e8 b0 f3 ff ff       	call   80105880 <mycpu>
801064d0:	8b 90 a4 00 00 00    	mov    0xa4(%eax),%edx
801064d6:	85 d2                	test   %edx,%edx
801064d8:	74 06                	je     801064e0 <popcli+0x30>
    sti();
}
801064da:	c9                   	leave
801064db:	c3                   	ret
801064dc:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  if(mycpu()->ncli == 0 && mycpu()->intena)
801064e0:	e8 9b f3 ff ff       	call   80105880 <mycpu>
801064e5:	8b 80 a8 00 00 00    	mov    0xa8(%eax),%eax
801064eb:	85 c0                	test   %eax,%eax
801064ed:	74 eb                	je     801064da <popcli+0x2a>
  asm volatile("sti");
801064ef:	fb                   	sti
}
801064f0:	c9                   	leave
801064f1:	c3                   	ret
    panic("popcli - interruptible");
801064f2:	83 ec 0c             	sub    $0xc,%esp
801064f5:	68 60 9b 10 80       	push   $0x80109b60
801064fa:	e8 61 bc ff ff       	call   80102160 <panic>
    panic("popcli");
801064ff:	83 ec 0c             	sub    $0xc,%esp
80106502:	68 77 9b 10 80       	push   $0x80109b77
80106507:	e8 54 bc ff ff       	call   80102160 <panic>
8010650c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi

80106510 <holding>:
{
80106510:	55                   	push   %ebp
80106511:	89 e5                	mov    %esp,%ebp
80106513:	53                   	push   %ebx
80106514:	31 db                	xor    %ebx,%ebx
80106516:	83 ec 04             	sub    $0x4,%esp
  pushcli();
80106519:	e8 42 ff ff ff       	call   80106460 <pushcli>
  r = lock->locked && lock->cpu == mycpu();
8010651e:	8b 45 08             	mov    0x8(%ebp),%eax
80106521:	8b 10                	mov    (%eax),%edx
80106523:	85 d2                	test   %edx,%edx
80106525:	75 11                	jne    80106538 <holding+0x28>
  popcli();
80106527:	e8 84 ff ff ff       	call   801064b0 <popcli>
}
8010652c:	89 d8                	mov    %ebx,%eax
8010652e:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80106531:	c9                   	leave
80106532:	c3                   	ret
80106533:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  r = lock->locked && lock->cpu == mycpu();
80106538:	8b 58 08             	mov    0x8(%eax),%ebx
8010653b:	e8 40 f3 ff ff       	call   80105880 <mycpu>
80106540:	39 c3                	cmp    %eax,%ebx
80106542:	0f 94 c3             	sete   %bl
  popcli();
80106545:	e8 66 ff ff ff       	call   801064b0 <popcli>
  r = lock->locked && lock->cpu == mycpu();
8010654a:	0f b6 db             	movzbl %bl,%ebx
}
8010654d:	89 d8                	mov    %ebx,%eax
8010654f:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80106552:	c9                   	leave
80106553:	c3                   	ret
80106554:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
80106558:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010655f:	00 

80106560 <release>:
{
80106560:	55                   	push   %ebp
80106561:	89 e5                	mov    %esp,%ebp
80106563:	56                   	push   %esi
80106564:	53                   	push   %ebx
80106565:	8b 5d 08             	mov    0x8(%ebp),%ebx
  pushcli();
80106568:	e8 f3 fe ff ff       	call   80106460 <pushcli>
  r = lock->locked && lock->cpu == mycpu();
8010656d:	8b 03                	mov    (%ebx),%eax
8010656f:	85 c0                	test   %eax,%eax
80106571:	75 15                	jne    80106588 <release+0x28>
  popcli();
80106573:	e8 38 ff ff ff       	call   801064b0 <popcli>
    panic("release");
80106578:	83 ec 0c             	sub    $0xc,%esp
8010657b:	68 7e 9b 10 80       	push   $0x80109b7e
80106580:	e8 db bb ff ff       	call   80102160 <panic>
80106585:	8d 76 00             	lea    0x0(%esi),%esi
  r = lock->locked && lock->cpu == mycpu();
80106588:	8b 73 08             	mov    0x8(%ebx),%esi
8010658b:	e8 f0 f2 ff ff       	call   80105880 <mycpu>
80106590:	39 c6                	cmp    %eax,%esi
80106592:	75 df                	jne    80106573 <release+0x13>
  popcli();
80106594:	e8 17 ff ff ff       	call   801064b0 <popcli>
  lk->pcs[0] = 0;
80106599:	c7 43 0c 00 00 00 00 	movl   $0x0,0xc(%ebx)
  lk->cpu = 0;
801065a0:	c7 43 08 00 00 00 00 	movl   $0x0,0x8(%ebx)
  __sync_synchronize();
801065a7:	f0 83 0c 24 00       	lock orl $0x0,(%esp)
  asm volatile("movl $0, %0" : "+m" (lk->locked) : );
801065ac:	c7 03 00 00 00 00    	movl   $0x0,(%ebx)
}
801065b2:	8d 65 f8             	lea    -0x8(%ebp),%esp
801065b5:	5b                   	pop    %ebx
801065b6:	5e                   	pop    %esi
801065b7:	5d                   	pop    %ebp
  popcli();
801065b8:	e9 f3 fe ff ff       	jmp    801064b0 <popcli>
801065bd:	8d 76 00             	lea    0x0(%esi),%esi

801065c0 <acquire>:
{
801065c0:	55                   	push   %ebp
801065c1:	89 e5                	mov    %esp,%ebp
801065c3:	56                   	push   %esi
801065c4:	53                   	push   %ebx
  pushcli(); // disable interrupts to avoid deadlock.
801065c5:	e8 96 fe ff ff       	call   80106460 <pushcli>
  if(holding(lk))
801065ca:	8b 5d 08             	mov    0x8(%ebp),%ebx
  pushcli();
801065cd:	e8 8e fe ff ff       	call   80106460 <pushcli>
  r = lock->locked && lock->cpu == mycpu();
801065d2:	8b 03                	mov    (%ebx),%eax
801065d4:	85 c0                	test   %eax,%eax
801065d6:	0f 85 c4 00 00 00    	jne    801066a0 <acquire+0xe0>
  popcli();
801065dc:	e8 cf fe ff ff       	call   801064b0 <popcli>
  asm volatile("lock; xchgl %0, %1" :
801065e1:	b8 01 00 00 00       	mov    $0x1,%eax
801065e6:	f0 87 03             	lock xchg %eax,(%ebx)
               "+m" (*addr), "=a" (result) :
               "1" (newval) :
               "cc");
  return result;
801065e9:	8b 55 08             	mov    0x8(%ebp),%edx
  while(xchg(&lk->locked, 1) != 0)
801065ec:	85 c0                	test   %eax,%eax
801065ee:	74 0c                	je     801065fc <acquire+0x3c>
  asm volatile("lock; xchgl %0, %1" :
801065f0:	b8 01 00 00 00       	mov    $0x1,%eax
801065f5:	f0 87 02             	lock xchg %eax,(%edx)
801065f8:	85 c0                	test   %eax,%eax
801065fa:	75 f4                	jne    801065f0 <acquire+0x30>
  __sync_synchronize();
801065fc:	f0 83 0c 24 00       	lock orl $0x0,(%esp)
  lk->cpu = mycpu();
80106601:	8b 5d 08             	mov    0x8(%ebp),%ebx
80106604:	e8 77 f2 ff ff       	call   80105880 <mycpu>
  ebp = (uint*)v - 2;
80106609:	89 ea                	mov    %ebp,%edx
  lk->cpu = mycpu();
8010660b:	89 43 08             	mov    %eax,0x8(%ebx)
  for(i = 0; i < 10; i++){
8010660e:	31 c0                	xor    %eax,%eax
80106610:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80106617:	00 
80106618:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010661f:	00 
    if(ebp == 0 || ebp < (uint*)KERNBASE || ebp == (uint*)0xffffffff)
80106620:	8d 8a 00 00 00 80    	lea    -0x80000000(%edx),%ecx
80106626:	81 f9 fe ff ff 7f    	cmp    $0x7ffffffe,%ecx
8010662c:	77 22                	ja     80106650 <acquire+0x90>
    pcs[i] = ebp[1];     // saved %eip
8010662e:	8b 4a 04             	mov    0x4(%edx),%ecx
80106631:	89 4c 83 0c          	mov    %ecx,0xc(%ebx,%eax,4)
  for(i = 0; i < 10; i++){
80106635:	83 c0 01             	add    $0x1,%eax
    ebp = (uint*)ebp[0]; // saved %ebp
80106638:	8b 12                	mov    (%edx),%edx
  for(i = 0; i < 10; i++){
8010663a:	83 f8 0a             	cmp    $0xa,%eax
8010663d:	75 e1                	jne    80106620 <acquire+0x60>
}
8010663f:	8d 65 f8             	lea    -0x8(%ebp),%esp
80106642:	5b                   	pop    %ebx
80106643:	5e                   	pop    %esi
80106644:	5d                   	pop    %ebp
80106645:	c3                   	ret
80106646:	66 90                	xchg   %ax,%ax
80106648:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010664f:	00 
  for(; i < 10; i++)
80106650:	8d 44 83 0c          	lea    0xc(%ebx,%eax,4),%eax
80106654:	83 c3 34             	add    $0x34,%ebx
80106657:	89 da                	mov    %ebx,%edx
80106659:	29 c2                	sub    %eax,%edx
8010665b:	83 e2 04             	and    $0x4,%edx
8010665e:	74 20                	je     80106680 <acquire+0xc0>
    pcs[i] = 0;
80106660:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  for(; i < 10; i++)
80106666:	83 c0 04             	add    $0x4,%eax
80106669:	39 d8                	cmp    %ebx,%eax
8010666b:	74 d2                	je     8010663f <acquire+0x7f>
8010666d:	8d 76 00             	lea    0x0(%esi),%esi
80106670:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80106677:	00 
80106678:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010667f:	00 
    pcs[i] = 0;
80106680:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  for(; i < 10; i++)
80106686:	83 c0 08             	add    $0x8,%eax
    pcs[i] = 0;
80106689:	c7 40 fc 00 00 00 00 	movl   $0x0,-0x4(%eax)
  for(; i < 10; i++)
80106690:	39 d8                	cmp    %ebx,%eax
80106692:	75 ec                	jne    80106680 <acquire+0xc0>
80106694:	eb a9                	jmp    8010663f <acquire+0x7f>
80106696:	66 90                	xchg   %ax,%ax
80106698:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010669f:	00 
  r = lock->locked && lock->cpu == mycpu();
801066a0:	8b 73 08             	mov    0x8(%ebx),%esi
801066a3:	e8 d8 f1 ff ff       	call   80105880 <mycpu>
801066a8:	39 c6                	cmp    %eax,%esi
801066aa:	0f 85 2c ff ff ff    	jne    801065dc <acquire+0x1c>
  popcli();
801066b0:	e8 fb fd ff ff       	call   801064b0 <popcli>
    panic("acquire");
801066b5:	83 ec 0c             	sub    $0xc,%esp
801066b8:	68 86 9b 10 80       	push   $0x80109b86
801066bd:	e8 9e ba ff ff       	call   80102160 <panic>
801066c2:	66 90                	xchg   %ax,%ax
801066c4:	66 90                	xchg   %ax,%ax
801066c6:	66 90                	xchg   %ax,%ax
801066c8:	66 90                	xchg   %ax,%ax
801066ca:	66 90                	xchg   %ax,%ax
801066cc:	66 90                	xchg   %ax,%ax
801066ce:	66 90                	xchg   %ax,%ax
801066d0:	66 90                	xchg   %ax,%ax
801066d2:	66 90                	xchg   %ax,%ax
801066d4:	66 90                	xchg   %ax,%ax
801066d6:	66 90                	xchg   %ax,%ax
801066d8:	66 90                	xchg   %ax,%ax
801066da:	66 90                	xchg   %ax,%ax
801066dc:	66 90                	xchg   %ax,%ax
801066de:	66 90                	xchg   %ax,%ax

801066e0 <memset>:
#include "types.h"
#include "x86.h"

void*
memset(void *dst, int c, uint n)
{
801066e0:	55                   	push   %ebp
801066e1:	89 e5                	mov    %esp,%ebp
801066e3:	57                   	push   %edi
801066e4:	8b 55 08             	mov    0x8(%ebp),%edx
801066e7:	8b 4d 10             	mov    0x10(%ebp),%ecx
  if ((int)dst%4 == 0 && n%4 == 0){
801066ea:	89 d0                	mov    %edx,%eax
801066ec:	09 c8                	or     %ecx,%eax
801066ee:	a8 03                	test   $0x3,%al
801066f0:	75 1e                	jne    80106710 <memset+0x30>
    c &= 0xFF;
801066f2:	0f b6 45 0c          	movzbl 0xc(%ebp),%eax
    stosl(dst, (c<<24)|(c<<16)|(c<<8)|c, n/4);
801066f6:	c1 e9 02             	shr    $0x2,%ecx
  asm volatile("cld; rep stosl" :
801066f9:	89 d7                	mov    %edx,%edi
801066fb:	69 c0 01 01 01 01    	imul   $0x1010101,%eax,%eax
80106701:	fc                   	cld
80106702:	f3 ab                	rep stos %eax,%es:(%edi)
  } else
    stosb(dst, c, n);
  return dst;
}
80106704:	8b 7d fc             	mov    -0x4(%ebp),%edi
80106707:	89 d0                	mov    %edx,%eax
80106709:	c9                   	leave
8010670a:	c3                   	ret
8010670b:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  asm volatile("cld; rep stosb" :
80106710:	8b 45 0c             	mov    0xc(%ebp),%eax
80106713:	89 d7                	mov    %edx,%edi
80106715:	fc                   	cld
80106716:	f3 aa                	rep stos %al,%es:(%edi)
80106718:	8b 7d fc             	mov    -0x4(%ebp),%edi
8010671b:	89 d0                	mov    %edx,%eax
8010671d:	c9                   	leave
8010671e:	c3                   	ret
8010671f:	90                   	nop

80106720 <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
80106720:	55                   	push   %ebp
80106721:	89 e5                	mov    %esp,%ebp
80106723:	56                   	push   %esi
80106724:	8b 75 10             	mov    0x10(%ebp),%esi
80106727:	8b 45 08             	mov    0x8(%ebp),%eax
8010672a:	53                   	push   %ebx
8010672b:	8b 55 0c             	mov    0xc(%ebp),%edx
  const uchar *s1, *s2;

  s1 = v1;
  s2 = v2;
  while(n-- > 0){
8010672e:	85 f6                	test   %esi,%esi
80106730:	74 2e                	je     80106760 <memcmp+0x40>
80106732:	01 c6                	add    %eax,%esi
80106734:	eb 14                	jmp    8010674a <memcmp+0x2a>
80106736:	66 90                	xchg   %ax,%ax
80106738:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010673f:	00 
    if(*s1 != *s2)
      return *s1 - *s2;
    s1++, s2++;
80106740:	83 c0 01             	add    $0x1,%eax
80106743:	83 c2 01             	add    $0x1,%edx
  while(n-- > 0){
80106746:	39 f0                	cmp    %esi,%eax
80106748:	74 16                	je     80106760 <memcmp+0x40>
    if(*s1 != *s2)
8010674a:	0f b6 08             	movzbl (%eax),%ecx
8010674d:	0f b6 1a             	movzbl (%edx),%ebx
80106750:	38 d9                	cmp    %bl,%cl
80106752:	74 ec                	je     80106740 <memcmp+0x20>
      return *s1 - *s2;
80106754:	0f b6 c1             	movzbl %cl,%eax
80106757:	29 d8                	sub    %ebx,%eax
  }

  return 0;
}
80106759:	5b                   	pop    %ebx
8010675a:	5e                   	pop    %esi
8010675b:	5d                   	pop    %ebp
8010675c:	c3                   	ret
8010675d:	8d 76 00             	lea    0x0(%esi),%esi
80106760:	5b                   	pop    %ebx
  return 0;
80106761:	31 c0                	xor    %eax,%eax
}
80106763:	5e                   	pop    %esi
80106764:	5d                   	pop    %ebp
80106765:	c3                   	ret
80106766:	66 90                	xchg   %ax,%ax
80106768:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010676f:	00 

80106770 <memmove>:

void*
memmove(void *dst, const void *src, uint n)
{
80106770:	55                   	push   %ebp
80106771:	89 e5                	mov    %esp,%ebp
80106773:	57                   	push   %edi
80106774:	8b 55 08             	mov    0x8(%ebp),%edx
80106777:	8b 45 10             	mov    0x10(%ebp),%eax
8010677a:	56                   	push   %esi
8010677b:	8b 75 0c             	mov    0xc(%ebp),%esi
  const char *s;
  char *d;

  s = src;
  d = dst;
  if(s < d && s + n > d){
8010677e:	39 d6                	cmp    %edx,%esi
80106780:	73 26                	jae    801067a8 <memmove+0x38>
80106782:	8d 0c 06             	lea    (%esi,%eax,1),%ecx
80106785:	39 ca                	cmp    %ecx,%edx
80106787:	73 1f                	jae    801067a8 <memmove+0x38>
    s += n;
    d += n;
    while(n-- > 0)
80106789:	85 c0                	test   %eax,%eax
8010678b:	74 0f                	je     8010679c <memmove+0x2c>
8010678d:	83 e8 01             	sub    $0x1,%eax
      *--d = *--s;
80106790:	0f b6 0c 06          	movzbl (%esi,%eax,1),%ecx
80106794:	88 0c 02             	mov    %cl,(%edx,%eax,1)
    while(n-- > 0)
80106797:	83 e8 01             	sub    $0x1,%eax
8010679a:	73 f4                	jae    80106790 <memmove+0x20>
  } else
    while(n-- > 0)
      *d++ = *s++;

  return dst;
}
8010679c:	5e                   	pop    %esi
8010679d:	89 d0                	mov    %edx,%eax
8010679f:	5f                   	pop    %edi
801067a0:	5d                   	pop    %ebp
801067a1:	c3                   	ret
801067a2:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
    while(n-- > 0)
801067a8:	8d 0c 06             	lea    (%esi,%eax,1),%ecx
801067ab:	89 d7                	mov    %edx,%edi
801067ad:	85 c0                	test   %eax,%eax
801067af:	74 eb                	je     8010679c <memmove+0x2c>
801067b1:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
801067b8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801067bf:	00 
      *d++ = *s++;
801067c0:	a4                   	movsb  %ds:(%esi),%es:(%edi)
    while(n-- > 0)
801067c1:	39 f1                	cmp    %esi,%ecx
801067c3:	75 fb                	jne    801067c0 <memmove+0x50>
}
801067c5:	5e                   	pop    %esi
801067c6:	89 d0                	mov    %edx,%eax
801067c8:	5f                   	pop    %edi
801067c9:	5d                   	pop    %ebp
801067ca:	c3                   	ret
801067cb:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi

801067d0 <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void*
memcpy(void *dst, const void *src, uint n)
{
  return memmove(dst, src, n);
801067d0:	eb 9e                	jmp    80106770 <memmove>
801067d2:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
801067d8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801067df:	00 

801067e0 <strncmp>:
}

int
strncmp(const char *p, const char *q, uint n)
{
801067e0:	55                   	push   %ebp
801067e1:	89 e5                	mov    %esp,%ebp
801067e3:	53                   	push   %ebx
801067e4:	8b 55 10             	mov    0x10(%ebp),%edx
801067e7:	8b 45 08             	mov    0x8(%ebp),%eax
801067ea:	8b 4d 0c             	mov    0xc(%ebp),%ecx
  while(n > 0 && *p && *p == *q)
801067ed:	85 d2                	test   %edx,%edx
801067ef:	75 16                	jne    80106807 <strncmp+0x27>
801067f1:	eb 2d                	jmp    80106820 <strncmp+0x40>
801067f3:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
801067f8:	3a 19                	cmp    (%ecx),%bl
801067fa:	75 12                	jne    8010680e <strncmp+0x2e>
    n--, p++, q++;
801067fc:	83 c0 01             	add    $0x1,%eax
801067ff:	83 c1 01             	add    $0x1,%ecx
  while(n > 0 && *p && *p == *q)
80106802:	83 ea 01             	sub    $0x1,%edx
80106805:	74 19                	je     80106820 <strncmp+0x40>
80106807:	0f b6 18             	movzbl (%eax),%ebx
8010680a:	84 db                	test   %bl,%bl
8010680c:	75 ea                	jne    801067f8 <strncmp+0x18>
  if(n == 0)
    return 0;
  return (uchar)*p - (uchar)*q;
8010680e:	0f b6 00             	movzbl (%eax),%eax
80106811:	0f b6 11             	movzbl (%ecx),%edx
}
80106814:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80106817:	c9                   	leave
  return (uchar)*p - (uchar)*q;
80106818:	29 d0                	sub    %edx,%eax
}
8010681a:	c3                   	ret
8010681b:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
80106820:	8b 5d fc             	mov    -0x4(%ebp),%ebx
    return 0;
80106823:	31 c0                	xor    %eax,%eax
}
80106825:	c9                   	leave
80106826:	c3                   	ret
80106827:	90                   	nop
80106828:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010682f:	00 

80106830 <strncpy>:

char*
strncpy(char *s, const char *t, int n)
{
80106830:	55                   	push   %ebp
80106831:	89 e5                	mov    %esp,%ebp
80106833:	53                   	push   %ebx
80106834:	8b 4d 0c             	mov    0xc(%ebp),%ecx
80106837:	8b 55 10             	mov    0x10(%ebp),%edx
  char *os;

  os = s;
  while(n-- > 0 && (*s++ = *t++) != 0)
8010683a:	8b 45 08             	mov    0x8(%ebp),%eax
8010683d:	eb 14                	jmp    80106853 <strncpy+0x23>
8010683f:	90                   	nop
80106840:	0f b6 19             	movzbl (%ecx),%ebx
80106843:	83 c1 01             	add    $0x1,%ecx
80106846:	83 c0 01             	add    $0x1,%eax
80106849:	88 58 ff             	mov    %bl,-0x1(%eax)
8010684c:	84 db                	test   %bl,%bl
8010684e:	74 10                	je     80106860 <strncpy+0x30>
80106850:	83 ea 01             	sub    $0x1,%edx
80106853:	85 d2                	test   %edx,%edx
80106855:	7f e9                	jg     80106840 <strncpy+0x10>
    ;
  while(n-- > 0)
    *s++ = 0;
  return os;
}
80106857:	8b 45 08             	mov    0x8(%ebp),%eax
8010685a:	8b 5d fc             	mov    -0x4(%ebp),%ebx
8010685d:	c9                   	leave
8010685e:	c3                   	ret
8010685f:	90                   	nop
  while(n-- > 0)
80106860:	8d 4c 10 ff          	lea    -0x1(%eax,%edx,1),%ecx
80106864:	83 ea 01             	sub    $0x1,%edx
80106867:	74 ee                	je     80106857 <strncpy+0x27>
80106869:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
    *s++ = 0;
80106870:	83 c0 01             	add    $0x1,%eax
80106873:	89 ca                	mov    %ecx,%edx
80106875:	c6 40 ff 00          	movb   $0x0,-0x1(%eax)
  while(n-- > 0)
80106879:	29 c2                	sub    %eax,%edx
8010687b:	85 d2                	test   %edx,%edx
8010687d:	7f f1                	jg     80106870 <strncpy+0x40>
}
8010687f:	8b 45 08             	mov    0x8(%ebp),%eax
80106882:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80106885:	c9                   	leave
80106886:	c3                   	ret
80106887:	90                   	nop
80106888:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010688f:	00 

80106890 <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char*
safestrcpy(char *s, const char *t, int n)
{
80106890:	55                   	push   %ebp
80106891:	89 e5                	mov    %esp,%ebp
80106893:	53                   	push   %ebx
80106894:	8b 55 10             	mov    0x10(%ebp),%edx
80106897:	8b 45 0c             	mov    0xc(%ebp),%eax
  char *os;

  os = s;
  if(n <= 0)
8010689a:	85 d2                	test   %edx,%edx
8010689c:	7e 39                	jle    801068d7 <safestrcpy+0x47>
8010689e:	8d 5c 10 ff          	lea    -0x1(%eax,%edx,1),%ebx
801068a2:	8b 55 08             	mov    0x8(%ebp),%edx
801068a5:	eb 29                	jmp    801068d0 <safestrcpy+0x40>
801068a7:	eb 17                	jmp    801068c0 <safestrcpy+0x30>
801068a9:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
801068b0:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801068b7:	00 
801068b8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801068bf:	00 
    return os;
  while(--n > 0 && (*s++ = *t++) != 0)
801068c0:	0f b6 08             	movzbl (%eax),%ecx
801068c3:	83 c0 01             	add    $0x1,%eax
801068c6:	83 c2 01             	add    $0x1,%edx
801068c9:	88 4a ff             	mov    %cl,-0x1(%edx)
801068cc:	84 c9                	test   %cl,%cl
801068ce:	74 04                	je     801068d4 <safestrcpy+0x44>
801068d0:	39 d8                	cmp    %ebx,%eax
801068d2:	75 ec                	jne    801068c0 <safestrcpy+0x30>
    ;
  *s = 0;
801068d4:	c6 02 00             	movb   $0x0,(%edx)
  return os;
}
801068d7:	8b 45 08             	mov    0x8(%ebp),%eax
801068da:	8b 5d fc             	mov    -0x4(%ebp),%ebx
801068dd:	c9                   	leave
801068de:	c3                   	ret
801068df:	90                   	nop

801068e0 <strlen>:

int
strlen(const char *s)
{
801068e0:	55                   	push   %ebp
  int n;

  for(n = 0; s[n]; n++)
801068e1:	31 c0                	xor    %eax,%eax
{
801068e3:	89 e5                	mov    %esp,%ebp
801068e5:	8b 55 08             	mov    0x8(%ebp),%edx
  for(n = 0; s[n]; n++)
801068e8:	80 3a 00             	cmpb   $0x0,(%edx)
801068eb:	74 0c                	je     801068f9 <strlen+0x19>
801068ed:	8d 76 00             	lea    0x0(%esi),%esi
801068f0:	83 c0 01             	add    $0x1,%eax
801068f3:	80 3c 02 00          	cmpb   $0x0,(%edx,%eax,1)
801068f7:	75 f7                	jne    801068f0 <strlen+0x10>
    ;
  return n;
}
801068f9:	5d                   	pop    %ebp
801068fa:	c3                   	ret

801068fb <swtch>:
# a struct context, and save its address in *old.
# Switch stacks to new and pop previously-saved registers.

.globl swtch
swtch:
  movl 4(%esp), %eax
801068fb:	8b 44 24 04          	mov    0x4(%esp),%eax
  movl 8(%esp), %edx
801068ff:	8b 54 24 08          	mov    0x8(%esp),%edx

  # Save old callee-saved registers
  pushl %ebp
80106903:	55                   	push   %ebp
  pushl %ebx
80106904:	53                   	push   %ebx
  pushl %esi
80106905:	56                   	push   %esi
  pushl %edi
80106906:	57                   	push   %edi

  # Switch stacks
  movl %esp, (%eax)
80106907:	89 20                	mov    %esp,(%eax)
  movl %edx, %esp
80106909:	89 d4                	mov    %edx,%esp

  # Load new callee-saved registers
  popl %edi
8010690b:	5f                   	pop    %edi
  popl %esi
8010690c:	5e                   	pop    %esi
  popl %ebx
8010690d:	5b                   	pop    %ebx
  popl %ebp
8010690e:	5d                   	pop    %ebp
  ret
8010690f:	c3                   	ret

80106910 <fetchint>:
// to a saved program counter, and then the first argument.

// Fetch the int at addr from the current process.
int
fetchint(uint addr, int *ip)
{
80106910:	55                   	push   %ebp
80106911:	89 e5                	mov    %esp,%ebp
80106913:	53                   	push   %ebx
80106914:	83 ec 04             	sub    $0x4,%esp
80106917:	8b 5d 08             	mov    0x8(%ebp),%ebx
  struct proc *curproc = myproc();
8010691a:	e8 01 f0 ff ff       	call   80105920 <myproc>

  if(addr >= curproc->sz || addr+4 > curproc->sz)
8010691f:	8b 00                	mov    (%eax),%eax
80106921:	39 c3                	cmp    %eax,%ebx
80106923:	73 1b                	jae    80106940 <fetchint+0x30>
80106925:	8d 53 04             	lea    0x4(%ebx),%edx
80106928:	39 d0                	cmp    %edx,%eax
8010692a:	72 14                	jb     80106940 <fetchint+0x30>
    return -1;
  *ip = *(int*)(addr);
8010692c:	8b 45 0c             	mov    0xc(%ebp),%eax
8010692f:	8b 13                	mov    (%ebx),%edx
80106931:	89 10                	mov    %edx,(%eax)
  return 0;
80106933:	31 c0                	xor    %eax,%eax
}
80106935:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80106938:	c9                   	leave
80106939:	c3                   	ret
8010693a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
    return -1;
80106940:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106945:	eb ee                	jmp    80106935 <fetchint+0x25>
80106947:	90                   	nop
80106948:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010694f:	00 

80106950 <fetchstr>:
// Fetch the nul-terminated string at addr from the current process.
// Doesn't actually copy the string - just sets *pp to point at it.
// Returns length of string, not including nul.
int
fetchstr(uint addr, char **pp)
{
80106950:	55                   	push   %ebp
80106951:	89 e5                	mov    %esp,%ebp
80106953:	53                   	push   %ebx
80106954:	83 ec 04             	sub    $0x4,%esp
80106957:	8b 5d 08             	mov    0x8(%ebp),%ebx
  char *s, *ep;
  struct proc *curproc = myproc();
8010695a:	e8 c1 ef ff ff       	call   80105920 <myproc>

  if(addr >= curproc->sz)
8010695f:	3b 18                	cmp    (%eax),%ebx
80106961:	73 35                	jae    80106998 <fetchstr+0x48>
    return -1;
  *pp = (char*)addr;
80106963:	8b 55 0c             	mov    0xc(%ebp),%edx
80106966:	89 1a                	mov    %ebx,(%edx)
  ep = (char*)curproc->sz;
80106968:	8b 10                	mov    (%eax),%edx
  for(s = *pp; s < ep; s++){
8010696a:	39 d3                	cmp    %edx,%ebx
8010696c:	73 2a                	jae    80106998 <fetchstr+0x48>
8010696e:	89 d8                	mov    %ebx,%eax
80106970:	eb 15                	jmp    80106987 <fetchstr+0x37>
80106972:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
80106978:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010697f:	00 
80106980:	83 c0 01             	add    $0x1,%eax
80106983:	39 d0                	cmp    %edx,%eax
80106985:	73 11                	jae    80106998 <fetchstr+0x48>
    if(*s == 0)
80106987:	80 38 00             	cmpb   $0x0,(%eax)
8010698a:	75 f4                	jne    80106980 <fetchstr+0x30>
      return s - *pp;
8010698c:	29 d8                	sub    %ebx,%eax
  }
  return -1;
}
8010698e:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80106991:	c9                   	leave
80106992:	c3                   	ret
80106993:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
80106998:	8b 5d fc             	mov    -0x4(%ebp),%ebx
    return -1;
8010699b:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
801069a0:	c9                   	leave
801069a1:	c3                   	ret
801069a2:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
801069a8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801069af:	00 

801069b0 <argint>:

// Fetch the nth 32-bit system call argument.
int
argint(int n, int *ip)
{
801069b0:	55                   	push   %ebp
801069b1:	89 e5                	mov    %esp,%ebp
801069b3:	56                   	push   %esi
801069b4:	53                   	push   %ebx
  return fetchint((myproc()->tf->esp) + 4 + 4*n, ip);
801069b5:	e8 66 ef ff ff       	call   80105920 <myproc>
801069ba:	8b 55 08             	mov    0x8(%ebp),%edx
801069bd:	8b 40 18             	mov    0x18(%eax),%eax
801069c0:	8b 40 44             	mov    0x44(%eax),%eax
801069c3:	8d 1c 90             	lea    (%eax,%edx,4),%ebx
  struct proc *curproc = myproc();
801069c6:	e8 55 ef ff ff       	call   80105920 <myproc>
  return fetchint((myproc()->tf->esp) + 4 + 4*n, ip);
801069cb:	8d 73 04             	lea    0x4(%ebx),%esi
  if(addr >= curproc->sz || addr+4 > curproc->sz)
801069ce:	8b 00                	mov    (%eax),%eax
801069d0:	39 c6                	cmp    %eax,%esi
801069d2:	73 1c                	jae    801069f0 <argint+0x40>
801069d4:	8d 53 08             	lea    0x8(%ebx),%edx
801069d7:	39 d0                	cmp    %edx,%eax
801069d9:	72 15                	jb     801069f0 <argint+0x40>
  *ip = *(int*)(addr);
801069db:	8b 45 0c             	mov    0xc(%ebp),%eax
801069de:	8b 53 04             	mov    0x4(%ebx),%edx
801069e1:	89 10                	mov    %edx,(%eax)
  return 0;
801069e3:	31 c0                	xor    %eax,%eax
}
801069e5:	5b                   	pop    %ebx
801069e6:	5e                   	pop    %esi
801069e7:	5d                   	pop    %ebp
801069e8:	c3                   	ret
801069e9:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
    return -1;
801069f0:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  return fetchint((myproc()->tf->esp) + 4 + 4*n, ip);
801069f5:	eb ee                	jmp    801069e5 <argint+0x35>
801069f7:	90                   	nop
801069f8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801069ff:	00 

80106a00 <argptr>:
// Fetch the nth word-sized system call argument as a pointer
// to a block of memory of size bytes.  Check that the pointer
// lies within the process address space.
int
argptr(int n, char **pp, int size)
{
80106a00:	55                   	push   %ebp
80106a01:	89 e5                	mov    %esp,%ebp
80106a03:	57                   	push   %edi
80106a04:	56                   	push   %esi
80106a05:	53                   	push   %ebx
80106a06:	83 ec 0c             	sub    $0xc,%esp
  int i;
  struct proc *curproc = myproc();
80106a09:	e8 12 ef ff ff       	call   80105920 <myproc>
80106a0e:	89 c6                	mov    %eax,%esi
  return fetchint((myproc()->tf->esp) + 4 + 4*n, ip);
80106a10:	e8 0b ef ff ff       	call   80105920 <myproc>
80106a15:	8b 55 08             	mov    0x8(%ebp),%edx
80106a18:	8b 40 18             	mov    0x18(%eax),%eax
80106a1b:	8b 40 44             	mov    0x44(%eax),%eax
80106a1e:	8d 3c 90             	lea    (%eax,%edx,4),%edi
  struct proc *curproc = myproc();
80106a21:	e8 fa ee ff ff       	call   80105920 <myproc>
  return fetchint((myproc()->tf->esp) + 4 + 4*n, ip);
80106a26:	8d 5f 04             	lea    0x4(%edi),%ebx
  if(addr >= curproc->sz || addr+4 > curproc->sz)
80106a29:	8b 00                	mov    (%eax),%eax
80106a2b:	39 c3                	cmp    %eax,%ebx
80106a2d:	73 31                	jae    80106a60 <argptr+0x60>
80106a2f:	8d 57 08             	lea    0x8(%edi),%edx
80106a32:	39 d0                	cmp    %edx,%eax
80106a34:	72 2a                	jb     80106a60 <argptr+0x60>
 
  if(argint(n, &i) < 0)
    return -1;
  if(size < 0 || (uint)i >= curproc->sz || (uint)i+size > curproc->sz)
80106a36:	8b 45 10             	mov    0x10(%ebp),%eax
80106a39:	85 c0                	test   %eax,%eax
80106a3b:	78 23                	js     80106a60 <argptr+0x60>
  *ip = *(int*)(addr);
80106a3d:	8b 57 04             	mov    0x4(%edi),%edx
  if(size < 0 || (uint)i >= curproc->sz || (uint)i+size > curproc->sz)
80106a40:	8b 0e                	mov    (%esi),%ecx
80106a42:	39 ca                	cmp    %ecx,%edx
80106a44:	73 1a                	jae    80106a60 <argptr+0x60>
80106a46:	8b 45 10             	mov    0x10(%ebp),%eax
80106a49:	01 d0                	add    %edx,%eax
80106a4b:	39 c1                	cmp    %eax,%ecx
80106a4d:	72 11                	jb     80106a60 <argptr+0x60>
    return -1;
  *pp = (char*)i;
80106a4f:	8b 45 0c             	mov    0xc(%ebp),%eax
80106a52:	89 10                	mov    %edx,(%eax)
  return 0;
80106a54:	31 c0                	xor    %eax,%eax
}
80106a56:	83 c4 0c             	add    $0xc,%esp
80106a59:	5b                   	pop    %ebx
80106a5a:	5e                   	pop    %esi
80106a5b:	5f                   	pop    %edi
80106a5c:	5d                   	pop    %ebp
80106a5d:	c3                   	ret
80106a5e:	66 90                	xchg   %ax,%ax
    return -1;
80106a60:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106a65:	eb ef                	jmp    80106a56 <argptr+0x56>
80106a67:	90                   	nop
80106a68:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80106a6f:	00 

80106a70 <argstr>:
// Check that the pointer is valid and the string is nul-terminated.
// (There is no shared writable memory, so the string can't change
// between this check and being used by the kernel.)
int
argstr(int n, char **pp)
{
80106a70:	55                   	push   %ebp
80106a71:	89 e5                	mov    %esp,%ebp
80106a73:	56                   	push   %esi
80106a74:	53                   	push   %ebx
  return fetchint((myproc()->tf->esp) + 4 + 4*n, ip);
80106a75:	e8 a6 ee ff ff       	call   80105920 <myproc>
80106a7a:	8b 55 08             	mov    0x8(%ebp),%edx
80106a7d:	8b 40 18             	mov    0x18(%eax),%eax
80106a80:	8b 40 44             	mov    0x44(%eax),%eax
80106a83:	8d 1c 90             	lea    (%eax,%edx,4),%ebx
  struct proc *curproc = myproc();
80106a86:	e8 95 ee ff ff       	call   80105920 <myproc>
  return fetchint((myproc()->tf->esp) + 4 + 4*n, ip);
80106a8b:	8d 73 04             	lea    0x4(%ebx),%esi
  if(addr >= curproc->sz || addr+4 > curproc->sz)
80106a8e:	8b 00                	mov    (%eax),%eax
80106a90:	39 c6                	cmp    %eax,%esi
80106a92:	73 44                	jae    80106ad8 <argstr+0x68>
80106a94:	8d 53 08             	lea    0x8(%ebx),%edx
80106a97:	39 d0                	cmp    %edx,%eax
80106a99:	72 3d                	jb     80106ad8 <argstr+0x68>
  *ip = *(int*)(addr);
80106a9b:	8b 5b 04             	mov    0x4(%ebx),%ebx
  struct proc *curproc = myproc();
80106a9e:	e8 7d ee ff ff       	call   80105920 <myproc>
  if(addr >= curproc->sz)
80106aa3:	3b 18                	cmp    (%eax),%ebx
80106aa5:	73 31                	jae    80106ad8 <argstr+0x68>
  *pp = (char*)addr;
80106aa7:	8b 55 0c             	mov    0xc(%ebp),%edx
80106aaa:	89 1a                	mov    %ebx,(%edx)
  ep = (char*)curproc->sz;
80106aac:	8b 10                	mov    (%eax),%edx
  for(s = *pp; s < ep; s++){
80106aae:	39 d3                	cmp    %edx,%ebx
80106ab0:	73 26                	jae    80106ad8 <argstr+0x68>
80106ab2:	89 d8                	mov    %ebx,%eax
80106ab4:	eb 11                	jmp    80106ac7 <argstr+0x57>
80106ab6:	66 90                	xchg   %ax,%ax
80106ab8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80106abf:	00 
80106ac0:	83 c0 01             	add    $0x1,%eax
80106ac3:	39 d0                	cmp    %edx,%eax
80106ac5:	73 11                	jae    80106ad8 <argstr+0x68>
    if(*s == 0)
80106ac7:	80 38 00             	cmpb   $0x0,(%eax)
80106aca:	75 f4                	jne    80106ac0 <argstr+0x50>
      return s - *pp;
80106acc:	29 d8                	sub    %ebx,%eax
  int addr;
  if(argint(n, &addr) < 0)
    return -1;
  return fetchstr(addr, pp);
}
80106ace:	5b                   	pop    %ebx
80106acf:	5e                   	pop    %esi
80106ad0:	5d                   	pop    %ebp
80106ad1:	c3                   	ret
80106ad2:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
80106ad8:	5b                   	pop    %ebx
    return -1;
80106ad9:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
80106ade:	5e                   	pop    %esi
80106adf:	5d                   	pop    %ebp
80106ae0:	c3                   	ret
80106ae1:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
80106ae8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80106aef:	00 

80106af0 <syscall>:
[SYS_bcachebench] sys_bcachebench,
};

void
syscall(void)
{
80106af0:	55                   	push   %ebp
80106af1:	89 e5                	mov    %esp,%ebp
80106af3:	53                   	push   %ebx
80106af4:	83 ec 04             	sub    $0x4,%esp
  int num;
  struct proc *curproc = myproc();
80106af7:	e8 24 ee ff ff       	call   80105920 <myproc>
80106afc:	89 c3                	mov    %eax,%ebx

  num = curproc->tf->eax;
80106afe:	8b 40 18             	mov    0x18(%eax),%eax
80106b01:	8b 40 1c             	mov    0x1c(%eax),%eax
  if(num > 0 && num < NELEM(syscalls) && syscalls[num]) {
80106b04:	8d 50 ff             	lea    -0x1(%eax),%edx
80106b07:	83 fa 15             	cmp    $0x15,%edx
80106b0a:	77 24                	ja     80106b30 <syscall+0x40>
80106b0c:	8b 14 85 60 aa 10 80 	mov    -0x7fef55a0(,%eax,4),%edx
80106b13:	85 d2                	test   %edx,%edx
80106b15:	74 19                	je     80106b30 <syscall+0x40>
    curproc->tf->eax = syscalls[num]();
80106b17:	ff d2                	call   *%edx
80106b19:	89 c2                	mov    %eax,%edx
80106b1b:	8b 43 18             	mov    0x18(%ebx),%eax
80106b1e:	89 50 1c             	mov    %edx,0x1c(%eax)
  } else {
    cprintf("%d %s: unknown sys call %d\n",
            curproc->pid, curproc->name, num);
    curproc->tf->eax = -1;
  }
}
80106b21:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80106b24:	c9                   	leave
80106b25:	c3                   	ret
80106b26:	66 90                	xchg   %ax,%ax
80106b28:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80106b2f:	00 
    cprintf("%d %s: unknown sys call %d\n",
80106b30:	50                   	push   %eax
            curproc->pid, curproc->name, num);
80106b31:	8d 43 6c             	lea    0x6c(%ebx),%eax
    cprintf("%d %s: unknown sys call %d\n",
80106b34:	50                   	push   %eax
80106b35:	ff 73 10             	push   0x10(%ebx)
80106b38:	68 8e 9b 10 80       	push   $0x80109b8e
80106b3d:	e8 4e b9 ff ff       	call   80102490 <cprintf>
    curproc->tf->eax = -1;
80106b42:	8b 43 18             	mov    0x18(%ebx),%eax
80106b45:	83 c4 10             	add    $0x10,%esp
80106b48:	c7 40 1c ff ff ff ff 	movl   $0xffffffff,0x1c(%eax)
}
80106b4f:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80106b52:	c9                   	leave
80106b53:	c3                   	ret
80106b54:	66 90                	xchg   %ax,%ax
80106b56:	66 90                	xchg   %ax,%ax
80106b58:	66 90                	xchg   %ax,%ax
80106b5a:	66 90                	xchg   %ax,%ax
80106b5c:	66 90                	xchg   %ax,%ax
80106b5e:	66 90                	xchg   %ax,%ax

80106b60 <create>:
  return -1;
}

static struct inode*
create(char *path, short type, short major, short minor)
{
80106b60:	55                   	push   %ebp
80106b61:	89 e5                	mov    %esp,%ebp
80106b63:	57                   	push   %edi
80106b64:	56                   	push   %esi
80106b65:	53                   	push   %ebx
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if((dp = nameiparent(path, name)) == 0)
80106b66:	8d 5d da             	lea    -0x26(%ebp),%ebx
{
80106b69:	83 ec 34             	sub    $0x34,%esp
80106b6c:	89 4d cc             	mov    %ecx,-0x34(%ebp)
80106b6f:	8b 4d 08             	mov    0x8(%ebp),%ecx
80106b72:	89 55 d4             	mov    %edx,-0x2c(%ebp)
80106b75:	89 4d d0             	mov    %ecx,-0x30(%ebp)
  if((dp = nameiparent(path, name)) == 0)
80106b78:	53                   	push   %ebx
80106b79:	50                   	push   %eax
80106b7a:	e8 f1 d3 ff ff       	call   80103f70 <nameiparent>
80106b7f:	83 c4 10             	add    $0x10,%esp
80106b82:	85 c0                	test   %eax,%eax
80106b84:	74 5e                	je     80106be4 <create+0x84>
    return 0;
  ilock(dp);
80106b86:	83 ec 0c             	sub    $0xc,%esp
80106b89:	89 c6                	mov    %eax,%esi
80106b8b:	50                   	push   %eax
80106b8c:	e8 9f ca ff ff       	call   80103630 <ilock>

  if((ip = dirlookup(dp, name, 0)) != 0){
80106b91:	83 c4 0c             	add    $0xc,%esp
80106b94:	6a 00                	push   $0x0
80106b96:	53                   	push   %ebx
80106b97:	56                   	push   %esi
80106b98:	e8 f3 cf ff ff       	call   80103b90 <dirlookup>
80106b9d:	83 c4 10             	add    $0x10,%esp
80106ba0:	89 c7                	mov    %eax,%edi
80106ba2:	85 c0                	test   %eax,%eax
80106ba4:	74 4a                	je     80106bf0 <create+0x90>
    iunlockput(dp);
80106ba6:	83 ec 0c             	sub    $0xc,%esp
80106ba9:	56                   	push   %esi
80106baa:	e8 21 cd ff ff       	call   801038d0 <iunlockput>
    ilock(ip);
80106baf:	89 3c 24             	mov    %edi,(%esp)
80106bb2:	e8 79 ca ff ff       	call   80103630 <ilock>
    if(type == T_FILE && ip->type == T_FILE)
80106bb7:	83 c4 10             	add    $0x10,%esp
80106bba:	66 83 7d d4 02       	cmpw   $0x2,-0x2c(%ebp)
80106bbf:	75 17                	jne    80106bd8 <create+0x78>
80106bc1:	66 83 7f 50 02       	cmpw   $0x2,0x50(%edi)
80106bc6:	75 10                	jne    80106bd8 <create+0x78>
    panic("create: dirlink");

  iunlockput(dp);

  return ip;
}
80106bc8:	8d 65 f4             	lea    -0xc(%ebp),%esp
80106bcb:	89 f8                	mov    %edi,%eax
80106bcd:	5b                   	pop    %ebx
80106bce:	5e                   	pop    %esi
80106bcf:	5f                   	pop    %edi
80106bd0:	5d                   	pop    %ebp
80106bd1:	c3                   	ret
80106bd2:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
    iunlockput(ip);
80106bd8:	83 ec 0c             	sub    $0xc,%esp
80106bdb:	57                   	push   %edi
80106bdc:	e8 ef cc ff ff       	call   801038d0 <iunlockput>
    return 0;
80106be1:	83 c4 10             	add    $0x10,%esp
}
80106be4:	8d 65 f4             	lea    -0xc(%ebp),%esp
    return 0;
80106be7:	31 ff                	xor    %edi,%edi
}
80106be9:	5b                   	pop    %ebx
80106bea:	89 f8                	mov    %edi,%eax
80106bec:	5e                   	pop    %esi
80106bed:	5f                   	pop    %edi
80106bee:	5d                   	pop    %ebp
80106bef:	c3                   	ret
  if((ip = ialloc(dp->dev, type)) == 0)
80106bf0:	0f bf 45 d4          	movswl -0x2c(%ebp),%eax
80106bf4:	83 ec 08             	sub    $0x8,%esp
80106bf7:	50                   	push   %eax
80106bf8:	ff 36                	push   (%esi)
80106bfa:	e8 b1 c8 ff ff       	call   801034b0 <ialloc>
80106bff:	83 c4 10             	add    $0x10,%esp
80106c02:	89 c7                	mov    %eax,%edi
80106c04:	85 c0                	test   %eax,%eax
80106c06:	0f 84 af 00 00 00    	je     80106cbb <create+0x15b>
  ilock(ip);
80106c0c:	83 ec 0c             	sub    $0xc,%esp
80106c0f:	50                   	push   %eax
80106c10:	e8 1b ca ff ff       	call   80103630 <ilock>
  ip->major = major;
80106c15:	0f b7 45 cc          	movzwl -0x34(%ebp),%eax
80106c19:	66 89 47 52          	mov    %ax,0x52(%edi)
  ip->minor = minor;
80106c1d:	0f b7 45 d0          	movzwl -0x30(%ebp),%eax
80106c21:	66 89 47 54          	mov    %ax,0x54(%edi)
  ip->nlink = 1;
80106c25:	b8 01 00 00 00       	mov    $0x1,%eax
80106c2a:	66 89 47 56          	mov    %ax,0x56(%edi)
  iupdate(ip);
80106c2e:	89 3c 24             	mov    %edi,(%esp)
80106c31:	e8 3a c9 ff ff       	call   80103570 <iupdate>
  if(type == T_DIR){  // Create . and .. entries.
80106c36:	83 c4 10             	add    $0x10,%esp
80106c39:	66 83 7d d4 01       	cmpw   $0x1,-0x2c(%ebp)
80106c3e:	74 30                	je     80106c70 <create+0x110>
  if(dirlink(dp, name, ip->inum) < 0)
80106c40:	83 ec 04             	sub    $0x4,%esp
80106c43:	ff 77 04             	push   0x4(%edi)
80106c46:	53                   	push   %ebx
80106c47:	56                   	push   %esi
80106c48:	e8 43 d2 ff ff       	call   80103e90 <dirlink>
80106c4d:	83 c4 10             	add    $0x10,%esp
80106c50:	85 c0                	test   %eax,%eax
80106c52:	78 74                	js     80106cc8 <create+0x168>
  iunlockput(dp);
80106c54:	83 ec 0c             	sub    $0xc,%esp
80106c57:	56                   	push   %esi
80106c58:	e8 73 cc ff ff       	call   801038d0 <iunlockput>
  return ip;
80106c5d:	83 c4 10             	add    $0x10,%esp
}
80106c60:	8d 65 f4             	lea    -0xc(%ebp),%esp
80106c63:	89 f8                	mov    %edi,%eax
80106c65:	5b                   	pop    %ebx
80106c66:	5e                   	pop    %esi
80106c67:	5f                   	pop    %edi
80106c68:	5d                   	pop    %ebp
80106c69:	c3                   	ret
80106c6a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
    iupdate(dp);
80106c70:	83 ec 0c             	sub    $0xc,%esp
    dp->nlink++;  // for ".."
80106c73:	66 83 46 56 01       	addw   $0x1,0x56(%esi)
    iupdate(dp);
80106c78:	56                   	push   %esi
80106c79:	e8 f2 c8 ff ff       	call   80103570 <iupdate>
    if(dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
80106c7e:	83 c4 0c             	add    $0xc,%esp
80106c81:	ff 77 04             	push   0x4(%edi)
80106c84:	68 c6 9b 10 80       	push   $0x80109bc6
80106c89:	57                   	push   %edi
80106c8a:	e8 01 d2 ff ff       	call   80103e90 <dirlink>
80106c8f:	83 c4 10             	add    $0x10,%esp
80106c92:	85 c0                	test   %eax,%eax
80106c94:	78 18                	js     80106cae <create+0x14e>
80106c96:	83 ec 04             	sub    $0x4,%esp
80106c99:	ff 76 04             	push   0x4(%esi)
80106c9c:	68 c5 9b 10 80       	push   $0x80109bc5
80106ca1:	57                   	push   %edi
80106ca2:	e8 e9 d1 ff ff       	call   80103e90 <dirlink>
80106ca7:	83 c4 10             	add    $0x10,%esp
80106caa:	85 c0                	test   %eax,%eax
80106cac:	79 92                	jns    80106c40 <create+0xe0>
      panic("create dots");
80106cae:	83 ec 0c             	sub    $0xc,%esp
80106cb1:	68 b9 9b 10 80       	push   $0x80109bb9
80106cb6:	e8 a5 b4 ff ff       	call   80102160 <panic>
    panic("create: ialloc");
80106cbb:	83 ec 0c             	sub    $0xc,%esp
80106cbe:	68 aa 9b 10 80       	push   $0x80109baa
80106cc3:	e8 98 b4 ff ff       	call   80102160 <panic>
    panic("create: dirlink");
80106cc8:	83 ec 0c             	sub    $0xc,%esp
80106ccb:	68 c8 9b 10 80       	push   $0x80109bc8
80106cd0:	e8 8b b4 ff ff       	call   80102160 <panic>
80106cd5:	8d 76 00             	lea    0x0(%esi),%esi
80106cd8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80106cdf:	00 

80106ce0 <sys_dup>:
{
80106ce0:	55                   	push   %ebp
80106ce1:	89 e5                	mov    %esp,%ebp
80106ce3:	56                   	push   %esi
80106ce4:	53                   	push   %ebx
  if(argint(n, &fd) < 0)
80106ce5:	8d 45 f4             	lea    -0xc(%ebp),%eax
{
80106ce8:	83 ec 18             	sub    $0x18,%esp
  if(argint(n, &fd) < 0)
80106ceb:	50                   	push   %eax
80106cec:	6a 00                	push   $0x0
80106cee:	e8 bd fc ff ff       	call   801069b0 <argint>
80106cf3:	83 c4 10             	add    $0x10,%esp
80106cf6:	85 c0                	test   %eax,%eax
80106cf8:	78 36                	js     80106d30 <sys_dup+0x50>
  if(fd < 0 || fd >= NOFILE || (f=myproc()->ofile[fd]) == 0)
80106cfa:	83 7d f4 0f          	cmpl   $0xf,-0xc(%ebp)
80106cfe:	77 30                	ja     80106d30 <sys_dup+0x50>
80106d00:	e8 1b ec ff ff       	call   80105920 <myproc>
80106d05:	8b 55 f4             	mov    -0xc(%ebp),%edx
80106d08:	8b 74 90 28          	mov    0x28(%eax,%edx,4),%esi
80106d0c:	85 f6                	test   %esi,%esi
80106d0e:	74 20                	je     80106d30 <sys_dup+0x50>
  struct proc *curproc = myproc();
80106d10:	e8 0b ec ff ff       	call   80105920 <myproc>
  for(fd = 0; fd < NOFILE; fd++){
80106d15:	31 db                	xor    %ebx,%ebx
80106d17:	90                   	nop
80106d18:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80106d1f:	00 
    if(curproc->ofile[fd] == 0){
80106d20:	8b 54 98 28          	mov    0x28(%eax,%ebx,4),%edx
80106d24:	85 d2                	test   %edx,%edx
80106d26:	74 18                	je     80106d40 <sys_dup+0x60>
  for(fd = 0; fd < NOFILE; fd++){
80106d28:	83 c3 01             	add    $0x1,%ebx
80106d2b:	83 fb 10             	cmp    $0x10,%ebx
80106d2e:	75 f0                	jne    80106d20 <sys_dup+0x40>
    return -1;
80106d30:	bb ff ff ff ff       	mov    $0xffffffff,%ebx
80106d35:	eb 19                	jmp    80106d50 <sys_dup+0x70>
80106d37:	90                   	nop
80106d38:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80106d3f:	00 
  filedup(f);
80106d40:	83 ec 0c             	sub    $0xc,%esp
      curproc->ofile[fd] = f;
80106d43:	89 74 98 28          	mov    %esi,0x28(%eax,%ebx,4)
  filedup(f);
80106d47:	56                   	push   %esi
80106d48:	e8 a3 bf ff ff       	call   80102cf0 <filedup>
  return fd;
80106d4d:	83 c4 10             	add    $0x10,%esp
}
80106d50:	8d 65 f8             	lea    -0x8(%ebp),%esp
80106d53:	89 d8                	mov    %ebx,%eax
80106d55:	5b                   	pop    %ebx
80106d56:	5e                   	pop    %esi
80106d57:	5d                   	pop    %ebp
80106d58:	c3                   	ret
80106d59:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi

80106d60 <sys_read>:
{
80106d60:	55                   	push   %ebp
80106d61:	89 e5                	mov    %esp,%ebp
80106d63:	56                   	push   %esi
80106d64:	53                   	push   %ebx
  if(argint(n, &fd) < 0)
80106d65:	8d 5d f4             	lea    -0xc(%ebp),%ebx
{
80106d68:	83 ec 18             	sub    $0x18,%esp
  if(argint(n, &fd) < 0)
80106d6b:	53                   	push   %ebx
80106d6c:	6a 00                	push   $0x0
80106d6e:	e8 3d fc ff ff       	call   801069b0 <argint>
80106d73:	83 c4 10             	add    $0x10,%esp
80106d76:	85 c0                	test   %eax,%eax
80106d78:	78 5e                	js     80106dd8 <sys_read+0x78>
  if(fd < 0 || fd >= NOFILE || (f=myproc()->ofile[fd]) == 0)
80106d7a:	83 7d f4 0f          	cmpl   $0xf,-0xc(%ebp)
80106d7e:	77 58                	ja     80106dd8 <sys_read+0x78>
80106d80:	e8 9b eb ff ff       	call   80105920 <myproc>
80106d85:	8b 55 f4             	mov    -0xc(%ebp),%edx
80106d88:	8b 74 90 28          	mov    0x28(%eax,%edx,4),%esi
80106d8c:	85 f6                	test   %esi,%esi
80106d8e:	74 48                	je     80106dd8 <sys_read+0x78>
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argptr(1, &p, n) < 0)
80106d90:	83 ec 08             	sub    $0x8,%esp
80106d93:	8d 45 f0             	lea    -0x10(%ebp),%eax
80106d96:	50                   	push   %eax
80106d97:	6a 02                	push   $0x2
80106d99:	e8 12 fc ff ff       	call   801069b0 <argint>
80106d9e:	83 c4 10             	add    $0x10,%esp
80106da1:	85 c0                	test   %eax,%eax
80106da3:	78 33                	js     80106dd8 <sys_read+0x78>
80106da5:	83 ec 04             	sub    $0x4,%esp
80106da8:	ff 75 f0             	push   -0x10(%ebp)
80106dab:	53                   	push   %ebx
80106dac:	6a 01                	push   $0x1
80106dae:	e8 4d fc ff ff       	call   80106a00 <argptr>
80106db3:	83 c4 10             	add    $0x10,%esp
80106db6:	85 c0                	test   %eax,%eax
80106db8:	78 1e                	js     80106dd8 <sys_read+0x78>
  return fileread(f, p, n);
80106dba:	83 ec 04             	sub    $0x4,%esp
80106dbd:	ff 75 f0             	push   -0x10(%ebp)
80106dc0:	ff 75 f4             	push   -0xc(%ebp)
80106dc3:	56                   	push   %esi
80106dc4:	e8 a7 c0 ff ff       	call   80102e70 <fileread>
80106dc9:	83 c4 10             	add    $0x10,%esp
}
80106dcc:	8d 65 f8             	lea    -0x8(%ebp),%esp
80106dcf:	5b                   	pop    %ebx
80106dd0:	5e                   	pop    %esi
80106dd1:	5d                   	pop    %ebp
80106dd2:	c3                   	ret
80106dd3:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
    return -1;
80106dd8:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106ddd:	eb ed                	jmp    80106dcc <sys_read+0x6c>
80106ddf:	90                   	nop

80106de0 <sys_write>:
{
80106de0:	55                   	push   %ebp
80106de1:	89 e5                	mov    %esp,%ebp
80106de3:	56                   	push   %esi
80106de4:	53                   	push   %ebx
  if(argint(n, &fd) < 0)
80106de5:	8d 5d f4             	lea    -0xc(%ebp),%ebx
{
80106de8:	83 ec 18             	sub    $0x18,%esp
  if(argint(n, &fd) < 0)
80106deb:	53                   	push   %ebx
80106dec:	6a 00                	push   $0x0
80106dee:	e8 bd fb ff ff       	call   801069b0 <argint>
80106df3:	83 c4 10             	add    $0x10,%esp
80106df6:	85 c0                	test   %eax,%eax
80106df8:	78 5e                	js     80106e58 <sys_write+0x78>
  if(fd < 0 || fd >= NOFILE || (f=myproc()->ofile[fd]) == 0)
80106dfa:	83 7d f4 0f          	cmpl   $0xf,-0xc(%ebp)
80106dfe:	77 58                	ja     80106e58 <sys_write+0x78>
80106e00:	e8 1b eb ff ff       	call   80105920 <myproc>
80106e05:	8b 55 f4             	mov    -0xc(%ebp),%edx
80106e08:	8b 74 90 28          	mov    0x28(%eax,%edx,4),%esi
80106e0c:	85 f6                	test   %esi,%esi
80106e0e:	74 48                	je     80106e58 <sys_write+0x78>
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argptr(1, &p, n) < 0)
80106e10:	83 ec 08             	sub    $0x8,%esp
80106e13:	8d 45 f0             	lea    -0x10(%ebp),%eax
80106e16:	50                   	push   %eax
80106e17:	6a 02                	push   $0x2
80106e19:	e8 92 fb ff ff       	call   801069b0 <argint>
80106e1e:	83 c4 10             	add    $0x10,%esp
80106e21:	85 c0                	test   %eax,%eax
80106e23:	78 33                	js     80106e58 <sys_write+0x78>
80106e25:	83 ec 04             	sub    $0x4,%esp
80106e28:	ff 75 f0             	push   -0x10(%ebp)
80106e2b:	53                   	push   %ebx
80106e2c:	6a 01                	push   $0x1
80106e2e:	e8 cd fb ff ff       	call   80106a00 <argptr>
80106e33:	83 c4 10             	add    $0x10,%esp
80106e36:	85 c0                	test   %eax,%eax
80106e38:	78 1e                	js     80106e58 <sys_write+0x78>
  return filewrite(f, p, n);
80106e3a:	83 ec 04             	sub    $0x4,%esp
80106e3d:	ff 75 f0             	push   -0x10(%ebp)
80106e40:	ff 75 f4             	push   -0xc(%ebp)
80106e43:	56                   	push   %esi
80106e44:	e8 b7 c0 ff ff       	call   80102f00 <filewrite>
80106e49:	83 c4 10             	add    $0x10,%esp
}
80106e4c:	8d 65 f8             	lea    -0x8(%ebp),%esp
80106e4f:	5b                   	pop    %ebx
80106e50:	5e                   	pop    %esi
80106e51:	5d                   	pop    %ebp
80106e52:	c3                   	ret
80106e53:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
    return -1;
80106e58:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106e5d:	eb ed                	jmp    80106e4c <sys_write+0x6c>
80106e5f:	90                   	nop

80106e60 <sys_close>:
{
80106e60:	55                   	push   %ebp
80106e61:	89 e5                	mov    %esp,%ebp
80106e63:	56                   	push   %esi
80106e64:	53                   	push   %ebx
  if(argint(n, &fd) < 0)
80106e65:	8d 45 f4             	lea    -0xc(%ebp),%eax
{
80106e68:	83 ec 18             	sub    $0x18,%esp
  if(argint(n, &fd) < 0)
80106e6b:	50                   	push   %eax
80106e6c:	6a 00                	push   $0x0
80106e6e:	e8 3d fb ff ff       	call   801069b0 <argint>
80106e73:	83 c4 10             	add    $0x10,%esp
80106e76:	85 c0                	test   %eax,%eax
80106e78:	78 3e                	js     80106eb8 <sys_close+0x58>
  if(fd < 0 || fd >= NOFILE || (f=myproc()->ofile[fd]) == 0)
80106e7a:	83 7d f4 0f          	cmpl   $0xf,-0xc(%ebp)
80106e7e:	77 38                	ja     80106eb8 <sys_close+0x58>
80106e80:	e8 9b ea ff ff       	call   80105920 <myproc>
80106e85:	8b 55 f4             	mov    -0xc(%ebp),%edx
80106e88:	8d 5a 08             	lea    0x8(%edx),%ebx
80106e8b:	8b 74 98 08          	mov    0x8(%eax,%ebx,4),%esi
80106e8f:	85 f6                	test   %esi,%esi
80106e91:	74 25                	je     80106eb8 <sys_close+0x58>
  myproc()->ofile[fd] = 0;
80106e93:	e8 88 ea ff ff       	call   80105920 <myproc>
  fileclose(f);
80106e98:	83 ec 0c             	sub    $0xc,%esp
  myproc()->ofile[fd] = 0;
80106e9b:	c7 44 98 08 00 00 00 	movl   $0x0,0x8(%eax,%ebx,4)
80106ea2:	00 
  fileclose(f);
80106ea3:	56                   	push   %esi
80106ea4:	e8 97 be ff ff       	call   80102d40 <fileclose>
  return 0;
80106ea9:	83 c4 10             	add    $0x10,%esp
80106eac:	31 c0                	xor    %eax,%eax
}
80106eae:	8d 65 f8             	lea    -0x8(%ebp),%esp
80106eb1:	5b                   	pop    %ebx
80106eb2:	5e                   	pop    %esi
80106eb3:	5d                   	pop    %ebp
80106eb4:	c3                   	ret
80106eb5:	8d 76 00             	lea    0x0(%esi),%esi
    return -1;
80106eb8:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106ebd:	eb ef                	jmp    80106eae <sys_close+0x4e>
80106ebf:	90                   	nop

80106ec0 <sys_fstat>:
{
80106ec0:	55                   	push   %ebp
80106ec1:	89 e5                	mov    %esp,%ebp
80106ec3:	56                   	push   %esi
80106ec4:	53                   	push   %ebx
  if(argint(n, &fd) < 0)
80106ec5:	8d 5d f4             	lea    -0xc(%ebp),%ebx
{
80106ec8:	83 ec 18             	sub    $0x18,%esp
  if(argint(n, &fd) < 0)
80106ecb:	53                   	push   %ebx
80106ecc:	6a 00                	push   $0x0
80106ece:	e8 dd fa ff ff       	call   801069b0 <argint>
80106ed3:	83 c4 10             	add    $0x10,%esp
80106ed6:	85 c0                	test   %eax,%eax
80106ed8:	78 46                	js     80106f20 <sys_fstat+0x60>
  if(fd < 0 || fd >= NOFILE || (f=myproc()->ofile[fd]) == 0)
80106eda:	83 7d f4 0f          	cmpl   $0xf,-0xc(%ebp)
80106ede:	77 40                	ja     80106f20 <sys_fstat+0x60>
80106ee0:	e8 3b ea ff ff       	call   80105920 <myproc>
80106ee5:	8b 55 f4             	mov    -0xc(%ebp),%edx
80106ee8:	8b 74 90 28          	mov    0x28(%eax,%edx,4),%esi
80106eec:	85 f6                	test   %esi,%esi
80106eee:	74 30                	je     80106f20 <sys_fstat+0x60>
  if(argfd(0, 0, &f) < 0 || argptr(1, (void*)&st, sizeof(*st)) < 0)
80106ef0:	83 ec 04             	sub    $0x4,%esp
80106ef3:	6a 14                	push   $0x14
80106ef5:	53                   	push   %ebx
80106ef6:	6a 01                	push   $0x1
80106ef8:	e8 03 fb ff ff       	call   80106a00 <argptr>
80106efd:	83 c4 10             	add    $0x10,%esp
80106f00:	85 c0                	test   %eax,%eax
80106f02:	78 1c                	js     80106f20 <sys_fstat+0x60>
  return filestat(f, st);
80106f04:	83 ec 08             	sub    $0x8,%esp
80106f07:	ff 75 f4             	push   -0xc(%ebp)
80106f0a:	56                   	push   %esi
80106f0b:	e8 10 bf ff ff       	call   80102e20 <filestat>
80106f10:	83 c4 10             	add    $0x10,%esp
}
80106f13:	8d 65 f8             	lea    -0x8(%ebp),%esp
80106f16:	5b                   	pop    %ebx
80106f17:	5e                   	pop    %esi
80106f18:	5d                   	pop    %ebp
80106f19:	c3                   	ret
80106f1a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
    return -1;
80106f20:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106f25:	eb ec                	jmp    80106f13 <sys_fstat+0x53>
80106f27:	90                   	nop
80106f28:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80106f2f:	00 

80106f30 <sys_link>:
{
80106f30:	55                   	push   %ebp
80106f31:	89 e5                	mov    %esp,%ebp
80106f33:	57                   	push   %edi
80106f34:	56                   	push   %esi
  if(argstr(0, &old) < 0 || argstr(1, &new) < 0)
80106f35:	8d 45 d4             	lea    -0x2c(%ebp),%eax
{
80106f38:	53                   	push   %ebx
80106f39:	83 ec 34             	sub    $0x34,%esp
  if(argstr(0, &old) < 0 || argstr(1, &new) < 0)
80106f3c:	50                   	push   %eax
80106f3d:	6a 00                	push   $0x0
80106f3f:	e8 2c fb ff ff       	call   80106a70 <argstr>
80106f44:	83 c4 10             	add    $0x10,%esp
80106f47:	85 c0                	test   %eax,%eax
80106f49:	0f 88 fb 00 00 00    	js     8010704a <sys_link+0x11a>
80106f4f:	83 ec 08             	sub    $0x8,%esp
80106f52:	8d 45 d0             	lea    -0x30(%ebp),%eax
80106f55:	50                   	push   %eax
80106f56:	6a 01                	push   $0x1
80106f58:	e8 13 fb ff ff       	call   80106a70 <argstr>
80106f5d:	83 c4 10             	add    $0x10,%esp
80106f60:	85 c0                	test   %eax,%eax
80106f62:	0f 88 e2 00 00 00    	js     8010704a <sys_link+0x11a>
  begin_op();
80106f68:	e8 33 dd ff ff       	call   80104ca0 <begin_op>
  if((ip = namei(old)) == 0){
80106f6d:	83 ec 0c             	sub    $0xc,%esp
80106f70:	ff 75 d4             	push   -0x2c(%ebp)
80106f73:	e8 d8 cf ff ff       	call   80103f50 <namei>
80106f78:	83 c4 10             	add    $0x10,%esp
80106f7b:	89 c3                	mov    %eax,%ebx
80106f7d:	85 c0                	test   %eax,%eax
80106f7f:	0f 84 df 00 00 00    	je     80107064 <sys_link+0x134>
  ilock(ip);
80106f85:	83 ec 0c             	sub    $0xc,%esp
80106f88:	50                   	push   %eax
80106f89:	e8 a2 c6 ff ff       	call   80103630 <ilock>
  if(ip->type == T_DIR){
80106f8e:	83 c4 10             	add    $0x10,%esp
80106f91:	66 83 7b 50 01       	cmpw   $0x1,0x50(%ebx)
80106f96:	0f 84 b5 00 00 00    	je     80107051 <sys_link+0x121>
  iupdate(ip);
80106f9c:	83 ec 0c             	sub    $0xc,%esp
  ip->nlink++;
80106f9f:	66 83 43 56 01       	addw   $0x1,0x56(%ebx)
  if((dp = nameiparent(new, name)) == 0)
80106fa4:	8d 7d da             	lea    -0x26(%ebp),%edi
  iupdate(ip);
80106fa7:	53                   	push   %ebx
80106fa8:	e8 c3 c5 ff ff       	call   80103570 <iupdate>
  iunlock(ip);
80106fad:	89 1c 24             	mov    %ebx,(%esp)
80106fb0:	e8 5b c7 ff ff       	call   80103710 <iunlock>
  if((dp = nameiparent(new, name)) == 0)
80106fb5:	58                   	pop    %eax
80106fb6:	5a                   	pop    %edx
80106fb7:	57                   	push   %edi
80106fb8:	ff 75 d0             	push   -0x30(%ebp)
80106fbb:	e8 b0 cf ff ff       	call   80103f70 <nameiparent>
80106fc0:	83 c4 10             	add    $0x10,%esp
80106fc3:	89 c6                	mov    %eax,%esi
80106fc5:	85 c0                	test   %eax,%eax
80106fc7:	74 5b                	je     80107024 <sys_link+0xf4>
  ilock(dp);
80106fc9:	83 ec 0c             	sub    $0xc,%esp
80106fcc:	50                   	push   %eax
80106fcd:	e8 5e c6 ff ff       	call   80103630 <ilock>
  if(dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0){
80106fd2:	8b 03                	mov    (%ebx),%eax
80106fd4:	83 c4 10             	add    $0x10,%esp
80106fd7:	39 06                	cmp    %eax,(%esi)
80106fd9:	75 3d                	jne    80107018 <sys_link+0xe8>
80106fdb:	83 ec 04             	sub    $0x4,%esp
80106fde:	ff 73 04             	push   0x4(%ebx)
80106fe1:	57                   	push   %edi
80106fe2:	56                   	push   %esi
80106fe3:	e8 a8 ce ff ff       	call   80103e90 <dirlink>
80106fe8:	83 c4 10             	add    $0x10,%esp
80106feb:	85 c0                	test   %eax,%eax
80106fed:	78 29                	js     80107018 <sys_link+0xe8>
  iunlockput(dp);
80106fef:	83 ec 0c             	sub    $0xc,%esp
80106ff2:	56                   	push   %esi
80106ff3:	e8 d8 c8 ff ff       	call   801038d0 <iunlockput>
  iput(ip);
80106ff8:	89 1c 24             	mov    %ebx,(%esp)
80106ffb:	e8 60 c7 ff ff       	call   80103760 <iput>
  end_op();
80107000:	e8 0b dd ff ff       	call   80104d10 <end_op>
  return 0;
80107005:	83 c4 10             	add    $0x10,%esp
80107008:	31 c0                	xor    %eax,%eax
}
8010700a:	8d 65 f4             	lea    -0xc(%ebp),%esp
8010700d:	5b                   	pop    %ebx
8010700e:	5e                   	pop    %esi
8010700f:	5f                   	pop    %edi
80107010:	5d                   	pop    %ebp
80107011:	c3                   	ret
80107012:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
    iunlockput(dp);
80107018:	83 ec 0c             	sub    $0xc,%esp
8010701b:	56                   	push   %esi
8010701c:	e8 af c8 ff ff       	call   801038d0 <iunlockput>
    goto bad;
80107021:	83 c4 10             	add    $0x10,%esp
  ilock(ip);
80107024:	83 ec 0c             	sub    $0xc,%esp
80107027:	53                   	push   %ebx
80107028:	e8 03 c6 ff ff       	call   80103630 <ilock>
  ip->nlink--;
8010702d:	66 83 6b 56 01       	subw   $0x1,0x56(%ebx)
  iupdate(ip);
80107032:	89 1c 24             	mov    %ebx,(%esp)
80107035:	e8 36 c5 ff ff       	call   80103570 <iupdate>
  iunlockput(ip);
8010703a:	89 1c 24             	mov    %ebx,(%esp)
8010703d:	e8 8e c8 ff ff       	call   801038d0 <iunlockput>
  end_op();
80107042:	e8 c9 dc ff ff       	call   80104d10 <end_op>
  return -1;
80107047:	83 c4 10             	add    $0x10,%esp
    return -1;
8010704a:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010704f:	eb b9                	jmp    8010700a <sys_link+0xda>
    iunlockput(ip);
80107051:	83 ec 0c             	sub    $0xc,%esp
80107054:	53                   	push   %ebx
80107055:	e8 76 c8 ff ff       	call   801038d0 <iunlockput>
    end_op();
8010705a:	e8 b1 dc ff ff       	call   80104d10 <end_op>
    return -1;
8010705f:	83 c4 10             	add    $0x10,%esp
80107062:	eb e6                	jmp    8010704a <sys_link+0x11a>
    end_op();
80107064:	e8 a7 dc ff ff       	call   80104d10 <end_op>
    return -1;
80107069:	eb df                	jmp    8010704a <sys_link+0x11a>
8010706b:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi

80107070 <sys_unlink>:
{
80107070:	55                   	push   %ebp
80107071:	89 e5                	mov    %esp,%ebp
80107073:	57                   	push   %edi
80107074:	56                   	push   %esi
  if(argstr(0, &path) < 0)
80107075:	8d 45 c0             	lea    -0x40(%ebp),%eax
{
80107078:	53                   	push   %ebx
80107079:	83 ec 54             	sub    $0x54,%esp
  if(argstr(0, &path) < 0)
8010707c:	50                   	push   %eax
8010707d:	6a 00                	push   $0x0
8010707f:	e8 ec f9 ff ff       	call   80106a70 <argstr>
80107084:	83 c4 10             	add    $0x10,%esp
80107087:	85 c0                	test   %eax,%eax
80107089:	0f 88 54 01 00 00    	js     801071e3 <sys_unlink+0x173>
  begin_op();
8010708f:	e8 0c dc ff ff       	call   80104ca0 <begin_op>
  if((dp = nameiparent(path, name)) == 0){
80107094:	8d 5d ca             	lea    -0x36(%ebp),%ebx
80107097:	83 ec 08             	sub    $0x8,%esp
8010709a:	53                   	push   %ebx
8010709b:	ff 75 c0             	push   -0x40(%ebp)
8010709e:	e8 cd ce ff ff       	call   80103f70 <nameiparent>
801070a3:	83 c4 10             	add    $0x10,%esp
801070a6:	89 45 b4             	mov    %eax,-0x4c(%ebp)
801070a9:	85 c0                	test   %eax,%eax
801070ab:	0f 84 58 01 00 00    	je     80107209 <sys_unlink+0x199>
  ilock(dp);
801070b1:	8b 7d b4             	mov    -0x4c(%ebp),%edi
801070b4:	83 ec 0c             	sub    $0xc,%esp
801070b7:	57                   	push   %edi
801070b8:	e8 73 c5 ff ff       	call   80103630 <ilock>
  if(namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
801070bd:	58                   	pop    %eax
801070be:	5a                   	pop    %edx
801070bf:	68 c6 9b 10 80       	push   $0x80109bc6
801070c4:	53                   	push   %ebx
801070c5:	e8 a6 ca ff ff       	call   80103b70 <namecmp>
801070ca:	83 c4 10             	add    $0x10,%esp
801070cd:	85 c0                	test   %eax,%eax
801070cf:	0f 84 fb 00 00 00    	je     801071d0 <sys_unlink+0x160>
801070d5:	83 ec 08             	sub    $0x8,%esp
801070d8:	68 c5 9b 10 80       	push   $0x80109bc5
801070dd:	53                   	push   %ebx
801070de:	e8 8d ca ff ff       	call   80103b70 <namecmp>
801070e3:	83 c4 10             	add    $0x10,%esp
801070e6:	85 c0                	test   %eax,%eax
801070e8:	0f 84 e2 00 00 00    	je     801071d0 <sys_unlink+0x160>
  if((ip = dirlookup(dp, name, &off)) == 0)
801070ee:	83 ec 04             	sub    $0x4,%esp
801070f1:	8d 45 c4             	lea    -0x3c(%ebp),%eax
801070f4:	50                   	push   %eax
801070f5:	53                   	push   %ebx
801070f6:	57                   	push   %edi
801070f7:	e8 94 ca ff ff       	call   80103b90 <dirlookup>
801070fc:	83 c4 10             	add    $0x10,%esp
801070ff:	89 c3                	mov    %eax,%ebx
80107101:	85 c0                	test   %eax,%eax
80107103:	0f 84 c7 00 00 00    	je     801071d0 <sys_unlink+0x160>
  ilock(ip);
80107109:	83 ec 0c             	sub    $0xc,%esp
8010710c:	50                   	push   %eax
8010710d:	e8 1e c5 ff ff       	call   80103630 <ilock>
  if(ip->nlink < 1)
80107112:	83 c4 10             	add    $0x10,%esp
80107115:	66 83 7b 56 00       	cmpw   $0x0,0x56(%ebx)
8010711a:	0f 8e fd 00 00 00    	jle    8010721d <sys_unlink+0x1ad>
  if(ip->type == T_DIR && !isdirempty(ip)){
80107120:	8d 7d d8             	lea    -0x28(%ebp),%edi
80107123:	66 83 7b 50 01       	cmpw   $0x1,0x50(%ebx)
80107128:	74 66                	je     80107190 <sys_unlink+0x120>
  memset(&de, 0, sizeof(de));
8010712a:	83 ec 04             	sub    $0x4,%esp
8010712d:	6a 10                	push   $0x10
8010712f:	6a 00                	push   $0x0
80107131:	57                   	push   %edi
80107132:	e8 a9 f5 ff ff       	call   801066e0 <memset>
  if(writei(dp, (char*)&de, off, sizeof(de)) != sizeof(de))
80107137:	6a 10                	push   $0x10
80107139:	ff 75 c4             	push   -0x3c(%ebp)
8010713c:	57                   	push   %edi
8010713d:	ff 75 b4             	push   -0x4c(%ebp)
80107140:	e8 0b c9 ff ff       	call   80103a50 <writei>
80107145:	83 c4 20             	add    $0x20,%esp
80107148:	83 f8 10             	cmp    $0x10,%eax
8010714b:	0f 85 d9 00 00 00    	jne    8010722a <sys_unlink+0x1ba>
  if(ip->type == T_DIR){
80107151:	66 83 7b 50 01       	cmpw   $0x1,0x50(%ebx)
80107156:	0f 84 94 00 00 00    	je     801071f0 <sys_unlink+0x180>
  iunlockput(dp);
8010715c:	83 ec 0c             	sub    $0xc,%esp
8010715f:	ff 75 b4             	push   -0x4c(%ebp)
80107162:	e8 69 c7 ff ff       	call   801038d0 <iunlockput>
  ip->nlink--;
80107167:	66 83 6b 56 01       	subw   $0x1,0x56(%ebx)
  iupdate(ip);
8010716c:	89 1c 24             	mov    %ebx,(%esp)
8010716f:	e8 fc c3 ff ff       	call   80103570 <iupdate>
  iunlockput(ip);
80107174:	89 1c 24             	mov    %ebx,(%esp)
80107177:	e8 54 c7 ff ff       	call   801038d0 <iunlockput>
  end_op();
8010717c:	e8 8f db ff ff       	call   80104d10 <end_op>
  return 0;
80107181:	83 c4 10             	add    $0x10,%esp
80107184:	31 c0                	xor    %eax,%eax
}
80107186:	8d 65 f4             	lea    -0xc(%ebp),%esp
80107189:	5b                   	pop    %ebx
8010718a:	5e                   	pop    %esi
8010718b:	5f                   	pop    %edi
8010718c:	5d                   	pop    %ebp
8010718d:	c3                   	ret
8010718e:	66 90                	xchg   %ax,%ax
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
80107190:	83 7b 58 20          	cmpl   $0x20,0x58(%ebx)
80107194:	76 94                	jbe    8010712a <sys_unlink+0xba>
80107196:	be 20 00 00 00       	mov    $0x20,%esi
8010719b:	eb 0b                	jmp    801071a8 <sys_unlink+0x138>
8010719d:	8d 76 00             	lea    0x0(%esi),%esi
801071a0:	83 c6 10             	add    $0x10,%esi
801071a3:	3b 73 58             	cmp    0x58(%ebx),%esi
801071a6:	73 82                	jae    8010712a <sys_unlink+0xba>
    if(readi(dp, (char*)&de, off, sizeof(de)) != sizeof(de))
801071a8:	6a 10                	push   $0x10
801071aa:	56                   	push   %esi
801071ab:	57                   	push   %edi
801071ac:	53                   	push   %ebx
801071ad:	e8 9e c7 ff ff       	call   80103950 <readi>
801071b2:	83 c4 10             	add    $0x10,%esp
801071b5:	83 f8 10             	cmp    $0x10,%eax
801071b8:	75 56                	jne    80107210 <sys_unlink+0x1a0>
    if(de.inum != 0)
801071ba:	66 83 7d d8 00       	cmpw   $0x0,-0x28(%ebp)
801071bf:	74 df                	je     801071a0 <sys_unlink+0x130>
    iunlockput(ip);
801071c1:	83 ec 0c             	sub    $0xc,%esp
801071c4:	53                   	push   %ebx
801071c5:	e8 06 c7 ff ff       	call   801038d0 <iunlockput>
    goto bad;
801071ca:	83 c4 10             	add    $0x10,%esp
801071cd:	8d 76 00             	lea    0x0(%esi),%esi
  iunlockput(dp);
801071d0:	83 ec 0c             	sub    $0xc,%esp
801071d3:	ff 75 b4             	push   -0x4c(%ebp)
801071d6:	e8 f5 c6 ff ff       	call   801038d0 <iunlockput>
  end_op();
801071db:	e8 30 db ff ff       	call   80104d10 <end_op>
  return -1;
801071e0:	83 c4 10             	add    $0x10,%esp
    return -1;
801071e3:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801071e8:	eb 9c                	jmp    80107186 <sys_unlink+0x116>
801071ea:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
    dp->nlink--;
801071f0:	8b 45 b4             	mov    -0x4c(%ebp),%eax
    iupdate(dp);
801071f3:	83 ec 0c             	sub    $0xc,%esp
    dp->nlink--;
801071f6:	66 83 68 56 01       	subw   $0x1,0x56(%eax)
    iupdate(dp);
801071fb:	50                   	push   %eax
801071fc:	e8 6f c3 ff ff       	call   80103570 <iupdate>
80107201:	83 c4 10             	add    $0x10,%esp
80107204:	e9 53 ff ff ff       	jmp    8010715c <sys_unlink+0xec>
    end_op();
80107209:	e8 02 db ff ff       	call   80104d10 <end_op>
    return -1;
8010720e:	eb d3                	jmp    801071e3 <sys_unlink+0x173>
      panic("isdirempty: readi");
80107210:	83 ec 0c             	sub    $0xc,%esp
80107213:	68 ea 9b 10 80       	push   $0x80109bea
80107218:	e8 43 af ff ff       	call   80102160 <panic>
    panic("unlink: nlink < 1");
8010721d:	83 ec 0c             	sub    $0xc,%esp
80107220:	68 d8 9b 10 80       	push   $0x80109bd8
80107225:	e8 36 af ff ff       	call   80102160 <panic>
    panic("unlink: writei");
8010722a:	83 ec 0c             	sub    $0xc,%esp
8010722d:	68 fc 9b 10 80       	push   $0x80109bfc
80107232:	e8 29 af ff ff       	call   80102160 <panic>
80107237:	90                   	nop
80107238:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010723f:	00 

80107240 <sys_open>:

int
sys_open(void)
{
80107240:	55                   	push   %ebp
80107241:	89 e5                	mov    %esp,%ebp
80107243:	57                   	push   %edi
80107244:	56                   	push   %esi
  char *path;
  int fd, omode;
  struct file *f;
  struct inode *ip;

  if(argstr(0, &path) < 0 || argint(1, &omode) < 0)
80107245:	8d 45 e0             	lea    -0x20(%ebp),%eax
{
80107248:	53                   	push   %ebx
80107249:	83 ec 24             	sub    $0x24,%esp
  if(argstr(0, &path) < 0 || argint(1, &omode) < 0)
8010724c:	50                   	push   %eax
8010724d:	6a 00                	push   $0x0
8010724f:	e8 1c f8 ff ff       	call   80106a70 <argstr>
80107254:	83 c4 10             	add    $0x10,%esp
80107257:	85 c0                	test   %eax,%eax
80107259:	0f 88 8e 00 00 00    	js     801072ed <sys_open+0xad>
8010725f:	83 ec 08             	sub    $0x8,%esp
80107262:	8d 45 e4             	lea    -0x1c(%ebp),%eax
80107265:	50                   	push   %eax
80107266:	6a 01                	push   $0x1
80107268:	e8 43 f7 ff ff       	call   801069b0 <argint>
8010726d:	83 c4 10             	add    $0x10,%esp
80107270:	85 c0                	test   %eax,%eax
80107272:	78 79                	js     801072ed <sys_open+0xad>
    return -1;

  begin_op();
80107274:	e8 27 da ff ff       	call   80104ca0 <begin_op>

  if(omode & O_CREATE){
    ip = create(path, T_FILE, 0, 0);
80107279:	8b 45 e0             	mov    -0x20(%ebp),%eax
  if(omode & O_CREATE){
8010727c:	f6 45 e5 02          	testb  $0x2,-0x1b(%ebp)
80107280:	75 76                	jne    801072f8 <sys_open+0xb8>
    if(ip == 0){
      end_op();
      return -1;
    }
  } else {
    if((ip = namei(path)) == 0){
80107282:	83 ec 0c             	sub    $0xc,%esp
80107285:	50                   	push   %eax
80107286:	e8 c5 cc ff ff       	call   80103f50 <namei>
8010728b:	83 c4 10             	add    $0x10,%esp
8010728e:	89 c7                	mov    %eax,%edi
80107290:	85 c0                	test   %eax,%eax
80107292:	74 7e                	je     80107312 <sys_open+0xd2>
      end_op();
      return -1;
    }
    ilock(ip);
80107294:	83 ec 0c             	sub    $0xc,%esp
80107297:	50                   	push   %eax
80107298:	e8 93 c3 ff ff       	call   80103630 <ilock>
    if(ip->type == T_DIR && omode != O_RDONLY){
8010729d:	83 c4 10             	add    $0x10,%esp
801072a0:	66 83 7f 50 01       	cmpw   $0x1,0x50(%edi)
801072a5:	0f 84 bd 00 00 00    	je     80107368 <sys_open+0x128>
      end_op();
      return -1;
    }
  }

  if((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0){
801072ab:	e8 d0 b9 ff ff       	call   80102c80 <filealloc>
801072b0:	89 c6                	mov    %eax,%esi
801072b2:	85 c0                	test   %eax,%eax
801072b4:	74 26                	je     801072dc <sys_open+0x9c>
  struct proc *curproc = myproc();
801072b6:	e8 65 e6 ff ff       	call   80105920 <myproc>
  for(fd = 0; fd < NOFILE; fd++){
801072bb:	31 db                	xor    %ebx,%ebx
801072bd:	8d 76 00             	lea    0x0(%esi),%esi
    if(curproc->ofile[fd] == 0){
801072c0:	8b 54 98 28          	mov    0x28(%eax,%ebx,4),%edx
801072c4:	85 d2                	test   %edx,%edx
801072c6:	74 58                	je     80107320 <sys_open+0xe0>
  for(fd = 0; fd < NOFILE; fd++){
801072c8:	83 c3 01             	add    $0x1,%ebx
801072cb:	83 fb 10             	cmp    $0x10,%ebx
801072ce:	75 f0                	jne    801072c0 <sys_open+0x80>
    if(f)
      fileclose(f);
801072d0:	83 ec 0c             	sub    $0xc,%esp
801072d3:	56                   	push   %esi
801072d4:	e8 67 ba ff ff       	call   80102d40 <fileclose>
801072d9:	83 c4 10             	add    $0x10,%esp
    iunlockput(ip);
801072dc:	83 ec 0c             	sub    $0xc,%esp
801072df:	57                   	push   %edi
801072e0:	e8 eb c5 ff ff       	call   801038d0 <iunlockput>
    end_op();
801072e5:	e8 26 da ff ff       	call   80104d10 <end_op>
    return -1;
801072ea:	83 c4 10             	add    $0x10,%esp
    return -1;
801072ed:	bb ff ff ff ff       	mov    $0xffffffff,%ebx
801072f2:	eb 65                	jmp    80107359 <sys_open+0x119>
801072f4:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
    ip = create(path, T_FILE, 0, 0);
801072f8:	83 ec 0c             	sub    $0xc,%esp
801072fb:	31 c9                	xor    %ecx,%ecx
801072fd:	ba 02 00 00 00       	mov    $0x2,%edx
80107302:	6a 00                	push   $0x0
80107304:	e8 57 f8 ff ff       	call   80106b60 <create>
    if(ip == 0){
80107309:	83 c4 10             	add    $0x10,%esp
    ip = create(path, T_FILE, 0, 0);
8010730c:	89 c7                	mov    %eax,%edi
    if(ip == 0){
8010730e:	85 c0                	test   %eax,%eax
80107310:	75 99                	jne    801072ab <sys_open+0x6b>
      end_op();
80107312:	e8 f9 d9 ff ff       	call   80104d10 <end_op>
      return -1;
80107317:	eb d4                	jmp    801072ed <sys_open+0xad>
80107319:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  }
  iunlock(ip);
80107320:	83 ec 0c             	sub    $0xc,%esp
      curproc->ofile[fd] = f;
80107323:	89 74 98 28          	mov    %esi,0x28(%eax,%ebx,4)
  iunlock(ip);
80107327:	57                   	push   %edi
80107328:	e8 e3 c3 ff ff       	call   80103710 <iunlock>
  end_op();
8010732d:	e8 de d9 ff ff       	call   80104d10 <end_op>

  f->type = FD_INODE;
80107332:	c7 06 02 00 00 00    	movl   $0x2,(%esi)
  f->ip = ip;
  f->off = 0;
  f->readable = !(omode & O_WRONLY);
80107338:	8b 55 e4             	mov    -0x1c(%ebp),%edx
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
8010733b:	83 c4 10             	add    $0x10,%esp
  f->ip = ip;
8010733e:	89 7e 10             	mov    %edi,0x10(%esi)
  f->readable = !(omode & O_WRONLY);
80107341:	89 d0                	mov    %edx,%eax
  f->off = 0;
80107343:	c7 46 14 00 00 00 00 	movl   $0x0,0x14(%esi)
  f->readable = !(omode & O_WRONLY);
8010734a:	f7 d0                	not    %eax
8010734c:	83 e0 01             	and    $0x1,%eax
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
8010734f:	83 e2 03             	and    $0x3,%edx
  f->readable = !(omode & O_WRONLY);
80107352:	88 46 08             	mov    %al,0x8(%esi)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
80107355:	0f 95 46 09          	setne  0x9(%esi)
  return fd;
}
80107359:	8d 65 f4             	lea    -0xc(%ebp),%esp
8010735c:	89 d8                	mov    %ebx,%eax
8010735e:	5b                   	pop    %ebx
8010735f:	5e                   	pop    %esi
80107360:	5f                   	pop    %edi
80107361:	5d                   	pop    %ebp
80107362:	c3                   	ret
80107363:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
    if(ip->type == T_DIR && omode != O_RDONLY){
80107368:	8b 4d e4             	mov    -0x1c(%ebp),%ecx
8010736b:	85 c9                	test   %ecx,%ecx
8010736d:	0f 84 38 ff ff ff    	je     801072ab <sys_open+0x6b>
80107373:	e9 64 ff ff ff       	jmp    801072dc <sys_open+0x9c>
80107378:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010737f:	00 

80107380 <sys_mkdir>:

int
sys_mkdir(void)
{
80107380:	55                   	push   %ebp
80107381:	89 e5                	mov    %esp,%ebp
80107383:	83 ec 18             	sub    $0x18,%esp
  char *path;
  struct inode *ip;

  begin_op();
80107386:	e8 15 d9 ff ff       	call   80104ca0 <begin_op>
  if(argstr(0, &path) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0){
8010738b:	83 ec 08             	sub    $0x8,%esp
8010738e:	8d 45 f4             	lea    -0xc(%ebp),%eax
80107391:	50                   	push   %eax
80107392:	6a 00                	push   $0x0
80107394:	e8 d7 f6 ff ff       	call   80106a70 <argstr>
80107399:	83 c4 10             	add    $0x10,%esp
8010739c:	85 c0                	test   %eax,%eax
8010739e:	78 30                	js     801073d0 <sys_mkdir+0x50>
801073a0:	83 ec 0c             	sub    $0xc,%esp
801073a3:	8b 45 f4             	mov    -0xc(%ebp),%eax
801073a6:	31 c9                	xor    %ecx,%ecx
801073a8:	ba 01 00 00 00       	mov    $0x1,%edx
801073ad:	6a 00                	push   $0x0
801073af:	e8 ac f7 ff ff       	call   80106b60 <create>
801073b4:	83 c4 10             	add    $0x10,%esp
801073b7:	85 c0                	test   %eax,%eax
801073b9:	74 15                	je     801073d0 <sys_mkdir+0x50>
    end_op();
    return -1;
  }
  iunlockput(ip);
801073bb:	83 ec 0c             	sub    $0xc,%esp
801073be:	50                   	push   %eax
801073bf:	e8 0c c5 ff ff       	call   801038d0 <iunlockput>
  end_op();
801073c4:	e8 47 d9 ff ff       	call   80104d10 <end_op>
  return 0;
801073c9:	83 c4 10             	add    $0x10,%esp
801073cc:	31 c0                	xor    %eax,%eax
}
801073ce:	c9                   	leave
801073cf:	c3                   	ret
    end_op();
801073d0:	e8 3b d9 ff ff       	call   80104d10 <end_op>
    return -1;
801073d5:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
801073da:	c9                   	leave
801073db:	c3                   	ret
801073dc:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi

801073e0 <sys_mknod>:

int
sys_mknod(void)
{
801073e0:	55                   	push   %ebp
801073e1:	89 e5                	mov    %esp,%ebp
801073e3:	83 ec 18             	sub    $0x18,%esp
  struct inode *ip;
  char *path;
  int major, minor;

  begin_op();
801073e6:	e8 b5 d8 ff ff       	call   80104ca0 <begin_op>
  if((argstr(0, &path)) < 0 ||
801073eb:	83 ec 08             	sub    $0x8,%esp
801073ee:	8d 45 ec             	lea    -0x14(%ebp),%eax
801073f1:	50                   	push   %eax
801073f2:	6a 00                	push   $0x0
801073f4:	e8 77 f6 ff ff       	call   80106a70 <argstr>
801073f9:	83 c4 10             	add    $0x10,%esp
801073fc:	85 c0                	test   %eax,%eax
801073fe:	78 60                	js     80107460 <sys_mknod+0x80>
     argint(1, &major) < 0 ||
80107400:	83 ec 08             	sub    $0x8,%esp
80107403:	8d 45 f0             	lea    -0x10(%ebp),%eax
80107406:	50                   	push   %eax
80107407:	6a 01                	push   $0x1
80107409:	e8 a2 f5 ff ff       	call   801069b0 <argint>
  if((argstr(0, &path)) < 0 ||
8010740e:	83 c4 10             	add    $0x10,%esp
80107411:	85 c0                	test   %eax,%eax
80107413:	78 4b                	js     80107460 <sys_mknod+0x80>
     argint(2, &minor) < 0 ||
80107415:	83 ec 08             	sub    $0x8,%esp
80107418:	8d 45 f4             	lea    -0xc(%ebp),%eax
8010741b:	50                   	push   %eax
8010741c:	6a 02                	push   $0x2
8010741e:	e8 8d f5 ff ff       	call   801069b0 <argint>
     argint(1, &major) < 0 ||
80107423:	83 c4 10             	add    $0x10,%esp
80107426:	85 c0                	test   %eax,%eax
80107428:	78 36                	js     80107460 <sys_mknod+0x80>
     (ip = create(path, T_DEV, major, minor)) == 0){
8010742a:	0f bf 45 f4          	movswl -0xc(%ebp),%eax
8010742e:	83 ec 0c             	sub    $0xc,%esp
80107431:	0f bf 4d f0          	movswl -0x10(%ebp),%ecx
80107435:	ba 03 00 00 00       	mov    $0x3,%edx
8010743a:	50                   	push   %eax
8010743b:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010743e:	e8 1d f7 ff ff       	call   80106b60 <create>
     argint(2, &minor) < 0 ||
80107443:	83 c4 10             	add    $0x10,%esp
80107446:	85 c0                	test   %eax,%eax
80107448:	74 16                	je     80107460 <sys_mknod+0x80>
    end_op();
    return -1;
  }
  iunlockput(ip);
8010744a:	83 ec 0c             	sub    $0xc,%esp
8010744d:	50                   	push   %eax
8010744e:	e8 7d c4 ff ff       	call   801038d0 <iunlockput>
  end_op();
80107453:	e8 b8 d8 ff ff       	call   80104d10 <end_op>
  return 0;
80107458:	83 c4 10             	add    $0x10,%esp
8010745b:	31 c0                	xor    %eax,%eax
}
8010745d:	c9                   	leave
8010745e:	c3                   	ret
8010745f:	90                   	nop
    end_op();
80107460:	e8 ab d8 ff ff       	call   80104d10 <end_op>
    return -1;
80107465:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
8010746a:	c9                   	leave
8010746b:	c3                   	ret
8010746c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi

80107470 <sys_chdir>:

int
sys_chdir(void)
{
80107470:	55                   	push   %ebp
80107471:	89 e5                	mov    %esp,%ebp
80107473:	56                   	push   %esi
80107474:	53                   	push   %ebx
80107475:	83 ec 10             	sub    $0x10,%esp
  char *path;
  struct inode *ip;
  struct proc *curproc = myproc();
80107478:	e8 a3 e4 ff ff       	call   80105920 <myproc>
8010747d:	89 c6                	mov    %eax,%esi
  
  begin_op();
8010747f:	e8 1c d8 ff ff       	call   80104ca0 <begin_op>
  if(argstr(0, &path) < 0 || (ip = namei(path)) == 0){
80107484:	83 ec 08             	sub    $0x8,%esp
80107487:	8d 45 f4             	lea    -0xc(%ebp),%eax
8010748a:	50                   	push   %eax
8010748b:	6a 00                	push   $0x0
8010748d:	e8 de f5 ff ff       	call   80106a70 <argstr>
80107492:	83 c4 10             	add    $0x10,%esp
80107495:	85 c0                	test   %eax,%eax
80107497:	78 77                	js     80107510 <sys_chdir+0xa0>
80107499:	83 ec 0c             	sub    $0xc,%esp
8010749c:	ff 75 f4             	push   -0xc(%ebp)
8010749f:	e8 ac ca ff ff       	call   80103f50 <namei>
801074a4:	83 c4 10             	add    $0x10,%esp
801074a7:	89 c3                	mov    %eax,%ebx
801074a9:	85 c0                	test   %eax,%eax
801074ab:	74 63                	je     80107510 <sys_chdir+0xa0>
    end_op();
    return -1;
  }
  ilock(ip);
801074ad:	83 ec 0c             	sub    $0xc,%esp
801074b0:	50                   	push   %eax
801074b1:	e8 7a c1 ff ff       	call   80103630 <ilock>
  if(ip->type != T_DIR){
801074b6:	83 c4 10             	add    $0x10,%esp
801074b9:	66 83 7b 50 01       	cmpw   $0x1,0x50(%ebx)
801074be:	75 30                	jne    801074f0 <sys_chdir+0x80>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
801074c0:	83 ec 0c             	sub    $0xc,%esp
801074c3:	53                   	push   %ebx
801074c4:	e8 47 c2 ff ff       	call   80103710 <iunlock>
  iput(curproc->cwd);
801074c9:	58                   	pop    %eax
801074ca:	ff 76 68             	push   0x68(%esi)
801074cd:	e8 8e c2 ff ff       	call   80103760 <iput>
  end_op();
801074d2:	e8 39 d8 ff ff       	call   80104d10 <end_op>
  curproc->cwd = ip;
801074d7:	89 5e 68             	mov    %ebx,0x68(%esi)
  return 0;
801074da:	83 c4 10             	add    $0x10,%esp
801074dd:	31 c0                	xor    %eax,%eax
}
801074df:	8d 65 f8             	lea    -0x8(%ebp),%esp
801074e2:	5b                   	pop    %ebx
801074e3:	5e                   	pop    %esi
801074e4:	5d                   	pop    %ebp
801074e5:	c3                   	ret
801074e6:	66 90                	xchg   %ax,%ax
801074e8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801074ef:	00 
    iunlockput(ip);
801074f0:	83 ec 0c             	sub    $0xc,%esp
801074f3:	53                   	push   %ebx
801074f4:	e8 d7 c3 ff ff       	call   801038d0 <iunlockput>
    end_op();
801074f9:	e8 12 d8 ff ff       	call   80104d10 <end_op>
    return -1;
801074fe:	83 c4 10             	add    $0x10,%esp
    return -1;
80107501:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80107506:	eb d7                	jmp    801074df <sys_chdir+0x6f>
80107508:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010750f:	00 
    end_op();
80107510:	e8 fb d7 ff ff       	call   80104d10 <end_op>
    return -1;
80107515:	eb ea                	jmp    80107501 <sys_chdir+0x91>
80107517:	90                   	nop
80107518:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010751f:	00 

80107520 <sys_exec>:

int
sys_exec(void)
{
80107520:	55                   	push   %ebp
80107521:	89 e5                	mov    %esp,%ebp
80107523:	57                   	push   %edi
80107524:	56                   	push   %esi
  char *path, *argv[MAXARG];
  int i;
  uint uargv, uarg;

  if(argstr(0, &path) < 0 || argint(1, (int*)&uargv) < 0){
80107525:	8d 85 5c ff ff ff    	lea    -0xa4(%ebp),%eax
{
8010752b:	53                   	push   %ebx
8010752c:	81 ec a4 00 00 00    	sub    $0xa4,%esp
  if(argstr(0, &path) < 0 || argint(1, (int*)&uargv) < 0){
80107532:	50                   	push   %eax
80107533:	6a 00                	push   $0x0
80107535:	e8 36 f5 ff ff       	call   80106a70 <argstr>
8010753a:	83 c4 10             	add    $0x10,%esp
8010753d:	85 c0                	test   %eax,%eax
8010753f:	0f 88 85 00 00 00    	js     801075ca <sys_exec+0xaa>
80107545:	83 ec 08             	sub    $0x8,%esp
80107548:	8d 85 60 ff ff ff    	lea    -0xa0(%ebp),%eax
8010754e:	50                   	push   %eax
8010754f:	6a 01                	push   $0x1
80107551:	e8 5a f4 ff ff       	call   801069b0 <argint>
80107556:	83 c4 10             	add    $0x10,%esp
80107559:	85 c0                	test   %eax,%eax
8010755b:	78 6d                	js     801075ca <sys_exec+0xaa>
    return -1;
  }
  memset(argv, 0, sizeof(argv));
8010755d:	83 ec 04             	sub    $0x4,%esp
80107560:	8d b5 68 ff ff ff    	lea    -0x98(%ebp),%esi
  for(i=0;; i++){
80107566:	31 db                	xor    %ebx,%ebx
  memset(argv, 0, sizeof(argv));
80107568:	68 80 00 00 00       	push   $0x80
8010756d:	6a 00                	push   $0x0
8010756f:	56                   	push   %esi
80107570:	e8 6b f1 ff ff       	call   801066e0 <memset>
80107575:	83 c4 10             	add    $0x10,%esp
80107578:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010757f:	00 
    if(i >= NELEM(argv))
      return -1;
    if(fetchint(uargv+4*i, (int*)&uarg) < 0)
80107580:	83 ec 08             	sub    $0x8,%esp
80107583:	8d 85 64 ff ff ff    	lea    -0x9c(%ebp),%eax
80107589:	50                   	push   %eax
8010758a:	8d 04 9d 00 00 00 00 	lea    0x0(,%ebx,4),%eax
80107591:	03 85 60 ff ff ff    	add    -0xa0(%ebp),%eax
80107597:	50                   	push   %eax
80107598:	e8 73 f3 ff ff       	call   80106910 <fetchint>
8010759d:	83 c4 10             	add    $0x10,%esp
801075a0:	85 c0                	test   %eax,%eax
801075a2:	78 26                	js     801075ca <sys_exec+0xaa>
      return -1;
    if(uarg == 0){
801075a4:	8b 85 64 ff ff ff    	mov    -0x9c(%ebp),%eax
801075aa:	85 c0                	test   %eax,%eax
801075ac:	74 32                	je     801075e0 <sys_exec+0xc0>
      argv[i] = 0;
      break;
    }
    if(fetchstr(uarg, &argv[i]) < 0)
801075ae:	83 ec 08             	sub    $0x8,%esp
801075b1:	8d 14 9e             	lea    (%esi,%ebx,4),%edx
801075b4:	52                   	push   %edx
801075b5:	50                   	push   %eax
801075b6:	e8 95 f3 ff ff       	call   80106950 <fetchstr>
801075bb:	83 c4 10             	add    $0x10,%esp
801075be:	85 c0                	test   %eax,%eax
801075c0:	78 08                	js     801075ca <sys_exec+0xaa>
  for(i=0;; i++){
801075c2:	83 c3 01             	add    $0x1,%ebx
    if(i >= NELEM(argv))
801075c5:	83 fb 20             	cmp    $0x20,%ebx
801075c8:	75 b6                	jne    80107580 <sys_exec+0x60>
      return -1;
  }
  return exec(path, argv);
}
801075ca:	8d 65 f4             	lea    -0xc(%ebp),%esp
    return -1;
801075cd:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
801075d2:	5b                   	pop    %ebx
801075d3:	5e                   	pop    %esi
801075d4:	5f                   	pop    %edi
801075d5:	5d                   	pop    %ebp
801075d6:	c3                   	ret
801075d7:	90                   	nop
801075d8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801075df:	00 
      argv[i] = 0;
801075e0:	c7 84 9d 68 ff ff ff 	movl   $0x0,-0x98(%ebp,%ebx,4)
801075e7:	00 00 00 00 
  return exec(path, argv);
801075eb:	83 ec 08             	sub    $0x8,%esp
801075ee:	56                   	push   %esi
801075ef:	ff b5 5c ff ff ff    	push   -0xa4(%ebp)
801075f5:	e8 d6 b2 ff ff       	call   801028d0 <exec>
801075fa:	83 c4 10             	add    $0x10,%esp
}
801075fd:	8d 65 f4             	lea    -0xc(%ebp),%esp
80107600:	5b                   	pop    %ebx
80107601:	5e                   	pop    %esi
80107602:	5f                   	pop    %edi
80107603:	5d                   	pop    %ebp
80107604:	c3                   	ret
80107605:	8d 76 00             	lea    0x0(%esi),%esi
80107608:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010760f:	00 

80107610 <sys_pipe>:

int
sys_pipe(void)
{
80107610:	55                   	push   %ebp
80107611:	89 e5                	mov    %esp,%ebp
80107613:	57                   	push   %edi
80107614:	56                   	push   %esi
  int *fd;
  struct file *rf, *wf;
  int fd0, fd1;

  if(argptr(0, (void*)&fd, 2*sizeof(fd[0])) < 0)
80107615:	8d 45 dc             	lea    -0x24(%ebp),%eax
{
80107618:	53                   	push   %ebx
80107619:	83 ec 20             	sub    $0x20,%esp
  if(argptr(0, (void*)&fd, 2*sizeof(fd[0])) < 0)
8010761c:	6a 08                	push   $0x8
8010761e:	50                   	push   %eax
8010761f:	6a 00                	push   $0x0
80107621:	e8 da f3 ff ff       	call   80106a00 <argptr>
80107626:	83 c4 10             	add    $0x10,%esp
80107629:	85 c0                	test   %eax,%eax
8010762b:	0f 88 93 00 00 00    	js     801076c4 <sys_pipe+0xb4>
    return -1;
  if(pipealloc(&rf, &wf) < 0)
80107631:	83 ec 08             	sub    $0x8,%esp
80107634:	8d 45 e4             	lea    -0x1c(%ebp),%eax
80107637:	50                   	push   %eax
80107638:	8d 45 e0             	lea    -0x20(%ebp),%eax
8010763b:	50                   	push   %eax
8010763c:	e8 3f dd ff ff       	call   80105380 <pipealloc>
80107641:	83 c4 10             	add    $0x10,%esp
80107644:	85 c0                	test   %eax,%eax
80107646:	78 7c                	js     801076c4 <sys_pipe+0xb4>
    return -1;
  fd0 = -1;
  if((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0){
80107648:	8b 7d e0             	mov    -0x20(%ebp),%edi
  for(fd = 0; fd < NOFILE; fd++){
8010764b:	31 db                	xor    %ebx,%ebx
  struct proc *curproc = myproc();
8010764d:	e8 ce e2 ff ff       	call   80105920 <myproc>
    if(curproc->ofile[fd] == 0){
80107652:	8b 74 98 28          	mov    0x28(%eax,%ebx,4),%esi
80107656:	85 f6                	test   %esi,%esi
80107658:	74 16                	je     80107670 <sys_pipe+0x60>
8010765a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  for(fd = 0; fd < NOFILE; fd++){
80107660:	83 c3 01             	add    $0x1,%ebx
80107663:	83 fb 10             	cmp    $0x10,%ebx
80107666:	74 45                	je     801076ad <sys_pipe+0x9d>
    if(curproc->ofile[fd] == 0){
80107668:	8b 74 98 28          	mov    0x28(%eax,%ebx,4),%esi
8010766c:	85 f6                	test   %esi,%esi
8010766e:	75 f0                	jne    80107660 <sys_pipe+0x50>
      curproc->ofile[fd] = f;
80107670:	8d 73 08             	lea    0x8(%ebx),%esi
80107673:	89 7c b0 08          	mov    %edi,0x8(%eax,%esi,4)
  if((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0){
80107677:	8b 7d e4             	mov    -0x1c(%ebp),%edi
  struct proc *curproc = myproc();
8010767a:	e8 a1 e2 ff ff       	call   80105920 <myproc>
8010767f:	89 c2                	mov    %eax,%edx
  for(fd = 0; fd < NOFILE; fd++){
80107681:	31 c0                	xor    %eax,%eax
80107683:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
80107688:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010768f:	00 
    if(curproc->ofile[fd] == 0){
80107690:	8b 4c 82 28          	mov    0x28(%edx,%eax,4),%ecx
80107694:	85 c9                	test   %ecx,%ecx
80107696:	74 38                	je     801076d0 <sys_pipe+0xc0>
  for(fd = 0; fd < NOFILE; fd++){
80107698:	83 c0 01             	add    $0x1,%eax
8010769b:	83 f8 10             	cmp    $0x10,%eax
8010769e:	75 f0                	jne    80107690 <sys_pipe+0x80>
    if(fd0 >= 0)
      myproc()->ofile[fd0] = 0;
801076a0:	e8 7b e2 ff ff       	call   80105920 <myproc>
801076a5:	c7 44 b0 08 00 00 00 	movl   $0x0,0x8(%eax,%esi,4)
801076ac:	00 
    fileclose(rf);
801076ad:	83 ec 0c             	sub    $0xc,%esp
801076b0:	ff 75 e0             	push   -0x20(%ebp)
801076b3:	e8 88 b6 ff ff       	call   80102d40 <fileclose>
    fileclose(wf);
801076b8:	58                   	pop    %eax
801076b9:	ff 75 e4             	push   -0x1c(%ebp)
801076bc:	e8 7f b6 ff ff       	call   80102d40 <fileclose>
    return -1;
801076c1:	83 c4 10             	add    $0x10,%esp
    return -1;
801076c4:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801076c9:	eb 16                	jmp    801076e1 <sys_pipe+0xd1>
801076cb:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
      curproc->ofile[fd] = f;
801076d0:	89 7c 82 28          	mov    %edi,0x28(%edx,%eax,4)
  }
  fd[0] = fd0;
801076d4:	8b 55 dc             	mov    -0x24(%ebp),%edx
801076d7:	89 1a                	mov    %ebx,(%edx)
  fd[1] = fd1;
801076d9:	8b 55 dc             	mov    -0x24(%ebp),%edx
801076dc:	89 42 04             	mov    %eax,0x4(%edx)
  return 0;
801076df:	31 c0                	xor    %eax,%eax
}
801076e1:	8d 65 f4             	lea    -0xc(%ebp),%esp
801076e4:	5b                   	pop    %ebx
801076e5:	5e                   	pop    %esi
801076e6:	5f                   	pop    %edi
801076e7:	5d                   	pop    %ebp
801076e8:	c3                   	ret
801076e9:	66 90                	xchg   %ax,%ax
801076eb:	66 90                	xchg   %ax,%ax
801076ed:	66 90                	xchg   %ax,%ax
801076ef:	90                   	nop

801076f0 <sys_bcachebench>:
#include "mmu.h"
#include "proc.h"

int
sys_bcachebench(void)
{
801076f0:	55                   	push   %ebp
801076f1:	89 e5                	mov    %esp,%ebp
801076f3:	56                   	push   %esi
801076f4:	53                   	push   %ebx
801076f5:	8d 75 dc             	lea    -0x24(%ebp),%esi
  int a[7];
  int i;

  // workload, scan, hot, interval, passes, rounds, trace
  for(i = 0; i < 7; i++)
801076f8:	31 db                	xor    %ebx,%ebx
{
801076fa:	83 ec 20             	sub    $0x20,%esp
801076fd:	8d 76 00             	lea    0x0(%esi),%esi
    if(argint(i, &a[i]) < 0)
80107700:	83 ec 08             	sub    $0x8,%esp
80107703:	8d 04 9e             	lea    (%esi,%ebx,4),%eax
80107706:	50                   	push   %eax
80107707:	53                   	push   %ebx
80107708:	e8 a3 f2 ff ff       	call   801069b0 <argint>
8010770d:	83 c4 10             	add    $0x10,%esp
80107710:	85 c0                	test   %eax,%eax
80107712:	78 34                	js     80107748 <sys_bcachebench+0x58>
  for(i = 0; i < 7; i++)
80107714:	83 c3 01             	add    $0x1,%ebx
80107717:	83 fb 07             	cmp    $0x7,%ebx
8010771a:	75 e4                	jne    80107700 <sys_bcachebench+0x10>
      return -1;
  return bcache_bench(a[0], a[1], a[2], a[3], a[4], a[5], a[6]);
8010771c:	83 ec 04             	sub    $0x4,%esp
8010771f:	ff 75 f4             	push   -0xc(%ebp)
80107722:	ff 75 f0             	push   -0x10(%ebp)
80107725:	ff 75 ec             	push   -0x14(%ebp)
80107728:	ff 75 e8             	push   -0x18(%ebp)
8010772b:	ff 75 e4             	push   -0x1c(%ebp)
8010772e:	ff 75 e0             	push   -0x20(%ebp)
80107731:	ff 75 dc             	push   -0x24(%ebp)
80107734:	e8 07 9b ff ff       	call   80101240 <bcache_bench>
80107739:	83 c4 20             	add    $0x20,%esp
}
8010773c:	8d 65 f8             	lea    -0x8(%ebp),%esp
8010773f:	5b                   	pop    %ebx
80107740:	5e                   	pop    %esi
80107741:	5d                   	pop    %ebp
80107742:	c3                   	ret
80107743:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
80107748:	8d 65 f8             	lea    -0x8(%ebp),%esp
      return -1;
8010774b:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
80107750:	5b                   	pop    %ebx
80107751:	5e                   	pop    %esi
80107752:	5d                   	pop    %ebp
80107753:	c3                   	ret
80107754:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
80107758:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010775f:	00 

80107760 <sys_fork>:

int
sys_fork(void)
{
  return fork();
80107760:	e9 5b e3 ff ff       	jmp    80105ac0 <fork>
80107765:	8d 76 00             	lea    0x0(%esi),%esi
80107768:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010776f:	00 

80107770 <sys_exit>:
}

int
sys_exit(void)
{
80107770:	55                   	push   %ebp
80107771:	89 e5                	mov    %esp,%ebp
80107773:	83 ec 08             	sub    $0x8,%esp
  exit();
80107776:	e8 b5 e5 ff ff       	call   80105d30 <exit>
  return 0;  // not reached
}
8010777b:	31 c0                	xor    %eax,%eax
8010777d:	c9                   	leave
8010777e:	c3                   	ret
8010777f:	90                   	nop

80107780 <sys_wait>:

int
sys_wait(void)
{
  return wait();
80107780:	e9 eb e6 ff ff       	jmp    80105e70 <wait>
80107785:	8d 76 00             	lea    0x0(%esi),%esi
80107788:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010778f:	00 

80107790 <sys_kill>:
}

int
sys_kill(void)
{
80107790:	55                   	push   %ebp
80107791:	89 e5                	mov    %esp,%ebp
80107793:	83 ec 20             	sub    $0x20,%esp
  int pid;

  if(argint(0, &pid) < 0)
80107796:	8d 45 f4             	lea    -0xc(%ebp),%eax
80107799:	50                   	push   %eax
8010779a:	6a 00                	push   $0x0
8010779c:	e8 0f f2 ff ff       	call   801069b0 <argint>
801077a1:	83 c4 10             	add    $0x10,%esp
801077a4:	85 c0                	test   %eax,%eax
801077a6:	78 18                	js     801077c0 <sys_kill+0x30>
    return -1;
  return kill(pid);
801077a8:	83 ec 0c             	sub    $0xc,%esp
801077ab:	ff 75 f4             	push   -0xc(%ebp)
801077ae:	e8 6d e9 ff ff       	call   80106120 <kill>
801077b3:	83 c4 10             	add    $0x10,%esp
}
801077b6:	c9                   	leave
801077b7:	c3                   	ret
801077b8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801077bf:	00 
801077c0:	c9                   	leave
    return -1;
801077c1:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
801077c6:	c3                   	ret
801077c7:	90                   	nop
801077c8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801077cf:	00 

801077d0 <sys_getpid>:

int
sys_getpid(void)
{
801077d0:	55                   	push   %ebp
801077d1:	89 e5                	mov    %esp,%ebp
801077d3:	83 ec 08             	sub    $0x8,%esp
  return myproc()->pid;
801077d6:	e8 45 e1 ff ff       	call   80105920 <myproc>
801077db:	8b 40 10             	mov    0x10(%eax),%eax
}
801077de:	c9                   	leave
801077df:	c3                   	ret

801077e0 <sys_sbrk>:

int
sys_sbrk(void)
{
801077e0:	55                   	push   %ebp
801077e1:	89 e5                	mov    %esp,%ebp
801077e3:	53                   	push   %ebx
  int addr;
  int n;

  if(argint(0, &n) < 0)
801077e4:	8d 45 f4             	lea    -0xc(%ebp),%eax
{
801077e7:	83 ec 1c             	sub    $0x1c,%esp
  if(argint(0, &n) < 0)
801077ea:	50                   	push   %eax
801077eb:	6a 00                	push   $0x0
801077ed:	e8 be f1 ff ff       	call   801069b0 <argint>
801077f2:	83 c4 10             	add    $0x10,%esp
801077f5:	85 c0                	test   %eax,%eax
801077f7:	78 27                	js     80107820 <sys_sbrk+0x40>
    return -1;
  addr = myproc()->sz;
801077f9:	e8 22 e1 ff ff       	call   80105920 <myproc>
  if(growproc(n) < 0)
801077fe:	83 ec 0c             	sub    $0xc,%esp
  addr = myproc()->sz;
80107801:	8b 18                	mov    (%eax),%ebx
  if(growproc(n) < 0)
80107803:	ff 75 f4             	push   -0xc(%ebp)
80107806:	e8 35 e2 ff ff       	call   80105a40 <growproc>
8010780b:	83 c4 10             	add    $0x10,%esp
8010780e:	85 c0                	test   %eax,%eax
80107810:	78 0e                	js     80107820 <sys_sbrk+0x40>
  addr = myproc()->sz;
80107812:	89 d8                	mov    %ebx,%eax
    return -1;
  return addr;
}
80107814:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80107817:	c9                   	leave
80107818:	c3                   	ret
80107819:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
    return -1;
80107820:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80107825:	eb ed                	jmp    80107814 <sys_sbrk+0x34>
80107827:	90                   	nop
80107828:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010782f:	00 

80107830 <sys_sleep>:

int
sys_sleep(void)
{
80107830:	55                   	push   %ebp
80107831:	89 e5                	mov    %esp,%ebp
80107833:	53                   	push   %ebx
  int n;
  uint ticks0;

  if(argint(0, &n) < 0)
80107834:	8d 45 f4             	lea    -0xc(%ebp),%eax
{
80107837:	83 ec 1c             	sub    $0x1c,%esp
  if(argint(0, &n) < 0)
8010783a:	50                   	push   %eax
8010783b:	6a 00                	push   $0x0
8010783d:	e8 6e f1 ff ff       	call   801069b0 <argint>
80107842:	83 c4 10             	add    $0x10,%esp
80107845:	85 c0                	test   %eax,%eax
80107847:	78 64                	js     801078ad <sys_sleep+0x7d>
    return -1;
  acquire(&tickslock);
80107849:	83 ec 0c             	sub    $0xc,%esp
8010784c:	68 60 6d 11 80       	push   $0x80116d60
80107851:	e8 6a ed ff ff       	call   801065c0 <acquire>
  ticks0 = ticks;
  while(ticks - ticks0 < n){
80107856:	8b 55 f4             	mov    -0xc(%ebp),%edx
80107859:	83 c4 10             	add    $0x10,%esp
8010785c:	85 d2                	test   %edx,%edx
8010785e:	74 58                	je     801078b8 <sys_sleep+0x88>
  ticks0 = ticks;
80107860:	8b 1d 40 6d 11 80    	mov    0x80116d40,%ebx
80107866:	eb 29                	jmp    80107891 <sys_sleep+0x61>
80107868:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010786f:	00 
    if(myproc()->killed){
      release(&tickslock);
      return -1;
    }
    sleep(&ticks, &tickslock);
80107870:	83 ec 08             	sub    $0x8,%esp
80107873:	68 60 6d 11 80       	push   $0x80116d60
80107878:	68 40 6d 11 80       	push   $0x80116d40
8010787d:	e8 7e e7 ff ff       	call   80106000 <sleep>
  while(ticks - ticks0 < n){
80107882:	a1 40 6d 11 80       	mov    0x80116d40,%eax
80107887:	83 c4 10             	add    $0x10,%esp
8010788a:	29 d8                	sub    %ebx,%eax
8010788c:	3b 45 f4             	cmp    -0xc(%ebp),%eax
8010788f:	73 27                	jae    801078b8 <sys_sleep+0x88>
    if(myproc()->killed){
80107891:	e8 8a e0 ff ff       	call   80105920 <myproc>
80107896:	8b 40 24             	mov    0x24(%eax),%eax
80107899:	85 c0                	test   %eax,%eax
8010789b:	74 d3                	je     80107870 <sys_sleep+0x40>
      release(&tickslock);
8010789d:	83 ec 0c             	sub    $0xc,%esp
801078a0:	68 60 6d 11 80       	push   $0x80116d60
801078a5:	e8 b6 ec ff ff       	call   80106560 <release>
      return -1;
801078aa:	83 c4 10             	add    $0x10,%esp
    return -1;
801078ad:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801078b2:	eb 16                	jmp    801078ca <sys_sleep+0x9a>
801078b4:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  }
  release(&tickslock);
801078b8:	83 ec 0c             	sub    $0xc,%esp
801078bb:	68 60 6d 11 80       	push   $0x80116d60
801078c0:	e8 9b ec ff ff       	call   80106560 <release>
  return 0;
801078c5:	83 c4 10             	add    $0x10,%esp
801078c8:	31 c0                	xor    %eax,%eax
}
801078ca:	8b 5d fc             	mov    -0x4(%ebp),%ebx
801078cd:	c9                   	leave
801078ce:	c3                   	ret
801078cf:	90                   	nop

801078d0 <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
int
sys_uptime(void)
{
801078d0:	55                   	push   %ebp
801078d1:	89 e5                	mov    %esp,%ebp
801078d3:	53                   	push   %ebx
801078d4:	83 ec 10             	sub    $0x10,%esp
  uint xticks;

  acquire(&tickslock);
801078d7:	68 60 6d 11 80       	push   $0x80116d60
801078dc:	e8 df ec ff ff       	call   801065c0 <acquire>
  xticks = ticks;
801078e1:	8b 1d 40 6d 11 80    	mov    0x80116d40,%ebx
  release(&tickslock);
801078e7:	c7 04 24 60 6d 11 80 	movl   $0x80116d60,(%esp)
801078ee:	e8 6d ec ff ff       	call   80106560 <release>
  return xticks;
}
801078f3:	89 d8                	mov    %ebx,%eax
801078f5:	8b 5d fc             	mov    -0x4(%ebp),%ebx
801078f8:	c9                   	leave
801078f9:	c3                   	ret

801078fa <alltraps>:

  # vectors.S sends all traps here.
.globl alltraps
alltraps:
  # Build trap frame.
  pushl %ds
801078fa:	1e                   	push   %ds
  pushl %es
801078fb:	06                   	push   %es
  pushl %fs
801078fc:	0f a0                	push   %fs
  pushl %gs
801078fe:	0f a8                	push   %gs
  pushal
80107900:	60                   	pusha
  
  # Set up data segments.
  movw $(SEG_KDATA<<3), %ax
80107901:	66 b8 10 00          	mov    $0x10,%ax
  movw %ax, %ds
80107905:	8e d8                	mov    %eax,%ds
  movw %ax, %es
80107907:	8e c0                	mov    %eax,%es

  # Call trap(tf), where tf=%esp
  pushl %esp
80107909:	54                   	push   %esp
  call trap
8010790a:	e8 11 01 00 00       	call   80107a20 <trap>
  addl $4, %esp
8010790f:	83 c4 04             	add    $0x4,%esp

80107912 <trapret>:

  # Return falls through to trapret...
.globl trapret
trapret:
  popal
80107912:	61                   	popa
  popl %gs
80107913:	0f a9                	pop    %gs
  popl %fs
80107915:	0f a1                	pop    %fs
  popl %es
80107917:	07                   	pop    %es
  popl %ds
80107918:	1f                   	pop    %ds
  addl $0x8, %esp  # trapno and errcode
80107919:	83 c4 08             	add    $0x8,%esp
  iret
8010791c:	cf                   	iret
8010791d:	66 90                	xchg   %ax,%ax
8010791f:	66 90                	xchg   %ax,%ax
80107921:	66 90                	xchg   %ax,%ax
80107923:	66 90                	xchg   %ax,%ax
80107925:	66 90                	xchg   %ax,%ax
80107927:	66 90                	xchg   %ax,%ax
80107929:	66 90                	xchg   %ax,%ax
8010792b:	66 90                	xchg   %ax,%ax
8010792d:	66 90                	xchg   %ax,%ax
8010792f:	66 90                	xchg   %ax,%ax
80107931:	66 90                	xchg   %ax,%ax
80107933:	66 90                	xchg   %ax,%ax
80107935:	66 90                	xchg   %ax,%ax
80107937:	66 90                	xchg   %ax,%ax
80107939:	66 90                	xchg   %ax,%ax
8010793b:	66 90                	xchg   %ax,%ax
8010793d:	66 90                	xchg   %ax,%ax
8010793f:	90                   	nop

80107940 <tvinit>:
struct spinlock tickslock;
uint ticks;

void
tvinit(void)
{
80107940:	55                   	push   %ebp
  int i;

  for(i = 0; i < 256; i++)
80107941:	31 c0                	xor    %eax,%eax
{
80107943:	89 e5                	mov    %esp,%ebp
80107945:	83 ec 08             	sub    $0x8,%esp
80107948:	eb 36                	jmp    80107980 <tvinit+0x40>
8010794a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
80107950:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80107957:	00 
80107958:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010795f:	00 
80107960:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80107967:	00 
80107968:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010796f:	00 
80107970:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80107977:	00 
80107978:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010797f:	00 
    SETGATE(idt[i], 0, SEG_KCODE<<3, vectors[i], 0);
80107980:	8b 14 85 08 d0 10 80 	mov    -0x7fef2ff8(,%eax,4),%edx
80107987:	c7 04 c5 a2 6d 11 80 	movl   $0x8e000008,-0x7fee925e(,%eax,8)
8010798e:	08 00 00 8e 
80107992:	66 89 14 c5 a0 6d 11 	mov    %dx,-0x7fee9260(,%eax,8)
80107999:	80 
8010799a:	c1 ea 10             	shr    $0x10,%edx
8010799d:	66 89 14 c5 a6 6d 11 	mov    %dx,-0x7fee925a(,%eax,8)
801079a4:	80 
  for(i = 0; i < 256; i++)
801079a5:	83 c0 01             	add    $0x1,%eax
801079a8:	3d 00 01 00 00       	cmp    $0x100,%eax
801079ad:	75 d1                	jne    80107980 <tvinit+0x40>
  SETGATE(idt[T_SYSCALL], 1, SEG_KCODE<<3, vectors[T_SYSCALL], DPL_USER);

  initlock(&tickslock, "time");
801079af:	83 ec 08             	sub    $0x8,%esp
  SETGATE(idt[T_SYSCALL], 1, SEG_KCODE<<3, vectors[T_SYSCALL], DPL_USER);
801079b2:	a1 08 d1 10 80       	mov    0x8010d108,%eax
801079b7:	c7 05 a2 6f 11 80 08 	movl   $0xef000008,0x80116fa2
801079be:	00 00 ef 
  initlock(&tickslock, "time");
801079c1:	68 0b 9c 10 80       	push   $0x80109c0b
801079c6:	68 60 6d 11 80       	push   $0x80116d60
  SETGATE(idt[T_SYSCALL], 1, SEG_KCODE<<3, vectors[T_SYSCALL], DPL_USER);
801079cb:	66 a3 a0 6f 11 80    	mov    %ax,0x80116fa0
801079d1:	c1 e8 10             	shr    $0x10,%eax
801079d4:	66 a3 a6 6f 11 80    	mov    %ax,0x80116fa6
  initlock(&tickslock, "time");
801079da:	e8 c1 e9 ff ff       	call   801063a0 <initlock>
}
801079df:	83 c4 10             	add    $0x10,%esp
801079e2:	c9                   	leave
801079e3:	c3                   	ret
801079e4:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
801079e8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801079ef:	00 

801079f0 <idtinit>:

void
idtinit(void)
{
801079f0:	55                   	push   %ebp
  pd[0] = size-1;
801079f1:	b8 ff 07 00 00       	mov    $0x7ff,%eax
801079f6:	89 e5                	mov    %esp,%ebp
801079f8:	83 ec 10             	sub    $0x10,%esp
801079fb:	66 89 45 fa          	mov    %ax,-0x6(%ebp)
  pd[1] = (uint)p;
801079ff:	b8 a0 6d 11 80       	mov    $0x80116da0,%eax
80107a04:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
  pd[2] = (uint)p >> 16;
80107a08:	c1 e8 10             	shr    $0x10,%eax
80107a0b:	66 89 45 fe          	mov    %ax,-0x2(%ebp)
  asm volatile("lidt (%0)" : : "r" (pd));
80107a0f:	8d 45 fa             	lea    -0x6(%ebp),%eax
80107a12:	0f 01 18             	lidtl  (%eax)
  lidt(idt, sizeof(idt));
}
80107a15:	c9                   	leave
80107a16:	c3                   	ret
80107a17:	90                   	nop
80107a18:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80107a1f:	00 

80107a20 <trap>:

//PAGEBREAK: 41
void
trap(struct trapframe *tf)
{
80107a20:	55                   	push   %ebp
80107a21:	89 e5                	mov    %esp,%ebp
80107a23:	57                   	push   %edi
80107a24:	56                   	push   %esi
80107a25:	53                   	push   %ebx
80107a26:	83 ec 1c             	sub    $0x1c,%esp
80107a29:	8b 5d 08             	mov    0x8(%ebp),%ebx
  if(tf->trapno == T_SYSCALL){
80107a2c:	8b 43 30             	mov    0x30(%ebx),%eax
80107a2f:	83 f8 40             	cmp    $0x40,%eax
80107a32:	0f 84 68 01 00 00    	je     80107ba0 <trap+0x180>
    if(myproc()->killed)
      exit();
    return;
  }

  switch(tf->trapno){
80107a38:	83 e8 20             	sub    $0x20,%eax
80107a3b:	83 f8 1f             	cmp    $0x1f,%eax
80107a3e:	0f 87 7c 00 00 00    	ja     80107ac0 <trap+0xa0>
80107a44:	ff 24 85 bc aa 10 80 	jmp    *-0x7fef5544(,%eax,4)
80107a4b:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
      release(&tickslock);
    }
    lapiceoi();
    break;
  case T_IRQ0 + IRQ_IDE:
    ideintr();
80107a50:	e8 8b c6 ff ff       	call   801040e0 <ideintr>
    lapiceoi();
80107a55:	e8 86 cd ff ff       	call   801047e0 <lapiceoi>
  }

  // Force process exit if it has been killed and is in user space.
  // (If it is still executing in the kernel, let it keep running
  // until it gets to the regular system call return.)
  if(myproc() && myproc()->killed && (tf->cs&3) == DPL_USER)
80107a5a:	e8 c1 de ff ff       	call   80105920 <myproc>
80107a5f:	85 c0                	test   %eax,%eax
80107a61:	74 1a                	je     80107a7d <trap+0x5d>
80107a63:	e8 b8 de ff ff       	call   80105920 <myproc>
80107a68:	8b 50 24             	mov    0x24(%eax),%edx
80107a6b:	85 d2                	test   %edx,%edx
80107a6d:	74 0e                	je     80107a7d <trap+0x5d>
80107a6f:	0f b7 43 3c          	movzwl 0x3c(%ebx),%eax
80107a73:	f7 d0                	not    %eax
80107a75:	a8 03                	test   $0x3,%al
80107a77:	0f 84 eb 01 00 00    	je     80107c68 <trap+0x248>
    exit();

  // Force process to give up CPU on clock tick.
  // If interrupts were on while locks held, would need to check nlock.
  if(myproc() && myproc()->state == RUNNING &&
80107a7d:	e8 9e de ff ff       	call   80105920 <myproc>
80107a82:	85 c0                	test   %eax,%eax
80107a84:	74 0f                	je     80107a95 <trap+0x75>
80107a86:	e8 95 de ff ff       	call   80105920 <myproc>
80107a8b:	83 78 0c 04          	cmpl   $0x4,0xc(%eax)
80107a8f:	0f 84 ab 00 00 00    	je     80107b40 <trap+0x120>
     tf->trapno == T_IRQ0+IRQ_TIMER)
    yield();

  // Check if the process has been killed since we yielded
  if(myproc() && myproc()->killed && (tf->cs&3) == DPL_USER)
80107a95:	e8 86 de ff ff       	call   80105920 <myproc>
80107a9a:	85 c0                	test   %eax,%eax
80107a9c:	74 1a                	je     80107ab8 <trap+0x98>
80107a9e:	e8 7d de ff ff       	call   80105920 <myproc>
80107aa3:	8b 40 24             	mov    0x24(%eax),%eax
80107aa6:	85 c0                	test   %eax,%eax
80107aa8:	74 0e                	je     80107ab8 <trap+0x98>
80107aaa:	0f b7 43 3c          	movzwl 0x3c(%ebx),%eax
80107aae:	f7 d0                	not    %eax
80107ab0:	a8 03                	test   $0x3,%al
80107ab2:	0f 84 15 01 00 00    	je     80107bcd <trap+0x1ad>
    exit();
}
80107ab8:	8d 65 f4             	lea    -0xc(%ebp),%esp
80107abb:	5b                   	pop    %ebx
80107abc:	5e                   	pop    %esi
80107abd:	5f                   	pop    %edi
80107abe:	5d                   	pop    %ebp
80107abf:	c3                   	ret
    if(myproc() == 0 || (tf->cs&3) == 0){
80107ac0:	e8 5b de ff ff       	call   80105920 <myproc>
    cprintf("pid %d %s: trap %d err %d on cpu %d "
80107ac5:	8b 73 38             	mov    0x38(%ebx),%esi
80107ac8:	89 75 e4             	mov    %esi,-0x1c(%ebp)
    if(myproc() == 0 || (tf->cs&3) == 0){
80107acb:	85 c0                	test   %eax,%eax
80107acd:	0f 84 af 01 00 00    	je     80107c82 <trap+0x262>
80107ad3:	f6 43 3c 03          	testb  $0x3,0x3c(%ebx)
80107ad7:	0f 84 a5 01 00 00    	je     80107c82 <trap+0x262>

static inline uint
rcr2(void)
{
  uint val;
  asm volatile("movl %%cr2,%0" : "=r" (val));
80107add:	0f 20 d7             	mov    %cr2,%edi
    cprintf("pid %d %s: trap %d err %d on cpu %d "
80107ae0:	e8 1b de ff ff       	call   80105900 <cpuid>
80107ae5:	8b 4b 30             	mov    0x30(%ebx),%ecx
80107ae8:	89 45 d8             	mov    %eax,-0x28(%ebp)
80107aeb:	8b 43 34             	mov    0x34(%ebx),%eax
80107aee:	89 4d dc             	mov    %ecx,-0x24(%ebp)
80107af1:	89 45 e0             	mov    %eax,-0x20(%ebp)
            myproc()->pid, myproc()->name, tf->trapno,
80107af4:	e8 27 de ff ff       	call   80105920 <myproc>
80107af9:	8d 70 6c             	lea    0x6c(%eax),%esi
80107afc:	e8 1f de ff ff       	call   80105920 <myproc>
    cprintf("pid %d %s: trap %d err %d on cpu %d "
80107b01:	57                   	push   %edi
80107b02:	ff 75 e4             	push   -0x1c(%ebp)
80107b05:	8b 55 d8             	mov    -0x28(%ebp),%edx
80107b08:	52                   	push   %edx
80107b09:	ff 75 e0             	push   -0x20(%ebp)
80107b0c:	8b 4d dc             	mov    -0x24(%ebp),%ecx
80107b0f:	51                   	push   %ecx
80107b10:	56                   	push   %esi
80107b11:	ff 70 10             	push   0x10(%eax)
80107b14:	68 68 a7 10 80       	push   $0x8010a768
80107b19:	e8 72 a9 ff ff       	call   80102490 <cprintf>
    myproc()->killed = 1;
80107b1e:	83 c4 20             	add    $0x20,%esp
80107b21:	e8 fa dd ff ff       	call   80105920 <myproc>
80107b26:	c7 40 24 01 00 00 00 	movl   $0x1,0x24(%eax)
  if(myproc() && myproc()->killed && (tf->cs&3) == DPL_USER)
80107b2d:	e8 ee dd ff ff       	call   80105920 <myproc>
80107b32:	85 c0                	test   %eax,%eax
80107b34:	0f 85 29 ff ff ff    	jne    80107a63 <trap+0x43>
80107b3a:	e9 3e ff ff ff       	jmp    80107a7d <trap+0x5d>
80107b3f:	90                   	nop
  if(myproc() && myproc()->state == RUNNING &&
80107b40:	83 7b 30 20          	cmpl   $0x20,0x30(%ebx)
80107b44:	0f 85 4b ff ff ff    	jne    80107a95 <trap+0x75>
    yield();
80107b4a:	e8 61 e4 ff ff       	call   80105fb0 <yield>
80107b4f:	e9 41 ff ff ff       	jmp    80107a95 <trap+0x75>
80107b54:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
    cprintf("cpu%d: spurious interrupt at %x:%x\n",
80107b58:	8b 4b 38             	mov    0x38(%ebx),%ecx
80107b5b:	0f b7 53 3c          	movzwl 0x3c(%ebx),%edx
80107b5f:	89 4d e0             	mov    %ecx,-0x20(%ebp)
80107b62:	89 55 e4             	mov    %edx,-0x1c(%ebp)
80107b65:	e8 96 dd ff ff       	call   80105900 <cpuid>
80107b6a:	8b 4d e0             	mov    -0x20(%ebp),%ecx
80107b6d:	51                   	push   %ecx
80107b6e:	8b 55 e4             	mov    -0x1c(%ebp),%edx
80107b71:	52                   	push   %edx
80107b72:	50                   	push   %eax
80107b73:	68 10 a7 10 80       	push   $0x8010a710
80107b78:	e8 13 a9 ff ff       	call   80102490 <cprintf>
    lapiceoi();
80107b7d:	e8 5e cc ff ff       	call   801047e0 <lapiceoi>
    break;
80107b82:	83 c4 10             	add    $0x10,%esp
  if(myproc() && myproc()->killed && (tf->cs&3) == DPL_USER)
80107b85:	e8 96 dd ff ff       	call   80105920 <myproc>
80107b8a:	85 c0                	test   %eax,%eax
80107b8c:	0f 85 d1 fe ff ff    	jne    80107a63 <trap+0x43>
80107b92:	e9 e6 fe ff ff       	jmp    80107a7d <trap+0x5d>
80107b97:	90                   	nop
80107b98:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80107b9f:	00 
    if(myproc()->killed)
80107ba0:	e8 7b dd ff ff       	call   80105920 <myproc>
80107ba5:	8b 70 24             	mov    0x24(%eax),%esi
80107ba8:	85 f6                	test   %esi,%esi
80107baa:	0f 85 c8 00 00 00    	jne    80107c78 <trap+0x258>
    myproc()->tf = tf;
80107bb0:	e8 6b dd ff ff       	call   80105920 <myproc>
80107bb5:	89 58 18             	mov    %ebx,0x18(%eax)
    syscall();
80107bb8:	e8 33 ef ff ff       	call   80106af0 <syscall>
    if(myproc()->killed)
80107bbd:	e8 5e dd ff ff       	call   80105920 <myproc>
80107bc2:	8b 48 24             	mov    0x24(%eax),%ecx
80107bc5:	85 c9                	test   %ecx,%ecx
80107bc7:	0f 84 eb fe ff ff    	je     80107ab8 <trap+0x98>
}
80107bcd:	8d 65 f4             	lea    -0xc(%ebp),%esp
80107bd0:	5b                   	pop    %ebx
80107bd1:	5e                   	pop    %esi
80107bd2:	5f                   	pop    %edi
80107bd3:	5d                   	pop    %ebp
      exit();
80107bd4:	e9 57 e1 ff ff       	jmp    80105d30 <exit>
80107bd9:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
    uartintr();
80107be0:	e8 4b 02 00 00       	call   80107e30 <uartintr>
    lapiceoi();
80107be5:	e8 f6 cb ff ff       	call   801047e0 <lapiceoi>
  if(myproc() && myproc()->killed && (tf->cs&3) == DPL_USER)
80107bea:	e8 31 dd ff ff       	call   80105920 <myproc>
80107bef:	85 c0                	test   %eax,%eax
80107bf1:	0f 85 6c fe ff ff    	jne    80107a63 <trap+0x43>
80107bf7:	e9 81 fe ff ff       	jmp    80107a7d <trap+0x5d>
80107bfc:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
    kbdintr();
80107c00:	e8 9b ca ff ff       	call   801046a0 <kbdintr>
    lapiceoi();
80107c05:	e8 d6 cb ff ff       	call   801047e0 <lapiceoi>
  if(myproc() && myproc()->killed && (tf->cs&3) == DPL_USER)
80107c0a:	e8 11 dd ff ff       	call   80105920 <myproc>
80107c0f:	85 c0                	test   %eax,%eax
80107c11:	0f 85 4c fe ff ff    	jne    80107a63 <trap+0x43>
80107c17:	e9 61 fe ff ff       	jmp    80107a7d <trap+0x5d>
80107c1c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
    if(cpuid() == 0){
80107c20:	e8 db dc ff ff       	call   80105900 <cpuid>
80107c25:	85 c0                	test   %eax,%eax
80107c27:	0f 85 28 fe ff ff    	jne    80107a55 <trap+0x35>
      acquire(&tickslock);
80107c2d:	83 ec 0c             	sub    $0xc,%esp
80107c30:	68 60 6d 11 80       	push   $0x80116d60
80107c35:	e8 86 e9 ff ff       	call   801065c0 <acquire>
      ticks++;
80107c3a:	83 05 40 6d 11 80 01 	addl   $0x1,0x80116d40
      wakeup(&ticks);
80107c41:	c7 04 24 40 6d 11 80 	movl   $0x80116d40,(%esp)
80107c48:	e8 73 e4 ff ff       	call   801060c0 <wakeup>
      release(&tickslock);
80107c4d:	c7 04 24 60 6d 11 80 	movl   $0x80116d60,(%esp)
80107c54:	e8 07 e9 ff ff       	call   80106560 <release>
80107c59:	83 c4 10             	add    $0x10,%esp
    lapiceoi();
80107c5c:	e9 f4 fd ff ff       	jmp    80107a55 <trap+0x35>
80107c61:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
    exit();
80107c68:	e8 c3 e0 ff ff       	call   80105d30 <exit>
80107c6d:	e9 0b fe ff ff       	jmp    80107a7d <trap+0x5d>
80107c72:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
      exit();
80107c78:	e8 b3 e0 ff ff       	call   80105d30 <exit>
80107c7d:	e9 2e ff ff ff       	jmp    80107bb0 <trap+0x190>
80107c82:	0f 20 d2             	mov    %cr2,%edx
80107c85:	89 55 e0             	mov    %edx,-0x20(%ebp)
      cprintf("unexpected trap %d from cpu %d eip %x (cr2=0x%x)\n",
80107c88:	e8 73 dc ff ff       	call   80105900 <cpuid>
80107c8d:	8b 55 e0             	mov    -0x20(%ebp),%edx
80107c90:	83 ec 0c             	sub    $0xc,%esp
80107c93:	52                   	push   %edx
80107c94:	ff 75 e4             	push   -0x1c(%ebp)
80107c97:	50                   	push   %eax
80107c98:	ff 73 30             	push   0x30(%ebx)
80107c9b:	68 34 a7 10 80       	push   $0x8010a734
80107ca0:	e8 eb a7 ff ff       	call   80102490 <cprintf>
      panic("trap");
80107ca5:	83 c4 14             	add    $0x14,%esp
80107ca8:	68 10 9c 10 80       	push   $0x80109c10
80107cad:	e8 ae a4 ff ff       	call   80102160 <panic>
80107cb2:	66 90                	xchg   %ax,%ax
80107cb4:	66 90                	xchg   %ax,%ax
80107cb6:	66 90                	xchg   %ax,%ax
80107cb8:	66 90                	xchg   %ax,%ax
80107cba:	66 90                	xchg   %ax,%ax
80107cbc:	66 90                	xchg   %ax,%ax
80107cbe:	66 90                	xchg   %ax,%ax

80107cc0 <uartgetc>:
}

static int
uartgetc(void)
{
  if(!uart)
80107cc0:	a1 a0 75 11 80       	mov    0x801175a0,%eax
80107cc5:	85 c0                	test   %eax,%eax
80107cc7:	74 17                	je     80107ce0 <uartgetc+0x20>
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
80107cc9:	ba fd 03 00 00       	mov    $0x3fd,%edx
80107cce:	ec                   	in     (%dx),%al
    return -1;
  if(!(inb(COM1+5) & 0x01))
80107ccf:	a8 01                	test   $0x1,%al
80107cd1:	74 0d                	je     80107ce0 <uartgetc+0x20>
80107cd3:	ba f8 03 00 00       	mov    $0x3f8,%edx
80107cd8:	ec                   	in     (%dx),%al
    return -1;
  return inb(COM1+0);
80107cd9:	0f b6 c0             	movzbl %al,%eax
80107cdc:	c3                   	ret
80107cdd:	8d 76 00             	lea    0x0(%esi),%esi
    return -1;
80107ce0:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
80107ce5:	c3                   	ret
80107ce6:	66 90                	xchg   %ax,%ax
80107ce8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80107cef:	00 

80107cf0 <uartinit>:
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
80107cf0:	31 c0                	xor    %eax,%eax
80107cf2:	ba fa 03 00 00       	mov    $0x3fa,%edx
80107cf7:	ee                   	out    %al,(%dx)
80107cf8:	b8 80 ff ff ff       	mov    $0xffffff80,%eax
80107cfd:	ba fb 03 00 00       	mov    $0x3fb,%edx
80107d02:	ee                   	out    %al,(%dx)
80107d03:	b8 0c 00 00 00       	mov    $0xc,%eax
80107d08:	ba f8 03 00 00       	mov    $0x3f8,%edx
80107d0d:	ee                   	out    %al,(%dx)
80107d0e:	31 c0                	xor    %eax,%eax
80107d10:	ba f9 03 00 00       	mov    $0x3f9,%edx
80107d15:	ee                   	out    %al,(%dx)
80107d16:	b8 03 00 00 00       	mov    $0x3,%eax
80107d1b:	ba fb 03 00 00       	mov    $0x3fb,%edx
80107d20:	ee                   	out    %al,(%dx)
80107d21:	ba fc 03 00 00       	mov    $0x3fc,%edx
80107d26:	31 c0                	xor    %eax,%eax
80107d28:	ee                   	out    %al,(%dx)
80107d29:	b8 01 00 00 00       	mov    $0x1,%eax
80107d2e:	ba f9 03 00 00       	mov    $0x3f9,%edx
80107d33:	ee                   	out    %al,(%dx)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
80107d34:	ba fd 03 00 00       	mov    $0x3fd,%edx
80107d39:	ec                   	in     (%dx),%al
  if(inb(COM1+5) == 0xFF)
80107d3a:	3c ff                	cmp    $0xff,%al
80107d3c:	0f 84 8e 00 00 00    	je     80107dd0 <uartinit+0xe0>
{
80107d42:	55                   	push   %ebp
80107d43:	ba fa 03 00 00       	mov    $0x3fa,%edx
80107d48:	89 e5                	mov    %esp,%ebp
80107d4a:	57                   	push   %edi
80107d4b:	56                   	push   %esi
80107d4c:	53                   	push   %ebx
80107d4d:	83 ec 24             	sub    $0x24,%esp
  uart = 1;
80107d50:	c7 05 a0 75 11 80 01 	movl   $0x1,0x801175a0
80107d57:	00 00 00 
80107d5a:	ec                   	in     (%dx),%al
80107d5b:	ba f8 03 00 00       	mov    $0x3f8,%edx
80107d60:	ec                   	in     (%dx),%al
  ioapicenable(IRQ_COM1, 0);
80107d61:	6a 00                	push   $0x0
  for(p="xv6...\n"; *p; p++)
80107d63:	bf 15 9c 10 80       	mov    $0x80109c15,%edi
  ioapicenable(IRQ_COM1, 0);
80107d68:	6a 04                	push   $0x4
80107d6a:	e8 d1 c5 ff ff       	call   80104340 <ioapicenable>
80107d6f:	83 c4 10             	add    $0x10,%esp
  for(p="xv6...\n"; *p; p++)
80107d72:	c6 45 e7 78          	movb   $0x78,-0x19(%ebp)
80107d76:	66 90                	xchg   %ax,%ax
80107d78:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80107d7f:	00 
  if(!uart)
80107d80:	a1 a0 75 11 80       	mov    0x801175a0,%eax
80107d85:	bb 80 00 00 00       	mov    $0x80,%ebx
80107d8a:	85 c0                	test   %eax,%eax
80107d8c:	75 14                	jne    80107da2 <uartinit+0xb2>
80107d8e:	eb 26                	jmp    80107db6 <uartinit+0xc6>
    microdelay(10);
80107d90:	83 ec 0c             	sub    $0xc,%esp
80107d93:	6a 0a                	push   $0xa
80107d95:	e8 66 ca ff ff       	call   80104800 <microdelay>
  for(i = 0; i < 128 && !(inb(COM1+5) & 0x20); i++)
80107d9a:	83 c4 10             	add    $0x10,%esp
80107d9d:	83 eb 01             	sub    $0x1,%ebx
80107da0:	74 0a                	je     80107dac <uartinit+0xbc>
80107da2:	ba fd 03 00 00       	mov    $0x3fd,%edx
80107da7:	ec                   	in     (%dx),%al
80107da8:	a8 20                	test   $0x20,%al
80107daa:	74 e4                	je     80107d90 <uartinit+0xa0>
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
80107dac:	0f b6 45 e7          	movzbl -0x19(%ebp),%eax
80107db0:	ba f8 03 00 00       	mov    $0x3f8,%edx
80107db5:	ee                   	out    %al,(%dx)
  for(p="xv6...\n"; *p; p++)
80107db6:	0f b6 47 01          	movzbl 0x1(%edi),%eax
80107dba:	83 c7 01             	add    $0x1,%edi
80107dbd:	88 45 e7             	mov    %al,-0x19(%ebp)
80107dc0:	81 ff 1c 9c 10 80    	cmp    $0x80109c1c,%edi
80107dc6:	75 b8                	jne    80107d80 <uartinit+0x90>
}
80107dc8:	8d 65 f4             	lea    -0xc(%ebp),%esp
80107dcb:	5b                   	pop    %ebx
80107dcc:	5e                   	pop    %esi
80107dcd:	5f                   	pop    %edi
80107dce:	5d                   	pop    %ebp
80107dcf:	c3                   	ret
80107dd0:	c3                   	ret
80107dd1:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
80107dd8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80107ddf:	00 

80107de0 <uartputc>:
  if(!uart)
80107de0:	a1 a0 75 11 80       	mov    0x801175a0,%eax
80107de5:	85 c0                	test   %eax,%eax
80107de7:	74 3f                	je     80107e28 <uartputc+0x48>
{
80107de9:	55                   	push   %ebp
80107dea:	89 e5                	mov    %esp,%ebp
80107dec:	56                   	push   %esi
80107ded:	53                   	push   %ebx
80107dee:	bb 80 00 00 00       	mov    $0x80,%ebx
80107df3:	eb 15                	jmp    80107e0a <uartputc+0x2a>
80107df5:	8d 76 00             	lea    0x0(%esi),%esi
    microdelay(10);
80107df8:	83 ec 0c             	sub    $0xc,%esp
80107dfb:	6a 0a                	push   $0xa
80107dfd:	e8 fe c9 ff ff       	call   80104800 <microdelay>
  for(i = 0; i < 128 && !(inb(COM1+5) & 0x20); i++)
80107e02:	83 c4 10             	add    $0x10,%esp
80107e05:	83 eb 01             	sub    $0x1,%ebx
80107e08:	74 0a                	je     80107e14 <uartputc+0x34>
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
80107e0a:	ba fd 03 00 00       	mov    $0x3fd,%edx
80107e0f:	ec                   	in     (%dx),%al
80107e10:	a8 20                	test   $0x20,%al
80107e12:	74 e4                	je     80107df8 <uartputc+0x18>
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
80107e14:	8b 45 08             	mov    0x8(%ebp),%eax
80107e17:	ba f8 03 00 00       	mov    $0x3f8,%edx
80107e1c:	ee                   	out    %al,(%dx)
}
80107e1d:	8d 65 f8             	lea    -0x8(%ebp),%esp
80107e20:	5b                   	pop    %ebx
80107e21:	5e                   	pop    %esi
80107e22:	5d                   	pop    %ebp
80107e23:	c3                   	ret
80107e24:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
80107e28:	c3                   	ret
80107e29:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi

80107e30 <uartintr>:

void
uartintr(void)
{
80107e30:	55                   	push   %ebp
80107e31:	89 e5                	mov    %esp,%ebp
80107e33:	83 ec 14             	sub    $0x14,%esp
  consoleintr(uartgetc);
80107e36:	68 c0 7c 10 80       	push   $0x80107cc0
80107e3b:	e8 50 a8 ff ff       	call   80102690 <consoleintr>
}
80107e40:	83 c4 10             	add    $0x10,%esp
80107e43:	c9                   	leave
80107e44:	c3                   	ret

80107e45 <vector0>:
# generated by vectors.pl - do not edit
# handlers
.globl alltraps
.globl vector0
vector0:
  pushl $0
80107e45:	6a 00                	push   $0x0
  pushl $0
80107e47:	6a 00                	push   $0x0
  jmp alltraps
80107e49:	e9 ac fa ff ff       	jmp    801078fa <alltraps>

80107e4e <vector1>:
.globl vector1
vector1:
  pushl $0
80107e4e:	6a 00                	push   $0x0
  pushl $1
80107e50:	6a 01                	push   $0x1
  jmp alltraps
80107e52:	e9 a3 fa ff ff       	jmp    801078fa <alltraps>

80107e57 <vector2>:
.globl vector2
vector2:
  pushl $0
80107e57:	6a 00                	push   $0x0
  pushl $2
80107e59:	6a 02                	push   $0x2
  jmp alltraps
80107e5b:	e9 9a fa ff ff       	jmp    801078fa <alltraps>

80107e60 <vector3>:
.globl vector3
vector3:
  pushl $0
80107e60:	6a 00                	push   $0x0
  pushl $3
80107e62:	6a 03                	push   $0x3
  jmp alltraps
80107e64:	e9 91 fa ff ff       	jmp    801078fa <alltraps>

80107e69 <vector4>:
.globl vector4
vector4:
  pushl $0
80107e69:	6a 00                	push   $0x0
  pushl $4
80107e6b:	6a 04                	push   $0x4
  jmp alltraps
80107e6d:	e9 88 fa ff ff       	jmp    801078fa <alltraps>

80107e72 <vector5>:
.globl vector5
vector5:
  pushl $0
80107e72:	6a 00                	push   $0x0
  pushl $5
80107e74:	6a 05                	push   $0x5
  jmp alltraps
80107e76:	e9 7f fa ff ff       	jmp    801078fa <alltraps>

80107e7b <vector6>:
.globl vector6
vector6:
  pushl $0
80107e7b:	6a 00                	push   $0x0
  pushl $6
80107e7d:	6a 06                	push   $0x6
  jmp alltraps
80107e7f:	e9 76 fa ff ff       	jmp    801078fa <alltraps>

80107e84 <vector7>:
.globl vector7
vector7:
  pushl $0
80107e84:	6a 00                	push   $0x0
  pushl $7
80107e86:	6a 07                	push   $0x7
  jmp alltraps
80107e88:	e9 6d fa ff ff       	jmp    801078fa <alltraps>

80107e8d <vector8>:
.globl vector8
vector8:
  pushl $8
80107e8d:	6a 08                	push   $0x8
  jmp alltraps
80107e8f:	e9 66 fa ff ff       	jmp    801078fa <alltraps>

80107e94 <vector9>:
.globl vector9
vector9:
  pushl $0
80107e94:	6a 00                	push   $0x0
  pushl $9
80107e96:	6a 09                	push   $0x9
  jmp alltraps
80107e98:	e9 5d fa ff ff       	jmp    801078fa <alltraps>

80107e9d <vector10>:
.globl vector10
vector10:
  pushl $10
80107e9d:	6a 0a                	push   $0xa
  jmp alltraps
80107e9f:	e9 56 fa ff ff       	jmp    801078fa <alltraps>

80107ea4 <vector11>:
.globl vector11
vector11:
  pushl $11
80107ea4:	6a 0b                	push   $0xb
  jmp alltraps
80107ea6:	e9 4f fa ff ff       	jmp    801078fa <alltraps>

80107eab <vector12>:
.globl vector12
vector12:
  pushl $12
80107eab:	6a 0c                	push   $0xc
  jmp alltraps
80107ead:	e9 48 fa ff ff       	jmp    801078fa <alltraps>

80107eb2 <vector13>:
.globl vector13
vector13:
  pushl $13
80107eb2:	6a 0d                	push   $0xd
  jmp alltraps
80107eb4:	e9 41 fa ff ff       	jmp    801078fa <alltraps>

80107eb9 <vector14>:
.globl vector14
vector14:
  pushl $14
80107eb9:	6a 0e                	push   $0xe
  jmp alltraps
80107ebb:	e9 3a fa ff ff       	jmp    801078fa <alltraps>

80107ec0 <vector15>:
.globl vector15
vector15:
  pushl $0
80107ec0:	6a 00                	push   $0x0
  pushl $15
80107ec2:	6a 0f                	push   $0xf
  jmp alltraps
80107ec4:	e9 31 fa ff ff       	jmp    801078fa <alltraps>

80107ec9 <vector16>:
.globl vector16
vector16:
  pushl $0
80107ec9:	6a 00                	push   $0x0
  pushl $16
80107ecb:	6a 10                	push   $0x10
  jmp alltraps
80107ecd:	e9 28 fa ff ff       	jmp    801078fa <alltraps>

80107ed2 <vector17>:
.globl vector17
vector17:
  pushl $17
80107ed2:	6a 11                	push   $0x11
  jmp alltraps
80107ed4:	e9 21 fa ff ff       	jmp    801078fa <alltraps>

80107ed9 <vector18>:
.globl vector18
vector18:
  pushl $0
80107ed9:	6a 00                	push   $0x0
  pushl $18
80107edb:	6a 12                	push   $0x12
  jmp alltraps
80107edd:	e9 18 fa ff ff       	jmp    801078fa <alltraps>

80107ee2 <vector19>:
.globl vector19
vector19:
  pushl $0
80107ee2:	6a 00                	push   $0x0
  pushl $19
80107ee4:	6a 13                	push   $0x13
  jmp alltraps
80107ee6:	e9 0f fa ff ff       	jmp    801078fa <alltraps>

80107eeb <vector20>:
.globl vector20
vector20:
  pushl $0
80107eeb:	6a 00                	push   $0x0
  pushl $20
80107eed:	6a 14                	push   $0x14
  jmp alltraps
80107eef:	e9 06 fa ff ff       	jmp    801078fa <alltraps>

80107ef4 <vector21>:
.globl vector21
vector21:
  pushl $0
80107ef4:	6a 00                	push   $0x0
  pushl $21
80107ef6:	6a 15                	push   $0x15
  jmp alltraps
80107ef8:	e9 fd f9 ff ff       	jmp    801078fa <alltraps>

80107efd <vector22>:
.globl vector22
vector22:
  pushl $0
80107efd:	6a 00                	push   $0x0
  pushl $22
80107eff:	6a 16                	push   $0x16
  jmp alltraps
80107f01:	e9 f4 f9 ff ff       	jmp    801078fa <alltraps>

80107f06 <vector23>:
.globl vector23
vector23:
  pushl $0
80107f06:	6a 00                	push   $0x0
  pushl $23
80107f08:	6a 17                	push   $0x17
  jmp alltraps
80107f0a:	e9 eb f9 ff ff       	jmp    801078fa <alltraps>

80107f0f <vector24>:
.globl vector24
vector24:
  pushl $0
80107f0f:	6a 00                	push   $0x0
  pushl $24
80107f11:	6a 18                	push   $0x18
  jmp alltraps
80107f13:	e9 e2 f9 ff ff       	jmp    801078fa <alltraps>

80107f18 <vector25>:
.globl vector25
vector25:
  pushl $0
80107f18:	6a 00                	push   $0x0
  pushl $25
80107f1a:	6a 19                	push   $0x19
  jmp alltraps
80107f1c:	e9 d9 f9 ff ff       	jmp    801078fa <alltraps>

80107f21 <vector26>:
.globl vector26
vector26:
  pushl $0
80107f21:	6a 00                	push   $0x0
  pushl $26
80107f23:	6a 1a                	push   $0x1a
  jmp alltraps
80107f25:	e9 d0 f9 ff ff       	jmp    801078fa <alltraps>

80107f2a <vector27>:
.globl vector27
vector27:
  pushl $0
80107f2a:	6a 00                	push   $0x0
  pushl $27
80107f2c:	6a 1b                	push   $0x1b
  jmp alltraps
80107f2e:	e9 c7 f9 ff ff       	jmp    801078fa <alltraps>

80107f33 <vector28>:
.globl vector28
vector28:
  pushl $0
80107f33:	6a 00                	push   $0x0
  pushl $28
80107f35:	6a 1c                	push   $0x1c
  jmp alltraps
80107f37:	e9 be f9 ff ff       	jmp    801078fa <alltraps>

80107f3c <vector29>:
.globl vector29
vector29:
  pushl $0
80107f3c:	6a 00                	push   $0x0
  pushl $29
80107f3e:	6a 1d                	push   $0x1d
  jmp alltraps
80107f40:	e9 b5 f9 ff ff       	jmp    801078fa <alltraps>

80107f45 <vector30>:
.globl vector30
vector30:
  pushl $0
80107f45:	6a 00                	push   $0x0
  pushl $30
80107f47:	6a 1e                	push   $0x1e
  jmp alltraps
80107f49:	e9 ac f9 ff ff       	jmp    801078fa <alltraps>

80107f4e <vector31>:
.globl vector31
vector31:
  pushl $0
80107f4e:	6a 00                	push   $0x0
  pushl $31
80107f50:	6a 1f                	push   $0x1f
  jmp alltraps
80107f52:	e9 a3 f9 ff ff       	jmp    801078fa <alltraps>

80107f57 <vector32>:
.globl vector32
vector32:
  pushl $0
80107f57:	6a 00                	push   $0x0
  pushl $32
80107f59:	6a 20                	push   $0x20
  jmp alltraps
80107f5b:	e9 9a f9 ff ff       	jmp    801078fa <alltraps>

80107f60 <vector33>:
.globl vector33
vector33:
  pushl $0
80107f60:	6a 00                	push   $0x0
  pushl $33
80107f62:	6a 21                	push   $0x21
  jmp alltraps
80107f64:	e9 91 f9 ff ff       	jmp    801078fa <alltraps>

80107f69 <vector34>:
.globl vector34
vector34:
  pushl $0
80107f69:	6a 00                	push   $0x0
  pushl $34
80107f6b:	6a 22                	push   $0x22
  jmp alltraps
80107f6d:	e9 88 f9 ff ff       	jmp    801078fa <alltraps>

80107f72 <vector35>:
.globl vector35
vector35:
  pushl $0
80107f72:	6a 00                	push   $0x0
  pushl $35
80107f74:	6a 23                	push   $0x23
  jmp alltraps
80107f76:	e9 7f f9 ff ff       	jmp    801078fa <alltraps>

80107f7b <vector36>:
.globl vector36
vector36:
  pushl $0
80107f7b:	6a 00                	push   $0x0
  pushl $36
80107f7d:	6a 24                	push   $0x24
  jmp alltraps
80107f7f:	e9 76 f9 ff ff       	jmp    801078fa <alltraps>

80107f84 <vector37>:
.globl vector37
vector37:
  pushl $0
80107f84:	6a 00                	push   $0x0
  pushl $37
80107f86:	6a 25                	push   $0x25
  jmp alltraps
80107f88:	e9 6d f9 ff ff       	jmp    801078fa <alltraps>

80107f8d <vector38>:
.globl vector38
vector38:
  pushl $0
80107f8d:	6a 00                	push   $0x0
  pushl $38
80107f8f:	6a 26                	push   $0x26
  jmp alltraps
80107f91:	e9 64 f9 ff ff       	jmp    801078fa <alltraps>

80107f96 <vector39>:
.globl vector39
vector39:
  pushl $0
80107f96:	6a 00                	push   $0x0
  pushl $39
80107f98:	6a 27                	push   $0x27
  jmp alltraps
80107f9a:	e9 5b f9 ff ff       	jmp    801078fa <alltraps>

80107f9f <vector40>:
.globl vector40
vector40:
  pushl $0
80107f9f:	6a 00                	push   $0x0
  pushl $40
80107fa1:	6a 28                	push   $0x28
  jmp alltraps
80107fa3:	e9 52 f9 ff ff       	jmp    801078fa <alltraps>

80107fa8 <vector41>:
.globl vector41
vector41:
  pushl $0
80107fa8:	6a 00                	push   $0x0
  pushl $41
80107faa:	6a 29                	push   $0x29
  jmp alltraps
80107fac:	e9 49 f9 ff ff       	jmp    801078fa <alltraps>

80107fb1 <vector42>:
.globl vector42
vector42:
  pushl $0
80107fb1:	6a 00                	push   $0x0
  pushl $42
80107fb3:	6a 2a                	push   $0x2a
  jmp alltraps
80107fb5:	e9 40 f9 ff ff       	jmp    801078fa <alltraps>

80107fba <vector43>:
.globl vector43
vector43:
  pushl $0
80107fba:	6a 00                	push   $0x0
  pushl $43
80107fbc:	6a 2b                	push   $0x2b
  jmp alltraps
80107fbe:	e9 37 f9 ff ff       	jmp    801078fa <alltraps>

80107fc3 <vector44>:
.globl vector44
vector44:
  pushl $0
80107fc3:	6a 00                	push   $0x0
  pushl $44
80107fc5:	6a 2c                	push   $0x2c
  jmp alltraps
80107fc7:	e9 2e f9 ff ff       	jmp    801078fa <alltraps>

80107fcc <vector45>:
.globl vector45
vector45:
  pushl $0
80107fcc:	6a 00                	push   $0x0
  pushl $45
80107fce:	6a 2d                	push   $0x2d
  jmp alltraps
80107fd0:	e9 25 f9 ff ff       	jmp    801078fa <alltraps>

80107fd5 <vector46>:
.globl vector46
vector46:
  pushl $0
80107fd5:	6a 00                	push   $0x0
  pushl $46
80107fd7:	6a 2e                	push   $0x2e
  jmp alltraps
80107fd9:	e9 1c f9 ff ff       	jmp    801078fa <alltraps>

80107fde <vector47>:
.globl vector47
vector47:
  pushl $0
80107fde:	6a 00                	push   $0x0
  pushl $47
80107fe0:	6a 2f                	push   $0x2f
  jmp alltraps
80107fe2:	e9 13 f9 ff ff       	jmp    801078fa <alltraps>

80107fe7 <vector48>:
.globl vector48
vector48:
  pushl $0
80107fe7:	6a 00                	push   $0x0
  pushl $48
80107fe9:	6a 30                	push   $0x30
  jmp alltraps
80107feb:	e9 0a f9 ff ff       	jmp    801078fa <alltraps>

80107ff0 <vector49>:
.globl vector49
vector49:
  pushl $0
80107ff0:	6a 00                	push   $0x0
  pushl $49
80107ff2:	6a 31                	push   $0x31
  jmp alltraps
80107ff4:	e9 01 f9 ff ff       	jmp    801078fa <alltraps>

80107ff9 <vector50>:
.globl vector50
vector50:
  pushl $0
80107ff9:	6a 00                	push   $0x0
  pushl $50
80107ffb:	6a 32                	push   $0x32
  jmp alltraps
80107ffd:	e9 f8 f8 ff ff       	jmp    801078fa <alltraps>

80108002 <vector51>:
.globl vector51
vector51:
  pushl $0
80108002:	6a 00                	push   $0x0
  pushl $51
80108004:	6a 33                	push   $0x33
  jmp alltraps
80108006:	e9 ef f8 ff ff       	jmp    801078fa <alltraps>

8010800b <vector52>:
.globl vector52
vector52:
  pushl $0
8010800b:	6a 00                	push   $0x0
  pushl $52
8010800d:	6a 34                	push   $0x34
  jmp alltraps
8010800f:	e9 e6 f8 ff ff       	jmp    801078fa <alltraps>

80108014 <vector53>:
.globl vector53
vector53:
  pushl $0
80108014:	6a 00                	push   $0x0
  pushl $53
80108016:	6a 35                	push   $0x35
  jmp alltraps
80108018:	e9 dd f8 ff ff       	jmp    801078fa <alltraps>

8010801d <vector54>:
.globl vector54
vector54:
  pushl $0
8010801d:	6a 00                	push   $0x0
  pushl $54
8010801f:	6a 36                	push   $0x36
  jmp alltraps
80108021:	e9 d4 f8 ff ff       	jmp    801078fa <alltraps>

80108026 <vector55>:
.globl vector55
vector55:
  pushl $0
80108026:	6a 00                	push   $0x0
  pushl $55
80108028:	6a 37                	push   $0x37
  jmp alltraps
8010802a:	e9 cb f8 ff ff       	jmp    801078fa <alltraps>

8010802f <vector56>:
.globl vector56
vector56:
  pushl $0
8010802f:	6a 00                	push   $0x0
  pushl $56
80108031:	6a 38                	push   $0x38
  jmp alltraps
80108033:	e9 c2 f8 ff ff       	jmp    801078fa <alltraps>

80108038 <vector57>:
.globl vector57
vector57:
  pushl $0
80108038:	6a 00                	push   $0x0
  pushl $57
8010803a:	6a 39                	push   $0x39
  jmp alltraps
8010803c:	e9 b9 f8 ff ff       	jmp    801078fa <alltraps>

80108041 <vector58>:
.globl vector58
vector58:
  pushl $0
80108041:	6a 00                	push   $0x0
  pushl $58
80108043:	6a 3a                	push   $0x3a
  jmp alltraps
80108045:	e9 b0 f8 ff ff       	jmp    801078fa <alltraps>

8010804a <vector59>:
.globl vector59
vector59:
  pushl $0
8010804a:	6a 00                	push   $0x0
  pushl $59
8010804c:	6a 3b                	push   $0x3b
  jmp alltraps
8010804e:	e9 a7 f8 ff ff       	jmp    801078fa <alltraps>

80108053 <vector60>:
.globl vector60
vector60:
  pushl $0
80108053:	6a 00                	push   $0x0
  pushl $60
80108055:	6a 3c                	push   $0x3c
  jmp alltraps
80108057:	e9 9e f8 ff ff       	jmp    801078fa <alltraps>

8010805c <vector61>:
.globl vector61
vector61:
  pushl $0
8010805c:	6a 00                	push   $0x0
  pushl $61
8010805e:	6a 3d                	push   $0x3d
  jmp alltraps
80108060:	e9 95 f8 ff ff       	jmp    801078fa <alltraps>

80108065 <vector62>:
.globl vector62
vector62:
  pushl $0
80108065:	6a 00                	push   $0x0
  pushl $62
80108067:	6a 3e                	push   $0x3e
  jmp alltraps
80108069:	e9 8c f8 ff ff       	jmp    801078fa <alltraps>

8010806e <vector63>:
.globl vector63
vector63:
  pushl $0
8010806e:	6a 00                	push   $0x0
  pushl $63
80108070:	6a 3f                	push   $0x3f
  jmp alltraps
80108072:	e9 83 f8 ff ff       	jmp    801078fa <alltraps>

80108077 <vector64>:
.globl vector64
vector64:
  pushl $0
80108077:	6a 00                	push   $0x0
  pushl $64
80108079:	6a 40                	push   $0x40
  jmp alltraps
8010807b:	e9 7a f8 ff ff       	jmp    801078fa <alltraps>

80108080 <vector65>:
.globl vector65
vector65:
  pushl $0
80108080:	6a 00                	push   $0x0
  pushl $65
80108082:	6a 41                	push   $0x41
  jmp alltraps
80108084:	e9 71 f8 ff ff       	jmp    801078fa <alltraps>

80108089 <vector66>:
.globl vector66
vector66:
  pushl $0
80108089:	6a 00                	push   $0x0
  pushl $66
8010808b:	6a 42                	push   $0x42
  jmp alltraps
8010808d:	e9 68 f8 ff ff       	jmp    801078fa <alltraps>

80108092 <vector67>:
.globl vector67
vector67:
  pushl $0
80108092:	6a 00                	push   $0x0
  pushl $67
80108094:	6a 43                	push   $0x43
  jmp alltraps
80108096:	e9 5f f8 ff ff       	jmp    801078fa <alltraps>

8010809b <vector68>:
.globl vector68
vector68:
  pushl $0
8010809b:	6a 00                	push   $0x0
  pushl $68
8010809d:	6a 44                	push   $0x44
  jmp alltraps
8010809f:	e9 56 f8 ff ff       	jmp    801078fa <alltraps>

801080a4 <vector69>:
.globl vector69
vector69:
  pushl $0
801080a4:	6a 00                	push   $0x0
  pushl $69
801080a6:	6a 45                	push   $0x45
  jmp alltraps
801080a8:	e9 4d f8 ff ff       	jmp    801078fa <alltraps>

801080ad <vector70>:
.globl vector70
vector70:
  pushl $0
801080ad:	6a 00                	push   $0x0
  pushl $70
801080af:	6a 46                	push   $0x46
  jmp alltraps
801080b1:	e9 44 f8 ff ff       	jmp    801078fa <alltraps>

801080b6 <vector71>:
.globl vector71
vector71:
  pushl $0
801080b6:	6a 00                	push   $0x0
  pushl $71
801080b8:	6a 47                	push   $0x47
  jmp alltraps
801080ba:	e9 3b f8 ff ff       	jmp    801078fa <alltraps>

801080bf <vector72>:
.globl vector72
vector72:
  pushl $0
801080bf:	6a 00                	push   $0x0
  pushl $72
801080c1:	6a 48                	push   $0x48
  jmp alltraps
801080c3:	e9 32 f8 ff ff       	jmp    801078fa <alltraps>

801080c8 <vector73>:
.globl vector73
vector73:
  pushl $0
801080c8:	6a 00                	push   $0x0
  pushl $73
801080ca:	6a 49                	push   $0x49
  jmp alltraps
801080cc:	e9 29 f8 ff ff       	jmp    801078fa <alltraps>

801080d1 <vector74>:
.globl vector74
vector74:
  pushl $0
801080d1:	6a 00                	push   $0x0
  pushl $74
801080d3:	6a 4a                	push   $0x4a
  jmp alltraps
801080d5:	e9 20 f8 ff ff       	jmp    801078fa <alltraps>

801080da <vector75>:
.globl vector75
vector75:
  pushl $0
801080da:	6a 00                	push   $0x0
  pushl $75
801080dc:	6a 4b                	push   $0x4b
  jmp alltraps
801080de:	e9 17 f8 ff ff       	jmp    801078fa <alltraps>

801080e3 <vector76>:
.globl vector76
vector76:
  pushl $0
801080e3:	6a 00                	push   $0x0
  pushl $76
801080e5:	6a 4c                	push   $0x4c
  jmp alltraps
801080e7:	e9 0e f8 ff ff       	jmp    801078fa <alltraps>

801080ec <vector77>:
.globl vector77
vector77:
  pushl $0
801080ec:	6a 00                	push   $0x0
  pushl $77
801080ee:	6a 4d                	push   $0x4d
  jmp alltraps
801080f0:	e9 05 f8 ff ff       	jmp    801078fa <alltraps>

801080f5 <vector78>:
.globl vector78
vector78:
  pushl $0
801080f5:	6a 00                	push   $0x0
  pushl $78
801080f7:	6a 4e                	push   $0x4e
  jmp alltraps
801080f9:	e9 fc f7 ff ff       	jmp    801078fa <alltraps>

801080fe <vector79>:
.globl vector79
vector79:
  pushl $0
801080fe:	6a 00                	push   $0x0
  pushl $79
80108100:	6a 4f                	push   $0x4f
  jmp alltraps
80108102:	e9 f3 f7 ff ff       	jmp    801078fa <alltraps>

80108107 <vector80>:
.globl vector80
vector80:
  pushl $0
80108107:	6a 00                	push   $0x0
  pushl $80
80108109:	6a 50                	push   $0x50
  jmp alltraps
8010810b:	e9 ea f7 ff ff       	jmp    801078fa <alltraps>

80108110 <vector81>:
.globl vector81
vector81:
  pushl $0
80108110:	6a 00                	push   $0x0
  pushl $81
80108112:	6a 51                	push   $0x51
  jmp alltraps
80108114:	e9 e1 f7 ff ff       	jmp    801078fa <alltraps>

80108119 <vector82>:
.globl vector82
vector82:
  pushl $0
80108119:	6a 00                	push   $0x0
  pushl $82
8010811b:	6a 52                	push   $0x52
  jmp alltraps
8010811d:	e9 d8 f7 ff ff       	jmp    801078fa <alltraps>

80108122 <vector83>:
.globl vector83
vector83:
  pushl $0
80108122:	6a 00                	push   $0x0
  pushl $83
80108124:	6a 53                	push   $0x53
  jmp alltraps
80108126:	e9 cf f7 ff ff       	jmp    801078fa <alltraps>

8010812b <vector84>:
.globl vector84
vector84:
  pushl $0
8010812b:	6a 00                	push   $0x0
  pushl $84
8010812d:	6a 54                	push   $0x54
  jmp alltraps
8010812f:	e9 c6 f7 ff ff       	jmp    801078fa <alltraps>

80108134 <vector85>:
.globl vector85
vector85:
  pushl $0
80108134:	6a 00                	push   $0x0
  pushl $85
80108136:	6a 55                	push   $0x55
  jmp alltraps
80108138:	e9 bd f7 ff ff       	jmp    801078fa <alltraps>

8010813d <vector86>:
.globl vector86
vector86:
  pushl $0
8010813d:	6a 00                	push   $0x0
  pushl $86
8010813f:	6a 56                	push   $0x56
  jmp alltraps
80108141:	e9 b4 f7 ff ff       	jmp    801078fa <alltraps>

80108146 <vector87>:
.globl vector87
vector87:
  pushl $0
80108146:	6a 00                	push   $0x0
  pushl $87
80108148:	6a 57                	push   $0x57
  jmp alltraps
8010814a:	e9 ab f7 ff ff       	jmp    801078fa <alltraps>

8010814f <vector88>:
.globl vector88
vector88:
  pushl $0
8010814f:	6a 00                	push   $0x0
  pushl $88
80108151:	6a 58                	push   $0x58
  jmp alltraps
80108153:	e9 a2 f7 ff ff       	jmp    801078fa <alltraps>

80108158 <vector89>:
.globl vector89
vector89:
  pushl $0
80108158:	6a 00                	push   $0x0
  pushl $89
8010815a:	6a 59                	push   $0x59
  jmp alltraps
8010815c:	e9 99 f7 ff ff       	jmp    801078fa <alltraps>

80108161 <vector90>:
.globl vector90
vector90:
  pushl $0
80108161:	6a 00                	push   $0x0
  pushl $90
80108163:	6a 5a                	push   $0x5a
  jmp alltraps
80108165:	e9 90 f7 ff ff       	jmp    801078fa <alltraps>

8010816a <vector91>:
.globl vector91
vector91:
  pushl $0
8010816a:	6a 00                	push   $0x0
  pushl $91
8010816c:	6a 5b                	push   $0x5b
  jmp alltraps
8010816e:	e9 87 f7 ff ff       	jmp    801078fa <alltraps>

80108173 <vector92>:
.globl vector92
vector92:
  pushl $0
80108173:	6a 00                	push   $0x0
  pushl $92
80108175:	6a 5c                	push   $0x5c
  jmp alltraps
80108177:	e9 7e f7 ff ff       	jmp    801078fa <alltraps>

8010817c <vector93>:
.globl vector93
vector93:
  pushl $0
8010817c:	6a 00                	push   $0x0
  pushl $93
8010817e:	6a 5d                	push   $0x5d
  jmp alltraps
80108180:	e9 75 f7 ff ff       	jmp    801078fa <alltraps>

80108185 <vector94>:
.globl vector94
vector94:
  pushl $0
80108185:	6a 00                	push   $0x0
  pushl $94
80108187:	6a 5e                	push   $0x5e
  jmp alltraps
80108189:	e9 6c f7 ff ff       	jmp    801078fa <alltraps>

8010818e <vector95>:
.globl vector95
vector95:
  pushl $0
8010818e:	6a 00                	push   $0x0
  pushl $95
80108190:	6a 5f                	push   $0x5f
  jmp alltraps
80108192:	e9 63 f7 ff ff       	jmp    801078fa <alltraps>

80108197 <vector96>:
.globl vector96
vector96:
  pushl $0
80108197:	6a 00                	push   $0x0
  pushl $96
80108199:	6a 60                	push   $0x60
  jmp alltraps
8010819b:	e9 5a f7 ff ff       	jmp    801078fa <alltraps>

801081a0 <vector97>:
.globl vector97
vector97:
  pushl $0
801081a0:	6a 00                	push   $0x0
  pushl $97
801081a2:	6a 61                	push   $0x61
  jmp alltraps
801081a4:	e9 51 f7 ff ff       	jmp    801078fa <alltraps>

801081a9 <vector98>:
.globl vector98
vector98:
  pushl $0
801081a9:	6a 00                	push   $0x0
  pushl $98
801081ab:	6a 62                	push   $0x62
  jmp alltraps
801081ad:	e9 48 f7 ff ff       	jmp    801078fa <alltraps>

801081b2 <vector99>:
.globl vector99
vector99:
  pushl $0
801081b2:	6a 00                	push   $0x0
  pushl $99
801081b4:	6a 63                	push   $0x63
  jmp alltraps
801081b6:	e9 3f f7 ff ff       	jmp    801078fa <alltraps>

801081bb <vector100>:
.globl vector100
vector100:
  pushl $0
801081bb:	6a 00                	push   $0x0
  pushl $100
801081bd:	6a 64                	push   $0x64
  jmp alltraps
801081bf:	e9 36 f7 ff ff       	jmp    801078fa <alltraps>

801081c4 <vector101>:
.globl vector101
vector101:
  pushl $0
801081c4:	6a 00                	push   $0x0
  pushl $101
801081c6:	6a 65                	push   $0x65
  jmp alltraps
801081c8:	e9 2d f7 ff ff       	jmp    801078fa <alltraps>

801081cd <vector102>:
.globl vector102
vector102:
  pushl $0
801081cd:	6a 00                	push   $0x0
  pushl $102
801081cf:	6a 66                	push   $0x66
  jmp alltraps
801081d1:	e9 24 f7 ff ff       	jmp    801078fa <alltraps>

801081d6 <vector103>:
.globl vector103
vector103:
  pushl $0
801081d6:	6a 00                	push   $0x0
  pushl $103
801081d8:	6a 67                	push   $0x67
  jmp alltraps
801081da:	e9 1b f7 ff ff       	jmp    801078fa <alltraps>

801081df <vector104>:
.globl vector104
vector104:
  pushl $0
801081df:	6a 00                	push   $0x0
  pushl $104
801081e1:	6a 68                	push   $0x68
  jmp alltraps
801081e3:	e9 12 f7 ff ff       	jmp    801078fa <alltraps>

801081e8 <vector105>:
.globl vector105
vector105:
  pushl $0
801081e8:	6a 00                	push   $0x0
  pushl $105
801081ea:	6a 69                	push   $0x69
  jmp alltraps
801081ec:	e9 09 f7 ff ff       	jmp    801078fa <alltraps>

801081f1 <vector106>:
.globl vector106
vector106:
  pushl $0
801081f1:	6a 00                	push   $0x0
  pushl $106
801081f3:	6a 6a                	push   $0x6a
  jmp alltraps
801081f5:	e9 00 f7 ff ff       	jmp    801078fa <alltraps>

801081fa <vector107>:
.globl vector107
vector107:
  pushl $0
801081fa:	6a 00                	push   $0x0
  pushl $107
801081fc:	6a 6b                	push   $0x6b
  jmp alltraps
801081fe:	e9 f7 f6 ff ff       	jmp    801078fa <alltraps>

80108203 <vector108>:
.globl vector108
vector108:
  pushl $0
80108203:	6a 00                	push   $0x0
  pushl $108
80108205:	6a 6c                	push   $0x6c
  jmp alltraps
80108207:	e9 ee f6 ff ff       	jmp    801078fa <alltraps>

8010820c <vector109>:
.globl vector109
vector109:
  pushl $0
8010820c:	6a 00                	push   $0x0
  pushl $109
8010820e:	6a 6d                	push   $0x6d
  jmp alltraps
80108210:	e9 e5 f6 ff ff       	jmp    801078fa <alltraps>

80108215 <vector110>:
.globl vector110
vector110:
  pushl $0
80108215:	6a 00                	push   $0x0
  pushl $110
80108217:	6a 6e                	push   $0x6e
  jmp alltraps
80108219:	e9 dc f6 ff ff       	jmp    801078fa <alltraps>

8010821e <vector111>:
.globl vector111
vector111:
  pushl $0
8010821e:	6a 00                	push   $0x0
  pushl $111
80108220:	6a 6f                	push   $0x6f
  jmp alltraps
80108222:	e9 d3 f6 ff ff       	jmp    801078fa <alltraps>

80108227 <vector112>:
.globl vector112
vector112:
  pushl $0
80108227:	6a 00                	push   $0x0
  pushl $112
80108229:	6a 70                	push   $0x70
  jmp alltraps
8010822b:	e9 ca f6 ff ff       	jmp    801078fa <alltraps>

80108230 <vector113>:
.globl vector113
vector113:
  pushl $0
80108230:	6a 00                	push   $0x0
  pushl $113
80108232:	6a 71                	push   $0x71
  jmp alltraps
80108234:	e9 c1 f6 ff ff       	jmp    801078fa <alltraps>

80108239 <vector114>:
.globl vector114
vector114:
  pushl $0
80108239:	6a 00                	push   $0x0
  pushl $114
8010823b:	6a 72                	push   $0x72
  jmp alltraps
8010823d:	e9 b8 f6 ff ff       	jmp    801078fa <alltraps>

80108242 <vector115>:
.globl vector115
vector115:
  pushl $0
80108242:	6a 00                	push   $0x0
  pushl $115
80108244:	6a 73                	push   $0x73
  jmp alltraps
80108246:	e9 af f6 ff ff       	jmp    801078fa <alltraps>

8010824b <vector116>:
.globl vector116
vector116:
  pushl $0
8010824b:	6a 00                	push   $0x0
  pushl $116
8010824d:	6a 74                	push   $0x74
  jmp alltraps
8010824f:	e9 a6 f6 ff ff       	jmp    801078fa <alltraps>

80108254 <vector117>:
.globl vector117
vector117:
  pushl $0
80108254:	6a 00                	push   $0x0
  pushl $117
80108256:	6a 75                	push   $0x75
  jmp alltraps
80108258:	e9 9d f6 ff ff       	jmp    801078fa <alltraps>

8010825d <vector118>:
.globl vector118
vector118:
  pushl $0
8010825d:	6a 00                	push   $0x0
  pushl $118
8010825f:	6a 76                	push   $0x76
  jmp alltraps
80108261:	e9 94 f6 ff ff       	jmp    801078fa <alltraps>

80108266 <vector119>:
.globl vector119
vector119:
  pushl $0
80108266:	6a 00                	push   $0x0
  pushl $119
80108268:	6a 77                	push   $0x77
  jmp alltraps
8010826a:	e9 8b f6 ff ff       	jmp    801078fa <alltraps>

8010826f <vector120>:
.globl vector120
vector120:
  pushl $0
8010826f:	6a 00                	push   $0x0
  pushl $120
80108271:	6a 78                	push   $0x78
  jmp alltraps
80108273:	e9 82 f6 ff ff       	jmp    801078fa <alltraps>

80108278 <vector121>:
.globl vector121
vector121:
  pushl $0
80108278:	6a 00                	push   $0x0
  pushl $121
8010827a:	6a 79                	push   $0x79
  jmp alltraps
8010827c:	e9 79 f6 ff ff       	jmp    801078fa <alltraps>

80108281 <vector122>:
.globl vector122
vector122:
  pushl $0
80108281:	6a 00                	push   $0x0
  pushl $122
80108283:	6a 7a                	push   $0x7a
  jmp alltraps
80108285:	e9 70 f6 ff ff       	jmp    801078fa <alltraps>

8010828a <vector123>:
.globl vector123
vector123:
  pushl $0
8010828a:	6a 00                	push   $0x0
  pushl $123
8010828c:	6a 7b                	push   $0x7b
  jmp alltraps
8010828e:	e9 67 f6 ff ff       	jmp    801078fa <alltraps>

80108293 <vector124>:
.globl vector124
vector124:
  pushl $0
80108293:	6a 00                	push   $0x0
  pushl $124
80108295:	6a 7c                	push   $0x7c
  jmp alltraps
80108297:	e9 5e f6 ff ff       	jmp    801078fa <alltraps>

8010829c <vector125>:
.globl vector125
vector125:
  pushl $0
8010829c:	6a 00                	push   $0x0
  pushl $125
8010829e:	6a 7d                	push   $0x7d
  jmp alltraps
801082a0:	e9 55 f6 ff ff       	jmp    801078fa <alltraps>

801082a5 <vector126>:
.globl vector126
vector126:
  pushl $0
801082a5:	6a 00                	push   $0x0
  pushl $126
801082a7:	6a 7e                	push   $0x7e
  jmp alltraps
801082a9:	e9 4c f6 ff ff       	jmp    801078fa <alltraps>

801082ae <vector127>:
.globl vector127
vector127:
  pushl $0
801082ae:	6a 00                	push   $0x0
  pushl $127
801082b0:	6a 7f                	push   $0x7f
  jmp alltraps
801082b2:	e9 43 f6 ff ff       	jmp    801078fa <alltraps>

801082b7 <vector128>:
.globl vector128
vector128:
  pushl $0
801082b7:	6a 00                	push   $0x0
  pushl $128
801082b9:	68 80 00 00 00       	push   $0x80
  jmp alltraps
801082be:	e9 37 f6 ff ff       	jmp    801078fa <alltraps>

801082c3 <vector129>:
.globl vector129
vector129:
  pushl $0
801082c3:	6a 00                	push   $0x0
  pushl $129
801082c5:	68 81 00 00 00       	push   $0x81
  jmp alltraps
801082ca:	e9 2b f6 ff ff       	jmp    801078fa <alltraps>

801082cf <vector130>:
.globl vector130
vector130:
  pushl $0
801082cf:	6a 00                	push   $0x0
  pushl $130
801082d1:	68 82 00 00 00       	push   $0x82
  jmp alltraps
801082d6:	e9 1f f6 ff ff       	jmp    801078fa <alltraps>

801082db <vector131>:
.globl vector131
vector131:
  pushl $0
801082db:	6a 00                	push   $0x0
  pushl $131
801082dd:	68 83 00 00 00       	push   $0x83
  jmp alltraps
801082e2:	e9 13 f6 ff ff       	jmp    801078fa <alltraps>

801082e7 <vector132>:
.globl vector132
vector132:
  pushl $0
801082e7:	6a 00                	push   $0x0
  pushl $132
801082e9:	68 84 00 00 00       	push   $0x84
  jmp alltraps
801082ee:	e9 07 f6 ff ff       	jmp    801078fa <alltraps>

801082f3 <vector133>:
.globl vector133
vector133:
  pushl $0
801082f3:	6a 00                	push   $0x0
  pushl $133
801082f5:	68 85 00 00 00       	push   $0x85
  jmp alltraps
801082fa:	e9 fb f5 ff ff       	jmp    801078fa <alltraps>

801082ff <vector134>:
.globl vector134
vector134:
  pushl $0
801082ff:	6a 00                	push   $0x0
  pushl $134
80108301:	68 86 00 00 00       	push   $0x86
  jmp alltraps
80108306:	e9 ef f5 ff ff       	jmp    801078fa <alltraps>

8010830b <vector135>:
.globl vector135
vector135:
  pushl $0
8010830b:	6a 00                	push   $0x0
  pushl $135
8010830d:	68 87 00 00 00       	push   $0x87
  jmp alltraps
80108312:	e9 e3 f5 ff ff       	jmp    801078fa <alltraps>

80108317 <vector136>:
.globl vector136
vector136:
  pushl $0
80108317:	6a 00                	push   $0x0
  pushl $136
80108319:	68 88 00 00 00       	push   $0x88
  jmp alltraps
8010831e:	e9 d7 f5 ff ff       	jmp    801078fa <alltraps>

80108323 <vector137>:
.globl vector137
vector137:
  pushl $0
80108323:	6a 00                	push   $0x0
  pushl $137
80108325:	68 89 00 00 00       	push   $0x89
  jmp alltraps
8010832a:	e9 cb f5 ff ff       	jmp    801078fa <alltraps>

8010832f <vector138>:
.globl vector138
vector138:
  pushl $0
8010832f:	6a 00                	push   $0x0
  pushl $138
80108331:	68 8a 00 00 00       	push   $0x8a
  jmp alltraps
80108336:	e9 bf f5 ff ff       	jmp    801078fa <alltraps>

8010833b <vector139>:
.globl vector139
vector139:
  pushl $0
8010833b:	6a 00                	push   $0x0
  pushl $139
8010833d:	68 8b 00 00 00       	push   $0x8b
  jmp alltraps
80108342:	e9 b3 f5 ff ff       	jmp    801078fa <alltraps>

80108347 <vector140>:
.globl vector140
vector140:
  pushl $0
80108347:	6a 00                	push   $0x0
  pushl $140
80108349:	68 8c 00 00 00       	push   $0x8c
  jmp alltraps
8010834e:	e9 a7 f5 ff ff       	jmp    801078fa <alltraps>

80108353 <vector141>:
.globl vector141
vector141:
  pushl $0
80108353:	6a 00                	push   $0x0
  pushl $141
80108355:	68 8d 00 00 00       	push   $0x8d
  jmp alltraps
8010835a:	e9 9b f5 ff ff       	jmp    801078fa <alltraps>

8010835f <vector142>:
.globl vector142
vector142:
  pushl $0
8010835f:	6a 00                	push   $0x0
  pushl $142
80108361:	68 8e 00 00 00       	push   $0x8e
  jmp alltraps
80108366:	e9 8f f5 ff ff       	jmp    801078fa <alltraps>

8010836b <vector143>:
.globl vector143
vector143:
  pushl $0
8010836b:	6a 00                	push   $0x0
  pushl $143
8010836d:	68 8f 00 00 00       	push   $0x8f
  jmp alltraps
80108372:	e9 83 f5 ff ff       	jmp    801078fa <alltraps>

80108377 <vector144>:
.globl vector144
vector144:
  pushl $0
80108377:	6a 00                	push   $0x0
  pushl $144
80108379:	68 90 00 00 00       	push   $0x90
  jmp alltraps
8010837e:	e9 77 f5 ff ff       	jmp    801078fa <alltraps>

80108383 <vector145>:
.globl vector145
vector145:
  pushl $0
80108383:	6a 00                	push   $0x0
  pushl $145
80108385:	68 91 00 00 00       	push   $0x91
  jmp alltraps
8010838a:	e9 6b f5 ff ff       	jmp    801078fa <alltraps>

8010838f <vector146>:
.globl vector146
vector146:
  pushl $0
8010838f:	6a 00                	push   $0x0
  pushl $146
80108391:	68 92 00 00 00       	push   $0x92
  jmp alltraps
80108396:	e9 5f f5 ff ff       	jmp    801078fa <alltraps>

8010839b <vector147>:
.globl vector147
vector147:
  pushl $0
8010839b:	6a 00                	push   $0x0
  pushl $147
8010839d:	68 93 00 00 00       	push   $0x93
  jmp alltraps
801083a2:	e9 53 f5 ff ff       	jmp    801078fa <alltraps>

801083a7 <vector148>:
.globl vector148
vector148:
  pushl $0
801083a7:	6a 00                	push   $0x0
  pushl $148
801083a9:	68 94 00 00 00       	push   $0x94
  jmp alltraps
801083ae:	e9 47 f5 ff ff       	jmp    801078fa <alltraps>

801083b3 <vector149>:
.globl vector149
vector149:
  pushl $0
801083b3:	6a 00                	push   $0x0
  pushl $149
801083b5:	68 95 00 00 00       	push   $0x95
  jmp alltraps
801083ba:	e9 3b f5 ff ff       	jmp    801078fa <alltraps>

801083bf <vector150>:
.globl vector150
vector150:
  pushl $0
801083bf:	6a 00                	push   $0x0
  pushl $150
801083c1:	68 96 00 00 00       	push   $0x96
  jmp alltraps
801083c6:	e9 2f f5 ff ff       	jmp    801078fa <alltraps>

801083cb <vector151>:
.globl vector151
vector151:
  pushl $0
801083cb:	6a 00                	push   $0x0
  pushl $151
801083cd:	68 97 00 00 00       	push   $0x97
  jmp alltraps
801083d2:	e9 23 f5 ff ff       	jmp    801078fa <alltraps>

801083d7 <vector152>:
.globl vector152
vector152:
  pushl $0
801083d7:	6a 00                	push   $0x0
  pushl $152
801083d9:	68 98 00 00 00       	push   $0x98
  jmp alltraps
801083de:	e9 17 f5 ff ff       	jmp    801078fa <alltraps>

801083e3 <vector153>:
.globl vector153
vector153:
  pushl $0
801083e3:	6a 00                	push   $0x0
  pushl $153
801083e5:	68 99 00 00 00       	push   $0x99
  jmp alltraps
801083ea:	e9 0b f5 ff ff       	jmp    801078fa <alltraps>

801083ef <vector154>:
.globl vector154
vector154:
  pushl $0
801083ef:	6a 00                	push   $0x0
  pushl $154
801083f1:	68 9a 00 00 00       	push   $0x9a
  jmp alltraps
801083f6:	e9 ff f4 ff ff       	jmp    801078fa <alltraps>

801083fb <vector155>:
.globl vector155
vector155:
  pushl $0
801083fb:	6a 00                	push   $0x0
  pushl $155
801083fd:	68 9b 00 00 00       	push   $0x9b
  jmp alltraps
80108402:	e9 f3 f4 ff ff       	jmp    801078fa <alltraps>

80108407 <vector156>:
.globl vector156
vector156:
  pushl $0
80108407:	6a 00                	push   $0x0
  pushl $156
80108409:	68 9c 00 00 00       	push   $0x9c
  jmp alltraps
8010840e:	e9 e7 f4 ff ff       	jmp    801078fa <alltraps>

80108413 <vector157>:
.globl vector157
vector157:
  pushl $0
80108413:	6a 00                	push   $0x0
  pushl $157
80108415:	68 9d 00 00 00       	push   $0x9d
  jmp alltraps
8010841a:	e9 db f4 ff ff       	jmp    801078fa <alltraps>

8010841f <vector158>:
.globl vector158
vector158:
  pushl $0
8010841f:	6a 00                	push   $0x0
  pushl $158
80108421:	68 9e 00 00 00       	push   $0x9e
  jmp alltraps
80108426:	e9 cf f4 ff ff       	jmp    801078fa <alltraps>

8010842b <vector159>:
.globl vector159
vector159:
  pushl $0
8010842b:	6a 00                	push   $0x0
  pushl $159
8010842d:	68 9f 00 00 00       	push   $0x9f
  jmp alltraps
80108432:	e9 c3 f4 ff ff       	jmp    801078fa <alltraps>

80108437 <vector160>:
.globl vector160
vector160:
  pushl $0
80108437:	6a 00                	push   $0x0
  pushl $160
80108439:	68 a0 00 00 00       	push   $0xa0
  jmp alltraps
8010843e:	e9 b7 f4 ff ff       	jmp    801078fa <alltraps>

80108443 <vector161>:
.globl vector161
vector161:
  pushl $0
80108443:	6a 00                	push   $0x0
  pushl $161
80108445:	68 a1 00 00 00       	push   $0xa1
  jmp alltraps
8010844a:	e9 ab f4 ff ff       	jmp    801078fa <alltraps>

8010844f <vector162>:
.globl vector162
vector162:
  pushl $0
8010844f:	6a 00                	push   $0x0
  pushl $162
80108451:	68 a2 00 00 00       	push   $0xa2
  jmp alltraps
80108456:	e9 9f f4 ff ff       	jmp    801078fa <alltraps>

8010845b <vector163>:
.globl vector163
vector163:
  pushl $0
8010845b:	6a 00                	push   $0x0
  pushl $163
8010845d:	68 a3 00 00 00       	push   $0xa3
  jmp alltraps
80108462:	e9 93 f4 ff ff       	jmp    801078fa <alltraps>

80108467 <vector164>:
.globl vector164
vector164:
  pushl $0
80108467:	6a 00                	push   $0x0
  pushl $164
80108469:	68 a4 00 00 00       	push   $0xa4
  jmp alltraps
8010846e:	e9 87 f4 ff ff       	jmp    801078fa <alltraps>

80108473 <vector165>:
.globl vector165
vector165:
  pushl $0
80108473:	6a 00                	push   $0x0
  pushl $165
80108475:	68 a5 00 00 00       	push   $0xa5
  jmp alltraps
8010847a:	e9 7b f4 ff ff       	jmp    801078fa <alltraps>

8010847f <vector166>:
.globl vector166
vector166:
  pushl $0
8010847f:	6a 00                	push   $0x0
  pushl $166
80108481:	68 a6 00 00 00       	push   $0xa6
  jmp alltraps
80108486:	e9 6f f4 ff ff       	jmp    801078fa <alltraps>

8010848b <vector167>:
.globl vector167
vector167:
  pushl $0
8010848b:	6a 00                	push   $0x0
  pushl $167
8010848d:	68 a7 00 00 00       	push   $0xa7
  jmp alltraps
80108492:	e9 63 f4 ff ff       	jmp    801078fa <alltraps>

80108497 <vector168>:
.globl vector168
vector168:
  pushl $0
80108497:	6a 00                	push   $0x0
  pushl $168
80108499:	68 a8 00 00 00       	push   $0xa8
  jmp alltraps
8010849e:	e9 57 f4 ff ff       	jmp    801078fa <alltraps>

801084a3 <vector169>:
.globl vector169
vector169:
  pushl $0
801084a3:	6a 00                	push   $0x0
  pushl $169
801084a5:	68 a9 00 00 00       	push   $0xa9
  jmp alltraps
801084aa:	e9 4b f4 ff ff       	jmp    801078fa <alltraps>

801084af <vector170>:
.globl vector170
vector170:
  pushl $0
801084af:	6a 00                	push   $0x0
  pushl $170
801084b1:	68 aa 00 00 00       	push   $0xaa
  jmp alltraps
801084b6:	e9 3f f4 ff ff       	jmp    801078fa <alltraps>

801084bb <vector171>:
.globl vector171
vector171:
  pushl $0
801084bb:	6a 00                	push   $0x0
  pushl $171
801084bd:	68 ab 00 00 00       	push   $0xab
  jmp alltraps
801084c2:	e9 33 f4 ff ff       	jmp    801078fa <alltraps>

801084c7 <vector172>:
.globl vector172
vector172:
  pushl $0
801084c7:	6a 00                	push   $0x0
  pushl $172
801084c9:	68 ac 00 00 00       	push   $0xac
  jmp alltraps
801084ce:	e9 27 f4 ff ff       	jmp    801078fa <alltraps>

801084d3 <vector173>:
.globl vector173
vector173:
  pushl $0
801084d3:	6a 00                	push   $0x0
  pushl $173
801084d5:	68 ad 00 00 00       	push   $0xad
  jmp alltraps
801084da:	e9 1b f4 ff ff       	jmp    801078fa <alltraps>

801084df <vector174>:
.globl vector174
vector174:
  pushl $0
801084df:	6a 00                	push   $0x0
  pushl $174
801084e1:	68 ae 00 00 00       	push   $0xae
  jmp alltraps
801084e6:	e9 0f f4 ff ff       	jmp    801078fa <alltraps>

801084eb <vector175>:
.globl vector175
vector175:
  pushl $0
801084eb:	6a 00                	push   $0x0
  pushl $175
801084ed:	68 af 00 00 00       	push   $0xaf
  jmp alltraps
801084f2:	e9 03 f4 ff ff       	jmp    801078fa <alltraps>

801084f7 <vector176>:
.globl vector176
vector176:
  pushl $0
801084f7:	6a 00                	push   $0x0
  pushl $176
801084f9:	68 b0 00 00 00       	push   $0xb0
  jmp alltraps
801084fe:	e9 f7 f3 ff ff       	jmp    801078fa <alltraps>

80108503 <vector177>:
.globl vector177
vector177:
  pushl $0
80108503:	6a 00                	push   $0x0
  pushl $177
80108505:	68 b1 00 00 00       	push   $0xb1
  jmp alltraps
8010850a:	e9 eb f3 ff ff       	jmp    801078fa <alltraps>

8010850f <vector178>:
.globl vector178
vector178:
  pushl $0
8010850f:	6a 00                	push   $0x0
  pushl $178
80108511:	68 b2 00 00 00       	push   $0xb2
  jmp alltraps
80108516:	e9 df f3 ff ff       	jmp    801078fa <alltraps>

8010851b <vector179>:
.globl vector179
vector179:
  pushl $0
8010851b:	6a 00                	push   $0x0
  pushl $179
8010851d:	68 b3 00 00 00       	push   $0xb3
  jmp alltraps
80108522:	e9 d3 f3 ff ff       	jmp    801078fa <alltraps>

80108527 <vector180>:
.globl vector180
vector180:
  pushl $0
80108527:	6a 00                	push   $0x0
  pushl $180
80108529:	68 b4 00 00 00       	push   $0xb4
  jmp alltraps
8010852e:	e9 c7 f3 ff ff       	jmp    801078fa <alltraps>

80108533 <vector181>:
.globl vector181
vector181:
  pushl $0
80108533:	6a 00                	push   $0x0
  pushl $181
80108535:	68 b5 00 00 00       	push   $0xb5
  jmp alltraps
8010853a:	e9 bb f3 ff ff       	jmp    801078fa <alltraps>

8010853f <vector182>:
.globl vector182
vector182:
  pushl $0
8010853f:	6a 00                	push   $0x0
  pushl $182
80108541:	68 b6 00 00 00       	push   $0xb6
  jmp alltraps
80108546:	e9 af f3 ff ff       	jmp    801078fa <alltraps>

8010854b <vector183>:
.globl vector183
vector183:
  pushl $0
8010854b:	6a 00                	push   $0x0
  pushl $183
8010854d:	68 b7 00 00 00       	push   $0xb7
  jmp alltraps
80108552:	e9 a3 f3 ff ff       	jmp    801078fa <alltraps>

80108557 <vector184>:
.globl vector184
vector184:
  pushl $0
80108557:	6a 00                	push   $0x0
  pushl $184
80108559:	68 b8 00 00 00       	push   $0xb8
  jmp alltraps
8010855e:	e9 97 f3 ff ff       	jmp    801078fa <alltraps>

80108563 <vector185>:
.globl vector185
vector185:
  pushl $0
80108563:	6a 00                	push   $0x0
  pushl $185
80108565:	68 b9 00 00 00       	push   $0xb9
  jmp alltraps
8010856a:	e9 8b f3 ff ff       	jmp    801078fa <alltraps>

8010856f <vector186>:
.globl vector186
vector186:
  pushl $0
8010856f:	6a 00                	push   $0x0
  pushl $186
80108571:	68 ba 00 00 00       	push   $0xba
  jmp alltraps
80108576:	e9 7f f3 ff ff       	jmp    801078fa <alltraps>

8010857b <vector187>:
.globl vector187
vector187:
  pushl $0
8010857b:	6a 00                	push   $0x0
  pushl $187
8010857d:	68 bb 00 00 00       	push   $0xbb
  jmp alltraps
80108582:	e9 73 f3 ff ff       	jmp    801078fa <alltraps>

80108587 <vector188>:
.globl vector188
vector188:
  pushl $0
80108587:	6a 00                	push   $0x0
  pushl $188
80108589:	68 bc 00 00 00       	push   $0xbc
  jmp alltraps
8010858e:	e9 67 f3 ff ff       	jmp    801078fa <alltraps>

80108593 <vector189>:
.globl vector189
vector189:
  pushl $0
80108593:	6a 00                	push   $0x0
  pushl $189
80108595:	68 bd 00 00 00       	push   $0xbd
  jmp alltraps
8010859a:	e9 5b f3 ff ff       	jmp    801078fa <alltraps>

8010859f <vector190>:
.globl vector190
vector190:
  pushl $0
8010859f:	6a 00                	push   $0x0
  pushl $190
801085a1:	68 be 00 00 00       	push   $0xbe
  jmp alltraps
801085a6:	e9 4f f3 ff ff       	jmp    801078fa <alltraps>

801085ab <vector191>:
.globl vector191
vector191:
  pushl $0
801085ab:	6a 00                	push   $0x0
  pushl $191
801085ad:	68 bf 00 00 00       	push   $0xbf
  jmp alltraps
801085b2:	e9 43 f3 ff ff       	jmp    801078fa <alltraps>

801085b7 <vector192>:
.globl vector192
vector192:
  pushl $0
801085b7:	6a 00                	push   $0x0
  pushl $192
801085b9:	68 c0 00 00 00       	push   $0xc0
  jmp alltraps
801085be:	e9 37 f3 ff ff       	jmp    801078fa <alltraps>

801085c3 <vector193>:
.globl vector193
vector193:
  pushl $0
801085c3:	6a 00                	push   $0x0
  pushl $193
801085c5:	68 c1 00 00 00       	push   $0xc1
  jmp alltraps
801085ca:	e9 2b f3 ff ff       	jmp    801078fa <alltraps>

801085cf <vector194>:
.globl vector194
vector194:
  pushl $0
801085cf:	6a 00                	push   $0x0
  pushl $194
801085d1:	68 c2 00 00 00       	push   $0xc2
  jmp alltraps
801085d6:	e9 1f f3 ff ff       	jmp    801078fa <alltraps>

801085db <vector195>:
.globl vector195
vector195:
  pushl $0
801085db:	6a 00                	push   $0x0
  pushl $195
801085dd:	68 c3 00 00 00       	push   $0xc3
  jmp alltraps
801085e2:	e9 13 f3 ff ff       	jmp    801078fa <alltraps>

801085e7 <vector196>:
.globl vector196
vector196:
  pushl $0
801085e7:	6a 00                	push   $0x0
  pushl $196
801085e9:	68 c4 00 00 00       	push   $0xc4
  jmp alltraps
801085ee:	e9 07 f3 ff ff       	jmp    801078fa <alltraps>

801085f3 <vector197>:
.globl vector197
vector197:
  pushl $0
801085f3:	6a 00                	push   $0x0
  pushl $197
801085f5:	68 c5 00 00 00       	push   $0xc5
  jmp alltraps
801085fa:	e9 fb f2 ff ff       	jmp    801078fa <alltraps>

801085ff <vector198>:
.globl vector198
vector198:
  pushl $0
801085ff:	6a 00                	push   $0x0
  pushl $198
80108601:	68 c6 00 00 00       	push   $0xc6
  jmp alltraps
80108606:	e9 ef f2 ff ff       	jmp    801078fa <alltraps>

8010860b <vector199>:
.globl vector199
vector199:
  pushl $0
8010860b:	6a 00                	push   $0x0
  pushl $199
8010860d:	68 c7 00 00 00       	push   $0xc7
  jmp alltraps
80108612:	e9 e3 f2 ff ff       	jmp    801078fa <alltraps>

80108617 <vector200>:
.globl vector200
vector200:
  pushl $0
80108617:	6a 00                	push   $0x0
  pushl $200
80108619:	68 c8 00 00 00       	push   $0xc8
  jmp alltraps
8010861e:	e9 d7 f2 ff ff       	jmp    801078fa <alltraps>

80108623 <vector201>:
.globl vector201
vector201:
  pushl $0
80108623:	6a 00                	push   $0x0
  pushl $201
80108625:	68 c9 00 00 00       	push   $0xc9
  jmp alltraps
8010862a:	e9 cb f2 ff ff       	jmp    801078fa <alltraps>

8010862f <vector202>:
.globl vector202
vector202:
  pushl $0
8010862f:	6a 00                	push   $0x0
  pushl $202
80108631:	68 ca 00 00 00       	push   $0xca
  jmp alltraps
80108636:	e9 bf f2 ff ff       	jmp    801078fa <alltraps>

8010863b <vector203>:
.globl vector203
vector203:
  pushl $0
8010863b:	6a 00                	push   $0x0
  pushl $203
8010863d:	68 cb 00 00 00       	push   $0xcb
  jmp alltraps
80108642:	e9 b3 f2 ff ff       	jmp    801078fa <alltraps>

80108647 <vector204>:
.globl vector204
vector204:
  pushl $0
80108647:	6a 00                	push   $0x0
  pushl $204
80108649:	68 cc 00 00 00       	push   $0xcc
  jmp alltraps
8010864e:	e9 a7 f2 ff ff       	jmp    801078fa <alltraps>

80108653 <vector205>:
.globl vector205
vector205:
  pushl $0
80108653:	6a 00                	push   $0x0
  pushl $205
80108655:	68 cd 00 00 00       	push   $0xcd
  jmp alltraps
8010865a:	e9 9b f2 ff ff       	jmp    801078fa <alltraps>

8010865f <vector206>:
.globl vector206
vector206:
  pushl $0
8010865f:	6a 00                	push   $0x0
  pushl $206
80108661:	68 ce 00 00 00       	push   $0xce
  jmp alltraps
80108666:	e9 8f f2 ff ff       	jmp    801078fa <alltraps>

8010866b <vector207>:
.globl vector207
vector207:
  pushl $0
8010866b:	6a 00                	push   $0x0
  pushl $207
8010866d:	68 cf 00 00 00       	push   $0xcf
  jmp alltraps
80108672:	e9 83 f2 ff ff       	jmp    801078fa <alltraps>

80108677 <vector208>:
.globl vector208
vector208:
  pushl $0
80108677:	6a 00                	push   $0x0
  pushl $208
80108679:	68 d0 00 00 00       	push   $0xd0
  jmp alltraps
8010867e:	e9 77 f2 ff ff       	jmp    801078fa <alltraps>

80108683 <vector209>:
.globl vector209
vector209:
  pushl $0
80108683:	6a 00                	push   $0x0
  pushl $209
80108685:	68 d1 00 00 00       	push   $0xd1
  jmp alltraps
8010868a:	e9 6b f2 ff ff       	jmp    801078fa <alltraps>

8010868f <vector210>:
.globl vector210
vector210:
  pushl $0
8010868f:	6a 00                	push   $0x0
  pushl $210
80108691:	68 d2 00 00 00       	push   $0xd2
  jmp alltraps
80108696:	e9 5f f2 ff ff       	jmp    801078fa <alltraps>

8010869b <vector211>:
.globl vector211
vector211:
  pushl $0
8010869b:	6a 00                	push   $0x0
  pushl $211
8010869d:	68 d3 00 00 00       	push   $0xd3
  jmp alltraps
801086a2:	e9 53 f2 ff ff       	jmp    801078fa <alltraps>

801086a7 <vector212>:
.globl vector212
vector212:
  pushl $0
801086a7:	6a 00                	push   $0x0
  pushl $212
801086a9:	68 d4 00 00 00       	push   $0xd4
  jmp alltraps
801086ae:	e9 47 f2 ff ff       	jmp    801078fa <alltraps>

801086b3 <vector213>:
.globl vector213
vector213:
  pushl $0
801086b3:	6a 00                	push   $0x0
  pushl $213
801086b5:	68 d5 00 00 00       	push   $0xd5
  jmp alltraps
801086ba:	e9 3b f2 ff ff       	jmp    801078fa <alltraps>

801086bf <vector214>:
.globl vector214
vector214:
  pushl $0
801086bf:	6a 00                	push   $0x0
  pushl $214
801086c1:	68 d6 00 00 00       	push   $0xd6
  jmp alltraps
801086c6:	e9 2f f2 ff ff       	jmp    801078fa <alltraps>

801086cb <vector215>:
.globl vector215
vector215:
  pushl $0
801086cb:	6a 00                	push   $0x0
  pushl $215
801086cd:	68 d7 00 00 00       	push   $0xd7
  jmp alltraps
801086d2:	e9 23 f2 ff ff       	jmp    801078fa <alltraps>

801086d7 <vector216>:
.globl vector216
vector216:
  pushl $0
801086d7:	6a 00                	push   $0x0
  pushl $216
801086d9:	68 d8 00 00 00       	push   $0xd8
  jmp alltraps
801086de:	e9 17 f2 ff ff       	jmp    801078fa <alltraps>

801086e3 <vector217>:
.globl vector217
vector217:
  pushl $0
801086e3:	6a 00                	push   $0x0
  pushl $217
801086e5:	68 d9 00 00 00       	push   $0xd9
  jmp alltraps
801086ea:	e9 0b f2 ff ff       	jmp    801078fa <alltraps>

801086ef <vector218>:
.globl vector218
vector218:
  pushl $0
801086ef:	6a 00                	push   $0x0
  pushl $218
801086f1:	68 da 00 00 00       	push   $0xda
  jmp alltraps
801086f6:	e9 ff f1 ff ff       	jmp    801078fa <alltraps>

801086fb <vector219>:
.globl vector219
vector219:
  pushl $0
801086fb:	6a 00                	push   $0x0
  pushl $219
801086fd:	68 db 00 00 00       	push   $0xdb
  jmp alltraps
80108702:	e9 f3 f1 ff ff       	jmp    801078fa <alltraps>

80108707 <vector220>:
.globl vector220
vector220:
  pushl $0
80108707:	6a 00                	push   $0x0
  pushl $220
80108709:	68 dc 00 00 00       	push   $0xdc
  jmp alltraps
8010870e:	e9 e7 f1 ff ff       	jmp    801078fa <alltraps>

80108713 <vector221>:
.globl vector221
vector221:
  pushl $0
80108713:	6a 00                	push   $0x0
  pushl $221
80108715:	68 dd 00 00 00       	push   $0xdd
  jmp alltraps
8010871a:	e9 db f1 ff ff       	jmp    801078fa <alltraps>

8010871f <vector222>:
.globl vector222
vector222:
  pushl $0
8010871f:	6a 00                	push   $0x0
  pushl $222
80108721:	68 de 00 00 00       	push   $0xde
  jmp alltraps
80108726:	e9 cf f1 ff ff       	jmp    801078fa <alltraps>

8010872b <vector223>:
.globl vector223
vector223:
  pushl $0
8010872b:	6a 00                	push   $0x0
  pushl $223
8010872d:	68 df 00 00 00       	push   $0xdf
  jmp alltraps
80108732:	e9 c3 f1 ff ff       	jmp    801078fa <alltraps>

80108737 <vector224>:
.globl vector224
vector224:
  pushl $0
80108737:	6a 00                	push   $0x0
  pushl $224
80108739:	68 e0 00 00 00       	push   $0xe0
  jmp alltraps
8010873e:	e9 b7 f1 ff ff       	jmp    801078fa <alltraps>

80108743 <vector225>:
.globl vector225
vector225:
  pushl $0
80108743:	6a 00                	push   $0x0
  pushl $225
80108745:	68 e1 00 00 00       	push   $0xe1
  jmp alltraps
8010874a:	e9 ab f1 ff ff       	jmp    801078fa <alltraps>

8010874f <vector226>:
.globl vector226
vector226:
  pushl $0
8010874f:	6a 00                	push   $0x0
  pushl $226
80108751:	68 e2 00 00 00       	push   $0xe2
  jmp alltraps
80108756:	e9 9f f1 ff ff       	jmp    801078fa <alltraps>

8010875b <vector227>:
.globl vector227
vector227:
  pushl $0
8010875b:	6a 00                	push   $0x0
  pushl $227
8010875d:	68 e3 00 00 00       	push   $0xe3
  jmp alltraps
80108762:	e9 93 f1 ff ff       	jmp    801078fa <alltraps>

80108767 <vector228>:
.globl vector228
vector228:
  pushl $0
80108767:	6a 00                	push   $0x0
  pushl $228
80108769:	68 e4 00 00 00       	push   $0xe4
  jmp alltraps
8010876e:	e9 87 f1 ff ff       	jmp    801078fa <alltraps>

80108773 <vector229>:
.globl vector229
vector229:
  pushl $0
80108773:	6a 00                	push   $0x0
  pushl $229
80108775:	68 e5 00 00 00       	push   $0xe5
  jmp alltraps
8010877a:	e9 7b f1 ff ff       	jmp    801078fa <alltraps>

8010877f <vector230>:
.globl vector230
vector230:
  pushl $0
8010877f:	6a 00                	push   $0x0
  pushl $230
80108781:	68 e6 00 00 00       	push   $0xe6
  jmp alltraps
80108786:	e9 6f f1 ff ff       	jmp    801078fa <alltraps>

8010878b <vector231>:
.globl vector231
vector231:
  pushl $0
8010878b:	6a 00                	push   $0x0
  pushl $231
8010878d:	68 e7 00 00 00       	push   $0xe7
  jmp alltraps
80108792:	e9 63 f1 ff ff       	jmp    801078fa <alltraps>

80108797 <vector232>:
.globl vector232
vector232:
  pushl $0
80108797:	6a 00                	push   $0x0
  pushl $232
80108799:	68 e8 00 00 00       	push   $0xe8
  jmp alltraps
8010879e:	e9 57 f1 ff ff       	jmp    801078fa <alltraps>

801087a3 <vector233>:
.globl vector233
vector233:
  pushl $0
801087a3:	6a 00                	push   $0x0
  pushl $233
801087a5:	68 e9 00 00 00       	push   $0xe9
  jmp alltraps
801087aa:	e9 4b f1 ff ff       	jmp    801078fa <alltraps>

801087af <vector234>:
.globl vector234
vector234:
  pushl $0
801087af:	6a 00                	push   $0x0
  pushl $234
801087b1:	68 ea 00 00 00       	push   $0xea
  jmp alltraps
801087b6:	e9 3f f1 ff ff       	jmp    801078fa <alltraps>

801087bb <vector235>:
.globl vector235
vector235:
  pushl $0
801087bb:	6a 00                	push   $0x0
  pushl $235
801087bd:	68 eb 00 00 00       	push   $0xeb
  jmp alltraps
801087c2:	e9 33 f1 ff ff       	jmp    801078fa <alltraps>

801087c7 <vector236>:
.globl vector236
vector236:
  pushl $0
801087c7:	6a 00                	push   $0x0
  pushl $236
801087c9:	68 ec 00 00 00       	push   $0xec
  jmp alltraps
801087ce:	e9 27 f1 ff ff       	jmp    801078fa <alltraps>

801087d3 <vector237>:
.globl vector237
vector237:
  pushl $0
801087d3:	6a 00                	push   $0x0
  pushl $237
801087d5:	68 ed 00 00 00       	push   $0xed
  jmp alltraps
801087da:	e9 1b f1 ff ff       	jmp    801078fa <alltraps>

801087df <vector238>:
.globl vector238
vector238:
  pushl $0
801087df:	6a 00                	push   $0x0
  pushl $238
801087e1:	68 ee 00 00 00       	push   $0xee
  jmp alltraps
801087e6:	e9 0f f1 ff ff       	jmp    801078fa <alltraps>

801087eb <vector239>:
.globl vector239
vector239:
  pushl $0
801087eb:	6a 00                	push   $0x0
  pushl $239
801087ed:	68 ef 00 00 00       	push   $0xef
  jmp alltraps
801087f2:	e9 03 f1 ff ff       	jmp    801078fa <alltraps>

801087f7 <vector240>:
.globl vector240
vector240:
  pushl $0
801087f7:	6a 00                	push   $0x0
  pushl $240
801087f9:	68 f0 00 00 00       	push   $0xf0
  jmp alltraps
801087fe:	e9 f7 f0 ff ff       	jmp    801078fa <alltraps>

80108803 <vector241>:
.globl vector241
vector241:
  pushl $0
80108803:	6a 00                	push   $0x0
  pushl $241
80108805:	68 f1 00 00 00       	push   $0xf1
  jmp alltraps
8010880a:	e9 eb f0 ff ff       	jmp    801078fa <alltraps>

8010880f <vector242>:
.globl vector242
vector242:
  pushl $0
8010880f:	6a 00                	push   $0x0
  pushl $242
80108811:	68 f2 00 00 00       	push   $0xf2
  jmp alltraps
80108816:	e9 df f0 ff ff       	jmp    801078fa <alltraps>

8010881b <vector243>:
.globl vector243
vector243:
  pushl $0
8010881b:	6a 00                	push   $0x0
  pushl $243
8010881d:	68 f3 00 00 00       	push   $0xf3
  jmp alltraps
80108822:	e9 d3 f0 ff ff       	jmp    801078fa <alltraps>

80108827 <vector244>:
.globl vector244
vector244:
  pushl $0
80108827:	6a 00                	push   $0x0
  pushl $244
80108829:	68 f4 00 00 00       	push   $0xf4
  jmp alltraps
8010882e:	e9 c7 f0 ff ff       	jmp    801078fa <alltraps>

80108833 <vector245>:
.globl vector245
vector245:
  pushl $0
80108833:	6a 00                	push   $0x0
  pushl $245
80108835:	68 f5 00 00 00       	push   $0xf5
  jmp alltraps
8010883a:	e9 bb f0 ff ff       	jmp    801078fa <alltraps>

8010883f <vector246>:
.globl vector246
vector246:
  pushl $0
8010883f:	6a 00                	push   $0x0
  pushl $246
80108841:	68 f6 00 00 00       	push   $0xf6
  jmp alltraps
80108846:	e9 af f0 ff ff       	jmp    801078fa <alltraps>

8010884b <vector247>:
.globl vector247
vector247:
  pushl $0
8010884b:	6a 00                	push   $0x0
  pushl $247
8010884d:	68 f7 00 00 00       	push   $0xf7
  jmp alltraps
80108852:	e9 a3 f0 ff ff       	jmp    801078fa <alltraps>

80108857 <vector248>:
.globl vector248
vector248:
  pushl $0
80108857:	6a 00                	push   $0x0
  pushl $248
80108859:	68 f8 00 00 00       	push   $0xf8
  jmp alltraps
8010885e:	e9 97 f0 ff ff       	jmp    801078fa <alltraps>

80108863 <vector249>:
.globl vector249
vector249:
  pushl $0
80108863:	6a 00                	push   $0x0
  pushl $249
80108865:	68 f9 00 00 00       	push   $0xf9
  jmp alltraps
8010886a:	e9 8b f0 ff ff       	jmp    801078fa <alltraps>

8010886f <vector250>:
.globl vector250
vector250:
  pushl $0
8010886f:	6a 00                	push   $0x0
  pushl $250
80108871:	68 fa 00 00 00       	push   $0xfa
  jmp alltraps
80108876:	e9 7f f0 ff ff       	jmp    801078fa <alltraps>

8010887b <vector251>:
.globl vector251
vector251:
  pushl $0
8010887b:	6a 00                	push   $0x0
  pushl $251
8010887d:	68 fb 00 00 00       	push   $0xfb
  jmp alltraps
80108882:	e9 73 f0 ff ff       	jmp    801078fa <alltraps>

80108887 <vector252>:
.globl vector252
vector252:
  pushl $0
80108887:	6a 00                	push   $0x0
  pushl $252
80108889:	68 fc 00 00 00       	push   $0xfc
  jmp alltraps
8010888e:	e9 67 f0 ff ff       	jmp    801078fa <alltraps>

80108893 <vector253>:
.globl vector253
vector253:
  pushl $0
80108893:	6a 00                	push   $0x0
  pushl $253
80108895:	68 fd 00 00 00       	push   $0xfd
  jmp alltraps
8010889a:	e9 5b f0 ff ff       	jmp    801078fa <alltraps>

8010889f <vector254>:
.globl vector254
vector254:
  pushl $0
8010889f:	6a 00                	push   $0x0
  pushl $254
801088a1:	68 fe 00 00 00       	push   $0xfe
  jmp alltraps
801088a6:	e9 4f f0 ff ff       	jmp    801078fa <alltraps>

801088ab <vector255>:
.globl vector255
vector255:
  pushl $0
801088ab:	6a 00                	push   $0x0
  pushl $255
801088ad:	68 ff 00 00 00       	push   $0xff
  jmp alltraps
801088b2:	e9 43 f0 ff ff       	jmp    801078fa <alltraps>
801088b7:	66 90                	xchg   %ax,%ax
801088b9:	66 90                	xchg   %ax,%ax
801088bb:	66 90                	xchg   %ax,%ax
801088bd:	66 90                	xchg   %ax,%ax
801088bf:	90                   	nop

801088c0 <deallocuvm.part.0>:
// Deallocate user pages to bring the process size from oldsz to
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
int
deallocuvm(pde_t *pgdir, uint oldsz, uint newsz)
801088c0:	55                   	push   %ebp
801088c1:	89 e5                	mov    %esp,%ebp
801088c3:	57                   	push   %edi
801088c4:	56                   	push   %esi
801088c5:	53                   	push   %ebx
  uint a, pa;

  if(newsz >= oldsz)
    return oldsz;

  a = PGROUNDUP(newsz);
801088c6:	8d 99 ff 0f 00 00    	lea    0xfff(%ecx),%ebx
801088cc:	81 e3 00 f0 ff ff    	and    $0xfffff000,%ebx
deallocuvm(pde_t *pgdir, uint oldsz, uint newsz)
801088d2:	83 ec 1c             	sub    $0x1c,%esp
  for(; a  < oldsz; a += PGSIZE){
801088d5:	39 d3                	cmp    %edx,%ebx
801088d7:	73 6c                	jae    80108945 <deallocuvm.part.0+0x85>
801088d9:	89 4d e0             	mov    %ecx,-0x20(%ebp)
801088dc:	89 c6                	mov    %eax,%esi
801088de:	89 d7                	mov    %edx,%edi
801088e0:	eb 28                	jmp    8010890a <deallocuvm.part.0+0x4a>
801088e2:	eb 1c                	jmp    80108900 <deallocuvm.part.0+0x40>
801088e4:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
801088e8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801088ef:	00 
801088f0:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801088f7:	00 
801088f8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
801088ff:	00 
    pte = walkpgdir(pgdir, (char*)a, 0);
    if(!pte)
      a = PGADDR(PDX(a) + 1, 0, 0) - PGSIZE;
80108900:	8d 5a 01             	lea    0x1(%edx),%ebx
80108903:	c1 e3 16             	shl    $0x16,%ebx
  for(; a  < oldsz; a += PGSIZE){
80108906:	39 fb                	cmp    %edi,%ebx
80108908:	73 38                	jae    80108942 <deallocuvm.part.0+0x82>
  pde = &pgdir[PDX(va)];
8010890a:	89 da                	mov    %ebx,%edx
8010890c:	c1 ea 16             	shr    $0x16,%edx
  if(*pde & PTE_P){
8010890f:	8b 04 96             	mov    (%esi,%edx,4),%eax
80108912:	a8 01                	test   $0x1,%al
80108914:	74 ea                	je     80108900 <deallocuvm.part.0+0x40>
  return &pgtab[PTX(va)];
80108916:	89 d9                	mov    %ebx,%ecx
    pgtab = (pte_t*)P2V(PTE_ADDR(*pde));
80108918:	25 00 f0 ff ff       	and    $0xfffff000,%eax
  return &pgtab[PTX(va)];
8010891d:	c1 e9 0a             	shr    $0xa,%ecx
80108920:	81 e1 fc 0f 00 00    	and    $0xffc,%ecx
80108926:	8d 84 08 00 00 00 80 	lea    -0x80000000(%eax,%ecx,1),%eax
    if(!pte)
8010892d:	85 c0                	test   %eax,%eax
8010892f:	74 cf                	je     80108900 <deallocuvm.part.0+0x40>
    else if((*pte & PTE_P) != 0){
80108931:	8b 10                	mov    (%eax),%edx
80108933:	f6 c2 01             	test   $0x1,%dl
80108936:	75 18                	jne    80108950 <deallocuvm.part.0+0x90>
  for(; a  < oldsz; a += PGSIZE){
80108938:	81 c3 00 10 00 00    	add    $0x1000,%ebx
8010893e:	39 fb                	cmp    %edi,%ebx
80108940:	72 c8                	jb     8010890a <deallocuvm.part.0+0x4a>
80108942:	8b 4d e0             	mov    -0x20(%ebp),%ecx
      kfree(v);
      *pte = 0;
    }
  }
  return newsz;
}
80108945:	8d 65 f4             	lea    -0xc(%ebp),%esp
80108948:	89 c8                	mov    %ecx,%eax
8010894a:	5b                   	pop    %ebx
8010894b:	5e                   	pop    %esi
8010894c:	5f                   	pop    %edi
8010894d:	5d                   	pop    %ebp
8010894e:	c3                   	ret
8010894f:	90                   	nop
      if(pa == 0)
80108950:	81 e2 00 f0 ff ff    	and    $0xfffff000,%edx
80108956:	74 26                	je     8010897e <deallocuvm.part.0+0xbe>
      kfree(v);
80108958:	83 ec 0c             	sub    $0xc,%esp
      char *v = P2V(pa);
8010895b:	81 c2 00 00 00 80    	add    $0x80000000,%edx
80108961:	89 45 e4             	mov    %eax,-0x1c(%ebp)
  for(; a  < oldsz; a += PGSIZE){
80108964:	81 c3 00 10 00 00    	add    $0x1000,%ebx
      kfree(v);
8010896a:	52                   	push   %edx
8010896b:	e8 10 ba ff ff       	call   80104380 <kfree>
      *pte = 0;
80108970:	8b 45 e4             	mov    -0x1c(%ebp),%eax
  for(; a  < oldsz; a += PGSIZE){
80108973:	83 c4 10             	add    $0x10,%esp
      *pte = 0;
80108976:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
8010897c:	eb 88                	jmp    80108906 <deallocuvm.part.0+0x46>
        panic("kfree");
8010897e:	83 ec 0c             	sub    $0xc,%esp
80108981:	68 e9 99 10 80       	push   $0x801099e9
80108986:	e8 d5 97 ff ff       	call   80102160 <panic>
8010898b:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi

80108990 <mappages>:
{
80108990:	55                   	push   %ebp
80108991:	89 e5                	mov    %esp,%ebp
80108993:	57                   	push   %edi
  last = (char*)PGROUNDDOWN(((uint)va) + size - 1);
80108994:	8d 7c 0a ff          	lea    -0x1(%edx,%ecx,1),%edi
{
80108998:	56                   	push   %esi
  last = (char*)PGROUNDDOWN(((uint)va) + size - 1);
80108999:	81 e7 00 f0 ff ff    	and    $0xfffff000,%edi
8010899f:	89 c6                	mov    %eax,%esi
{
801089a1:	53                   	push   %ebx
  a = (char*)PGROUNDDOWN((uint)va);
801089a2:	89 d3                	mov    %edx,%ebx
801089a4:	81 e3 00 f0 ff ff    	and    $0xfffff000,%ebx
{
801089aa:	83 ec 1c             	sub    $0x1c,%esp
801089ad:	8b 4d 08             	mov    0x8(%ebp),%ecx
  last = (char*)PGROUNDDOWN(((uint)va) + size - 1);
801089b0:	89 7d e4             	mov    %edi,-0x1c(%ebp)
801089b3:	29 d9                	sub    %ebx,%ecx
801089b5:	89 4d e0             	mov    %ecx,-0x20(%ebp)
801089b8:	eb 42                	jmp    801089fc <mappages+0x6c>
801089ba:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  return &pgtab[PTX(va)];
801089c0:	89 da                	mov    %ebx,%edx
    pgtab = (pte_t*)P2V(PTE_ADDR(*pde));
801089c2:	25 00 f0 ff ff       	and    $0xfffff000,%eax
  return &pgtab[PTX(va)];
801089c7:	c1 ea 0a             	shr    $0xa,%edx
801089ca:	81 e2 fc 0f 00 00    	and    $0xffc,%edx
801089d0:	8d 94 10 00 00 00 80 	lea    -0x80000000(%eax,%edx,1),%edx
    if((pte = walkpgdir(pgdir, a, 1)) == 0)
801089d7:	85 d2                	test   %edx,%edx
801089d9:	74 6d                	je     80108a48 <mappages+0xb8>
    if(*pte & PTE_P)
801089db:	f6 02 01             	testb  $0x1,(%edx)
801089de:	0f 85 7e 00 00 00    	jne    80108a62 <mappages+0xd2>
    *pte = pa | perm | PTE_P;
801089e4:	8b 45 e0             	mov    -0x20(%ebp),%eax
801089e7:	01 d8                	add    %ebx,%eax
801089e9:	0b 45 0c             	or     0xc(%ebp),%eax
801089ec:	83 c8 01             	or     $0x1,%eax
801089ef:	89 02                	mov    %eax,(%edx)
    if(a == last)
801089f1:	3b 5d e4             	cmp    -0x1c(%ebp),%ebx
801089f4:	74 62                	je     80108a58 <mappages+0xc8>
    a += PGSIZE;
801089f6:	81 c3 00 10 00 00    	add    $0x1000,%ebx
  pde = &pgdir[PDX(va)];
801089fc:	89 d8                	mov    %ebx,%eax
801089fe:	c1 e8 16             	shr    $0x16,%eax
80108a01:	8d 3c 86             	lea    (%esi,%eax,4),%edi
  if(*pde & PTE_P){
80108a04:	8b 07                	mov    (%edi),%eax
80108a06:	a8 01                	test   $0x1,%al
80108a08:	75 b6                	jne    801089c0 <mappages+0x30>
    if(!alloc || (pgtab = (pte_t*)kalloc()) == 0)
80108a0a:	e8 41 bb ff ff       	call   80104550 <kalloc>
80108a0f:	85 c0                	test   %eax,%eax
80108a11:	74 35                	je     80108a48 <mappages+0xb8>
    memset(pgtab, 0, PGSIZE);
80108a13:	83 ec 04             	sub    $0x4,%esp
80108a16:	68 00 10 00 00       	push   $0x1000
80108a1b:	6a 00                	push   $0x0
80108a1d:	50                   	push   %eax
80108a1e:	89 45 dc             	mov    %eax,-0x24(%ebp)
80108a21:	e8 ba dc ff ff       	call   801066e0 <memset>
    *pde = V2P(pgtab) | PTE_P | PTE_W | PTE_U;
80108a26:	8b 55 dc             	mov    -0x24(%ebp),%edx
  return &pgtab[PTX(va)];
80108a29:	83 c4 10             	add    $0x10,%esp
    *pde = V2P(pgtab) | PTE_P | PTE_W | PTE_U;
80108a2c:	8d 82 00 00 00 80    	lea    -0x80000000(%edx),%eax
80108a32:	83 c8 07             	or     $0x7,%eax
80108a35:	89 07                	mov    %eax,(%edi)
  return &pgtab[PTX(va)];
80108a37:	89 d8                	mov    %ebx,%eax
80108a39:	c1 e8 0a             	shr    $0xa,%eax
80108a3c:	25 fc 0f 00 00       	and    $0xffc,%eax
80108a41:	01 c2                	add    %eax,%edx
80108a43:	eb 96                	jmp    801089db <mappages+0x4b>
80108a45:	8d 76 00             	lea    0x0(%esi),%esi
}
80108a48:	8d 65 f4             	lea    -0xc(%ebp),%esp
      return -1;
80108a4b:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
80108a50:	5b                   	pop    %ebx
80108a51:	5e                   	pop    %esi
80108a52:	5f                   	pop    %edi
80108a53:	5d                   	pop    %ebp
80108a54:	c3                   	ret
80108a55:	8d 76 00             	lea    0x0(%esi),%esi
80108a58:	8d 65 f4             	lea    -0xc(%ebp),%esp
  return 0;
80108a5b:	31 c0                	xor    %eax,%eax
}
80108a5d:	5b                   	pop    %ebx
80108a5e:	5e                   	pop    %esi
80108a5f:	5f                   	pop    %edi
80108a60:	5d                   	pop    %ebp
80108a61:	c3                   	ret
      panic("remap");
80108a62:	83 ec 0c             	sub    $0xc,%esp
80108a65:	68 1d 9c 10 80       	push   $0x80109c1d
80108a6a:	e8 f1 96 ff ff       	call   80102160 <panic>
80108a6f:	90                   	nop

80108a70 <seginit>:
{
80108a70:	55                   	push   %ebp
80108a71:	89 e5                	mov    %esp,%ebp
80108a73:	83 ec 18             	sub    $0x18,%esp
  c = &cpus[cpuid()];
80108a76:	e8 85 ce ff ff       	call   80105900 <cpuid>
  pd[0] = size-1;
80108a7b:	ba 2f 00 00 00       	mov    $0x2f,%edx
  c->gdt[SEG_KCODE] = SEG(STA_X|STA_R, 0, 0xffffffff, 0);
80108a80:	69 c0 b0 00 00 00    	imul   $0xb0,%eax,%eax
80108a86:	c7 80 f8 48 11 80 ff 	movl   $0xffff,-0x7feeb708(%eax)
80108a8d:	ff 00 00 
  c->gdt[SEG_KDATA] = SEG(STA_W, 0, 0xffffffff, 0);
80108a90:	c7 80 00 49 11 80 ff 	movl   $0xffff,-0x7feeb700(%eax)
80108a97:	ff 00 00 
  c->gdt[SEG_UCODE] = SEG(STA_X|STA_R, 0, 0xffffffff, DPL_USER);
80108a9a:	c7 80 08 49 11 80 ff 	movl   $0xffff,-0x7feeb6f8(%eax)
80108aa1:	ff 00 00 
  c->gdt[SEG_UDATA] = SEG(STA_W, 0, 0xffffffff, DPL_USER);
80108aa4:	c7 80 10 49 11 80 ff 	movl   $0xffff,-0x7feeb6f0(%eax)
80108aab:	ff 00 00 
  c->gdt[SEG_KCODE] = SEG(STA_X|STA_R, 0, 0xffffffff, 0);
80108aae:	c7 80 fc 48 11 80 00 	movl   $0xcf9a00,-0x7feeb704(%eax)
80108ab5:	9a cf 00 
  c->gdt[SEG_KDATA] = SEG(STA_W, 0, 0xffffffff, 0);
80108ab8:	c7 80 04 49 11 80 00 	movl   $0xcf9200,-0x7feeb6fc(%eax)
80108abf:	92 cf 00 
  c->gdt[SEG_UCODE] = SEG(STA_X|STA_R, 0, 0xffffffff, DPL_USER);
80108ac2:	c7 80 0c 49 11 80 00 	movl   $0xcffa00,-0x7feeb6f4(%eax)
80108ac9:	fa cf 00 
  c->gdt[SEG_UDATA] = SEG(STA_W, 0, 0xffffffff, DPL_USER);
80108acc:	c7 80 14 49 11 80 00 	movl   $0xcff200,-0x7feeb6ec(%eax)
80108ad3:	f2 cf 00 
  lgdt(c->gdt, sizeof(c->gdt));
80108ad6:	05 f0 48 11 80       	add    $0x801148f0,%eax
80108adb:	66 89 55 f2          	mov    %dx,-0xe(%ebp)
  pd[1] = (uint)p;
80108adf:	66 89 45 f4          	mov    %ax,-0xc(%ebp)
  pd[2] = (uint)p >> 16;
80108ae3:	c1 e8 10             	shr    $0x10,%eax
80108ae6:	66 89 45 f6          	mov    %ax,-0xa(%ebp)
  asm volatile("lgdt (%0)" : : "r" (pd));
80108aea:	8d 45 f2             	lea    -0xe(%ebp),%eax
80108aed:	0f 01 10             	lgdtl  (%eax)
}
80108af0:	c9                   	leave
80108af1:	c3                   	ret
80108af2:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
80108af8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80108aff:	00 

80108b00 <switchkvm>:
  lcr3(V2P(kpgdir));   // switch to the kernel page table
80108b00:	a1 a4 75 11 80       	mov    0x801175a4,%eax
80108b05:	05 00 00 00 80       	add    $0x80000000,%eax
}

static inline void
lcr3(uint val)
{
  asm volatile("movl %0,%%cr3" : : "r" (val));
80108b0a:	0f 22 d8             	mov    %eax,%cr3
}
80108b0d:	c3                   	ret
80108b0e:	66 90                	xchg   %ax,%ax

80108b10 <switchuvm>:
{
80108b10:	55                   	push   %ebp
80108b11:	89 e5                	mov    %esp,%ebp
80108b13:	57                   	push   %edi
80108b14:	56                   	push   %esi
80108b15:	53                   	push   %ebx
80108b16:	83 ec 1c             	sub    $0x1c,%esp
80108b19:	8b 5d 08             	mov    0x8(%ebp),%ebx
  if(p == 0)
80108b1c:	85 db                	test   %ebx,%ebx
80108b1e:	0f 84 c9 00 00 00    	je     80108bed <switchuvm+0xdd>
  if(p->kstack == 0)
80108b24:	8b 43 08             	mov    0x8(%ebx),%eax
80108b27:	85 c0                	test   %eax,%eax
80108b29:	0f 84 d8 00 00 00    	je     80108c07 <switchuvm+0xf7>
  if(p->pgdir == 0)
80108b2f:	8b 43 04             	mov    0x4(%ebx),%eax
80108b32:	85 c0                	test   %eax,%eax
80108b34:	0f 84 c0 00 00 00    	je     80108bfa <switchuvm+0xea>
  pushcli();
80108b3a:	e8 21 d9 ff ff       	call   80106460 <pushcli>
  mycpu()->gdt[SEG_TSS] = SEG16(STS_T32A, &mycpu()->ts,
80108b3f:	e8 3c cd ff ff       	call   80105880 <mycpu>
80108b44:	89 c6                	mov    %eax,%esi
80108b46:	e8 35 cd ff ff       	call   80105880 <mycpu>
80108b4b:	8d 78 08             	lea    0x8(%eax),%edi
80108b4e:	e8 2d cd ff ff       	call   80105880 <mycpu>
80108b53:	89 45 e4             	mov    %eax,-0x1c(%ebp)
80108b56:	e8 25 cd ff ff       	call   80105880 <mycpu>
80108b5b:	8b 4d e4             	mov    -0x1c(%ebp),%ecx
80108b5e:	ba 67 00 00 00       	mov    $0x67,%edx
80108b63:	66 89 be 9a 00 00 00 	mov    %di,0x9a(%esi)
80108b6a:	83 c0 08             	add    $0x8,%eax
80108b6d:	66 89 96 98 00 00 00 	mov    %dx,0x98(%esi)
  mycpu()->ts.iomb = (ushort) 0xFFFF;
80108b74:	bf ff ff ff ff       	mov    $0xffffffff,%edi
  mycpu()->gdt[SEG_TSS] = SEG16(STS_T32A, &mycpu()->ts,
80108b79:	83 c1 08             	add    $0x8,%ecx
80108b7c:	c1 e8 18             	shr    $0x18,%eax
80108b7f:	c1 e9 10             	shr    $0x10,%ecx
80108b82:	88 86 9f 00 00 00    	mov    %al,0x9f(%esi)
80108b88:	88 8e 9c 00 00 00    	mov    %cl,0x9c(%esi)
80108b8e:	b9 99 40 00 00       	mov    $0x4099,%ecx
80108b93:	66 89 8e 9d 00 00 00 	mov    %cx,0x9d(%esi)
  mycpu()->ts.ss0 = SEG_KDATA << 3;
80108b9a:	be 10 00 00 00       	mov    $0x10,%esi
  mycpu()->gdt[SEG_TSS].s = 0;
80108b9f:	e8 dc cc ff ff       	call   80105880 <mycpu>
80108ba4:	80 a0 9d 00 00 00 ef 	andb   $0xef,0x9d(%eax)
  mycpu()->ts.ss0 = SEG_KDATA << 3;
80108bab:	e8 d0 cc ff ff       	call   80105880 <mycpu>
80108bb0:	66 89 70 10          	mov    %si,0x10(%eax)
  mycpu()->ts.esp0 = (uint)p->kstack + KSTACKSIZE;
80108bb4:	8b 73 08             	mov    0x8(%ebx),%esi
80108bb7:	81 c6 00 10 00 00    	add    $0x1000,%esi
80108bbd:	e8 be cc ff ff       	call   80105880 <mycpu>
80108bc2:	89 70 0c             	mov    %esi,0xc(%eax)
  mycpu()->ts.iomb = (ushort) 0xFFFF;
80108bc5:	e8 b6 cc ff ff       	call   80105880 <mycpu>
80108bca:	66 89 78 6e          	mov    %di,0x6e(%eax)
  asm volatile("ltr %0" : : "r" (sel));
80108bce:	b8 28 00 00 00       	mov    $0x28,%eax
80108bd3:	0f 00 d8             	ltr    %eax
  lcr3(V2P(p->pgdir));  // switch to process's address space
80108bd6:	8b 43 04             	mov    0x4(%ebx),%eax
80108bd9:	05 00 00 00 80       	add    $0x80000000,%eax
  asm volatile("movl %0,%%cr3" : : "r" (val));
80108bde:	0f 22 d8             	mov    %eax,%cr3
}
80108be1:	8d 65 f4             	lea    -0xc(%ebp),%esp
80108be4:	5b                   	pop    %ebx
80108be5:	5e                   	pop    %esi
80108be6:	5f                   	pop    %edi
80108be7:	5d                   	pop    %ebp
  popcli();
80108be8:	e9 c3 d8 ff ff       	jmp    801064b0 <popcli>
    panic("switchuvm: no process");
80108bed:	83 ec 0c             	sub    $0xc,%esp
80108bf0:	68 23 9c 10 80       	push   $0x80109c23
80108bf5:	e8 66 95 ff ff       	call   80102160 <panic>
    panic("switchuvm: no pgdir");
80108bfa:	83 ec 0c             	sub    $0xc,%esp
80108bfd:	68 4e 9c 10 80       	push   $0x80109c4e
80108c02:	e8 59 95 ff ff       	call   80102160 <panic>
    panic("switchuvm: no kstack");
80108c07:	83 ec 0c             	sub    $0xc,%esp
80108c0a:	68 39 9c 10 80       	push   $0x80109c39
80108c0f:	e8 4c 95 ff ff       	call   80102160 <panic>
80108c14:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
80108c18:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80108c1f:	00 

80108c20 <inituvm>:
{
80108c20:	55                   	push   %ebp
80108c21:	89 e5                	mov    %esp,%ebp
80108c23:	57                   	push   %edi
80108c24:	56                   	push   %esi
80108c25:	53                   	push   %ebx
80108c26:	83 ec 1c             	sub    $0x1c,%esp
80108c29:	8b 45 08             	mov    0x8(%ebp),%eax
80108c2c:	8b 75 10             	mov    0x10(%ebp),%esi
80108c2f:	8b 7d 0c             	mov    0xc(%ebp),%edi
80108c32:	89 45 e4             	mov    %eax,-0x1c(%ebp)
  if(sz >= PGSIZE)
80108c35:	81 fe ff 0f 00 00    	cmp    $0xfff,%esi
80108c3b:	77 49                	ja     80108c86 <inituvm+0x66>
  mem = kalloc();
80108c3d:	e8 0e b9 ff ff       	call   80104550 <kalloc>
  memset(mem, 0, PGSIZE);
80108c42:	83 ec 04             	sub    $0x4,%esp
80108c45:	68 00 10 00 00       	push   $0x1000
  mem = kalloc();
80108c4a:	89 c3                	mov    %eax,%ebx
  memset(mem, 0, PGSIZE);
80108c4c:	6a 00                	push   $0x0
80108c4e:	50                   	push   %eax
80108c4f:	e8 8c da ff ff       	call   801066e0 <memset>
  mappages(pgdir, 0, PGSIZE, V2P(mem), PTE_W|PTE_U);
80108c54:	58                   	pop    %eax
80108c55:	8d 83 00 00 00 80    	lea    -0x80000000(%ebx),%eax
80108c5b:	5a                   	pop    %edx
80108c5c:	6a 06                	push   $0x6
80108c5e:	b9 00 10 00 00       	mov    $0x1000,%ecx
80108c63:	31 d2                	xor    %edx,%edx
80108c65:	50                   	push   %eax
80108c66:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80108c69:	e8 22 fd ff ff       	call   80108990 <mappages>
  memmove(mem, init, sz);
80108c6e:	83 c4 10             	add    $0x10,%esp
80108c71:	89 75 10             	mov    %esi,0x10(%ebp)
80108c74:	89 7d 0c             	mov    %edi,0xc(%ebp)
80108c77:	89 5d 08             	mov    %ebx,0x8(%ebp)
}
80108c7a:	8d 65 f4             	lea    -0xc(%ebp),%esp
80108c7d:	5b                   	pop    %ebx
80108c7e:	5e                   	pop    %esi
80108c7f:	5f                   	pop    %edi
80108c80:	5d                   	pop    %ebp
  memmove(mem, init, sz);
80108c81:	e9 ea da ff ff       	jmp    80106770 <memmove>
    panic("inituvm: more than a page");
80108c86:	83 ec 0c             	sub    $0xc,%esp
80108c89:	68 62 9c 10 80       	push   $0x80109c62
80108c8e:	e8 cd 94 ff ff       	call   80102160 <panic>
80108c93:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
80108c98:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80108c9f:	00 

80108ca0 <loaduvm>:
{
80108ca0:	55                   	push   %ebp
80108ca1:	89 e5                	mov    %esp,%ebp
80108ca3:	57                   	push   %edi
80108ca4:	56                   	push   %esi
80108ca5:	53                   	push   %ebx
80108ca6:	83 ec 0c             	sub    $0xc,%esp
  if((uint) addr % PGSIZE != 0)
80108ca9:	8b 75 0c             	mov    0xc(%ebp),%esi
{
80108cac:	8b 7d 18             	mov    0x18(%ebp),%edi
  if((uint) addr % PGSIZE != 0)
80108caf:	81 e6 ff 0f 00 00    	and    $0xfff,%esi
80108cb5:	0f 85 a2 00 00 00    	jne    80108d5d <loaduvm+0xbd>
  for(i = 0; i < sz; i += PGSIZE){
80108cbb:	85 ff                	test   %edi,%edi
80108cbd:	74 7d                	je     80108d3c <loaduvm+0x9c>
80108cbf:	90                   	nop
  pde = &pgdir[PDX(va)];
80108cc0:	8b 45 0c             	mov    0xc(%ebp),%eax
  if(*pde & PTE_P){
80108cc3:	8b 55 08             	mov    0x8(%ebp),%edx
80108cc6:	01 f0                	add    %esi,%eax
  pde = &pgdir[PDX(va)];
80108cc8:	89 c1                	mov    %eax,%ecx
80108cca:	c1 e9 16             	shr    $0x16,%ecx
  if(*pde & PTE_P){
80108ccd:	8b 0c 8a             	mov    (%edx,%ecx,4),%ecx
80108cd0:	f6 c1 01             	test   $0x1,%cl
80108cd3:	75 13                	jne    80108ce8 <loaduvm+0x48>
      panic("loaduvm: address should exist");
80108cd5:	83 ec 0c             	sub    $0xc,%esp
80108cd8:	68 7c 9c 10 80       	push   $0x80109c7c
80108cdd:	e8 7e 94 ff ff       	call   80102160 <panic>
80108ce2:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  return &pgtab[PTX(va)];
80108ce8:	c1 e8 0a             	shr    $0xa,%eax
    pgtab = (pte_t*)P2V(PTE_ADDR(*pde));
80108ceb:	81 e1 00 f0 ff ff    	and    $0xfffff000,%ecx
  return &pgtab[PTX(va)];
80108cf1:	25 fc 0f 00 00       	and    $0xffc,%eax
80108cf6:	8d 8c 01 00 00 00 80 	lea    -0x80000000(%ecx,%eax,1),%ecx
    if((pte = walkpgdir(pgdir, addr+i, 0)) == 0)
80108cfd:	85 c9                	test   %ecx,%ecx
80108cff:	74 d4                	je     80108cd5 <loaduvm+0x35>
    if(sz - i < PGSIZE)
80108d01:	89 fb                	mov    %edi,%ebx
80108d03:	b8 00 10 00 00       	mov    $0x1000,%eax
80108d08:	29 f3                	sub    %esi,%ebx
80108d0a:	39 c3                	cmp    %eax,%ebx
80108d0c:	0f 47 d8             	cmova  %eax,%ebx
    if(readi(ip, P2V(pa), offset+i, n) != n)
80108d0f:	53                   	push   %ebx
80108d10:	8b 45 14             	mov    0x14(%ebp),%eax
80108d13:	01 f0                	add    %esi,%eax
80108d15:	50                   	push   %eax
    pa = PTE_ADDR(*pte);
80108d16:	8b 01                	mov    (%ecx),%eax
80108d18:	25 00 f0 ff ff       	and    $0xfffff000,%eax
    if(readi(ip, P2V(pa), offset+i, n) != n)
80108d1d:	05 00 00 00 80       	add    $0x80000000,%eax
80108d22:	50                   	push   %eax
80108d23:	ff 75 10             	push   0x10(%ebp)
80108d26:	e8 25 ac ff ff       	call   80103950 <readi>
80108d2b:	83 c4 10             	add    $0x10,%esp
80108d2e:	39 d8                	cmp    %ebx,%eax
80108d30:	75 1e                	jne    80108d50 <loaduvm+0xb0>
  for(i = 0; i < sz; i += PGSIZE){
80108d32:	81 c6 00 10 00 00    	add    $0x1000,%esi
80108d38:	39 fe                	cmp    %edi,%esi
80108d3a:	72 84                	jb     80108cc0 <loaduvm+0x20>
}
80108d3c:	8d 65 f4             	lea    -0xc(%ebp),%esp
  return 0;
80108d3f:	31 c0                	xor    %eax,%eax
}
80108d41:	5b                   	pop    %ebx
80108d42:	5e                   	pop    %esi
80108d43:	5f                   	pop    %edi
80108d44:	5d                   	pop    %ebp
80108d45:	c3                   	ret
80108d46:	66 90                	xchg   %ax,%ax
80108d48:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80108d4f:	00 
80108d50:	8d 65 f4             	lea    -0xc(%ebp),%esp
      return -1;
80108d53:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
80108d58:	5b                   	pop    %ebx
80108d59:	5e                   	pop    %esi
80108d5a:	5f                   	pop    %edi
80108d5b:	5d                   	pop    %ebp
80108d5c:	c3                   	ret
    panic("loaduvm: addr must be page aligned");
80108d5d:	83 ec 0c             	sub    $0xc,%esp
80108d60:	68 ac a7 10 80       	push   $0x8010a7ac
80108d65:	e8 f6 93 ff ff       	call   80102160 <panic>
80108d6a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi

80108d70 <allocuvm>:
{
80108d70:	55                   	push   %ebp
80108d71:	89 e5                	mov    %esp,%ebp
80108d73:	57                   	push   %edi
80108d74:	56                   	push   %esi
80108d75:	53                   	push   %ebx
80108d76:	83 ec 1c             	sub    $0x1c,%esp
80108d79:	8b 75 10             	mov    0x10(%ebp),%esi
  if(newsz >= KERNBASE)
80108d7c:	85 f6                	test   %esi,%esi
80108d7e:	0f 88 99 00 00 00    	js     80108e1d <allocuvm+0xad>
80108d84:	89 f2                	mov    %esi,%edx
  if(newsz < oldsz)
80108d86:	3b 75 0c             	cmp    0xc(%ebp),%esi
80108d89:	0f 82 a1 00 00 00    	jb     80108e30 <allocuvm+0xc0>
  a = PGROUNDUP(oldsz);
80108d8f:	8b 45 0c             	mov    0xc(%ebp),%eax
80108d92:	05 ff 0f 00 00       	add    $0xfff,%eax
80108d97:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80108d9c:	89 c7                	mov    %eax,%edi
  for(; a < newsz; a += PGSIZE){
80108d9e:	39 f0                	cmp    %esi,%eax
80108da0:	0f 83 8d 00 00 00    	jae    80108e33 <allocuvm+0xc3>
80108da6:	89 75 e4             	mov    %esi,-0x1c(%ebp)
80108da9:	eb 45                	jmp    80108df0 <allocuvm+0x80>
80108dab:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
    memset(mem, 0, PGSIZE);
80108db0:	83 ec 04             	sub    $0x4,%esp
80108db3:	68 00 10 00 00       	push   $0x1000
80108db8:	6a 00                	push   $0x0
80108dba:	50                   	push   %eax
80108dbb:	e8 20 d9 ff ff       	call   801066e0 <memset>
    if(mappages(pgdir, (char*)a, PGSIZE, V2P(mem), PTE_W|PTE_U) < 0){
80108dc0:	58                   	pop    %eax
80108dc1:	8d 83 00 00 00 80    	lea    -0x80000000(%ebx),%eax
80108dc7:	5a                   	pop    %edx
80108dc8:	6a 06                	push   $0x6
80108dca:	b9 00 10 00 00       	mov    $0x1000,%ecx
80108dcf:	89 fa                	mov    %edi,%edx
80108dd1:	50                   	push   %eax
80108dd2:	8b 45 08             	mov    0x8(%ebp),%eax
80108dd5:	e8 b6 fb ff ff       	call   80108990 <mappages>
80108dda:	83 c4 10             	add    $0x10,%esp
80108ddd:	83 f8 ff             	cmp    $0xffffffff,%eax
80108de0:	74 5e                	je     80108e40 <allocuvm+0xd0>
  for(; a < newsz; a += PGSIZE){
80108de2:	81 c7 00 10 00 00    	add    $0x1000,%edi
80108de8:	39 f7                	cmp    %esi,%edi
80108dea:	0f 83 88 00 00 00    	jae    80108e78 <allocuvm+0x108>
    mem = kalloc();
80108df0:	e8 5b b7 ff ff       	call   80104550 <kalloc>
80108df5:	89 c3                	mov    %eax,%ebx
    if(mem == 0){
80108df7:	85 c0                	test   %eax,%eax
80108df9:	75 b5                	jne    80108db0 <allocuvm+0x40>
      cprintf("allocuvm out of memory\n");
80108dfb:	83 ec 0c             	sub    $0xc,%esp
80108dfe:	68 9a 9c 10 80       	push   $0x80109c9a
80108e03:	e8 88 96 ff ff       	call   80102490 <cprintf>
  if(newsz >= oldsz)
80108e08:	83 c4 10             	add    $0x10,%esp
80108e0b:	3b 75 0c             	cmp    0xc(%ebp),%esi
80108e0e:	74 0d                	je     80108e1d <allocuvm+0xad>
80108e10:	8b 4d 0c             	mov    0xc(%ebp),%ecx
80108e13:	8b 45 08             	mov    0x8(%ebp),%eax
80108e16:	89 f2                	mov    %esi,%edx
80108e18:	e8 a3 fa ff ff       	call   801088c0 <deallocuvm.part.0>
    return 0;
80108e1d:	31 d2                	xor    %edx,%edx
}
80108e1f:	8d 65 f4             	lea    -0xc(%ebp),%esp
80108e22:	89 d0                	mov    %edx,%eax
80108e24:	5b                   	pop    %ebx
80108e25:	5e                   	pop    %esi
80108e26:	5f                   	pop    %edi
80108e27:	5d                   	pop    %ebp
80108e28:	c3                   	ret
80108e29:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
    return oldsz;
80108e30:	8b 55 0c             	mov    0xc(%ebp),%edx
}
80108e33:	8d 65 f4             	lea    -0xc(%ebp),%esp
80108e36:	89 d0                	mov    %edx,%eax
80108e38:	5b                   	pop    %ebx
80108e39:	5e                   	pop    %esi
80108e3a:	5f                   	pop    %edi
80108e3b:	5d                   	pop    %ebp
80108e3c:	c3                   	ret
80108e3d:	8d 76 00             	lea    0x0(%esi),%esi
      cprintf("allocuvm out of memory (2)\n");
80108e40:	83 ec 0c             	sub    $0xc,%esp
80108e43:	68 b2 9c 10 80       	push   $0x80109cb2
80108e48:	e8 43 96 ff ff       	call   80102490 <cprintf>
  if(newsz >= oldsz)
80108e4d:	83 c4 10             	add    $0x10,%esp
80108e50:	3b 75 0c             	cmp    0xc(%ebp),%esi
80108e53:	74 0d                	je     80108e62 <allocuvm+0xf2>
80108e55:	8b 4d 0c             	mov    0xc(%ebp),%ecx
80108e58:	8b 45 08             	mov    0x8(%ebp),%eax
80108e5b:	89 f2                	mov    %esi,%edx
80108e5d:	e8 5e fa ff ff       	call   801088c0 <deallocuvm.part.0>
      kfree(mem);
80108e62:	83 ec 0c             	sub    $0xc,%esp
80108e65:	53                   	push   %ebx
80108e66:	e8 15 b5 ff ff       	call   80104380 <kfree>
      return 0;
80108e6b:	83 c4 10             	add    $0x10,%esp
    return 0;
80108e6e:	31 d2                	xor    %edx,%edx
80108e70:	eb ad                	jmp    80108e1f <allocuvm+0xaf>
80108e72:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
80108e78:	8b 55 e4             	mov    -0x1c(%ebp),%edx
}
80108e7b:	8d 65 f4             	lea    -0xc(%ebp),%esp
80108e7e:	5b                   	pop    %ebx
80108e7f:	5e                   	pop    %esi
80108e80:	89 d0                	mov    %edx,%eax
80108e82:	5f                   	pop    %edi
80108e83:	5d                   	pop    %ebp
80108e84:	c3                   	ret
80108e85:	8d 76 00             	lea    0x0(%esi),%esi
80108e88:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80108e8f:	00 

80108e90 <deallocuvm>:
{
80108e90:	55                   	push   %ebp
80108e91:	89 e5                	mov    %esp,%ebp
80108e93:	8b 55 0c             	mov    0xc(%ebp),%edx
80108e96:	8b 4d 10             	mov    0x10(%ebp),%ecx
80108e99:	8b 45 08             	mov    0x8(%ebp),%eax
  if(newsz >= oldsz)
80108e9c:	39 d1                	cmp    %edx,%ecx
80108e9e:	73 10                	jae    80108eb0 <deallocuvm+0x20>
}
80108ea0:	5d                   	pop    %ebp
80108ea1:	e9 1a fa ff ff       	jmp    801088c0 <deallocuvm.part.0>
80108ea6:	66 90                	xchg   %ax,%ax
80108ea8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80108eaf:	00 
80108eb0:	89 d0                	mov    %edx,%eax
80108eb2:	5d                   	pop    %ebp
80108eb3:	c3                   	ret
80108eb4:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
80108eb8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80108ebf:	00 

80108ec0 <freevm>:

// Free a page table and all the physical memory pages
// in the user part.
void
freevm(pde_t *pgdir)
{
80108ec0:	55                   	push   %ebp
80108ec1:	89 e5                	mov    %esp,%ebp
80108ec3:	57                   	push   %edi
80108ec4:	56                   	push   %esi
80108ec5:	53                   	push   %ebx
80108ec6:	83 ec 0c             	sub    $0xc,%esp
80108ec9:	8b 75 08             	mov    0x8(%ebp),%esi
  uint i;

  if(pgdir == 0)
80108ecc:	85 f6                	test   %esi,%esi
80108ece:	74 59                	je     80108f29 <freevm+0x69>
  if(newsz >= oldsz)
80108ed0:	31 c9                	xor    %ecx,%ecx
80108ed2:	ba 00 00 00 80       	mov    $0x80000000,%edx
80108ed7:	89 f0                	mov    %esi,%eax
80108ed9:	89 f3                	mov    %esi,%ebx
80108edb:	e8 e0 f9 ff ff       	call   801088c0 <deallocuvm.part.0>
    panic("freevm: no pgdir");
  deallocuvm(pgdir, KERNBASE, 0);
  for(i = 0; i < NPDENTRIES; i++){
80108ee0:	8d be 00 10 00 00    	lea    0x1000(%esi),%edi
80108ee6:	eb 0f                	jmp    80108ef7 <freevm+0x37>
80108ee8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80108eef:	00 
80108ef0:	83 c3 04             	add    $0x4,%ebx
80108ef3:	39 fb                	cmp    %edi,%ebx
80108ef5:	74 23                	je     80108f1a <freevm+0x5a>
    if(pgdir[i] & PTE_P){
80108ef7:	8b 03                	mov    (%ebx),%eax
80108ef9:	a8 01                	test   $0x1,%al
80108efb:	74 f3                	je     80108ef0 <freevm+0x30>
      char * v = P2V(PTE_ADDR(pgdir[i]));
80108efd:	25 00 f0 ff ff       	and    $0xfffff000,%eax
      kfree(v);
80108f02:	83 ec 0c             	sub    $0xc,%esp
  for(i = 0; i < NPDENTRIES; i++){
80108f05:	83 c3 04             	add    $0x4,%ebx
      char * v = P2V(PTE_ADDR(pgdir[i]));
80108f08:	05 00 00 00 80       	add    $0x80000000,%eax
      kfree(v);
80108f0d:	50                   	push   %eax
80108f0e:	e8 6d b4 ff ff       	call   80104380 <kfree>
80108f13:	83 c4 10             	add    $0x10,%esp
  for(i = 0; i < NPDENTRIES; i++){
80108f16:	39 fb                	cmp    %edi,%ebx
80108f18:	75 dd                	jne    80108ef7 <freevm+0x37>
    }
  }
  kfree((char*)pgdir);
80108f1a:	89 75 08             	mov    %esi,0x8(%ebp)
}
80108f1d:	8d 65 f4             	lea    -0xc(%ebp),%esp
80108f20:	5b                   	pop    %ebx
80108f21:	5e                   	pop    %esi
80108f22:	5f                   	pop    %edi
80108f23:	5d                   	pop    %ebp
  kfree((char*)pgdir);
80108f24:	e9 57 b4 ff ff       	jmp    80104380 <kfree>
    panic("freevm: no pgdir");
80108f29:	83 ec 0c             	sub    $0xc,%esp
80108f2c:	68 ce 9c 10 80       	push   $0x80109cce
80108f31:	e8 2a 92 ff ff       	call   80102160 <panic>
80108f36:	66 90                	xchg   %ax,%ax
80108f38:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80108f3f:	00 

80108f40 <setupkvm>:
{
80108f40:	55                   	push   %ebp
80108f41:	89 e5                	mov    %esp,%ebp
80108f43:	56                   	push   %esi
80108f44:	53                   	push   %ebx
  if((pgdir = (pde_t*)kalloc()) == 0)
80108f45:	e8 06 b6 ff ff       	call   80104550 <kalloc>
80108f4a:	85 c0                	test   %eax,%eax
80108f4c:	74 5e                	je     80108fac <setupkvm+0x6c>
  memset(pgdir, 0, PGSIZE);
80108f4e:	83 ec 04             	sub    $0x4,%esp
80108f51:	89 c6                	mov    %eax,%esi
  for(k = kmap; k < &kmap[NELEM(kmap)]; k++)
80108f53:	bb 20 d4 10 80       	mov    $0x8010d420,%ebx
  memset(pgdir, 0, PGSIZE);
80108f58:	68 00 10 00 00       	push   $0x1000
80108f5d:	6a 00                	push   $0x0
80108f5f:	50                   	push   %eax
80108f60:	e8 7b d7 ff ff       	call   801066e0 <memset>
80108f65:	83 c4 10             	add    $0x10,%esp
    if(mappages(pgdir, k->virt, k->phys_end - k->phys_start,
80108f68:	8b 43 04             	mov    0x4(%ebx),%eax
80108f6b:	83 ec 08             	sub    $0x8,%esp
80108f6e:	8b 4b 08             	mov    0x8(%ebx),%ecx
80108f71:	8b 13                	mov    (%ebx),%edx
80108f73:	ff 73 0c             	push   0xc(%ebx)
80108f76:	50                   	push   %eax
80108f77:	29 c1                	sub    %eax,%ecx
80108f79:	89 f0                	mov    %esi,%eax
80108f7b:	e8 10 fa ff ff       	call   80108990 <mappages>
80108f80:	83 c4 10             	add    $0x10,%esp
80108f83:	83 f8 ff             	cmp    $0xffffffff,%eax
80108f86:	74 18                	je     80108fa0 <setupkvm+0x60>
  for(k = kmap; k < &kmap[NELEM(kmap)]; k++)
80108f88:	83 c3 10             	add    $0x10,%ebx
80108f8b:	81 fb 60 d4 10 80    	cmp    $0x8010d460,%ebx
80108f91:	75 d5                	jne    80108f68 <setupkvm+0x28>
}
80108f93:	8d 65 f8             	lea    -0x8(%ebp),%esp
80108f96:	89 f0                	mov    %esi,%eax
80108f98:	5b                   	pop    %ebx
80108f99:	5e                   	pop    %esi
80108f9a:	5d                   	pop    %ebp
80108f9b:	c3                   	ret
80108f9c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
      freevm(pgdir);
80108fa0:	83 ec 0c             	sub    $0xc,%esp
80108fa3:	56                   	push   %esi
80108fa4:	e8 17 ff ff ff       	call   80108ec0 <freevm>
      return 0;
80108fa9:	83 c4 10             	add    $0x10,%esp
}
80108fac:	8d 65 f8             	lea    -0x8(%ebp),%esp
    return 0;
80108faf:	31 f6                	xor    %esi,%esi
}
80108fb1:	89 f0                	mov    %esi,%eax
80108fb3:	5b                   	pop    %ebx
80108fb4:	5e                   	pop    %esi
80108fb5:	5d                   	pop    %ebp
80108fb6:	c3                   	ret
80108fb7:	90                   	nop
80108fb8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
80108fbf:	00 

80108fc0 <kvmalloc>:
{
80108fc0:	55                   	push   %ebp
80108fc1:	89 e5                	mov    %esp,%ebp
80108fc3:	83 ec 08             	sub    $0x8,%esp
  kpgdir = setupkvm();
80108fc6:	e8 75 ff ff ff       	call   80108f40 <setupkvm>
80108fcb:	a3 a4 75 11 80       	mov    %eax,0x801175a4
  lcr3(V2P(kpgdir));   // switch to the kernel page table
80108fd0:	05 00 00 00 80       	add    $0x80000000,%eax
80108fd5:	0f 22 d8             	mov    %eax,%cr3
}
80108fd8:	c9                   	leave
80108fd9:	c3                   	ret
80108fda:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi

80108fe0 <clearpteu>:

// Clear PTE_U on a page. Used to create an inaccessible
// page beneath the user stack.
void
clearpteu(pde_t *pgdir, char *uva)
{
80108fe0:	55                   	push   %ebp
80108fe1:	89 e5                	mov    %esp,%ebp
80108fe3:	83 ec 08             	sub    $0x8,%esp
80108fe6:	8b 45 0c             	mov    0xc(%ebp),%eax
  if(*pde & PTE_P){
80108fe9:	8b 55 08             	mov    0x8(%ebp),%edx
  pde = &pgdir[PDX(va)];
80108fec:	89 c1                	mov    %eax,%ecx
80108fee:	c1 e9 16             	shr    $0x16,%ecx
  if(*pde & PTE_P){
80108ff1:	8b 14 8a             	mov    (%edx,%ecx,4),%edx
80108ff4:	f6 c2 01             	test   $0x1,%dl
80108ff7:	75 17                	jne    80109010 <clearpteu+0x30>
  pte_t *pte;

  pte = walkpgdir(pgdir, uva, 0);
  if(pte == 0)
    panic("clearpteu");
80108ff9:	83 ec 0c             	sub    $0xc,%esp
80108ffc:	68 df 9c 10 80       	push   $0x80109cdf
80109001:	e8 5a 91 ff ff       	call   80102160 <panic>
80109006:	66 90                	xchg   %ax,%ax
80109008:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010900f:	00 
  return &pgtab[PTX(va)];
80109010:	c1 e8 0a             	shr    $0xa,%eax
    pgtab = (pte_t*)P2V(PTE_ADDR(*pde));
80109013:	81 e2 00 f0 ff ff    	and    $0xfffff000,%edx
  return &pgtab[PTX(va)];
80109019:	25 fc 0f 00 00       	and    $0xffc,%eax
8010901e:	8d 84 02 00 00 00 80 	lea    -0x80000000(%edx,%eax,1),%eax
  if(pte == 0)
80109025:	85 c0                	test   %eax,%eax
80109027:	74 d0                	je     80108ff9 <clearpteu+0x19>
  *pte &= ~PTE_U;
80109029:	83 20 fb             	andl   $0xfffffffb,(%eax)
}
8010902c:	c9                   	leave
8010902d:	c3                   	ret
8010902e:	66 90                	xchg   %ax,%ax

80109030 <copyuvm>:

// Given a parent process's page table, create a copy
// of it for a child.
pde_t*
copyuvm(pde_t *pgdir, uint sz)
{
80109030:	55                   	push   %ebp
80109031:	89 e5                	mov    %esp,%ebp
80109033:	57                   	push   %edi
80109034:	56                   	push   %esi
80109035:	53                   	push   %ebx
80109036:	83 ec 1c             	sub    $0x1c,%esp
  pde_t *d;
  pte_t *pte;
  uint pa, i, flags;
  char *mem;

  if((d = setupkvm()) == 0)
80109039:	e8 02 ff ff ff       	call   80108f40 <setupkvm>
8010903e:	85 c0                	test   %eax,%eax
80109040:	0f 84 e1 00 00 00    	je     80109127 <copyuvm+0xf7>
    return 0;
  for(i = 0; i < sz; i += PGSIZE){
80109046:	8b 4d 0c             	mov    0xc(%ebp),%ecx
80109049:	89 c2                	mov    %eax,%edx
8010904b:	85 c9                	test   %ecx,%ecx
8010904d:	0f 84 b5 00 00 00    	je     80109108 <copyuvm+0xd8>
80109053:	89 45 e4             	mov    %eax,-0x1c(%ebp)
80109056:	31 ff                	xor    %edi,%edi
80109058:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010905f:	00 
  if(*pde & PTE_P){
80109060:	8b 4d 08             	mov    0x8(%ebp),%ecx
  pde = &pgdir[PDX(va)];
80109063:	89 f8                	mov    %edi,%eax
80109065:	c1 e8 16             	shr    $0x16,%eax
  if(*pde & PTE_P){
80109068:	8b 04 81             	mov    (%ecx,%eax,4),%eax
8010906b:	a8 01                	test   $0x1,%al
8010906d:	75 11                	jne    80109080 <copyuvm+0x50>
    if((pte = walkpgdir(pgdir, (void *) i, 0)) == 0)
      panic("copyuvm: pte should exist");
8010906f:	83 ec 0c             	sub    $0xc,%esp
80109072:	68 e9 9c 10 80       	push   $0x80109ce9
80109077:	e8 e4 90 ff ff       	call   80102160 <panic>
8010907c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  return &pgtab[PTX(va)];
80109080:	89 fa                	mov    %edi,%edx
    pgtab = (pte_t*)P2V(PTE_ADDR(*pde));
80109082:	25 00 f0 ff ff       	and    $0xfffff000,%eax
  return &pgtab[PTX(va)];
80109087:	c1 ea 0a             	shr    $0xa,%edx
8010908a:	81 e2 fc 0f 00 00    	and    $0xffc,%edx
80109090:	8d 84 10 00 00 00 80 	lea    -0x80000000(%eax,%edx,1),%eax
    if((pte = walkpgdir(pgdir, (void *) i, 0)) == 0)
80109097:	85 c0                	test   %eax,%eax
80109099:	74 d4                	je     8010906f <copyuvm+0x3f>
    if(!(*pte & PTE_P))
8010909b:	8b 30                	mov    (%eax),%esi
8010909d:	f7 c6 01 00 00 00    	test   $0x1,%esi
801090a3:	0f 84 98 00 00 00    	je     80109141 <copyuvm+0x111>
      panic("copyuvm: page not present");
    pa = PTE_ADDR(*pte);
    flags = PTE_FLAGS(*pte);
    if((mem = kalloc()) == 0)
801090a9:	e8 a2 b4 ff ff       	call   80104550 <kalloc>
801090ae:	89 c3                	mov    %eax,%ebx
801090b0:	85 c0                	test   %eax,%eax
801090b2:	74 64                	je     80109118 <copyuvm+0xe8>
    pa = PTE_ADDR(*pte);
801090b4:	89 f0                	mov    %esi,%eax
      goto bad;
    memmove(mem, (char*)P2V(pa), PGSIZE);
801090b6:	83 ec 04             	sub    $0x4,%esp
    flags = PTE_FLAGS(*pte);
801090b9:	81 e6 ff 0f 00 00    	and    $0xfff,%esi
    pa = PTE_ADDR(*pte);
801090bf:	25 00 f0 ff ff       	and    $0xfffff000,%eax
    memmove(mem, (char*)P2V(pa), PGSIZE);
801090c4:	68 00 10 00 00       	push   $0x1000
801090c9:	05 00 00 00 80       	add    $0x80000000,%eax
801090ce:	50                   	push   %eax
801090cf:	53                   	push   %ebx
801090d0:	e8 9b d6 ff ff       	call   80106770 <memmove>
    if(mappages(d, (void*)i, PGSIZE, V2P(mem), flags) < 0) {
801090d5:	58                   	pop    %eax
801090d6:	8d 83 00 00 00 80    	lea    -0x80000000(%ebx),%eax
801090dc:	5a                   	pop    %edx
801090dd:	56                   	push   %esi
801090de:	b9 00 10 00 00       	mov    $0x1000,%ecx
801090e3:	89 fa                	mov    %edi,%edx
801090e5:	50                   	push   %eax
801090e6:	8b 45 e4             	mov    -0x1c(%ebp),%eax
801090e9:	e8 a2 f8 ff ff       	call   80108990 <mappages>
801090ee:	83 c4 10             	add    $0x10,%esp
801090f1:	83 f8 ff             	cmp    $0xffffffff,%eax
801090f4:	74 3a                	je     80109130 <copyuvm+0x100>
  for(i = 0; i < sz; i += PGSIZE){
801090f6:	81 c7 00 10 00 00    	add    $0x1000,%edi
801090fc:	3b 7d 0c             	cmp    0xc(%ebp),%edi
801090ff:	0f 82 5b ff ff ff    	jb     80109060 <copyuvm+0x30>
80109105:	8b 55 e4             	mov    -0x1c(%ebp),%edx
  return d;

bad:
  freevm(d);
  return 0;
}
80109108:	8d 65 f4             	lea    -0xc(%ebp),%esp
8010910b:	89 d0                	mov    %edx,%eax
8010910d:	5b                   	pop    %ebx
8010910e:	5e                   	pop    %esi
8010910f:	5f                   	pop    %edi
80109110:	5d                   	pop    %ebp
80109111:	c3                   	ret
80109112:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
80109118:	8b 55 e4             	mov    -0x1c(%ebp),%edx
  freevm(d);
8010911b:	83 ec 0c             	sub    $0xc,%esp
8010911e:	52                   	push   %edx
8010911f:	e8 9c fd ff ff       	call   80108ec0 <freevm>
  return 0;
80109124:	83 c4 10             	add    $0x10,%esp
    return 0;
80109127:	31 d2                	xor    %edx,%edx
80109129:	eb dd                	jmp    80109108 <copyuvm+0xd8>
8010912b:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
      kfree(mem);
80109130:	83 ec 0c             	sub    $0xc,%esp
80109133:	53                   	push   %ebx
80109134:	e8 47 b2 ff ff       	call   80104380 <kfree>
      goto bad;
80109139:	8b 55 e4             	mov    -0x1c(%ebp),%edx
8010913c:	83 c4 10             	add    $0x10,%esp
8010913f:	eb da                	jmp    8010911b <copyuvm+0xeb>
      panic("copyuvm: page not present");
80109141:	83 ec 0c             	sub    $0xc,%esp
80109144:	68 03 9d 10 80       	push   $0x80109d03
80109149:	e8 12 90 ff ff       	call   80102160 <panic>
8010914e:	66 90                	xchg   %ax,%ax

80109150 <uva2ka>:

//PAGEBREAK!
// Map user virtual address to kernel address.
char*
uva2ka(pde_t *pgdir, char *uva)
{
80109150:	55                   	push   %ebp
80109151:	89 e5                	mov    %esp,%ebp
80109153:	8b 45 0c             	mov    0xc(%ebp),%eax
  if(*pde & PTE_P){
80109156:	8b 55 08             	mov    0x8(%ebp),%edx
  pde = &pgdir[PDX(va)];
80109159:	89 c1                	mov    %eax,%ecx
8010915b:	c1 e9 16             	shr    $0x16,%ecx
  if(*pde & PTE_P){
8010915e:	8b 14 8a             	mov    (%edx,%ecx,4),%edx
80109161:	f6 c2 01             	test   $0x1,%dl
80109164:	0f 84 f0 00 00 00    	je     8010925a <uva2ka.cold>
  return &pgtab[PTX(va)];
8010916a:	c1 e8 0c             	shr    $0xc,%eax
    pgtab = (pte_t*)P2V(PTE_ADDR(*pde));
8010916d:	81 e2 00 f0 ff ff    	and    $0xfffff000,%edx
  if((*pte & PTE_P) == 0)
    return 0;
  if((*pte & PTE_U) == 0)
    return 0;
  return (char*)P2V(PTE_ADDR(*pte));
}
80109173:	5d                   	pop    %ebp
  return &pgtab[PTX(va)];
80109174:	25 ff 03 00 00       	and    $0x3ff,%eax
  if((*pte & PTE_P) == 0)
80109179:	8b 94 82 00 00 00 80 	mov    -0x80000000(%edx,%eax,4),%edx
  return (char*)P2V(PTE_ADDR(*pte));
80109180:	89 d0                	mov    %edx,%eax
80109182:	f7 d2                	not    %edx
80109184:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80109189:	05 00 00 00 80       	add    $0x80000000,%eax
8010918e:	83 e2 05             	and    $0x5,%edx
80109191:	ba 00 00 00 00       	mov    $0x0,%edx
80109196:	0f 45 c2             	cmovne %edx,%eax
}
80109199:	c3                   	ret
8010919a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi

801091a0 <copyout>:
// Copy len bytes from p to user address va in page table pgdir.
// Most useful when pgdir is not the current page table.
// uva2ka ensures this only works for PTE_U pages.
int
copyout(pde_t *pgdir, uint va, void *p, uint len)
{
801091a0:	55                   	push   %ebp
801091a1:	89 e5                	mov    %esp,%ebp
801091a3:	57                   	push   %edi
801091a4:	56                   	push   %esi
801091a5:	53                   	push   %ebx
801091a6:	83 ec 0c             	sub    $0xc,%esp
801091a9:	8b 75 14             	mov    0x14(%ebp),%esi
801091ac:	8b 4d 0c             	mov    0xc(%ebp),%ecx
801091af:	8b 55 10             	mov    0x10(%ebp),%edx
  char *buf, *pa0;
  uint n, va0;

  buf = (char*)p;
  while(len > 0){
801091b2:	85 f6                	test   %esi,%esi
801091b4:	75 49                	jne    801091ff <copyout+0x5f>
801091b6:	e9 95 00 00 00       	jmp    80109250 <copyout+0xb0>
801091bb:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  return (char*)P2V(PTE_ADDR(*pte));
801091c0:	25 00 f0 ff ff       	and    $0xfffff000,%eax
    va0 = (uint)PGROUNDDOWN(va);
    pa0 = uva2ka(pgdir, (char*)va0);
    if(pa0 == 0)
801091c5:	05 00 00 00 80       	add    $0x80000000,%eax
801091ca:	74 6e                	je     8010923a <copyout+0x9a>
      return -1;
    n = PGSIZE - (va - va0);
801091cc:	89 fb                	mov    %edi,%ebx
801091ce:	29 cb                	sub    %ecx,%ebx
801091d0:	81 c3 00 10 00 00    	add    $0x1000,%ebx
    if(n > len)
801091d6:	39 f3                	cmp    %esi,%ebx
801091d8:	0f 47 de             	cmova  %esi,%ebx
      n = len;
    memmove(pa0 + (va - va0), buf, n);
801091db:	29 f9                	sub    %edi,%ecx
801091dd:	83 ec 04             	sub    $0x4,%esp
801091e0:	01 c8                	add    %ecx,%eax
801091e2:	53                   	push   %ebx
801091e3:	52                   	push   %edx
801091e4:	89 55 10             	mov    %edx,0x10(%ebp)
801091e7:	50                   	push   %eax
801091e8:	e8 83 d5 ff ff       	call   80106770 <memmove>
    len -= n;
    buf += n;
801091ed:	8b 55 10             	mov    0x10(%ebp),%edx
    va = va0 + PGSIZE;
801091f0:	8d 8f 00 10 00 00    	lea    0x1000(%edi),%ecx
  while(len > 0){
801091f6:	83 c4 10             	add    $0x10,%esp
    buf += n;
801091f9:	01 da                	add    %ebx,%edx
  while(len > 0){
801091fb:	29 de                	sub    %ebx,%esi
801091fd:	74 51                	je     80109250 <copyout+0xb0>
  if(*pde & PTE_P){
801091ff:	8b 5d 08             	mov    0x8(%ebp),%ebx
  pde = &pgdir[PDX(va)];
80109202:	89 c8                	mov    %ecx,%eax
    va0 = (uint)PGROUNDDOWN(va);
80109204:	89 cf                	mov    %ecx,%edi
  pde = &pgdir[PDX(va)];
80109206:	c1 e8 16             	shr    $0x16,%eax
    va0 = (uint)PGROUNDDOWN(va);
80109209:	81 e7 00 f0 ff ff    	and    $0xfffff000,%edi
  if(*pde & PTE_P){
8010920f:	8b 04 83             	mov    (%ebx,%eax,4),%eax
80109212:	a8 01                	test   $0x1,%al
80109214:	0f 84 47 00 00 00    	je     80109261 <copyout.cold>
  return &pgtab[PTX(va)];
8010921a:	89 fb                	mov    %edi,%ebx
    pgtab = (pte_t*)P2V(PTE_ADDR(*pde));
8010921c:	25 00 f0 ff ff       	and    $0xfffff000,%eax
  return &pgtab[PTX(va)];
80109221:	c1 eb 0c             	shr    $0xc,%ebx
80109224:	81 e3 ff 03 00 00    	and    $0x3ff,%ebx
  if((*pte & PTE_P) == 0)
8010922a:	8b 84 98 00 00 00 80 	mov    -0x80000000(%eax,%ebx,4),%eax
  if((*pte & PTE_U) == 0)
80109231:	89 c3                	mov    %eax,%ebx
80109233:	f7 d3                	not    %ebx
80109235:	83 e3 05             	and    $0x5,%ebx
80109238:	74 86                	je     801091c0 <copyout+0x20>
  }
  return 0;
}
8010923a:	8d 65 f4             	lea    -0xc(%ebp),%esp
      return -1;
8010923d:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
80109242:	5b                   	pop    %ebx
80109243:	5e                   	pop    %esi
80109244:	5f                   	pop    %edi
80109245:	5d                   	pop    %ebp
80109246:	c3                   	ret
80109247:	90                   	nop
80109248:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
8010924f:	00 
80109250:	8d 65 f4             	lea    -0xc(%ebp),%esp
  return 0;
80109253:	31 c0                	xor    %eax,%eax
}
80109255:	5b                   	pop    %ebx
80109256:	5e                   	pop    %esi
80109257:	5f                   	pop    %edi
80109258:	5d                   	pop    %ebp
80109259:	c3                   	ret

8010925a <uva2ka.cold>:
  if((*pte & PTE_P) == 0)
8010925a:	a1 00 00 00 00       	mov    0x0,%eax
8010925f:	0f 0b                	ud2

80109261 <copyout.cold>:
80109261:	a1 00 00 00 00       	mov    0x0,%eax
80109266:	0f 0b                	ud2
