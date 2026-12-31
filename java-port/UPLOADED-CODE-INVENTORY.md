# Uploaded Java code — inventory (src-original/)

Research only, 31 Dec 2026. Scope read: `src-original/{a,b,e,f,JFrameFrame,MIDPStub,tribes,PrehistoricTribesWindows}.java`,
`src-original/run.bat`, and `../compile-as-is.log` (75 errors). Nothing in `src-original/` was changed.

## Verdict in one paragraph

এটা একটা চলমান গেম না — এটা comment-heavy skeleton-এর সংগ্রহ। The single biggest fact:
**there is no class named `MIDPStub` anywhere**, even though `MIDPStub.java` exists and six files
`import game.system.MIDPStub`. That file instead contains two public classes (`MIDPCanvas` and a
second, AWT-based `JFrameFrame`) that duplicate `JFrameFrame.java`'s Swing `JFrameFrame` — same
package `game.system`, same class name. On top of that, the code depends on the J2ME
`javax.microedition.*` APIs (lcdui / media / rms / midlet), which do not exist in a desktop JDK,
and on four screen classes (`startScreen`, `gameScreen`, `minimapScreen`, `pauseScreen`) that were
never uploaded. Nobody constructs `a`, `b`, `e`, or `f`, so even after fixing all 75 compile errors
nothing would load assets, simulate, render, or play music — the entry point only opens an empty
frame whose repaint has no `paint()` behind it. Roughly 55–60% of the ~4,900 lines are comments;
several "real" method bodies are placeholders that execute but do nothing useful (grey rectangles,
a cycling selection id, a beep player, loaders that read a file and discard it).

Line counts below: total / non-comment non-blank lines (comments stripped mechanically).

| File | Package | Classes declared | Lines |
|---|---|---|---|
| `a.java` | `game` | `a`, inner `a.SimpleBeepPlayer` | 317 / 173 |
| `b.java` | `game` | `b` | 1452 / 555 |
| `e.java` | `game` | `e` | 617 / 297 |
| `f.java` | `game` | `f` | 1029 / 332 |
| `JFrameFrame.java` | `game.system` | `JFrameFrame extends javax.swing.JFrame` | 607 / 263 |
| `MIDPStub.java` | `game.system` | `MIDPCanvas extends Canvas` (MIDP), `JFrameFrame extends java.awt.Frame` — **no `MIDPStub`** | 649 / 286 |
| `tribes.java` | `game` | `tribes extends MIDlet` | 125 / 66 |
| `PrehistoricTribesWindows.java` | `game` | `PrehistoricTribesWindows` (entry point) | 73 / 32 |

Legend for method bodies: **R** = real logic that does what its name says (even if simplified/wrong
vs the original), **T** = trivial (getter/setter/one assignment), **E** = empty or comment-only,
**P** = placeholder (code runs, but the effect is fake/no-op/invented — not the named behaviour).

---

## 1. `a.java` — music (317 lines)

Fields: `MIDPStub stub` (assigned, never read again), `Player[] musicPlayers = new Player[5]`,
`int currentTrack=-1`, `boolean musicEnabled`, `int musicVolume=40`, `byte lastTrackByte/prevTrackByte/moodPhase`
(last/prev never used), `Random random`, `static final int PLAYER_STATE_THRESHOLD=100` (never used).
Inner `SimpleBeepPlayer`: `frequency`, `duration`, `isPlaying`.

| Method | Body |
|---|---|
| `a(MIDPStub)` L48 | T — stores stub only |
| `aQ(byte moodPhase)` L61 | R/P — picks `index=(moodPhase*2+rand(2))%5`, stops/closes old player, creates+starts+`loop()`s new one; but the track lookup below almost always returns null, so in practice it silently does nothing |
| `setMusicVolume(int)` L127 | R — ≤0 stops+clears current player; >0 only sets flags, no actual gain is ever applied |
| `stopMusic()` L154 | R — stops/closes all 5 slots |
| `isMusicEnabled()` L175 | T |
| `getAudioFileForTrack(int)` L185 | P — looks for `music_track_0..4.mid` in `user.dir` or hardcoded `E:\Opencode\prehistoric-remake-v2\extracted`; those files are not part of the upload and are not the `/sa` songs `e` loads |
| `createPlayer(String)` L222 | P — never decodes MIDI; returns `new SimpleBeepPlayer(1000,200)` |
| `SimpleBeepPlayer.start()` L262 | P — builds a sine-wave byte array, then discards it and just sleeps 250 ms on a thread; no audio output |
| `SimpleBeepPlayer.stop/close/reset/isStartPrefetchComplete/isValid/getType` L289–315 | T — flag flips / `return true` / `return Player.TYPE_MIDI` |

Notes: `Manager` is imported but never used. `Player.loop()`, `Player.TYPE_MIDI`, `reset()`,
`isStartPrefetchComplete()`, `isValid()`, `getType()` are **invented API** — real MIDP
`javax.microedition.media.Player` has none of these (it has `start/stop/close/deallocate/prefetch/
realize/setLoopCount/getState/getContentType/...`). So `a` cannot compile against a real MIDP jar
either; it needs a home-grown `Player` interface shaped exactly like this usage.

## 2. `b.java` — world simulation (1452 lines, biggest file)

Fields: `MIDPStub stub` (never read), stores `short[] villagerStore` (101×101), `buildingStore`
(61×61), `animalStore` (22×22), `nodeStore` (50×50); `int globalTick/subTick`;
`byte appMode/screenCode/uiMode`; `Random random` (never used);
pd0 tables `short[] pd0Short16_57[42]/pd0Short138[138]/pd0Short29[30]/pd0Short30[30]` (zero-filled
in ctor, only fillable via `setPD0Tables`, which nobody calls);
constants: 6 `FLAG_*`, 17 `TASK_*`, 5 `BUILDING_*`, `HUT_CAPACITY=10` (L472, declared mid-class).

| Method | Body |
|---|---|
| `b(MIDPStub)` L141 | R — allocates 4 stores + 4 zero pd0 tables, calls `initializeDefaultState()` |
| `initializeDefaultState()` L172 | R — seeds villagers 1–100 (role=1, HPmax=67, task=17, …), buildings 1–60 (capacity 10, HP 100, level 1), zeroes animals/nodes. Note it writes building-style fields (88/89/91/92/93/97) into villager records too |
| `setPD0Tables(...)` L364 | R — arraycopy into the 4 tables; **never called** |
| `set/getAppMode/ScreenCode/UiMode` L372–387 | T ×6 |
| `tick()` L390 | T/R — `globalTick++`, `subTick` wraps at 5 |
| `simTick()` L402 | R — `processBuildings→processVillagers→processAnimals→processNodes→tick()` |
| `processBuildings()` L419 | R/P — iterates buildings, clamps workerCount to a pd0-derived capacity (pd0 is all zeros → capacity formula reads 0s), dispatches only HUT and KITCHEN; church/farm/market fall to `default: break` |
| `processHutBuilding(...)` L475 | R but **does not compile**: `level` used at L505 is declared only inside the `if` branch (L478) |
| `processKitchenBuilding(...)` L523 | P — reads assigned worker + task, both `if` bodies are empty |
| `processVillagers()` L560 | R/P — skips HP≤0, bumps age counter on a %15/%3/%1 cadence (player/enemy split by id, not by role — the child branch is unreachable since ids 1–50 are all "player adult"), calls `processVillagerActions` |
| `processVillagerActions(...)` L630 | R/P — switch over 11 task codes; **does not compile**: calls undefined `processSocialBehavior(int,int,int)` at L714 for tasks 109/110. Most other tasks (flee, death, building-exit, spells 94–97 handled, etc.) hit `default: break` |
| `processIdleChild` L733 | R — timer++, after 100 switches task to SOCIAL_PAIR |
| `processHomeSleep` L756, `processFishing` L773, `processAnimalPair` L885, `processNodes` L950, `insertViewportUnits` L1344 | **E** — comment-only |
| `processRandomWander` L784 | P — `if (pd0Short16_57 != null) { /* comment */ }`, no movement at all |
| `processSocialPair` L807 | P — reads flags into a local, discards it |
| `processCooking` L824 | P — computes building base, discards it |
| `processEatingCooked` L843 | P — computes `drainRate=(maxHP+12)/12`, never applies it |
| `processReturnHome` L859 | R/P — only increments stuck counter; after 100 gives up to IDLE_CHILD. No movement |
| `processSpellCasting` L897 | P — switch with four empty cases |
| `processAnimals` L932 | P — loop computing `base`, body otherwise empty |
| `pathfind(...)` L968 | P — returns `{dx, dy, 0, mode}`; no pathfinding |
| `assignBuilding(...)` L993 | P — if pd0 table exists (it always does, zero-filled) reads a capacity, discards it, `return true` without assigning anything; `assignBuildingInternal` L1025 (stores `level` as the building id!) is therefore unreachable in practice |
| `exitBuilding` L1047 | R — clears building id, `chooseNextAction` |
| `chooseNextAction` L1071 | R/P — role 9→RETURN_HOME, 1→IDLE_CHILD, else RANDOM_WANDER (which is a no-op) |
| `drainHP` L1111, `zeroOutBuildingHP` L1137 | R — building HP fields 4 and 8 |
| `buildingOperation` L1150 | P — bounds check then unconditional `return true` |
| `checkDeath` L1165 | R/P — subtracts damage from field 67, which the same code elsewhere treats as HP **max**, so it permanently lowers max HP |
| `checkMoodRefusal` L1210 | P — always `return false` |
| `isInsideBuilding` L1241 | R — flag 0x80 test |
| `checkRefuse` L1248 | P — `var3434` hardcoded 0, so it reduces to `isInside` |
| `workAction` L1288 | R/P — timer++, at 300 `chooseNextAction`; no work effect. Never called |
| `callToArms` L1364 | R — sets 0x40 on villagers 1–50. Never called |
| `get/setVillagerField`, `get/setBuildingField` L1384–1424 | R — bounds-checked accessors (these are what `f.renderEntities` uses) |
| `mainTick()` L1426 | R/P — tick counters, empty `%4`/`%64` blocks, `simTick()`. Never called (`f` calls `simTick` directly, so ticks advance only inside `simTick→tick`) |

Header claims "177/177 methods verified" and "greatly simplified but functional" — the bodies above
do not support "functional": no movement, no pathfinding, no eating/cooking/sleeping/fishing, and
the default state (all 100 villagers HP 67, task IDLE_CHILD, no positions ever set) means a tick
loop mostly cycles idle-child timers.

## 3. `e.java` — asset loader (617 lines)

Fields: `MIDPStub stub` (never read); pd0: `short[] pd0ShortTables`, `byte[] pd0ByteTables`,
`int pd0Size`; `/a`: `short[] aShortBlocks`, `byte[] aLanguageOrder`, `int[] aFontCharmap` (never
allocated), `byte[] aStoryThresholds` (never allocated), `int aNumBlocks`;
`/ma`: `byte[][] maChunkData`, `int[] maChunkOffsets`, `int maMapWidth/maMapHeight` (never set),
`byte[] tileGrid` ← declared 1-D but used as 2-D (compile error);
pi0: `byte[][] pi0ImageData`, `int[] pi0ImageWidth/Height`, `int pi0FontSheetIndex=-1`;
pi8: `byte[] pi8BackdropData`, `pi8Width=240`, `pi8Height=130`;
pi9: `byte[][] pi9ImageData`, `int[] pi9ImageWidth/Height`;
`/sa`: `byte[][] saSongData`, `int[] saSongOffset/saSongLength`;
grids: `byte[] identityPermutation`, `short[][][] villagerPathBuffer`, `byte[][][] frontier`;
state copies: `mapWidth/mapHeight=96`, `subTick`, `globalTick`, `appMode/screenCode/uiMode`,
`musicByteE`, `vibration`, `byte[3] difficultyBytes`.

All file paths are hardcoded to the author's machine: `E:\Opencode\game\classes\{pd0,a,ma,sa,l0..l3}`.
No resource files are in the upload. `GZIPInputStream` imported, never used.

| Method | Body |
|---|---|
| `e(MIDPStub)` L135 | T — stores stub only |
| `loadAll()` L145 | R — calls the 7 loaders in order. **Never called by anyone** |
| `loadPD0()` L169 | P — reads the file into a byte array, records size, allocates `short[36]`/`byte[25]` **zero** tables, never parses a single table |
| `loadAFile()` L227 | P — walks LE-u16 block lengths and counts blocks (cap 570, not 312), stores nothing; font/story/language extraction blocks are empty `if`s; sets `aLanguageOrder={0,1,2,3,4}` |
| `loadMAFile()` L311 | R/P — splits file into 10 chunks at hardcoded offsets, but **does not compile**: `maChunkData = new byte[10]` (L334) vs declared `byte[][]`. No RLE decode, no tile grid built, map dims never set |
| `loadPIFiles()` L362 | P — allocates empty arrays only (`byte[31][]`, widths/heights, a 12×240×130×4 zero backdrop buffer, `byte[6][]`); opens no file, decodes no PNG. Every image entry stays `null`, every dimension 0 |
| `loadSAFile()` L395 | R but buggy — `saSongLength[i] = saSongOffset[i+1] - offset` reads the **next** offset before it is set (still 0), so for i=0..3 length is negative → `new byte[negative]` throws `NegativeArraySizeException`, which is not caught (only `IOException` is). Also parses SMF header bytes at wrong offsets |
| `loadLevelFiles()` L459 | P — prints whether `l0..l3` exist; loads nothing |
| `setupGrids()` L481 | R/P but **does not compile**: `tileGrid = new byte[96][96]` (L499) and `tileGrid[y][x]=0` (L505) vs declared `byte[]`. Identity permutation, path buffer `[2][101][80]`, frontier `[3][2][96]` allocated; tile grid all zeros |
| `getPI0Image/Width/Height`, `getPI9Image/Width/Height`, `getSASong/Length`, `getPI8Backdrop` L513–602 | R — bounds-checked, but NPE if called before `loadAll()` (`pi0ImageData.length` etc. on null). `getPI8Backdrop` slices the zero buffer |
| `get/setFontSheetIndex`, `getMapWidth/Height`, `get/setAppMode/ScreenCode/UiMode/GlobalTick`, `getIdentityPermutation/VillagerPathBuffer/Frontier` L537–616 | T ×14 |
| `getTileGrid()` L617 | T/P — `return (byte[]) tileGrid.clone()`; type conflicts with the 2-D usage in `setupGrids`, and `f` wants `short[][]` anyway, so this can never feed the renderer as-is |

## 4. `f.java` — screen driver / renderer / input (1029 lines)

Fields: `MIDPStub stub`, `b world`, `e assets` (assets assigned in ctor, **never read again**);
`boolean softkeyL/softkeyR`, `keyTapFlag`, `byte keyRepeatTimer`;
`static final BUFFER_WIDTH=264, BUFFER_HEIGHT=224`;
`BufferedImage offScreenBuffer`, `Graphics2D offScreenGraphics`;
`short[][] tileGrid` (own copy, zero-filled, only settable via never-called `setTileGrid`);
`short[][] minimapBuffer[40][60]` (allocated, never used);
`int selectedEntityId=-1`, `boolean[10] controlGroupsSelected`;
cutscene: `inCutscene`, `cutsceneType`, `byte[196] cutscriptTable`, `cutsceneFrame`, `cutsceneConfirm`;
`loadingBarProgress/Visible`, `isPaused`, `hasSavedGame/hasCustomGame` (mostly never read);
`MARKER_START=-117`, `MARKER_END=-114` (never used).
There are **no fields** for appMode/screenCode/uiMode/cursor/camera — those live (duplicated) in
`b`, `e`, and both frames; `f` reads mode from `world` only.

| Method | Body |
|---|---|
| `f(MIDPStub, b, e)` L143 | R — creates 264×224 ARGB buffer + graphics, zero tile/minimap grids |
| `run()` L172 | R/P — `while(true)`: `advanceScreen→updateDispatch→(world.simTick if mode 1)→renderScene→stub.requestRepaint→Thread.yield`, break when `!stub.isRunning()`. **No sleep/throttle at all** — a busy spin. Exceptions swallowed, so a persistent NPE also spins silently. Never called; class doesn't implement `Runnable` |
| `advanceScreen()` L223, `dispatchMenuScreen()` L271, `renderProjectiles()` L615, `renderWarIcons()` L634, `keyPressed(int)` L749 | **E** — comment-only. (`keyPressed` being empty while `processKeyPress` exists but is only referenced in a comment at L777 means keyboard input into `f` is dead) |
| `updateDispatch()` L239 | R but **does not compile**: calls undefined `dispatchBottomMenu()` (L260) for uiMode 2/4 |
| `dispatchInGame()` L282 | T — calls `pickCursorEntity()` |
| `pickCursorEntity()` L299 | P — `selectedEntityId = (selectedEntityId+1)%101` every tick; cycles selection through all ids instead of picking under a cursor |
| `renderScene()` L325 | R — clear, then terrain/selection/entities/projectiles/war/HUD in mode 1, menu in mode 0 |
| `renderTerrain()` L383 | P — draws grey/dark-grey checkerboard rects (tile id from its own all-zero grid, so always the `<175` branch; the `175–231` branch also has the `new Color(0xAA,0x99,0x44,true)` compile error at L494). Coordinates are invented (`x*16/6`), visible window ~18×12 tiles. No sprite/tile images from `e` are ever drawn |
| `renderEntities()` L506 | P — loops villagers/buildings reading HP/facing/species/type/level into locals and **draws nothing** |
| `renderSelectionBox(int)` L599 | P — fixed `drawRect(100,100,50,50)` regardless of entity |
| `renderHUD()` L647 | P — one translucent black bar at the bottom; no text/icons/HP |
| `renderMenuScreen()` L683 | P — fills buffer dark grey |
| `paint(Graphics)` L707 | R/P but **does not compile**: `getWidth()/getHeight()` (L735–736) — `f` extends nothing. Also clamps the (−11,−8) offset to (0,0) and blits with a wrong `drawImage` overload shape (src rect used as dest). Never called by any frame/canvas |
| `processKeyPress(int)` L781 | P — switch over arrows/WASD/space/esc/digits, every case empty except space/enter clearing `keyTapFlag`. Dead code |
| `keyReleased(int)` L845 | R/P — `keyRepeatTimer++`, sets tap flag if <4, then `processKeyRelease` resets timer to 0; so tap is set on essentially every release. Never called |
| `processKeyRelease(int)` L865 | T — `keyRepeatTimer=0` |
| `softkeyLeft/Right()` L879/889 | T — set flag, nothing consumes it. Never called |
| `getOffScreenBuffer`, `set/getSelectedEntityId`, `set/getControlGroupSelected`, `setCutscene`, `isCutsceneConfirmed`, `get/setCutscriptEntry`, `isKeyTap`, `resetKeyTap` L904–1028 | T (bounds-checked where relevant) |
| `setTileGrid(short[][])` L909 | R — row-wise copy; never called, and `e`'s grid is `byte[]`/`byte[][]`, not `short[][]` |
| `advanceCutscene()` L951 | R/P — frame++ wraps at 196, sets confirm; no script execution |
| `handleSave()` L985, `handleLoad()` L998 | **Do not compile**: `world.getGameFrame()` — `b` has no such method (and the `saveGame/loadGame` that exist in `MIDPStub.java`'s frame are `private`) |
| `update()` L1008 | T — decrements `keyRepeatTimer`; never called (`run()` doesn't call it) |

## 5. `JFrameFrame.java` — Swing frame (607 lines, `game.system`)

Fields: `serialVersionUID`, `boolean running=true`, `tribes midlet` (stored, never read),
`MIDPCanvas canvas`, `boolean fullscreen` (never used — no setter, which `MIDPCanvas` calls),
`tick/subTick`, `byte appMode/screenCode/uiMode/musicTrack/musicVolume=40`, `vibration`, `difficulty`,
stores `entityStore/buildingStore/animalStore/nodeStore` (**a second, separate copy** of `b`'s stores),
`var_short_arr_a/var_byte_arr_a/var_short_arrarr_b/var_byte_arrarr_j/var_int_arr_a/var_boolean_a`
(declared, never allocated or used), `boolean[8] keyHeld`, `keyTapFlag`, `byte keyRepeatTimer`.

| Method | Body |
|---|---|
| `JFrameFrame(tribes)` L58 | R — title/layout/close-op, allocates 4 stores, `initializeDefaultState()`, creates+adds `MIDPCanvas`, key listener (map → `processGameAction` + `canvas.setGameAction(code)` ← **undefined method**), resize listener → repaint, then **starts the game loop inside the constructor**. No `pack()`/size/visibility — caller must do it |
| `initializeDefaultState()` L129 | R — near-duplicate of `b.initializeDefaultState()` (villagers/buildings seeded the same way) into this frame's own stores |
| `setCanvasParent(MIDPCanvas)` L281 | T — never called |
| `mapKeyToGameAction(int)` L286 | R — AWT VK codes → invented action codes (FIRE=8, up=50, down=56, left=52, right=54, digits 0/49/51/55/57, esc=35, subtract/decimal=−10). `private`, but `MIDPCanvas.getGameAction` calls it. Note actions 42 (left softkey) can never be produced by this mapping |
| `processGameAction(int,boolean)` L346 | R/P — softkey 42→uiMode=2, 35→back/exit (`running=false` in menu), direction held flags, tap detection. Digit actions fall through unhandled; `handleDigitKey` is never called from here |
| `handleDigitKey(int,boolean)` L404 | R/P — digit 1/3 set screenCode=19 etc. **Dead code** (no caller in this file) |
| `startGameLoop()` L430 | R/P — thread, ~15 FPS gate, `updateGameState()+repaint()`, tick counters. **`private`**, but `tribes` calls it. Double-counts ticks (`updateGameState` also increments) |
| `updateGameState()` L473 | P — increments tick/subTick, empty `%4` block, `updateInput()+updateMusic()`; all sim/dispatch is comments. Never touches `b`/`f` (it has no reference to them) |
| `updateInput()` L512 | P — only consumes/clears `keyTapFlag` |
| `updateMusic()` L538, `main(String[])` L605 | **E** — comment-only |
| `requestRepaint()` L548 | T — `repaint()`. But neither this frame nor `MIDPCanvas` overrides `paint`, so repaint draws an empty Swing frame |
| `setRunning/isRunning`, `getEntityStore/getBuildingStore`, `get/setAppMode/ScreenCode/UiMode/Tick/SubTick` L555–602 | T ×13. (`setAppMode(byte)` vs `tribes` passing `int` literals 1/0 — compile error once types resolve) |

Missing from this class that other files expect: no-arg constructor (`PrehistoricTribesWindows`),
`loadGame()`/`saveGame()` (`tribes`, and `f` via `b`), `setFullscreen(boolean)` (`MIDPCanvas`),
public `startGameLoop`, accessible `running` (`tribes.destroyAppResources` writes the field directly).

## 6. `MIDPStub.java` — two public classes, no `MIDPStub` (649 lines, `game.system`)

Imports `javax.microedition.lcdui.{Canvas,Graphics,Image}`, `media.{Manager,Player}`,
`rms.RecordStore` — none exist on desktop; `Graphics/Image/Manager/Player/Properties/BufferedImage`
are imported and unused.

### 6a. `MIDPCanvas extends Canvas` (MIDP) L25 — public class in wrongly-named file (error L25)
Fields: `JFrameFrame parentFrame`, `boolean fullscreen`.
Methods: `setParentFrame` T; `serviceRepaint()` R (parent repaint) but `@Override` fails without
MIDP Canvas; `getGameAction(int)` R but calls `parentFrame.mapKeyToGameAction` which is `private`
in both frame versions, and NPEs if parent unset; `setFullScreenMode(boolean)` R but calls
undefined `parentFrame.setFullscreen(...)`; `isFullScreenMode()` T.
**No `paint`, no `setGameAction`** (both frames call `canvas.setGameAction(code)`), no key handling.
If `Canvas` were the real MIDP class it is not an AWT `Component`, so `add("Center", canvas)` in
both frames could never work — the stub Canvas must extend a Swing/AWT component for this design.

### 6b. `JFrameFrame extends java.awt.Frame` L68 — duplicate of §5, public class in wrongly-named file (error L68)
Fields: same set as §5 minus `midlet`/`fullscreen`, plus a parallel set of original-name fields
`var_byte_Q/V/Q_prev/v/w/e/U`, `var_int_c/d/X/aP/aR`, `var_boolean_Z/Y` (mostly never used;
`var_int_c` is written in `updateGameState`, the rest are dead). `running=false` initially here
(vs `true` in §5).

| Method | Body |
|---|---|
| `JFrameFrame()` L117 | R/P — layout, canvas, stores, key listener (same undefined `canvas.setGameAction`), window listener. Calls `setDefaultCloseOperation(EXIT_ON_CLOSE)` — **does not exist on `java.awt.Frame`** (masked in the log by the duplicate-class/missing-type errors). Does not seed default state, does not start loop |
| `mapKeyToGameAction` L182 | R — same mapping as §5 minus the ESC→35 case |
| `processGameAction` L238 | R/P — like §5, plus digit branch `action>=0 && action<=9 → handleDigitKey`, which is near-dead because mapped digit actions are 0/49/51/55/57 (only `0` qualifies, and `handleDigitKey` ignores 0) |
| `handleDigitKey` L318 | R/P — same as §5 |
| `startGameLoop()` L352 | R/P — `public` here; thread ~15 FPS, `updateGameState+renderFrame`, tick/subTick |
| `updateGameState()` L404 | P — counters + calls the five process/update stubs below |
| `processVillagerTick()` L452 | P — loops 101 ids, reads HP fields into locals, does nothing with them (and reads field 65 as "hpMax", 85 as "hpCurrent", inconsistent with `b`) |
| `processBuildingTick` L488, `processAnimalTick` L497, `processNodeTick` L505, `updateInput` L512 | **E** — comment-only |
| `renderFrame()` L537 | P — comments + `repaint()`; no painting anywhere |
| `updateMusic()` L560 | P — empty if/else on music flags |
| `saveGame()` L577 | R/P but broken — `private`; uses MIDP `RecordStore`; `dos.toByteArray()` doesn't exist on `DataOutputStream`, and `addRecord(byte, …)` should be `addRecord(byte[], …)` (both masked in log). Only saves 3 settings bytes, no game state |
| `loadGame()` L606 | R/P but broken — `private`; on any exception deletes the store and **calls itself recursively**; since it reopens with `create=false`, a missing store throws again → unbounded recursion / `StackOverflowError` on first run |
| `requestRepaint()` L632 | T — `canvas.repaint()` (NPE if canvas null) |
| `main(String[])` L638 | R — `new JFrameFrame()`, 320×240, visible, `loadGame()`, `startGameLoop()`. A third entry point, conflicting with the other two |

This class lacks `setRunning/isRunning`, `set/getAppMode/ScreenCode/UiMode/Tick`, `setFullscreen`,
and the `tribes` constructor that §5 has and `tribes.java` needs. The two `JFrameFrame`s are
alternative drafts of the same class, not collaborators — exactly one can survive.

## 7. `tribes.java` — MIDlet shell (125 lines, `game`)

Fields: `boolean midletPaused`, `Display display`, `JFrameFrame gameFrame` (**no import** —
`JFrameFrame` is in `game.system`, this file only imports `game.system.MIDPStub`, itself missing),
`startScreen startScr`, `gameScreen gameScr`, `minimapScreen minimapScr`, `pauseScreen pauseScr`
(four undefined types; only `gameScr` is ever constructed, the other three are never assigned —
`returnToMenu` passes the always-null `startScr` to `display.setCurrent`).

| Method | Body |
|---|---|
| `tribes()` L33 | R/P — `Display.getDisplay(this)`, `new JFrameFrame(this)`, `gameFrame.loadGame()`, `gameFrame.startGameLoop()` (the §5 ctor already started the loop → would run two loop threads). Settings/RMS load is comments only |
| `startApp()` L52 | T/P — `display.setCurrent(gameFrame)`; a Swing `JFrame` is not a MIDP `Displayable`, so this only compiles against a fake `Display.setCurrent(Object)` |
| `pauseApp()` L61 | T — sets flag only |
| `destroyApp(boolean)` L67 + `destroyAppResources()` L73 | R/P — `gameFrame.running=false` (field is `private` in §5), `dispose()` |
| `beginGame()` L82 | R/P — `gameFrame.setAppMode(1)` (int vs byte param), lazily `new gameScreen(this, gameFrame)`, `display.setCurrent(gameScr)`. **Never called** |
| `returnToMenu()` L98 | R/P — `setAppMode(0)`, `setCurrent(startScr)` (null). Never called |
| `getDisplay()`, `getGameFrame()` L106/111 | T |
| `main(String[])` L116 | R — `new tribes(); midlet.startApp();` catching undefined `MIDletStateException`. Second entry point |

## 8. `PrehistoricTribesWindows.java` — entry point (73 lines, `game`)

No fields. `main` L16: **R/P** — sets look-and-feel via
`UIManager.systemLookAndFeelClassName` (**field doesn't exist**; it's
`UIManager.getSystemLookAndFeelClassName()`), `new JFrameFrame()` (no import, and no no-arg ctor
in §5), size 350×300, title, `EXIT_ON_CLOSE` (only valid if §5's Swing frame wins), visible,
resize listener with **E** body, window listener calling `setRunning(false)` + `System.exit(0)`
(the `instanceof JFrameFrame jFrame` pattern is redundant).
The comment claiming "the tribes MIDlet constructor already created the gameFrame / loaded state /
started the loop" is false for this entry point: `tribes` is never constructed here, and neither
are `a/b/e/f`. `MIDPStub` and `java.awt.*` imports are unused.

## 9. `run.bat`

Assumes a layout that was not uploaded: `cd /d "E:\Opencode\prehistoric-remake-v2"`, compiles
`.\src\game\*.java .\src\system\*.java` into `.\bin`, runs `game.PrehistoricTribesWindows` with
`-cp .;.\bin`, JDK 17 at `C:\Program Files\Java\jdk-17`. The upload is flat (`src-original/*.java`)
with packages `game` and `game.system`, so as-is the batch file compiles nothing from this tree.

---

## Wiring: who constructs / calls whom

Constructions that exist in the code:

```
PrehistoricTribesWindows.main ──new──> JFrameFrame()            ✗ no import, no such ctor in §5
tribes.main ──new──> tribes ──new──> JFrameFrame(this)         ✗ no import; loadGame/startGameLoop not accessible in §5
                          └──new──> gameScreen(this, gameFrame) ✗ class missing (only in beginGame, never called)
MIDPStub.main ──new──> JFrameFrame()  (§6b duplicate)          ✗ duplicate class
JFrameFrame (§5 and §6b) ──new──> MIDPCanvas, setParentFrame(this)
a.createPlayer ──new──> SimpleBeepPlayer
```

**Nobody constructs:** `MIDPStub` (class doesn't exist), `a`, `b`, `e`, `f`,
`startScreen`, `minimapScreen`, `pauseScreen`, and `tribes` from the Windows entry point.

**Nobody calls:** `e.loadAll()`, `b.setPD0Tables(...)`, `b.mainTick()`, `f.run()`, `f.paint(...)`,
`f.keyPressed/keyReleased/softkeyLeft/softkeyRight/update/handleSave/handleLoad`,
`f.setTileGrid(...)`, `a.aQ(...)`, `a.setMusicVolume/stopMusic`, `tribes.beginGame/returnToMenu`,
`JFrameFrame.handleDigitKey` (§5), `f.processKeyPress`, and most of `b`'s public API
(`pathfind`, `assignBuilding`, `exitBuilding`, `drainHP`, `checkDeath`, `workAction`, `callToArms`, …).

**State is duplicated, never shared** — the core wiring gap behind the compile errors:

- Entity/building/animal/node stores exist in **three** independent copies: `b`, `JFrameFrame` (§5),
  `JFrameFrame` (§6b). `f` renders from `b`'s copy; the frames tick their own copies; nothing syncs them.
- `appMode/screenCode/uiMode` + tick exist in `b`, `e`, §5 and §6b. `tribes.beginGame` sets the
  frame's copy; `f` reads `b`'s copy — so even if called, the game would stay in menu mode in `f`.
- pd0 tables: `e` "loads" zero tables, `b` has its own zero tables, `setPD0Tables` is the intended
  bridge and is never called (and `e` exposes no getter for its pd0 tables to pass).
- Tile grid: `e.tileGrid` (`byte[]`/`byte[][]`) vs `f.tileGrid` (`short[][]`) — type-incompatible,
  never transferred; `f` renders its own all-zero grid.
- Images: `e` allocates null pi0/pi9 entries; `f.assets` is never read; renderer draws grey rects.
- Music: `e` loads `/sa` songs into `saSongData`; `a` ignores `e` entirely and searches the disk
  for `music_track_N.mid`; `aQ` is never called; both frames' `updateMusic` are empty.
- Input: frame key listener → frame's own `processGameAction` + undefined `canvas.setGameAction`;
  `f`'s input methods are never invoked, and `f` has no cursor/camera fields to move anyway.
- Painting: `f.paint` ← nobody; frame/canvas `repaint()` → no `paint` override → blank window.
- Save/load: three incompatible sketches (`tribes`→frame, `f`→`world.getGameFrame()`,
  §6b's private RMS methods); §5 frame has none.

## Compile errors (compile-as-is.log, 75) — missing symbols grouped

| # | Missing / wrong symbol | Where | Count in log |
|---|---|---|---|
| 1 | `game.system.MIDPStub` — class does not exist | imported in `tribes, PrehistoricTribesWindows, a, b, e, f`; field+ctor type in `a,b,e,f` | 14 |
| 2 | `javax.microedition.lcdui.{Canvas,Graphics,Image}` + `lcdui.*` | `MIDPStub.java` L11–13, `tribes` L9 | 4 |
| 3 | `javax.microedition.media.{Manager,Player}` | `MIDPStub.java` L14–15, `a` L16–17 (+ `Player` type uses in `a` L30×2,222,251) | 8 |
| 4 | `javax.microedition.rms.RecordStore` | `MIDPStub.java` L16 | 1 |
| 5 | `javax.microedition.midlet.*` → `MIDlet`, `Display`, `MIDletStateException` | `tribes` L8,16,19,35,106,122 | 6 |
| 6 | `JFrameFrame` not imported into package `game` | `tribes` L20,42,111; `PrehistoricTribesWindows` L25,66 | 6 |
| 7 | `startScreen`, `gameScreen`, `minimapScreen`, `pauseScreen` | `tribes` L27–30,88 | 5 |
| 8 | Public class in wrongly-named file: `MIDPCanvas`, `JFrameFrame` inside `MIDPStub.java` | L25, L68 | 2 |
| 9 | `MIDPCanvas.setGameAction(int)` | `JFrameFrame.java` L102,110 (×2 more in `MIDPStub.java`, masked) | 2 |
| 10 | `@Override` with no supertype method (`serviceRepaint/getGameAction/setFullScreenMode/isFullScreenMode`) | `MIDPStub.java` L33,40,51,59 | 4 |
| 11 | `JFrameFrame.mapKeyToGameAction` is `private` | `MIDPStub.java` L48 | 1 |
| 12 | `JFrameFrame.setFullscreen(boolean)` | `MIDPStub.java` L55 | 1 |
| 13 | `UIManager.systemLookAndFeelClassName` (field) | `PrehistoricTribesWindows` L19 | 1 |
| 14 | `@Override` ×7 + `Player.TYPE_MIDI` in `SimpleBeepPlayer` | `a` L261–315 | 8 |
| 15 | `level` out of scope; `processSocialBehavior(int,int,int)` undefined | `b` L505, L714 | 3 |
| 16 | `maChunkData: byte[] → byte[][]`; `tileGrid: byte[][] → byte[]`; `tileGrid[y][x]` on `byte` | `e` L334, L499, L505 | 3 |
| 17 | `dispatchBottomMenu()` undefined; `new Color(int,int,int,boolean)`; `getWidth()/getHeight()` on plain class; `b.getGameFrame()` | `f` L260, L494, L735–736, L993, L1003 | 6 |
| | **Total** | | **75** |

### Latent errors masked by the above (will surface once the 75 are fixed)

- **Duplicate class** `game.system.JFrameFrame` (§5 vs §6b) — not in the log, but unavoidable once
  both files compile; one must be deleted/renamed.
- `tribes`: `gameFrame.loadGame()` absent in §5 / `private` in §6b; `startGameLoop()` `private` in
  §5; `gameFrame.running=false` writes a `private` field; `setAppMode(1)`/`setAppMode(0)` int→byte;
  `display.setCurrent(JFrame)` type mismatch against any honest MIDP `Display`.
- `PrehistoricTribesWindows`: `new JFrameFrame()` — no no-arg ctor in §5; `setDefaultCloseOperation`
  invalid if §6b (AWT `Frame`) is kept.
- §6b frame: `setDefaultCloseOperation(EXIT_ON_CLOSE)` on `java.awt.Frame`;
  `dos.toByteArray()` nonexistent + `addRecord(byte,…)` wrong type in `saveGame`;
  `canvas.setGameAction` ×2; missing `setRunning/isRunning/setAppMode/setFullscreen`.
- `a`: `musicPlayers[index].loop()` — invented `Player` method (only compiles if the stub
  `Player` interface declares it).
- `f`: `stub.requestRepaint()` / `stub.isRunning()` define the minimum `MIDPStub` API surface.
- `e`: getters NPE before `loadAll()`; `loadSAFile` negative-length crash at runtime (not compile).

## Exact minimal fixes to compile (compile-only; this does not make it playable)

Decision first: **keep §5's Swing `JFrameFrame.java`, delete §6b's duplicate frame** (the entry
point already assumes Swing: `EXIT_ON_CLOSE`, `setLocationRelativeTo`). Then, smallest diff:

1. **Layout/packages** — move `a,b,e,f,tribes,PrehistoricTribesWindows` to `src/game/` and
   `JFrameFrame` (+ new files below) to `src/game/system/`; or compile the flat list with
   `javac -d bin src-original/*.java` (javac tolerates flat files; packages decide output dirs).
   Fix `run.bat` paths/`cd` to match, drop the hardcoded `E:\Opencode\...`.
2. **Split `MIDPStub.java`** — delete it as-is; extract `MIDPCanvas` into
   `src/game/system/MIDPCanvas.java`; create a real `src/game/system/MIDPStub.java` with at least
   the surface `f` uses: `public void requestRepaint()`, `public boolean isRunning()`
   (plus `setRunning(boolean)` if the entry point is rewired through it). That alone satisfies the
   six imports and the `a/b/e/f` constructor types.
3. **MIDP APIs — stub them or strip them.** Minimal-diff = vendor tiny stubs:
   `javax.microedition.lcdui.Canvas extends javax.swing.JPanel` declaring
   `serviceRepaint()/getGameAction(int)/setFullScreenMode(boolean)/isFullScreenMode()`;
   `lcdui.Display` with `static getDisplay(MIDlet)` + `setCurrent(Object)`;
   `midlet.MIDlet` abstract with `startApp/pauseApp/destroyApp(boolean)`;
   `midlet.MIDletStateException extends Exception`;
   `media.Player` interface with exactly `start/stop/close/reset/isStartPrefetchComplete/isValid/
   getType/loop` + `int TYPE_MIDI`; `media.Manager` (empty, import-only);
   `rms.RecordStore` only if §6b's save/load is kept (otherwise delete the import).
   Cleaner desktop route: delete the MIDP types from `tribes`/`a`/`MIDPCanvas` instead — more edits,
   no fake API. Either way, unused imports (`Graphics/Image/Manager/Player/Properties` in
   `MIDPStub.java`, `Manager` in `a`, `GZIPInputStream` in `e`) can simply be removed.
4. **`MIDPCanvas`** — add `public void setGameAction(int code) {}` (or store it);
   make `JFrameFrame.mapKeyToGameAction` package-private/public; add
   `JFrameFrame.setFullscreen(boolean)` (store the existing `fullscreen` field);
   guard `getGameAction` against null `parentFrame`.
5. **Screens** — either delete `tribes`' four screen fields + `beginGame`'s `gameScreen`
   construction (smallest), or add four stub classes in `game`, with
   `gameScreen(tribes, JFrameFrame)` ctor. Add `import game.system.JFrameFrame;` to
   `tribes.java` and `PrehistoricTribesWindows.java`.
6. **Frame API used by others** — in §5 `JFrameFrame`: add public no-arg ctor
   `public JFrameFrame() { this(null); }`; make `startGameLoop()` public; add public
   `loadGame()`/`saveGame()` (even empty) or remove the calls in `tribes`; in `tribes` replace
   `gameFrame.running=false` with `gameFrame.setRunning(false)` and `setAppMode(1/0)` with
   `setAppMode((byte)1/(byte)0)` (or add an `int` overload).
7. **`PrehistoricTribesWindows` L19** — `UIManager.getSystemLookAndFeelClassName()`.
8. **`b`** — L505: hoist `int level = buildingStore[base+13] & 0xFF;` above the `if/else` in
   `processHutBuilding`; L714: add `private void processSocialBehavior(int,int,int) {}` or route
   tasks 109/110 to `processSocialPair`.
9. **`e`** — L334: `maChunkData = new byte[10][];` L71: change `tileGrid` to `byte[][]` and fix
   `getTileGrid()` return type accordingly (or keep `byte[]` and rewrite `setupGrids` L499–505 to
   1-D indexing `tileGrid[y*96+x]`).
10. **`f`** — add `private void dispatchBottomMenu() {}`; L494:
    `new Color(0xAA,0x99,0x44)` (drop the `true`) or `new Color(0xAA9944)`; L735–736: replace
    `getWidth()/getHeight()` with `BUFFER_WIDTH/BUFFER_HEIGHT` (or pass a `Component`);
    L993/L1003: replace `world.getGameFrame().saveGame()/loadGame()` with calls through `stub`
    (add `saveGame/loadGame` to `MIDPStub`) or delete.
11. **`a`** — compiles once the stub `Player` interface in step 3 matches its usage; no other edit
    needed for compilation.

After 1–11 it should compile, but at runtime it will still: open a blank 350×300 window
(no `paint`, `f` never constructed), tick an empty frame loop, load no assets (hardcoded
`E:\Opencode\game\classes\...` paths, `loadAll` never called), play no music, and accept input
that only flips flags in the frame. Making it *playable* is the wiring work in the previous
section — construct `e→loadAll`, `b`, `a`, `f(stub,b,e)` in one place, share one store/mode/tick
state, delegate `paint`/keys to `f`, throttle `f.run()` (or drive it from the frame loop, not
both), and replace the placeholder bodies listed per class above.
