# Prehistoric Tribes — Main Game Code Map (পুরো কোড, অংশ ধরে ধরে)

> Zisan-এর কথা (30 Dec 2026): "এখন এই কোড টার প্রতিটা অংশ কোন টার কাজ কি তা হিসাবে ভাগ কর। একটা কোড ও বাদ দিবিনা।"
> এই file-এ original main game-এর প্রতিটা class, প্রতিটা field, প্রতিটা method আর প্রতিটা data file আছে — একটাও বাদ নেই।
> Source: decompiled `b.java`/`f.java`, javap `a`–`f`/`tribes`, original JAR (v0.0.20) unzipped data, আগের analysis।
> Label: **প্রমাণিত** = code-এ সরাসরি; **অনুমান** = ব্যবহার দেখে শক্ত অনুমান; **অজানা/UNKNOWN** = বোঝা যায়নি, বানানো হয়নি।
> সতর্কতা: decompiled `f.java` আর `f.javap.txt` একই build নয় (screen variant আলাদা); keitaro তথ্য 240×320 build-এর। যেখানে অমিল, ভেতরে লেখা আছে।
> Private personal/education project only — not open source, not commercial.

## Coverage ledger (সব মিলিয়ে)

| অংশ | Field | Method (constructor সহ) | Data file |
|---|---|---|---|
| class `b` (world logic: মানুষ, কাজ, শত্রু, জন্তু) | 187 | 177 | — |
| class `f` (screen, menu, আঁকা, save, গান) | 327 (javap-তে 325) | 181 আলাদা (182 entry) | — |
| class `a`,`c`,`d`,`e`,`tribes` | 64 | 40 | — |
| Data file (MANIFEST, pd0, pi0/pi8/pi9, ma, sa, a, l0–l2, icon, ভাষা 0–4-এর d0/s/t) | — | — | 27 |
| **মোট** | **578** | **398** | **27** |

JAR মোট 34 entry (7 class + 27 data)। `l3` এই JAR-এ নেই — splash ধারা 0→1→2→5, 3/4 কখনো চাওয়া হয় না।
ভাষা: 0=English, 1=Français, 2=Italiano, 3=Deutsch, 4=Español।

## কোন class কী করে (এক নজরে)

- `tribes` — MIDlet শুরু, splash ছবি, তারপর `f`-কে চালু করে।
- `f` — Canvas: game loop, key/touch, সব আঁকা, menu, HUD, save/load, গান।
- `b` — world logic: মানুষের সিদ্ধান্ত, 112 task, building, শত্রু AI, জন্তু, যুদ্ধ, জন্ম-মৃত্যু।
- `e` — loader: pd0/ma/sa/pi/a data পড়ে table বানায়।
- `c` — লেখা আঁকা: font glyph, word-wrap, scroll।
- `a` — ছোট helper (record/ছবি সংক্রান্ত)।
- `d` — ছোট helper।

---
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

---

# Prehistoric Tribes — ORIGINAL class `f` exhaustive code map (part 2)

> সহজ বাংলায়: `f` হলো মূল খেলার class — Canvas, game loop, input, আঁকা, menu, save/load, গান সব এখানে। নামগুলো obfuscated (a, b, c…), একই নামে অনেক field/method আছে; type/signature দিয়েই আলাদা করতে হবে।

## Sources ও সতর্কতা

- প্রধান: `analysis/decompiled/f.java` (CFR 0.152, 6,636 line)। সব line ref এই file-এর।
- যাচাই: `~/workspace/user/files/f.javap.txt` (35,032 line)। **দুটি একই build নয়** — `f.java` বড় screen variant (clip 396×490, `int bg` আর `final String[] a` আছে), javap variant-এ ওই 2 field নেই, আবার javap-তে 3টা ছোট method আছে যা CFR বাদ দিয়েছে। Static modifier-এও 5 field-এ অমিল (`Q,R,af,ag,aW`)। তাই দুটোর count আলাদা করে দেওয়া।
- আগের analysis: `analysis/*.md` আর `keitaro-tools/*.md` (শুধু text পড়া হয়েছে, কোনো script/code চালানো হয়নি)। keitaro-র line ref অন্য variant-এর (6,680 line), তাই এখানে ব্যবহার করা হয়নি; শুধু আচরণের ব্যাখ্যা মিলিয়ে দেখা হয়েছে।
- CFR ভুল: কিছু field initializer ভুল জায়গায়/ভুল type-এ বসানো (যেমন `byte[] l = 1;`, `Random a = new String[]{...}`, `boolean ac = 1000;`)। আসল শুরুর মান constructor/javap-তে। Signature-এ initializer থাকলে সেটা CFR-এর লেখা হিসেবেই রাখা হয়েছে।
- Label: **অনুমান** = pattern থেকে বোঝা, প্রমাণ নয়। **অজানা** = অর্থ বের করা যায়নি, বানানো হয়নি। বাকি বর্ণনা code পড়ে সরাসরি।
- Field ব্যবহারের হিসাব javap-এর field reference থেকে; একই নাম+type অন্য class-এর field মিশে থাকতে পারে, তাই সংখ্যাটা আনুমানিক।

## Coverage counts

- `f.java` field: **327** (line 30–356), সবগুলো নিচের table-এ। বর্ণনায় অজানা শব্দ আছে 32টায় (পুরোপুরি অজানা 11টা), অনুমান label আছে 36টায়।
- `f.java` method: **178** (constructor সহ, line 358–6627) + static initializer 1টা (6629–6635), সবগুলো নিচে।
- javap field: **325** + static initializer; javap method: **181** (constructor সহ)।
- মিলিয়ে মোট আলাদা method: **181** (178 CFR + 3 javap-only)। Field মিলিয়ে: 327 (CFR) যার 325 javap-তেও আছে।
- Method বর্ণনা: 178 CFR method + 1 static initializer + 3 javap-only = 182 entry (আলাদা method 181টা)। বর্ণনায় অনুমান label আছে 16টায়।

## Field তালিকা (সব)

| # | Signature (`f.java`) | Line | সহজ বাংলায় কাজ | ব্যবহার (javap ref, শীর্ষ method) |
|---|---|---|---|---|
| 1 | `static int a = -6;` | 30 | বাম softkey-র key code (-6)। | 3 ref; `keyPressed(int)`×2, `static {}`×1 |
| 2 | `static int b = -7;` | 31 | ডান softkey-র key code (-7)। | 3 ref; `keyPressed(int)`×2, `static {}`×1 |
| 3 | `boolean a;` | 32 | Cheat চালু আছে কিনা (অনুমান; key চাপে cheat দেখা হয়)। | 2 ref; `f(tribes)`×1, `keyPressed(int)`×1 |
| 4 | `tribes a;` | 33 | MIDlet object — Display, বেরোনো, platformRequest-এর জন্য। | 4 ref; `f(tribes)`×1, `b()`×1, `f()`×1 |
| 5 | `b a;` | 34 | World-logic object (villager/building/AI update)। | 130 ref; `d(int)`×25, `g()`×22, `e(int)`×22 |
| 6 | `c a;` | 35 | Text/language object (লেখা আঁকা)। | 26 ref; `c(int, int)`×4, `ao()`×4, `a(byte, int, int)`×3 |
| 7 | `boolean b;` | 36 | Main loop চলছে কিনা। | 4 ref; `run()`×3, `b()`×1 |
| 8 | `int c;` | 37 | Map-এর প্রস্থ (tile)। | 15 ref; `aq()`×3, `j()`×2, `run()`×1 |
| 9 | `int d;` | 38 | Map-এর উচ্চতা (tile)। | 4 ref; `h()`×4 |
| 10 | `int e;` | 39 | Tick counter, 8-এ ঘোরে; animation frame হিসাবেও ব্যবহৃত। | 23 ref; `c(int, int)`×7, `h()`×5, `w()`×4 |
| 11 | `int f;` | 40 | Animation counter, 120-তে ঘোরে। | 25 ref; `h()`×4, `q()`×4, `a(int, byte)`×3 |
| 12 | `int g;` | 41 | বাড়তে থাকা counter (ঠিক কাজ অজানা)। | 4 ref; `h()`×2, `ar()`×1, `ay()`×1 |
| 13 | `int h;` | 42 | সময় counter; 100 পেরোলে পুরনো চিহ্ন পরিষ্কার (অনুমান)। | 10 ref; `j()`×5, `u()`×4, `aM()`×1 |
| 14 | `int i;` | 43 | এক tick-এর লক্ষ্য সময় (ms)। | 5 ref; `run()`×3, `h()`×2 |
| 15 | `int j;` | 44 | সাধারণ tick সময় (শুরু 120ms)। | 3 ref; `h()`×2, `f(tribes)`×1 |
| 16 | `int k;` | 45 | গতির ভাগফল `j/i` (animation ভাগে ব্যবহৃত)। | 4 ref; `d(int, int)`×2, `f(tribes)`×1, `h()`×1 |
| 17 | `boolean c;` | 46 | Fast mode কিনা (tick 50ms)। | 7 ref; `P()`×4, `h()`×1, `W()`×1 |
| 18 | `static byte a;` | 47 | ভাষার index (0–4)। | 1 ref; `ao()`×1 |
| 19 | `String a;` | 48 | অজানা — ব্যবহার প্রায় দেখা যায় না। | javap-এ ref নেই (variant অমিল/অন্য class থেকে ব্যবহার হতে পারে) |
| 20 | `boolean d;` | 49 | অজানা flag। | javap-এ ref নেই (variant অমিল/অন্য class থেকে ব্যবহার হতে পারে) |
| 21 | `byte b;` | 50 | Difficulty (0 সহজ/1 কঠিন, অনুমান)। | 6 ref; `at()`×3, `aD()`×1, `aP()`×1 |
| 22 | `byte c;` | 51 | Settings save-এর একটা মান (অজানা)। | 4 ref; `at()`×1, `aD()`×1, `d(int)`×1 |
| 23 | `byte d;` | 52 | Save-এর একটা মান (অজানা; load-এ difficulty-র copy হতে পারে)। | 4 ref; `d(int)`×2, `at()`×1, `e(int)`×1 |
| 24 | `int l;` | 53 | Settings-এর toggle মান (save হয়; ঠিক অর্থ অজানা)। | 8 ref; `as()`×3, `f(tribes)`×1, `a(byte, byte, byte)`×1 |
| 25 | `final String[] a;` | 54 | ভাষার code তালিকা en/fr/it/de/es — শুধু CFR-এ field; javap-এ এই field নেই (array বানিয়ে ফেলে দেওয়া)। | javap-এ ref নেই (variant অমিল/অন্য class থেকে ব্যবহার হতে পারে) |
| 26 | `byte[] a;` | 55 | Game data blob (file `a`-র 312 record একসঙ্গে)। | 282 ref; `aP()`×21, `c()`×13, `ao()`×13 |
| 27 | `short[] a;` | 56 | Blob-এর record শুরুর offset তালিকা (312টা)। | 266 ref; `c()`×13, `ao()`×13, `d(int)`×13 |
| 28 | `short[] b;` | 57 | Offset-এর 5 দলের তালিকা (570টা; entity field offset ইত্যাদি)। | 10 ref; `r()`×4, `a(int, int, int, int, byte)`×2, `y()`×2 |
| 29 | `short[] c;` | 58 | Offset দলের শুরুর জায়গা (5টা)। | javap-এ ref নেই (variant অমিল/অন্য class থেকে ব্যবহার হতে পারে) |
| 30 | `byte e;` | 59 | গানের volume (0 বা 4)। | 9 ref; `as()`×4, `al()`×1, `ao()`×1 |
| 31 | `static byte f;` | 60 | এখনকার গানের track নম্বর। | 4 ref; `aQ()`×4 |
| 32 | `static byte g;` | 61 | আগের গানের track নম্বর। | 2 ref; `aQ()`×2 |
| 33 | `byte[] b;` | 62 | গান বাছাইয়ের তালিকা (অবস্থা অনুযায়ী track, অনুমান)। | 1 ref; `aQ()`×1 |
| 34 | `a a;` | 63 | MIDI player object। | 13 ref; `aQ()`×4, `aR()`×4, `aS()`×3 |
| 35 | `byte h;` | 64 | গানের mood/phase (world logic থেকে আসে)। | 3 ref; `d(int)`×1, `e(int)`×1, `aQ()`×1 |
| 36 | `int m;` | 65 | শেষ key-র game action। | 14 ref; `keyPressed(int)`×7, `keyReleased(int)`×7 |
| 37 | `boolean e;` | 66 | উপর key ধরা আছে। | 6 ref; `i()`×1, `keyPressed(int)`×1, `keyReleased(int)`×1 |
| 38 | `boolean f;` | 67 | নিচ key ধরা আছে। | 6 ref; `i()`×1, `keyPressed(int)`×1, `keyReleased(int)`×1 |
| 39 | `boolean g;` | 68 | বাম key ধরা আছে। | 5 ref; `i()`×1, `keyPressed(int)`×1, `keyReleased(int)`×1 |
| 40 | `boolean h;` | 69 | ডান key ধরা আছে। | 5 ref; `i()`×1, `keyPressed(int)`×1, `keyReleased(int)`×1 |
| 41 | `boolean i;` | 70 | Fire চাপা হয়েছে (একবারের)। | 12 ref; `V()`×4, `ae()`×2, `ak()`×2 |
| 42 | `boolean j;` | 71 | Menu confirm-এর বাড়তি flag (অনুমান)। | 4 ref; `ak()`×2, `P()`×1, `Q()`×1 |
| 43 | `boolean k;` | 72 | Reset/পরিষ্কার করার flag। | 4 ref; `h()`×2, `W()`×1, `aM()`×1 |
| 44 | `byte i;` | 73 | সংখ্যা hotkey (0/1/3/7/9), -1 হলে নেই। | 14 ref; `keyPressed(int)`×5, `W()`×4, `h()`×2 |
| 45 | `static boolean l;` | 74 | বাম softkey চাপা হয়েছে। | 10 ref; `W()`×2, `ae()`×2, `ak()`×2 |
| 46 | `static boolean m;` | 75 | ডান softkey চাপা হয়েছে। | 8 ref; `W()`×2, `ae()`×2, `ak()`×2 |
| 47 | `byte j;` | 76 | Key ছাড়ার পরের হিসাব (অজানা)। | 6 ref; `h()`×2, `ae()`×2, `keyPressed(int)`×1 |
| 48 | `int n;` | 77 | Counter (menu/script-এ অস্থায়ী)। | 10 ref; `keyPressed(int)`×2, `d(byte)`×2, `ae()`×2 |
| 49 | `int o;` | 78 | Counter (tick-এর ধাপ, অনুমান)। | 10 ref; `h()`×6, `j()`×1, `b(int)`×1 |
| 50 | `int p;` | 79 | Counter (অজানা)। | 2 ref; `h()`×2 |
| 51 | `boolean n;` | 80 | Input আটকানো আছে কিনা। | 5 ref; `h()`×2, `keyPressed(int)`×1, `keyReleased(int)`×1 |
| 52 | `boolean o;` | 81 | Key প্রসেস হয়ে গেছে/আটকানো flag। | 6 ref; `h()`×3, `keyPressed(int)`×2, `keyReleased(int)`×1 |
| 53 | `boolean p;` | 82 | Key ছাড়া বাকি আছে flag। | 3 ref; `h()`×2, `keyReleased(int)`×1 |
| 54 | `byte k;` | 83 | বাছাই করা villager নম্বর (0 হলে নেই)। | 38 ref; `af()`×10, `ag()`×6, `q()`×2 |
| 55 | `byte l;` | 84 | Menu-তে দেখানো villager নম্বর। | 29 ref; `af()`×8, `y()`×4, `k(int)`×3 |
| 56 | `boolean q;` | 85 | Cursor-এর বিশেষ অবস্থা flag (অনুমান)। | 3 ref; `h()`×1, `c(int, int)`×1, `a(byte, byte)`×1 |
| 57 | `int q;` | 86 | অস্থায়ী মান (building নম্বর হিসাবেও ব্যবহৃত, অনুমান)। | 63 ref; `af()`×17, `ac()`×9, `ab()`×8 |
| 58 | `int r;` | 87 | অস্থায়ী মান (অজানা)। | 9 ref; `X()`×6, `c(int, int)`×3 |
| 59 | `int s;` | 88 | অস্থায়ী মান (অজানা)। | 31 ref; `c(int, int)`×12, `X()`×6, `af()`×5 |
| 60 | `int t;` | 89 | অস্থায়ী মান (অজানা)। | 5 ref; `c(int, int)`×3, `X()`×2 |
| 61 | `int u;` | 90 | অস্থায়ী মান (অজানা)। | 5 ref; `c(int, int)`×3, `X()`×2 |
| 62 | `boolean r;` | 91 | বসানোর জায়গা বৈধ কিনা। | 7 ref; `c(int, int)`×6, `X()`×1 |
| 63 | `int v;` | 92 | Mode: 0 menu, 1 খেলা; menu-তে লেখার id হিসাবেও ব্যবহৃত। | 51 ref; `ar()`×11, `a(byte, int, int)`×5, `aq()`×3 |
| 64 | `int w;` | 93 | অস্থায়ী মান (অজানা)। | 4 ref; `a(byte, int, int)`×3, `f(tribes)`×1 |
| 65 | `int x;` | 94 | আগের mode মনে রাখা। | 2 ref; `N()`×1, `al()`×1 |
| 66 | `int y;` | 95 | Cursor-এর x (screen-এর ভেতরে tile)। | 17 ref; `c()`×5, `ae()`×4, `a(byte, int, int)`×3 |
| 67 | `int z;` | 96 | আগের cursor x মনে রাখা। | 7 ref; `c()`×5, `a(byte, int, int)`×1, `A()`×1 |
| 68 | `byte m;` | 97 | Menu-র উপ-অবস্থা/ধাপ। | 21 ref; `aq()`×7, `ao()`×4, `h()`×3 |
| 69 | `byte n;` | 98 | Fire তাড়াতাড়ি চাপার গোনা (double-click)। | 12 ref; `X()`×12 |
| 70 | `byte o;` | 99 | অজানা ছোট মান। | 4 ref; `j()`×1, `d(int, int)`×1, `b(int)`×1 |
| 71 | `boolean s;` | 100 | Script/tutorial mode কিনা (fog/UI আচরণ বদলায়)। | 18 ref; `u()`×3, `U()`×3, `paint(Graphics)`×1 |
| 72 | `byte p;` | 101 | Difficulty-র copy (save হয়, অনুমান)। | 9 ref; `d(int)`×2, `e(int)`×2, `U()`×1 |
| 73 | `byte q;` | 102 | Level/map নম্বর (0–6 campaign, 7+ custom)। | 78 ref; `aq()`×11, `aP()`×9, `am()`×6 |
| 74 | `byte r;` | 103 | Unlock হওয়া সর্বোচ্চ level। | 9 ref; `aq()`×3, `d(int)`×2, `ao()`×1 |
| 75 | `byte s;` | 104 | Map-এর index/ধাপ (অনুমান)। | 13 ref; `aq()`×3, `aD()`×2, `f(tribes)`×1 |
| 76 | `byte t;` | 105 | Campaign অগ্রগতি (save হয়)। | 12 ref; `am()`×4, `e(int)`×2, `f(tribes)`×1 |
| 77 | `byte u;` | 106 | জয়/হার timer: 1 থেকে জয়, 50 থেকে হার গোনা শুরু। | 16 ref; `j()`×7, `U()`×2, `am()`×2 |
| 78 | `byte v;` | 107 | Load/save কোন কাজ হবে (0 load level,1 save,2 load save)। | 26 ref; `h()`×4, `j()`×2, `m()`×2 |
| 79 | `short a;` | 108 | অজানা। | 8 ref; `paint(Graphics)`×8 |
| 80 | `short b;` | 109 | অজানা। | 8 ref; `paint(Graphics)`×8 |
| 81 | `int A;` | 110 | Cursor-এর y (screen-এর ভেতরে tile)। | 9 ref; `a(boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean)`×5, `n()`×2, `paint(Graphics)`×1 |
| 82 | `int[][] a;` | 111 | Menu-র ভাসা ছবির জায়গা/গতি (অনুমান)। | 10 ref; `G()`×9, `run()`×1 |
| 83 | `byte w;` | 112 | খেলার UI mode: 0 সাধারণ,1 বাছাই,2 menu,3 বসানো,4 বিশেষ। | 60 ref; `V()`×6, `c(int, int)`×5, `h()`×4 |
| 84 | `byte x;` | 113 | আগের UI mode মনে রাখা। | 2 ref; `l(int)`×2 |
| 85 | `byte y;` | 114 | আগের cursor y মনে রাখা। | 57 ref; `Y()`×12, `q()`×4, `w()`×4 |
| 86 | `byte z;` | 115 | আগের cursor/camera মান মনে রাখা। | 10 ref; `W()`×2, `h()`×1, `an()`×1 |
| 87 | `byte A;` | 116 | Drag-select বাক্সের এক ধার (অনুমান)। | 65 ref; `Y()`×12, `a(boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean)`×8, `q()`×4 |
| 88 | `byte B;` | 117 | Drag-select-এর শুরু x। | 10 ref; `W()`×2, `h()`×1, `an()`×1 |
| 89 | `byte C;` | 118 | Drag-select-এর শুরু y। | 9 ref; `f(int, int)`×4, `Y()`×2, `W()`×1 |
| 90 | `byte D;` | 119 | Drag-select বাক্সের প্রস্থ (tile)। | 9 ref; `f(int, int)`×4, `Y()`×2, `W()`×1 |
| 91 | `int B;` | 120 | আগের cursor y / drag হিসাব। | 9 ref; `aF()`×3, `a()`×2, `h()`×1 |
| 92 | `int C;` | 121 | Cursor-এর মাঝের x সীমা। | 9 ref; `aF()`×3, `a()`×2, `h()`×1 |
| 93 | `int D;` | 122 | Cursor-এর মাঝের y সীমা। | 7 ref; `aF()`×2, `h()`×1, `a()`×1 |
| 94 | `int E;` | 123 | Drag বাক্সের উচ্চতা (tile)। | 7 ref; `aF()`×2, `h()`×1, `a()`×1 |
| 95 | `boolean t;` | 124 | Fire ধরে রাখা আছে। | 10 ref; `f(tribes)`×1, `h()`×1, `i()`×1 |
| 96 | `boolean u;` | 125 | Drag-select চলছে। | 12 ref; `aJ()`×2, `f(tribes)`×1, `h()`×1 |
| 97 | `byte E;` | 126 | Fire ছাড়ার পরের timer। | 11 ref; `h()`×4, `i()`×1, `keyPressed(int)`×1 |
| 98 | `int F;` | 127 | Fire ধরে রাখার গোনা। | 5 ref; `aE()`×4, `V()`×1 |
| 99 | `int G;` | 128 | Drag শুরুর x / অস্থায়ী। | 4 ref; `w()`×3, `aE()`×1 |
| 100 | `int H;` | 129 | Drag শুরুর y / অস্থায়ী। | 4 ref; `w()`×3, `aE()`×1 |
| 101 | `byte F;` | 130 | বাছাই করা group নম্বর (-1 হলে একক)। | 41 ref; `ag()`×6, `aH()`×6, `e(byte)`×3 |
| 102 | `byte G;` | 131 | Group নম্বর অস্থায়ী (7/9 hotkey)। | 12 ref; `aG()`×7, `aH()`×5 |
| 103 | `byte[][] a;` | 132 | Group তালিকা: প্রতি group-এ villager নম্বর (5×50)। | 46 ref; `aF()`×6, `aG()`×6, `ag()`×5 |
| 104 | `boolean v;` | 133 | Fire ছাড়া হয়েছে (click)। | 8 ref; `V()`×2, `f(tribes)`×1, `i()`×1 |
| 105 | `boolean w = false;` | 134 | সংখ্যা hotkey ধরে রাখা আছে। | 15 ref; `keyPressed(int)`×4, `keyReleased(int)`×4, `aL()`×2 |
| 106 | `int I;` | 135 | Camera-র x (map tile)। | 9 ref; `aL()`×4, `V()`×3, `aG()`×1 |
| 107 | `byte H;` | 136 | অস্থায়ী ছোট মান (অজানা)। | 13 ref; `aG()`×7, `aF()`×6 |
| 108 | `int J;` | 137 | আগের camera x মনে রাখা। | 5 ref; `aF()`×5 |
| 109 | `int K;` | 138 | Camera-র y (map tile)। | 5 ref; `aF()`×5 |
| 110 | `int L;` | 139 | Group-এ কতজন গোনা / অস্থায়ী। | 27 ref; `aG()`×15, `aF()`×6, `aH()`×6 |
| 111 | `int M;` | 140 | বাছাই করা দলের আকার। | 6 ref; `aF()`×3, `aH()`×3 |
| 112 | `byte I;` | 141 | আগের camera/cursor মান মনে রাখা। | 95 ref; `u()`×7, `Y()`×7, `v()`×6 |
| 113 | `byte J;` | 142 | আগের camera/cursor মান মনে রাখা। | 16 ref; `U()`×3, `W()`×2, `aO()`×2 |
| 114 | `byte K;` | 143 | আগের camera y মনে রাখা। | 111 ref; `a(boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean)`×12, `Y()`×8, `v()`×6 |
| 115 | `byte L;` | 144 | আগের camera y মনে রাখা। | 16 ref; `U()`×3, `W()`×2, `aO()`×2 |
| 116 | `int N;` | 145 | অস্থায়ী মান (অজানা)। | 45 ref; `a(int, byte, byte, int, int, byte)`×27, `a(int, byte)`×17, `a(int, byte, int)`×1 |
| 117 | `int O;` | 146 | Screen-এ দেখা tile প্রস্থ। | 8 ref; `a(int, byte)`×7, `a(int, byte, byte, int, int, byte)`×1 |
| 118 | `int P;` | 147 | Screen-এ দেখা tile উচ্চতা। | 7 ref; `a(int, byte, byte, int, int, byte)`×5, `a(int, byte)`×2 |
| 119 | `int Q;` | 148 | Drag বাক্স আঁকার x। | 6 ref; `w()`×6 |
| 120 | `int R;` | 149 | Drag বাক্স আঁকার y। | 6 ref; `w()`×6 |
| 121 | `int S;` | 150 | Sprite বসানোর x (অস্থায়ী)। | 4 ref; `G()`×2, `a(int, byte)`×1, `c(int, int)`×1 |
| 122 | `int T;` | 151 | Sprite বসানোর y (অস্থায়ী)। | 4 ref; `G()`×2, `a(int, byte)`×1, `c(int, int)`×1 |
| 123 | `int[] a;` | 152 | Buffer গুলোর প্রস্থ (অনুমান)। | 5 ref; `G()`×3, `paint(Graphics)`×2 |
| 124 | `int[] b;` | 153 | Buffer গুলোর উচ্চতা / UI layer উচ্চতা। | 6 ref; `paint(Graphics)`×2, `G()`×2, `a(boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean)`×2 |
| 125 | `int[] c;` | 154 | কোন কাজে কোন buffer (slot তালিকা)। | 10 ref; `a(boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean)`×8, `paint(Graphics)`×1, `m()`×1 |
| 126 | `int[] d;` | 155 | UI layer-এর y জায়গা তালিকা। | 6 ref; `paint(Graphics)`×2, `j(int)`×2, `M()`×1 |
| 127 | `byte[] c;` | 156 | অজানা byte তালিকা। | 33 ref; `O()`×7, `m()`×4, `n()`×4 |
| 128 | `byte[] d;` | 157 | অজানা byte তালিকা। | 3 ref; `a(boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean)`×3 |
| 129 | `static final Image[] a;` | 158 | Off-screen ছবি buffer (4টা)। | 15 ref; `paint(Graphics)`×3, `n()`×2, `D()`×2 |
| 130 | `static final Graphics[] a;` | 159 | ওই buffer গুলোর Graphics (4টা)। | 76 ref; `u()`×9, `D()`×8, `P()`×8 |
| 131 | `static byte M;` | 160 | মূল buffer-এর নম্বর (0)। | 23 ref; `P()`×8, `d(int, int)`×4, `R()`×3 |
| 132 | `byte N;` | 161 | এখন যে buffer-এ আঁকা হচ্ছে তার নম্বর। | 63 ref; `G()`×14, `D()`×8, `b(int, int, int)`×7 |
| 133 | `short c;` | 162 | Map প্রস্থের copy (96 পর্যন্ত)। | 21 ref; `aN()`×5, `u()`×2, `C()`×2 |
| 134 | `short d;` | 163 | Map উচ্চতার copy। | 24 ref; `E()`×4, `u()`×3, `aN()`×3 |
| 135 | `short e;` | 164 | Map-এর আসল প্রস্থ। | 5 ref; `aN()`×3, `f(tribes)`×1, `c()`×1 |
| 136 | `short f;` | 165 | Map-এর আসল উচ্চতা। | 5 ref; `aN()`×3, `f(tribes)`×1, `c()`×1 |
| 137 | `byte O;` | 166 | Sprite-এর অংশ সংখ্যা (অস্থায়ী)। | 19 ref; `n()`×5, `u()`×3, `g()`×2 |
| 138 | `byte P;` | 167 | Sprite-এর স্তর (অস্থায়ী)। | 22 ref; `n()`×6, `a(boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean)`×4, `g()`×2 |
| 139 | `byte[][] b;` | 168 | Map-এর tile ছবির নম্বর (সারি×কলাম)। | 8 ref; `aN()`×3, `u()`×2, `o()`×1 |
| 140 | `byte[][] c;` | 169 | Map-এ কে কোথায়: villager/building/object নম্বর বা ঋণাত্মক চিহ্ন। | 70 ref; `aN()`×11, `d(int)`×10, `u()`×6 |
| 141 | `int[][][] a;` | 170 | Fog/দেখা যাওয়ার bitfield (দুই পক্ষের)। | 6 ref; `a(int, int)`×2, `g()`×1, `aM()`×1 |
| 142 | `boolean[][] a;` | 171 | কোন tile আবার আঁকতে হবে তার চিহ্ন। | 4 ref; `o()`×2, `g()`×1, `c(int, int, int, int)`×1 |
| 143 | `short[][] a;` | 172 | দুই tribe-এর হিসাব: resource, জনসংখ্যা, building সংখ্যা ইত্যাদি (2×26)। | 66 ref; `a(int, byte, byte, int, int, byte)`×11, `m(int)`×8, `aa()`×6 |
| 144 | `byte[] e;` | 173 | সব entity-র হিসাব এক বড় array-তে (villager/building/animal/node)। | 692 ref; `a(byte, byte, byte, byte, byte)`×71, `d(int)`×43, `u()`×40 |
| 145 | `byte[][] d;` | 174 | Effect slot (40টা): ধরন, frame, জায়গা। | 28 ref; `r()`×20, `a(int, int, int, int)`×6, `g()`×1 |
| 146 | `boolean x;` | 175 | Sprite-এর বিশেষ রূপ flag (অনুমান)। | 3 ref; `a(int, int, int, int, byte)`×2, `a(int, byte, byte, int, int, byte)`×1 |
| 147 | `int[] e;` | 176 | রঙের তালিকা (HP bar ইত্যাদি)। | 3 ref; `g()`×1, `q()`×1, `u()`×1 |
| 148 | `byte[] f;` | 177 | Sprite অংশের flag তালিকা (অনুমান)। | 2 ref; `g()`×1, `ac()`×1 |
| 149 | `byte[] g;` | 178 | Sprite অংশের flag তালিকা (অনুমান)। | 13 ref; `a(int, byte)`×11, `f(tribes)`×1, `a(int, byte, byte, int, int, byte)`×1 |
| 150 | `byte[] h;` | 179 | Sprite অংশের flag তালিকা (অনুমান)। | 4 ref; `a(int, byte, byte, int, int, byte)`×2, `f(tribes)`×1, `a(int, byte)`×1 |
| 151 | `byte[] i;` | 180 | Cheat-এর চাপা key তালিকা (6টা)। | 5 ref; `a(int, byte, byte, int, int, byte)`×3, `f(tribes)`×1, `a(int, byte)`×1 |
| 152 | `byte[][] e;` | 181 | Building effect slot (30টা)। | 19 ref; `s()`×7, `a(int, int)`×4, `d(int)`×3 |
| 153 | `byte[][][] a;` | 182 | Building-এর worker/ঘরের তালিকা (অনুমান)। | 16 ref; `a(byte, int, int, int, int, boolean, int)`×3, `aa()`×2, `ae()`×2 |
| 154 | `byte[][] f;` | 183 | বিশেষ object (ধরন 20–22) তালিকা। | 19 ref; `d(int)`×8, `a(byte, int, int, int, int, boolean, int)`×5, `e(int)`×4 |
| 155 | `byte[][][] b;` | 184 | আদেশ/লক্ষ্যের তালিকা (দুই পক্ষের, অনুমান)। | 26 ref; `X()`×8, `v()`×5, `q()`×4 |
| 156 | `byte[][][] c;` | 185 | অজানা 3D তালিকা (script/save-এ ব্যবহৃত)। | 16 ref; `v()`×10, `d(int)`×2, `e(int)`×2 |
| 157 | `int U;` | 186 | অস্থায়ী গোনা। | 11 ref; `a(int, byte, byte, int, int, byte)`×10, `f(tribes)`×1 |
| 158 | `int V;` | 187 | অস্থায়ী মান (sprite রূপ)। | 6 ref; `a(int, byte, byte, int, int, byte)`×6 |
| 159 | `byte[][] g;` | 188 | Tile-এ থাকা villager-এর চিহ্ন (আঁকার জন্য)। | 6 ref; `u()`×4, `g()`×1, `aM()`×1 |
| 160 | `byte[][] h;` | 189 | অজানা 2D তালিকা (13×101)। | 2 ref; `g()`×1, `i(int)`×1 |
| 161 | `byte[][] i;` | 190 | অজানা 2D তালিকা (13×101)। | 2 ref; `g()`×1, `i(int)`×1 |
| 162 | `Image[][] a;` | 191 | Sprite ছবির pack: pi0, pi9, pi8। | 5 ref; `b(int, int, int)`×2, `b(Graphics, int, int, int)`×1, `d(int, int)`×1 |
| 163 | `short[][] b;` | 192 | pd0-র short table গুলো (11টা)। | 60 ref; `a(int, byte, byte, int, int, byte)`×8, `a(byte, int, int)`×8, `a(int, byte)`×6 |
| 164 | `byte[][] j;` | 193 | pd0-র byte table গুলো (25টা)। | 173 ref; `b(int, int, int)`×30, `q()`×24, `b(Graphics, int, int, int)`×21 |
| 165 | `int W;` | 194 | Minimap দেখানোর শুরু x। | 15 ref; `E()`×5, `c()`×4, `d(int, int)`×2 |
| 166 | `int X;` | 195 | Minimap দেখানোর শুরু y। | 15 ref; `E()`×5, `c()`×4, `d(int, int)`×2 |
| 167 | `static byte Q;` | 196 | Minimap প্রস্থ (38 tile); javap-এ static নয়। | 196 ref; `ao()`×35, `an()`×24, `G()`×21 |
| 168 | `static byte R;` | 197 | Minimap উচ্চতা (53 tile); javap-এ static নয়। | 40 ref; `ao()`×7, `an()`×5, `ar()`×5 |
| 169 | `int[][] b;` | 198 | রঙের palette (fog/minimap)। | 4 ref; `e(int, int)`×3, `g()`×1 |
| 170 | `int Y;` | 199 | Cursor-এর কাছের entity নম্বর। | 9 ref; `l(int)`×6, `ae()`×2, `B()`×1 |
| 171 | `byte S;` | 200 | এখনকার screen নম্বর (14 মূল menu ইত্যাদি)। | 4 ref; `an()`×2, `al()`×1, `aS()`×1 |
| 172 | `byte T;` | 201 | আগের screen নম্বর। | 14 ref; `am()`×4, `ar()`×3, `aD()`×2 |
| 173 | `byte U;` | 202 | তারও আগের screen নম্বর। | 12 ref; `an()`×3, `aq()`×3, `G()`×2 |
| 174 | `int Z;` | 203 | Menu-তে বাছাই করা item-এর index। | 57 ref; `ao()`×13, `aB()`×8, `aC()`×8 |
| 175 | `int aa;` | 204 | আগের menu বাছাই মনে রাখা। | 11 ref; `ao()`×5, `an()`×2, `aw()`×1 |
| 176 | `int ab;` | 205 | Menu item সংখ্যা। | 5 ref; `c(int, int, int)`×3, `aB()`×1, `aC()`×1 |
| 177 | `byte V;` | 206 | অস্থায়ী ছোট মান (অজানা)। | 10 ref; `G()`×2, `ao()`×2, `f(tribes)`×1 |
| 178 | `byte W;` | 207 | অস্থায়ী ছোট মান (অজানা)। | 23 ref; `V()`×9, `k()`×7, `c(int, int)`×3 |
| 179 | `byte X;` | 208 | Unlock অনুযায়ী screen-এর রূপ (অনুমান)। | 22 ref; `a(int, byte, byte, int, int, byte)`×20, `q()`×2 |
| 180 | `boolean y;` | 209 | খেলা শুরু/দেখানো হয়েছে কিনা। | 3 ref; `f()`×1, `a(int)`×1, `keyPressed(int)`×1 |
| 181 | `byte Y;` | 210 | অস্থায়ী ছোট মান (অজানা)। | 6 ref; `a(int, int, int, int, byte)`×3, `q()`×2, `p()`×1 |
| 182 | `int ac;` | 211 | কাছের entity-র দূরত্বের হিসাব। | 5 ref; `k()`×4, `f(tribes)`×1 |
| 183 | `boolean z;` | 212 | Repaint বাকি আছে কিনা। | 5 ref; `run()`×2, `b()`×1, `l()`×1 |
| 184 | `int ad;` | 213 | Scroll-এর x সরানো (pixel)। | 7 ref; `run()`×2, `paint(Graphics)`×2, `m()`×1 |
| 185 | `int ae;` | 214 | Scroll-এর y সরানো (pixel)। | 7 ref; `run()`×2, `paint(Graphics)`×2, `m()`×1 |
| 186 | `boolean A;` | 215 | পুরো দৃশ্য আবার আঁকতে হবে। | 15 ref; `n()`×3, `R()`×2, `aD()`×2 |
| 187 | `boolean B;` | 216 | বদলানো tile আবার আঁকতে হবে। | 4 ref; `n()`×2, `Y()`×1, `c(int, int, int, int)`×1 |
| 188 | `boolean C;` | 217 | নিচের অংশ আবার আঁকতে হবে। | 5 ref; `n()`×3, `V()`×1, `a(boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean)`×1 |
| 189 | `int af;` | 218 | Scroll-এর x দিক (-1/0/1)। | 17 ref; `n()`×7, `D()`×5, `V()`×2 |
| 190 | `int ag;` | 219 | Scroll-এর y দিক (-1/0/1)। | 21 ref; `n()`×7, `D()`×5, `a(boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean)`×4 |
| 191 | `int ah;` | 220 | Tile loop-এর x (অস্থায়ী)। | 33 ref; `u()`×19, `o()`×10, `a(int, byte)`×4 |
| 192 | `int ai;` | 221 | Tile loop-এর y (অস্থায়ী)। | 30 ref; `u()`×14, `o()`×10, `a(int, byte)`×4 |
| 193 | `int aj;` | 222 | আবার আঁকার এলাকার শুরু x। | 9 ref; `n()`×8, `o()`×1 |
| 194 | `int ak;` | 223 | আবার আঁকার এলাকার শুরু y। | 9 ref; `n()`×8, `o()`×1 |
| 195 | `int al;` | 224 | আবার আঁকার এলাকার শেষ x। | 6 ref; `n()`×5, `o()`×1 |
| 196 | `int am;` | 225 | আবার আঁকার এলাকার শেষ y। | 8 ref; `n()`×7, `o()`×1 |
| 197 | `boolean D;` | 226 | আবার আঁকার বিশেষ mode। | 3 ref; `n()`×2, `o()`×1 |
| 198 | `byte Z;` | 227 | অস্থায়ী ছোট মান (অজানা)। | 5 ref; `c(int, int)`×4, `u()`×1 |
| 199 | `int an;` | 228 | Sprite-এর রঙ/রূপ বদল (অনুমান)। | 11 ref; `b(int, int, int)`×5, `b()`×3, `p()`×2 |
| 200 | `int ao;` | 229 | Sprite অংশের index (অস্থায়ী)। | 19 ref; `q()`×15, `p()`×3, `b()`×1 |
| 201 | `int ap;` | 230 | Sprite অংশের index (অস্থায়ী)। | 15 ref; `q()`×11, `p()`×3, `b()`×1 |
| 202 | `int aq;` | 231 | আঁকা হচ্ছে এমন entity নম্বর। | 126 ref; `q()`×52, `b()`×27, `r()`×18 |
| 203 | `int ar;` | 232 | Sprite বসানোর x (অস্থায়ী)। | 20 ref; `q()`×12, `a(int, int, int, int, byte)`×5, `p()`×2 |
| 204 | `int as;` | 233 | Sprite বসানোর y (অস্থায়ী)। | 20 ref; `q()`×12, `a(int, int, int, int, byte)`×5, `p()`×2 |
| 205 | `int at;` | 234 | Sprite-এর অবস্থা/frame (অস্থায়ী)। | 9 ref; `a(int, int, int, int, byte)`×6, `a()`×1, `b()`×1 |
| 206 | `byte aa;` | 235 | আগের menu বাছাই মনে রাখা (ছোট)। | 5 ref; `c(int, int)`×4, `a(byte, byte)`×1 |
| 207 | `int au;` | 236 | Sprite অংশের শুরু index। | 6 ref; `a(int, int, int, int, byte)`×4, `p()`×2 |
| 208 | `int av;` | 237 | Sprite ধরন (অস্থায়ী)। | 18 ref; `a(int, int, int, int, byte)`×14, `b()`×4 |
| 209 | `int aw;` | 238 | Sprite-এর শ্রেণি (অস্থায়ী)। | 4 ref; `b()`×3, `a(int, int, int, int, byte)`×1 |
| 210 | `int ax;` | 239 | Sprite অংশের বাড়তি offset। | 40 ref; `b()`×31, `p()`×6, `a()`×3 |
| 211 | `int ay;` | 240 | Sprite অংশের ধরন। | 22 ref; `b()`×15, `p()`×6, `a()`×1 |
| 212 | `int az;` | 241 | Sprite অংশের index। | 18 ref; `p()`×14, `a()`×2, `b()`×2 |
| 213 | `int aA;` | 242 | Sprite অংশ তালিকার শুরু। | 2 ref; `p()`×2 |
| 214 | `int aB;` | 243 | Sprite অংশ loop-এর গোনা। | 5 ref; `p()`×5 |
| 215 | `byte ab;` | 244 | Cursor tile-এর fog অবস্থা। | 2 ref; `c(int, int)`×1, `a(byte, byte)`×1 |
| 216 | `byte ac;` | 245 | আদেশের চিহ্নের ধরন (অনুমান)। | 2 ref; `c(int, int)`×1, `a(byte, byte)`×1 |
| 217 | `byte ad;` | 246 | আদেশের লক্ষ্য x (অনুমান)। | 14 ref; `a(boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean)`×8, `B()`×2, `ai()`×2 |
| 218 | `byte ae;` | 247 | আদেশের লক্ষ্য y (অনুমান)। | 8 ref; `a(byte, int, int)`×8 |
| 219 | `int aC;` | 248 | আশেপাশে/দলে কতজন গোনা। | 5 ref; `a()`×3, `c(int, int)`×2 |
| 220 | `boolean E;` | 249 | Cursor জ্বলজ্বল করার flag (অনুমান)। | 3 ref; `h()`×1, `c(int, int)`×1, `V()`×1 |
| 221 | `byte af;` | 250 | এখনকার UI layer নম্বর। | 6 ref; `a(int)`×5, `f()`×1 |
| 222 | `boolean[] a;` | 251 | কোন UI layer চালু আছে (20টা)। | 97 ref; `a(boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean)`×20, `l(int)`×16, `a(byte, byte, byte)`×11 |
| 223 | `boolean[] b;` | 252 | কোন UI layer আবার আঁকতে হবে (20টা)। | 50 ref; `a(boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean)`×14, `F()`×5, `a(byte, int, int)`×4 |
| 224 | `boolean[] c;` | 253 | আগের UI layer অবস্থা মনে রাখা (9টা)। | 11 ref; `l(int)`×10, `f(tribes)`×1 |
| 225 | `boolean[] d;` | 254 | আগের UI layer অবস্থা মনে রাখা (9টা)। | 40 ref; `ap()`×18, `U()`×10, `an()`×9 |
| 226 | `boolean F;` | 255 | Villager তালিকা mode কিনা। | 13 ref; `q()`×2, `af()`×2, `h()`×1 |
| 227 | `byte[] j;` | 256 | Menu-তে villager নম্বর তালিকা (8টা)। | 6 ref; `ab()`×5, `f(tribes)`×1 |
| 228 | `byte[] k;` | 257 | UI মান বদলেছে কিনা চিহ্ন (107টা)। | 71 ref; `B()`×10, `G()`×10, `x()`×9 |
| 229 | `short[] d;` | 258 | UI-তে দেখানো মান তালিকা (107টা)। | 40 ref; `c()`×17, `z()`×5, `y()`×4 |
| 230 | `int aD;` | 259 | আঁকা হচ্ছে এমন UI layer নম্বর। | 32 ref; `c()`×23, `B()`×6, `a(byte, int, int)`×1 |
| 231 | `int aE;` | 260 | UI element index (অস্থায়ী)। | 12 ref; `a(byte, int, int)`×12 |
| 232 | `int aF;` | 261 | UI-তে দেখানো মান (অস্থায়ী)। | 20 ref; `k(int)`×10, `a(byte, int, int)`×5, `j(int)`×3 |
| 233 | `int aG;` | 262 | UI text-এর x (অস্থায়ী)। | 2 ref; `a(byte, int, int)`×1, `d(int, int)`×1 |
| 234 | `int aH;` | 263 | UI text-এর y (অস্থায়ী)। | 2 ref; `a(byte, int, int)`×1, `d(int, int)`×1 |
| 235 | `int aI;` | 264 | UI element-এর ছবি নম্বর। | 30 ref; `d(int, int)`×17, `a(byte, int, int)`×10, `k(int)`×2 |
| 236 | `int aJ;` | 265 | UI element-এর x। | 24 ref; `d(int, int)`×10, `a(byte, int, int)`×8, `j(int)`×4 |
| 237 | `int aK;` | 266 | UI element-এর y। | 26 ref; `a(byte, int, int)`×10, `d(int, int)`×10, `j(int)`×4 |
| 238 | `byte ag;` | 267 | UI আবার আঁকার ধরন (0/1/2)। | 7 ref; `E()`×3, `C()`×2, `c()`×1 |
| 239 | `boolean G;` | 268 | UI মান বদলেছে কিনা। | 15 ref; `c()`×8, `z()`×2, `A()`×2 |
| 240 | `static byte ah;` | 269 | Loading progress (98 পর্যন্ত)। | 10 ref; `E()`×5, `C()`×2, `c()`×1 |
| 241 | `int[] f;` | 270 | Loading bar-এর রঙ। | 2 ref; `f(tribes)`×1, `a(int)`×1 |
| 242 | `byte[] l = 1;` | 271 | Loading bar-এর মাপ তালিকা। | 2 ref; `f(tribes)`×1, `a(int)`×1 |
| 243 | `byte[] m;` | 272 | Loading bar-এর মাপ তালিকা। | 2 ref; `f(tribes)`×1, `a(int)`×1 |
| 244 | `byte[] n;` | 273 | Loading bar-এর ভরা অংশ। | 5 ref; `a(int)`×4, `f(tribes)`×1 |
| 245 | `byte[] o;` | 274 | Loading bar-এর মাপ তালিকা। | 2 ref; `f(tribes)`×1, `a(int)`×1 |
| 246 | `int aL;` | 275 | Minimap-এর y সরানো। | 7 ref; `d(int, int)`×2, `D()`×2, `C()`×1 |
| 247 | `int aM;` | 276 | Minimap-এ দেখানো প্রস্থ। | 5 ref; `C()`×3, `D()`×2 |
| 248 | `int aN;` | 277 | Minimap-এ দেখানো উচ্চতা। | 4 ref; `C()`×2, `D()`×2 |
| 249 | `int aO;` | 278 | Minimap tile-এর রঙ (অস্থায়ী)। | 10 ref; `e(int, int)`×6, `C()`×2, `D()`×2 |
| 250 | `boolean H;` | 279 | Screen প্রথমবার আঁকা বাকি কিনা। | 39 ref; `F()`×6, `R()`×4, `G()`×2 |
| 251 | `boolean I;` | 280 | Result screen আঁকা হয়ে গেছে কিনা। | 3 ref; `M()`×2, `an()`×1 |
| 252 | `int aP;` | 281 | Cutscene পর্দা সরানোর পরিমাণ। | 25 ref; `P()`×15, `paint(Graphics)`×4, `S()`×3 |
| 253 | `int aQ;` | 282 | Cutscene কাঁপুনি/সরানো (অনুমান)। | 6 ref; `R()`×4, `a(int, byte)`×1, `a(int, int, int, int, byte)`×1 |
| 254 | `byte ai;` | 283 | Script/tutorial ধাপের id। | 44 ref; `U()`×23, `T()`×6, `S()`×5 |
| 255 | `int aR;` | 284 | Cutscene frame গোনা। | 17 ref; `P()`×7, `Q()`×7, `R()`×1 |
| 256 | `byte aj;` | 285 | Script ধাপ সংখ্যা। | 2 ref; `b(int)`×1, `S()`×1 |
| 257 | `byte ak;` | 286 | Script-এর এখনকার ধাপ। | 10 ref; `b(int)`×8, `c()`×1, `S()`×1 |
| 258 | `byte al;` | 287 | Script-এর villager/মান। | 5 ref; `b(int)`×2, `c()`×1, `P()`×1 |
| 259 | `byte am;` | 288 | Script-এর লক্ষ্য villager। | 19 ref; `c()`×5, `P()`×4, `ap()`×4 |
| 260 | `byte an = -1;` | 289 | Script-এর কাজের ধরন; শুরু -1। | 12 ref; `b(int)`×9, `R()`×1, `a(byte, byte, byte)`×1 |
| 261 | `int aS;` | 290 | Cutscene/dialog-এর id। | 17 ref; `Q()`×8, `P()`×5, `R()`×2 |
| 262 | `byte[] p;` | 291 | Script-এর villager তালিকা (40টা)। | 27 ref; `Q()`×8, `T()`×6, `U()`×6 |
| 263 | `int aT;` | 292 | Script data-র শুরুর জায়গা। | 7 ref; `S()`×4, `b(int)`×3 |
| 264 | `byte ao;` | 293 | আগের cutscene id। | 11 ref; `S()`×6, `U()`×2, `u()`×1 |
| 265 | `boolean J;` | 294 | Cutscene পুরো screen কিনা (অনুমান)। | 8 ref; `P()`×2, `S()`×2, `paint(Graphics)`×1 |
| 266 | `boolean K;` | 295 | Chief বাছাই mode কিনা (অনুমান)। | 9 ref; `af()`×2, `z()`×1, `B()`×1 |
| 267 | `byte ap;` | 296 | Info popup-এর ধরন। | 4 ref; `ap()`×3, `a(byte, byte, byte)`×1 |
| 268 | `boolean L;` | 297 | বিশেষ অবস্থা flag (save হয়; অর্থ অজানা)। | 10 ref; `u()`×2, `X()`×2, `a(byte, byte)`×1 |
| 269 | `boolean M;` | 298 | বিশেষ অবস্থা flag (অজানা)। | 6 ref; `X()`×3, `af()`×2, `l(int)`×1 |
| 270 | `boolean N = 1;` | 299 | বিশেষ অবস্থা flag (save হয়; অর্থ অজানা)। | 10 ref; `u()`×2, `ad()`×2, `X()`×1 |
| 271 | `boolean O;` | 300 | বিশেষ অবস্থা flag (অজানা)। | 5 ref; `X()`×2, `af()`×2, `l(int)`×1 |
| 272 | `byte aq;` | 301 | খেলার গতি setting (save হয়, অনুমান)। | 10 ref; `af()`×4, `q()`×2, `f(tribes)`×1 |
| 273 | `byte[] q;` | 302 | লক্ষ্য tile-এর x/y (2টা)। | 7 ref; `u()`×2, `X()`×2, `f(tribes)`×1 |
| 274 | `boolean P;` | 303 | Menu আবার বানাতে হবে কিনা। | 19 ref; `af()`×7, `j()`×2, `h()`×1 |
| 275 | `boolean Q;` | 304 | Menu-তে বাম তীর দেখাবে কিনা। | 5 ref; `d(int, int)`×1, `c()`×1, `W()`×1 |
| 276 | `boolean R;` | 305 | Menu-তে ডান তীর দেখাবে কিনা। | 5 ref; `d(int, int)`×1, `c()`×1, `W()`×1 |
| 277 | `byte ar;` | 306 | Menu item সংখ্যা (ছোট)। | 64 ref; `ad()`×21, `aa()`×16, `ac()`×15 |
| 278 | `byte as;` | 307 | Menu-তে বাছাই করা item (ছোট)। | 89 ref; `af()`×24, `ae()`×18, `ai()`×9 |
| 279 | `static int aU;` | 308 | Menu-তে একবারে দেখানো item সংখ্যার সীমা (অনুমান)। | 1 ref; `Z()`×1 |
| 280 | `static int aV;` | 309 | Menu item-এর প্রস্থ (অনুমান)। | 2 ref; `a(int, byte, int)`×1, `Z()`×1 |
| 281 | `static int aW;` | 310 | Menu মাপের ধ্রুবক; javap-এ static নয়। | 9 ref; `Z()`×5, `ae()`×2, `a(int, byte, int)`×1 |
| 282 | `int aX;` | 311 | Menu-তে এখন দেখানো item সংখ্যা। | 21 ref; `a(int, byte, int)`×7, `ae()`×6, `Z()`×5 |
| 283 | `int aY;` | 312 | Menu scroll-এর শুরু। | 11 ref; `a(int, byte, int)`×10, `Z()`×1 |
| 284 | `int aZ;` | 313 | Menu-র x জায়গা। | 3 ref; `Z()`×2, `a(int, byte, int)`×1 |
| 285 | `int ba;` | 314 | Menu-র মোট প্রস্থ। | 7 ref; `Y()`×2, `a(boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean)`×2, `paint(Graphics)`×1 |
| 286 | `byte at;` | 315 | Menu মানের সর্বোচ্চ সীমা। | 5 ref; `aa()`×3, `Z()`×1, `ae()`×1 |
| 287 | `byte au;` | 316 | অস্থায়ী ছোট মান। | 8 ref; `aa()`×5, `ae()`×2, `a(byte, int, int, int, int, boolean, int)`×1 |
| 288 | `byte av;` | 317 | অস্থায়ী ছোট মান। | 4 ref; `aa()`×3, `a(int, byte, int)`×1 |
| 289 | `boolean S;` | 318 | UI আঁকা হয়েছে চিহ্ন (অনুমান)। | 5 ref; `ae()`×2, `m()`×1, `d(int, int)`×1 |
| 290 | `byte[] r;` | 319 | Menu item তালিকা (50টা)। | 84 ref; `af()`×24, `z()`×7, `ad()`×7 |
| 291 | `byte[] s;` | 320 | Menu item-এর মান তালিকা (100টা)। | 10 ref; `ae()`×6, `aa()`×2, `g()`×1 |
| 292 | `boolean T;` | 321 | বাম তীর দেখাবে কিনা। | 5 ref; `ai()`×2, `d(int, int)`×1, `c()`×1 |
| 293 | `boolean U = 5;` | 322 | ডান তীর দেখাবে কিনা। | 5 ref; `ai()`×2, `d(int, int)`×1, `c()`×1 |
| 294 | `boolean V;` | 323 | Menu নিশ্চিতের অবস্থা (অনুমান)। | 9 ref; `af()`×3, `ae()`×2, `q()`×1 |
| 295 | `byte aw;` | 324 | নতুন villager-এর লিঙ্গ বাছাই mode। | 9 ref; `T()`×4, `a(byte, byte, byte, byte, byte)`×2, `aP()`×2 |
| 296 | `byte[] t = false;` | 325 | Animal ধরন অনুযায়ী গোনা (3টা)। | 4 ref; `g()`×1, `b(int, int, int, int)`×1, `d(int)`×1 |
| 297 | `int bb;` | 326 | নিচের HUD-এর উচ্চতা। | 13 ref; `a(boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean)`×7, `paint(Graphics)`×3, `O()`×2 |
| 298 | `int bc;` | 327 | উপরের HUD-এর উচ্চতা (16/34)। | 8 ref; `d(int, int)`×4, `R()`×4 |
| 299 | `byte ax;` | 328 | HUD সরানোর পরিমাণ (অনুমান)। | 6 ref; `m()`×2, `a(boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean)`×2, `paint(Graphics)`×1 |
| 300 | `byte[] u = false;` | 329 | Message queue: বার্তার ধরন (10টা)। | 19 ref; `a(byte, byte, byte, byte)`×9, `d(int, int)`×2, `x()`×2 |
| 301 | `byte[][] k = 1;` | 330 | Message-এর জায়গা/মান (3×10)। | 16 ref; `a(byte, byte, byte, byte)`×11, `d(int, int)`×2, `W()`×2 |
| 302 | `int[] g;` | 331 | Message-এর বয়স গোনা (10টা)। | 8 ref; `a(byte, byte, byte, byte)`×7, `f(tribes)`×1 |
| 303 | `byte ay;` | 332 | Message চিহ্ন আছে কিনা। | 6 ref; `W()`×2, `a(byte, byte, byte, byte)`×2, `x()`×1 |
| 304 | `int[] h;` | 333 | অজানা int তালিকা। | 1 ref; `aN()`×1 |
| 305 | `byte[] v = false;` | 334 | Map-এর কাঁচা data (ma file)। | 1 ref; `aN()`×1 |
| 306 | `int bd;` | 335 | Clip এলাকার x। | 8 ref; `d(int, int)`×4, `R()`×4 |
| 307 | `int be;` | 336 | Clip এলাকার y। | 8 ref; `d(int, int)`×4, `R()`×4 |
| 308 | `int bf;` | 337 | Clip এলাকার প্রস্থ। | 8 ref; `d(int, int)`×4, `R()`×4 |
| 309 | `int bg;` | 338 | Clip এলাকার উচ্চতা; javap variant-এ এই field নেই। | javap-এ ref নেই (variant অমিল/অন্য class থেকে ব্যবহার হতে পারে) |
| 310 | `String b = "t";` | 339 | Save-এর নামের শুরু অংশ "t" (t0/t1/t2)। | 5 ref; `d(int)`×2, `e(int)`×2, `f(tribes)`×1 |
| 311 | `boolean W;` | 340 | Custom map unlock হয়েছে কিনা (save হয়)। | 8 ref; `am()`×2, `e(int)`×2, `W()`×1 |
| 312 | `boolean X;` | 341 | বিশেষ unlock/অবস্থা flag (অনুমান)। | 3 ref; `W()`×1, `ay()`×1, `aA()`×1 |
| 313 | `Random a = new String[]{"en", "fr", "it", "de", "es"};` | 342 | Random সংখ্যা বানানোর object, seed 1। CFR initializer-এ ভাষার তালিকা ভুল করে এখানে বসিয়েছে। | 2 ref; `f(tribes)`×1, `a(int, int)`×1 |
| 314 | `boolean Y = false;` | 343 | Screen লুকানো/pause অবস্থা। | 4 ref; `f(tribes)`×1, `d()`×1, `e()`×1 |
| 315 | `boolean Z = false;` | 344 | Pause শুরু হয়েছে flag। | 6 ref; `run()`×2, `aS()`×2, `f(tribes)`×1 |
| 316 | `boolean aa = false;` | 345 | খেলা চালু হয়েছে flag (অনুমান)। | 3 ref; `f(tribes)`×1, `run()`×1, `d()`×1 |
| 317 | `boolean ab;` | 346 | Pause screen আঁকা বাকি flag। | 3 ref; `N()`×2, `aS()`×1 |
| 318 | `boolean ac = 1000;` | 347 | গান চালানো যাবে কিনা flag (শুরু 1000 CFR ভুল; আসলে boolean)। | 3 ref; `an()`×1, `ar()`×1, `aS()`×1 |
| 319 | `boolean ad;` | 348 | Pause একবার সামলানো হয়েছে flag। | 3 ref; `d()`×2, `aS()`×1 |
| 320 | `static short[] e;` | 349 | গানের দৈর্ঘ্য তালিকা (5টা)। | javap-এ ref নেই (variant অমিল/অন্য class থেকে ব্যবহার হতে পারে) |
| 321 | `static short[] f;` | 350 | গানের শুরুর জায়গা তালিকা (5টা)। | javap-এ ref নেই (variant অমিল/অন্য class থেকে ব্যবহার হতে পারে) |
| 322 | `static byte[] w;` | 351 | সব গানের MIDI data একসঙ্গে। | javap-এ ref নেই (variant অমিল/অন্য class থেকে ব্যবহার হতে পারে) |
| 323 | `int[] i;` | 352 | Cheat-এর চাপা key তালিকা (6টা)। | 10 ref; `m(int)`×9, `g()`×1 |
| 324 | `int[] j = 120;` | 353 | Cheat sequence (56,55,51,57,49 = 8,7,3,9,1)। | 5 ref; `m(int)`×4, `g()`×1 |
| 325 | `boolean ae;` | 354 | Cheat sequence মিলেছে কিনা। | 3 ref; `m(int)`×3 |
| 326 | `boolean af;` | 355 | Cheat flag 1 (শেষ key 1)। | 3 ref; `ao()`×1, `aw()`×1, `m(int)`×1 |
| 327 | `boolean ag;` | 356 | Cheat flag 2 (শেষ key 3)। | 1 ref; `m(int)`×1 |

## Method তালিকা (সব)

| # | Signature (`f.java`) | Lines | সহজ বাংলায় কাজ |
|---|---|---|---|
| 1 | `public f(tribes tribes2)` | 358–391 | Constructor: শুরুর মান বসায় (cursor/ভলিউম/ছোট array/Random(1)), fullscreen চালু করে, MIDlet `tribes` ধরে রাখে। CFR-এ কিছু initializer field-এর পাশে সরে গেছে — আসল মান javap constructor-এ। |
| 2 | `public final void a()` | 393–396 | নতুন Thread বানিয়ে `run()` চালু করে। |
| 3 | `public final void b()` | 398–403 | খেলা বন্ধ: running flag নামায়, গান থামায় (`aR`), MIDlet-কে `notifyDestroyed()` বলে। |
| 4 | `private void f()` | 405–414 | শুরু সাজানো: world-logic object `b` বানায়, loader `e` চালায়, loading progress 98 করে, এই Canvas-কে screen-এ আনে। |
| 5 | `private void g()` | 416–470 | বড় array গুলো বরাদ্দ করে: map/occupancy/dirty tile, effect, group, palette, tribe হিসাবের জায়গা। |
| 6 | `public final void run()` | 472–526 | Main loop: init → save পড়ার চেষ্টা → menu screen 14 → প্রতি tick গান/pause check, logic `h()`, আঁকা `m()`, repaint, বাকি সময় ঘুম; scroll হলে মাঝখানে আরেকবার আঁকে। |
| 7 | `private void h()` | 528–627 | প্রতি tick-এর logic: tick সময় ঠিক করে (fast হলে 50ms), counter বাড়ায়; menu হলে `ak()`, খেলায় হলে input `V()`+কাছের জিনিস `k()`+world `j()`; শেষ-অবস্থা এলে exit screen 25-এ যায়; reset/refresh flag সামলায়। |
| 8 | `private void i()` | 629–643 | সব key/softkey flag মুছে দেয়, fire timer 4 করে। |
| 9 | `private void j()` | 645–681 | World tick: `b`-এর update গুলো ডাকে, সময় counter বাড়ায়, পুরনো আগুন/চিহ্ন tile পরিষ্কার করে (অনুমান: -114..-116), menu refresh দরকার হলে `Z()`, জয়/হার timer `u` 41/90 হলে mission-end screen 24। |
| 10 | `private void k()` | 683–729 | Cursor-এর কাছে কোন villager/building আছে খোঁজে (3×3 tile, দূরত্ব হিসাব করে), সবচেয়ে কাছেরটা `Y`-তে রাখে। |
| 11 | `private void l()` | 731–735 | Repaint চায় আর thread ছেড়ে দেয় (yield)। |
| 12 | `protected final void paint(Graphics graphics)` | 737–763 | আসল screen-এ আঁকে: off-screen buffer থেকে ছবি বসায়, খেলায় UI layer গুলোও বসায়, menu-তে wipe-এর কালো অংশ আঁকে। |
| 13 | `private void m()` | 765–793 | আঁকার dispatcher: খেলায় terrain+world+cursor+UI আঁকে, menu-তে `F()` ডাকে। |
| 14 | `private void n()` | 795–860 | Terrain buffer scroll অনুযায়ী নতুন অংশ আঁকে (পুরো/ধার/নিচের অংশ), দরকার হলে আগের buffer থেকে সরিয়ে আনে। |
| 15 | `private void o()` | 862–890 | দেখা যাওয়া tile গুলো একে একে আঁকে: tile ছবি, তার ওপরের building/object/villager চিহ্ন। |
| 16 | `private void a(int n, byte by)` | 892–1032 | একটা tile/building/object-এর ছবি আঁকে id অনুযায়ী — কোন sprite group, কোথায় বসবে হিসাব করে; id≥1000 হলে UI ছবি, ≥175 হলে spawn/object ছবি। |
| 17 | `private void a(int n, byte by, byte by2, int n2, int n3, byte by3)` | 1034–1144 | Sprite-এর স্তর অনুযায়ী অংশ আঁকে: গায়ের অংশ, অস্ত্র/জিনিস, মানুষ, HP-র মতো বাড়তি অংশ — শর্ত মিললে। |
| 18 | `private void a(int n, int n2, int n3, int n4, byte by)` | 1146–1189 | একজন villager-এর ছবি আঁকার প্রস্তুতি: অবস্থা/দিক/পোশাক অনুযায়ী sprite বেছে `p()` আর overlay `q()` ডাকে। |
| 19 | `private void p()` | 1191–1248 | Villager sprite-এর সব অংশ (মাথা/গা/হাত ইত্যাদি) একে একে আঁকে, কোন অংশ দেখাবে `a()`/`b()` দিয়ে যাচাই করে। |
| 20 | `private boolean a()` | 1250–1272 | Villager-এর marker/selection চিহ্ন আঁকবে কিনা ঠিক করে, আশেপাশে কতজন আছে গোনে; সবসময় true ফেরত দেয়। |
| 21 | `private boolean b()` | 1274–1352 | Villager-এর কোন অংশ কোন রূপে আঁকা হবে যাচাই করে (বয়স/লিঙ্গ/অস্ত্র/কাজ অনুযায়ী); না মিললে false। |
| 22 | `private void q()` | 1354–1400 | Villager-এর ওপরের চিহ্ন আঁকে: নাম/দল, কাজের icon, HP bar, skill তারা, chief চিহ্ন ইত্যাদি। |
| 23 | `final void a(int n, int n2, int n3, int n4)` | 1402–1412 | 40টা effect slot-এর খালি জায়গায় নতুন effect (ধরন/জায়গা/কার ওপর) বসায়। |
| 24 | `private void r()` | 1414–1476 | Effect গুলো আঁকে আর frame বাড়ায়; সময় শেষ হলে slot খালি করে। |
| 25 | `final void a(int n, int n2)` | 1478–1486 | 30টা building-effect slot-এর খালি জায়গায় নতুনটা বসায়। |
| 26 | `private void s()` | 1488–1516 | Building effect আঁকে/বাড়ায়; 20 frame পরে শেষ করে আসল কাজটা ঘটায় (ভাঙা/বদল, অনুমান)। |
| 27 | `private boolean a(int n, int n2)` | 1518–1520 | Tile-টা এখন screen-এ দেখা যাচ্ছে কিনা বলে। |
| 28 | `private void t()` | 1522–1526 | সব effect slot খালি করে। |
| 29 | `private void d(int n, int n2, int n3, int n4)` | 1528–1531 | Animated sprite-এর ঠিক frame-টা বেছে আঁকে। |
| 30 | `final void a(int n, int n2, int n3)` | 1533–1548 | Composite sprite আঁকে: ভেতরের সব ছোট অংশ জোড়া দিয়ে একটা ছবি বানায়। |
| 31 | `private void b(int n, int n2, int n3)` | 1550–1609 | একটা primitive sprite আঁকে: ছবির অংশ, নয়তো line/rect/ভরা rect — data অনুযায়ী। |
| 32 | `private void a(Graphics graphics, int n, int n2, int n3)` | 1611–1622 | Composite sprite অন্য Graphics-এ আঁকে (paint-এর জন্য)। |
| 33 | `private void b(Graphics graphics, int n, int n2, int n3)` | 1624–1656 | Primitive sprite অন্য Graphics-এ কালো রঙে আঁকে। |
| 34 | `private void i(int n)` | 1658–1682 | Villager-এর বয়ে নেওয়া জিনিসের ছবি আঁকে, শৃঙ্খল ধরে পরেরটাও। |
| 35 | `private void u()` | 1684–1841 | খেলার মূল দৃশ্য আঁকে: সব tile, villager, building, animal, object, fog, selection, effect — সারি ধরে পেছন থেকে সামনে। |
| 36 | `private void v()` | 1843–1871 | Building-এর আঁকা-হয়েছে চিহ্ন মুছে, আগুন/সতর্ক চিহ্নের জায়গা আঁকে (অনুমান)। |
| 37 | `private void w()` | 1873–1910 | Drag-select-এর বাক্স আঁকে; cursor building-এর ওপর থাকলে তার কোণায় চিহ্ন আঁকে। |
| 38 | `private void c(int n, int n2)` | 1912–2006 | Cursor আঁকে: অবস্থা অনুযায়ী রূপ (সাধারণ/বাছাই/বসানো), বসানোর জায়গায় building-এর ছায়া-ছবি আর বৈধ কিনা রঙ। |
| 39 | `private void a(byte by, int n, int n2)` | 2008–2110 | একটা UI layer (HUD/menu প্যানেল) আঁকে: ভেতরের সব element data অনুযায়ী বসায়, text/সংখ্যা/icon সহ। |
| 40 | `private void d(int n, int n2)` | 2112–2179 | UI element ধরন অনুযায়ী আঁকে: ছবি, সংখ্যা, icon, minimap, story ছবি, clip বদল ইত্যাদি। |
| 41 | `private void j(int n)` | 2181–2220 | Building বানানো/upgrade-এর খরচের icon আর সংখ্যা আঁকে। |
| 42 | `private void k(int n)` | 2222–2250 | UI-তে সংখ্যা text আঁকে (জনসংখ্যা/সীমা হলে ভগ্নাংশ আকারে)। |
| 43 | `private boolean c()` | 2252–2370 | UI-র মান বদলেছে কিনা দেখে, বদলালে শুধু ওই অংশ আবার আঁকার জন্য চিহ্ন দেয়; বদল হলে true। |
| 44 | `private void x()` | 2372–2390 | UI layer 1/9-এর মান (দল/অবস্থা) নতুন করে হিসাব করে। |
| 45 | `private void y()` | 2392–2407 | UI layer 4-এর মান (বাছাই করা villager-এর তথ্য) নতুন করে হিসাব করে। |
| 46 | `private void z()` | 2409–2425 | UI layer 2/5-এর মান (building/menu তথ্য) নতুন করে হিসাব করে। |
| 47 | `private void A()` | 2427–2443 | UI layer 6-এর মান (বানানোর তালিকা) নতুন করে হিসাব করে। |
| 48 | `private void B()` | 2445–2462 | UI layer 17-এর মান (softkey চিহ্ন) নতুন করে হিসাব করে। |
| 49 | `private void a(int n, byte by, int n2)` | 2464–2518 | Menu-র এক সারি item আঁকে: icon, নাম/সংখ্যা, বাছাই করা থাকলে চিহ্ন, দুই পাশে তীর। |
| 50 | `private void c(int n, int n2, int n3)` | 2520–2537 | Menu তালিকা আঁকে: সব item-এর নাম সারি ধরে, বাছাই করা item-এ তীর। |
| 51 | `final void a(int n)` | 2539–2555 | Loading progress বাড়ায় (সর্বোচ্চ 98) আর loading bar গুলো আঁকে। |
| 52 | `private void c(byte by)` | 2557–2578 | `/pi8` pack থেকে চাওয়া নম্বরের story ছবিটা পড়ে তৈরি করে। |
| 53 | `private void C()` | 2580–2616 | পুরো minimap আঁকে: প্রতি tile-এর রঙ হিসাব করে একই রঙের সারি একসঙ্গে ভরে। |
| 54 | `private void D()` | 2618–2645 | Minimap scroll হলে শুধু নতুন ধারটা আঁকে। |
| 55 | `private void e(int n, int n2)` | 2647–2663 | একটা tile minimap-এ কোন রঙ হবে ঠিক করে (fog হলে গাঢ় রঙ)। |
| 56 | `private void E()` | 2665–2674 | Minimap কোন জায়গা থেকে দেখাবে হিসাব করে, map-এর ভেতরে আটকে রাখে। |
| 57 | `private void F()` | 2676–2715 | Menu screen dispatcher: screen নম্বর অনুযায়ী ঠিক আঁকার method ডাকে। |
| 58 | `private void G()` | 2717–2773 | Menu-র পেছনের দৃশ্য আঁকে: আকাশ/মাটি, ভাসা মেঘের মতো ছবি (অনুমান), logo আর menu layer। |
| 59 | `private void H()` | 2775–2791 | সাধারণ menu screen আঁকে (প্রথমবার পেছনের দৃশ্যসহ)। |
| 60 | `private void I()` | 2793–2802 | Screen 23 (load/result-এর আগের ধাপ, অনুমান) আঁকে। |
| 61 | `private void J()` | 2804–2814 | Screen 15 আঁকে (mission শেষের পরের screen, অনুমান)। |
| 62 | `private void K()` | 2816–2827 | Screen 20 info popup-এর পেছনে খেলার দৃশ্য আবার আঁকে। |
| 63 | `private void L()` | 2829–2840 | Screen 19 minimap screen আঁকে। |
| 64 | `private void M()` | 2842–2854 | Screen 25 ফলাফল/বিদায় screen আঁকে (নাম অনুমান)। |
| 65 | `private void N()` | 2856–2867 | Screen 27 system-pause screen আঁকে। |
| 66 | `private void O()` | 2869–2887 | সব চালু UI layer আবার গোড়া থেকে আঁকে (buffer 0-তে)। |
| 67 | `private void P()` | 2889–2943 | Screen 17 cutscene/dialog আঁকে: কালো পর্দা সরানো-আনা (wipe), ছবি, কথা এগিয়ে নেওয়া। |
| 68 | `private void Q()` | 2945–2976 | Cutscene-এর script ধাপ এগোয়: villager-দের কাজ/কথা বদলায়, world tick চালায়। |
| 69 | `private void R()` | 2978–3020 | Cutscene-এর পেছনে খেলার দৃশ্য আঁকে (কাঁপুনিসহ হতে পারে)। |
| 70 | `final void b(int n)` | 3022–3064 | Tutorial/script-এর পরের ধাপে যায়: ধাপের তথ্য পড়ে, villager/camera/কাজ সাজায়। |
| 71 | `private void S()` | 3066–3097 | Script শুরুর সাজানো: ধাপের তালিকা, villager তালিকা, screen 17-তে যাওয়া। |
| 72 | `private void T()` | 3099–3174 | কিছু নির্দিষ্ট script ধাপের বিশেষ সাজানো (villager/building বসানো) — ধাপ নম্বর ধরে hard-coded। |
| 73 | `private void U()` | 3176–3247 | Script শেষের কাজ: villager মুক্ত করা, camera ফেরত, পরের ধাপ বা খেলায় ফেরা। |
| 74 | `private void d(int n, int n2, int n3)` | 3249–3254 | Script-এর villager দলকে একই কাজ দেয়। |
| 75 | `private void e(int n, int n2, int n3)` | 3256–3264 | একজন villager-এর কাজের field গুলো বসায় (কাজ/লক্ষ্য/অবস্থা)। |
| 76 | `final void c()` | 3266–3272 | পরের campaign ধাপে যায়: map একই রেখে ধাপ বাড়ায়, নতুন সাজানো আনে। |
| 77 | `final void a(byte by, byte by2, byte by3)` | 3274–3296 | Building/unit info popup (screen 20) খোলে, আগের UI অবস্থা মনে রাখে। |
| 78 | `protected final void keyPressed(int n)` | 3298–3383 | Key চাপা সামলায়: softkey, সংখ্যা hotkey, দিক/fire flag বসায়, cheat sequence দেখে। |
| 79 | `protected final void keyReleased(int n)` | 3385–3450 | Key ছাড়া সামলায়: দিক/fire flag নামায়, ছোট চাপ হলে fire-click ধরে। |
| 80 | `private static boolean a(int n)` | 3452–3454 | Key code -10 নয় কিনা বলে (ওই code উপেক্ষা করা হয়)। |
| 81 | `private void V()` | 3456–3503 | খেলায় input dispatcher: softkey, drag, group hotkey, fire দিয়ে বাছাই/আদেশ, camera নাড়ানো। |
| 82 | `private void W()` | 3505–3570 | Softkey আর 1/3 hotkey সামলায়: build menu, pause, বাতিল, minimap, নিজের গ্রামে camera। |
| 83 | `private void X()` | 3575–3622 | বসানো/আদেশ নিশ্চিত করে: building বসায়, কাজ দেয়, পতাকা/লক্ষ্য বসায় (ধরন অনুযায়ী)। |
| 84 | `private void d(byte by)` | 3624–3645 | Villager বাছাই করে; তাড়াতাড়ি দুইবার চাপলে group-select শুরু করে। |
| 85 | `private void e(byte by)` | 3647–3657 | বাছাই করা villager(দের) cursor-এর জায়গা/জিনিসের দিকে আদেশ দেয়। |
| 86 | `private void a(byte by, byte by2)` | 3659–3693 | একজন villager-কে আদেশ দেয়: লক্ষ্য, কাজ, দৌড়/থামা ইত্যাদি বসায়; armoury হলে menu খোলে। |
| 87 | `final void c(int n)` | 3695–3706 | Building-এর worker-কে মুক্ত করে (slot খুঁজে)। |
| 88 | `final void a(int n, boolean bl)` | 3708–3716 | Building-এর সব worker-কে মুক্ত করে। |
| 89 | `private void f(byte by)` | 3718–3730 | Building-এর menu খোলে (বা chief-এর বিশেষ ক্ষেত্রে অন্য screen)। |
| 90 | `private void Y()` | 3732–3792 | Cursor/camera নাড়ায়: আগে cursor, ধারে গেলে camera scroll। |
| 91 | `private void Z()` | 3794–3846 | নিচের menu-র তালিকা বানায়: building/villager/build অপশন অনুযায়ী item সাজায়। |
| 92 | `private void aa()` | 3848–3903 | Building menu-র item যোগ করে: worker বসানো, জিনিস বানানো ইত্যাদি (building ধরন অনুযায়ী)। |
| 93 | `private void ab()` | 3905–3934 | Building-এর ভেতরে থাকা villager-দের তালিকায় যোগ করে। |
| 94 | `private void ac()` | 3936–3953 | Building menu-তে upgrade/মেরামত/তথ্য item যোগ করে। |
| 95 | `private void ad()` | 3955–3992 | সাধারণ menu-র item যোগ করে (বাছাই/দল/গতি ইত্যাদি, অনুমান)। |
| 96 | `private void ae()` | 3994–4067 | Menu-তে নাড়াচাড়া: বাম/ডান বাছাই, উপর/নিচ মান বদল, fire নিশ্চিত, softkey বাতিল। |
| 97 | `private void af()` | 4069–4188 | Menu item নিশ্চিত হলে কাজটা করে: upgrade, মেরামত, worker বাছাই, গতি, পতাকা ইত্যাদি অনেক শাখা। |
| 98 | `private void ag()` | 4190–4220 | Armoury/gym ধরনের building-এ villager-কে কাজে বসায় (অনুমান)। |
| 99 | `private void ah()` | 4222–4246 | Menu বন্ধ করে আগের বাছাই/UI অবস্থায় ফেরে। |
| 100 | `private void ai()` | 4248–4275 | Menu বাছাই বদলালে পাশের UI (তথ্য layer/softkey) ঠিক করে। |
| 101 | `private void aj()` | 4277–4286 | সব villager বাছাই করার mode চালু করে। |
| 102 | `private void l(int n)` | 4288–4318 | বসানো/menu mode-এ ঢোকে বা বেরোয়, আগের UI অবস্থা মনে রেখে। |
| 103 | `final void d(int n)` | 4320–4324 | ওই building-এর menu খোলা থাকলে refresh চিহ্ন দেয়। |
| 104 | `final void b(int n, boolean bl)` | 4326–4337 | Building upgrade বা ভাঙা শুরু করে: worker মুক্ত করে, অবস্থা বসায়। |
| 105 | `private void ak()` | 4339–4369 | Menu input dispatcher: pause থেকে ফেরা, load/save, back, confirm, উপর/নিচ। |
| 106 | `private void al()` | 4371–4386 | System pause থেকে ফিরলে আগের screen/mode ফেরত আনে, গান চালায়। |
| 107 | `private void am()` | 4388–4430 | Load/save screen-এর কাজ: level load, save করা, ব্যর্থ হলে ফেরত যাওয়া। |
| 108 | `private void an()` | 4432–4481 | Menu-তে back softkey: আগের screen-এ ফেরে বা খেলা থেকে বেরোনোর পথে যায়। |
| 109 | `private void ao()` | 4483–4591 | Menu confirm dispatcher: বাছাই করা item অনুযায়ী screen বদল/কাজ (অনেক শাখা)। |
| 110 | `private void ap()` | 4593–4632 | Info popup confirm: building/villager-এর কাজ ঘটিয়ে খেলায় ফেরে। |
| 111 | `private void aq()` | 4634–4695 | Mission শেষের confirm: জিতলে পরের level/unlock save, হারলে আবার চেষ্টা, মাঝের ধাপে কথা এগোয়। |
| 112 | `private void ar()` | 4697–4751 | Pause menu confirm: ফেরা, save, load, বেরোনো, settings ইত্যাদি (মান অনুযায়ী)। |
| 113 | `private void as()` | 4753–4769 | Settings বদলায়: গানের volume আর অন্য toggle (অনুমান: vibration)। |
| 114 | `private void at()` | 4771–4789 | Difficulty/map বাছাই ঠিক করে পরের screen-এ যায় (অনুমান)। |
| 115 | `private void au()` | 4791–4805 | Map বাছাই করে level load-এর পথে যায়। |
| 116 | `private void av()` | 4807–4822 | Mission-end থেকে পরের screen-এ যায়। |
| 117 | `private void aw()` | 4824–4839 | Custom map খোলা যাবে কিনা যাচাই করে (unlock শর্ত), না হলে আটকে দেয়। |
| 118 | `private void ax()` | 4841–4862 | Campaign/map বাছাইয়ের screen বদল (অনুমান)। |
| 119 | `private void ay()` | 4864–4876 | Menu confirm-এর ছোট শাখা: আগের screen বা মূল menu-তে ফেরে। |
| 120 | `private void az()` | 4878–4885 | Menu confirm-এর ছোট শাখা: screen 15-এ যায় (অনুমান)। |
| 121 | `private void aA()` | 4887–4900 | Menu confirm-এর ছোট শাখা: save/load-এর পথে যায় (অনুমান)। |
| 122 | `private void aB()` | 4902–4916 | Menu-তে উপরে ওঠে (বাছাই এক ঘর কমায়, ঘুরে আসে)। |
| 123 | `private void aC()` | 4918–4934 | Menu-তে নিচে নামে (বাছাই এক ঘর বাড়ায়, ঘুরে আসে)। |
| 124 | `private void aD()` | 4936–4983 | Screen বদলের পরের হিসাব: load শুরু, খেলায় ফেরা, minimap নাড়ানো ইত্যাদি। |
| 125 | `private void aE()` | 4985–4999 | Fire ধরে রাখার timer: বেশিক্ষণ হলে drag-select শুরু করে। |
| 126 | `private void aF()` | 5001–5043 | Drag-select শেষ করে: বাক্সের ভেতরের villager-দের দল বানায়। |
| 127 | `private void aG()` | 5045–5082 | 7/9 hotkey-তে বর্তমান বাছাই group-এ save করে। |
| 128 | `private void aH()` | 5084–5120 | 7/9 hotkey-তে save করা group আবার বাছাই করে (আবার চাপলে camera সেখানে)। |
| 129 | `final void e(int n)` | 5122–5142 | Villager-কে সব group থেকে সরায়। |
| 130 | `private void aI()` | 5144–5150 | অস্থায়ী group (drag-এর দল) খালি করে। |
| 131 | `private void aJ()` | 5152–5162 | Drag-select বাতিল করে বাছাই মুছে দেয়। |
| 132 | `private void aK()` | 5164–5179 | Camera map-এর ভেতরে আটকে রাখে, cursor মাঝখানে বসায়। |
| 133 | `private void aL()` | 5181–5189 | Hotkey ধরে রাখার timer বাড়ায়, সময় হলে ছেড়ে দেয়। |
| 134 | `private static byte a(int n)` | 5191–5199 | Entity নম্বর কোন পক্ষের বলে: 1–50 নিজের, 51–100 শত্রু, বাকি অন্য। |
| 135 | `final byte a(byte by, byte by2, byte by3, byte by4, byte by5)` | 5201–5324 | নতুন villager বানায়: খালি slot, জায়গা, বয়স, লিঙ্গ, skill, HP, নাম ইত্যাদি সব field বসায়; slot না থাকলে -1। |
| 136 | `final void a(byte by)` | 5326–5347 | Villager মরে গেলে পরিষ্কার করে: group থেকে সরায়, HP -1, মৃত্যু গোনে, effect দেয়। |
| 137 | `private void f(int n, int n2)` | 5349–5369 | Camera কোনো entity/building/animal-এর কাছে নিয়ে যায়। |
| 138 | `final void b(int n, int n2)` | 5371–5406 | নিজের সব villager-কে এক জায়গায় সরিয়ে আনে (teleport, script-এর জন্য অনুমান)। |
| 139 | `final void f(int n)` | 5408–5422 | বাছাই করা villager মরলে/সরলে বাছাই বাতিল করে। |
| 140 | `final void b(byte by)` | 5424–5437 | Villager-এর নামের index বসায় (বয়স/লিঙ্গ অনুযায়ী)। |
| 141 | `final void g(int n)` | 5439–5441 | নামের index বসানোর ছোট wrapper। |
| 142 | `private static byte b(int n)` | 5443–5451 | Building নম্বর কোন পক্ষের বলে: 1–30 নিজের, 31–60 শত্রু, বাকি অন্য। |
| 143 | `final byte a(byte by, int n, int n2, int n3, int n4, boolean bl, int n5)` | 5453–5580 | Building/object বসায়: খালি slot, জায়গা বৈধ কিনা, HP/level/type বসায়, map-এ দাগ দেয়, hut হলে থাকার জায়গা বাড়ায়; না পারলে ঋণাত্মক মান। |
| 144 | `final void c(int n, boolean bl)` | 5582–5660 | Building ভাঙে/সরায়: worker মুক্ত, map পরিষ্কার, থাকার জায়গা কমায়, গোনা ঠিক করে। |
| 145 | `private boolean a(int n, int n2, int n3, boolean bl)` | 5662–5673 | Building বসানোর জায়গা বৈধ কিনা যাচাই করে (সব tile খালি ও দেখা যায় কিনা)। |
| 146 | `private void a(int var1_1, int var2_2, boolean var3_3, boolean var4_4)` | 5678–5730 | Villager-কে building থেকে মুক্ত করে: অবস্থা/কাজ ফেরত বসায়। |
| 147 | `final void h(int n)` | 5732–5735 | Villager-কে বাছাই আর group দুটো থেকেই সরায়। |
| 148 | `final byte a(int n, byte by)` | 5737–5758 | Villager কোন building-এর worker তার slot খুঁজে দেয় (অনুমান)। |
| 149 | `private static boolean b(int n)` | 5760–5762 | নম্বরটা animal কিনা বলে (101–122)। |
| 150 | `final void b(int n, int n2, int n3, int n4)` | 5764–5792 | নতুন animal বানায়: খালি slot, ধরন/জায়গা/HP ইত্যাদি বসায়, map-এ দাগ দেয়। |
| 151 | `private static boolean c(int n)` | 5794–5796 | নম্বরটা resource node কিনা বলে (-61..-110)। |
| 152 | `final void a(int n, int n2, int n3, byte by)` | 5798–5814 | নতুন resource node বসায়: খালি slot, ধরন/জায়গা/পরিমাণ, map-এ দাগ। |
| 153 | `private static byte c(int n)` | 5816–5827 | Node-এর শ্রেণি বলে: -111..-116 এক ধরন, -117..-122 আরেক, -123 বিশেষ, বাকি অন্য। |
| 154 | `private boolean b(int n, int n2)` | 5829–5831 | Tile map-এর ভেতরে আছে কিনা বলে। |
| 155 | `private byte a(int n, int n2)` | 5833–5841 | Tile কতটা দেখা যায় বলে: 0 পুরো, 1 আংশিক, 2 দেখা যায় না (fog bitfield থেকে)। |
| 156 | `final void c(int n, int n2, int n3, int n4)` | 5843–5851 | এক এলাকার tile আবার আঁকার জন্য চিহ্ন দেয়। |
| 157 | `private void a(boolean bl, boolean bl2, boolean bl3, boolean bl4)` | 5853–5855 | UI layer চালু/বন্ধ করার ছোট wrapper (4টা layer)। |
| 158 | `private void a(boolean bl, boolean bl2, boolean bl3, boolean bl4, boolean bl5, boolean bl6, boolean bl7, boolean bl8, boolean bl9)` | 5857–5923 | কোন UI layer দেখাবে ঠিক করে, HUD-এর উচ্চতা আর দেখা tile সংখ্যা হিসাব করে। |
| 159 | `final void a(byte by, byte by2, byte by3, byte by4)` | 5925–5974 | Message queue-তে নতুন বার্তা যোগ করে; পুরনো বার্তার বয়স বাড়িয়ে মেয়াদ শেষ হলে সরায়। |
| 160 | `private void g(byte by)` | 5976–5987 | Level load করে: reset, map decode, শুরুর entity বসানো। |
| 161 | `private void aM()` | 5989–6071 | World reset: সব entity/building/group/message হিসাব মুছে শুরুর অবস্থা করে। |
| 162 | `private void aN()` | 6073–6147 | Map decode করে: RLE খুলে tile বসায়, বাধা/spawn/object চিহ্ন দেয়, ধার বন্ধ করে। |
| 163 | `private void aO()` | 6149–6158 | Level শুরুর সাজানো: শুরুর entity, cursor/camera জায়গা। |
| 164 | `private void aP()` | 6160–6187 | Level-এর শুরুর building/villager/animal data থেকে বসায়, শুরুর resource দেয়। |
| 165 | `static boolean a(Graphics graphics, Image image, int n, int n2, int n3, int n4, int n5, int n6, int n7)` | 6189–6197 | ছবির অংশ আঁকে (drawRegion), ভুল হলে false ফেরত দেয়। |
| 166 | `private static void a(Graphics graphics, int n, int n2, int n3, int n4)` | 6199–6201 | ভরা আয়ত আঁকে, screen-এর offset (11,8) যোগ করে। |
| 167 | `private boolean d(int n)` | 6203–6365 | RMS থেকে load করে: slot 0 settings, slot 1/2 পুরো খেলা; নষ্ট হলে মুছে আবার চেষ্টা। সফল হলে true। |
| 168 | `private boolean e(int n)` | 6367–6491 | RMS-এ save করে: slot 0 settings, slot 1/2 পুরো খেলা। সফল হলে true। |
| 169 | `final int a(int n, int n2)` | 6493–6495 | Random সংখ্যা দেয়: `(nextInt() & mask) % range`। |
| 170 | `private static long a()` | 6497–6499 | এখনকার সময় millisecond-এ দেয়। |
| 171 | `public final void hideNotify()` | 6501–6503 | Screen লুকালে pause ডাকে। |
| 172 | `public final void showNotify()` | 6505–6507 | Screen ফিরলে resume ডাকে। |
| 173 | `public final void d()` | 6509–6516 | Pause করে: hidden flag বসায়, গান থামায়। |
| 174 | `public final void e()` | 6518–6520 | Resume করে: hidden flag নামায়। |
| 175 | `private void aQ()` | 6522–6532 | গান চালু করে: অবস্থা অনুযায়ী track বেছে player বানায়, volume বসায়। |
| 176 | `private void aR()` | 6534–6540 | গান থামিয়ে player ছেড়ে দেয়। |
| 177 | `private void aS()` | 6542–6566 | Pause অবস্থায় অপেক্ষা করে; ফিরলে screen ফেরত আনে আর দরকার হলে গান আবার চালায়। |
| 178 | `private void m(int n)` | 6568–6627 | Cheat sequence (8,7,3,9,1) মেলায়; শেষ key অনুযায়ী flag/resource/জয় দেয়। |
| 179 | `static { ... }` | 6629–6635 | Static init: buffer array (4টা), minimap মাপ 38×53 বসায়। |

### javap-তে আছে, CFR `f.java`-তে নেই (3টা)

| # | Signature (javap) | javap line | সহজ বাংলায় কাজ |
|---|---|---|---|
| 1 | `private static void b(Graphics, int, int, int, int)` | 32862 | আয়তের সীমানা আঁকে (`drawRect`)। |
| 2 | `private static void c(Graphics, int, int, int, int)` | 32872 | Clip এলাকা বসায় (`setClip`)। |
| 3 | `private static void d(Graphics, int, int, int, int)` | 32882 | সরলরেখা আঁকে (`drawLine`)। |

## অমিলের তালিকা (variant পার্থক্য)

- শুধু CFR-এ field: `final String[] a` (54), `int bg` (338)।
- Static অমিল: CFR static কিন্তু javap নয় — `byte Q`, `byte R`, `int aW`; CFR নয় কিন্তু javap static — `byte af`, `byte ag`। (উপরে field table-এ CFR রূপটাই signature, অমিল নোটে বলা।)
- শুধু javap-তে method: উপরের 3টা Graphics helper। CFR-এর সব 178 method javap-তেও আছে (signature মিলিয়ে যাচাই করা)।
- Screen মাপ: CFR variant clip 396×490 (line 2175, 3016), javap variant ছোট — তাই pixel ধ্রুবক দুই variant-এ মিলবে না।

---

# Codemap Part 3 — ছোট class (`a`,`c`,`d`,`e`,`tribes`) + সব data file

> মূল JAR (v0.0.20, THQ, MIDP-2.0/CLDC-1.0) — শুধু পড়া হয়েছে, কিছু চালানো হয়নি।
> উৎস: `~/workspace/user/files/{a,c,d,e,tribes}.javap.txt`,
> `~/workspace/prehistoric-tribes/original-unzipped/`, আগের analysis
> (`GAME-STRUCTURE.md`, `ASSETS-CATALOGUE.md`, `ENEMY-AND-CODEMAP.md`) আর
> `keitaro-tools/*.md` (শুধু text পড়া; কোনো script/code চালানো হয়নি)।
> Binary ফাইল শুধু `file`/`od`/`strings` দিয়ে দেখা।
> নামগুলো obfuscated — একই নামের অনেক field/method আছে, type দিয়ে আলাদা করা।
> যেখানে নিশ্চিত না, **UNKNOWN** লেখা। Keitaro-র তথ্য 240×320 build-এর
> (v0.1.28) — এই JAR 176-wide variant, তাই আকার/সংখ্যা মিললে তবেই নেওয়া।

## Coverage (কতটা দেখা হয়েছে)

| জিনিস | সংখ্যা |
|---|---|
| Class এই part-এ | 5 (`a`,`c`,`d`,`e`,`tribes`) — `b`,`f` অন্য part-এ |
| Field মোট | 64 (`a` 2 + `c` 52 + `d` 2 + `e` 5 + `tribes` 3) |
| Method মোট (constructor সহ) | 40 (`a` 7 + `c` 12 + `d` 5 + `e` 10 + `tribes` 6) |
| Data file (class বাদে) | 27 (MANIFEST 1 + root 11 + ভাষা 5×3=15) |
| JAR-এ মোট entry | 34 (7 class + 27 data); `l3` নেই — নিচে কারণ |

Class আকার: `tribes.class` 1,268 · `d.class` 1,360 · `a.class` 2,097 ·
`e.class` 5,799 · `c.class` 9,071 byte। (বাকি দুইটা: `f` 100,026, `b` 123,805।)

---

## 1. `tribes` — MIDlet দরজা (entry point)

`public class tribes extends MIDlet implements Runnable`

### Field (3)
| Field | কাজ |
|---|---|
| `f a` | মূল game object; তৈরি হলে pause/resume/destroy এখানে যায় |
| `d a` | splash/loading পর্দা |
| `Display a` | ফোনের display |

### Method (6)
| Method | কাজ |
|---|---|
| `tribes()` | খালি constructor |
| `startApp()` | `f` থাকলে `f.e()` (resume); না থাকলে Display নিয়ে নতুন Thread-এ নিজেকে (`run()`) চালায় |
| `pauseApp()` | `f` থাকলে `f.d()` |
| `destroyApp(boolean)` | `f` থাকলে `f.b()`; boolean উপেক্ষা করে |
| `run()` | Splash ধারা: `d` বানায়, `d.a()` (ছবি 0), display-তে বসায়, 1000 ms ঘুম, আবার `d.a()` (ছবি 0), 2000 ms, ছবি নম্বর 1 (`l1`), `d.a()`, gc, 2000 ms, ছবি 2 (`l2`), `d.a()`, তারপর ছবি নম্বর **5** বসিয়ে `new f(this)` + `f.a()` — অর্থাৎ loading শেষ, game শুরু। 3/4 কখনো বসানো হয় না, তাই `l3`/`l4` ফাইলই নেই |
| `static a(int)` | `Thread.sleep(int)`; InterruptedException গিলে ফেলে। `f`-ও এটা ব্যবহার করে (frame timing) |

## 2. `d` — splash/loading পর্দা

`public final class d extends Canvas`

### Field (2)
| Field | কাজ |
|---|---|
| `byte a` | কোন ছবি দেখাবে (0,1,2; শেষে 5 = আর ছবি নয়) |
| `boolean a` | offscreen buffer তৈরি হয়েছে কিনা |

### Method (5)
| Method | কাজ |
|---|---|
| `d(tribes)` | `byte a=0`, `setFullScreenMode(true)`। `tribes` argument ব্যবহারই করে না |
| `paint(Graphics)` | `f.a[0]` (offscreen ছবি) আঁকে (-11,-8) অবস্থানে — 264×352 buffer-কে 240×320 পর্দায় কেন্দ্র করার offset |
| `a()` | প্রথমবার 264×352 offscreen Image + তার Graphics বানায় (`f.a[0]`,`f.a[0]` static array-তে)। `byte a<4` হলে সাদা রঙে (16777215) (11,8,240,321) ভরে `/l<byte>` ছবি (131,168)-এ মাঝখানে (anchor 3 = HCENTER\|VCENTER) আঁকে; তারপর `repaint()`। Exception গিলে ফেলে |
| `private static b()` | সাদা আয়তক্ষেত্র ভরার helper (11,8,240,321) |
| `keyPressed(int)` | খালি — splash-এ বোতাম কাজ করে না |

## 3. `a` — MIDI গান বাজানোর player

`public final class a implements PlayerListener` (MMAPI)

### Field (2)
| Field | কাজ |
|---|---|
| `VolumeControl a` | volume নিয়ন্ত্রণ (প্রতিবার `a(int)`-তে নতুন করে নেয়) |
| `Player a` | MIDI player; তৈরি ব্যর্থ হলে null থাকে |

### Method (7)
| Method | কাজ |
|---|---|
| `a(String)` | `/sa` থেকে কাটা অংশ নিয়ে player বানায়: byte array `f.w`, শুরু `f.f[f.f]` (short[] offset, byte index), দৈর্ঘ্য `f.e[f.f]`; String argument = MIME type, `Manager.createPlayer(stream, type)`; `realize()` + নিজেকে listener বসায়। সব Exception গিলে ফেলে |
| `private c()` | বাজানো শুরু: state 300 (PREFETCHED) হলে আগে `a()` (থামাও), state 400 (STARTED) না হলে `prefetch()` + `start()` |
| `a()` | থামানো: state 400 হলে `setMediaTime(0)` + `stop()` |
| `int a()` | player-এর state; player না থাকলে -1 |
| `b()` | বন্ধ করা: state 0 (CLOSED) না হলে `close()` |
| `a(int)` | Volume: 0 হলে থামায় (`a()`); নইলে বাজছিল না হলে `c()` দিয়ে শুরু করে `VolumeControl.setLevel(n*20)` — অর্থাৎ level 0–5 ধাপে (0,20,…,100) |
| `playerUpdate(Player,String,Object)` | `deviceUnavailable` এলে থামায়; `deviceAvailable` এলে আবার `c()` (শুরু) |

## 4. `e` — resource loader (সব data ফাইল লোড করে `f`-এ ভরে)

`public final class e` — নিজে কিছু রাখে না, সব `f`-এর field-এ লেখে।
Constructor-এর ধারা: `a() → c() → i() → d()` (pi0) `→ d()` (pi9) `→ b() → f() → e() → g() → h()`।
প্রায় প্রতি method-এর শুরুতে `System.gc()` + `Thread.yield()` (loading-এর ফাঁকে),
আর loading bar এগোতে `f.a(int)` ডাকে। Exception প্রায় সব জায়গায় গিলে ফেলে।

### Field (5)
| Field | কাজ |
|---|---|
| `f a` | মূল game object (সব লোড করা data এখানে যায়) |
| `short[] a` | `pd0`-র 36টা table-এর দৈর্ঘ্য (hardcoded): `{119,1291,162,162,2782,144,1069,6903,823,1721,5492, 119,1291,1291,1291,162,162,162,2782,2782,144,1069,1069,6903,6903,6903,823,1721,42,5492,5492,1810,1810,1810,1810,1810}` — প্রথম 11টা short table, পরের 25টা byte table |
| `byte a` | এখন কোন ছবির pack লোড হচ্ছে (0=pi0, 1=pi9, 2=pi8) |
| `byte[] a` | pack প্রতি সর্বোচ্চ ছবির সংখ্যা `{31,6,12}` |
| `String[] a` | pack-এর পথ `{"/pi0","/pi9","/pi8"}` — লক্ষ্য: pi9 আগে, pi8 পরে |

### Method (10)
| Method | কাজ |
|---|---|
| `e(f)` | উপরের table গুলো বসিয়ে ধারাবাহিকভাবে সব loader ডাকে (উপরে ধারা)। pi8 (index 2) এখানে লোড হয় **না** — পরে দরকারে লোড হয়; কে ডাকে তা এই 5 class-এ নেই (**UNKNOWN**, সম্ভবত `f`) |
| `private a()` | জায়গা বরাদ্দ: `f.b` = 11টা short table, `f.j` = 25টা byte table (দৈর্ঘ্য `short[] a` থেকে); `f.a` = 3 pack-এর Image array, `f.a[2]` = 1টা Image-এর জায়গা (pi8-এর জন্য আগে থেকে) |
| `private b()` | `/pd0` পড়ে: প্রথম 1 byte ফেলে দেয় (0x0B=11), তারপর 11টা big-endian short table (`readShort`) → `f.b`, তারপর 25টা byte table (`readByte`) → `f.j`। শেষে দুইটা হিসাব: `f.aV` = একটা tile-এর প্রস্থ+9 জাতীয় মান (`f.j[23][ f.b[10][ f.b[9][548]&8191 ]&8191 ]+9`), `f.aU=(240-2*f.j[1][1010])/f.aV` (minimap/পর্দায় কয়টা tile ধরে — **INFERRED**) |
| `private c()` | পর্দার layout table: `f.A=288` (ভেতরের প্রস্থ?), `f.O=11`, `f.P=(288-1)/16+1=18`, অর্ধেক মান `f.y=5,f.A=9,f.C=5,f.D=9` (byte)। 13টা "screen/buffer" সংজ্ঞা: প্রস্থ `f.a[13]={264,264,240,240,240,240,68,240,68,63,240,240,240}`, উচ্চতা `f.b[13]={352,304,22,48,22,48,55,86,49,55,38,0,0}`, x-offset `f.c[13]={0,0,304,304,326,326,0,326,0,0,326,0,0}`, y-offset `f.d[13]={0,16,0,0,298,272,0,234,0,0,282,320,0}`, কোন buffer-এ আঁকবে `f.c[13]byte={0,1,0,0,0,0,2,0,2,2,0,0,0}`, `f.d[13]byte={0,0,6,0,…}` (শুধু index 2-তে 6; কাজ **UNKNOWN**)। তারপর offscreen ছবি বানায়: buffer 1 = 264×304, buffer 3 = 264×304, buffer 2 = 79×63, প্রতিটার Graphics সহ। `f.bb=f.b[2]=22` |
| `private d()` | ছবির pack লোড: `String[] a[byte a]` ফাইল পুরোটা 62,502 byte buffer-এ পড়ে (240-build-এর pi0 আকার — এখানে ছোট হলেও চলে), তারপর একে একে: 2-byte big-endian দৈর্ঘ্য, প্রথম byte 0xFF হলে শেষ; PNG অংশ থেকে `Image.createImage(bytes,offset,len)`। সর্বোচ্চ `byte[] a[pack]`টা, কিন্তু শুধু index <27 সংরক্ষণ করে; বাকিগুলো পড়ে এড়িয়ে যায়। ফল `f.a[pack][]`-এ |
| `private e()` | Text ব্যবস্থা তৈরি: `f.a = new c(f)`; `c`-র buffer বরাদ্দ — `c.f[122]` byte (ভাসমান সংখ্যার মান), `c.e[33]` byte, `c.b[33][25]` + `c.c[33][25]` byte (অক্ষরের সারি/কলাম), `c.d[33]` byte, `c.d/c.e/c.f[33]` short, `c.g/c.h[250]` short (লাইনের শুরু/প্রস্থ)। শেষে `c.b(0)` — `s` লেখা লোড |
| `private f()` | `/a` ফাইল পড়ে (balance/game data): 312টা record, প্রতিটা `[LE u16 দৈর্ঘ্য][data]`; সব data একসাথে `f.a[17638]` byte blob-এ, record শুরুর offset `f.a[312]` short-এ। তারপর 5টা group: `[LE u16 সংখ্যা][ততগুলো LE u16 মান]` → `f.b[570]` short (বরাদ্দ দ্বিগুণ, আসল মান 285টা — Keitaro অনুযায়ী fixed-point গণিতের table), group offset `f.c[5]` short |
| `private g()` | `/sa` গান: দৈর্ঘ্য `f.e={8014,6315,5648,3405,3234}`, শুরু `f.f={0,8014,14329,19977,23382}` (static), পুরো 26,616 byte `f.w`-তে পড়ে; `f.b[6]={0,1,2,3,4,4}` — 6 অবস্থায় কোন গান বাজবে তার map (কোন অবস্থা কোনটা **UNKNOWN**) |
| `private h()` | `/ma` map: 10টা map-এর শুরু offset `f.h={0,2545,6965,10649,15487,22633,27261,31708,35466,39214}`, পুরো 42,381 byte `f.v`-তে পড়ে (decode পরে `f` করে) |
| `private i()` | বাকি বরাদ্দ + MANIFEST পড়া: `f.e[9983]` byte, `f.b[96][96]` + `f.c[96][96]` byte (map grid দুইটা), `f.a[3][4]` int। `MIDlet-Version` → `f.a` String (version), `GameLinkEnabled=="true"` → `f.d` boolean, `Cheat-Support=="on"` → `f.a` boolean; GameLink চালু থাকলে `f.U=1` |

## 5. `c` — লেখা (text) লোড + bitmap font দিয়ে আঁকা

`public final class c` — 3 ধরনের লেখা: type 0=`s` (menu/নাম), 1=`t`
(সাহায্য/খবর), 2=`d0` (গল্প/সংলাপ, টুকরো টুকরো লোড হয়)।
অক্ষর আসল Unicode নয় — `/a` ফাইলের record 280-র map দিয়ে প্রতিটা
byte font-এর glyph নম্বরে বদলে যায়। বিশেষ glyph মান: 126 = ফাঁক (space),
127 = লাইন ভাঙা, 90–112 = ছবি/icon (প্রস্থ 15), 113–125 = সংখ্যা বসানোর
জায়গা (placeholder), 42-এর পরে 90–111 এলে সেটাও placeholder জাতীয়
(ঠিক অর্থ **UNKNOWN**)। Font-এর মাপ `/a` record 281+style (style 0,1,2 =
3 রঙ/ধরন), 283/284 = glyph-এর ছবিতে অবস্থান, 285 = উঁচু অক্ষরের y-সংশোধন।

### Field (52)
| Field | কাজ |
|---|---|
| `f a` | মূল game object |
| `byte[] a` / `short[] a` | `/a` blob + record offset (`f`-এরটাই, ভাগ করে নেওয়া) |
| `byte[] b` (1674) / `short[] b` (230) | `s` লেখার glyph + প্রতি টুকরোর শুরু offset (229 টুকরো + 1) |
| `byte[] c` (37488) / `short[] c` (310) | `t`+`d0` একই buffer-এ: `t` আগে (72 টুকরো), তারপর `d0`-র টুকরো; offset তালিকা ভাগ করা |
| `byte[][] a` | `{b,c,c}` — type দিয়ে buffer বাছাই (1 আর 2 একই) |
| `short[][] a` | `{b,c,c}` offset সংস্করণ |
| `String[] a` | `{"/s","/t","/d"}` ফাইলের নামের শেষাংশ |
| `byte[][] b` / `byte[][] c` (33×25) | পর্দায় সাজানো লেখার প্রতি অক্ষরের কলাম (`glyph%30`) / সারি (`glyph/30`); 126 হলে সারির জায়গায় 126-ই থাকে |
| `byte[] d` (33) | প্রতি সাজানো লেখার অক্ষর সংখ্যা |
| `short[] d` (33) | প্রতি লেখার মোট প্রস্থ (pixel) |
| `short[] e` (33) | প্রতি লেখার x অবস্থান |
| `short[] f` (33) | প্রতি লেখার y / পরিচয় নম্বর (ভাসমান লেখায় entity id) |
| `byte[] e` (33) | প্রতি লেখার style (0,1,2) |
| `byte a` | সাধারণ লেখার slot গণনা (0–12, মোট 13টা slot) |
| `byte b` | ভাসমান লেখার slot গণনা (13–32, মোট 20টা, ঘুরে ঘুরে) |
| `byte c` | ভাসমান slot-এর মাথা (সবচেয়ে পুরনো) |
| `byte[] f` (122) | ভাসমান সংখ্যার মানের সারি (122টা জায়গা; কে ভরে তা `b`/`f`-এ, **UNKNOWN** এখানে) |
| `InputStream a` | লেখা ফাইল পড়ার stream (পড়া শেষে null) |
| `int a,b,c,d,e` | scratch: loop গণনা / এখনকার byte / লেখার অবস্থান / টুকরো নম্বর / loop |
| `int f` | এখন লোড করা `d0` টুকরোর নম্বর (শুরু -1) |
| `int g` | চাওয়া সংলাপের যুক্তিগত (logical) নম্বর |
| `int h` | এখনকার slot নম্বর |
| `byte d` | এখনকার glyph |
| `int i,j` | পাশাপাশি লেখার প্রস্থ যোগ / শুরুর slot |
| `int k,l` | loop গণনা / অক্ষর নম্বর |
| `int m,n` | আঁকার x / y অবস্থান |
| `int o,p,q` | glyph প্রস্থ / আগের প্রস্থ / আঁকার আসল x |
| `short[] g` (250) / `short[] h` (250) | মোড়ানো (wrapped) লেখার প্রতি লাইনের শুরুর অক্ষর / x অবস্থান |
| `int r,s,t` | লেখার উপর-বাম y / style / একবারে দেখানো লাইন সংখ্যা |
| `int u,v,w,x,y` | মোট লাইন / পড়ার অবস্থান / ভাঙার জায়গা / লাইনের প্রস্থ / ভাঙার সময় প্রস্থ |
| `int z,A` | glyph সারি / কলাম (আঁকার সময়) |

### Method (12)
| Method | কাজ |
|---|---|
| `c(f)` | buffer বরাদ্দ (উপরে মাপ), `byte[][]/short[][] a` সাজানো, নাম `{"/s","/t","/d"}`, `byte a=0`, `int f=-1`, `/a` blob/offset `f` থেকে নেওয়া |
| `a()` | Reset: slot 13–32-এর y=0, `byte b=byte c=0`, `byte[] f`-এর 122টা মান 0 |
| `a(int)` | সংলাপ বাছাই: `f.w=-1`, `g=argument`; `/a` record 308–309-এর সীমা তালিকা খুঁজে কোন `d0` টুকরো লাগবে বের করে; বদলালে `b(2)` দিয়ে লোড |
| `b(int)` | লেখা ফাইল লোড: পথ `"/"+ভাষা নম্বর (f.a static byte)+নাম[type]`; type 2 হলে শেষে টুকরো নম্বর যোগ (`/0/d0`, `/0/d1`… — এই JAR-এ শুধু `d0` আছে, তাই টুকরো সবসময় 0 হতে হবে)। Byte ধরে পড়ে: `\|`(124) এলে নতুন টুকরোর offset লেখে; byte 31 এলে তার জায়গায় version String (`f.a`, যেমন "0.0.20") বসায়; বাকি সব byte record 280 map দিয়ে glyph বানিয়ে buffer-এ রাখে। type 0/1 শুরু থেকে, type 2 `t`-এর শেষ (টুকরো 71-এর পর) থেকে লেখে |
| `a(int,int,int,String,int)` | যেকোনো String আঁকার জন্য সাজায়: অক্ষর glyph বানিয়ে `s` buffer-এর শেষ টুকরোতে (228 নম্বর, খালি রাখা) লেখে, তারপর নিচের `a(5 int)` ডাকে। Argument: x,y,সারিবদ্ধতা (align), লেখা, style |
| `a(int,int,int,int,int)` | `s`-এর একটা টুকরো পর্দার সারিতে সাজায়: x,y,align (0=বাম,1=মাঝ,2=ডান জাতীয় — প্রস্থ×align/2 বিয়োগ), টুকরো নম্বর, style। y=-100 হলে ভাসমান slot (13+) নেয়, নইলে সাধারণ slot (0–12; ভরা থাকলে বাদ)। প্রতি অক্ষরের সারি/কলাম ও মোট প্রস্থ হিসাব করে। টুকরো 97 হলে পাশে দুইটা icon-ও আঁকতে বলে (`f.a(1041/1047,…)`) — 97 কোন লেখা **UNKNOWN** |
| `a(int,int,int,int,int,int,int)` | সর্বোচ্চ 3টা `s` টুকরো পাশাপাশি এক লাইনে সাজায় (নম্বর -1 হলে বাদ), শেষে পুরো লাইন align করে |
| `a(Graphics)` | সাজানো সাধারণ লেখা (slot 0–`byte a`) আসলে আঁকে: প্রতি অক্ষর font ছবি `f.a[0][25+style]` থেকে কেটে `f.a(Graphics,Image,…)` দিয়ে বসায়; 126 হলে ফাঁক; উঁচু অক্ষরে (কলাম ≥14) y সংশোধন। শেষে `byte a=0` (সারি খালি)। **সতর্কতা:** এই JAR-এর pi0-তে ছবি 0–25 মাত্র (font=24, সংখ্যা=25); 25+style-এর 26/27 নম্বর ছবি নেই (null) — 240-build-এ font 25 থেকে শুরু। এই variant-এ লেখা আদৌ দেখা যায় কিনা **UNKNOWN** (null ছবি `f.a` সামলায় কিনা `f` part-এ যাচাই বাকি) |
| `b()` | ভাসমান সংখ্যা এগিয়ে নেয়: প্রতি ভাসমান slot-এর y বাড়ায় (`y+=y/4+1`), y≥15 হলে slot ছেড়ে দেয়; তারপর `byte[] f`-এর মানগুলো থেকে একে একে (প্রতি 3 tick-এ একটা করে, `f.c%3` মিললে) "+N"/"-N" লেখা ভাসমান slot-এ তোলে — ধনাত্মক হলে style 2, ঋণাত্মক হলে index ≤50-তে style 1 নইলে 0 (রঙের অর্থ **INFERRED**) |
| `a(int,int,int)` | একটা entity-র মাথার উপর তার ভাসমান লেখা আঁকে: যেসব ভাসমান slot-এর পরিচয় = প্রথম argument, সেগুলো (x,y)-তে সামান্য কাঁপুনি (`f.a(255,5)-2`) আর ওঠার উচ্চতা (`y-5-2*slotY`) সহ সংখ্যার ছবি `f.a[0][26]` থেকে আঁকে — উপরের সতর্কতা এখানেও (26 নম্বর ছবি এই pack-এ নেই) |
| `b(int,int,int,int,int,int,int)` | লম্বা লেখা মোড়ানো (word-wrap) হিসাব: x,y,প্রস্থ,উচ্চতা,টুকরো নম্বর,align,style। টুকরো ≥71 হলে সংলাপের আসল টুকরো বের করে (`/a` record 309 + `g`)। শব্দ ভাঙার জায়গা খোঁজে (126 ফাঁক, 127 লাইন-ভাঙা, 70/73/78 বিরামচিহ্ন), প্রতি লাইনের শুরু `g[]`/x `h[]`-তে রাখে; align 3 হলে লেখা উল্লম্বভাবে মাঝখানে। ফল: `r`=শুরুর y, `s`=style, `t`=দেখানো লাইন, `u`=মোট লাইন |
| `a(Graphics,int)` | মোড়ানো লেখা আঁকে, argument = প্রথম লাইন (scroll): `t`টা লাইন পর্যন্ত, লাইন উচ্চতা 17। 113–125 placeholder এলে তার বদলে সংখ্যা বসায় (`f.a[pd0 short table][মান-113]` — কোন সংখ্যা কোনটা **UNKNOWN**), দুই পাশে (x=24 ও x=216) একই সংখ্যা — সম্ভবত দাম/পরিমাণের দুই কলাম (**INFERRED**)। 90–112 হলে icon আঁকে (`f.a(560+মান-90,…)`). শেষে scroll তীর দেখাবে কিনা `f.Q` (উপরে আরও আছে) / `f.R` (নিচে আরও আছে) বসায় |

---

## 6. Data file সবগুলো (27টা)

### 6.1 Root ফাইল (12টা, MANIFEST সহ)

| ফাইল | আকার (byte) | Format / ভেতরে যা আছে | কে পড়ে |
|---|---|---|---|
| `META-INF/MANIFEST.MF` | 578 | Text: নাম Prehistoric Tribes, version 0.0.20, vendor THQ, MIDlet-1 `tribes` + icon.png, MIDP-2.0/CLDC-1.0, Created-By Metaflow, Cheat-Support Off, Content-Folder Games, GameUrl en/de/fr/es/it (wap.thqwireless.com), GameLinkEnabled false | ফোনের Java; `e.i()` version/GameLink/Cheat পড়ে |
| `a` | 18,842 | Game-এর সব সংখ্যা (balance): 312 record `[LE u16 দৈর্ঘ্য][data]`, blob মোট 17,638 byte; তারপর 5 group LE u16 মান (122+121+6+24+12=285টা, fixed-point table — Keitaro)। Record-এর মধ্যে: 138=ঘরের হিসাব (24×26), 149=map মাপ, 150=শুরুর cursor, 197=map RLE নিয়ম, 248=level→map, 280=অক্ষর→glyph map, 281–285=font মাপ, 308/309=সংলাপ সীমা। বাকি record-এর পুরো তালিকা অন্য part-এ (`b`/`f`) | `e.f()` লোড; `b`,`c`,`f` ব্যবহার |
| `ma` | 42,381 | 10টা map, RLE চাপা: byte <250 = সরাসরি tile, 250+k = record 197-র নিয়মে একই tile বারবার (দৈর্ঘ্য {4,4,2,2,2,2}, tile {3,0,43,6,3,0}); tile ≤8 হলে load-এ +0..2 এলোমেলো বদল। Map শুরুর offset `e.h()`-তে hardcoded | `e.h()` লোড, `f` decode |
| `pd0` | 96,929 | ছবি/animation-এর হিসাব (balance নয়): 1 byte header (0x0B=11), 11টা BE short table (20,668 মান), 25টা byte table (55,653 মান) — sprite group, frame, tile ধর্ম (blocked ইত্যাদি)। **অমিল:** hardcoded দৈর্ঘ্য অনুযায়ী মোট হওয়ার কথা 96,990 — ফাইল 61 byte ছোট (240-build-এর সমান নয়)। কোন table ছোট **UNKNOWN**; loader শেষে গিয়ে Exception গিলে ফেলবে, শেষের মান শূন্য থাকতে পারে | `e.b()` লোড, `f` আঁকে |
| `pi0` | 47,562 | ছবির pack: `[BE u16 দৈর্ঘ্য][PNG]` পরপর, শেষে 0xFF। 26টা PNG (8-bit palette): UI icon, ঘর, মুখ, জমির কিনারা, শরীর, গুহা/পাহাড়, গাছ, জমির tile, মাথা, জিনিসপত্র, পাথর, panel, ছায়া/প্রভাব, হাত-পা ×2, মেঘ, পাহাড়ের সারি, logo, সম্পদের স্তূপ, ছোট জন্তু, তারা, শুয়োর, বাঘ জাতীয়, হরিণ জাতীয়, font (129×28), সংখ্যার সারি (70×24)। শেষে 9 byte বাড়তি | `e.d()` (pack 0) |
| `pi9` | 8,597 | একই pack format, 6টা PNG: pi0-র শরীর/মাথা×3/হাত-পা×2-এর অন্য রঙের সংস্করণ (অন্য tribe/শত্রু — কোনটা কার **UNKNOWN**)। শেষে 1 byte বাড়তি | `e.d()` (pack 1) |
| `pi8` | 83,330 | একই pack format, 12টা PNG: গল্পের ছবি (উপত্যকা, বরফ, গুহায় আগুন, তাঁবু বানানো, যোদ্ধা, উৎসব, মরুভূমি যাত্রা, আগ্নেয়গিরি, হ্রদ, ভোজ, জয় 124×140, হার 151×110)। Startup-এ লোড হয় না, পরে দরকারে — ডাকার জায়গা এই part-এ নেই (**UNKNOWN**)। শেষে 1 byte বাড়তি | সম্ভবত `f` (যাচাই বাকি) |
| `sa` | 26,616 | 5টা MIDI গান এক ফাইলে জোড়া: দৈর্ঘ্য {8014,6315,5648,3405,3234}, শুরু {0,8014,14329,19977,23382}। প্রথমটা Standard MIDI format 1, 6 track, 480 ppq, লেখা "main theme 1-2", তারিখ 2007.12.01; অন্যগুলোতেও "Barbarian WALTZ3" জাতীয় নাম `strings`-এ দেখা যায় | `e.g()` লোড, `a` class বাজায় |
| `l0` | 1,210 | PNG 176×51, THQ Wireless logo | `d.a()` (`/l0`) |
| `l1` | 1,278 | PNG 144×86, Gear Games logo | `d.a()` (`/l1`) |
| `l2` | 17,088 | PNG 176×220, title পর্দা (logo, তাঁবু, পরিবার, বাঘের বাচ্চা) | `d.a()` (`/l2`) |
| `icon.png` | 828 | PNG 26×26, app icon (গুহামানব পরিবার) | শুধু MANIFEST |

`l3` নেই কারণ `tribes.run()` ছবি নম্বর 0→1→2→5 যায়; 3/4 কখনো চাওয়া হয় না।

### 6.2 ভাষার ফাইল (15টা) — folder 0–4

প্রতিটা folder-এ 3 ফাইল, সবই `|` দিয়ে ভাগ করা টুকরো, newline নেই,
সব ছোট হাতের অক্ষরে। উচ্চারণচিহ্ন (accent) আসল অক্ষর নয় — `\ ] ^ _ $ \``
জাতীয় চিহ্ন দিয়ে বদলানো (font glyph map-এ ঠিক হয়)। Byte 31 = version
বসানোর জায়গা। টুকরোর সংখ্যা সব ভাষায় সমান (নিজে গুনে যাচাই):
`s` 229 (228টা `|`), `t` 72 (71টা), `d0` 236 (235টা)।

| Folder | ভাষা (প্রমাণ: প্রথম টুকরো) | `s` | `t` | `d0` |
|---|---|---|---|---|
| 0 | English ("armoury\|gym\|hut…") | 1,734 | 2,576 | 28,921 |
| 1 | Français ("armurerie\|gymnase\|hutte…") | 1,710 | 2,941 | 32,196 |
| 2 | Italiano ("armeria\|palestra\|capanna…") | 1,833 | 3,227 | 34,332 |
| 3 | Deutsch ("waffenschmiede\|sportsta^tte\|hu^tte…") | 1,821 | 3,086 | 32,986 |
| 4 | Español ("armeri\\a\|gimnasio\|caban_a…") | 1,887 | 3,095 | 31,998 |

ভাষার নাম নিজেরাই `0/s`-এর 93–97 নম্বর টুকরোতে
(english/franc[ais/italiano/deutsch/espan_ol) — তাই ভাষা বাছার পর্দা
সবসময় English folder থেকে আসে (**INFERRED**, Keitaro-ও তাই বলে)।
MANIFEST-এর GameUrl ক্রম (en/de/fr/es/it) folder ক্রমের সঙ্গে মেলে না।

**প্রতি ফাইলের ভেতরে:**
- `s` (229): 0–11 ঘরের নাম, 12–20 অস্ত্র/ফাঁদ, 21–78 menu/কাজের নাম
  (build, call to arms, upgrade…), 79 hard, 80 warning, 81 main menu,
  82 pause menu, 83–92 map-এর 10 নাম (outside, revenge, escape, wastelands,
  a new home, great lake, desert pass, forest belt, slaughter, plot of land),
  93–97 ভাষার নাম, 98–104 score/about/controls/game play/villagers/tutorial/
  the end, 105–227 মানুষের নাম (chief, shaman, cannibal, তারপর গ্রামবাসীর
  নাম banka, bunki…),
  228 খালি (চলতি String বসানোর জায়গা)।
- `t` (72): 0–11 ঘরের বর্ণনা, তারপর সাহায্য/খবর (জয়-হার, save-এর সতর্কতা
  শেষের দিকে: "…lost! continue?", "game saved.", "please wait",
  "pass the tutorial first!")। 71 নম্বর থেকে সংলাপের টুকরো শুরু হয়
  buffer-এ (ফাইলে 71-ই শেষ)।
- `d0` (236): গল্প/সংলাপ — আগের analysis অনুযায়ী 0–17 শুরু গল্প
  (বরফ যুগ, Avnotaklu tribe), 18–84 tutorial সংলাপ, 85–212 mission-এর
  মাঝের গল্প, 213–228 জাদু/upgrade, 229 controls, 230–231 খেলার ব্যাখ্যা,
  233 credits, 234 score-এর নাম। কোন সংলাপ কোন level-এর **UNKNOWN**।

কে পড়ে: `c.b(type)` — পথ `/{ভাষা}/s`, `/{ভাষা}/t`, `/{ভাষা}/d{টুকরো}`।
ভাষা নম্বর `f`-এর static byte-এ থাকে (কে বসায় তা `f` part-এ)।

---

## 7. অজানা / অমিলের তালিকা (UNKNOWN)

1. `pd0` 61 byte ছোট — কোন table-এ কম, আর এই variant-এ loader-এর
   hardcoded দৈর্ঘ্য দিয়ে পড়লে শেষের table গুলো ঠিক থাকে কিনা।
2. Font ছবির নম্বর অমিল: code `pi0[25+style]` ও `pi0[26]` চায়, এই pack-এ
   font=24, সংখ্যা=25, মোট 26টা ছবি। লেখা আঁকা এই variant-এ কাজ করে কিনা।
3. `pi8` কে, কখন লোড করে (এই 5 class-এ নেই)।
4. `e.c()`-র `f.d[13]byte`-এর কাজ; `f.b[6]` গানের map-এর 6 অবস্থা।
5. `c`-র placeholder 113–125 কোন সংখ্যা বসায়; টুকরো 97-এর icon জোড়া;
   42+90–111 জোড়ার ঠিক অর্থ।
6. `c.byte[] f` (ভাসমান সংখ্যার মান) কে ভরে — `b`/`f` part-এ দেখতে হবে।
7. `/a`-র 312 record-এর পুরো অর্থ এই part-এ নয় (শুধু `c`/`e` যেগুলো
   ছোঁয় সেগুলো দেওয়া); বাকি `b`/`f` codemap-এ।
8. Keitaro-র সংখ্যা 240-build-এর: pi0 62,502/27 ছবি, pi8 129,809,
   pd0 96,990 — এই JAR-এ যথাক্রমে 47,562/26, 83,330, 96,929।
   `ma` (42,381), `a` (18,842), `sa` (26,616), `pi9` (8,597) আকারে সমান
   (byte-হুবহু এক কিনা hash ছাড়া বলা যাবে না)।
