# The Exiled Realms (Godot version)

A 3D action game for Android phones. Made with Godot 4.6.3.

**What you can play now (0.4.1):** an opening film, Hearthcross with 24 buildings and more than 50 people, day and night with raids on the village, two inns with work to take, a horse, 15 story quests, the villains Garrick Vane, Orsa and Ser Aldric, and the fight with Morthael, the Grave God. You play as Kael, who starts with nothing and earns his blade and armour.

## Built with

| Project | Used for | Licence |
|---|---|---|
| [Cat's Godot 4 Souls-Like Template](https://github.com/catprisbrey/Cats-Godot4-Modular-Souls-like-Template) | Fighting and movement motions, sword trail, sounds | Public domain |
| [KayKit Adventurers](https://github.com/KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0) | Spell and everyday motions | CC0 |
| [Phantom Camera](https://github.com/ramokz/phantom-camera) | Camera | MIT |
| [LimboAI](https://github.com/limbonaut/limboai) | Enemy behaviour | MIT |
| [Terrain3D](https://github.com/TokisanGames/Terrain3D) | Building the land and grass (not in the app) | MIT |
| [ambientCG](https://ambientcg.com) | Ground and rock textures | CC0 |

Full licence texts are in `licences/`. The story, heroes and villains belong to The Exiled Realms.

## Open it

1. Install Godot 4.6.3 and open `project.godot`.
2. Press F5 to play. W A S D moves, the mouse clicks the buttons.

GitHub builds the phone app by itself on every change to this folder.

## Folders

- `game/` the code: `main.gd` world and quests, `player.gd`, `foe.gd`, `boss.gd`, `folk.gd` villagers, `ui.gd` screens and buttons
- `char/` people and animals, `anim/` motions, `world/` the land and buildings, `tex/` and `mat/` surfaces
- `tools/` scripts used to make and test the game. They are not in the phone app
