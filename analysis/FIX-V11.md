# Prehistoric Tribes fix-v11 — YouTube LGgLRj9mhBg frame match (30 Dec 2026)

Video: "Prehistoric Tribes/HARD/Level 4-Wastelands", 53:30, portrait
emulator recording (bottom white touch controls are not the game).
642 frames extracted every 5s to video-lggl/frames, 9 contact sheets
video-lggl/sheets, key frames enlarged video-lggl/key_*.jpg.

## Found in video
- Gear Games logo; title screen with "PLAY MUSIC?" parchment (00:05).
- Story intro: title WASTELANDS, illustration, parchment text; in-game
  dialogue = top parchment speech box with portrait + name.
- Pause parchment: RESUME / LOAD / SAVE / OPTIONS / HELP / QUIT
  (13:50, 16:20, 20:45, 22:40, 24:20, 25:20, 27:30, 31:10, 34:45,
  35:40, 37:55, 41:20, 45:50).
- Save: "PREVIOUS SAVE DATA WILL BE LOST! CONTINUE?" (05:05),
  "GAME SAVED." parchment (12:05, 48:15, 49:45). No slot list shown.
- Build/upgrade panel bottom: thumbnail, NAME, description
  ("KITCHEN - PEOPLE EAT HERE, A COOK IS NEEDED TO COOK MEALS.",
  "ARMOURY - AN ARMOURER PRODUCES WEAPONS HERE."), cost top-left
  (upgrade costs 30/20 kitchen, 20/10 armoury), arrows, green tick /
  red X, "PLACE THE BUILDING.", blue corner brackets + yellow "!".
- Villager select: top panel portrait, NAME (MUMBO), sex+age, mood
  face, heart+HP, hunger/tired bars, skill icons; bottom parchment
  message + icon row ("CALL TO ARMS!", "BACK TO WORK", "SELECT A
  VILLAGER.", "NEED RESOURCES!", "ENEMY SIGHTED!").
- Combat close: thrown axes/tomahawks fly as spinning pale discs
  (42:25), spear/stone projectiles, white starburst, damage numbers
  with minus, big hits red (-17/-16, 50:15), green/red health bars.
- Full map screen (27:55, 49:35): parchment, explored land, orange
  building blocks, blue lake, green camera rectangle, hand cursor.
- Win: SCORE parchment (53:20) POPULATION / BUILDINGS BUILT /
  BUILDINGS RAZED / ENEMIES KILLED / RESOURCES / TOTAL SCORE,
  player vs enemy columns; then next story "A NEW HOME" (53:25).
- Terrain: Wastelands = smooth orange dirt dominant, bright green
  grass patches, palm/round trees, stone-fenced sandy yards, teepees,
  black scallop fog. No day/night tint anywhere in 53 minutes.

## Not found in video (honest)
- Settings/OPTIONS screen itself: menu item seen, never opened.
- Save/load slot list: only confirm + GAME SAVED parchments.
- Night: black areas are fog of war, not night.
- Disco dancing close-up and kitchen eating close-up: buildings and
  thought bubbles seen, no clear close-up in 5s frames.
- Shaman spell menu open: sanctuary/shaman dialogue and "learned new
  magic" dialogue seen (09:05, 43:50), spell menu itself not shown.
- Lose screen: player wins; no defeat screen.

## Fixed in fix-v11
- Pause menu original order/labels RESUME LOAD SAVE OPTIONS HELP
  (MAIN MENU extra kept) QUIT.
- Save over existing slot asks "PREVIOUS SAVE DATA WILL BE LOST!
  CONTINUE?" YES/NO; after saving message "GAME SAVED."
- SCORE screen on victory/defeat with tracked built/razed/killed
  counters per tribe, population, resources, total (formula ours,
  labelled: pop*10+built*25+razed*50+killed*20+resources; original
  formula unknown).
- Full map screen: M key / Map icon button, parchment, orange
  building blocks, green camera rectangle, click jumps camera.
  Small minimap kept (Zisan click feature), same colours.
- Build info parchment bottom: thumbnail, NAME, original
  description, cost, "PLACE THE BUILDING.", red X cancel.
- Wastelands (q4) + desert pass (q8): orange dirt dominant again
  (objects stand on dirt, interior dirt smooth not cobblestone);
  other levels keep grass-dominant. Test: dirt 39194 > grass 28283.
- Tomahawk/stone axe projectiles spin as pale discs; damage numbers
  show minus, red for hits >=10, dark for small.
- Kept plan systems: night, disco, kitchen recipes, shaman spells,
  marriage/church, rice, livestock, minimap, bottom icon bar.

## Tests
- run_tests TESTS PASS (new fix-v11 asserts), smoke_all SMOKE ALL
  PASS 20 levels. Screenshot screenshots/fix-v11-wastelands.png.
