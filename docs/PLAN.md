# Level-wise change plan

Zisan's plan, collected 29 Dec 2026. More changes coming; nothing here is
implemented yet.

## Global changes

1. **All levels unlocked.** No level is locked behind finishing the previous
   one; any level can be played directly from the start.
2. **Every map bigger.** Enlarge each level's map (up to the engine's 96x96 cap).
3. **Animals.** Tigers stay as the dangerous wild animal. Add cow, buffalo
   and goat as food animals (peaceful, hunted for food). New sprites in the
   original style, approved by Zisan 29 Dec 2026. Villagers hunt them with
   the existing hunting task, same as wild animals.
4. **Rice farming.** The villager given the rice order does the whole
   cycle himself: goes to the jungle to search for and bring rice seed,
   plants it, when it ripens harvests it, deposits it, then plants again
   — a repeating loop, like the existing gathering jobs. The cook takes
   the deposited rice to the kitchen to cook. New field sprites in the
   original style.
5. **Hut capacity 10.** One hut houses 10 villagers (was 4), designed so
   it reads as a bigger home.
6. **Chief family.** Chief and chief's wife live in the chief's hut;
   only the chief has children with the chief's wife. The chief's child
   becomes the next chief, strong from birth.
7. **Marriage.** Villagers have white or black skin. Whoever likes
   someone marries them; a wedding ceremony with the whole village.
   A separate church building with a Church Father who only performs
   marriages and never marries himself. Children only with one's own
   spouse.

## Level changes

### 4th level (q3 escape)

- Player starts with **10 villagers**.
- With them, attack the enemy and **capture/occupy the enemy's land**.
- After capturing, the enemy attacks back in waves at intervals.
- **Survive/defeat 10 waves** to win and move to the next level.

| Level | Scenario | Enemy | New habits | Map size | Win/lose |
|---|---|---|---|---|---|
| q0 outside (tutorial) | | | | | |
| q1 outside | | | | | |
| q2 revenge | | | | | |
| q3 escape | 10 villagers, attack enemy, capture their land, then defend it | Enemy waves at intervals after capture | | | Win: survive 10 enemy waves |
| q4 wastelands | | | | | |
| q5 a new home | | | | | |
| q6 a new home | | | | | |
| q7 the end | | | | | |
| q8 desert pass (custom) | | | | | |
| q9 forest belt (custom) | | | | | |
| q10 slaughter (custom) | | | | | |
| q11 plot of land (custom) | | | | | |
8. **Diseases and sanctuary.** New diseases: (a) red-body sickness —
   patient turns red and lies in front of the sanctuary; (b) cholera —
   if not treated quickly the patient defecates in the river and all
   fish die for 10 years; fish can be caught in one place and released
   in another by a new fisherman job; (c) tree disease — a person
   slowly turns into a tree. Sanctuary gets a patient lying area in
   front. The shaman does not sit idle: he walks around the village
   treating people, and if a couple has no child for a long time he
   casts baby magic on them. A shaman assistant stays inside the
   sanctuary and fetches medicine from the jungle.
9. **Burial.** When someone dies, the whole village gathers, digs a
   grave and buries them; anyone in the village can dig.
10. **Kitchen** seats more people.
11. **Weapons.** Review current wood/stone weapons and what else can be
    made, including from other materials.
12. **Gym + Range + PIA merged** into one training building. Graduates
    ordered as scout patrol the village, otherwise they sit. Trainees
    carry a mic: on seeing the enemy they shout into it and everyone
    gathers at that spot.
13. **Shop.** A grocery-like shop where villagers buy alcohol and have
    fun. Disco: everyone dances naked. Villagers sometimes bathe in
    the river.
14. **Nursery graduates** leave, take their preferred weapon from the
    store themselves; if the store has none, they sit there waiting.
15. **English only.** Whole game in English, names stay English; remove
    the other languages (FR/IT/DE/ES).
16. **Approved updates** (Zisan, 29 Dec 2026): fix building L3 HP drop,
    fix level win-advance bug, more save slots, game speed control,
    seasons (monsoon/winter), day-night with torches and more tigers at
    night, elders telling stories to children. New weapons approved:
    bow and arrow, shield, bone knife, sling, torch, bamboo spear;
    leather from livestock, vines from jungle.
17. **Kingdom structure.** Whatever the player can do, the enemy can do
    too, with the same facilities and real intelligence; the enemy
    attacks. Both sides have several bases. Under the chief there are
    low-chief houses with their own people under them — like a kingdom
    with zamindaris under it. Maps become much bigger for this.
18. **Recipes** (approved as suggested): plain rice; meat-rice (rice +
    cow/goat meat, mood and strength); fish-rice; jungle fruit (light,
    mood). Player picks the recipe at the kitchen, cook fetches
    ingredients.
19. **Shop is free.** Everything in the village is free; alcohol is made
    from jungle fruit and crops gathered by villagers.
20. **Same changes in every level**, whole game. Enemy village has the
    same systems (marriage/church included) — same rules both sides.
21. **Time scale: 1 minute = 1 year** (more systems now, slower years).
22. **Livestock keeping** allowed (plan to be designed). Wild deer/pig
    return after hunting per original spawn rules — verify in code.
23. **River crossing** uses the current fishing system as-is.
24. **Ceremonies**: not the whole village — only family/relatives and
    those with little work attend. Cook/Father/shaman replacements are
    chosen by the player. Alarm is a **drum** (not mic).
25. **Marriage age 14.** A widow may remarry anyone. A man may keep
    2-3 wives.
26. **Tiger trapping** plan wanted. No new tutorial teaching. Computer
    mouse controls.
27. **Bridge** across the river, built by the armoury worker.
28. **All 12 level designs approved** (29 Dec 2026), including level 4
    as Zisan's capture-and-defend design.
29. **Rewrite fallback:** if the original code cannot do it, rewrite
    the game in another programming language keeping the same logic
    and design — but not yet; only if needed.
30. **Shaman spells chosen:** fire, crop curse, baby magic, tree
    disease (plus existing healing/defence/love potion/disease).
31. **Livestock keeping** (approved): byre with a herdsman; grazes the
    herd by day, brings it in at evening; cows give milk to the
    kitchen; calves grow the herd; slaughter on player's order;
    herdsman beats the drum if a tiger comes.
32. **Tiger trapping** (approved): big pit trap on a jungle path baited
    with goat meat; trapped tiger killed for food and leather, or
    kept alive in a cage in the village (children watch, mood up) and
    released at the enemy.
33. **Bigger land, scrolling camera** (approved): screen may stay
    small; moving sideways keeps going across a much bigger map,
    sized as needed (not unlimited).
34. **8 new big maps** (approved): two kingdoms, river delta, tiger
    forest, cattle plains, winter valley, island lake, old ruins,
    three brothers.
35. **Human psychology** (approved): quarrels settled by chief, fear
    (children/elders flee, brave fight), food stealing, friendship,
    jealousy, pride after victory, laziness, parents caring/teaching
    children, revenge when family killed, prayer at church calming
    mood and reducing disease.
36. **Map size 4x** the current biggest, scaled per level; custom maps
    big because many people. **No population limit.**
37. **Answers 29 Dec 2026:** desktop version first; map 4x in both
    length and width (e.g. 96x96 -> 384x384); single player only, he
    plays alone; new sprites shown to him for approval each time;
    stage order approved (stage 1 original game with big map,
    playtest, then new systems).

## Progress — 2026-12-29 build started
- Stage 0 decode done (analysis/STAGE0.md local).
- Godot 4.8 desktop project in game/; first slice: 384x384 scrolling
  map, original terrain/villager sprites (local assets only), select +
  right-click move, resource HUD, fog, minimap. 1000-villager update
  tested headless. Windows .exe export needs 1.35 GB export templates
  (not downloaded yet).
38. **Rule (29 Dec 2026, after v2 playtest approved):** change nothing
    beyond what Zisan asked. Everything else stays exactly as the
    original game — including the floating task icon above a
    villager's head showing what they are doing, HUD icons, menus.
39. **Upload everything to the private repo** (29 Dec 2026): Zisan
    reversed the assets exclusion — private repo, no problem. Game
    code, assets, docs and builds all go to
    wkazisan/prehistoric-tribes-mod (still private, personal only).
40. **Idle villagers stand still** (29 Dec 2026): until assigned a
    task, everyone stays standing in one place — no idle wandering.
41. **Minimap click/drag** moves camera to that part (29 Dec 2026).
42. **Enemy attacks only after at least 40 years** (29 Dec 2026):
    no enemy attack waves before year 40 of a level.
