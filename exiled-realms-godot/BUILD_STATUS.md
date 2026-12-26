# Build status

Version 0.3.1, 26 December 2026. Follows `07_Technical/04_Implementation_Roadmap.md` in the development kit.

| Phase | What it needs | State |
|---|---|---|
| 0 | Project, Android build, checked data | Done. The kit's own validator passes: 8 heroes, 9 bosses, 16 regions, 46 NPCs, 48 weapons, 240 armour pieces |
| 1 | Hearthcross, Haunted Forest, Kael, Morthael, quests, save and retry | Built. **Gate still open:** needs a 15-minute play test on a real phone |
| 2 | Local Wi-Fi rooms: 2, then 4, then 8 players, AI fills empty places | Not started. Next |
| 3 | All eight heroes with their own models, moves and weapons | Not started. Kael is a stand-in sculpt in the approved shape and colours |
| 4 | Regions and guardians 1 to 4 | Guardian 1 of 4 |
| 5 | Other regions, all 46 NPCs, 48 weapons, 240 armour pieces, guardians 5 to 8 | Not started. Kael's 6 blades are in |
| 6 | Sovereign's Exile, Aurevon, endings, New Game+ | Not started |
| 7 | Final art, sound, speed, store checks | Not started |

## Tested

- `tools/tests.gd`: 120 checks of numbers, story order, rewards and saves.
- `tools/bot.gd`: a script plays the whole story from the first talk to Morthael's defeat. It is not a person, so it says nothing about fun or difficulty.
- Pictures drawn with the same renderer the phone uses, on a computer.
- Android 13 test phone on GitHub (a simulated phone, Intel build, OpenGL mode): installs, opens, and draws the title, village, forest and Morthael scenes with no crash. It has no graphics chip, so its speed means nothing.

## Not tested

- **Vulkan pictures on Android.** This is the normal mode on real phones. The game starts in it, but the test phone cannot show Vulkan pictures from any Godot app, not even a plain test screen.
- A real phone: speed, heat, battery and how the touch buttons feel.
- Android versions other than the one in the workflow.

## Known limits

- Safe graphics (OpenGL) looks darker than normal graphics, most of all on characters.
- Every new build is signed with a fresh key. To update, uninstall the old app first, which deletes its save.
- About 540,000 to 970,000 triangles are drawn per picture on Auto graphics. The kit aims for 200,000 to 500,000. Low graphics draws less.
- Music has one piece per situation. The kit's 19 themes are briefs, and Morthael's is the only guardian theme made so far.
- The kit's shops, armour, inventory screen, horses and day and night cycle are not in yet.
