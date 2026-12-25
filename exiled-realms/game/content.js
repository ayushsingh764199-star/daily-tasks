// Taken from the development kit's data (heroes, bosses, story_chapters, weapons, shop_items, boss_rewards). IDs are the kit's IDs.
export const KAEL = { hp: 135, attack: 90, defense: 115, agility: 95, mana: 80, line: 'Not one more. Behind me.' };
export const HEROES = [['kael', 'Kael', 'The Oathbound Knight', 'Defender'], ['draven', 'Draven', 'The Veilwalker', 'Assassin'], ['ragnar', 'Ragnar', 'The Stoneheart', 'Breaker'], ['azrael', 'Azrael', 'The Rift Scholar', 'Mage'], ['seraphina', 'Seraphina', 'The Winter Vow', 'Control'], ['lyra', 'Lyra', 'The Thornpath', 'Archer'], ['ravenna', 'Ravenna', 'The Soulbearer', 'Sustain'], ['celestia', 'Celestia', 'The Dawnwarden', 'Healer']];
export const SKILLS = [
  { id: 'ward', name: 'Oath Ward', cd: 18, mana: 25, text: 'A shield in front of you for 4 seconds. Blocked hits build Resolve.' },
  { id: 'split', name: 'Grave Split', cd: 12, mana: 30, text: 'A two-handed slam that cracks the ground 6 metres ahead.' },
  { id: 'step', name: 'Ember Step', cd: 9, mana: 15, text: 'A quick armoured lunge. You take less damage for a moment.' },
  { id: 'oath', name: 'Last Oath', cd: 55, mana: 40, text: 'Kneel, rise, and send out a wave of embers. Halves damage for 6 seconds.' }];
export const WEAPONS = [['Ashen Oath', 'Common', '#a7a7a7', 1, 35, 1, 'Small guard bonus'], ['Embercleaver', 'Rare', '#4f9be8', 15, 42, 1.2, 'After a block, your next hit does 8% more'], ['Cinder Verdict', 'Epic', '#a86be0', 30, 50, 1.42, 'Leaves a short ember trail'], ['Oath of the Fallen', 'Legendary', '#e8a03a', 45, 58, 1.67, 'Charged hits give a short guard'], ['Gravebreaker Ascendant', 'Mythic', '#e8546a', 65, 69, 1.96, 'Fragments return for splash damage'], ['Gravebreaker: Heaven’s Ruin', 'God', '#fff3cf', 80, 79, 2.25, 'Extra strike while a boss is exposed']];
export const SHOP = [{ id: 'health_small', name: 'Health Potion', price: 45, stock: 12, text: 'Restores 25% health over 3 seconds' }, { id: 'mana_small', name: 'Mana Elixir', price: 50, stock: 10, text: 'Restores 30% mana over 3 seconds' }, { id: 'rare_ore', name: 'Rare Forge Ore', price: 250, stock: 4, text: 'Bram uses this to upgrade your blade' }];
export const xpNext = L => Math.floor(100 + 38 * L + 5.2 * L ** 1.55);
export const maxHp = L => Math.round(650 * KAEL.hp / 100 * (1 + .035 * (L - 1)));
export const attackOf = (L, w) => Math.round(30 * KAEL.attack / 100 * (1 + .023 * (L - 1))) + WEAPONS[w][4];
export const defenseOf = L => Math.round(15 * KAEL.defense / 100 + 74 * .22 + L * .6);
export const maxMana = L => Math.round(100 * KAEL.mana / 100 + 2 * (L - 1));
export const damage = (atk, co, def, mul = 1) => Math.max(1, Math.floor(atk * co * 100 / (100 + def) * mul));
export const bossHp = L => 2500 + 230 * L;
export const DIFF = { Story: [.7, 1.25], Normal: [1, 1], Hard: [1.25, .85] };
export const SYMBOLS = { oath: 'Oath', crown: 'Crown', root: 'Root', moon: 'Moon', bell: 'Bell' };
/** The quest line. kind says how a step is finished. */
export const QUEST = [
  { id: 'prologue_1', ch: 'Into the Exiled Realms', text: 'Meet the people of Hearthcross', kind: 'talk', who: ['rowan', 'iona', 'bram'], xp: 60 },
  { id: 'prologue_2', ch: 'Into the Exiled Realms', text: 'Find the three beacon pieces on the farms', kind: 'collect', set: 'waystone_parts', at: [[-30, 14], [24, -13], [-28, -24]], xp: 90 },
  { id: 'prologue_3', ch: 'Into the Exiled Realms', text: 'Defend the supply cart on the north road', kind: 'fight', at: [-8.5, -44], waves: [['raider', 'raider'], ['raider', 'raider', 'raider']], level: 2, xp: 140 },
  { id: 'prologue_4', ch: 'Into the Exiled Realms', text: 'Restore the waystone in the village square', kind: 'use', at: [[0, 8]], act: 'Restore the waystone', xp: 100 },
  { id: 'prologue_5', ch: 'Into the Exiled Realms', text: 'Choose your hero', kind: 'roster', xp: 40 },
  { id: 'ch01_1', ch: 'The Lantern Rite', text: 'Find Silas in Lantern Hollow, in the forest to the north', kind: 'talk', who: ['silas'], xp: 200 },
  { id: 'ch01_2', ch: 'The Lantern Rite', text: 'Read the three grave stones', kind: 'collect', set: 'grave_inscriptions', at: [[-23, -98], [21, -103], [-24, -140]], xp: 260 },
  { id: 'ch01_3', ch: 'The Lantern Rite', text: 'Light the three lanterns whose signs you read', kind: 'lanterns', at: [[-30, -116, 'crown'], [18, -141, 'oath'], [-14, -152, 'root'], [24, -122, 'bell'], [28, -162, 'moon']], right: ['oath', 'root', 'moon'], xp: 320 },
  { id: 'ch01_4', ch: 'The Lantern Rite', text: 'Bring the lost traveller safely to the ossuary gate', kind: 'escort', from: [-18, -168], to: [0, -178], xp: 380 },
  { id: 'ch01_5', ch: 'The Lantern Rite', text: 'Defeat Morthael, the Grave God', kind: 'boss', floor: 12, xp: 0 },
  { id: 'end', ch: 'The Lantern Rite', text: 'The forest is quiet. Explore, or finish what you missed.', kind: 'free' }];
export const SIDE = [
  { id: 'side_open_grassland_3', title: 'Hearthcross Lanterns', giver: 'rowan', text: 'Find three missing lamp oils near the village', item: 'Lamp oil', at: [[26, -40], [-34, 32], [8, 36]], xp: 107, gold: 63, ask: 'Three lamp oils rolled off the cart last night. The road is dark without them.' },
  { id: 'side_haunted_forest_3', title: 'The Hollow Herb', giver: 'mara', text: 'Pick three safe herbs in the forest', item: 'Hollow herb', at: [[16, -92], [-30, -128], [32, -150]], xp: 170, gold: 90, ask: 'Pale flower, black stem. Three will do. If one whispers your name, leave that one.' }];
export const TALK = {
  rowan: { name: 'Rowan', job: 'Innkeeper', first: ['Eight different roads led here, but you arrived together.', 'My ledger says it was dawn. Eight strangers, and not one of you had cast a shadow.', 'Your room is ready. Speak to Iona and Bram, then look at the beacon before you travel.'], again: ['Return when the objective is complete.'] },
  iona: { name: 'Iona', job: 'Stablemaster', first: ['Welcome to Hearthcross.', 'The horses won’t face north any more. They stand with their backs to the forest and shake.'], again: ['Come back when you’ve found what you need.'] },
  bram: { name: 'Bram', job: 'Town smith', first: ['Welcome to Hearthcross.', 'That blade of yours is cracked right through, and it’s still warm. I won’t ask.', 'Bring me ore and I’ll do what I can.'], again: ['Ore and gold. That’s all a blade ever asks for.'] },
  silas: { name: 'Silas', job: 'Gravedigger', first: ['Follow the lanterns that still cast shadows. The others are waiting for someone who will never return.', 'First clue. Three stones carry a sign. Read them all before you touch a flame.', 'Second clue. The third stone bears the mark of an oath, not a crown.', 'Third clue. Light the wrong lantern and something will thank you for it.'], again: ['The forest keeps the names you forget.'] },
  mara: { name: 'Mara', job: 'Apothecary', first: ['Welcome to Lantern Hollow. Keep your voice low.', 'We used to bury our dead here. Then one night, they stopped staying buried.'], again: ['Come back when you’ve found what you need.'] },
  traveler: { name: 'Lost traveller', job: '', first: ['You’re real? Please be real.', 'I walked for a day and came back to my own footprints. Walk ahead. I’ll stay close.'], again: ['Don’t leave me behind.'] } };
export const STONES = [['Oath', '“He swore to stay until the last of us was asleep.”'], ['Root', '“The ground is kind. It holds what we can’t.”'], ['Moon', '“Leave a light on. He is only frightened of losing us.”']];
export const BOSS = { name: 'Morthael', title: 'The Grave God', level: 15, line: 'The dead remember what the living abandon.', reward: { xp: 1950, gold: 825, diamonds: 2 } };
