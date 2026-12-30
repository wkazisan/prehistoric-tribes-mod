# Prehistoric Tribes — Original class `b` কোডম্যাপ (Part 1)

> উদ্দেশ্য: original game-এর world-logic class `b`-এর প্রতিটা field আর প্রতিটা method এক জায়গায়, সরল বাংলায়।
> Source: `analysis/decompiled/b.java` (CFR decompile, 5,803 line), `~/workspace/user/files/b.javap.txt` (bytecode, 51,107 line),
> আগের analysis (`VILLAGERS.md`, `GAME-STRUCTURE.md`, `ENEMY-AND-CODEMAP.md`, `STAGE0.md`, `LOGIC-AUDIT.md`, `LOGIC-AUDIT-V2.md`)
> আর `keitaro-tools/*.md` (শুধু text পড়া হয়েছে, ওখানকার কোনো script/code চালানো হয়নি)।
> Label: **প্রমাণিত** = code-এ সরাসরি দেখা; **অনুমান** = ব্যবহার দেখে শক্ত অনুমান, exact মান অজানা হতে পারে; **অজানা** = বোঝা যায়নি।
> Private personal/education project only।

## Coverage count

| | মোট | প্রমাণিত | অনুমান | অজানা | ব্যাখ্যা হয়েছে (প্রমাণিত+অনুমান) |
|---|---|---|---|---|---|
| Field | 187 | 80 | 107 | 0 | 187 |
| Method (constructor সহ) | 177 | 176 | 1 | 0 | 177 |
| **সব মিলিয়ে** | **364** | **256** | **108** | **0** | **364** |

গোনা যাচাই: `b.java`-তে field declaration line 8-194-এ 187টা, method declaration 177টা; `b.javap.txt`-তেও field 187টা, method 177টা — দুই জায়গায় মিলেছে।
কোনো field/method পুরোপুরি অজানা থাকেনি; যেগুলা শুধু অস্থায়ী হিসাবের (scratch) সেগুলা অনুমান label-এ আছে — কোন method-এ কী হিসাবের জন্য ব্যবহৃত হয় তা লেখা আছে, কিন্তু তার বাইরে স্থায়ী অর্থ নেই।

## পড়ার নিয়ম (নাম লুকানো code)

- একই নামের অনেক field আছে, type দিয়ে আলাদা হয়। যেমন `byte[] a` = entity হিসাবের array, `short[] a` = record offset, `int a` = loop counter, `f a` = মূল game। CFR decompile-এ সবই `this.a` দেখায়; কোনটা কোনটা তা type/context আর javap descriptor (`a:[B`, `a:[S`, `a:I`, `a:Lf;`) দিয়ে বোঝা হয়েছে।
- `byte[] a`-র ভেতরে offset+slot দিয়ে হিসাব: villager slot 1-50 player, 51-100 enemy (যেমন task = `a[2828+v]`, HP = `a[1919+v]`, mood = `a[505+v]`); building slot 1-60 (type = `a[8749+slot]`); animal 0-21 (`a[9359+animal]` থেকে); resource node 0-49 (`a[9733+node]` থেকে)।
- `byte[] b` = `/a` data blob, `short[] a[record]` = ওই record-এর শুরু। যেমন task-এর নিয়ম record 26-52, building record 138।
- `int u` = বর্তমান tribe (0 player, 1 enemy), `int v` = বর্তমান entity slot। বেশিরভাগ method এই দুইটা ধরে কাজ করে, parameter-এ slot আসে না।
- প্রতি tick-এ `f` class ডাকে: `b.g()` (building), `b.e()` (villager), `b.h()` (animal), `b.i()` (node/event/win-lose)।

## Field গুলা (187টা)

| # | Field | Line | javap descriptor | ব্যবহার (বার / method) | কাজ (সরল বাংলা) | Label |
|---|---|---|---|---|---|---|
| 1 | `f a;` | 8 | `a:Lf;` | 586 / 107 | মূল game class f-এর reference; পর্দা, input, save, message সব এর মাধ্যমে | প্রমাণিত |
| 2 | `byte[] a;` | 9 | `a:[B` | 3036 / 152 | সব entity-র হিসাবের বড় byte array: villager (offset+slot 1-100), building (8383+), animal (9359+), resource node (9733+) | প্রমাণিত |
| 3 | `byte[][][] a;` | 10 | `a:[[[B` | 18 / 3 | villager-দের path: [0]=x ধাপ, [1]=y ধাপ, প্রতি villager সর্বোচ্চ 80 step | প্রমাণিত |
| 4 | `byte[][][] b;` | 11 | `b:[[[B` | 6 / 2 | animal-দের path: [0]=x, [1]=y, প্রতি animal সর্বোচ্চ 5 step | প্রমাণিত |
| 5 | `short[][] a;` | 12 | `a:[[S` | 82 / 31 | প্রতি tribe-এর stock হিসাব short[tribe][index]; chief pointer [0][17], mating cooldown [tribe][18] | প্রমাণিত |
| 6 | `byte[] b;` | 13 | `b:[B` | 686 / 117 | /a data file-এর record গুলার byte blob; this.b[short[] a[record]+...] দিয়ে পড়া হয় | প্রমাণিত |
| 7 | `short[] a;` | 14 | `a:[S` | 668 / 118 | /a record গুলার offset table: a[record নম্বর] = blob-এ শুরু | প্রমাণিত |
| 8 | `short[] b;` | 15 | `b:[S` | 92 / 32 | pd0-র short table blob: দূরত্ব, projectile গতি, সময় gate ইত্যাদি | প্রমাণিত |
| 9 | `short[] c;` | 16 | `c:[S` | 9 / 5 | pd0 short table গুলার offset: c[1]=দূরত্ব, c[2]=message সময়, c[3]=গতি, c[4]=সময় gate | প্রমাণিত |
| 10 | `byte[][][] c;` | 17 | `c:[[[B` | 4 / 2 | spatial hash-এর head: [category 0-4][cell y][cell x] | প্রমাণিত |
| 11 | `byte[][] a;` | 18 | `a:[[B` | 2 / 2 | spatial hash-এর next pointer: [category][entity index] | প্রমাণিত |
| 12 | `byte[][] b;` | 19 | `b:[[B` | 121 / 62 | map-এর occupancy grid [y][x]: 0 ফাঁকা, 1-100 villager, ঋণাত্মক building/trap/node ইত্যাদি | প্রমাণিত |
| 13 | `byte a;` | 20 | `a:B` | 13 / 2 | pathfinding-এ direction octant (0-7) | প্রমাণিত |
| 14 | `byte b;` | 21 | `b:B` | 14 / 1 | wall-follow-এ বর্তমান direction | প্রমাণিত |
| 15 | `byte c;` | 22 | `c:B` | 19 / 4 | pathfinding-এ obstacle segment সংখ্যা | প্রমাণিত |
| 16 | `byte[] c;` | 23 | `c:[B` | 14 / 2 | pathfinding-এ বড় ধাপ আর ছোট ধাপের সংখ্যা c[0],c[1] | প্রমাণিত |
| 17 | `byte[] d;` | 24 | `d:[B` | 36 / 3 | pathfinding scratch: 3 candidate path-এর বর্তমান x,y | প্রমাণিত |
| 18 | `byte[] e;` | 25 | `e:[B` | 11 / 5 | 3 candidate path-এর blocked খরচ / segment index | প্রমাণিত |
| 19 | `byte[] f;` | 26 | `f:[B` | 38 / 7 | 3 candidate path-এর length | প্রমাণিত |
| 20 | `byte[][][] d;` | 27 | `d:[[[B` | 38 / 7 | 3 candidate path-এর ধাপ: [path][0=x,1=y][step] | প্রমাণিত |
| 21 | `byte[] g;` | 28 | `g:[B` | 85 / 6 | candidate path-এর ক্রম g[0]=সেরা, g[1],g[2]=বাকি দুইটা | প্রমাণিত |
| 22 | `byte[][][] e;` | 29 | `e:[[[B` | 41 / 6 | obstacle segment-এর শুরু/শেষ: [0/1][0=x,1=y,2=step][segment] | প্রমাণিত |
| 23 | `byte[] h;` | 30 | `h:[B` | 4 / 3 | obstacle চিহ্ন বসানোর আগে grid-এর আসল মান save রাখে | প্রমাণিত |
| 24 | `byte d;` | 31 | `d:B` | 5 / 1 | pathfinding scratch: আগের tile বাধা ছিল কিনা (0/1) | প্রমাণিত |
| 25 | `byte e;` | 32 | `e:B` | 3 / 1 | pathfinding scratch: বর্তমান tile বাধা কিনা (0/1) | প্রমাণিত |
| 26 | `byte[][] c;` | 33 | `c:[[B` | 59 / 7 | mating জোড়ার তালিকা [0=ছেলে,1=মেয়ে,2/3=hut জায়গা,4=অবস্থা,5=hut][10টা জোড়া] | প্রমাণিত |
| 27 | `int a;` | 34 | `a:I` | 173 / 13 | loop counter / scratch, অনেক method-এ ব্যবহৃত | অনুমান |
| 28 | `int b;` | 35 | `b:I` | 35 / 5 | pathfinding scratch: সেরা খরচ / candidate index | অনুমান |
| 29 | `int c;` | 36 | `c:I` | 7 / 2 | pathfinding loop counter | অনুমান |
| 30 | `int d;` | 37 | `d:I` | 11 / 1 | waypoint সংখ্যা (a(4int)-এর ফল) | প্রমাণিত |
| 31 | `int e;` | 38 | `e:I` | 66 / 3 | pathfinding loop / candidate index | অনুমান |
| 32 | `int f;` | 39 | `f:I` | 10 / 2 | pathfinding scratch: wall-follow দিক (+1/-1) | অনুমান |
| 33 | `int g;` | 40 | `g:I` | 17 / 3 | pathfinding scratch: candidate path index | অনুমান |
| 34 | `int h;` | 41 | `h:I` | 26 / 2 | pathfinding scratch: candidate path index (f/a(boolean)) | অনুমান |
| 35 | `byte f;` | 42 | `f:B` | 42 / 17 | scripted event-এর ধাপ index; 50 যোগ হলে event শেষ ধরা হয় | প্রমাণিত |
| 36 | `byte g;` | 43 | `g:B` | 17 / 3 | tutorial hint-এর ধাপ index; av()-তে wave-এ মেয়েদের বাদ দেওয়ার flag-ও | প্রমাণিত |
| 37 | `int i;` | 44 | `i:I` | 9 / 2 | path-এর সর্বোচ্চ length (villager 80, animal 5) | প্রমাণিত |
| 38 | `boolean[] a;` | 45 | `a:[Z` | 19 / 8 | pathfinding flag: [0],[1]=ঘুরপথ মিলেছে কিনা, [2]=path ঠিক আছে কিনা | প্রমাণিত |
| 39 | `int j;` | 46 | `j:I` | 43 / 3 | pathfinding loop counter | অনুমান |
| 40 | `int k;` | 47 | `k:I` | 3 / 1 | pathfinding scratch: দূরত্বের হিসাব | অনুমান |
| 41 | `int l;` | 48 | `l:I` | 5 / 2 | pathfinding scratch: সেরা দূরত্ব | অনুমান |
| 42 | `int m;` | 49 | `m:I` | 13 / 3 | pathfinding scratch: সেরা point-এর index, -1 = নেই | প্রমাণিত |
| 43 | `int n;` | 50 | `n:I` | 2 / 1 | pathfinding scratch: দেখার মতো point সংখ্যা | অনুমান |
| 44 | `byte[][] d;` | 51 | `d:[[B` | 12 / 2 | waypoint তালিকা: [0]=x, [1]=y | প্রমাণিত |
| 45 | `byte h;` | 52 | `h:B` | 2 / 1 | waypoint সংখ্যা (b(4int)-এ) | প্রমাণিত |
| 46 | `byte i;` | 53 | `i:B` | 6 / 1 | মোট path length (b(4int)-এ) | প্রমাণিত |
| 47 | `byte j;` | 54 | `j:B` | 8 / 1 | waypoint loop counter | অনুমান |
| 48 | `byte k;` | 55 | `k:B` | 7 / 2 | click করা জিনিসের type-এর copy (k[0]) | অনুমান |
| 49 | `byte l;` | 56 | `l:B` | 5 / 3 | click-এর ফল code: -1 কিছু না, নাহলে action নম্বর | প্রমাণিত |
| 50 | `byte m;` | 57 | `m:B` | 30 / 5 | কোন task বসবে তার নম্বর (click থেকে ঠিক হয়) | প্রমাণিত |
| 51 | `int o;` | 58 | `o:I` | 5 / 1 | building entry খোঁজায় সেরা index | অনুমান |
| 52 | `int p;` | 59 | `p:I` | 3 / 1 | building entry খোঁজায় সেরা দূরত্ব | অনুমান |
| 53 | `int q;` | 60 | `q:I` | 10 / 1 | scratch x / target x | অনুমান |
| 54 | `int r;` | 61 | `r:I` | 7 / 1 | scratch y / target y | অনুমান |
| 55 | `byte n;` | 62 | `n:B` | 13 / 2 | রোগ ছড়ানোয় dx scratch; q()-তে target range | অনুমান |
| 56 | `byte o;` | 63 | `o:B` | 5 / 1 | রোগ ছড়ানোয় dy scratch | অনুমান |
| 57 | `byte p;` | 64 | `p:B` | 16 / 2 | রোগ ছড়ানোয় পাশের tile-এর occupant; q()-তে range হিসাব | অনুমান |
| 58 | `int s;` | 65 | `s:I` | 9 / 1 | building occupant list ঘোরার scratch | অনুমান |
| 59 | `int t;` | 66 | `t:I` | 5 / 1 | building occupant list ঘোরার scratch | অনুমান |
| 60 | `byte q;` | 67 | `q:B` | 11 / 2 | target-এর x scratch (d(int)/a(3int)) | অনুমান |
| 61 | `byte r;` | 68 | `r:B` | 11 / 2 | target-এর y scratch (d(int)/a(3int)) | অনুমান |
| 62 | `short[] d;` | 69 | `d:[S` | 18 / 6 | 6টা warning message-এর cooldown timer (ax/a(byte,2int)) | প্রমাণিত |
| 63 | `int u;` | 70 | `u:I` | 245 / 61 | বর্তমান tribe: 0 = player, 1 = enemy | প্রমাণিত |
| 64 | `int v;` | 71 | `v:I` | 2415 / 121 | বর্তমান entity slot: villager/animal/building, context অনুযায়ী | প্রমাণিত |
| 65 | `int w;` | 72 | `w:I` | 163 / 15 | scratch: loop, building occupant, animal species ইত্যাদি | অনুমান |
| 66 | `int x;` | 73 | `x:I` | 142 / 16 | scratch: random সংখ্যা, loop, wave আকার ইত্যাদি | অনুমান |
| 67 | `int y;` | 74 | `y:I` | 53 / 7 | scratch: target priority/type, random ইত্যাদি | অনুমান |
| 68 | `int z;` | 75 | `z:I` | 40 / 16 | target পর্যন্ত দূরত্ব×10+direction; scratch হিসাবেও ব্যবহৃত | প্রমাণিত |
| 69 | `int A;` | 76 | `A:I` | 32 / 9 | scratch: target y, উৎপাদনের পরিমাণ, loop ইত্যাদি | অনুমান |
| 70 | `int B;` | 77 | `B:I` | 29 / 17 | বর্তমান task-এর range সীমা; scratch হিসাবেও ব্যবহৃত | প্রমাণিত |
| 71 | `int C;` | 78 | `C:I` | 48 / 10 | scratch: x, occupant সংখ্যা ইত্যাদি | অনুমান |
| 72 | `int D;` | 79 | `D:I` | 28 / 5 | scratch: y, target slot ইত্যাদি | অনুমান |
| 73 | `int E;` | 80 | `E:I` | 6 / 3 | হাঁটার অবস্থা: 0 স্বাভাবিক, 1 swap হলো, 2 swap ব্যর্থ | প্রমাণিত |
| 74 | `int F;` | 81 | `F:I` | 9 / 4 | scripted event-এর সময় / দক্ষ সৈন্যের সংখ্যা / target slot | অনুমান |
| 75 | `boolean a;` | 82 | `a:Z` | 6 / 5 | flag: target-এর দিকে এগোনো যাবে কিনা (H/p/r/k) | অনুমান |
| 76 | `boolean b;` | 83 | `b:Z` | 6 / 5 | flag: path আবার হিসাব করতে হবে কিনা (e/p/r/k) | অনুমান |
| 77 | `boolean c;` | 84 | `c:Z` | 4 / 1 | order-এর ধরন flag: click target আগের category-র কিনা (t) | অনুমান |
| 78 | `int G;` | 85 | `G:I` | 5 / 2 | শত্রুর বাড়ির এলাকার rect record offset (at-তে ব্যবহৃত) | প্রমাণিত |
| 79 | `int H;` | 86 | `H:I` | 30 / 2 | বর্তমান task নম্বর animation বাছার জন্য (i/b(int)) | প্রমাণিত |
| 80 | `boolean d;` | 87 | `d:Z` | 5 / 2 | flag: task progress পূর্ণ, cycle শেষ করতে হবে (v/y) | প্রমাণিত |
| 81 | `byte s;` | 88 | `s:B` | 4 / 1 | building capacity scratch (c(int)-এ ফাঁকা slot হিসাব) | অনুমান |
| 82 | `int I;` | 89 | `I:I` | 29 / 2 | skill সাজানোয় loop scratch (A/B) | অনুমান |
| 83 | `int J;` | 90 | `J:I` | 22 / 1 | skill সাজানোয় loop scratch (A) | অনুমান |
| 84 | `int K;` | 91 | `K:I` | 12 / 1 | skill সাজানোয় loop scratch (A) | অনুমান |
| 85 | `byte t;` | 92 | `t:B` | 4 / 1 | swap-এর অস্থায়ী মান (a(byte)) | অনুমান |
| 86 | `byte u;` | 93 | `u:B` | 15 / 1 | swap-এর সময় আসল v save রাখে | প্রমাণিত |
| 87 | `int L;` | 94 | `L:I` | 14 / 2 | হাঁটার animation ধাপ সংখ্যা (speed অনুযায়ী) | অনুমান |
| 88 | `byte[] i;` | 95 | `i:[B` | 8 / 1 | building slot occupancy map: কোন slot-এ কে আছে (G) | প্রমাণিত |
| 89 | `byte v;` | 96 | `v:B` | 18 / 2 | building-এর designated slot নম্বর / type scratch (G/f) | অনুমান |
| 90 | `byte w;` | 97 | `w:B` | 4 / 1 | building occupant সংখ্যা scratch (G) | অনুমান |
| 91 | `byte x;` | 98 | `x:B` | 9 / 1 | building slot loop scratch (G) | অনুমান |
| 92 | `int M;` | 99 | `M:I` | 8 / 1 | tower occupant loop scratch (b(byte)) | অনুমান |
| 93 | `byte y;` | 100 | `y:B` | 21 / 5 | target-এর priority (যত বড় তত আগে) | প্রমাণিত |
| 94 | `byte z;` | 101 | `z:B` | 19 / 7 | target-এর x | প্রমাণিত |
| 95 | `byte A;` | 102 | `A:B` | 19 / 7 | target-এর y | প্রমাণিত |
| 96 | `byte B;` | 103 | `B:B` | 63 / 4 | tile-এর occupant (villager/building নম্বর) | প্রমাণিত |
| 97 | `byte C;` | 104 | `C:B` | 11 / 2 | target পর্যন্ত দূরত্ব / spiral খোঁজার scratch | অনুমান |
| 98 | `byte D;` | 105 | `D:B` | 3 / 3 | আক্রমণকারীর slot (+101 হলে animal) scratch | অনুমান |
| 99 | `byte E;` | 106 | `E:B` | 7 / 3 | target-এর direction scratch | অনুমান |
| 100 | `byte F;` | 107 | `F:B` | 2 / 2 | target entity slot | প্রমাণিত |
| 101 | `int N;` | 108 | `N:I` | 93 / 7 | cutscene/event scratch: cast index, event type ইত্যাদি | অনুমান |
| 102 | `int O;` | 109 | `O:I` | 33 / 5 | cutscene cast সংখ্যা / group তালিকার সংখ্যা scratch | অনুমান |
| 103 | `int P;` | 110 | `P:I` | 13 / 2 | শত্রুর এলাকার rect offset / cast scratch | অনুমান |
| 104 | `int Q;` | 111 | `Q:I` | 3 / 1 | cast scratch | অনুমান |
| 105 | `byte[][] e;` | 112 | `e:[[B` | 25 / 6 | cutscene cast: [slot][0=villager,1=skill score], save করা field-ও এখানে | প্রমাণিত |
| 106 | `byte G;` | 113 | `G:B` | 11 / 2 | cast-এর মোট সংখ্যা (chief সহ) | প্রমাণিত |
| 107 | `byte H;` | 114 | `H:B` | 5 / 3 | chief building-এর ভেতরে আছে কিনা flag | অনুমান |
| 108 | `boolean e;` | 115 | `e:Z` | 5 / 1 | cast-এ shaman ঢুকেছে কিনা flag | অনুমান |
| 109 | `int R;` | 116 | `R:I` | 71 / 8 | scratch: loop, খরচের হিসাব, spell target ইত্যাদি | অনুমান |
| 110 | `int S;` | 117 | `S:I` | 48 / 6 | scratch: loop, খাওয়ার ভাগ ইত্যাদি | অনুমান |
| 111 | `boolean f;` | 118 | `f:Z` | 21 / 6 | flag: task cycle শেষ হয়েছে (i/j/k/ab) | প্রমাণিত |
| 112 | `int T;` | 119 | `T:I` | 8 / 1 | building requirement loop scratch | অনুমান |
| 113 | `boolean g;` | 120 | `g:Z` | 3 / 1 | flag: সব requirement মিলেছে কিনা | প্রমাণিত |
| 114 | `int U;` | 121 | `U:I` | 3 / 1 | stat বাড়ানোর scratch (বর্তমান মান) | অনুমান |
| 115 | `int V;` | 122 | `V:I` | 4 / 2 | repair-এ বাকি HP / খরচ scratch | অনুমান |
| 116 | `int W;` | 123 | `W:I` | 17 / 2 | খরচের building slot (W) | প্রমাণিত |
| 117 | `int X;` | 124 | `X:I` | 3 / 1 | weapon বাছায় loop শুরু scratch | অনুমান |
| 118 | `int Y;` | 125 | `Y:I` | 9 / 1 | weapon বাছায় loop scratch | অনুমান |
| 119 | `int Z;` | 126 | `Z:I` | 30 / 2 | nearest building খোঁজায় loop scratch | অনুমান |
| 120 | `int aa;` | 127 | `aa:I` | 4 / 1 | nearest building-এর সেরা দূরত্ব | অনুমান |
| 121 | `int ab;` | 128 | `ab:I` | 3 / 1 | nearest building দূরত্ব scratch | অনুমান |
| 122 | `int ac;` | 129 | `ac:I` | 7 / 1 | nearest building slot | প্রমাণিত |
| 123 | `boolean h;` | 130 | `h:Z` | 3 / 2 | flag: ওই type-এর building আছে কিনা | প্রমাণিত |
| 124 | `int ad;` | 131 | `ad:I` | 15 / 1 | mating সঙ্গীর slot | প্রমাণিত |
| 125 | `int ae;` | 132 | `ae:I` | 35 / 5 | mating hut slot / জোড়ার index scratch | প্রমাণিত |
| 126 | `int af;` | 133 | `af:I` | 7 / 1 | mating বাতিলের loop scratch | অনুমান |
| 127 | `byte I;` | 134 | `I:B` | 6 / 5 | scripted gate flag: 1/2/3 মানে বিশেষ অবস্থা, g/H/v-তে ব্যবহৃত | অনুমান |
| 128 | `int ag;` | 135 | `ag:I` | 6 / 1 | target scan-এ category loop scratch | অনুমান |
| 129 | `int ah;` | 136 | `ah:I` | 5 / 1 | spatial scan cell loop scratch | অনুমান |
| 130 | `int ai;` | 137 | `ai:I` | 5 / 1 | spatial scan cell loop scratch | অনুমান |
| 131 | `int aj;` | 138 | `aj:I` | 17 / 3 | target scan category scratch | অনুমান |
| 132 | `int ak;` | 139 | `ak:I` | 5 / 1 | spatial hash linked list ঘোরার scratch | অনুমান |
| 133 | `int al;` | 140 | `al:I` | 22 / 1 | target entity slot scratch | অনুমান |
| 134 | `int am;` | 141 | `am:I` | 4 / 1 | সেরা target-এর priority scratch | অনুমান |
| 135 | `int an;` | 142 | `an:I` | 4 / 3 | সেরা target-এর দূরত্ব scratch | অনুমান |
| 136 | `int ao;` | 143 | `ao:I` | 5 / 1 | spatial scan scratch | অনুমান |
| 137 | `int ap;` | 144 | `ap:I` | 3 / 1 | target x scratch | অনুমান |
| 138 | `int aq;` | 145 | `aq:I` | 3 / 1 | target y scratch | অনুমান |
| 139 | `int ar;` | 146 | `ar:I` | 4 / 1 | target dx scratch | অনুমান |
| 140 | `int as;` | 147 | `as:I` | 4 / 1 | target dy scratch | অনুমান |
| 141 | `int at;` | 148 | `at:I` | 2 / 2 | spatial scan cell সীমা scratch | অনুমান |
| 142 | `int au;` | 149 | `au:I` | 2 / 2 | spatial scan cell সীমা scratch | অনুমান |
| 143 | `int av;` | 150 | `av:I` | 2 / 2 | spatial scan cell সীমা scratch | অনুমান |
| 144 | `int aw;` | 151 | `aw:I` | 2 / 2 | spatial scan cell সীমা scratch | অনুমান |
| 145 | `int ax;` | 152 | `ax:I` | 11 / 2 | projectile-এর দূরত্ব (fixed-point) | প্রমাণিত |
| 146 | `int ay;` | 153 | `ay:I` | 17 / 2 | projectile/damage scratch: দূরত্ব ধাপ | অনুমান |
| 147 | `int az;` | 154 | `az:I` | 3 / 1 | projectile লক্ষ্য আন্দাজ scratch | অনুমান |
| 148 | `int aA;` | 155 | `aA:I` | 3 / 1 | projectile লক্ষ্য আন্দাজ scratch | অনুমান |
| 149 | `int aB;` | 156 | `aB:I` | 7 / 1 | target-এর হাঁটার গতি scratch | অনুমান |
| 150 | `int aC;` | 157 | `aC:I` | 6 / 1 | target-এর direction scratch | অনুমান |
| 151 | `int aD;` | 158 | `aD:I` | 4 / 1 | damage-এর ধরন scratch (1 villager, 101 animal) | অনুমান |
| 152 | `int aE;` | 159 | `aE:I` | 10 / 1 | target dx | প্রমাণিত |
| 153 | `int aF;` | 160 | `aF:I` | 10 / 1 | target dy | প্রমাণিত |
| 154 | `int aG;` | 161 | `aG:I` | 11 / 1 | projectile type (0-2) | প্রমাণিত |
| 155 | `int aH;` | 162 | `aH:I` | 22 / 1 | hut loop scratch (Z) | অনুমান |
| 156 | `int aI;` | 163 | `aI:I` | 10 / 1 | hut loop scratch (V) | অনুমান |
| 157 | `int aJ;` | 164 | `aJ:I` | 13 / 3 | random / HP বদলের পরিমাণ scratch | অনুমান |
| 158 | `byte[][] f;` | 165 | `f:[[B` | 15 / 6 | construction proxy তালিকা: [0]=building slot, [1]=কাজের হিসাব, 10টা | প্রমাণিত |
| 159 | `byte[][] g;` | 166 | `g:[[B` | 24 / 8 | upgrade/repair তালিকা: [0]=building, [1]=কাজ হয়েছে, [2]=কাজের লক্ষ্য, 20টা | প্রমাণিত |
| 160 | `int aK;` | 167 | `aK:I` | 31 / 5 | proxy/upgrade তালিকার loop scratch | অনুমান |
| 161 | `int aL;` | 168 | `aL:I` | 24 / 1 | recruit loop scratch (ae) | অনুমান |
| 162 | `int aM;` | 169 | `aM:I` | 70 / 6 | node loop scratch (i/aj/am/b(boolean)) | অনুমান |
| 163 | `byte J;` | 170 | `J:B` | 11 / 2 | tutorial hint ধাপের timer | প্রমাণিত |
| 164 | `byte K;` | 171 | `K:B` | 14 / 11 | লড়াই ছাড়া কত tick গেছে তার counter; 50 হলে শান্ত, music/call-এ ব্যবহৃত | প্রমাণিত |
| 165 | `byte L;` | 172 | `L:B` | 4 / 2 | scripted hint/event counter (i-তে বাড়ে) | অনুমান |
| 166 | `int aN;` | 173 | `aN:I` | 64 / 5 | armoury/sanctuary queue loop scratch | অনুমান |
| 167 | `int aO;` | 174 | `aO:I` | 78 / 5 | queue index scratch | অনুমান |
| 168 | `int aP;` | 175 | `aP:I` | 26 / 5 | queue loop scratch | অনুমান |
| 169 | `byte[] j;` | 176 | `j:[B` | 16 / 5 | শত্রু worker-দের ক্রম/পদ: j[slot-51] < M হলে worker, নাহলে সৈন্য | প্রমাণিত |
| 170 | `byte M;` | 177 | `M:B` | 12 / 4 | শত্রু worker সংখ্যা M (level অনুযায়ী) | প্রমাণিত |
| 171 | `byte N;` | 178 | `N:B` | 4 / 3 | wave-এর পথ বাছাই নম্বর | প্রমাণিত |
| 172 | `byte O;` | 179 | `O:B` | 12 / 5 | wave-এর waypoint ধাপ; -1 = wave নেই | প্রমাণিত |
| 173 | `byte P;` | 180 | `P:B` | 9 / 2 | শত্রুর পরের building বানানোর index; -1 = নেই | প্রমাণিত |
| 174 | `byte Q;` | 181 | `Q:B` | 14 / 9 | শত্রুর এলাকায় ঢোকা player villager-এর slot; -1 = কেউ নেই | প্রমাণিত |
| 175 | `byte R;` | 182 | `R:B` | 14 / 7 | trap/wave flag: q=2/4-তে 128, trap বসালে/ভাঙলে বদলায়, wave-এ মেয়ে বাদ flag 0x80 | অনুমান |
| 176 | `int aQ;` | 183 | `aQ:I` | 9 / 3 | পরের wave আসার tick | প্রমাণিত |
| 177 | `int aR;` | 184 | `aR:I` | 3 / 3 | wave শুরুর tick | প্রমাণিত |
| 178 | `int aS;` | 185 | `aS:I` | 17 / 2 | শত্রু AI loop scratch | অনুমান |
| 179 | `int aT;` | 186 | `aT:I` | 51 / 5 | শত্রু AI scratch: rect offset, building slot ইত্যাদি | অনুমান |
| 180 | `int aU;` | 187 | `aU:I` | 17 / 4 | wave-এ বাছা আক্রমণকারীর সংখ্যা scratch | অনুমান |
| 181 | `int aV;` | 188 | `aV:I` | 15 / 2 | fog বৃত্ত/আয়ত loop scratch | অনুমান |
| 182 | `int aW;` | 189 | `aW:I` | 10 / 1 | fog bitmask loop scratch | অনুমান |
| 183 | `int aX;` | 190 | `aX:I` | 5 / 1 | fog bitmask অংশ scratch | অনুমান |
| 184 | `int aY;` | 191 | `aY:I` | 3 / 1 | fog বৃত্তের সারির প্রস্থ scratch | অনুমান |
| 185 | `int[] a = new int[26];` | 192 | `a:[I` | 29 / 2 | bitmask table: a[n] = 2^n-1, fog-এ ব্যবহৃত | প্রমাণিত |
| 186 | `byte S;` | 193 | `S:B` | 2 / 2 | fog-এর কোন layer-এ লিখবে (0 explored, 1 visible) | অনুমান |
| 187 | `byte[] k;` | 194 | `k:[B` | 104 / 7 | click করা জিনিসের বর্ণনা: [0]=type, [1]=subtype, [2]=slot, [3]=tribe flag | প্রমাণিত |

## Method গুলা (177টা, constructor সহ)

| # | Method | Line | লাইন সংখ্যা | কাজ (সরল বাংলা) | Label |
|---|---|---|---|---|---|
| 1 | `public b()` | 196-223 | 28 | constructor: int[] a-তে 0,1,3,7,...2^25-1 bitmask table ভরে | প্রমাণিত |
| 2 | `final void a(f f2)` | 225-234 | 10 | f-এর reference নেয়, আর f-এর shared array গুলা (grid, entity, stock, data blob, record offset, pd0 short table/offset) নিজের field-এ বাঁধে | প্রমাণিত |
| 3 | `final void a()` | 236-283 | 48 | level শুরুর reset: scripted/tutorial/wave/trap state, cast, proxy/upgrade list, enemy order j[], unlock j(), enemy home rect offset G | প্রমাণিত |
| 4 | `private byte a(int n, int n2, int n3, int n4, int n5, int n6)` | 285-337 | 53 | এক segment-এর পুরো path বের করে villager (mode 0, সর্বোচ্চ 80 step) বা animal (mode 1, সর্বোচ্চ 5) path array-তে বসায়, path length ফেরত দেয় | প্রমাণিত |
| 5 | `private byte a(int n, int n2, int n3, int n4)` | 339-381 | 43 | মোটা waypoint path বের করে byte[][] d-তে বসায়, waypoint সংখ্যা ফেরত দেয় | প্রমাণিত |
| 6 | `private void d(int n)` | 383-404 | 22 | candidate path গুলার মধ্যে target-এর সবচেয়ে কাছের point খোঁজে (m, l) | প্রমাণিত |
| 7 | `private byte b(int n, int n2, int n3, int n4)` | 406-419 | 14 | waypoint ধরে ধরে পুরো path বানায়, মোট length ফেরত দেয়; q=3-তে 2-এর বেশি হলে 2 | প্রমাণিত |
| 8 | `private void o()` | 421-427 | 7 | বর্তমান villager-এর target পর্যন্ত path আবার হিসাব করে (808 = path length) | প্রমাণিত |
| 9 | `private void p()` | 433-466 | 34 | path আটকে গেলে/না পেলে stuck counter বাড়ায়, কাজ অনুযায়ী হাল ছাড়ে, কাছাকাছি random জায়গায় পাঠায় বা target-এ পৌঁছেছে ধরে নেয় | প্রমাণিত |
| 10 | `private void a(int n, int n2, int n3, int n4, int n5)` | 468-520 | 53 | সোজা লাইনের 3টা variant-এর মধ্যে সেরাটা বেছে obstacle segment গুলা চিহ্নিত করে | প্রমাণিত |
| 11 | `private void a(int n, int n2)` | 522-542 | 21 | dx,dy থেকে direction octant (byte a) আর বড়/ছোট ধাপের সংখ্যা c[0],c[1] বের করে | প্রমাণিত |
| 12 | `private void e(int n)` | 544-595 | 52 | 3টা সোজা-লাইন candidate path বানিয়ে প্রতিটার blocked খরচ হিসাব করে | প্রমাণিত |
| 13 | `private void f(int n)` | 597-669 | 73 | obstacle-এর দেয়াল ঘেঁষে দুই দিকে ঘুরে যাওয়ার path খোঁজে (সর্বোচ্চ 80 step) | প্রমাণিত |
| 14 | `private void a(boolean bl)` | 671-716 | 46 | ঘুরপথটা মূল path-এর সঙ্গে জোড়া দেয় (splice) | প্রমাণিত |
| 15 | `private byte a(int n, int n2, int n3)` | 718-743 | 26 | tile-এ হাঁটা যায় কিনা: 0 = যায়, 1 = বাধা (fog, building, নিজের লোকের সঙ্গে জায়গা বদল, trap, মাছের জায়গা ইত্যাদি শর্ত) | প্রমাণিত |
| 16 | `private void g(int n)` | 745-776 | 32 | target-এ পৌঁছালে order flag ঠিক করে, click-এর ফল অনুযায়ী task বসায় (h) বা জায়গায় থামে | প্রমাণিত |
| 17 | `private void h(int n)` | 778-809 | 32 | মনে-রাখা task/target বসায়, মাছ ধরার target ঠিক করে, building-এর ভেতরের জায়গা বেছে দেয় | প্রমাণিত |
| 18 | `private void a(int n, int n2, boolean bl)` | 811-837 | 27 | click করা tile দেখে কোন task হবে (byte m) আর ফল code (byte l) ঠিক করে; অস্ত্র অনুযায়ী দূর-আক্রমণ +5 | প্রমাণিত |
| 19 | `private void a(int n, byte by)` | 839-854 | 16 | villager-এর task বদলায়: progress reset, task range B, হাতের tool C() | প্রমাণিত |
| 20 | `private void b(int n, int n2)` | 856-875 | 20 | building-এর ঢোকার জায়গাগুলার মধ্যে সবচেয়ে কাছেরটা target করে | প্রমাণিত |
| 21 | `private void q()` | 877-922 | 46 | চলমান target-কে track করে: range-এর বাইরে গেলে path, tower থেকে আক্রমণ শেষ হলে বের হওয়া | প্রমাণিত |
| 22 | `private void r()` | 924-960 | 37 | target মরে গেলে/হারালে সামলায়, আক্রমণের animation শুরু করে p() দিয়ে, spell শেষে ap() | প্রমাণিত |
| 23 | `private void b(boolean bl)` | 962-980 | 19 | villager কোন tower/building-এর ভেতরে আছে খুঁজে target ঠিক করে | প্রমাণিত |
| 24 | `private int a(int n, int n2, int n3)` | 982-1008 | 27 | target পর্যন্ত দূরত্ব×10+direction ফেরত দেয় (25×25 table, দূরে হলে 200) | প্রমাণিত |
| 25 | `private static int b(int n, int n2, int n3)` | 1010-1018 | 9 | clamp: মান n2..n3-এর মধ্যে আটকে দেয় | প্রমাণিত |
| 26 | `final void b()` | 1020-1028 | 9 | call to arms-এর জন্য যোগ্য player villager-দের flag 0x60 বসায় | প্রমাণিত |
| 27 | `final void c()` | 1030-1039 | 10 | call flag মুছে idle villager-দের মনে-রাখা কাজে ফেরায় | প্রমাণিত |
| 28 | `final void d()` | 1041-1072 | 32 | fog visibility bitmask আবার বানায় (player villager, শত্রু আক্রমণকারী, building থেকে) | প্রমাণিত |
| 29 | `final void e()` | 1074-1136 | 63 | মূল world tick: দুই tribe-এর সব villager একে একে চালায় | প্রমাণিত |
| 30 | `private void s()` | 1138-1156 | 19 | tick-এর আনুষঙ্গিক কাজ: প্রতি 4 tick fog, call flag, নির্দিষ্ট সময়ে enemy stock উপহার, F reset | প্রমাণিত |
| 31 | `private boolean a()` | 1158-1213 | 56 | villager-এর periodic হিসাব: animation, thought, ক্ষুধা/ক্লান্তি q(), mood W(), hut খোঁজা V(), রোগ ছড়ানো Y()/X() | প্রমাণিত |
| 32 | `private void t()` | 1215-1257 | 43 | player-এর order চালায়; mood 10-এর নিচে refuse, পাল্টা-আক্রমণ শেষে ফেরা | প্রমাণিত |
| 33 | `private boolean b()` | 1259-1319 | 61 | নিজের সিদ্ধান্ত: জোড়া বাঁধা, ঘুম/খাওয়া/disco/চিকিৎসা, আগের কাজে ফেরা, idle ঘোরাঘুরি | প্রমাণিত |
| 34 | `private void u()` | 1321-1349 | 29 | path ধরে এক ধাপ এগোয়, জায়গা বদল (swap) আর building-এ ঢোকার tile সামলায় | প্রমাণিত |
| 35 | `private boolean c()` | 1351-1393 | 43 | path-এর পরের tile-এ যাওয়া যায় কিনা দেখে এগোয়, occupancy বসায় | প্রমাণিত |
| 36 | `private void v()` | 1395-1431 | 37 | animation/task progress tick: শেষ হলে d()/x()/e()/y() দিয়ে পরের ধাপ | প্রমাণিত |
| 37 | `private void w()` | 1433-1463 | 31 | animation frame-এর মুহূর্তের কাজ: melee আঘাত, projectile ছোড়া, score জমা, mating frame | প্রমাণিত |
| 38 | `private boolean d()` | 1465-1497 | 33 | বিশেষ animation state: মৃত্যু, chief hut-এর দিকে যাওয়া, trap-এর damage (106-108) | প্রমাণিত |
| 39 | `private void x()` | 1499-1568 | 70 | building থেকে বের করে map-এ বসায়, occupant list থেকে নাম কাটে | প্রমাণিত |
| 40 | `private boolean e()` | 1570-1594 | 25 | building-এ জায়গা থাকলে ঢোকায়, না থাকলে অন্য কাজ দেয় | প্রমাণিত |
| 41 | `private void y()` | 1596-1622 | 27 | task progress পূর্ণ হলে i() দিয়ে cycle শেষ করে, দরকারে আবার path | প্রমাণিত |
| 42 | `private void i(int n)` | 1624-1659 | 36 | task cycle শেষের কাজ বাছে: idle chat/ফুল, formation থেকে ফেরা, আক্রমণ/spell animation | প্রমাণিত |
| 43 | `private boolean f()` | 1661-1727 | 67 | building-এর ভেতরের বিশেষ অবস্থা: sanctuary রোগী, craft জমা, random সংখ্যা x | প্রমাণিত |
| 44 | `private boolean b(int n)` | 1729-1774 | 46 | বর্তমান task অনুযায়ী animation বাছে (table থেকে), মাছ ধরা/chat/idle সহ | প্রমাণিত |
| 45 | `private boolean g()` | 1776-1796 | 21 | পাশে chat করার সঙ্গী খোঁজে | প্রমাণিত |
| 46 | `private void z()` | 1798-1806 | 9 | chat সঙ্গীর animation মিলিয়ে দেয় | প্রমাণিত |
| 47 | `private boolean c(int n)` | 1808-1821 | 14 | building-এ ফাঁকা slot আছে কিনা (sanctuary-র বিশেষ শর্ত সহ) | প্রমাণিত |
| 48 | `final byte a(int n)` | 1823-1830 | 8 | building-এর occupant সংখ্যা আর ফাঁকা জায়গা এক byte-এ pack করে ফেরত দেয় | প্রমাণিত |
| 49 | `private boolean d(int n)` | 1832-1841 | 10 | building ঠিক আছে কিনা আর তার category task-এর সঙ্গে মেলে কিনা | প্রমাণিত |
| 50 | `private boolean a(byte by, boolean bl)` | 1843-1880 | 38 | কাজ থামানো যায় কিনা: formation/ঘুম থেকে ফেরা, বের হওয়ার animation -108 | প্রমাণিত |
| 51 | `private boolean h()` | 1882-1923 | 42 | scout-এর trap/রোগের জায়গা ধরা, লুকানোর animation -106/-107 | প্রমাণিত |
| 52 | `private void A()` | 1925-1974 | 50 | skill অনুযায়ী পছন্দের কাজের তালিকা সাজায়, range/sight সীমায় আটকায় | প্রমাণিত |
| 53 | `private void B()` | 1976-2006 | 31 | thought bubble বাছে: অবস্থা/ক্ষুধা/ক্লান্তি/mood অনুযায়ী | প্রমাণিত |
| 54 | `private void C()` | 2008-2021 | 14 | task অনুযায়ী হাতে কোন tool/item উঠবে ঠিক করে | প্রমাণিত |
| 55 | `private void a(byte by)` | 2023-2058 | 36 | দুই villager-এর জায়গা বদল করে দেয় (swap) | প্রমাণিত |
| 56 | `private void D()` | 2060-2095 | 36 | pixel ধরে হাঁটার ধাপ: tile বদল, building-এ ঢোকা F() | প্রমাণিত |
| 57 | `private void E()` | 2097-2117 | 21 | হাঁটার pixel offset table থেকে হিসাব করে | প্রমাণিত |
| 58 | `private void F()` | 2119-2165 | 47 | building-এর ভেতরে ঢোকায়: occupant list, slot G(), task/animation বসায় | প্রমাণিত |
| 59 | `private void G()` | 2167-2216 | 50 | building-এর কোন slot-এ বসবে ঠিক করে (slot 0 = দায়িত্বপ্রাপ্ত worker) | প্রমাণিত |
| 60 | `private void b(byte by)` | 2218-2233 | 16 | tower-এর sight/range guard-দের অনুযায়ী হিসাব করে | প্রমাণিত |
| 61 | `final boolean a(int n, int n2, int n3, int n4)` | 2235-2325 | 91 | spiral খুঁজে কাছের tile/entity বের করে; mode n অনুযায়ী কাজ বদলায় (0-9) | প্রমাণিত |
| 62 | `private void H()` | 2327-2395 | 69 | target পেলে আক্রমণ/জোগাড়/building/spell-এর কাজ শুরু করে, scripted trigger-ও দেখে | প্রমাণিত |
| 63 | `private void a(int n, int n2, byte by, int n3)` | 2397-2405 | 9 | animal-এর target বসায়, নাহলে পালাতে পাঠায় e(true) | প্রমাণিত |
| 64 | `private boolean c(byte by)` | 2407-2418 | 12 | gather node বর্তমান gather task-এর সঙ্গে মেলে কিনা | প্রমাণিত |
| 65 | `private void b(int n, int n2, int n3, int n4)` | 2420-2440 | 21 | নির্দিষ্ট জায়গায় ঢুকলে scripted event/cutscene চালু করে | প্রমাণিত |
| 66 | `private void b(int n, int n2, int n3)` | 2442-2459 | 18 | cutscene-এর cast list a.p বানায় | প্রমাণিত |
| 67 | `private void c(boolean bl)` | 2461-2514 | 54 | chief আর সেরা 3 জনকে (দরকারে shaman সহ) cutscene cast বাছে, অবস্থা save করে | প্রমাণিত |
| 68 | `private void c(int n, int n2)` | 2516-2528 | 13 | villager-এর field save করে cast-এর মান বসায় | প্রমাণিত |
| 69 | `final void f()` | 2530-2542 | 13 | cutscene শেষে cast villager-দের আগের অবস্থা ফিরিয়ে দেয় | প্রমাণিত |
| 70 | `private boolean i()` | 2544-2600 | 57 | task-এর কাজের cycle: progress, উৎপাদন J(), খাওয়া, শেষে k()/I() | প্রমাণিত |
| 71 | `private boolean j()` | 2602-2661 | 60 | cycle শেষের ফল: spell/চিকিৎসা, building HP, বোঝা, node কমা, রান্নায় cooked food +1 | প্রমাণিত |
| 72 | `private boolean k()` | 2663-2721 | 59 | task শেষের বিশেষ কাজ: আক্রমণে আবার path, craft, spell, অস্ত্র L(), mating, বাচ্চা ধরা, nursery | প্রমাণিত |
| 73 | `private void I()` | 2723-2750 | 28 | পরের task-এ যাওয়া (formation থেকে ফেরা, জমা দিয়ে idle ইত্যাদি) আর নতুন target N() | প্রমাণিত |
| 74 | `private void J()` | 2752-2777 | 26 | প্রতি cycle-এ উৎপাদন/খরচ হিসাব: skill আর chief bonus সহ বোঝা/stock-এ যোগ-বিয়োগ | প্রমাণিত |
| 75 | `private void K()` | 2779-2821 | 43 | spell চালায়: 94 heal, 95 defence, 96 love, 97 disease | প্রমাণিত |
| 76 | `private boolean a(int n, int n2)` | 2823-2838 | 16 | HP বাড়ায়/কমায় সীমার মধ্যে; বড় heal-এ রোগ সারে | প্রমাণিত |
| 77 | `private void c(byte by)` | 2840-2879 | 40 | ধরা বাচ্চাকে অন্য tribe-এর slot-এ সরিয়ে দেয় (tribe বদল) | প্রমাণিত |
| 78 | `private void j(int n)` | 2881-2898 | 18 | disco-তে সবার mood/ক্লান্তি বাড়ায়, অথবা sanctuary-তে সবাইকে heal করে | প্রমাণিত |
| 79 | `private boolean l()` | 2900-2909 | 10 | বর্তমান animation task-এর animation তালিকায় আছে কিনা | প্রমাণিত |
| 80 | `private boolean b(int n, int n2)` | 2911-2921 | 11 | building upgrade/উৎপাদনের শর্তগুলা যাচাই করে | প্রমাণিত |
| 81 | `private boolean a(byte by, byte by2, byte by3, byte by4)` | 2923-2938 | 16 | chance অনুযায়ী skill/stat বাড়ায় cap পর্যন্ত (max HP বিশেষ) | প্রমাণিত |
| 82 | `private boolean a(int n, boolean bl, int n2)` | 2940-3009 | 70 | material খরচ কেটে বোঝা/অস্ত্র/building-এর কাজ দেয় | প্রমাণিত |
| 83 | `private boolean b(int n, boolean bl, int n2)` | 3011-3059 | 49 | খরচ দেওয়ার মতো stock আছে কিনা; না থাকলে need icon/message | প্রমাণিত |
| 84 | `private void L()` | 3061-3074 | 14 | store থেকে skill অনুযায়ী অস্ত্র বেছে নেয় | প্রমাণিত |
| 85 | `private void M()` | 3076-3081 | 6 | call to arms: আগের task মনে রেখে task 83, formation জায়গা | প্রমাণিত |
| 86 | `private void N()` | 3083-3131 | 49 | task অনুযায়ী পরের target খোঁজে: idle ঘোরা, mating hut, নাহলে O() | প্রমাণিত |
| 87 | `private void O()` | 3133-3198 | 66 | spell/trap বসানো/building-এর target ঠিক করে | প্রমাণিত |
| 88 | `final boolean a(int n)` | 3200-3227 | 28 | type n-এর সবচেয়ে কাছের building খুঁজে target করে (store = 6 বিশেষ) | প্রমাণিত |
| 89 | `private boolean m()` | 3229-3280 | 52 | formation/call order চালায়: player rally, শত্রু এলাকায় ঢুকলে তাড়া | প্রমাণিত |
| 90 | `private boolean n()` | 3282-3340 | 59 | প্রয়োজনের সিদ্ধান্ত: আগে mating, তারপর ঘুম, খাওয়া, disco, চিকিৎসা | প্রমাণিত |
| 91 | `private boolean a(int n, byte by)` | 3342-3354 | 13 | type n building-এ যেতে পাঠায়, না থাকলে warning thought | প্রমাণিত |
| 92 | `private boolean a(boolean bl)` | 3356-3413 | 58 | সঙ্গী আর ফাঁকা hut খুঁজে জোড়া বাঁধা শুরু করে | প্রমাণিত |
| 93 | `private boolean o()` | 3415-3472 | 58 | mating-এর ধাপ এগোয়: hut-এ ঢোকা, task 111, জন্মের অবস্থা | প্রমাণিত |
| 94 | `private void d(int n, int n2)` | 3474-3496 | 23 | mating জোড়া বাতিল করে hut ফাঁকা করে | প্রমাণিত |
| 95 | `final void a(int n)` | 3498-3510 | 13 | hut n-এর mating বাতিল করে | প্রমাণিত |
| 96 | `private void k(int n)` | 3512-3526 | 15 | mating সঙ্গীকে idle/বের হওয়ার অবস্থায় ফেরায় | প্রমাণিত |
| 97 | `final byte b(int n)` | 3528-3545 | 18 | বয়স/অস্ত্র/লুকানো অনুযায়ী idle animation variant ফেরত দেয় | প্রমাণিত |
| 98 | `private void P()` | 3547-3549 | 3 | idle animation বসায় (8+variant) | প্রমাণিত |
| 99 | `private void Q()` | 3551-3557 | 7 | idle task বসায়: বড় হলে 69, বাচ্চা হলে 17 | প্রমাণিত |
| 100 | `private boolean p()` | 3559-3583 | 25 | spatial hash দিয়ে চারপাশে target খোঁজে, পেলে H() | প্রমাণিত |
| 101 | `private void a(byte by, byte by2, byte by3)` | 3585-3589 | 5 | এলাকা scan করে সঙ্গীদের সতর্ক করে (পাল্টা-আক্রমণ order 4) | প্রমাণিত |
| 102 | `private void b(byte by, byte by2, byte by3)` | 3591-3597 | 7 | spatial hash-এর কোন cell গুলা দেখতে হবে হিসাব করে | প্রমাণিত |
| 103 | `private void a(byte by, byte by2, byte by3, byte by4)` | 3599-3633 | 35 | hash cell গুলা scan করে সেরা target বাছে বা সঙ্গীদের সতর্ক করে | প্রমাণিত |
| 104 | `private void a(byte by, byte by2, int n, int n2)` | 3635-3691 | 57 | projectile ছোড়ার হিসাব: গতি, parabola, target-এর হাঁটা আন্দাজ | প্রমাণিত |
| 105 | `private void R()` | 3693-3713 | 21 | projectile এক ধাপ এগোয়, পৌঁছালে S() | প্রমাণিত |
| 106 | `private void S()` | 3715-3718 | 4 | projectile আঘাতের damage হিসাব করে resolver-এ পাঠায় | প্রমাণিত |
| 107 | `private void a(int n, int n2, int n3, byte by)` | 3720-3764 | 45 | মৃত্যু সামলায়: animal-এর yield, villager মৃত্যু/chief মরলে mood -25, type 85-এর কাজ | প্রমাণিত |
| 108 | `private void l(int n)` | 3766-3776 | 11 | animal সরিয়ে দেয়: tile ফাঁকা, বাড়ির সংখ্যা কমায় | প্রমাণিত |
| 109 | `private void m(int n)` | 3778-3789 | 12 | villager slot খালি করে: population কমায়, hut ছাড়ে | প্রমাণিত |
| 110 | `private void c(int n, int n2, int n3)` | 3791-3797 | 7 | melee আঘাত resolver-এ পাঠায়, আঘাত পাওয়ার animation 42 বসায় | প্রমাণিত |
| 111 | `private boolean a(int n, int n2, int n3, int n4, int n5, int n6, int n7, int n8)` | 3799-3875 | 77 | damage resolver: target type অনুযায়ী, chief bonus ×1.5, building-এ অর্ধেক, পাল্টা-আক্রমণ, মৃত্যু | প্রমাণিত |
| 112 | `private void T()` | 3877-3890 | 14 | পর্দায় থাকা projectile আঁকার ক্রমে বসায় (f-এর grid-এ) | অনুমান |
| 113 | `private void U()` | 3892-3908 | 17 | building-এর ভেতরে থাকা অবস্থায় task বদলালে interior animation/task ঠিক করে, বের হওয়ার task 59 | প্রমাণিত |
| 114 | `private void V()` | 3910-3925 | 16 | জায়গা আছে এমন hut বেছে দেয় (3434) | প্রমাণিত |
| 115 | `final void b(int n)` | 3927-3934 | 8 | hut-এর জায়গা ছেড়ে দেয় | প্রমাণিত |
| 116 | `private boolean q()` | 3936-3991 | 56 | বয়স বাড়ায়, HP curve, 12 বছরে বড় হওয়া, সুরক্ষা timer | প্রমাণিত |
| 117 | `private boolean r()` | 3993-4042 | 50 | ক্ষুধা/ক্লান্তি কমায়, 0 হলে HP কমে; সেরে ওঠা আর রোগের damage-ও এখানে | প্রমাণিত |
| 118 | `private boolean s()` | 4044-4057 | 14 | HP 0 হলে মৃত্যু; building-এর ভেতরে থাকলে 1 HP-তে বাঁচিয়ে রাখে কিনা দেখে | প্রমাণিত |
| 119 | `private void W()` | 4059-4066 | 8 | mood হিসাব করে: task, building bonus, ক্ষুধা/ক্লান্তি, hut না থাকা | প্রমাণিত |
| 120 | `private void X()` | 4068-4082 | 15 | রোগের incubation counter বাড়িয়ে সংক্রমিত flag বসায় | প্রমাণিত |
| 121 | `private void Y()` | 4084-4100 | 17 | পাশের tile-এর লোকদের রোগের সংস্পর্শে আনে (y দুই অক্ষেই ব্যবহৃত — original bug হতে পারে) | প্রমাণিত |
| 122 | `private void Z()` | 4105-4162 | 58 | hut-এ জন্ম: counter পূর্ণ হলে বাচ্চা; শত্রুর পর্দার বাইরে জন্মও এখানে | প্রমাণিত |
| 123 | `final void g()` | 4164-4231 | 68 | building tick: দুই tribe-এর সব building, message timer ax(), প্রতি 10 tick spatial hash n() | প্রমাণিত |
| 124 | `private void aa()` | 4233-4260 | 28 | building-এর occupant-দের একে একে ab() দিয়ে কাজ দেয় | প্রমাণিত |
| 125 | `private void ab()` | 4262-4324 | 63 | occupant-এর কাজ বসায় slot/building অবস্থা অনুযায়ী: cook, craft, construction, store | প্রমাণিত |
| 126 | `private void ac()` | 4326-4332 | 7 | building-এর occupant সংখ্যা আবার গোনে (8932) | প্রমাণিত |
| 127 | `private void ad()` | 4334-4349 | 16 | construction/upgrade/repair শেষ হলে building-কে আসল রূপ দেয় | প্রমাণিত |
| 128 | `final boolean a(byte by)` | 4351-4363 | 13 | construction proxy তালিকায় (byte[][] f, 10টা) নাম লেখে | প্রমাণিত |
| 129 | `final boolean b(byte by)` | 4365-4383 | 19 | upgrade/repair তালিকায় (byte[][] g, 20টা) নাম লেখে, hut হলে mating বাতিল | প্রমাণিত |
| 130 | `private void ae()` | 4385-4417 | 33 | construction-এর জন্য idle villager ডেকে আনে (task 77) | প্রমাণিত |
| 131 | `final void c(int n)` | 4419-4427 | 9 | construction proxy তালিকা থেকে নাম কাটে | প্রমাণিত |
| 132 | `private void d(boolean bl)` | 4429-4452 | 24 | store worker-এর animation/task 78/56 cycle চালায় | প্রমাণিত |
| 133 | `final void h()` | 4454-4498 | 45 | animal tick: spawn timer ধরে নতুন animal, প্রতিটার af() আর ah() | প্রমাণিত |
| 134 | `private void af()` | 4500-4548 | 49 | animal-এর সিদ্ধান্ত: target, আক্রমণ, পালানো | প্রমাণিত |
| 135 | `private void ag()` | 4550-4599 | 50 | animal-এর path বানিয়ে target/wander জায়গায় এগোয় | প্রমাণিত |
| 136 | `private void ah()` | 4601-4625 | 25 | animal-এর pixel হাঁটা আর tile বদল | প্রমাণিত |
| 137 | `private void ai()` | 4627-4637 | 11 | animal-এর idle/আক্রমণ animation বাছে | প্রমাণিত |
| 138 | `private void e(boolean bl)` | 4639-4650 | 12 | animal-এর ঘোরার target ঠিক করে: বাড়ির চারপাশে বা পালানোর দিকে | প্রমাণিত |
| 139 | `final void i()` | 4652-4699 | 48 | resource node আবার ভরে/কমে, রোগের জায়গা t(), scripted u()/v(), জিত-হার ak(), tutorial al(), সময়মতো hint | প্রমাণিত |
| 140 | `private void aj()` | 4701-4715 | 15 | node খালি হলে: লাশ থেকে হাড়, তারপর শেষ; জোগাড়কারীদের জানায় am() | প্রমাণিত |
| 141 | `private boolean t()` | 4717-4763 | 47 | রোগের জায়গা ছড়ায়, chief মরলে নতুন chief বাছার prompt | প্রমাণিত |
| 142 | `private boolean u()` | 4765-4786 | 22 | q=4-এর scripted event: fog খোলা, সময়মতো cutscene | প্রমাণিত |
| 143 | `private boolean v()` | 4788-4885 | 98 | scripted mission event type 3-9: spawn, raid, cutscene | প্রমাণিত |
| 144 | `private void ak()` | 4887-4913 | 27 | জিত-হার ঠিক করে record 279 flag অনুযায়ী; q=5/q=2-এর বিশেষ নিয়ম | প্রমাণিত |
| 145 | `private void al()` | 4915-4962 | 48 | tutorial hint-এর ধাপ চালায় (q<2) | প্রমাণিত |
| 146 | `private void a(int n, boolean bl)` | 4964-4979 | 16 | villager থামায়, চাইলে idle করে দেয় | প্রমাণিত |
| 147 | `final void j()` | 4981-4999 | 19 | level/সময় অনুযায়ী building unlock হিসাব করে (f.f) | প্রমাণিত |
| 148 | `final void k()` | 5001-5011 | 11 | লড়াই/call/wave অনুযায়ী music phase f.h বসায় | প্রমাণিত |
| 149 | `private void am()` | 5013-5032 | 20 | node খালি হওয়ার কথা জোগাড়কারীদের জানায় | প্রমাণিত |
| 150 | `private void an()` | 5038-5059 | 22 | gather target নষ্ট হলে নতুন node খোঁজে, নাহলে জমা/idle ঘোরা | প্রমাণিত |
| 151 | `private boolean b(boolean bl)` | 5061-5086 | 26 | task-এর সঙ্গে মেলা সবচেয়ে কাছের gather node খোঁজে | প্রমাণিত |
| 152 | `private int a(int n)` | 5088-5149 | 62 | armoury/sanctuary-র order queue চালায়: craft order আর spell order; n অপরিবর্তিত ফেরত | প্রমাণিত |
| 153 | `private void f(boolean bl)` | 5151-5188 | 38 | craft শেষ: অস্ত্র stock +1 বা trap বসানো, queue কমায় | প্রমাণিত |
| 154 | `private void ao()` | 5190-5212 | 23 | sanctuary-র spell queue থেকে entry কাটে | প্রমাণিত |
| 155 | `private void ap()` | 5214-5221 | 8 | spell শেষে shaman task 57-তে ফিরে আবার path করে | প্রমাণিত |
| 156 | `private void e(int n, int n2)` | 5223-5228 | 6 | spell queue-তে target মরে গেছে চিহ্নিত করে (-2) | প্রমাণিত |
| 157 | `private void aq()` | 5230-5309 | 80 | শত্রু AI-এর মূল: build ar(), সৈন্য as(), মাঝে মাঝে craft/spell order | প্রমাণিত |
| 158 | `private void n(int n)` | 5311-5315 | 5 | record-এর আয়তক্ষেত্রের মধ্যে random point target করে (v=0 dummy slot) | প্রমাণিত |
| 159 | `private void ar()` | 5317-5345 | 29 | শত্রুর build order: ভাঙলে repair, ধাপ কম হলে upgrade, নাহলে পরের building | প্রমাণিত |
| 160 | `private void as()` | 5347-5408 | 62 | শত্রুর সৈন্য ব্যবস্থা: অনুপ্রবেশকারী খোঁজা, worker-দের কাজ at(), wave timer, waypoint aw() | প্রমাণিত |
| 161 | `private void at()` | 5410-5454 | 45 | শত্রু worker/military-এর কাজ বসায়: training, rally, বাড়ির এলাকা | প্রমাণিত |
| 162 | `private void au()` | 5456-5469 | 14 | শত্রু সৈন্যকে rally point-এ ফেরায় | প্রমাণিত |
| 163 | `private void o(int n)` | 5471-5488 | 18 | store থেকে অস্ত্র নেওয়ার task দেয় (44+n বা নিজে বাছা 50) | প্রমাণিত |
| 164 | `private void av()` | 5490-5526 | 37 | wave চালু করে: আক্রমণকারী বাছে, কম পড়লে spawn, পথ বাছে | প্রমাণিত |
| 165 | `private void aw()` | 5528-5566 | 39 | wave-এর waypoint ধাপ এগোয় | প্রমাণিত |
| 166 | `final void a(int n, int n2, int n3, byte by, byte by2)` | 5568-5593 | 26 | নির্দিষ্ট জায়গায় n জন villager spawn করে অস্ত্রসহ (wave-এর বাড়তি সৈন্য) | প্রমাণিত |
| 167 | `final void l()` | 5595-5614 | 20 | সব building, villager আর animal মুছে ফেলে | প্রমাণিত |
| 168 | `final void m()` | 5616-5630 | 15 | শত্রু villager আর animal মুছে ফেলে | প্রমাণিত |
| 169 | `final void a(int n, int n2, int n3)` | 5632-5644 | 13 | fog-এ বৃত্ত আকারে জায়গা খুলে দেয় (radius n3) | প্রমাণিত |
| 170 | `final void a(int n, int n2, int n3, int n4)` | 5646-5657 | 12 | fog-এ আয়ত আকারে জায়গা খুলে দেয় | প্রমাণিত |
| 171 | `private void d(int n, int n2, int n3)` | 5659-5677 | 19 | fog bitmask-এর এক সারির অংশ OR করে বসায় | প্রমাণিত |
| 172 | `private void c(int n, int n2, int n3, int n4)` | 5679-5700 | 22 | tile-এ কী আছে শ্রেণি করে k[]-তে বসায় (type/slot/tribe) | প্রমাণিত |
| 173 | `private void e(int n, int n2, int n3)` | 5702-5711 | 10 | category table থেকে k[] ভরে | প্রমাণিত |
| 174 | `private byte a()` | 5713-5746 | 34 | building/animal click করলে কোন action হবে তার code ফেরত দেয় (-1 = কিছু না) | প্রমাণিত |
| 175 | `final void a(byte by, int n, int n2)` | 5748-5761 | 14 | warning message-এর gate: level আর cooldown মিললে f-কে দেখাতে বলে | প্রমাণিত |
| 176 | `private void ax()` | 5763-5779 | 17 | message cooldown timer গুলা এগোয়/reset করে | প্রমাণিত |
| 177 | `final void n()` | 5781-5802 | 22 | spatial hash আবার বানায়: byte[][][] c head আর byte[][] a next pointer | প্রমাণিত |

## সতর্কতা

- অনুমান label-এর scratch field গুলার exact অর্থ method ভেদে বদলায়; এক method-এর হিসাব অন্য method-এ ধরে রাখা যায় না।
- `T()` method-এর কাজ অনুমান: projectile আঁকার ক্রমে বসানো বলে মনে হয়, renderer (`f`) না পড়ে নিশ্চিত নয়।
- এই map শুধু class `b`; class `f` (পর্দা/input/save/map load) আলাদা part-এ আসবে।
