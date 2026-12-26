# Build status

Version 0.4.0, 26 December 2026. Follows `07_Technical/04_Implementation_Roadmap.md` in the development kit.

| Phase | What it needs | State |
|---|---|---|
| 0 | Project, Android build, checked data | Done. The kit's own validator passes: 8 heroes, 9 bosses, 16 regions, 46 NPCs, 48 weapons, 240 armour pieces |
| 1 | Hearthcross, Haunted Forest, Kael, Morthael, quests, save and retry, plus the owner's requests: town, night raids, inns, horse, three villains, films | Built. **Gate still open:** needs a 15-minute play test on a real phone |
| 2 | Local Wi-Fi rooms: 2, then 4, then 8 players, AI fills empty places | Not started. Next |
| 3 | All eight heroes with their own models, moves and weapons | Not started. Kael has three stages of dress |
| 4 | Regions and guardians 1 to 4 | Guardian 1 of 4 |
| 5 | Other regions, all 46 NPCs, 48 weapons, 240 armour pieces, guardians 5 to 8 | Not started. Kael's 6 blades are in |
| 6 | Sovereign's Exile, Aurevon, endings, New Game+ | Not started |
| 7 | Final art, sound, speed, store checks | Not started |

## Tested

- `tools/tests.gd`: 228 checks: numbers, story order, rewards, saves, real finger touches on every button, 50 people and 20 buildings, night raids, earned gear, the horse, and films that play and skip.
- `tools/bot.gd`: a script plays the whole story from the first talk to Morthael's defeat. It is not a person, so it says nothing about fun or difficulty.
- Pictures drawn with the same renderer the phone uses, on a computer.
- Android 13 test phone on GitHub (a simulated phone, Intel build, OpenGL mode): see the last workflow run. It has no graphics chip, so its speed means nothing.

## Not tested

- **Vulkan pictures on Android.** This is the normal mode on real phones. The game starts in it, but the test phone cannot show Vulkan pictures from any Godot app, not even a plain test screen.
- A real phone: speed, heat, battery and how the touch buttons feel.
- Android versions other than the one in the workflow.

## Known limits

- Safe graphics (OpenGL) looks darker than normal graphics, most of all on characters.
- Every new build is signed with a fresh key. To update, uninstall the old app first, which deletes its save.
- About 600,000 to 1,000,000 triangles are drawn per picture on Auto graphics, shadows included. The kit aims for 200,000 to 500,000. Low graphics draws less.
- Music has one piece per situation. The kit's 19 themes are briefs, and Morthael's is the only guardian theme made so far.
- The inn is a menu, not a room you can walk around in.
- The kit's 240 armour pieces and inventory screen are not in yet. Kael has three sets.
