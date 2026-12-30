# Plan

The owner's order of work (28 December 2026). One version for each part: build, test, push, check the APK, then the next part. Tick a part when it is on `main` and the build is green.
Any new chat can go on from here: read this file, then `BUILD_STATUS.md`, `DECISIONS.md`, `FINALE.md` and `CHANGELOG.md`. The approved design kit is a ZIP that only the owner has: ask for it. The repo is public, so the kit is never uploaded.

- [x] **Part 1, fixes (0.14.0).** Wake at the last waystone touched. Auto graphics save power, "Cool phone". Very low for 3-4 GB, choice on first start, one land in memory, limits tested in every land, OpenGL fallback. Nothing lost for good. Bug check.
- [x] **Part 2, multiplayer like Minecraft (0.15.0), same Wi-Fi or hotspot.** The host opens his world, friends come and go at any time, explore, quest and fight together or apart. The world is saved with everybody's place; friends keep hero, level and items.
- [ ] **Part 2b, internet play.** The free choices were told to the owner on 28 December 2026: a Cloudflare relay (the builder's pick), Epic Online Services, or the Tailscale app. **Waiting for his choice.** It does not hold up the other parts.
- [x] **Part 3, Crystal Underworld and Nyx (0.16.0)** (kit: level 34, amethyst, the Hanging Labyrinth). To do before part 11: Moonpetal and Emberforge have about 32 people each; the rule says 50 or more.
- [x] **Part 4, Sunscorched Desert and the Forgotten King (0.17.0)** (sapphire, the Throne Without a Name). The kit says level 42 / 47; the story hero arrives at about 43, so the king's kit level is brought down to 43.
- [x] **Part 5, Blackwater Swamp and the Puppeteer (0.18.0)** (garnet, the Drowned Theatre). The kit says level 50 / 55; the story hero arrives at about 48, so the Puppeteer is level 50 in the story.
- [x] **Part 6, Frost Peaks and Abaddon (0.19.0)** (frost diamond, the Silent Maw). The kit says level 60 / 65; the story hero arrives at about 55, so Abaddon is level 57 in the story.
- [x] **Part 7, Cursed Wasteland and the Unborn God (0.20.0)** (void opal, the Gate of the Hollow Sky). The kit says level 70 / 75; the story hero arrives at about 62, so the Unborn God is level 64 in the story.
- [x] **Part 8, Sovereign's Exile, Aurevon (0.21.0)**, the last battle with all eight heroes, the endings (`FINALE.md`). The kit says level 85; the story hero arrives at about 66, so Aurevon is level 70 in the story.
- [x] **Part 9a, gear and skills (0.22.0)**: all 48 weapons, 240 armour pieces, inventory, skill trees. The kit's six tiers (the owner said "next" to that choice on 30 December 2026).
- [x] **Part 9b (0.23.0)**, the eight personal hero quests (kit: `08_Data/personal_quests.json`, level 10, 250 gold, 600 experience, one skill point each).
- [x] **Part 9c (0.24.0)**, the Luminous Mushroom Grove (kit: level 8, Glowfen, Myra, Pell, Neve, no guardian).
- [x] **Part 9d (0.25.0)**, the Emerald Jungle (kit: level 20, Canopy Crossing, Tala, Jori, Mina, the Sunken Sanctuary, no guardian).
- [ ] **Part 9e to 9h**, the regions still missing, one version each: Shattered Badlands, Azure Archipelago, Golden Savanna, Frozen Sea.
- [ ] **Part 10**, 300 challenge levels, each harder than the last and each proven possible by a test, and New Game+.
- [ ] **Part 11**, last polish: sound, speed, balance, bugs.

## Every new land (parts 3 to 7) needs
Its land, map, light and music; a village with 20 or more houses to enter, 50 or more people, an inn and night attacks; a chapter; three small villains with films, sad stories, voices and attacks that cannot be foreseen; the guardian with the kit's phases, clue and reward; 20 or more side quests that travel; a film of people bowing, then a cliffhanger.
Then: add it to `Lands`, `tools/budget.gd` and `tests.gd`, make its light copies with `tools/build_lite.gd`, and keep it inside `Power.LIMIT`.

How part 3 was made, in this order: `tools/make/underworld.py` and `spires.py` (land), `tools/build_valley.tscn -- under`, `tools/bake_trees.tscn -- under`, `umap.py` (map), `tools/people/ucast.py` and `spider.py`, `tools/build_people.gd`, `under_music.py`, then `game/deep.gd` (words and numbers), `underworld.gd` (land), `loom.gd` (films), `nyx.gd` and `spider.gd` (guardian), `tools/lines.gd` and `voices.py`. Everything that depends on a land goes through the lists in `game/lands.gd`.

How part 4 was made: `desert.py`, `palms.py`, `sand_tex.py`, `dmap.py`, `tools/people/dcast.py` and `dune.py`, `sand_music.py`, then `game/sand.gd` (words and numbers), `desert.gd` (the realm), `mirage.gd` (films), `king.gd`. New in the lists: search for `Desert`, `Sand` and `Mirage` to see every place that must know a land. Duels must run alone: two copies at once spoil the result.

How part 5 was made: `swamp.py`, `cypress.py`, `wmap.py`, `tools/people/bcast.py` and `marsh.py`, `marsh_music.py`, then `game/marsh.gd` (words and numbers), `swamp.gd` (the realm), `masque.gd` (films), `puppeteer.gd`. Search for `Swamp`, `Marsh` and `Masque`. In a wet land, let a script look for dry ground for chests, camps and candles.

## Rules that never change
- No approved design is replaced and no feature removed without the owner's yes.
- The hero starts with nothing. Loot drops from kills. No real-money purchases, no loot boxes.
- Weapon tiers: common, epic, legendary, mythic, prestige, God level, with better motions at each. **Check in part 9:** if the kit's names differ, ask the owner.
- Twice as hard with friends. Films can be skipped, and watched again.
- Jump and climb only with the jump button. Falling hurts. Travel only to touched waystones. Wake at the last one touched.
- Clean screen, buttons that can be moved, mild fading blood, green for zombies.
- Same package name and signing key, so the save stays. Pull before work and before a push. Never force-push.
- Never say that something works if it was not tested.

How part 6 was made: `peaks.py`, `snow_tex.py`, `pines.py`, `fmap.py`, `tools/people/fcast.py` and `frost.py`, `frost_music.py`, then `game/winter.gd` (words and numbers), `frost.gd` (the realm and the Silent Pass), `hush.gd` (films), `abaddon.gd`. Search for `Frost`, `Winter` and `Hush`. Before naming a new character file, check that `char/` has no such name. After `tools/build_lite.gd`, take back the light copies of the other lands with git. A new kind of story step also needs a mark in `story_goals()`; let `tools/bot.gd` walk it, it finds steps without one.

How part 7 was made: `waste.py`, `ash_tex.py`, `gnarl.py`, `amap.py`, `tools/people/acast.py` and `void.py`, `waste_music.py`, then `game/ash.gd` (words and numbers), `waste.gd` (the realm, the Street of Doors, the seals), `threshold.gd` (films), `unborn.gd`. Search for `Waste`, `Ash` and `Threshold`. Learned: the game draws the light copies, so run `tools/build_lite.gd` after every change of a land. Import the face pictures before `build_people.gd`, or the faces are white. The name of a new kind of step must not be used by another land. Every list in `game/lands.gd` needs an entry for the new land (now tested).

How part 8 was made: `exile.py`, `xmap.py`, `tools/people/sovereign.py`, `exile_music.py`, then `game/last.gd` (words and numbers), `exile.gd` (the realm, falls, the way over the bridges), `homeward.gd` (films), `aurevon.gd` (the fight). Search for `Exile`, `Last`, `Homeward` and `Aurevon`. `tools/xexile.gd` takes pictures (`places`, `boss`, `boss late`, `ways`, `films`). `tools/bot.gd ... duel=aurevon skill=.4` plays like somebody who is new. Learned: do not run the picture tools, the tests and the budget all at once, the machine runs out of memory. Test a rule for the companions with a player who does only his own share: the last platform stayed empty because the companions kept leaving it for him.

How part 9a was made: `game/gear.gd` (blades, armour, forge, how villains keep up), `game/tree.gd` (skill trees, class `Tree_`), `game/wardrobe.gd` (pages), `tools/people/gravebreaker.py` (three blades), a tier look in `char/character.gdshader`. `tools/t_gear.gd` tests every blade; run it alone with `tools/tests.gd -- gear`. `tools/gear_sheet.gd` and `tools/gear_shot.gd` take pictures. `Gear.expect()` gives a test player the gear of his level. If the strength of gear changes, measure the villains again with `tools/bot.gd ... duel=name` and change `Gear.edge`, `par_hit` or `Trials.HARD`.

How part 9b was made: `game/oaths.gd` has the eight quests and films; `game/quests.gd` got the steps `turn`, `sneak` and `film`. `tools/t_oaths.gd` plays all eight (`tools/tests.gd -- oaths`), `tools/duo_oaths.gd` plays one with a friend, `tools/oath_shots.gd` takes pictures.

How part 9d was made (the pattern to copy): `tools/make/lianas.py` (trees), `jungle.py` (land), `jmap.py`, `jungle_music.py`, `tools/people/jcast.py`, `game/canopy.gd` (the book), `game/monsoon.gd` (films). Special things of a land live in `game/wildland.gd` and start with a word in the book's CFG: `spores` (grove), `rain` (jungle: rain, sounds, the pull of the river, the leopard, `calm()` when it is over). Heights in films are metres above the ground of that spot. Letters used for townspeople and maps: v e u s b w x z f g j. Quest letters used: b v e u d a f r w g h m n. The hook for 9e: the river goes down a crack in the east of the jungle, warm red dust comes up, and somebody far below knocks three slow, three quick, three slow (Shattered Badlands, level 28, Copperledge, Garrick, Vela, Daven, the Broken Quarry). `tools/wild_shots.gd`, `tools/duo_wild.gd` and `tools/t_wild.gd` work for every land beside the story.

How part 9c was made: `shrooms.py`, `grove.py`, `gmap.py`, `grove_music.py`, `tools/people/gcast.py`, then `game/glow.gd` (the book: words, numbers, places, and CFG with everything that is special) and `game/glade.gd` (films). **From now on a land beside the story needs no script of its own:** `game/wildland.gd` runs them all. For the next one: make the land, the people, the book and the films; add the book to `Lands.EXTRA`, one entry to every list in `game/lands.gd`, the films to `Lands.reel()`, two entries to `LOOKS` and one to each index list in `main.gd` (`look`, `music`), a name to `Doors.INNS`, a letter in `Pages.sheet`, the trees, water and far pictures in `game/land.gd`, the land in `tools/build_valley.gd`, `bake_trees.gd`, `build_lite.gd` and `budget.gd`. New quest steps: `duel`, `film` with a name, `find` with `good` and `looks`. Then `tools/tests.gd -- wild` tests every book by itself, `tools/qtest.gd` plays the quests through the buttons, `tools/wild_shots.gd` takes pictures, `tools/duo_wild.gd` plays with a friend. The waystones, chests and candles of these lands stand after all the others, so that old saves keep their numbers.
