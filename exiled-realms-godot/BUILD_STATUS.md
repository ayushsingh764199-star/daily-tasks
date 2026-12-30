# Build status

Version 0.25.0, 31 December 2026. The order of work is in `PLAN.md`. Follows `07_Technical/04_Implementation_Roadmap.md` in the development kit.

| Phase | What it needs | State |
|---|---|---|
| 0 | Project, Android build, checked data | Done. The kit's own validator passes: 8 heroes, 9 bosses, 16 regions, 46 NPCs, 48 weapons, 240 armour pieces |
| 1 | Hearthcross, Haunted Forest, Kael, Morthael, quests, save and retry, plus the owner's requests: town, night raids, inns, horse, three villains, films, open world, 40 side quests, bounties and the Veil | Built. **Gate still open:** needs a 15-minute play test on a real phone |
| 2 | Local Wi-Fi rooms: 2, then 4, then 8 players, AI fills empty places | One open world for up to 8 (0.15.0), with companions in the empty places. Tested with four copies on one computer. **Gate still open:** needs real phones |
| 3 | All eight heroes with their own models, moves and weapons | Playable (0.11.0): seven new models, seven weapon families in six forms, 28 special attacks, voices. Personal quests: 0.23.0. Armour looks since 0.22.0. Old note: armour looks for the seven, skill trees |
| 4 | Regions and guardians 1 to 5 | Guardians 1 to 8 are built, and Aurevon (phase 6). Cherry Blossom Valley with Vespera (0.12.0) and the Lava Caldera with the Bellkeeper (0.13.0) are built. The Crystal Underworld with Nyx came in 0.16.0, the Sunscorched Desert with the Forgotten King in 0.17.0, Blackwater Swamp with the Puppeteer in 0.18.0, Frost Peaks with Abaddon in 0.19.0, the Cursed Wasteland with the Unborn God in 0.20.0. Not built: the valley and caldera weapons and armour from the kit |
| 5 | Other regions, all 46 NPCs, 48 weapons, 240 armour pieces, guardians 5 to 8 | 48 weapons and 240 pieces are in (0.22.0). Luminous Mushroom Grove (0.24.0) and Emerald Jungle (0.25.0); four regions are missing |
| 6 | Sovereign's Exile, Aurevon, endings (plan for the last battle: `FINALE.md`), New Game+ | The Exile, Aurevon, the last battle and the end are built (0.21.0). New Game+ is only the simple "Walk the exile again"; more in part 10 |
| 7 | Final art, sound, speed, store checks | Not started |

## Tested

- 0.25.0: `tools/t_wild.gd` now checks every land beside the story. For the Emerald Jungle: the houses, people, inn, a night attack, all 16 quests from the first step to the last by jumping from place to place, Teague lost once and won once, the rain, the pull of the river, the leopard (whoever stays must fight, whoever leaves is let go), that the rain stops and the river is lower afterwards, and old saves. `tools/qtest.gd` played the same 16 through the buttons. `tools/duo_wild.gd -- --test host 10`: a friend picks the herbs, meets Teague, sees the film and is paid, 22 checks.
- 0.25.0: Teague at level 20 with the gear he asks for (temper 8): the test script won 9 of 10 at strength 0.80, with 13 to 26% health left at the worst moment; with temper 6, 5 of 6. `tools/budget.gd`: 5 places on all four settings, all inside the limits.
- 0.25.0 not tested: walking through a quest in real time, a real phone, how the voices, the music and the rain sound.
- 0.24.0: `tools/t_wild.gd` checks the Mushroom Grove and plays all 16 quests from the first step to the last by jumping from place to place, with the villain lost once and won once, the film, the children who come home, the inn, a night attack, the clouds, and that old saves keep their waystones. `tools/qtest.gd` played the same 16 through the buttons. `tools/duo_wild.gd`: a friend picks the mushrooms, meets Osmund, sees the film and is paid, 22 checks. Osmund at level 10 with the gear he asks for: the test script won 10 of 10 at strength 1.45, with 11 to 52% health left at the worst moment (1 of 10 at 1.65). `tools/budget.gd`: 5 places on four levels, all inside the limits. Pictures of the places, the people, all films and the map.
- 0.24.0 not tested: walking through a quest in real time, a real phone, how the new voices and the music sound. A small script slept once in all ten inns.
- 0.23.0: `tools/t_oaths.gd` plays all eight personal quests from the first step to the last, by jumping from place to place; both answers of the puzzles, being seen and not being seen, and that only the right hero can go on. Nobody has walked through one in real time. A small calculation shows that the guards can be passed without being seen (43 seconds crouching, 22 upright). `tools/duo_oaths.gd`: a friend turns the stones, sees the guards and the film, and is paid, 18 checks. Pictures of all eight films and most quest places.
- 0.22.0: `tools/t_gear.gd`, part of the tests: every new power of all 48 blades that can be seen in a fight, all eight armour sets, the forge, the bag, old saves, the skill trees and two of the big skills. The other skills are only numbers in the same sum.
- 0.22.0: all villains from Vespera on were measured again with the gear and skills of their level (`Gear.expect`), 5 or 6 fights each. After the last changes: the Bellkeeper 2 of 5, Nyx 2 of 5, the King 3 of 5, the Puppeteer 2 of 5, Abaddon 4 of 5, the Unborn God 4 of 5, Aurevon 2 of 2 in ten minutes with 0% and 13% health left at the worst moment. The small villains lie between 3 and 6 of 6. Few fights, so the numbers are rough. Only Kael was measured with the new gear.
- 0.22.0: `tools/duo_exile.gd`: friends see each other's armour and blade, 29 checks. Pictures of the bag, forge, hero and skill pages, and of the best armour on all heroes.
- 0.22.0 not measured: how fast gear, marks and ore come in a real game, and whether the forge prices feel right.
- 0.21.0: `tools/bot.gd` walked Chapter 9 from Elara to the way home at level 66 with a good blade (temper 29), in one piece, without script errors. It fell once, in Aurevon's last part, came back from the first waystone and went on at the safe point.
- 0.21.0 duels at level 66 with temper 29: Aurevon 4 of 4, about eight minutes each: twice with a script that answers three of four warnings, twice with one that answers two of five and was down to 15% health. Only a few fights at this strength were measured. The companions do about 60% of the damage.
- 0.21.0: `tools/duo_exile.gd`: two copies fight through all four parts with six companions, and end it together, 27 checks. `tools/budget.gd`: 4 places on Very low and Low, 1 on Medium, all inside the limits. The arena with all eight heroes in it was not measured.
- 0.21.0 pictures: the places, all parts of the fight, the end, all five films. `tools/xexile.gd` takes them.

- 0.20.0: `tools/bot.gd` walked Chapter 8 from Eirik to the way back after the Unborn God, in pieces, with a good blade. It lost 13 times to Ser Caldor, who was made weaker after that and then fell at once.
- 0.20.0 duels at the level and gear asked for: Corvin 2 of 2; Isaura 5 of 5 (2 of 6 before she was made weaker); Ser Caldor 3 of 3 (made weaker after that); the Unborn God 4 of 8 at strength .5 (he was too strong before: about 8 of 23). After that he got a tenth less health, not measured again. His fight is long: four to six minutes for the script.
- 0.20.0: `tools/qtest.gd` played all 20 new side quests from start to reward. `tools/duo_waste.gd`: two copies fight the villains and the Unborn God together, 28 checks. `tools/budget.gd`: 5 places on Very low, Low and Medium, all inside the limits, but the village on Very low only just (329 of 330 draws). `tools/awaste.gd` takes pictures of the fight, the places and the films.

- 0.19.0: `tools/bot.gd` walked Chapter 7 from Mirela to the way back after Abaddon in pieces, without script errors, with a good blade (temper 24 to 27). It creeps in the Silent Pass and got through without falling; when it ran, it fell again and again, as it should. It found that the pass had no mark on the map; fixed.
- 0.19.0 duels at the level and gear asked for: Torvald 3 of 5; Halvard 3 of 4; Sunniva 4 of 4 (made a little harder after that, not measured again); Abaddon 3 of 5, 6 of 6 when a little weaker and 0 of 3 when a little stronger. One fight stalled because the hero was behind the ice at the rim; fixed.
- 0.19.0: `tools/qtest.gd` played all 20 new side quests from start to reward. `tools/duo_frost.gd`: two copies fight Torvald, Halvard and Abaddon together, 28 checks. `tools/budget.gd`: 5 places on Very low, Low and Medium, all inside the limits. `tools/afrost.gd` takes pictures of the fight, the places and the films.
- 0.19.0 pictures: the places, all films, and the first two parts of the fight with Abaddon. The third part was only checked by script.
- 0.18.0: `tools/bot.gd` walked Chapter 6 from Nadira to the way back after the Puppeteer, in three pieces, without script errors. At level 45 it fell again and again against Pike, who was made weaker after that. For the later pieces it had a better blade (temper 24) and did not fall.
- 0.18.0 duels at the level and gear asked for: Pike 5 of 6, Delphine 3 of 5, Hobb 5 of 5 (made a little harder after that), the Puppeteer 4 of 4 at strength 1.0 and 2 of 6 at 1.17; he is set between them at 1.12, which was not measured again.
- 0.18.0: `tools/qtest.gd` played all 20 new side quests from start to reward. `tools/duo_swamp.gd`: two copies fight Pike, Hobb and the Puppeteer together, 28 checks. `tools/budget.gd`: 4 places on Very low, Low and Medium, all inside the limits. `tools/pboss.gd` takes pictures of the fight, the places and the films.
- 0.17.0: `tools/bot.gd` walked Chapter 5 in three pieces, from Orin to the end, without script errors. It cannot walk round a cliff by itself, so on the way from Orhan to the oasis it was put back in the village. It died four or five times against Kasim and Samira at levels 43 to 46; both were made a little weaker after that.
- 0.17.0 duels at the level and gear asked for: Kasim 7 of 8, Orhan 2 of 4, Samira 9 of 16. The Forgotten King 6 of 8 (the script knows the blue road and the crown signs).
- 0.17.0: `tools/qtest.gd` played all 20 new side quests from start to reward. `tools/duo_desert.gd`: two copies fight Kasim, Samira and the king together, 28 checks. `tools/budget.gd`: 4 places at 5 graphics levels, all inside the limits. `tools/kboss.gd` takes pictures of the fight, the places and the films.
- 0.16.0: `tools/bot.gd` walked Chapter 4 from Quill to Nyx's defeat and the way back, without falling and without script errors (it gained levels on the way, from 33 to 43). It skips reading and films.
- 0.16.0 duels at the level and gear asked for: Quill 4 of 8, Radek 6 of 8, Isolde 4 of 8. Nyx 7 of 12. The script does not think, so a careful player should do better.
- 0.16.0: `tools/qtest.gd` played all 20 new side quests from start to reward. `tools/duo_under.gd`: two copies fight Quill, Isolde and Nyx together, 28 checks.
- 0.16.0: `tools/budget.gd` in the new land, 4 places at 5 graphics levels: all inside the limits. `tools/uboss.gd` takes pictures of the fight and the films.

- `tools/tests.gd`: 3348 checks: waking at the last waystone (also from another land, after a guardian, and from old saves), one land in memory at a time, the choice of graphics, saving when warm, chests that fill again, bounties in every land, every film again, all three lands and their villages, Chapters 2 and 3, lava, the three bells, the Bellkeeper's pillars and burning floor, the mirrors, Vespera's bells and doubles, horse armour, all eight heroes, real falls off a roof, all 58 chimneys, scrolling, jump and climb limits, falling, waystones, blood, every door, the end films, companions, losing and getting stronger, horde hunts, rematches, the strength maths, objectives, houses, voices, conversations, item drops, hides, leather work, legendary animals, zombies, map marks, guide pages, special attack levels, numbers, story order, rewards, saves, real finger touches on every button, the town, night raids, gear, the horse, films, the edges of the land, waystones, chests, charms, deeds, all 100 floors of the Veil and the second exile.
- `tools/qtest.gd`: a script checks every quest place and plays all 80 side quests and 120 bounties from start to reward. It skips the walking and the fights.
- `tools/bot.gd`: a script plays the whole story from the first talk to Morthael's defeat, and Chapter 2 from the end of Chapter 1 to Vespera's defeat (as Kael and as Seraphina), and Chapter 3 to the Bellkeeper's defeat (16 minutes, one death, without reading or exploring). It is not a person, so it says nothing about fun or difficulty.
- `tools/duo_world.gd` (0.15.0): two copies in one world that go their own ways: a camp far from the host, a quest while the host is indoors, two lands at once, falling alone, a broken line and coming back, villains and a rematch, saving. `tools/duo_quests.gd`: a visitor plays 75 of the 80 side quests, with steps of every kind, in the host's world (quest enemies fall by themselves). `tools/duo_story.gd`: a visitor does all 23 quiet steps of the main story. `tools/crowd.gd`: a host, three friends and two companions, one of whom comes in during a guardian's fight. All of it on one computer. Give each copy its own `XDG_DATA_HOME`, or they share one save.
- `tools/duo.gd`: two copies of the game play the story together over the network: joining, shared enemies, falling and helping up, Aldric, Morthael, and companions beside a friend. 58 checks. `tools/duo_valley.gd` does the same in the valley with Tobin, Lucan and Vespera, and `tools/duo_caldera.gd` in the caldera with Hask, Dorn and the Bellkeeper: 28 checks each.
- `tools/bot.gd ... duel=<villain>`: repeated fights at the level and gear the game asks for. The script won 18 of 20 against Garrick, 16 of 20 against Orsa, 11 of 20 against Aldric and 7 of 16 against Morthael. In the valley, at the gear asked for: 6 of 8 against Tobin, 6 of 8 against Odile, 3 of 8 against Vespera. Lucan is close to these but moves a lot with small changes (1 to 8 of 8). In the caldera: 4 of 8 against Wenna and 4 of 8 against the Bellkeeper; Hask and Dorn were made a little harder after 7 and 8 of 8, and not measured again. Unprepared (level 4, no armour) it won 8 of 20 against Garrick. With one companion it won 20 of 20 against Garrick. The other companion numbers were measured in 0.9.0, before Aldric and Morthael got stronger.
- `tools/ram.gd` pushes the hero at every house: he got into 0 of 67. `tools/agile.gd` checks climbing, swimming, diving and doors.
- A speech recogniser understood about nine of ten words of the villains' lines.
- On the simulated Android 13 phone in OpenGL (0.14.0): all three lands and Morthael are drawn, with ground, and the game hears it when the phone reports that it is warm. It used 434 MB.
- Pictures drawn with the same renderer the phone uses, on a computer.
- Android 13 test phone on GitHub (a simulated phone, Intel build, OpenGL mode): see the last workflow run. It has no graphics chip, so its speed means nothing.

- `tools/budget.gd` (0.14.0): every land, looking all the way round from 13 places, at every graphics level, against the limits in `game/power.gd`. All 65 pictures are inside the limits, measured with a computer driver at phone detail.
- Pictures of all three lands on Very low, in Vulkan and in OpenGL, on a computer. Travelling to another land takes about a quarter of a second there; a phone needs longer.
- 0.14.0 against 0.13.0, 16 fights each: Tobin 13 and 11 won, Hask 8 and 13. No number was changed; the difference is chance.

## Not tested

- **Heat (0.14.0).** The numbers that make heat are lower, and the saving steps are tested by script. How warm a real phone gets is not measured.
- **Phones with 3 or 4 GB, and the 32-bit version (0.14.0).** Nobody has run the game on one. The steady 30 is a limit that is set, not a speed that was measured.

- **Vulkan pictures on Android.** This is the normal mode on real phones. The game starts in it, but the test phone cannot show Vulkan pictures from any Godot app, not even a plain test screen.
- Playing together on two real phones, or with more than two real players.
- How many companions a real phone can draw smoothly. In one village picture three add 11% triangles and seven add 38%.
- A real phone: speed, heat, battery and how the touch buttons feel.
- Android versions other than the one in the workflow.

## Known limits

- 0.24.0, 0.23.0, 0.22.0, 0.21.0, 0.20.0, 0.19.0, 0.18.0, 0.17.0, 0.16.1, 0.16.0, 0.15.0, 0.14.2, 0.14.1, 0.14.0, 0.13.0, 0.12.0, 0.11.0, 0.10.1, 0.10.0, 0.9.0, 0.8.0, 0.7.1, 0.7.0 and 0.6.0 use the same signing key as 0.5.0 and should install over it.
- 0.5.0 has a new signing key, so 0.4 must be uninstalled first, which deletes its save. The key is now kept in the build cache. If GitHub clears that cache, this happens again.
- **Length.** The goal for the finished game is 100 hours. This version has three guardians of nine and is much shorter. No real player has timed it.
- The kit aims for 200 to 350 draw calls and 200,000 to 500,000 triangles. Very low and Low keep to that, but for some Low views with up to 450 draw calls. Auto may draw up to 600,000 triangles and 640 calls.
- Music has one piece per situation. The kit's 19 themes are briefs, and Morthael, Vespera and the Bellkeeper are the only guardians with their own so far.
- What villagers say about the villains, and small greetings, are text with moving lips, without a recorded voice.
- The chapter films tell the story as Kael, also when another hero is played.
- The kit's 240 armour pieces and inventory screen are not in yet. Kael has three sets.
