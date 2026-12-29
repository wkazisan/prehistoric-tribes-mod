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
