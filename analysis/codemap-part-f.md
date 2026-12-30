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
