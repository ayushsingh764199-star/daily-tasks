# The last battle (roadmap phase 6)

Asked for by the owner on 27 December 2026. **Built in 0.21.0** (30 December 2026). The eight realms come back two at a time, so the fight has four parts, as in the kit.

## What the player gets
1. **The gathering.** A film: the eight heroes meet at the Sovereign's Exile, each through the ring of the realm they saved. The people of every realm stand behind them.
2. **Choose one.** The hero page opens. The player picks one of the eight and plays that hero for the whole fight. The choice is locked until the fight ends, also after a defeat unless they choose again on the defeat page.
3. **The other seven are played by the phone.** With friends, each friend picks a hero and the phone plays the rest. Two people cannot pick the same one.
4. **The fight.** Aurevon has one phase for each realm he stole, short and different, and one last phase:
   - every phase brings back one move of that realm's guardian, and the hero who knows that realm best gets a big moment in it
   - each hero does what they are for: Kael and Ragnar draw the blows, Celestia and Ravenna heal and raise the fallen, Seraphina slows, Azrael and Lyra hit from far away, Draven strikes from behind
   - in the last phase he sends the seven away one by one. The player stands alone for a short while. Then the people of the realms call their names, and all of them come back
   - the last blow needs all eight at once
5. **Goodbye.** A film: nobody cheers at first. Then they hug, two by two and then all together. One after another each walks home through the ring of their own realm, with one last line each. The player's hero goes last and looks back.

## Rules
- Computer heroes do real damage, about 60% of the fight together. The player must matter most: the player's hits count double while Aurevon is open.
- Computer heroes never win it alone and never land the last blow.
- A fallen hero can be helped up. The fight is lost only when all eight are down.
- 8 to 12 minutes, with a safe point after every second phase.

## What exists already
- `game/mate.gd`: heroes played by the phone. They follow, fight, dodge, drink and help up (0.9.0). It needs a role and own skills for each hero.
- `game/party.gd`: up to eight heroes, friends and computer mixed.
- `game/film.gd` and `game/epilogue.gd`: films with many people, crowds, ghosts and timed moves.

## Still to make
- Seven hero models, weapons, moves and skills. Aurevon and his arena. A hug for two and for a group.
- Eight full heroes and a boss at once is a lot for a phone. Measure it early, with a simple stand-in, before the art is made.
- Voices for the seven goodbyes.
