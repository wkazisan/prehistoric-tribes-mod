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
