# Audit for 1.0.0 (1 January 2027)

The whole game was compared with the design kit, `PLAN.md` and the owner's rules. This page says what is there, what was missing and is now built, what is simpler than the kit, and what nobody has tested.

## There, as the kit asks
- 16 regions, 9 bosses with the kit's names, words, arenas, phases and rewards, 8 heroes with their own model, moves, 4 special attacks, skill tree and personal quest.
- 48 weapons in 6 tiers, 240 armour pieces in 8 sets, forge, skill points, 22 diamonds on the first way through, story stones apart from diamonds, no real money anywhere.
- All 46 people of the kit. (Garrick of Copperledge is called Old Garrick, because the owner's first villain is a Garrick too.)
- 15 villages with 22 to 26 houses to enter, 51 or more people with their named ones, an inn and night attacks.
- Three difficulty levels, third and first person, left-handed buttons, buttons that can be moved and resized, bigger text, calm effects, sound levels, 60 or 120 pictures a second, five picture levels.
- Saves are written to a second file first, checked, and have a backup.

## Was missing, built in 1.0.0
- Nine of the kit's 45 side quests: Lost Stable Bell, The Mill's Last Turn, Watchman's Rounds, Wraith Stag's Trail, Bridge of Petals, The Herbal Basket, Stolen Wind Chime, The Old Pass, Avalanche Watch. (Cold Supply was there under another name.)
- Tomas, the lantern maker of Lantern Hollow.
- Five goods in the shop: greater health potion, marsh antidote, ward tonic, revive salve, armour dye.
- The eight hero themes and "Eight Lights Home".
- Animals of the story lands: cranes, herons, koi, hares, foxes, frogs, ember salamanders, ravens, ibex, snow leopards, the Wraith-Stag, the Reedback.
- Weather in the green lands: clouds, rain and fog.
- Game controllers.

## Was broken, mended in 1.0.0
- **Enemies could stop attacking.** They take turns. A turn could get lost, and after enough of them nobody attacked any more.
- **New Game+ could not be played.** The first villain killed a hero of level 82 in 45 seconds. The villains of the first lands are now as strong as others at that level, and the second exile asks for a little less.
- **In New Game+ a fallen hero woke up in the wrong land**: first in the last one, and later in Hearthcross when he fell far away.
- **Guardians did not grow with the hero.** Now they start at the level of the story and rise with him, up to the kit's level.
- **An enemy behind a wall** could make a fight endless. He now walks round it, or is set free.

## Simpler than the kit, on purpose
- **Engine:** Godot, not Unreal (owner's wish for free tools and GitHub builds).
- **Story levels:** the kit has the last guardians at level 47 to 85. Here they start lower, because the story hero arrives earlier, and rise with him up to the kit's level.
- **Levels and gear are shared by all eight heroes**, so that changing hero never costs progress.
- **Fallen friends** are helped up for as long as the fight lasts. The kit has 20 seconds and two shared second chances.
- **Potions:** no wheel for other potions; greater potions, antidotes and salves are used by themselves, the tonic is on the hero page.
- **Friends see each other's armour, but not its dye.**
- **Captions:** every spoken line has text. Sounds such as a growl behind you have no caption.
- **Some of the kit's animals are only scenery or missing:** dolphins, songbirds, cave moths and fish outside the blossom valley.
- **The two optional bosses** outside the story (Skin Collector, Siren of Ashes) are not built. The kit calls them optional.
- **Bluetooth rooms** are not built. The kit calls them experimental; Wi-Fi and hotspot work.
- **One ending, eight ways home.** The kit and `FINALE.md` have one ending. The hero you play goes home last, with their own music, and each of the eight has their own last scene.

## Not built: waiting for the owner
- **Play over the internet.** He has to choose a free service (see part 2b in `PLAN.md`).

## Nobody has tested
- A real phone: speed, heat, battery, touch, memory on 3 and 4 GB phones.
- Real friends on real Wi-Fi, bad connections, phones that fall asleep.
- The whole story in one go as Draven, Ravenna, Lyra, Ragnar, Azrael or Seraphina. Their fights, quests and endings were tested one by one.
- A real controller. The buttons were pressed by a script.
- How music, voices and sounds feel to an ear. Only their loudness was measured.
- Whether it is fun, and whether the jokes and the sad parts work. Only a person can say that.
- The checks of an app store.
