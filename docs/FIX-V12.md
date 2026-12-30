# FIX-V12 — Live original play (JarNova emulator) match

Zisan said the game still has many errors and told Muse to play the
original online. Parent agent played the original in the JarNova
emulator and gave these live observations; this build matches them.
Zisan's plan changes are kept: English only, hut capacity 10, 4x
maps, new systems (marriage/church/rice/livestock/etc.), all levels
unlocked, enemy attacks only after year 40, idle villagers stand.

## Live observation -> what was wrong -> fix

| Live original | Before (fix-v11) | fix-v12 |
|---|---|---|
| Language parchment first | Straight to main menu | LANGUAGE parchment, ENGLISH only (plan: other languages removed) |
| "PLAY MUSIC?" parchment | No | PLAY MUSIC? YES/NO, sets music setting |
| Main menu PLAY HELP OPTIONS ABOUT EXIT | Campaign/Custom/Load/Options/Help/About/Quit | PLAY HELP OPTIONS ABOUT EXIT exactly |
| OPTIONS: MUSIC ON, HINTS ON, ◀ ▶ triangles | Text toggle buttons, no HINTS | MUSIC/HINTS rows with ◀ ▶; hints off hides objective line. Extra settings (volume/sound/speed/fullscreen) kept below |
| PLAY > CAMPAIGN/CUSTOM > DIFFICULTY EASY/HARD > tutorial prompt | Campaign/Custom straight to level list | PLAY menu, CAMPAIGN/CUSTOM, DIFFICULTY EASY/HARD, level list, OUTSIDE asks PLAY TUTORIAL? YES/NO (NO = level 2) |
| Intro: OUTSIDE banner, yellow dialogue | Speaker title, brown text | Level-name banner (OUTSIDE), speaker in red, dialogue yellow |
| HUD top torn tan bar, icons + counts | Flat parchment strip | Torn tan bar (thick dark bottom edge), same icon/count order |
| Bottom tan bar, green check / pause | Pause only | Green ✓ (confirm/close) + green \|\| pause |
| 7/9/3 grid | "7 9 3~" hint text | Keypad grid 7 8 9 / 4 5 6 / 1 2 3 in bottom bar |
| Red menu | Parchment toolbar | Q toggles red-brown menu strip |
| Blue corner cursor | Brackets only on selected building | Blue corner brackets follow mouse tile + building brackets kept |
| Green health bars | Panel HP bar red | Panel/building/villager HP bars green (red only when critical) |
| "!" speech bubbles | "!" only over workerless building | Also white speech bubble "!" over hungry/unhappy/fleeing villagers |
| Villager panel: portrait, sex, age, heart, mood, hunger/sleep bars, stat icons | Already present (fix-v10) | Kept, HP bar now green |
| Q toolbar BUILD / CALL TO ARMS! / FORM UP / VILLAGERS / INFO: NONE with icons | Icon bar, names Build/Call Arms/Form Up/Villagers, no INFO, no Q | Q key toggles strip; tooltips BUILD, CALL TO ARMS!, FORM UP, VILLAGERS, INFO: NONE added |
| Build menu parchment, cost, scroll, check/X, descriptions | 2-column grid, no scroll, no check/X, no description in list | 1-column scroll list, name + cost + description, ✓/X row |
| Build costs hut 15/5, store 25/20, kitchen 30/20 | hut 5/10, store 18/18, kitchen 10/20 (the other data row) | Live menu costs are what the player pays: hut 15w/5s, store 25w/20s, kitchen 30w/20s; same row swap for armoury/disco/sanctuary/nursery. Chief's hut kept 50/50 (no live observation). NOTE: this reverses the fix-v6 "Claude swapped" conclusion for build vs upgrade rows — live UI is ground truth for the build menu; upgrade now uses the other row |
| Pause RESUME SAVE OPTIONS HELP QUIT | RESUME LOAD SAVE OPTIONS HELP MAIN MENU QUIT (video) | RESUME SAVE LOAD OPTIONS HELP MAIN MENU QUIT — live order, LOAD kept because the Wastelands video clearly showed LOAD in pause (reconciled, not removed), MAIN MENU kept as desktop extra |
| "GAME SAVED." | Already present | Kept, with save-over confirm |

## Honest remaining
- Font is still not the original pixel font; portrait is a sprite crop.
- Landscape desktop screen cannot look identical to the portrait
  phone original; layout/order/labels now match, proportions differ.
- Build-cost row swap needs playtest balance check (tutorial starts
  with zero stock, hut now 15 wood).
- Score formula still ours (original unknown, fix-v11).
