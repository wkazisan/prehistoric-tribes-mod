# Java port build report — 31 Dec 2026

Zisan: "eita dekhe compile kor r bana, se niscoy vul bole nai"
Private personal only. Repo stays private, nothing public uploaded.
Also read: prehistoric-tribes-sidechat-export.json (other AI session export, FreeAI) — context only.

## 1. As-is compile (Temurin JDK 21, downloaded to tools/)
75 errors (compile-as-is.log): no MIDPStub class at all, javax.microedition.* missing,
duplicate JFrameFrame, missing c/d + 4 screen classes, E:\Opencode paths, type errors.
So other AI claim "faithful working" was wrong — but structure/notes were usable.

## 2. Fixes (src/, original kept in src-original/)
- javax.microedition stubs: midlet/lcdui/media/rms (RecordStore file-backed, Manager MIDI player)
- game.system.MIDPStub (resource loader) + MIDPCanvas; duplicate JFrameFrame removed
- game.c (text, AWT fallback) + game.d (canvas) + 4 screen placeholders from records
- Wiring: JFrameFrame constructs stub→e(loadAll)→b→a→c→f; Enter starts game; keys forwarded
- Data from original-unzipped v0.0.20 into data/ (bundled in jar): pd0/a/ma/pi0/pi8/pi9/sa/l0-l2/icon + 0-4 lang
- e: real PNG-pack parse (BE u16 len+PNG; pi0 26+4 placeholder, pi8 12, pi9 6), sa split 5 MIDI by MThd,
  ma RLE decode verified (q0 40x32, 1280/1280 tiles), q0 spawn 9 villagers + chief hut (6,11)
- f: menu draws real pi8 art; terrain from real tile grid (colour families, not pi0 composite sprites yet)

## 3. Test
- javac clean, 0 errors (compile-clean.log), 32+ classes
- Headless xvfb run: data loads, menu+game screenshots, 100 sim ticks, save/load RMS — HEADLESS TEST OK
- Jar run also tested from PrehistoricTribes.jar

## 4. Package
- PrehistoricTribes.jar (364K, data bundled) + run.bat + build.sh + README-BANGLA.md
- PrehistoricTribes-java-port.zip (836K) — Drive folder Prehistoric Tribes, id 1Cg2H9BDp6uevKS1-IjQe72CgVdfuLB0-
- Run: Java 17+, double-click run.bat or `java -jar PrehistoricTribes.jar`, Enter = play

## 5. Honest gaps vs original
- b/f many methods empty/comment-only (uploaded skeleton, ~55-60% comments)
- Tile/villager/building drawing simplified shapes; pi0 composite sprite composer not done
- pd0/a tables loaded raw, not fully parsed into logic; only q0 setup; no enemy/build/orders UI yet
- Music: sa MIDI split done, playback via Manager stub, not wired to game states
- Font: AWT fallback, original pi0[24] bitmap font not implemented (240-build indexing trap noted in DATA-SPEC)
- Uploaded code was v0.1.28-based; data here is Zisan v0.0.20 — conflicts noted, not claimed verified

## Finish (31 Dec, "to shesh kor")
New clean engine src/game/{Data,Sim,PrehistoricTribesWindows}.java (old skeleton in src-skeleton-v1/).
Real extracted pi0/pi8/pi9 sprites bundled in assets/ (518 PNG: tiles/buildings/villager 8-dir/animals/icons/story),
all 12 levels q0-q11 from original ma/setup/stock (q1/q6 carryover tribe brought standalone),
villager needs/AI/gather/cook/build/train/craft/heal/disco, enemy AI build/arm/defend/waves,
melee+ranged combat projectiles, animals spawn/hunt/flee, breeding, disease, fog+minimap,
menus/options/help/about/story/pause, BUILD parchment bar, save/load 6 slots, sa MIDI music.
Compile clean JDK21, jar 1.3MB, --test HEADLESS TEST OK (12 levels, 100s sim, combat kill,
construction, save/load roundtrip, 4 screenshots).
Plan changes NOT applied (pending separately), except all levels unlocked.
