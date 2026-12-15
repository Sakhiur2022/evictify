
_bcbench:     file format elf32-i386


Disassembly of section .text:

00000000 <main>:
  exit();
}

int
main(int argc, char *argv[])
{
   0:	8d 4c 24 04          	lea    0x4(%esp),%ecx
   4:	83 e4 f0             	and    $0xfffffff0,%esp
   7:	ff 71 fc             	push   -0x4(%ecx)
   a:	55                   	push   %ebp
   b:	89 e5                	mov    %esp,%ebp
   d:	57                   	push   %edi
   e:	56                   	push   %esi
   f:	53                   	push   %ebx
  10:	51                   	push   %ecx
  11:	83 ec 28             	sub    $0x28,%esp
  14:	8b 01                	mov    (%ecx),%eax
  16:	8b 71 04             	mov    0x4(%ecx),%esi
  19:	89 45 e4             	mov    %eax,-0x1c(%ebp)
  int w = 2, scan = 120, hot = 4, interval = 40, passes = 3, rounds = 5, trace = 0;
  int i, j;

  if(argc > 1 && argv[1][0] >= '0' && argv[1][0] <= '9'){
  1c:	83 f8 01             	cmp    $0x1,%eax
  1f:	0f 8e c9 01 00 00    	jle    1ee <main+0x1ee>
  25:	8b 56 04             	mov    0x4(%esi),%edx
  28:	0f b6 02             	movzbl (%edx),%eax
  2b:	83 e8 30             	sub    $0x30,%eax
  2e:	3c 09                	cmp    $0x9,%al
  30:	0f 86 16 02 00 00    	jbe    24c <main+0x24c>
  36:	31 c0                	xor    %eax,%eax
  38:	c7 45 cc 05 00 00 00 	movl   $0x5,-0x34(%ebp)
  3f:	83 c6 04             	add    $0x4,%esi
  42:	bf 01 00 00 00       	mov    $0x1,%edi
  47:	89 45 c8             	mov    %eax,-0x38(%ebp)
  4a:	c7 45 d0 03 00 00 00 	movl   $0x3,-0x30(%ebp)
  51:	c7 45 d4 28 00 00 00 	movl   $0x28,-0x2c(%ebp)
  58:	c7 45 dc 04 00 00 00 	movl   $0x4,-0x24(%ebp)
  5f:	c7 45 e0 78 00 00 00 	movl   $0x78,-0x20(%ebp)
  66:	c7 45 d8 02 00 00 00 	movl   $0x2,-0x28(%ebp)
  6d:	8d 76 00             	lea    0x0(%esi),%esi
    if(argc > 2) rounds = atoi(argv[2]);
    if(argc > 3) usage();
  } else {
    for(i = 1; i < argc; i++){
      char *eq = 0;
      for(j = 0; argv[i][j]; j++)
  70:	8b 0e                	mov    (%esi),%ecx
  72:	0f b6 01             	movzbl (%ecx),%eax
  75:	89 cb                	mov    %ecx,%ebx
  77:	84 c0                	test   %al,%al
  79:	75 10                	jne    8b <main+0x8b>
  7b:	eb 7b                	jmp    f8 <main+0xf8>
  7d:	8d 76 00             	lea    0x0(%esi),%esi
  80:	0f b6 43 01          	movzbl 0x1(%ebx),%eax
  84:	83 c3 01             	add    $0x1,%ebx
  87:	84 c0                	test   %al,%al
  89:	74 6d                	je     f8 <main+0xf8>
        if(argv[i][j] == '='){ eq = &argv[i][j]; break; }
  8b:	3c 3d                	cmp    $0x3d,%al
  8d:	75 f1                	jne    80 <main+0x80>
        if(j == 9) usage();
        w = j;
        continue;
      }
      *eq = 0;
      if(strcmp(argv[i], "scan") == 0) scan = atoi(eq + 1);
  8f:	83 ec 08             	sub    $0x8,%esp
      *eq = 0;
  92:	c6 03 00             	movb   $0x0,(%ebx)
      if(strcmp(argv[i], "scan") == 0) scan = atoi(eq + 1);
  95:	68 a8 0b 00 00       	push   $0xba8
  9a:	ff 36                	push   (%esi)
  9c:	e8 af 02 00 00       	call   350 <strcmp>
  a1:	83 c4 10             	add    $0x10,%esp
  a4:	85 c0                	test   %eax,%eax
  a6:	0f 85 7c 00 00 00    	jne    128 <main+0x128>
  ac:	83 ec 0c             	sub    $0xc,%esp
  af:	8d 53 01             	lea    0x1(%ebx),%edx
  b2:	52                   	push   %edx
  b3:	e8 58 04 00 00       	call   510 <atoi>
  b8:	83 c4 10             	add    $0x10,%esp
  bb:	89 45 e0             	mov    %eax,-0x20(%ebp)
    for(i = 1; i < argc; i++){
  be:	83 c7 01             	add    $0x1,%edi
  c1:	83 c6 04             	add    $0x4,%esi
  c4:	39 7d e4             	cmp    %edi,-0x1c(%ebp)
  c7:	75 a7                	jne    70 <main+0x70>
  c9:	8b 4d d8             	mov    -0x28(%ebp),%ecx
      else if(strcmp(argv[i], "trace") == 0) trace = atoi(eq + 1);
      else usage();
    }
  }

  if(bcachebench(w, scan, hot, interval, passes, rounds, trace) < 0){
  cc:	52                   	push   %edx
  cd:	ff 75 c8             	push   -0x38(%ebp)
  d0:	ff 75 cc             	push   -0x34(%ebp)
  d3:	ff 75 d0             	push   -0x30(%ebp)
  d6:	ff 75 d4             	push   -0x2c(%ebp)
  d9:	ff 75 dc             	push   -0x24(%ebp)
  dc:	ff 75 e0             	push   -0x20(%ebp)
  df:	51                   	push   %ecx
  e0:	e8 4e 05 00 00       	call   633 <bcachebench>
  e5:	83 c4 20             	add    $0x20,%esp
  e8:	85 c0                	test   %eax,%eax
  ea:	0f 88 9e 01 00 00    	js     28e <main+0x28e>
    printf(2, "bcbench: invalid parameters (or too many requests)\n");
    exit();
  }
  exit();
  f0:	e8 9e 04 00 00       	call   593 <exit>
  f5:	8d 76 00             	lea    0x0(%esi),%esi
      for(j = 0; argv[i][j]; j++)
  f8:	31 db                	xor    %ebx,%ebx
          if(strcmp(argv[i], names[j]) == 0) break;
  fa:	83 ec 08             	sub    $0x8,%esp
  fd:	ff 34 9d e0 0b 00 00 	push   0xbe0(,%ebx,4)
 104:	51                   	push   %ecx
 105:	e8 46 02 00 00       	call   350 <strcmp>
 10a:	83 c4 10             	add    $0x10,%esp
 10d:	85 c0                	test   %eax,%eax
 10f:	74 77                	je     188 <main+0x188>
        for(j = 0; j < 9; j++)
 111:	83 c3 01             	add    $0x1,%ebx
 114:	83 fb 09             	cmp    $0x9,%ebx
 117:	0f 84 a0 00 00 00    	je     1bd <main+0x1bd>
          if(strcmp(argv[i], names[j]) == 0) break;
 11d:	8b 0e                	mov    (%esi),%ecx
 11f:	eb d9                	jmp    fa <main+0xfa>
 121:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
      else if(strcmp(argv[i], "hot") == 0) hot = atoi(eq + 1);
 128:	83 ec 08             	sub    $0x8,%esp
 12b:	68 7c 0b 00 00       	push   $0xb7c
 130:	ff 36                	push   (%esi)
 132:	e8 19 02 00 00       	call   350 <strcmp>
 137:	83 c4 10             	add    $0x10,%esp
 13a:	85 c0                	test   %eax,%eax
 13c:	75 1a                	jne    158 <main+0x158>
 13e:	83 ec 0c             	sub    $0xc,%esp
 141:	8d 53 01             	lea    0x1(%ebx),%edx
 144:	52                   	push   %edx
 145:	e8 c6 03 00 00       	call   510 <atoi>
 14a:	83 c4 10             	add    $0x10,%esp
 14d:	89 45 dc             	mov    %eax,-0x24(%ebp)
 150:	e9 69 ff ff ff       	jmp    be <main+0xbe>
 155:	8d 76 00             	lea    0x0(%esi),%esi
      else if(strcmp(argv[i], "interval") == 0) interval = atoi(eq + 1);
 158:	83 ec 08             	sub    $0x8,%esp
 15b:	68 80 0b 00 00       	push   $0xb80
 160:	ff 36                	push   (%esi)
 162:	e8 e9 01 00 00       	call   350 <strcmp>
 167:	83 c4 10             	add    $0x10,%esp
 16a:	85 c0                	test   %eax,%eax
 16c:	75 22                	jne    190 <main+0x190>
 16e:	83 ec 0c             	sub    $0xc,%esp
 171:	8d 53 01             	lea    0x1(%ebx),%edx
 174:	52                   	push   %edx
 175:	e8 96 03 00 00       	call   510 <atoi>
 17a:	83 c4 10             	add    $0x10,%esp
 17d:	89 45 d4             	mov    %eax,-0x2c(%ebp)
 180:	e9 39 ff ff ff       	jmp    be <main+0xbe>
 185:	8d 76 00             	lea    0x0(%esi),%esi
 188:	89 5d d8             	mov    %ebx,-0x28(%ebp)
 18b:	e9 2e ff ff ff       	jmp    be <main+0xbe>
      else if(strcmp(argv[i], "passes") == 0) passes = atoi(eq + 1);
 190:	83 ec 08             	sub    $0x8,%esp
 193:	68 89 0b 00 00       	push   $0xb89
 198:	ff 36                	push   (%esi)
 19a:	e8 b1 01 00 00       	call   350 <strcmp>
 19f:	83 c4 10             	add    $0x10,%esp
 1a2:	85 c0                	test   %eax,%eax
 1a4:	75 1c                	jne    1c2 <main+0x1c2>
 1a6:	83 ec 0c             	sub    $0xc,%esp
 1a9:	8d 53 01             	lea    0x1(%ebx),%edx
 1ac:	52                   	push   %edx
 1ad:	e8 5e 03 00 00       	call   510 <atoi>
 1b2:	83 c4 10             	add    $0x10,%esp
 1b5:	89 45 d0             	mov    %eax,-0x30(%ebp)
 1b8:	e9 01 ff ff ff       	jmp    be <main+0xbe>
    if(argc > 3) usage();
 1bd:	e8 1e 01 00 00       	call   2e0 <usage>
      else if(strcmp(argv[i], "rounds") == 0) rounds = atoi(eq + 1);
 1c2:	50                   	push   %eax
 1c3:	50                   	push   %eax
 1c4:	68 90 0b 00 00       	push   $0xb90
 1c9:	ff 36                	push   (%esi)
 1cb:	e8 80 01 00 00       	call   350 <strcmp>
 1d0:	83 c4 10             	add    $0x10,%esp
 1d3:	85 c0                	test   %eax,%eax
 1d5:	75 49                	jne    220 <main+0x220>
 1d7:	83 ec 0c             	sub    $0xc,%esp
 1da:	8d 53 01             	lea    0x1(%ebx),%edx
 1dd:	52                   	push   %edx
 1de:	e8 2d 03 00 00       	call   510 <atoi>
 1e3:	83 c4 10             	add    $0x10,%esp
 1e6:	89 45 cc             	mov    %eax,-0x34(%ebp)
 1e9:	e9 d0 fe ff ff       	jmp    be <main+0xbe>
 1ee:	31 f6                	xor    %esi,%esi
 1f0:	c7 45 cc 05 00 00 00 	movl   $0x5,-0x34(%ebp)
 1f7:	b9 02 00 00 00       	mov    $0x2,%ecx
 1fc:	89 75 c8             	mov    %esi,-0x38(%ebp)
 1ff:	c7 45 d0 03 00 00 00 	movl   $0x3,-0x30(%ebp)
 206:	c7 45 d4 28 00 00 00 	movl   $0x28,-0x2c(%ebp)
 20d:	c7 45 dc 04 00 00 00 	movl   $0x4,-0x24(%ebp)
 214:	c7 45 e0 78 00 00 00 	movl   $0x78,-0x20(%ebp)
 21b:	e9 ac fe ff ff       	jmp    cc <main+0xcc>
      else if(strcmp(argv[i], "trace") == 0) trace = atoi(eq + 1);
 220:	50                   	push   %eax
 221:	50                   	push   %eax
 222:	68 97 0b 00 00       	push   $0xb97
 227:	ff 36                	push   (%esi)
 229:	e8 22 01 00 00       	call   350 <strcmp>
 22e:	83 c4 10             	add    $0x10,%esp
 231:	85 c0                	test   %eax,%eax
 233:	75 88                	jne    1bd <main+0x1bd>
 235:	83 ec 0c             	sub    $0xc,%esp
 238:	8d 53 01             	lea    0x1(%ebx),%edx
 23b:	52                   	push   %edx
 23c:	e8 cf 02 00 00       	call   510 <atoi>
 241:	83 c4 10             	add    $0x10,%esp
 244:	89 45 c8             	mov    %eax,-0x38(%ebp)
 247:	e9 72 fe ff ff       	jmp    be <main+0xbe>
    scan = atoi(argv[1]);                     // legacy positional form
 24c:	83 ec 0c             	sub    $0xc,%esp
 24f:	52                   	push   %edx
 250:	e8 bb 02 00 00       	call   510 <atoi>
    if(argc > 2) rounds = atoi(argv[2]);
 255:	8b 7d e4             	mov    -0x1c(%ebp),%edi
 258:	83 c4 10             	add    $0x10,%esp
    scan = atoi(argv[1]);                     // legacy positional form
 25b:	89 45 e0             	mov    %eax,-0x20(%ebp)
    if(argc > 2) rounds = atoi(argv[2]);
 25e:	83 ff 02             	cmp    $0x2,%edi
 261:	75 3e                	jne    2a1 <main+0x2a1>
  int w = 2, scan = 120, hot = 4, interval = 40, passes = 3, rounds = 5, trace = 0;
 263:	31 db                	xor    %ebx,%ebx
 265:	c7 45 cc 05 00 00 00 	movl   $0x5,-0x34(%ebp)
 26c:	b9 02 00 00 00       	mov    $0x2,%ecx
 271:	89 5d c8             	mov    %ebx,-0x38(%ebp)
 274:	c7 45 d0 03 00 00 00 	movl   $0x3,-0x30(%ebp)
 27b:	c7 45 d4 28 00 00 00 	movl   $0x28,-0x2c(%ebp)
 282:	c7 45 dc 04 00 00 00 	movl   $0x4,-0x24(%ebp)
 289:	e9 3e fe ff ff       	jmp    cc <main+0xcc>
    printf(2, "bcbench: invalid parameters (or too many requests)\n");
 28e:	50                   	push   %eax
 28f:	50                   	push   %eax
 290:	68 48 0b 00 00       	push   $0xb48
 295:	6a 02                	push   $0x2
 297:	e8 64 04 00 00       	call   700 <printf>
    exit();
 29c:	e8 f2 02 00 00       	call   593 <exit>
    if(argc > 2) rounds = atoi(argv[2]);
 2a1:	83 ec 0c             	sub    $0xc,%esp
 2a4:	ff 76 08             	push   0x8(%esi)
 2a7:	e8 64 02 00 00       	call   510 <atoi>
    if(argc > 3) usage();
 2ac:	83 c4 10             	add    $0x10,%esp
    if(argc > 2) rounds = atoi(argv[2]);
 2af:	89 45 cc             	mov    %eax,-0x34(%ebp)
    if(argc > 3) usage();
 2b2:	83 ff 03             	cmp    $0x3,%edi
 2b5:	0f 85 02 ff ff ff    	jne    1bd <main+0x1bd>
  int w = 2, scan = 120, hot = 4, interval = 40, passes = 3, rounds = 5, trace = 0;
 2bb:	31 c9                	xor    %ecx,%ecx
 2bd:	c7 45 d0 03 00 00 00 	movl   $0x3,-0x30(%ebp)
 2c4:	89 4d c8             	mov    %ecx,-0x38(%ebp)
 2c7:	b9 02 00 00 00       	mov    $0x2,%ecx
 2cc:	c7 45 d4 28 00 00 00 	movl   $0x28,-0x2c(%ebp)
 2d3:	c7 45 dc 04 00 00 00 	movl   $0x4,-0x24(%ebp)
 2da:	e9 ed fd ff ff       	jmp    cc <main+0xcc>
 2df:	90                   	nop

000002e0 <usage>:
{
 2e0:	55                   	push   %ebp
 2e1:	89 e5                	mov    %esp,%ebp
 2e3:	83 ec 10             	sub    $0x10,%esp
  printf(2, "Usage: bcbench [toy|seq|hotscan|wset|pollute|mixed|safety|zipf|loop]\n");
 2e6:	68 80 0a 00 00       	push   $0xa80
 2eb:	6a 02                	push   $0x2
 2ed:	e8 0e 04 00 00       	call   700 <printf>
  printf(2, "         [scan=N] [hot=N] [interval=N] [passes=N] [rounds=N] [trace=N]\n");
 2f2:	58                   	pop    %eax
 2f3:	5a                   	pop    %edx
 2f4:	68 c8 0a 00 00       	push   $0xac8
 2f9:	6a 02                	push   $0x2
 2fb:	e8 00 04 00 00       	call   700 <printf>
  printf(2, "       bcbench <scan> <rounds>      (legacy: hotscan)\n");
 300:	59                   	pop    %ecx
 301:	58                   	pop    %eax
 302:	68 10 0b 00 00       	push   $0xb10
 307:	6a 02                	push   $0x2
 309:	e8 f2 03 00 00       	call   700 <printf>
  exit();
 30e:	e8 80 02 00 00       	call   593 <exit>
 313:	66 90                	xchg   %ax,%ax
 315:	66 90                	xchg   %ax,%ax
 317:	66 90                	xchg   %ax,%ax
 319:	66 90                	xchg   %ax,%ax
 31b:	66 90                	xchg   %ax,%ax
 31d:	66 90                	xchg   %ax,%ax
 31f:	90                   	nop

00000320 <strcpy>:
#include "user.h"
#include "x86.h"

char*
strcpy(char *s, const char *t)
{
 320:	55                   	push   %ebp
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
 321:	31 c0                	xor    %eax,%eax
{
 323:	89 e5                	mov    %esp,%ebp
 325:	53                   	push   %ebx
 326:	8b 4d 08             	mov    0x8(%ebp),%ecx
 329:	8b 5d 0c             	mov    0xc(%ebp),%ebx
 32c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  while((*s++ = *t++) != 0)
 330:	0f b6 14 03          	movzbl (%ebx,%eax,1),%edx
 334:	88 14 01             	mov    %dl,(%ecx,%eax,1)
 337:	83 c0 01             	add    $0x1,%eax
 33a:	84 d2                	test   %dl,%dl
 33c:	75 f2                	jne    330 <strcpy+0x10>
    ;
  return os;
}
 33e:	8b 5d fc             	mov    -0x4(%ebp),%ebx
 341:	89 c8                	mov    %ecx,%eax
 343:	c9                   	leave
 344:	c3                   	ret
 345:	8d 76 00             	lea    0x0(%esi),%esi
 348:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
 34f:	00 

00000350 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 350:	55                   	push   %ebp
 351:	89 e5                	mov    %esp,%ebp
 353:	53                   	push   %ebx
 354:	8b 55 08             	mov    0x8(%ebp),%edx
 357:	8b 4d 0c             	mov    0xc(%ebp),%ecx
  while(*p && *p == *q)
 35a:	0f b6 02             	movzbl (%edx),%eax
 35d:	84 c0                	test   %al,%al
 35f:	75 2d                	jne    38e <strcmp+0x3e>
 361:	eb 4a                	jmp    3ad <strcmp+0x5d>
 363:	eb 1b                	jmp    380 <strcmp+0x30>
 365:	8d 76 00             	lea    0x0(%esi),%esi
 368:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
 36f:	00 
 370:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
 377:	00 
 378:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
 37f:	00 
 380:	0f b6 42 01          	movzbl 0x1(%edx),%eax
    p++, q++;
 384:	83 c2 01             	add    $0x1,%edx
  while(*p && *p == *q)
 387:	84 c0                	test   %al,%al
 389:	74 15                	je     3a0 <strcmp+0x50>
 38b:	83 c1 01             	add    $0x1,%ecx
 38e:	0f b6 19             	movzbl (%ecx),%ebx
 391:	38 c3                	cmp    %al,%bl
 393:	74 eb                	je     380 <strcmp+0x30>
  return (uchar)*p - (uchar)*q;
 395:	29 d8                	sub    %ebx,%eax
}
 397:	8b 5d fc             	mov    -0x4(%ebp),%ebx
 39a:	c9                   	leave
 39b:	c3                   	ret
 39c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  return (uchar)*p - (uchar)*q;
 3a0:	0f b6 59 01          	movzbl 0x1(%ecx),%ebx
 3a4:	31 c0                	xor    %eax,%eax
 3a6:	29 d8                	sub    %ebx,%eax
}
 3a8:	8b 5d fc             	mov    -0x4(%ebp),%ebx
 3ab:	c9                   	leave
 3ac:	c3                   	ret
  return (uchar)*p - (uchar)*q;
 3ad:	0f b6 19             	movzbl (%ecx),%ebx
 3b0:	31 c0                	xor    %eax,%eax
 3b2:	eb e1                	jmp    395 <strcmp+0x45>
 3b4:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
 3b8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
 3bf:	00 

000003c0 <strlen>:

uint
strlen(const char *s)
{
 3c0:	55                   	push   %ebp
 3c1:	89 e5                	mov    %esp,%ebp
 3c3:	8b 55 08             	mov    0x8(%ebp),%edx
  int n;

  for(n = 0; s[n]; n++)
 3c6:	80 3a 00             	cmpb   $0x0,(%edx)
 3c9:	74 15                	je     3e0 <strlen+0x20>
 3cb:	31 c0                	xor    %eax,%eax
 3cd:	8d 76 00             	lea    0x0(%esi),%esi
 3d0:	83 c0 01             	add    $0x1,%eax
 3d3:	89 c1                	mov    %eax,%ecx
 3d5:	80 3c 02 00          	cmpb   $0x0,(%edx,%eax,1)
 3d9:	75 f5                	jne    3d0 <strlen+0x10>
    ;
  return n;
}
 3db:	89 c8                	mov    %ecx,%eax
 3dd:	5d                   	pop    %ebp
 3de:	c3                   	ret
 3df:	90                   	nop
  for(n = 0; s[n]; n++)
 3e0:	31 c9                	xor    %ecx,%ecx
}
 3e2:	5d                   	pop    %ebp
 3e3:	89 c8                	mov    %ecx,%eax
 3e5:	c3                   	ret
 3e6:	66 90                	xchg   %ax,%ax
 3e8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
 3ef:	00 

000003f0 <memset>:

void*
memset(void *dst, int c, uint n)
{
 3f0:	55                   	push   %ebp
 3f1:	89 e5                	mov    %esp,%ebp
 3f3:	57                   	push   %edi
}

static inline void
stosb(void *addr, int data, int cnt)
{
  asm volatile("cld; rep stosb" :
 3f4:	8b 4d 10             	mov    0x10(%ebp),%ecx
 3f7:	8b 45 0c             	mov    0xc(%ebp),%eax
 3fa:	8b 7d 08             	mov    0x8(%ebp),%edi
 3fd:	fc                   	cld
 3fe:	f3 aa                	rep stos %al,%es:(%edi)
  stosb(dst, c, n);
  return dst;
}
 400:	8b 45 08             	mov    0x8(%ebp),%eax
 403:	8b 7d fc             	mov    -0x4(%ebp),%edi
 406:	c9                   	leave
 407:	c3                   	ret
 408:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
 40f:	00 

00000410 <strchr>:

char*
strchr(const char *s, char c)
{
 410:	55                   	push   %ebp
 411:	89 e5                	mov    %esp,%ebp
 413:	8b 45 08             	mov    0x8(%ebp),%eax
 416:	0f b6 4d 0c          	movzbl 0xc(%ebp),%ecx
  for(; *s; s++)
 41a:	0f b6 10             	movzbl (%eax),%edx
 41d:	84 d2                	test   %dl,%dl
 41f:	75 1a                	jne    43b <strchr+0x2b>
 421:	eb 25                	jmp    448 <strchr+0x38>
 423:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
 428:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
 42f:	00 
 430:	0f b6 50 01          	movzbl 0x1(%eax),%edx
 434:	83 c0 01             	add    $0x1,%eax
 437:	84 d2                	test   %dl,%dl
 439:	74 0d                	je     448 <strchr+0x38>
    if(*s == c)
 43b:	38 d1                	cmp    %dl,%cl
 43d:	75 f1                	jne    430 <strchr+0x20>
      return (char*)s;
  return 0;
}
 43f:	5d                   	pop    %ebp
 440:	c3                   	ret
 441:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  return 0;
 448:	31 c0                	xor    %eax,%eax
}
 44a:	5d                   	pop    %ebp
 44b:	c3                   	ret
 44c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi

00000450 <gets>:

char*
gets(char *buf, int max)
{
 450:	55                   	push   %ebp
 451:	89 e5                	mov    %esp,%ebp
 453:	57                   	push   %edi
 454:	56                   	push   %esi
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
    cc = read(0, &c, 1);
 455:	8d 7d e7             	lea    -0x19(%ebp),%edi
{
 458:	53                   	push   %ebx
  for(i=0; i+1 < max; ){
 459:	31 db                	xor    %ebx,%ebx
{
 45b:	83 ec 1c             	sub    $0x1c,%esp
  for(i=0; i+1 < max; ){
 45e:	eb 27                	jmp    487 <gets+0x37>
    cc = read(0, &c, 1);
 460:	83 ec 04             	sub    $0x4,%esp
 463:	6a 01                	push   $0x1
 465:	57                   	push   %edi
 466:	6a 00                	push   $0x0
 468:	e8 3e 01 00 00       	call   5ab <read>
    if(cc < 1)
 46d:	83 c4 10             	add    $0x10,%esp
 470:	85 c0                	test   %eax,%eax
 472:	7e 1d                	jle    491 <gets+0x41>
      break;
    buf[i++] = c;
 474:	0f b6 45 e7          	movzbl -0x19(%ebp),%eax
 478:	8b 55 08             	mov    0x8(%ebp),%edx
 47b:	88 44 1a ff          	mov    %al,-0x1(%edx,%ebx,1)
    if(c == '\n' || c == '\r')
 47f:	3c 0a                	cmp    $0xa,%al
 481:	74 1d                	je     4a0 <gets+0x50>
 483:	3c 0d                	cmp    $0xd,%al
 485:	74 19                	je     4a0 <gets+0x50>
  for(i=0; i+1 < max; ){
 487:	89 de                	mov    %ebx,%esi
 489:	83 c3 01             	add    $0x1,%ebx
 48c:	3b 5d 0c             	cmp    0xc(%ebp),%ebx
 48f:	7c cf                	jl     460 <gets+0x10>
      break;
  }
  buf[i] = '\0';
 491:	8b 45 08             	mov    0x8(%ebp),%eax
 494:	c6 04 30 00          	movb   $0x0,(%eax,%esi,1)
  return buf;
}
 498:	8d 65 f4             	lea    -0xc(%ebp),%esp
 49b:	5b                   	pop    %ebx
 49c:	5e                   	pop    %esi
 49d:	5f                   	pop    %edi
 49e:	5d                   	pop    %ebp
 49f:	c3                   	ret
  buf[i] = '\0';
 4a0:	8b 45 08             	mov    0x8(%ebp),%eax
    buf[i++] = c;
 4a3:	89 de                	mov    %ebx,%esi
  buf[i] = '\0';
 4a5:	c6 04 30 00          	movb   $0x0,(%eax,%esi,1)
}
 4a9:	8d 65 f4             	lea    -0xc(%ebp),%esp
 4ac:	5b                   	pop    %ebx
 4ad:	5e                   	pop    %esi
 4ae:	5f                   	pop    %edi
 4af:	5d                   	pop    %ebp
 4b0:	c3                   	ret
 4b1:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
 4b8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
 4bf:	00 

000004c0 <stat>:

int
stat(const char *n, struct stat *st)
{
 4c0:	55                   	push   %ebp
 4c1:	89 e5                	mov    %esp,%ebp
 4c3:	56                   	push   %esi
 4c4:	53                   	push   %ebx
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 4c5:	83 ec 08             	sub    $0x8,%esp
 4c8:	6a 00                	push   $0x0
 4ca:	ff 75 08             	push   0x8(%ebp)
 4cd:	e8 01 01 00 00       	call   5d3 <open>
  if(fd < 0)
 4d2:	83 c4 10             	add    $0x10,%esp
 4d5:	85 c0                	test   %eax,%eax
 4d7:	78 27                	js     500 <stat+0x40>
    return -1;
  r = fstat(fd, st);
 4d9:	83 ec 08             	sub    $0x8,%esp
 4dc:	ff 75 0c             	push   0xc(%ebp)
 4df:	89 c3                	mov    %eax,%ebx
 4e1:	50                   	push   %eax
 4e2:	e8 04 01 00 00       	call   5eb <fstat>
  close(fd);
 4e7:	89 1c 24             	mov    %ebx,(%esp)
  r = fstat(fd, st);
 4ea:	89 c6                	mov    %eax,%esi
  close(fd);
 4ec:	e8 ca 00 00 00       	call   5bb <close>
  return r;
 4f1:	83 c4 10             	add    $0x10,%esp
}
 4f4:	8d 65 f8             	lea    -0x8(%ebp),%esp
 4f7:	89 f0                	mov    %esi,%eax
 4f9:	5b                   	pop    %ebx
 4fa:	5e                   	pop    %esi
 4fb:	5d                   	pop    %ebp
 4fc:	c3                   	ret
 4fd:	8d 76 00             	lea    0x0(%esi),%esi
    return -1;
 500:	be ff ff ff ff       	mov    $0xffffffff,%esi
 505:	eb ed                	jmp    4f4 <stat+0x34>
 507:	90                   	nop
 508:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
 50f:	00 

00000510 <atoi>:

int
atoi(const char *s)
{
 510:	55                   	push   %ebp
 511:	89 e5                	mov    %esp,%ebp
 513:	53                   	push   %ebx
 514:	8b 55 08             	mov    0x8(%ebp),%edx
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
 517:	0f be 02             	movsbl (%edx),%eax
 51a:	8d 48 d0             	lea    -0x30(%eax),%ecx
 51d:	80 f9 09             	cmp    $0x9,%cl
  n = 0;
 520:	b9 00 00 00 00       	mov    $0x0,%ecx
  while('0' <= *s && *s <= '9')
 525:	77 2e                	ja     555 <atoi+0x45>
 527:	eb 17                	jmp    540 <atoi+0x30>
 529:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
 530:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
 537:	00 
 538:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
 53f:	00 
    n = n*10 + *s++ - '0';
 540:	83 c2 01             	add    $0x1,%edx
 543:	8d 0c 89             	lea    (%ecx,%ecx,4),%ecx
 546:	8d 4c 48 d0          	lea    -0x30(%eax,%ecx,2),%ecx
  while('0' <= *s && *s <= '9')
 54a:	0f be 02             	movsbl (%edx),%eax
 54d:	8d 58 d0             	lea    -0x30(%eax),%ebx
 550:	80 fb 09             	cmp    $0x9,%bl
 553:	76 eb                	jbe    540 <atoi+0x30>
  return n;
}
 555:	8b 5d fc             	mov    -0x4(%ebp),%ebx
 558:	89 c8                	mov    %ecx,%eax
 55a:	c9                   	leave
 55b:	c3                   	ret
 55c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi

00000560 <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
 560:	55                   	push   %ebp
 561:	89 e5                	mov    %esp,%ebp
 563:	57                   	push   %edi
 564:	8b 45 10             	mov    0x10(%ebp),%eax
 567:	8b 55 08             	mov    0x8(%ebp),%edx
 56a:	56                   	push   %esi
 56b:	8b 75 0c             	mov    0xc(%ebp),%esi
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  while(n-- > 0)
 56e:	85 c0                	test   %eax,%eax
 570:	7e 13                	jle    585 <memmove+0x25>
 572:	01 d0                	add    %edx,%eax
  dst = vdst;
 574:	89 d7                	mov    %edx,%edi
 576:	66 90                	xchg   %ax,%ax
 578:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
 57f:	00 
    *dst++ = *src++;
 580:	a4                   	movsb  %ds:(%esi),%es:(%edi)
  while(n-- > 0)
 581:	39 f8                	cmp    %edi,%eax
 583:	75 fb                	jne    580 <memmove+0x20>
  return vdst;
}
 585:	5e                   	pop    %esi
 586:	89 d0                	mov    %edx,%eax
 588:	5f                   	pop    %edi
 589:	5d                   	pop    %ebp
 58a:	c3                   	ret

0000058b <fork>:
  name: \
    movl $SYS_ ## name, %eax; \
    int $T_SYSCALL; \
    ret

SYSCALL(fork)
 58b:	b8 01 00 00 00       	mov    $0x1,%eax
 590:	cd 40                	int    $0x40
 592:	c3                   	ret

00000593 <exit>:
SYSCALL(exit)
 593:	b8 02 00 00 00       	mov    $0x2,%eax
 598:	cd 40                	int    $0x40
 59a:	c3                   	ret

0000059b <wait>:
SYSCALL(wait)
 59b:	b8 03 00 00 00       	mov    $0x3,%eax
 5a0:	cd 40                	int    $0x40
 5a2:	c3                   	ret

000005a3 <pipe>:
SYSCALL(pipe)
 5a3:	b8 04 00 00 00       	mov    $0x4,%eax
 5a8:	cd 40                	int    $0x40
 5aa:	c3                   	ret

000005ab <read>:
SYSCALL(read)
 5ab:	b8 05 00 00 00       	mov    $0x5,%eax
 5b0:	cd 40                	int    $0x40
 5b2:	c3                   	ret

000005b3 <write>:
SYSCALL(write)
 5b3:	b8 10 00 00 00       	mov    $0x10,%eax
 5b8:	cd 40                	int    $0x40
 5ba:	c3                   	ret

000005bb <close>:
SYSCALL(close)
 5bb:	b8 15 00 00 00       	mov    $0x15,%eax
 5c0:	cd 40                	int    $0x40
 5c2:	c3                   	ret

000005c3 <kill>:
SYSCALL(kill)
 5c3:	b8 06 00 00 00       	mov    $0x6,%eax
 5c8:	cd 40                	int    $0x40
 5ca:	c3                   	ret

000005cb <exec>:
SYSCALL(exec)
 5cb:	b8 07 00 00 00       	mov    $0x7,%eax
 5d0:	cd 40                	int    $0x40
 5d2:	c3                   	ret

000005d3 <open>:
SYSCALL(open)
 5d3:	b8 0f 00 00 00       	mov    $0xf,%eax
 5d8:	cd 40                	int    $0x40
 5da:	c3                   	ret

000005db <mknod>:
SYSCALL(mknod)
 5db:	b8 11 00 00 00       	mov    $0x11,%eax
 5e0:	cd 40                	int    $0x40
 5e2:	c3                   	ret

000005e3 <unlink>:
SYSCALL(unlink)
 5e3:	b8 12 00 00 00       	mov    $0x12,%eax
 5e8:	cd 40                	int    $0x40
 5ea:	c3                   	ret

000005eb <fstat>:
SYSCALL(fstat)
 5eb:	b8 08 00 00 00       	mov    $0x8,%eax
 5f0:	cd 40                	int    $0x40
 5f2:	c3                   	ret

000005f3 <link>:
SYSCALL(link)
 5f3:	b8 13 00 00 00       	mov    $0x13,%eax
 5f8:	cd 40                	int    $0x40
 5fa:	c3                   	ret

000005fb <mkdir>:
SYSCALL(mkdir)
 5fb:	b8 14 00 00 00       	mov    $0x14,%eax
 600:	cd 40                	int    $0x40
 602:	c3                   	ret

00000603 <chdir>:
SYSCALL(chdir)
 603:	b8 09 00 00 00       	mov    $0x9,%eax
 608:	cd 40                	int    $0x40
 60a:	c3                   	ret

0000060b <dup>:
SYSCALL(dup)
 60b:	b8 0a 00 00 00       	mov    $0xa,%eax
 610:	cd 40                	int    $0x40
 612:	c3                   	ret

00000613 <getpid>:
SYSCALL(getpid)
 613:	b8 0b 00 00 00       	mov    $0xb,%eax
 618:	cd 40                	int    $0x40
 61a:	c3                   	ret

0000061b <sbrk>:
SYSCALL(sbrk)
 61b:	b8 0c 00 00 00       	mov    $0xc,%eax
 620:	cd 40                	int    $0x40
 622:	c3                   	ret

00000623 <sleep>:
SYSCALL(sleep)
 623:	b8 0d 00 00 00       	mov    $0xd,%eax
 628:	cd 40                	int    $0x40
 62a:	c3                   	ret

0000062b <uptime>:
SYSCALL(uptime)
 62b:	b8 0e 00 00 00       	mov    $0xe,%eax
 630:	cd 40                	int    $0x40
 632:	c3                   	ret

00000633 <bcachebench>:
SYSCALL(bcachebench)
 633:	b8 16 00 00 00       	mov    $0x16,%eax
 638:	cd 40                	int    $0x40
 63a:	c3                   	ret
 63b:	66 90                	xchg   %ax,%ax
 63d:	66 90                	xchg   %ax,%ax
 63f:	90                   	nop

00000640 <printint>:
  write(fd, &c, 1);
}

static void
printint(int fd, int xx, int base, int sgn)
{
 640:	55                   	push   %ebp
 641:	89 e5                	mov    %esp,%ebp
 643:	57                   	push   %edi
 644:	56                   	push   %esi
 645:	53                   	push   %ebx
 646:	89 cb                	mov    %ecx,%ebx
 648:	83 ec 3c             	sub    $0x3c,%esp
 64b:	89 45 c4             	mov    %eax,-0x3c(%ebp)
  char buf[16];
  int i, neg;
  uint x;

  neg = 0;
  if(sgn && xx < 0){
 64e:	85 d2                	test   %edx,%edx
 650:	0f 89 9a 00 00 00    	jns    6f0 <printint+0xb0>
 656:	f6 45 08 01          	testb  $0x1,0x8(%ebp)
 65a:	0f 84 90 00 00 00    	je     6f0 <printint+0xb0>
    neg = 1;
    x = -xx;
 660:	f7 da                	neg    %edx
    neg = 1;
 662:	b8 01 00 00 00       	mov    $0x1,%eax
 667:	89 45 c0             	mov    %eax,-0x40(%ebp)
 66a:	89 d1                	mov    %edx,%ecx
  } else {
    x = xx;
  }

  i = 0;
 66c:	31 f6                	xor    %esi,%esi
 66e:	66 90                	xchg   %ax,%ax
 670:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
 677:	00 
 678:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
 67f:	00 
  do{
    buf[i++] = digits[x % base];
 680:	89 c8                	mov    %ecx,%eax
 682:	31 d2                	xor    %edx,%edx
 684:	89 f7                	mov    %esi,%edi
 686:	f7 f3                	div    %ebx
 688:	8d 76 01             	lea    0x1(%esi),%esi
  }while((x /= base) != 0);
 68b:	39 d9                	cmp    %ebx,%ecx
    buf[i++] = digits[x % base];
 68d:	0f b6 92 5c 0c 00 00 	movzbl 0xc5c(%edx),%edx
  }while((x /= base) != 0);
 694:	89 c1                	mov    %eax,%ecx
    buf[i++] = digits[x % base];
 696:	88 54 35 d7          	mov    %dl,-0x29(%ebp,%esi,1)
  }while((x /= base) != 0);
 69a:	73 e4                	jae    680 <printint+0x40>
  if(neg)
 69c:	8b 45 c0             	mov    -0x40(%ebp),%eax
 69f:	85 c0                	test   %eax,%eax
 6a1:	74 07                	je     6aa <printint+0x6a>
    buf[i++] = '-';
 6a3:	c6 44 35 d8 2d       	movb   $0x2d,-0x28(%ebp,%esi,1)
 6a8:	89 f7                	mov    %esi,%edi

  while(--i >= 0)
 6aa:	8d 74 3d d8          	lea    -0x28(%ebp,%edi,1),%esi
 6ae:	8b 7d c4             	mov    -0x3c(%ebp),%edi
 6b1:	8d 5d d7             	lea    -0x29(%ebp),%ebx
 6b4:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
 6b8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
 6bf:	00 
    putc(fd, buf[i]);
 6c0:	0f b6 06             	movzbl (%esi),%eax
  write(fd, &c, 1);
 6c3:	83 ec 04             	sub    $0x4,%esp
  while(--i >= 0)
 6c6:	83 ee 01             	sub    $0x1,%esi
 6c9:	88 45 d7             	mov    %al,-0x29(%ebp)
  write(fd, &c, 1);
 6cc:	8d 45 d7             	lea    -0x29(%ebp),%eax
 6cf:	6a 01                	push   $0x1
 6d1:	50                   	push   %eax
 6d2:	57                   	push   %edi
 6d3:	e8 db fe ff ff       	call   5b3 <write>
  while(--i >= 0)
 6d8:	83 c4 10             	add    $0x10,%esp
 6db:	39 f3                	cmp    %esi,%ebx
 6dd:	75 e1                	jne    6c0 <printint+0x80>
}
 6df:	8d 65 f4             	lea    -0xc(%ebp),%esp
 6e2:	5b                   	pop    %ebx
 6e3:	5e                   	pop    %esi
 6e4:	5f                   	pop    %edi
 6e5:	5d                   	pop    %ebp
 6e6:	c3                   	ret
 6e7:	90                   	nop
 6e8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
 6ef:	00 
  neg = 0;
 6f0:	31 c0                	xor    %eax,%eax
 6f2:	e9 70 ff ff ff       	jmp    667 <printint+0x27>
 6f7:	90                   	nop
 6f8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
 6ff:	00 

00000700 <printf>:

// Print to the given fd. Only understands %d, %x, %p, %s.
void
printf(int fd, const char *fmt, ...)
{
 700:	55                   	push   %ebp
 701:	89 e5                	mov    %esp,%ebp
 703:	57                   	push   %edi
 704:	56                   	push   %esi
 705:	53                   	push   %ebx
 706:	83 ec 2c             	sub    $0x2c,%esp
  int c, i, state;
  uint *ap;

  state = 0;
  ap = (uint*)(void*)&fmt + 1;
  for(i = 0; fmt[i]; i++){
 709:	8b 5d 0c             	mov    0xc(%ebp),%ebx
{
 70c:	8b 75 08             	mov    0x8(%ebp),%esi
  for(i = 0; fmt[i]; i++){
 70f:	0f b6 13             	movzbl (%ebx),%edx
 712:	83 c3 01             	add    $0x1,%ebx
 715:	84 d2                	test   %dl,%dl
 717:	0f 84 a0 00 00 00    	je     7bd <printf+0xbd>
 71d:	8d 45 10             	lea    0x10(%ebp),%eax
 720:	89 45 d4             	mov    %eax,-0x2c(%ebp)
    c = fmt[i] & 0xff;
 723:	8b 7d d4             	mov    -0x2c(%ebp),%edi
 726:	0f b6 c2             	movzbl %dl,%eax
    if(state == 0){
 729:	eb 28                	jmp    753 <printf+0x53>
 72b:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  write(fd, &c, 1);
 730:	83 ec 04             	sub    $0x4,%esp
 733:	8d 45 e7             	lea    -0x19(%ebp),%eax
 736:	88 55 e7             	mov    %dl,-0x19(%ebp)
  for(i = 0; fmt[i]; i++){
 739:	83 c3 01             	add    $0x1,%ebx
  write(fd, &c, 1);
 73c:	6a 01                	push   $0x1
 73e:	50                   	push   %eax
 73f:	56                   	push   %esi
 740:	e8 6e fe ff ff       	call   5b3 <write>
  for(i = 0; fmt[i]; i++){
 745:	0f b6 53 ff          	movzbl -0x1(%ebx),%edx
 749:	83 c4 10             	add    $0x10,%esp
 74c:	84 d2                	test   %dl,%dl
 74e:	74 6d                	je     7bd <printf+0xbd>
    c = fmt[i] & 0xff;
 750:	0f b6 c2             	movzbl %dl,%eax
      if(c == '%'){
 753:	83 f8 25             	cmp    $0x25,%eax
 756:	75 d8                	jne    730 <printf+0x30>
  for(i = 0; fmt[i]; i++){
 758:	0f b6 13             	movzbl (%ebx),%edx
 75b:	84 d2                	test   %dl,%dl
 75d:	74 5e                	je     7bd <printf+0xbd>
    c = fmt[i] & 0xff;
 75f:	0f b6 c2             	movzbl %dl,%eax
        state = '%';
      } else {
        putc(fd, c);
      }
    } else if(state == '%'){
      if(c == 'd'){
 762:	80 fa 25             	cmp    $0x25,%dl
 765:	0f 84 25 01 00 00    	je     890 <printf+0x190>
 76b:	83 e8 63             	sub    $0x63,%eax
 76e:	83 f8 15             	cmp    $0x15,%eax
 771:	77 0d                	ja     780 <printf+0x80>
 773:	ff 24 85 04 0c 00 00 	jmp    *0xc04(,%eax,4)
 77a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  write(fd, &c, 1);
 780:	83 ec 04             	sub    $0x4,%esp
 783:	8d 4d e7             	lea    -0x19(%ebp),%ecx
 786:	88 55 d0             	mov    %dl,-0x30(%ebp)
        ap++;
      } else if(c == '%'){
        putc(fd, c);
      } else {
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
 789:	c6 45 e7 25          	movb   $0x25,-0x19(%ebp)
  write(fd, &c, 1);
 78d:	6a 01                	push   $0x1
 78f:	51                   	push   %ecx
 790:	89 4d d4             	mov    %ecx,-0x2c(%ebp)
 793:	56                   	push   %esi
 794:	e8 1a fe ff ff       	call   5b3 <write>
        putc(fd, c);
 799:	0f b6 55 d0          	movzbl -0x30(%ebp),%edx
  write(fd, &c, 1);
 79d:	83 c4 0c             	add    $0xc,%esp
 7a0:	88 55 e7             	mov    %dl,-0x19(%ebp)
 7a3:	6a 01                	push   $0x1
 7a5:	8b 4d d4             	mov    -0x2c(%ebp),%ecx
 7a8:	51                   	push   %ecx
  for(i = 0; fmt[i]; i++){
 7a9:	83 c3 02             	add    $0x2,%ebx
  write(fd, &c, 1);
 7ac:	56                   	push   %esi
 7ad:	e8 01 fe ff ff       	call   5b3 <write>
  for(i = 0; fmt[i]; i++){
 7b2:	0f b6 53 ff          	movzbl -0x1(%ebx),%edx
 7b6:	83 c4 10             	add    $0x10,%esp
 7b9:	84 d2                	test   %dl,%dl
 7bb:	75 93                	jne    750 <printf+0x50>
      }
      state = 0;
    }
  }
}
 7bd:	8d 65 f4             	lea    -0xc(%ebp),%esp
 7c0:	5b                   	pop    %ebx
 7c1:	5e                   	pop    %esi
 7c2:	5f                   	pop    %edi
 7c3:	5d                   	pop    %ebp
 7c4:	c3                   	ret
 7c5:	8d 76 00             	lea    0x0(%esi),%esi
        printint(fd, *ap, 16, 0);
 7c8:	83 ec 0c             	sub    $0xc,%esp
 7cb:	8b 17                	mov    (%edi),%edx
 7cd:	b9 10 00 00 00       	mov    $0x10,%ecx
 7d2:	89 f0                	mov    %esi,%eax
 7d4:	6a 00                	push   $0x0
 7d6:	e8 65 fe ff ff       	call   640 <printint>
  for(i = 0; fmt[i]; i++){
 7db:	0f b6 53 01          	movzbl 0x1(%ebx),%edx
 7df:	83 c3 02             	add    $0x2,%ebx
 7e2:	83 c4 10             	add    $0x10,%esp
 7e5:	84 d2                	test   %dl,%dl
 7e7:	74 d4                	je     7bd <printf+0xbd>
        ap++;
 7e9:	83 c7 04             	add    $0x4,%edi
 7ec:	e9 5f ff ff ff       	jmp    750 <printf+0x50>
 7f1:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
        s = (char*)*ap;
 7f8:	8b 07                	mov    (%edi),%eax
        ap++;
 7fa:	83 c7 04             	add    $0x4,%edi
        if(s == 0)
 7fd:	85 c0                	test   %eax,%eax
 7ff:	0f 84 9b 00 00 00    	je     8a0 <printf+0x1a0>
        while(*s != 0){
 805:	0f b6 10             	movzbl (%eax),%edx
 808:	84 d2                	test   %dl,%dl
 80a:	0f 84 a2 00 00 00    	je     8b2 <printf+0x1b2>
 810:	89 7d d4             	mov    %edi,-0x2c(%ebp)
 813:	89 c7                	mov    %eax,%edi
 815:	89 d0                	mov    %edx,%eax
 817:	89 5d d0             	mov    %ebx,-0x30(%ebp)
 81a:	89 fb                	mov    %edi,%ebx
 81c:	8d 7d e7             	lea    -0x19(%ebp),%edi
 81f:	90                   	nop
  write(fd, &c, 1);
 820:	83 ec 04             	sub    $0x4,%esp
 823:	88 45 e7             	mov    %al,-0x19(%ebp)
          s++;
 826:	83 c3 01             	add    $0x1,%ebx
  write(fd, &c, 1);
 829:	6a 01                	push   $0x1
 82b:	57                   	push   %edi
 82c:	56                   	push   %esi
 82d:	e8 81 fd ff ff       	call   5b3 <write>
        while(*s != 0){
 832:	0f b6 03             	movzbl (%ebx),%eax
 835:	83 c4 10             	add    $0x10,%esp
 838:	84 c0                	test   %al,%al
 83a:	75 e4                	jne    820 <printf+0x120>
 83c:	8b 5d d0             	mov    -0x30(%ebp),%ebx
  for(i = 0; fmt[i]; i++){
 83f:	0f b6 53 01          	movzbl 0x1(%ebx),%edx
 843:	83 c3 02             	add    $0x2,%ebx
 846:	84 d2                	test   %dl,%dl
 848:	0f 85 d5 fe ff ff    	jne    723 <printf+0x23>
 84e:	e9 6a ff ff ff       	jmp    7bd <printf+0xbd>
 853:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
        printint(fd, *ap, 10, 1);
 858:	83 ec 0c             	sub    $0xc,%esp
 85b:	8b 17                	mov    (%edi),%edx
 85d:	b9 0a 00 00 00       	mov    $0xa,%ecx
 862:	89 f0                	mov    %esi,%eax
 864:	6a 01                	push   $0x1
 866:	e8 d5 fd ff ff       	call   640 <printint>
  for(i = 0; fmt[i]; i++){
 86b:	e9 6b ff ff ff       	jmp    7db <printf+0xdb>
        putc(fd, *ap);
 870:	8b 07                	mov    (%edi),%eax
  write(fd, &c, 1);
 872:	83 ec 04             	sub    $0x4,%esp
 875:	8d 4d e7             	lea    -0x19(%ebp),%ecx
        putc(fd, *ap);
 878:	88 45 e7             	mov    %al,-0x19(%ebp)
  write(fd, &c, 1);
 87b:	6a 01                	push   $0x1
 87d:	51                   	push   %ecx
 87e:	56                   	push   %esi
 87f:	e8 2f fd ff ff       	call   5b3 <write>
 884:	e9 52 ff ff ff       	jmp    7db <printf+0xdb>
 889:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
 890:	83 ec 04             	sub    $0x4,%esp
 893:	88 55 e7             	mov    %dl,-0x19(%ebp)
 896:	8d 4d e7             	lea    -0x19(%ebp),%ecx
 899:	6a 01                	push   $0x1
 89b:	e9 08 ff ff ff       	jmp    7a8 <printf+0xa8>
          s = "(null)";
 8a0:	89 7d d4             	mov    %edi,-0x2c(%ebp)
 8a3:	b8 28 00 00 00       	mov    $0x28,%eax
 8a8:	bf d1 0b 00 00       	mov    $0xbd1,%edi
 8ad:	e9 65 ff ff ff       	jmp    817 <printf+0x117>
  for(i = 0; fmt[i]; i++){
 8b2:	0f b6 53 01          	movzbl 0x1(%ebx),%edx
 8b6:	83 c3 02             	add    $0x2,%ebx
 8b9:	84 d2                	test   %dl,%dl
 8bb:	0f 85 8f fe ff ff    	jne    750 <printf+0x50>
 8c1:	e9 f7 fe ff ff       	jmp    7bd <printf+0xbd>
 8c6:	66 90                	xchg   %ax,%ax
 8c8:	66 90                	xchg   %ax,%ax
 8ca:	66 90                	xchg   %ax,%ax
 8cc:	66 90                	xchg   %ax,%ax
 8ce:	66 90                	xchg   %ax,%ax
 8d0:	66 90                	xchg   %ax,%ax
 8d2:	66 90                	xchg   %ax,%ax
 8d4:	66 90                	xchg   %ax,%ax
 8d6:	66 90                	xchg   %ax,%ax
 8d8:	66 90                	xchg   %ax,%ax
 8da:	66 90                	xchg   %ax,%ax
 8dc:	66 90                	xchg   %ax,%ax
 8de:	66 90                	xchg   %ax,%ax

000008e0 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 8e0:	55                   	push   %ebp
  Header *bp, *p;

  bp = (Header*)ap - 1;
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 8e1:	a1 2c 0f 00 00       	mov    0xf2c,%eax
{
 8e6:	89 e5                	mov    %esp,%ebp
 8e8:	57                   	push   %edi
 8e9:	56                   	push   %esi
 8ea:	53                   	push   %ebx
 8eb:	8b 5d 08             	mov    0x8(%ebp),%ebx
  bp = (Header*)ap - 1;
 8ee:	8d 4b f8             	lea    -0x8(%ebx),%ecx
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 8f1:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
 8f8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
 8ff:	00 
 900:	89 c2                	mov    %eax,%edx
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 902:	8b 00                	mov    (%eax),%eax
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 904:	39 ca                	cmp    %ecx,%edx
 906:	73 30                	jae    938 <free+0x58>
 908:	39 c1                	cmp    %eax,%ecx
 90a:	72 04                	jb     910 <free+0x30>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 90c:	39 c2                	cmp    %eax,%edx
 90e:	72 f0                	jb     900 <free+0x20>
      break;
  if(bp + bp->s.size == p->s.ptr){
 910:	8b 73 fc             	mov    -0x4(%ebx),%esi
 913:	8d 3c f1             	lea    (%ecx,%esi,8),%edi
 916:	39 f8                	cmp    %edi,%eax
 918:	74 36                	je     950 <free+0x70>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
 91a:	89 43 f8             	mov    %eax,-0x8(%ebx)
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
 91d:	8b 42 04             	mov    0x4(%edx),%eax
 920:	8d 34 c2             	lea    (%edx,%eax,8),%esi
 923:	39 f1                	cmp    %esi,%ecx
 925:	74 40                	je     967 <free+0x87>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
 927:	89 0a                	mov    %ecx,(%edx)
  } else
    p->s.ptr = bp;
  freep = p;
}
 929:	5b                   	pop    %ebx
  freep = p;
 92a:	89 15 2c 0f 00 00    	mov    %edx,0xf2c
}
 930:	5e                   	pop    %esi
 931:	5f                   	pop    %edi
 932:	5d                   	pop    %ebp
 933:	c3                   	ret
 934:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 938:	39 c2                	cmp    %eax,%edx
 93a:	72 c4                	jb     900 <free+0x20>
 93c:	39 c1                	cmp    %eax,%ecx
 93e:	73 c0                	jae    900 <free+0x20>
  if(bp + bp->s.size == p->s.ptr){
 940:	8b 73 fc             	mov    -0x4(%ebx),%esi
 943:	8d 3c f1             	lea    (%ecx,%esi,8),%edi
 946:	39 f8                	cmp    %edi,%eax
 948:	75 d0                	jne    91a <free+0x3a>
 94a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
    bp->s.size += p->s.ptr->s.size;
 950:	03 70 04             	add    0x4(%eax),%esi
 953:	89 73 fc             	mov    %esi,-0x4(%ebx)
    bp->s.ptr = p->s.ptr->s.ptr;
 956:	8b 02                	mov    (%edx),%eax
 958:	8b 00                	mov    (%eax),%eax
 95a:	89 43 f8             	mov    %eax,-0x8(%ebx)
  if(p + p->s.size == bp){
 95d:	8b 42 04             	mov    0x4(%edx),%eax
 960:	8d 34 c2             	lea    (%edx,%eax,8),%esi
 963:	39 f1                	cmp    %esi,%ecx
 965:	75 c0                	jne    927 <free+0x47>
    p->s.size += bp->s.size;
 967:	03 43 fc             	add    -0x4(%ebx),%eax
  freep = p;
 96a:	89 15 2c 0f 00 00    	mov    %edx,0xf2c
    p->s.size += bp->s.size;
 970:	89 42 04             	mov    %eax,0x4(%edx)
    p->s.ptr = bp->s.ptr;
 973:	8b 4b f8             	mov    -0x8(%ebx),%ecx
 976:	89 0a                	mov    %ecx,(%edx)
}
 978:	5b                   	pop    %ebx
 979:	5e                   	pop    %esi
 97a:	5f                   	pop    %edi
 97b:	5d                   	pop    %ebp
 97c:	c3                   	ret
 97d:	8d 76 00             	lea    0x0(%esi),%esi

00000980 <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
 980:	55                   	push   %ebp
 981:	89 e5                	mov    %esp,%ebp
 983:	57                   	push   %edi
 984:	56                   	push   %esi
 985:	53                   	push   %ebx
 986:	83 ec 0c             	sub    $0xc,%esp
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 989:	8b 45 08             	mov    0x8(%ebp),%eax
  if((prevp = freep) == 0){
 98c:	8b 15 2c 0f 00 00    	mov    0xf2c,%edx
  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 992:	8d 78 07             	lea    0x7(%eax),%edi
 995:	c1 ef 03             	shr    $0x3,%edi
 998:	83 c7 01             	add    $0x1,%edi
  if((prevp = freep) == 0){
 99b:	85 d2                	test   %edx,%edx
 99d:	0f 84 8d 00 00 00    	je     a30 <malloc+0xb0>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 9a3:	8b 02                	mov    (%edx),%eax
    if(p->s.size >= nunits){
 9a5:	8b 48 04             	mov    0x4(%eax),%ecx
 9a8:	39 f9                	cmp    %edi,%ecx
 9aa:	73 64                	jae    a10 <malloc+0x90>
  if(nu < 4096)
 9ac:	bb 00 10 00 00       	mov    $0x1000,%ebx
 9b1:	39 df                	cmp    %ebx,%edi
 9b3:	0f 43 df             	cmovae %edi,%ebx
  p = sbrk(nu * sizeof(Header));
 9b6:	8d 34 dd 00 00 00 00 	lea    0x0(,%ebx,8),%esi
 9bd:	eb 0a                	jmp    9c9 <malloc+0x49>
 9bf:	90                   	nop
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 9c0:	8b 02                	mov    (%edx),%eax
    if(p->s.size >= nunits){
 9c2:	8b 48 04             	mov    0x4(%eax),%ecx
 9c5:	39 f9                	cmp    %edi,%ecx
 9c7:	73 47                	jae    a10 <malloc+0x90>
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
 9c9:	89 c2                	mov    %eax,%edx
 9cb:	39 05 2c 0f 00 00    	cmp    %eax,0xf2c
 9d1:	75 ed                	jne    9c0 <malloc+0x40>
  p = sbrk(nu * sizeof(Header));
 9d3:	83 ec 0c             	sub    $0xc,%esp
 9d6:	56                   	push   %esi
 9d7:	e8 3f fc ff ff       	call   61b <sbrk>
  if(p == (char*)-1)
 9dc:	83 c4 10             	add    $0x10,%esp
 9df:	83 f8 ff             	cmp    $0xffffffff,%eax
 9e2:	74 1c                	je     a00 <malloc+0x80>
  hp->s.size = nu;
 9e4:	89 58 04             	mov    %ebx,0x4(%eax)
  free((void*)(hp + 1));
 9e7:	83 ec 0c             	sub    $0xc,%esp
 9ea:	83 c0 08             	add    $0x8,%eax
 9ed:	50                   	push   %eax
 9ee:	e8 ed fe ff ff       	call   8e0 <free>
  return freep;
 9f3:	8b 15 2c 0f 00 00    	mov    0xf2c,%edx
      if((p = morecore(nunits)) == 0)
 9f9:	83 c4 10             	add    $0x10,%esp
 9fc:	85 d2                	test   %edx,%edx
 9fe:	75 c0                	jne    9c0 <malloc+0x40>
        return 0;
  }
}
 a00:	8d 65 f4             	lea    -0xc(%ebp),%esp
        return 0;
 a03:	31 c0                	xor    %eax,%eax
}
 a05:	5b                   	pop    %ebx
 a06:	5e                   	pop    %esi
 a07:	5f                   	pop    %edi
 a08:	5d                   	pop    %ebp
 a09:	c3                   	ret
 a0a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
      if(p->s.size == nunits)
 a10:	39 cf                	cmp    %ecx,%edi
 a12:	74 4c                	je     a60 <malloc+0xe0>
        p->s.size -= nunits;
 a14:	29 f9                	sub    %edi,%ecx
 a16:	89 48 04             	mov    %ecx,0x4(%eax)
        p += p->s.size;
 a19:	8d 04 c8             	lea    (%eax,%ecx,8),%eax
        p->s.size = nunits;
 a1c:	89 78 04             	mov    %edi,0x4(%eax)
      freep = prevp;
 a1f:	89 15 2c 0f 00 00    	mov    %edx,0xf2c
}
 a25:	8d 65 f4             	lea    -0xc(%ebp),%esp
      return (void*)(p + 1);
 a28:	83 c0 08             	add    $0x8,%eax
}
 a2b:	5b                   	pop    %ebx
 a2c:	5e                   	pop    %esi
 a2d:	5f                   	pop    %edi
 a2e:	5d                   	pop    %ebp
 a2f:	c3                   	ret
    base.s.ptr = freep = prevp = &base;
 a30:	c7 05 2c 0f 00 00 30 	movl   $0xf30,0xf2c
 a37:	0f 00 00 
    base.s.size = 0;
 a3a:	b8 30 0f 00 00       	mov    $0xf30,%eax
    base.s.ptr = freep = prevp = &base;
 a3f:	c7 05 30 0f 00 00 30 	movl   $0xf30,0xf30
 a46:	0f 00 00 
    base.s.size = 0;
 a49:	c7 05 34 0f 00 00 00 	movl   $0x0,0xf34
 a50:	00 00 00 
    if(p->s.size >= nunits){
 a53:	e9 54 ff ff ff       	jmp    9ac <malloc+0x2c>
 a58:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
 a5f:	00 
        prevp->s.ptr = p->s.ptr;
 a60:	8b 08                	mov    (%eax),%ecx
 a62:	89 0a                	mov    %ecx,(%edx)
 a64:	eb b9                	jmp    a1f <malloc+0x9f>
