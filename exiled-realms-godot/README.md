# The Exiled Realms (Godot version)

A 3D action game for Android phones. Made with Godot 4.6.3.

**What you can play now (0.30.0):** nine open lands of the story and six beside it, the Luminous Mushroom Grove, the Emerald Jungle, the Shattered Badlands, the Azure Archipelago, the Golden Savanna and the Frozen Sea, with 233 places to find. Hearthcross with more than 50 people to talk to, day and night, raids, inns, zombies at night and seven legendary animals. The main story through Cherry Blossom Valley, the Lava Caldera, the Crystal Underworld, the Sunscorched Desert, Blackwater Swamp, Frost Peaks, the Cursed Wasteland and Sovereign's Exile, up to Aurevon, the last battle with all eight heroes and the way home, 244 side quests, 300 challenge levels on the Stair, New Game+, endless bounties, and the Veil, a challenge of 100 floors. Houses can be entered, villains speak, and up to 8 friends on the same Wi-Fi can play the story together, with companions played by the phone in the empty places. You start as Kael, with nothing, and earn 48 blades, 240 pieces of armour and a skill tree for each hero. After the prologue you can play any of the eight heroes.

## Built with

| Project | Used for | Licence |
|---|---|---|
| [Cat's Godot 4 Souls-Like Template](https://github.com/catprisbrey/Cats-Godot4-Modular-Souls-like-Template) | Fighting and movement motions, sword trail, sounds | Public domain |
| [KayKit Adventurers](https://github.com/KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0) | Spell and everyday motions | CC0 |
| [CMU Motion Capture Database](http://mocap.cs.cmu.edu) | Walking, running, punching and resting motions | Free to use, see credits |
| [Kokoro](https://github.com/thewh1teagle/kokoro-onnx) | The spoken voices, made by a computer | Apache 2.0 |
| [Phantom Camera](https://github.com/ramokz/phantom-camera) | Camera | MIT |
| [Terrain3D](https://github.com/TokisanGames/Terrain3D) | Building the land and grass (not in the app) | MIT |
| [ambientCG](https://ambientcg.com) and [cgbookcase](https://www.cgbookcase.com) | Ground, plant, wall and rock textures | CC0 |

The motion data used in this project was obtained from mocap.cs.cmu.edu. The database was created with funding from NSF EIA-0196217.

Full licence texts are in `licences/`. The story, heroes and villains belong to The Exiled Realms.

## Open it

1. Install Godot 4.6.3 and open `project.godot`.
2. Press F5 to play. W A S D moves, the mouse clicks the buttons.

GitHub builds the phone app by itself on every change to this folder.

## Folders

- `game/` the code: `main.gd` world and quests, `player.gd`, `foe.gd`, `boss.gd`, `folk.gd` villagers, `land.gd` the open land, `side.gd` and `quests.gd` side quests, `wilds.gd` places and camps, `veil.gd`, `ui.gd` screens and buttons
- `char/` people and animals, `anim/` motions, `world/` the land and buildings, `tex/` and `mat/` surfaces
- `tools/` scripts used to make and test the game. They are not in the phone app
