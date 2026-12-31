# SPEC-CURRENT — java-port as it stands

Inspected 2026-12-31, read-only (no code changed, nothing rebuilt/re-run):
`src/game/*.java` (13 files), `src/game/system/*.java` (3 files), `build.sh`, `run.bat`,
plus `data/` file sizes and a byte-level re-walk of the pack formats to confirm counts.
`src/javax/**` (MIDP stubs) was **not** inspected except where `game` code calls it.

Line counts: `a` 317, `b` 1478, `c` 19, `d` 15, `e` 607, `f` 947, `tribes` 126,
`PrehistoricTribesWindows` 74, `HeadlessTest` 33, 4 screen placeholders 8 each;
`system/JFrameFrame` 643, `system/MIDPCanvas` 26, `system/MIDPStub` 42.

**Headline:** comments in `a/b/e/f` describe the *original* game; much of the body is
comment-only. What actually executes is: real PNG-pack decode, real `ma` tile RLE,
real `sa` split, raw bytes kept for `pd0/a/ma/sa`, a simplified sim in `b`, and a
simplified colour-block renderer + menu in `f`. Details below are code, not comments.

---

## 1. `game.e` — what it already parses

Entry: `public e(MIDPStub stub)` (stores stub only; stub is never used inside `e` —
all loading is via the static `MIDPStub.loadResource(String)`), then
`public void loadAll()` which calls, in order, the private loaders
`loadPD0() → loadAFile() → loadMAFile() → loadPIFiles() → loadSAFile() →
loadLevelFiles() → setupGrids()`. Every loader catches `Exception`, prints a stack
trace, and continues — a missing/corrupt file does **not** abort `loadAll()`.

Public raw fields (the only generally usable data out of `e` besides §1.4/1.5):

```java
public byte[] rawPd0, rawA, rawMA, rawSA;
public java.awt.image.BufferedImage[] pi0Images, pi8Images, pi9Images;
```

### 1.1 `pd0` — NOT parsed (raw only)

- `loadPD0()` loads `pd0` (actual file 96,929 bytes; header comment says 96,990 —
  stale) into `rawPd0`, sets private `pd0Size`, and allocates
  `pd0ShortTables = new short[36]` and `pd0ByteTables = new byte[25]`, both left
  **all-zero**. The body literally ends `// TODO: Parse actual pd0 binary data`.
- So: **no pd0 tables are available anywhere** — not the 11 BE-short tables, not the
  25 byte tables, and there is no accessor for the zero arrays either (both private,
  no getter). Anyone needing pd0 must parse `assets.rawPd0` themselves.
- `b.setPD0Tables(...)` exists (§2) but nothing ever calls it; `b`'s own pd0 arrays
  are zero-filled `short[42]/[138]/[30]/[30]`.

### 1.2 `a` — length-walked, nothing stored

- `loadAFile()` loads `a` (18,842 bytes) into `rawA`, then walks LE-u16-length
  blocks (`len = b[off] | b[off+1]<<8`, skip `len` bytes), capped at 570 iterations.
  On the current file the walk consumes the file exactly in **314 blocks**
  (header comment says 312 — stale), e.g. block lengths 280–285 = 128,63,63,6,6,6;
  block 308 len 1, block 309 len 76.
- **No block content is stored**: private `aShortBlocks = new short[570]` stays zero;
  the 280–285 / 308 / 309 branches are empty comments. Private `aNumBlocks` (=314),
  `aLanguageOrder = {0,1,2,3,4}`, `aFontCharmap` (null), `aStoryThresholds` (null)
  have no getters. Only usable output: `rawA` + the stdout line `/a file loaded: 314 blocks`.
- Language folders `data/0..4/{d0,s,t}` are never loaded by any `game` code.

### 1.3 `ma` — chunk-copied privately + one real tile decoder

- `loadMAFile()` loads `ma` (42,381 bytes) into `rawMA` and copies 10 chunks at
  hardcoded offsets `{0,2545,6965,10649,15487,22633,27261,31708,35466,39214}`
  into private `byte[][] maChunkData` (no getter). No RLE decode happens here.
- The real decode is the public method (also called by `setupGrids()` for q0):

```java
public short[][] decodeLevelTiles(int q)
```

  Hardcoded tables inside: `piece={0,0,1,2,3,4,4,5,6,7,8,9}`,
  `size={{40,32},{64,48},{64,80},{64,64},{64,96},{64,96},{96,96},{96,64},{80,80},{96,48},{48,96},{64,64}}`
  (w×h per q), same 10 offsets, run codes `250+k → runLen={4,4,2,2,2,2}`,
  `runTile={3,0,43,6,3,0}`. Stream: byte `<250` = literal tile, `>=250` = run.
  Fills row-major `short[h][w]`, stops at `w*h` tiles or chunk end, prints
  `ma q<q> decoded <idx>/<w*h> tiles <w>x<h>`. Uses `rawMA` if set, else reloads `ma`.
  Verified against current `ma`: every q0–q11 fills exactly `w*h` (q0 stops early at
  stream byte 1102 of chunk 0; q1 consumes all of chunk 0; q5 stops early in chunk 4,
  q6 consumes it whole — same-piece pairs are prefix/full reads of one stream).
  No border forcing, no 175–231 special-casing in code (comments only).
  `q` outside 0–11 → `ArrayIndexOutOfBoundsException` (no bounds check).
- `setupGrids()` sets `tileGrid = decodeLevelTiles(0)` (40×32) and
  `mapWidth=40, mapHeight=32` (overriding the 96×96 field defaults), plus
  `identityPermutation = byte[50]` (0..49), `villagerPathBuffer = short[2][101][80]`
  (zero), `frontier = byte[3][2][96]` (zero). All reachable via getters (§2).

### 1.4 `pi0/pi8/pi9` — really parsed into `BufferedImage[]`

`loadPIFiles()` → private
`java.awt.image.BufferedImage[] loadPngPack(String name) throws Exception`:
repeated `BE u16 length + PNG bytes`; length 0 → `null` entry (placeholder);
`ImageIO.read` per entry; stops when <2 bytes remain or a length overruns the file
(overrun entry silently dropped). Current files (re-walked byte-for-byte):

| pack | file bytes | entries | null idx | trailing |
|---|---|---|---|---|
| `pi0` | 47,562 | **30** (26 PNG + 4 null) | 26,27,28,29 | 1 byte |
| `pi8` | 83,330 | 12 PNG | — | 1 byte |
| `pi9` | 8,597 | 6 PNG | — | 1 byte |

(Header comment "27 PNGs + 4 placeholders (31)" for pi0 is stale; font-sheet indices
#25/#26 in comments do not match this data — pi0[25] is the last real PNG, 480 bytes.)
Results land in public `pi0Images/pi8Images/pi9Images`; widths/heights of pi0/pi9 are
also copied into private arrays behind `getPI0Width/Height`, `getPI9Width/Height`.
Missing pack → empty array (length 0), not null.

Broken/empty pi accessors — do not use:
- `public byte[] getPI0Image(int)` / `getPI9Image(int)` always return `null`:
  `pi0ImageData/pi9ImageData` are allocated as arrays of nulls, never filled.
- `public byte[] getPI8Backdrop(int)` throws `NullPointerException` for index 0–11:
  `pi8BackdropData` is never assigned. Use `pi8Images[i]` instead.
- `getFontSheetIndex()` returns `-1` unless `setFontSheetIndex(int)` was called;
  nothing calls the setter.

### 1.5 `sa` — split into 5 songs, reachable via getter

`loadSAFile()` loads `sa` (26,616 bytes) into `rawSA`, scans for `MThd` signatures
(first 5), and slices private `saSongData/saSongOffset/saSongLength`.
Current offsets `{0,8014,14329,19977,23382}`, lengths `{8014,6315,5648,3405,3234}`.
Usable via `public byte[] getSASong(int index)` (null if out of range) and
`public int getSASongLength(int index)` (0 if out of range) — note both dereference
the private arrays without a null check, so calling them before `loadAll()` (or after
a failed `sa` load) NPEs. The stdout `format=/tracks=/divisions=` values are bogus:
they read bytes at the `MThd` signature itself (prints 77/84/25704 for every track).
Nothing plays these slices: `game.a` never receives them (§2).

### 1.6 `l0–l3` — size printed only

`loadLevelFiles()` tries `l0,l1,l2,l3`, prints each found file's size, stores nothing.
Current `data/` has `l0` (1,210), `l1` (1,278), `l2` (17,088); **`l3` does not exist**
(prints `MIDPStub: resource not found: l3` to stderr, then continues).

### 1.7 Resource resolution (`game.system.MIDPStub.loadResource`)

```java
public static byte[] loadResource(String name)   // leading "/" stripped
```

Search order: classpath `/data/<name>`, then `/<name>`, then filesystem
`data/<name>`, `./data/<name>`, `../data/<name>`,
`System.getProperty("game.data","data")/<name>`. Returns `null` + stderr line if
nowhere. Consequence: running with `-cp build` reads `build/data/*` (classpath wins),
so editing `data/` without rebuilding has no effect; running the jar reads bundled
`data/*` inside the jar.

---

## 2. Public fields/methods usable (exact signatures)

### `game.e` (asset loader) — see §1 for semantics/traps

```java
public class e {
  public byte[] rawPd0, rawA, rawMA, rawSA;
  public java.awt.image.BufferedImage[] pi0Images, pi8Images, pi9Images;
  public e(MIDPStub stub);
  public void loadAll();
  public byte[] getPI0Image(int index);        // always null (§1.4)
  public int getPI0Width(int index);           // 0 if out of range; NPE before loadAll
  public int getPI0Height(int index);
  public int getFontSheetIndex();              // -1 unless set
  public void setFontSheetIndex(int index);
  public byte[] getPI8Backdrop(int index);     // NPE for 0..11 (§1.4)
  public byte[] getPI9Image(int index);        // always null
  public int getPI9Width(int index);
  public int getPI9Height(int index);
  public byte[] getSASong(int index);
  public int getSASongLength(int index);
  public int getMapWidth();                    // 40 after loadAll (q0)
  public int getMapHeight();                   // 32 after loadAll (q0)
  public byte getAppMode();  public void setAppMode(byte mode);
  public byte getScreenCode(); public void setScreenCode(byte code);
  public byte getUiMode();   public void setUiMode(byte mode);
  public int getGlobalTick(); public void setGlobalTick(int tick);
  public byte[] getIdentityPermutation();      // live array, byte[50]
  public short[][][] getVillagerPathBuffer();  // live array, short[2][101][80]
  public byte[][][] getFrontier();             // live array, byte[3][2][96]
  public short[][] getTileGrid();              // live array, short[32][40] (q0)
  public short[][] decodeLevelTiles(int q);    // q 0..11 (§1.3)
}
```

`e`'s appMode/screenCode/uiMode/globalTick are its own copies — nothing syncs them
with `JFrameFrame`/`b` copies. All array getters return the live array (mutable).

### `game.b` (world/sim)

No public fields. Package-private constants (usable only from `package game`):
`FLAG_INSIDE=0x80, FLAG_CALL_TO_ARMS=0x40, FLAG_SPELL_APPLIED=0x20, FLAG_SOCIAL_PAIR=0x01,
FLAG_WORKING=0x02, FLAG_AWARE=0x04`; `TASK_*` (SOCIAL_PAIR 0, FLEE_RETURN 2, HOME_SLEEP 12,
FISHING 13, IDLE_CHILD 17, DEATH 19, RANDOM_WANDER 21, COOK 54, EAT_COOKED 70,
BUILDING_EXIT 59, ANIMAL_PAIR 79, RETURN_HOME 87, SPELL_94..97, SOCIAL_109/110);
`BUILDING_HUT=1, CHURCH=2, FARM=3, KITCHEN=4, MARKET=5`; `HUT_CAPACITY=10` (mid-file).

```java
public class b {
  public b(MIDPStub stub);            // allocates stores, defaults, spawnLevel0()
  public void spawnLevel0();          // q0: 9 villagers, fields 0/1=x/y, 66=age, 67=67, 64=17
  public void setPD0Tables(short[] short16_57, short[] short138, short[] short29, short[] short30);
  public void setAppMode(byte mode);  public byte getAppMode();
  public void setScreenCode(byte code); public byte getScreenCode();
  public void setUiMode(byte mode);   public byte getUiMode();
  public void tick();                 // globalTick++, subTick=(subTick+1)%5-ish (reset at >=5)
  public void simTick();              // processBuildings/Villagers/Animals/Nodes + tick()
  public void mainTick();             // tick() + simTick() (double-counts vs simTick alone)
  public short[] pathfind(int startX, int startY, int targetX, int targetY, int mode);
                                      // stub: returns {dx, dy, 0, mode}, no path
  public boolean assignBuilding(int villagerId, int buildingType, int level);
  public void exitBuilding(int villagerId, boolean byForce);
  public void drainHP(int buildingId, int hpToDrain);
  public void zeroOutBuildingHP(int buildingId);
  public boolean buildingOperation(int buildingId, int operation);
  public boolean checkDeath(int villagerId, int hpDamage);
  public boolean checkMoodRefusal(int villagerId);
  public boolean isInsideBuilding(int villagerId);
  public boolean checkRefuse(int villagerId, int task);
  public void workAction(int villagerId);
  public void insertViewportUnits();
  public void callToArms();
  public short getVillagerField(int villagerId, int fieldIdx);   // id 1..100, else 0
  public void setVillagerField(int villagerId, int fieldIdx, short value);
  public short getBuildingField(int buildingId, int fieldIdx);   // id 1..60, else 0
  public void setBuildingField(int buildingId, int fieldIdx, short value);
  public game.system.JFrameFrame getGameFrame();  // stub==null ? null : stub.getFrame()
  public boolean isPaused();          // always false
}
```

Stores are private: `villagerStore short[101*101]` (id×101+field),
`buildingStore short[61*61]`, `animalStore short[22*22]`, `nodeStore short[50*50]` —
field access only via the get/set above (no animal/node accessors at all).
Note get/set bounds check is `base+fieldIdx < length` with no `fieldIdx>=0` check:
a negative `fieldIdx` reads/writes the previous record (or throws for id 1, field <−101).
`spawnLevel0()` zeroes field 67 for ids 1–100 then sets 9 villagers at
(4,11,35)(3,8,20)(5,9,25)(5,8,17)(6,8,22)(3,9,27)(4,8,17)(4,9,22)(6,9,15) as (x,y,age),
and building 1: field4=100, field13=1, field15=3. It does **not** reset other fields,
so re-calling it on a used world leaves stale state.

### `game.f` (screen driver / renderer)

```java
public class f {
  public int camX = 0, camY = 4;      // camera tile offset, directly writable
  public f(MIDPStub stub, b world, e assets);   // 264x224 ARGB off-screen buffer
  public void run();                  // own loop — NOT started by JFrameFrame (§3)
  public void paint(java.awt.Graphics g);       // blits buffer at (0,0) after clamping -11,-8
  public void keyPressed(int keyCode);          // NO-OP: body is comments only
  public void keyReleased(int keyCode);         // tap-timer bookkeeping only
  public void softkeyLeft();          // sets private flag, nothing consumes it
  public void softkeyRight();         // sets private flag, nothing consumes it
  public java.awt.image.BufferedImage getOffScreenBuffer();  // live 264x224 buffer
  public void setTileGrid(short[][] grid);      // only accepts exactly 96x96, else ignored
  public void setTileGridFromBytes(short[][] g); // any size; deep-copies rows (name is wrong: shorts)
  public void setSelectedEntityId(int id); public int getSelectedEntityId();
  public void setControlGroupSelected(int group, boolean selected); // group 0..9
  public boolean getControlGroupSelected(int group);
  public void setCutscene(boolean inCutscene, int type);
  public void advanceCutscene();
  public boolean isCutsceneConfirmed();
  public byte getCutscriptEntry(int index);     // 0..195, else 0
  public void setCutscriptEntry(int index, byte value);
  public void handleSave();           // delegates frame.saveGame() via stub
  public void handleLoad();           // delegates frame.loadGame() via stub
  public void update();               // only decrements keyRepeatTimer
  public boolean isKeyTap(); public void resetKeyTap();
  public int getWidth();              // 264
  public int getHeight();             // 224
  public java.awt.image.BufferedImage renderToBuffer(); // renderScene() + return buffer
}
```

Rendering reality (`renderToBuffer → renderScene`, dispatch on `world.getAppMode()`):
mode 0 = menu: black fill, `assets.pi8Images[0]` drawn at (24,10) scaled 216×117,
tan box, AWT Monospaced text `PREHISTORIC TRIBES / PLAY (Enter) / HELP    OPTIONS`.
Mode 1 = game: `renderTerrain()` draws a 12×14 viewport of 22×16 colour blocks from
`tileGrid[camY+vy][camX+vx]` (colour by tile-id family, green oval if tile ≥175),
a hardcoded hut polygon at tile (6,11), villagers 1–50 with field67>0 as oval+rect at
fields 0/1, and a hardcoded HUD string `OUTSIDE  villagers 9  food 0 wood 0 stone 0`;
then selection box (placeholder rect at 100,100,50,50 if selected), entities /
projectiles / war icons (loops that draw nothing), HUD bottom bar (empty).
No pi0 sprite compositing anywhere. `f.run()` (advance→dispatch→sim→render→repaint,
exceptions swallowed, no sleep — `Thread.yield()` only) is dead code in the current
wiring; the live loop is `JFrameFrame`'s (§3). Do not start both: both call
`world.simTick()`.

### `game.a` (music), `game.c` (text), `game.d` (canvas shim)

```java
public class a {
  public a(MIDPStub stub);
  public void aQ(byte moodPhase);     // picks (moodPhase*2+rand(2))%5, then looks for
                                      // music_track_<i>.mid in user.dir/ or data/ — absent,
                                      // so createPlayer never runs and nothing plays
  public void setMusicVolume(int level);  // <=0 stop+disable; >0 enable (clamp 100)
  public void stopMusic();
  public boolean isMusicEnabled();    // musicEnabled && currentTrack>=0 (false in practice)
}
public class c {
  public c(e assets);
  public int stringWidth(String s);   // s==null?0:s.length()*6
  public void drawString(java.awt.Graphics2D g, String s, int x, int y, int color);
                                      // AWT Monospaced bold 10, color = new Color(color)
  public e assets();
}
public class d extends javax.microedition.lcdui.Canvas {
  public d(f game);
  protected void paint(javax.microedition.lcdui.Graphics g);  // game.paint(g.awt())
  protected void keyPressed(int k);   // game.keyPressed(k)  (no-op, see f)
  protected void keyReleased(int k);  // game.keyReleased(k)
}
```

`a` is constructed by `JFrameFrame` but `aQ/setMusicVolume` are never called by any
`game` code; `c` is constructed and never used; `d` is never constructed.

### `game.tribes`, entry points, screen placeholders

```java
public class tribes extends javax.microedition.midlet.MIDlet {
  public tribes();                    // Display.getDisplay, new JFrameFrame(this),
                                      // frame.loadGame(), frame.startGameLoop()  ← 2nd loop, §3
  protected void startApp(); protected void pauseApp();
  protected void destroyApp(boolean unconditional);
  public void beginGame();            // frame.setAppMode(1); display.setCurrent(gameScreen)
  public void returnToMenu();         // frame.setAppMode(0); display.setCurrent(startScr) // may be null
  public javax.microedition.lcdui.Display getDisplay();
  public game.system.JFrameFrame getGameFrame();
  public static void main(String[] args);
}
public class PrehistoricTribesWindows { public static void main(String[] args); } // jar Main-Class
public class HeadlessTest { public static void main(String[] args) throws Exception; }
// gameScreen / minimapScreen / pauseScreen / startScreen, all identical shape:
public class gameScreen extends javax.microedition.lcdui.Displayable {
  public gameScreen(tribes m, game.system.JFrameFrame f);
  public gameScreen();
}
```

Placeholders hold two private final refs, no methods, never shown (only `gameScreen`
is ever constructed, inside `tribes.beginGame()`, which nothing calls).

### `game.system.MIDPStub`, `game.system.MIDPCanvas`

```java
public class MIDPStub {
  public boolean running = true;
  public void setFrame(JFrameFrame f); public JFrameFrame getFrame();
  public static byte[] loadResource(String name);        // §1.7
  public java.io.InputStream getResourceAsStream(String name); // wraps loadResource, may be null
  public int getWidth();    // frame==null ? 240 : frame.getWidth()
  public int getHeight();   // frame==null ? 320 : frame.getHeight()
  public void vibrate(int ms);                           // no-op
  public void repaint();    public void requestRepaint(); // frame.repaint() if present
  public boolean isRunning();  // running && (frame==null || frame.isRunning())
  public boolean isPaused();   // always false
  public void returnToMenu();  // frame.setAppMode((byte)0)
}
public class MIDPCanvas extends java.awt.Canvas {
  public void setParentFrame(JFrameFrame f); public JFrameFrame getParentFrame();
  public void serviceRepaint();                          // repaint()
  public void setGameAction(int code);                   // stores raw code, never read back
  public int getGameAction(int keyCode); // parentFrame==null ? keyCode : frame.mapKeyToGameAction(keyCode)
  public void setFullScreenMode(boolean b); public boolean isFullScreenMode();
  public void paint(java.awt.Graphics g);  // §3 render path
  public void update(java.awt.Graphics g); // paint(g) — no clear/flash
}
```

---

## 3. `game.system.JFrameFrame` — construction, input, render loop

```java
public class JFrameFrame extends javax.swing.JFrame {
  public MIDPStub stub; public game.b world; public game.e assets;
  public game.f screen; public game.a music; public game.c text;
  public JFrameFrame();                       // this(null)
  public JFrameFrame(tribes midlet);
  public void setCanvasParent(MIDPCanvas canvas);
  public int mapKeyToGameAction(int keyCode);
  public void startGameLoop();
  public void requestRepaint();               // repaint()
  public void setRunning(boolean running); public boolean isRunning();
  public short[] getEntityStore();            // frame's OWN store — not b's (see below)
  public short[] getBuildingStore();          // frame's OWN store — not b's
  public byte getAppMode();  public void setAppMode(byte mode); // also world.setAppMode
  public byte getScreenCode(); public void setScreenCode(byte code);
  public byte getUiMode();   public void setUiMode(byte mode);
  public int getTick(); public void setTick(int tick);
  public int getSubTick(); public void setSubTick(int subTick);
  public void setFullscreen(boolean b); public boolean isFullscreen(); // flag only
  public void startGame();                    // setAppMode(1); screenCode=0; repaint()
  public java.awt.image.BufferedImage renderBuffer(); // null if screen==null
  public void saveGame(); public void loadGame();      // RMS "t0", 4-byte record
  public static void main(String[] args);              // empty
}
```

### Construction (all side effects happen in the constructor)

Title/layout/`EXIT_ON_CLOSE`/resizable; allocates the frame's **own** entity/building/
animal/node stores and default-fills villager/building fields (a duplicate of `b`'s
defaults — these frame stores are never read by `b` or `f`; only the two getters
expose them); creates `MIDPCanvas` (Center); then wiring, in order:

```java
stub = new MIDPStub(); stub.setFrame(this);
assets = new game.e(stub); assets.loadAll();
world = new game.b(stub);
music = new game.a(stub);
text = new game.c(assets);
screen = new game.f(stub, world, assets);
if (assets.getTileGrid() != null) screen.setTileGridFromBytes(assets.getTileGrid());
```

Then `setFocusable(true); requestFocus();`, key + component listeners, and
`startGameLoop()` — **the loop is already running when the constructor returns**,
before `setVisible(true)`. `tribes()` then calls `frame.startGameLoop()` a second
time, so the `tribes.main` path runs **two** loop threads (double sim/repaint);
`PrehistoricTribesWindows.main` and `HeadlessTest` use `new JFrameFrame()` → one loop.
There is no stop/join: `setRunning(false)` only flips the flag the loop polls.

`saveGame()` writes RMS store `t0` record 1 = `{(byte)difficulty, vibration?1:0,
musicTrack, appMode}` (file `./rms/t0.rms`, or `-Drms.dir`); `loadGame()` reads back
only the first three. `difficulty/vibration/musicTrack` are private with no
getter/setter, so in practice this round-trips zeros. Neither is called automatically
except `tribes()` → `loadGame()` and `HeadlessTest` → both.

### Render loop

`startGameLoop()` spawns a plain `Thread` (not EDT, not daemon):

- Target period `1e9/15` ns (~15 fps; a `tickNanos=1e9/16` local is computed, unused).
  Busy-wait: `Thread.sleep(1)` + `continue` until the period elapses.
- Per frame: `updateGameState()`, `repaint()`, `tick++; subTick++; if(subTick>=5) subTick=0;`,
  `Thread.yield()`. Note `updateGameState()` **also** does `tick++; subTick++; …`, so
  tick advances **+2 per frame** and subTick +2 (reset to 0, not modulo, at ≥5).
- `updateGameState()`: the tick increments above; if `appMode==1 && world!=null`:
  `world.setAppMode(appMode); world.simTick();`; then `screen.update()` (timer only),
  `updateInput()` (consumes/clears tap flag, nothing else), `updateMusic()` (empty).
  Visibility/story-save/dispatch blocks are comments.
- Paint path (EDT): `repaint()` → `MIDPCanvas.paint(Graphics)` →
  `parentFrame.renderBuffer()` → (re-syncs `world.setAppMode(frame appMode)`) →
  `screen.renderToBuffer()` → `f.renderScene()` into the 264×224 buffer → canvas
  fills black and draws the buffer aspect-preserved, centred, scaled to fit.
  So rendering is pull-based on every repaint, and `renderBuffer()` is also the
  screenshot API (§4). `f.paint(Graphics)` is not used in this path.
- Threading: sim mutates `b` stores on the loop thread while EDT paint reads them via
  `getVillagerField/getBuildingField`; no synchronisation anywhere.

### Input

One `KeyAdapter` on the frame (frame must keep keyboard focus; canvas never gets a
listener). **No mouse handling anywhere** in `src/game/**`.

`keyPressed(KeyEvent e)`: `code=e.getKeyCode()`;
`action=mapKeyToGameAction(code)`; if `action!=-1` → `processGameAction(action,true)`;
`canvas.setGameAction(code)` (raw code stored, unread); `screen.keyPressed(code)`
(**no-op** in `f`); if `appMode==0 && (VK_ENTER||VK_SPACE)` → `startGame()`; `repaint()`.

`keyReleased(KeyEvent e)`: `processGameAction(mapKeyToGameAction(code),false)`;
`canvas.setGameAction(code)`; `repaint()`. **`screen.keyReleased` is never forwarded.**

`mapKeyToGameAction(int)` exact mapping (AWT VK → returned int):
`VK_F1|VK_5→8` (FIRE), `VK_UP|VK_2→50`, `VK_DOWN|VK_8→56`, `VK_LEFT|VK_4→52`,
`VK_RIGHT|VK_6→54`, `VK_0→0`, `VK_1→49`, `VK_3→51`, `VK_7→55`, `VK_9→57`,
`VK_SUBTRACT|VK_DECIMAL→-10`, `VK_ESCAPE→35`, default `-1`.
Note digit VK codes coincide with ASCII (`VK_5`=53) but the returned actions are the
MIDP-ish numbers above; `VK_2` is Up, not digit 2, etc.

`processGameAction(int,boolean)` (private): ignores `-1` and `-10`;
action 42 (left softkey) is unreachable from the map above (nothing returns 42);
action 35 (Esc): menu mode → `running=false` (loop exits, window stays open),
game mode → `appMode=0, screenCode=10` (direct field writes — `world` appMode is
re-synced next `renderBuffer()`/frame, not immediately);
50/56/52/54 set private `keyHeld[0..3]`; press resets `keyRepeatTimer=0`;
release with `keyRepeatTimer<4` sets tap flag (timer is never incremented in the
frame, so every release of a mapped key is a "tap"; flag is cleared each
`updateInput()` and read by nobody). `handleDigitKey(int,boolean)` is private and
never called — digits 0/1/3/7/9 currently do nothing beyond the above.
Net usable input today: **Enter/Space starts the game from menu; Esc backs out/stops
the loop; arrows/digits are recorded in private flags nobody reads; camera
(`screen.camX/camY`) never moves from keys.**

`PrehistoricTribesWindows.main`: system L&F, `new JFrameFrame()`, `setSize(350,300)`,
centred, retitle `Prehistoric Tribes - Windows Port (v0.1.28)`, `EXIT_ON_CLOSE`,
visible; resize listener is a no-op; window-closing → `setRunning(false)` + `System.exit(0)`.
(Comments claiming a `tribes` MIDlet is involved are wrong — it constructs the frame directly.)

---

## 4. `HeadlessTest`, build, run, screenshot

### `game.HeadlessTest.main(String[] args) throws Exception` — exact sequence

1. `JFrameFrame frame = new JFrameFrame();` (loads all data, starts loop thread)
2. `frame.setSize(792,672); frame.setVisible(true); Thread.sleep(800);`
3. `menu = frame.renderBuffer()` → `ImageIO.write(menu,"png",new File("screenshot-menu.png"))`
   (CWD-relative, overwrites); prints `menu buffer 264x224 tick=<n>`.
4. `frame.startGame();` then `for (i<100) frame.world.simTick();` — on the main
   thread, **concurrently** with the loop thread's own sim ticks (race, tick counts
   in output are nondeterministic); `Thread.sleep(500);`
5. `game = frame.renderBuffer()` → `screenshot-game.png`; prints tick/appMode and
   `pi0=/pi8=/pi9=/pd0=/ma=/sa=` lengths from the public raw/image fields.
6. `frame.saveGame(); frame.loadGame();` (writes `./rms/t0.rms`),
   prints `HEADLESS TEST OK`, `frame.setRunning(false); System.exit(0);`

No assertions — "OK" means no exception. Despite the name it is **not** AWT-headless:
constructing a `JFrame` and `setVisible(true)` need a display
(`-Djava.awt.headless=true` or no `DISPLAY` → `HeadlessException`). Screenshots are
the 264×224 off-screen buffer, **not** the 792×672 window. Existing
`screenshot-menu.png`/`screenshot-game.png` in the port root are 264×224 RGBA PNGs.

### Toolchain on this machine

- No system `java`/`javac` on PATH. Bundled JDK: `tools/jdk-21.0.13.1+2/`
  (Temurin OpenJDK 21.0.13.1+2 LTS), i.e.
  `~/workspace/prehistoric-tribes/java-port/tools/jdk-21.0.13.1+2/bin/{java,javac,jar}`.
  `tools/jdk.tar.gz` and `tools/libs/` (libXtst .deb extract) also present.
- `Xvfb` and `xvfb-run` are installed (`/usr/bin/Xvfb`, `/usr/bin/xvfb-run`);
  `DISPLAY` is unset in this shell.

### Build (`build.sh`, 9 lines)

```bash
#!/bin/bash
set -e
cd "$(dirname "$0")"
rm -rf build && mkdir build
javac -encoding UTF-8 -d build $(find src -name '*.java')
cp -r data build/data
echo "Main-Class: game.PrehistoricTribesWindows" > build/manifest.mf
jar cfm PrehistoricTribes.jar build/manifest.mf -C build . -x 'build/manifest.mf' 2>/dev/null \
  || jar cfm PrehistoricTribes.jar build/manifest.mf -C build .
echo "Built PrehistoricTribes.jar"
```

- Uses **bare `javac`/`jar`** → on this machine PATH must be set first, e.g.
  `export PATH="$PWD/tools/jdk-21.0.13.1+2/bin:$PATH" && ./build.sh`
  (from `~/workspace/prehistoric-tribes/java-port`). Without it, build fails immediately.
- Compiles **all** of `src/` (game + system + `javax.microedition` stubs), copies
  `data/` into `build/data`, jars everything (classes + `data/**`) as
  `PrehistoricTribes.jar` with `Main-Class: game.PrehistoricTribesWindows`.
  Destructive: `rm -rf build` and overwrites the jar. No tests, no lint, no version stamp.
  (Current jar also contains a stray root `manifest.mf` — the `-x` exclusion didn't apply.)

### Run

- Windows: `run.bat` — checks `java -version`, else prints
  `Java not found. Install JDK 17+ from https://adoptium.net/`, then
  `java -jar PrehistoricTribes.jar` + `pause`. Assumes `java` on PATH and CWD = port root.
- Anywhere with a display: `java -jar PrehistoricTribes.jar` (Enter/Space = play, Esc = back).
- From classes without jar: `java -cp build game.PrehistoricTribesWindows`
  (data resolves from `build/data` via classpath, §1.7).
- Alternative entry `java -cp build game.tribes` — works but runs two loop threads (§3).
- Java version floor: `run.bat` claims 17+; code uses pattern-matching `instanceof`
  (16+) and `readAllBytes`; only JDK 21 is present/verified here.

### Headless screenshot (this machine)

```bash
cd ~/workspace/prehistoric-tribes/java-port
export PATH="$PWD/tools/jdk-21.0.13.1+2/bin:$PATH"
xvfb-run -a java -cp PrehistoricTribes.jar game.HeadlessTest
# or, against freshly built classes:  xvfb-run -a java -cp build game.HeadlessTest
```

Writes `screenshot-menu.png` + `screenshot-game.png` (264×224) and `rms/t0.rms` in CWD,
prints loader lines + `HEADLESS TEST OK`, exits 0. GUI under Xvfb:
`xvfb-run -a java -jar PrehistoricTribes.jar` (runs until killed; Esc in menu only
stops the loop, window/process stay up).
