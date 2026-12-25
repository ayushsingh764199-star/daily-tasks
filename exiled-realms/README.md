# The Exiled Realms

A dark fantasy action RPG for Android phones. This is the **first playable part**: the village of Hearthcross, the Haunted Forest and the boss Morthael, the Grave God. You play as Kael.

**Download for Android:** [ExiledRealms.apk](https://github.com/ayushsingh764199-star/daily-tasks/releases/download/exiled-realms/ExiledRealms.apk)

## What works
- One connected 3D world with day in the meadow and night in the forest
- Touch controls, lock-on, third and first person camera
- Light and heavy attacks, dodge, four skills, potions, levels and skill points
- The prologue and chapter 1, two side quests, shop, forge, rest and automatic saving
- Morthael in three phases, with his own music

See [BUILD_STATUS.md](BUILD_STATUS.md) for what is missing and what has not been tested.

## Folders
- `game/` the game (three.js, no build step). Serve the folder and open `index.html`.
- `android/` the Android app around it
- `tools/` Python scripts that sculpt the characters (`realms.py`), and a script that plays the game (`bot.js`)

three.js is under the MIT licence (`game/vendor/THREE-LICENSE.txt`). Cinzel and Alegreya Sans are under the SIL Open Font License.
