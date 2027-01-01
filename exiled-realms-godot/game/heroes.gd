class_name Heroes
## The eight strangers: how each one looks, fights and helps. Names, roles, skills and weapons are the kit's.
## "hp", "atk", "def" are compared with Kael; they follow the kit's numbers, a little closer together so that every hero can carry the story.
const ORDER := ["kael", "draven", "ragnar", "azrael", "seraphina", "lyra", "ravenna", "celestia"]
const JOIN := ["celestia", "ragnar", "lyra", "draven", "seraphina", "azrael", "ravenna", "kael"] # who fills the empty places first
const ALL := {
	"kael": {"size": 1.075, "hp": 1., "atk": 1., "def": 1., "mana": 0, "run": 1., "c": "#ff7a3a", "kind": "greatblade", "idle": "HeavyIdle", "heavy": true, "reach": 2.,
		"line": "Not one more. Behind me.", "pass": ["Oath", "Every blow you block makes your next heavy strike stronger."]},
	"draven": {"size": 1.02, "hp": .84, "atk": 1.22, "def": .80, "mana": 0, "run": 1.10, "c": "#9a5aff", "kind": "twin hooks", "idle": "p_guard", "reach": 2.,
		"line": "The door wasn’t locked. It was waiting.", "pass": ["Precision", "Hits from behind or on a staggered enemy gather Veil, up to 3. The next special attack uses it to hit harder."]},
	"ragnar": {"size": 1.16, "hp": 1.08, "atk": 1.08, "def": .97, "mana": -10, "run": .95, "c": "#ffa03a", "kind": "stone gauntlets", "idle": "p_guard", "reach": 2.,
		"line": "Stand together. Even mountains crack.", "pass": ["Momentum", "Three hits in a row build Impact. The next heavy strike or Seismic Ring hits harder."]},
	"azrael": {"size": 1.02, "hp": .86, "atk": 1.10, "def": .85, "mana": 45, "run": .98, "c": "#8f7cff", "kind": "crystal prison", "idle": "LightIdle", "far": 9., "reach": 9.,
		"line": "The laws of this place were written by someone.", "pass": ["Insight", "Using a different special attack than last time costs a quarter less mana."]},
	"seraphina": {"size": .99, "hp": .90, "atk": 1.12, "def": .89, "mana": 18, "run": 1.03, "c": "#8fd2ff", "kind": "ice glaive", "idle": "HeavyIdle", "heavy": true, "reach": 2.6,
		"line": "Winter cannot keep everyone. Not this time.", "pass": ["Chill", "Every hit slows small enemies for a moment."]},
	"lyra": {"size": .955, "hp": .9, "atk": 1.24, "def": .9, "mana": 14, "run": 1.08, "c": "#b6d94a", "kind": "living bow", "idle": "LightIdle", "far": 11., "reach": 11.,
		"line": "Something has silenced the birds.", "pass": ["Trail Sense", "Stand still for a moment, and the sparks show the way to your goal."]},
	"ravenna": {"size": .975, "hp": .88, "atk": 1.10, "def": .86, "mana": 34, "run": 1.02, "c": "#e0385c", "kind": "soul crescent", "idle": "LightIdle", "far": 6., "reach": 6.,
		"line": "I carry names, not chains.", "pass": ["Essence", "Hits gather Essence, up to 10. Bloodless Ward turns it into a shield."]},
	"celestia": {"size": .965, "hp": .90, "atk": .98, "def": .89, "mana": 42, "run": 1.02, "c": "#ffd67a", "kind": "ribbon blades", "idle": "LightIdle", "reach": 3.,
		"line": "Let them see the morning again.", "pass": ["Grace", "When you heal or shield, you get a small shield too."]}}
const BLADES := {
	"draven": ["Dusk Hooks", "Veil Fangs", "Eclipse Claws", "Night’s Covenant", "Nighthooks Ascendant", "Nighthooks: Hollow Eclipse"],
	"ragnar": ["Quarry Bracers", "Ironwake", "Sunder Cores", "Gravity Covenant", "Worldheart Ascendant", "Worldheart: Atlas Fall"],
	"azrael": ["Dust Prism", "Arcane Cage", "Rift Crucible", "Aether Covenant", "Aether Prison Ascendant", "Aether Prison: Genesis Lock"],
	"seraphina": ["Frost Shard", "Winterfang", "Glacier Crown", "Permafrost Covenant", "Winter’s Verdict Ascendant", "Winter’s Verdict: Absolute Zero"],
	"lyra": ["Thorn Sprig", "Verdant Arc", "Wildwood Vow", "Huntress Covenant", "Thornheart Ascendant", "Thornheart: Worldseed"],
	"ravenna": ["Crescent Relic", "Soul Hook", "Crimson Halo", "Requiem Covenant", "Soul Eater Ascendant", "Soul Eater: Last Requiem"],
	"celestia": ["Dawn Links", "Gilded Ribbon", "Seraph Chains", "Daybreak Covenant", "Dawnbinders Ascendant", "Dawnbinders: Chains of Creation"]}
const SKILLS := {
	"draven": [
		{"id": "slip", "name": "Shadow Slip", "cd": 8., "mana": 14., "text": "Dash 5 metres through your enemies and cut everyone on the way."},
		{"id": "bind", "name": "Night Bind", "cd": 15., "mana": 22., "text": "Throw a hook that slows an enemy and marks it. Everybody hits it harder for 6 seconds."},
		{"id": "feint", "name": "Vanishing Feint", "cd": 16., "mana": 22., "text": "Step out of sight for a moment. Your shadow stays behind, and your Veil is full."},
		{"id": "hunt", "name": "Eclipse Hunt", "cd": 55., "mana": 40., "text": "Four strikes out of the shadow, from one enemy to the next."}],
	"ragnar": [
		{"id": "well", "name": "Gravity Well", "cd": 16., "mana": 22., "text": "Pull small enemies together in front of you and hold them for 3 seconds."},
		{"id": "ring", "name": "Seismic Ring", "cd": 14., "mana": 24., "text": "Strike the ground. Everyone within 5 metres staggers."},
		{"id": "stone", "name": "Stoneguard", "cd": 18., "mana": 18., "text": "For 3 seconds you take half damage and cannot be pushed over."},
		{"id": "worldbreak", "name": "Worldheart Break", "cd": 60., "mana": 40., "text": "Three shocks, each one wider than the last."}],
	"azrael": [
		{"id": "seal", "name": "Rift Seal", "cd": 18., "mana": 26., "text": "A rune under your enemies. For 4 seconds it slows and burns whoever stands in it."},
		{"id": "arc", "name": "Aether Arc", "cd": 13., "mana": 28., "text": "A line of light, 15 metres long, that goes through everything."},
		{"id": "prism", "name": "Mirror Prism", "cd": 18., "mana": 28., "text": "A shield for you and every friend near you, for 6 seconds."},
		{"id": "collapse", "name": "Astral Collapse", "cd": 60., "mana": 45., "text": "Six runes fall on your enemies, one after another."}],
	"seraphina": [
		{"id": "lattice", "name": "Frost Lattice", "cd": 14., "mana": 24., "text": "Ice spreads over the ground. Small enemies on it are slowed for 4 seconds."},
		{"id": "icestep", "name": "Ice Step", "cd": 9., "mana": 15., "text": "Slide out of danger and leave frost behind you."},
		{"id": "glacial", "name": "Glacial Guard", "cd": 18., "mana": 25., "text": "A wall of ice in front of you stops blows for 4 seconds."},
		{"id": "verdict", "name": "Winter Verdict", "cd": 55., "mana": 40., "text": "Three great sweeps of ice. Small enemies freeze."}],
	"lyra": [
		{"id": "snare", "name": "Thorn Snare", "cd": 14., "mana": 20., "text": "Roots hold small enemies in place for 3 seconds."},
		{"id": "wildstep", "name": "Wildstep", "cd": 9., "mana": 14., "text": "Leap back out of reach and shoot three arrows."},
		{"id": "mark", "name": "Verdant Mark", "cd": 18., "mana": 20., "text": "Mark an enemy. Everybody hits it a quarter harder for 8 seconds."},
		{"id": "storm", "name": "Thornstorm", "cd": 55., "mana": 42., "text": "Arrows and leaves of light rain on one place for 4 seconds."}],
	"ravenna": [
		{"id": "tether", "name": "Soul Tether", "cd": 16., "mana": 24., "text": "A thread to one enemy. For 5 seconds it loses health and you gain some."},
		{"id": "crescent", "name": "Night Crescent", "cd": 12., "mana": 24., "text": "The crescent circles you for 4 seconds and cuts whoever is near."},
		{"id": "bloodless", "name": "Bloodless Ward", "cd": 18., "mana": 20., "text": "A shield. The more Essence you have, the stronger it is."},
		{"id": "requiem", "name": "Last Requiem", "cd": 60., "mana": 45., "text": "The kept souls go free: a great wave hits all enemies near you, and friends are healed."}],
	"celestia": [
		{"id": "mend", "name": "Dawn Mend", "cd": 16., "mana": 26., "text": "Heal the most wounded hero near you by a third."},
		{"id": "gild", "name": "Gilded Guard", "cd": 20., "mana": 28., "text": "A shield for you and every friend near you, for 6 seconds."},
		{"id": "bindlight", "name": "Bind Light", "cd": 14., "mana": 20., "text": "Chains of light hold an enemy for a moment."},
		{"id": "daybreak", "name": "Daybreak", "cd": 65., "mana": 45., "text": "Heal everyone by almost half. Fallen friends stand up."}]}
## The blows. "shot" throws something; without "reach" nothing is hit by hand.
const MOVES := {
	"draven": {
		"a1": {"an": "k_1H_Melee_Attack_Slice_Diagonal", "from": .16, "sp": 1.55, "len": .50, "hit": [.16, .32], "co": .55, "reach": 2.5, "arc": 2.0, "step": 1.9},
		"a2": {"an": "k_1H_Melee_Attack_Slice_Horizontal", "from": .16, "sp": 1.55, "len": .50, "hit": [.16, .32], "co": .60, "reach": 2.5, "arc": 2.2, "step": 1.7},
		"a3": {"an": "k_2H_Melee_Attack_Spinning", "from": 0., "sp": 1.05, "len": .66, "hit": [.14, .46], "co": .95, "reach": 2.6, "arc": 6.3, "step": 1.8, "st": 1},
		"air": {"an": "HeavyJumpAttack", "from": 0., "sp": .9, "len": .55, "hit": [.18, .42], "co": 1.0, "reach": 2.5, "arc": 1.8, "step": 1.5, "st": 1},
		"heavy": {"an": "SlashUppercut", "from": .10, "sp": 1.25, "len": .95, "hit": [.42, .62], "co": 1.45, "reach": 2.8, "arc": 1.7, "step": 2.4, "st": 2, "pull": true},
		"slip": {"an": "Slash1", "from": .30, "sp": 1.5, "len": .46, "hit": [.06, .34], "co": .9, "reach": 2.2, "arc": 6.3, "step": 15., "st": 1},
		"bind": {"an": "ThrowR", "from": .30, "sp": 1.5, "len": .62, "hit": [.28, .40], "co": .8, "step": 0., "shot": [14., 26.]},
		"feint": {"an": "Retreat", "from": 0., "sp": 1.5, "len": .42, "hit": [.05, .1], "step": -7.},
		"hunt": {"an": "k_2H_Melee_Attack_Spinning", "from": 0., "sp": 1.0, "len": 1.30, "hit": [.10, 1.2], "step": 0.}},
	"ragnar": {
		"a1": {"an": "p_hook", "from": .06, "sp": 1.05, "len": .56, "hit": [.20, .38], "co": .72, "reach": 2.3, "arc": 2.0, "step": 1.6, "st": 1},
		"a2": {"an": "p_cross", "from": .04, "sp": 1.0, "len": .60, "hit": [.22, .40], "co": .85, "reach": 2.35, "arc": 1.7, "step": 1.7, "st": 1},
		"a3": {"an": "p_over", "from": 0., "sp": 1.05, "len": .90, "hit": [.44, .62], "co": 1.25, "reach": 2.6, "arc": 2.2, "step": 2., "st": 2},
		"air": {"an": "HeavyJumpAttack", "from": 0., "sp": .9, "len": .55, "hit": [.18, .42], "co": 1.2, "reach": 2.6, "arc": 2.2, "step": 1.4, "st": 3},
		"heavy": {"an": "k_2H_Melee_Attack_Chop", "from": .10, "sp": 1.25, "len": 1.15, "hit": [.58, .74], "co": 1.5, "reach": 5.4, "line": 1.3, "step": 1.2, "st": 4},
		"well": {"an": "k_Spellcast_Raise", "from": .20, "sp": 1.4, "len": .95, "hit": [.45, .55], "co": .5, "step": 0.},
		"ring": {"an": "k_2H_Melee_Attack_Chop", "from": .10, "sp": 1.45, "len": 1.0, "hit": [.50, .62], "co": 1.3, "reach": 5., "arc": 6.3, "step": .4, "st": 5},
		"stone": {"an": "k_Block", "from": 0., "sp": 1.0, "len": .55, "hit": [.2, .3], "step": 0.},
		"worldbreak": {"an": "k_2H_Melee_Attack_Chop", "from": .10, "sp": .95, "len": 2.05, "hit": [.70, .80], "step": 0.}},
	"azrael": {
		"a1": {"an": "k_Spellcast_Shoot", "from": .10, "sp": 1.6, "len": .46, "hit": [.18, .26], "co": .55, "step": 0., "shot": [15., 24.]},
		"a2": {"an": "k_Throw", "from": .42, "sp": 1.6, "len": .48, "hit": [.20, .28], "co": .60, "step": 0., "shot": [15., 24.]},
		"a3": {"an": "k_Spellcast_Shoot", "from": .02, "sp": 1.15, "len": .70, "hit": [.32, .42], "co": .42, "step": 0., "shot": [15., 24.], "n": 3},
		"air": {"an": "k_Spellcast_Shoot", "from": .15, "sp": 1.5, "len": .45, "hit": [.15, .25], "co": .8, "step": 0., "shot": [14., 24.]},
		"heavy": {"an": "k_Spellcast_Long", "from": .55, "sp": 1.3, "len": 1.15, "hit": [.60, .72], "co": 1.35, "reach": 11., "line": .7, "step": 0., "st": 2},
		"seal": {"an": "k_Spellcast_Raise", "from": .20, "sp": 1.5, "len": .85, "hit": [.42, .5], "co": .28, "step": 0.},
		"arc": {"an": "k_Spellcast_Long", "from": .50, "sp": 1.4, "len": 1.05, "hit": [.56, .68], "co": 1.8, "reach": 15., "line": 1., "step": 0., "st": 3},
		"prism": {"an": "k_Spellcast_Raise", "from": .20, "sp": 1.5, "len": .80, "hit": [.40, .5], "step": 0.},
		"collapse": {"an": "k_Spellcast_Raise", "from": 0., "sp": .95, "len": 1.60, "hit": [.80, .9], "co": .62, "step": 0.}},
	"seraphina": {
		"a1": {"an": "Stab1", "from": .22, "sp": 1.45, "len": .56, "hit": [.18, .34], "co": .62, "reach": 3.5, "arc": .9, "step": 1.6},
		"a2": {"an": "Heavy2", "from": .14, "sp": 1.5, "len": .74, "hit": [.26, .48], "co": .78, "reach": 3.3, "arc": 2.6, "step": 1.5},
		"a3": {"an": "k_2H_Melee_Attack_Stab", "from": .40, "sp": 1.6, "len": .74, "hit": [.28, .46], "co": 1.08, "reach": 3.9, "arc": .9, "step": 2.2, "st": 1},
		"air": {"an": "HeavyJumpAttack", "from": 0., "sp": .9, "len": .55, "hit": [.18, .42], "co": 1.1, "reach": 3.1, "arc": 1.8, "step": 1.5, "st": 2},
		"heavy": {"an": "HeavySpin", "from": .40, "sp": 1.30, "len": 1.20, "hit": [.46, .78], "co": 1.35, "reach": 3.5, "arc": 6.3, "step": 1.6, "st": 2, "ice": 1.4},
		"lattice": {"an": "k_Spellcast_Raise", "from": .20, "sp": 1.6, "len": .80, "hit": [.40, .5], "co": .6, "step": 0.},
		"icestep": {"an": "k_Dodge_Backward", "from": 0., "sp": .85, "len": .46, "hit": [.03, .36], "step": 13.},
		"glacial": {"an": "Guarding", "from": 0., "sp": 1., "len": .55, "hit": [.1, .2], "step": 0.},
		"verdict": {"an": "HeavySpin", "from": .30, "sp": 1.05, "len": 1.95, "hit": [.55, .65], "co": .95, "step": 0.}},
	"lyra": {
		"a1": {"an": "b_shot", "from": .16, "sp": 1.55, "len": .52, "hit": [.32, .38], "co": .62, "step": 0., "shot": [20., 34.]},
		"a2": {"an": "b_shot", "from": .24, "sp": 1.55, "len": .50, "hit": [.27, .33], "co": .66, "step": 0., "shot": [20., 34.]},
		"a3": {"an": "b_shot", "from": .10, "sp": 1.25, "len": .72, "hit": [.45, .52], "co": .44, "step": 0., "shot": [18., 34.], "n": 3},
		"air": {"an": "b_shot", "from": .34, "sp": 1.4, "len": .45, "hit": [.23, .3], "co": .85, "step": 0., "shot": [18., 34.]},
		"heavy": {"an": "b_shot", "from": 0., "sp": .85, "len": 1.10, "hit": [.78, .86], "co": 1.75, "step": 0., "shot": [28., 42.], "st": 3, "through": true},
		"snare": {"an": "b_shot", "from": .16, "sp": 1.4, "len": .60, "hit": [.36, .42], "co": .4, "step": 0.},
		"wildstep": {"an": "Retreat", "from": 0., "sp": 1.4, "len": .55, "hit": [.03, .36], "co": .5, "step": -13.},
		"mark": {"an": "b_shot", "from": .20, "sp": 1.6, "len": .50, "hit": [.28, .34], "co": .5, "step": 0., "shot": [24., 40.]},
		"storm": {"an": "b_shot", "from": 0., "sp": .8, "len": 1.20, "hit": [.80, .9], "co": .30, "step": 0.}},
	"ravenna": {
		"a1": {"an": "k_1H_Melee_Attack_Slice_Horizontal", "from": .20, "sp": 1.45, "len": .56, "hit": [.20, .30], "co": .40, "step": 0., "shot": [6.5, 15.], "back": true},
		"a2": {"an": "Slash2", "from": .32, "sp": 1.4, "len": .60, "hit": [.18, .38], "co": .80, "reach": 3.2, "arc": 2.8, "step": 1.2},
		"a3": {"an": "p_cross", "from": .04, "sp": 1.05, "len": .66, "hit": [.24, .40], "co": 1.1, "reach": 3.4, "arc": 1.5, "step": 1.4, "st": 1},
		"air": {"an": "HeavyJumpAttack", "from": 0., "sp": .9, "len": .55, "hit": [.18, .42], "co": 1.0, "reach": 2.9, "arc": 2.4, "step": 1.4, "st": 1},
		"heavy": {"an": "k_Spellcast_Raise", "from": .10, "sp": 1.4, "len": 1.10, "hit": [.60, .70], "co": 1.4, "reach": 3.8, "arc": 6.3, "step": 0., "st": 2},
		"tether": {"an": "k_Spellcast_Shoot", "from": .10, "sp": 1.4, "len": .55, "hit": [.22, .3], "co": .30, "step": 0.},
		"crescent": {"an": "HeavySpin", "from": .48, "sp": 1.5, "len": .80, "hit": [.25, .35], "co": .42, "step": 0.},
		"bloodless": {"an": "k_Block", "from": 0., "sp": 1., "len": .55, "hit": [.2, .3], "step": 0.},
		"requiem": {"an": "k_Spellcast_Raise", "from": 0., "sp": .72, "len": 1.80, "hit": [1.05, 1.15], "co": 2.4, "reach": 7., "arc": 6.3, "step": 0., "st": 5}},
	"celestia": {
		"a1": {"an": "Slash1", "from": .34, "sp": 1.4, "len": .60, "hit": [.17, .38], "co": .66, "reach": 3.6, "arc": 2.2, "step": 1.2},
		"a2": {"an": "Slash2", "from": .30, "sp": 1.4, "len": .60, "hit": [.17, .38], "co": .72, "reach": 3.6, "arc": 2.2, "step": 1.2},
		"a3": {"an": "k_Spellcast_Shoot", "from": .06, "sp": 1.2, "len": .72, "hit": [.28, .42], "co": 1.0, "reach": 3.8, "arc": 6.3, "step": 0., "st": 1},
		"air": {"an": "HeavyJumpAttack", "from": 0., "sp": .9, "len": .55, "hit": [.18, .42], "co": 1.0, "reach": 3.2, "arc": 2.2, "step": 1.4, "st": 1},
		"heavy": {"an": "Slash3", "from": .25, "sp": 1.25, "len": 1.10, "hit": [.42, .70], "co": 1.4, "reach": 4.4, "arc": 3.4, "step": 1.4, "st": 2},
		"mend": {"an": "k_Spellcast_Raise", "from": .20, "sp": 1.5, "len": .80, "hit": [.40, .5], "step": 0.},
		"gild": {"an": "k_Spellcast_Raise", "from": .20, "sp": 1.5, "len": .80, "hit": [.40, .5], "step": 0.},
		"bindlight": {"an": "ThrowR", "from": .30, "sp": 1.5, "len": .62, "hit": [.28, .40], "co": .9, "step": 0., "shot": [12., 26.]},
		"daybreak": {"an": "k_Spellcast_Raise", "from": 0., "sp": .75, "len": 1.70, "hit": [1.0, 1.1], "co": 1.1, "reach": 6., "arc": 6.3, "step": 0., "st": 3}}}
# --- who is who ---
static func ok(id) -> String:
	return id if ALL.has(id) else "kael"
static func mine() -> String:
	return ok(Game.S.get("hero", "kael"))
static func name_(id := "") -> String:
	return ok(id if id != "" else mine()).capitalize()
static func row(id: String) -> Array:
	for r in Game.D.HEROES:
		if r[0] == id:
			return r
	return Game.D.HEROES[0]
static func skills(id := "") -> Array:
	id = ok(id if id != "" else mine())
	return Game.D.SKILLS if id == "kael" else SKILLS[id]
static func blade(t: int, id := "") -> String:
	id = ok(id if id != "" else mine())
	return Game.D.WEAPONS[t][0] if id == "kael" else BLADES[id][t]
static func moves(id: String, n: String) -> Dictionary:
	return MOVES[id][n]
static func model(id: String, armour: int) -> String:
	return "kael%d" % clampi(armour, 0, 2) if id == "kael" else id
static func size(id: String) -> float:
	return ALL[id].size
## Which motion he uses for standing, walking and running when only the greatblade has its own.
static func anim(id: String, n: String) -> String:
	if n == "HeavyIdle":
		return ALL[id].idle
	if ALL[id].get("heavy"):
		return n
	return {"HeavyWalking": "LightWalking", "HeavyRunning": "LightRunning", "HeavyStrafeL": "LightRunning", "HeavyStrafeR": "LightRunning", "HeavyStrafeLWalk": "LightWalking", "HeavyStrafeRWalk": "LightWalking", "HeavyFalling": "LightFalling"}.get(n, n)
## Put the hero's weapon where it belongs. Two of them float beside their owner.
static func arm(a: Actor, id: String, w: int):
	a.gear = []
	if id == "kael":
		a.arm("" if w == -2 else "stick" if w == -1 else "w%d" % clampi(w, 0, 5))
		return
	var t := clampi(w, 0, 5)
	match id:
		"draven", "ragnar", "celestia":
			var f: String = {"draven": "nighthooks", "ragnar": "worldheart", "celestia": "dawnbinders"}[id]
			for s in ["r", "l"]:
				var n: Node3D = load("res://char/%s%d%s.scn" % [f, t, s]).instantiate()
				if id == "draven":
					n.position = Vector3(.007 * (1. if s == "r" else -1.), -.085, .034)
				a.gear.append(a.hold("ha" + s.to_upper(), n))
		"seraphina", "lyra":
			var n: Node3D = load("res://char/%s%d.scn" % ["verdict" if id == "seraphina" else "thornheart", t]).instantiate()
			n.position = Vector3(0, -.085, .034)
			a.gear.append(a.hold("haR" if id == "seraphina" else "haL", n))
		"azrael", "ravenna":
			var n := Float.new()
			n.add_child(load("res://char/%s%d.scn" % ["aether" if id == "azrael" else "souleater", t]).instantiate())
			n.a = a
			n.at = Vector3(.40, 1.22, .26) if id == "azrael" else Vector3(-.46, 1.34, .04)
			n.spin = Vector3(.1, .9, 0) if id == "azrael" else Vector3(.35, .12, 0)
			a.add_child(n)
			a.gear.append(n)
class Float extends Node3D:
	## A relic that hangs in the air next to its owner, turns slowly, and swings forward with a blow.
	var a: Actor
	var at := Vector3.ZERO
	var spin := Vector3.ZERO
	var kick := 0.
	var t := randf() * 6.
	func _process(dt: float):
		t += dt
		kick = maxf(0., kick - dt * 1.9)
		var k := sin(minf(1., kick) * PI) if kick < 1. else 0.
		position = position.lerp(at + Vector3(-at.x * .8 * k, .05 * sin(t * 1.7) + .10 * k, 1.0 * k), minf(1., dt * 14.)) if position != Vector3.ZERO else at
		var m := get_child(0) as Node3D
		m.rotation += spin * dt * (1. + 14. * kick)
# --- things in the air and on the ground ---
static var now := 0.
static var src := "" # which move the blow that lands now came from, when it is not the one of this moment
static var bolts := []
static var zones := []
static var later := []
static var sph: SphereMesh
static var arrow: CylinderMesh
static var paint := {}
static func clear():
	Calls.lows = {}
	Calls.was = false
	for b in bolts:
		if is_instance_valid(b.m):
			b.m.queue_free()
	bolts = []
	zones = []
	later = []
static func stuff(c: String) -> StandardMaterial3D:
	if not paint.has(c):
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color(c) * 2.4
		m.disable_fog = true
		paint[c] = m
	return paint[c]
## w: who fires. co, st: how hard. opts: "col", "thin" (an arrow), "back" (comes home), "through", "size", "on" (what happens to the one who is hit).
static func shoot(w, yaw: float, far: float, sp: float, co: float, st: int, o := {}):
	if bolts.size() > 60:
		return
	var m := MeshInstance3D.new()
	if o.get("relic"): # the crescent itself flies
		m = MeshInstance3D.new()
		m.mesh = load("res://char/souleater%d.scn" % clampi(int(Game.S.weapon), 0, 5)).instantiate().mesh if not paint.has("moon%d" % int(Game.S.weapon)) else paint["moon%d" % int(Game.S.weapon)]
		paint["moon%d" % int(Game.S.weapon)] = m.mesh
		m.material_override = null
		m.set_surface_override_material(0, load("res://char/character.tres"))
	elif o.get("thin"):
		if arrow == null:
			arrow = CylinderMesh.new()
			arrow.top_radius = .004
			arrow.bottom_radius = .018
			arrow.height = .85
			arrow.radial_segments = 6
			arrow.rings = 1
		m.mesh = arrow
		m.material_override = stuff(o.col)
	else:
		if sph == null:
			sph = SphereMesh.new()
			sph.radius = .11
			sph.height = .34
			sph.radial_segments = 8
			sph.rings = 4
		m.mesh = sph
		m.material_override = stuff(o.col)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Game.I.add_child(m)
	var s: float = o.get("size", 1.)
	m.scale = Vector3.ONE * s
	var p: Vector3 = w.position + Vector3.UP * (float(w.jy) + 1.25) + Vector3(sin(yaw), 0, cos(yaw)) * .7
	m.position = p
	m.rotation = Vector3(PI / 2, yaw, 0) if not o.get("relic") else Vector3(0, yaw, 0)
	m.reset_physics_interpolation()
	bolts.append({"m": m, "w": w, "yaw": yaw, "sp": sp, "left": far / sp, "co": co, "st": st, "hit": [], "o": o, "col": o.col, "r": .55 * s, "home": false, "tr": 0.})
## A place on the ground that does something to whoever stands in it.
static func zone(w, p: Vector3, r: float, sec: float, every: float, c: String, f: Callable):
	zones.append({"w": w, "p": p, "r": r, "t": sec, "e": every, "n": 0., "f": f, "c": c})
	Game.fx.warn(0, p.x, p.z, r, 0, .01, 1, Callable(), c)
## Something that happens a moment later, unless the one who does it, or its target, is gone by then.
static func after(sec: float, w, f: Callable, at_ = w):
	later.append([sec, f, w, at_])
static func tick(dt: float):
	now += dt
	for q in later.duplicate():
		q[0] -= dt
		if q[0] <= 0:
			later.erase(q)
			if is_instance_valid(q[2]) and is_instance_valid(q[3]):
				q[1].call()
	for b in bolts.duplicate():
		if not is_instance_valid(b.w) or not is_instance_valid(b.m):
			if is_instance_valid(b.m):
				b.m.queue_free()
			bolts.erase(b)
			continue
		b.left -= dt
		var p: Vector3 = b.m.position
		if b.home:
			var v: Vector3 = b.w.position + Vector3.UP * 1.25 - p
			b.yaw = atan2(v.x, v.z)
			if v.length() < .8:
				b.left = -9.
		var o := p
		p += Vector3(sin(b.yaw), 0, cos(b.yaw)) * b.sp * dt
		p.y = lerpf(p.y, Game.H(p.x, p.z) + 1.2, minf(1., dt * 4.))
		b.m.position = p
		if b.o.get("relic"):
			b.m.rotation.y = b.yaw
			b.m.rotation.x += dt * 16.
		b.tr -= dt
		if b.tr <= 0 and not Game.I.cfg.calm:
			b.tr = .05
			Game.fx.burst(p, 2, b.col, .5, .3, .08 * b.o.get("size", 1.), .35, 0)
		for f in Game.I.targets():
			if f in b.hit or (f is Foe and f.c.get("prey") and b.w is Mate):
				continue
			var d := Geometry2D.get_closest_point_to_segment(Vector2(f.global_position.x, f.global_position.z), Vector2(o.x, o.z), Vector2(p.x, p.z)).distance_to(Vector2(f.global_position.x, f.global_position.z))
			if d < f.r + b.r:
				b.hit.append(f)
				src = b.o.get("n", "")
				hit(b.w, f, b.co, b.st)
				src = ""
				if b.o.has("on"):
					b.o.on.call(f)
				if not b.o.get("through") and not b.o.get("back"):
					b.left = -9.
					break
		if not b.home and b.left > 0 and Walls.top(p.x, p.z) > 1.7: # walls stop everything
			Game.fx.burst(p, 5, b.col, 2., .5, .07, .4, 4)
			b.left = 0. if b.o.get("back") else -9.
		if b.left <= 0:
			if b.o.get("back") and not b.home and b.left > -5.:
				b.home = true
				b.left = 1.4
				b.hit = []
			else:
				b.m.queue_free()
				bolts.erase(b)
	for z in zones.duplicate():
		z.t -= dt
		z.n -= dt
		if z.n <= 0:
			z.n = z.e
			if is_instance_valid(z.w):
				z.f.call(z)
		if randf() < dt * 14.:
			var a := randf() * TAU
			var d := sqrt(randf()) * float(z.r)
			Game.fx.burst(z.p + Vector3(sin(a) * d, .15, cos(a) * d), 2, z.c, .4, 1.6, .09, .8, -1)
		if z.t <= 0 or not is_instance_valid(z.w):
			zones.erase(z)
# --- what can be done to an enemy or a friend ---
static func real(w) -> bool: # a friend's hero on another phone only shows the light; the blow is counted on their own
	return w is Player or w is Mate
static func hit(w, f, co: float, st: int):
	if not is_instance_valid(f) or f.hp <= 0:
		return
	if w is Player:
		w.strike(f, co, st)
	elif w is Mate:
		w.land_blow(f, co, st)
static func near(p: Vector3, r: float) -> Array:
	return Game.I.targets().filter(func(f): return Vector2(f.global_position.x - p.x, f.global_position.z - p.z).length() - f.r < r and not (f is Foe and f.c.get("prey")))
static func small(f) -> bool:
	return f is Foe and not f is Mini and f.elite.is_empty() and not f is Hunts
## kind: "slow", "hold", "mark". The host's phone keeps count.
static func ail(w, f, kind: String, sec: float):
	if not real(w) or not is_instance_valid(f) or f.is_in_group("seal"):
		return
	if kind != "mark" and not small(f):
		if f is Foe and kind == "hold":
			var was := Gear.busy # this small push must not set off the gear again, or it would never end
			Gear.busy = true
			hit(w, f, .01, 2) # a big one only loses its footing
			Gear.busy = was
		return
	if Game.I.party.guest() and f is Foe:
		Game.I.party.ail_.rpc_id(1, f.nid, kind, sec)
	if w is Player:
		if kind == "mark" and w.hero == "lyra":
			sec += 1. + (4. if Tree_.r("k2") else 0.)
	f.set_meta(kind, now + sec)
	Game.ui.num(f.global_position + Vector3.UP * minf(f.h, 3.) * 1.1, {"slow": "Slowed", "hold": "Held", "mark": "Marked"}[kind], "#cfe4ff")
static func chill(w, f): # quietly: every hit does it
	if small(f) and real(w):
		if Game.I.party.guest():
			Game.I.party.ail_.rpc_id(1, f.nid, "slow", .8)
		f.set_meta("slow", maxf(float(f.get_meta("slow", 0.)), now + (1.3 if w is Player and Gear.w(1) else .8)))
static func has(f, kind: String) -> bool:
	return is_instance_valid(f) and float(f.get_meta(kind, 0.)) > now
## How fast an enemy's time runs.
static func pace(f) -> float:
	if has(f, "hold"):
		return 0.
	return .45 if has(f, "slow") else 1.
static func pull(p: Vector3, r: float):
	for f in near(p, r):
		if small(f) and not f.remote:
			var v: Vector3 = p - f.position
			if Vector2(v.x, v.z).length() > 1.2:
				f.position = Walls.push(f.position + Vector3(v.x, 0, v.z).limit_length(.32), .4)
				f.position.y = Game.H(f.position.x, f.position.z)
static func friends(w, r := 14.) -> Array:
	return Game.I.heroes().filter(func(h): return h.position.distance_to(w.position) < r)
static func most(h) -> float:
	return float(Game.stat().hp) if h is Player else float(h.top)
## Health or a shield for a hero, whoever plays them.
static func aid(w, h, heal: float, shield: float, sec := 6.):
	if not real(w):
		return
	if w is Player:
		var g_ := Gear.aid(w)
		heal *= g_
		shield *= g_
		if heal > 0. or shield > 0.:
			Tree_.helped = now
	if h is Player:
		take(heal, shield, sec)
	elif h is Mate:
		if h.dead <= 0:
			h.hp = minf(h.top, h.hp + h.top * heal)
			h.absorb = maxf(h.absorb, h.top * shield)
			h.absorb_t = sec if shield > 0 else h.absorb_t
	elif h is Ally and h.peer > 0 and Game.I.party.on:
		Game.I.party.aid_.rpc_id(h.peer, heal, shield, sec)
	if heal > 0:
		Game.fx.burst(h.position + Vector3.UP * .9, 18, "#ffe6a0", 1.3, 1.6, .09, .9, -1)
		Game.ui.num(h.position + Vector3.UP * 2.2, "+%d" % roundi(most(h) * heal), "#9fe08a")
	if shield > 0:
		Game.fx.burst(h.position + Vector3.UP, 14, "#ffd67a", 1.8, .6, .08, .6, 0)
	if w is Player:
		Gear.helped(w, h, heal)
static func take(heal: float, shield: float, sec: float):
	var P := Game.P
	if P.dead > 0:
		return
	var top := float(Game.stat().hp)
	P.hp = minf(top, P.hp + top * heal)
	if shield > 0:
		P.absorb = maxf(P.absorb, top * shield * (1. + .10 * Tree_.r("wall")))
		P.absorb_t = sec
static func goal(w, far: float): # whom the caster means
	if w is Player:
		var q: Dictionary = w.aim(far)
		return q.f if not q.is_empty() else null
	return w.foe if w is Mate and is_instance_valid(w.foe) else null
static func spot(w, far: float, else_: float) -> Vector3:
	var f = goal(w, far)
	var p: Vector3 = f.global_position if f else w.position + Vector3(sin(w.yaw), 0, cos(w.yaw)) * else_
	return Vector3(p.x, Game.H(p.x, p.z), p.z)
# --- the moment a blow lands ---
## Called when a move begins.
static func start(w, id: String, n: String):
	for g in w.a.gear:
		if g is Float:
			g.kick = 1.
	match n:
		"slip", "icestep", "wildstep":
			w.inv = maxf(w.inv, .42)
			Game.fx.play("dodge")
		"feint":
			w.inv = maxf(w.inv, 1.1)
			ghost(w, id)
			Game.fx.play("whisper")
		"hunt", "worldbreak", "collapse", "verdict", "storm", "requiem", "daybreak":
			w.inv = maxf(w.inv, .9)
			Game.fx.play("ward")
	if w is Player and Game.I.party.live():
		Game.I.party.cast_.rpc(n, w.yaw)
## Called at the moment of the blow. Hits by hand are counted by the hero; this adds the rest.
static func beat(w, id: String, n: String):
	var m: Dictionary = MOVES[id][n]
	var c: String = ALL[id].c
	var p: Vector3 = w.position
	var fw := Vector3(sin(w.yaw), 0, cos(w.yaw))
	var co: float = m.get("co", 0.)
	var st: int = m.get("st", 0)
	var up := p + Vector3.UP * (float(w.jy) + 1.2)
	var tk := Tree_.part(w, n)
	var gw: int = int(Game.S.weapon) if w is Player else -1
	if m.has("shot"):
		var o := {"col": c, "thin": id == "lyra", "size": 1.35 if n in ["heavy", "bind", "bindlight"] else 1., "through": m.get("through", false), "back": m.get("back", false), "relic": id == "ravenna" and n == "a1", "n": n}
		if n == "bind":
			o.on = func(f): ail(w, f, "slow", 5.); ail(w, f, "mark", 6.)
		elif n == "bindlight":
			o.on = func(f): ail(w, f, "hold", 2.6); if gw >= 3: ail(w, f, "mark", 3.)
			st = 2
		elif n == "mark":
			o.on = func(f): ail(w, f, "mark", 8.)
		var k: int = m.get("n", 1) + (1 if id == "lyra" and n == "a3" and gw >= 4 else 0)
		var y: float = w.yaw
		var g = goal(w, m.shot[0] + 2.)
		if id == "lyra" and n == "heavy" and gw >= 1: # the arrow knows whom she marked
			for f in near(p, m.shot[0]):
				if has(f, "mark"):
					g = f
					break
		if g:
			y = atan2(g.global_position.x - p.x, g.global_position.z - p.z)
		for i in k:
			shoot(w, y + (i - (k - 1) / 2.) * .13, m.shot[0], m.shot[1], co * tk, st, o)
		Game.fx.play("ember" if id in ["azrael", "celestia"] else "swing", 1.5 if id == "lyra" else 1.1)
		return
	match n:
		"heavy":
			Game.fx.play("slam" if id in ["ragnar", "azrael", "ravenna"] else "heavy")
			if w is Player:
				Game.I.shake(.22)
			if id == "ragnar":
				for i in range(1, 7):
					Game.fx.burst(p + fw * i * .85, 8, "#c9a06a", 2.4, 2.0, .15, .7, 6)
			elif id == "azrael":
				beam(up, fw, 11., c, .10)
			elif id == "ravenna":
				Game.fx.warn(0, p.x, p.z, 3.8, 0, .01, 1, Callable(), c)
			else:
				Game.fx.burst(p + fw * 1.8 + Vector3.UP, 16, c, 4., .8, .1)
		"a3":
			if id == "celestia":
				Game.fx.burst(up, 26, c, 6., .2, .12, .5, 0)
		"slip":
			Game.fx.burst(up, 12, c, 1.5, .5, .14, .6, 0)
		"hunt":
			for i in 4:
				after(.22 * i, w, hunt.bind(w, c, tk))
		"well":
			var q := spot(w, 11., 4.5)
			zone(w, q, 3.7 if gw >= 2 else 3.2, 3., .1, c, func(z): pull(z.p, 7. if gw >= 2 else 6.5); for f in near(z.p, 3.2): if not has(f, "slow"): ail(w, f, "slow", 1.2))
			after(.2, w, func(): for f in near(q, 6.5): hit(w, f, .5, 1))
			Game.fx.play("slam")
		"ring":
			Game.fx.play("slam")
			Game.I.shake(.4)
			Game.fx.warn(0, p.x, p.z, 5., 0, .01, 1, Callable(), c)
			Game.fx.burst(p + Vector3.UP * .3, 40, "#c9a06a", 8., .5, .2, .8, 6)
		"stone":
			if real(w):
				w.buff = 3.
			if w is Player and Tree_.r("k2"):
				for h in friends(w):
					if h != w:
						aid(w, h, 0., .08, 4.)
			Game.fx.play("block")
			Game.fx.burst(up, 24, "#b08a5a", 2.2, .4, .14, .8, 3)
		"worldbreak":
			for i in 3:
				after(.42 * i, w, func(): shock(w, w.position, 3.6 + 2. * i, .95 * tk, 5, c))
		"seal":
			var q := spot(w, 13., 5.)
			zone(w, q, 3.4, 4., .5, c, func(z): for f in near(z.p, 3.4): hit(w, f, .28, 0); if not has(f, "slow"): ail(w, f, "slow", 1.))
			Game.fx.play("ward")
		"arc":
			if gw >= 2:
				aid(w, w, 0., .05, 5.)
			beam(up, fw, 15., c, .18)
			Game.fx.play("ember")
			Game.fx.play("slam")
			if w is Player:
				Game.I.shake(.35)
		"prism", "gild":
			for h in friends(w):
				aid(w, h, 0., .20 if n == "prism" else .18, 6. + (2. if n == "prism" and gw >= 3 else .5 if n == "gild" and gw >= 2 else 0.))
			grace(w, id)
			Game.fx.play("ward")
		"collapse":
			var q := spot(w, 15., 6.)
			Game.fx.warn(0, q.x, q.z, 5., 0, 1.8, 1, Callable(), c)
			for i in 6:
				var a := i / 6. * TAU
				var r := q + (Vector3(sin(a), 0, cos(a)) * 2.4 if i < 5 else Vector3.ZERO)
				after(.25 * i, w, func(): shock(w, r, 2.6, .62 * tk, 2, c); column(r, c))
		"lattice":
			var q := spot(w, 9., 3.)
			zone(w, q, 5., 4., .6, c, func(z): for f in near(z.p, 5.): if not has(f, "slow"): ail(w, f, "slow", 1.4))
			after(.05, w, func(): for f in near(q, 5.): hit(w, f, .6 * tk, 1))
			Game.fx.play("ward")
		"icestep":
			zone(w, p, 2.2, 3., .4, c, func(z): for f in near(z.p, 2.2): if not has(f, "slow"): ail(w, f, "slow", 1.2))
		"glacial":
			if w is Player:
				w.ward_t = 4.
			elif w is Mate:
				aid(w, w, 0., .2)
			Game.fx.play("ward")
		"verdict":
			for i in 3:
				after(.42 * i, w, func():
					shock(w, w.position + Vector3(sin(w.yaw), 0, cos(w.yaw)) * 1.5, 4.2, .95 * tk, 4 if i == 2 else 1, c)
					for f in near(w.position, 6.):
						ail(w, f, "hold", 1.6))
		"snare":
			var q := spot(w, 16., 6.)
			shock(w, q, 3., .4, 1, c)
			for f in near(q, 3.):
				ail(w, f, "hold", 3.)
				if gw >= 2:
					ail(w, f, "mark", 2.)
				Game.fx.erupt(f.global_position.x, f.global_position.z, .5)
		"wildstep":
			for i in 3:
				shoot(w, w.yaw + (i - 1) * .16, 16., 32., .5 * tk, 0, {"col": c, "thin": true, "n": n})
		"storm":
			var q := spot(w, 18., 7.)
			zone(w, q, 4.4, 4., .4, c, func(z):
				for f in near(z.p, 4.4):
					hit(w, f, .30 * tk, 0)
				for i in 3:
					var a := randf() * TAU
					var d := sqrt(randf()) * 4.
					rain(z.p + Vector3(sin(a) * d, 0, cos(a) * d), c))
			Game.fx.play("ward")
		"tether":
			var f = goal(w, 12.)
			if f and real(w):
				for i in 10:
					after(.5 * i, w, func():
						if is_instance_valid(f) and f.hp > 0 and is_instance_valid(w) and w.dead <= 0 and f.global_position.distance_to(w.position) < 16.:
							hit(w, f, .30, 0)
							aid(w, w, .022 if gw >= 1 else .018, 0.)
							thread(w.position + Vector3.UP * 1.3, f.global_position + Vector3.UP * minf(f.h * .6, 2.), c), f)
			Game.fx.play("whisper")
		"crescent":
			for i in 8:
				after(.5 * i, w, func():
					if is_instance_valid(w) and w.dead <= 0:
						for f in near(w.position, 3.2):
							hit(w, f, .42 * tk, 0)
						for g in w.a.gear:
							if g is Float:
								g.kick = 1.
						Game.fx.warn(0, w.position.x, w.position.z, 3.2, 0, .01, 1, Callable(), c))
		"bloodless":
			var e: int = w.veil if w is Player else 5
			if gw >= 4 and e > 0:
				after(.15, w, func(): Gear.burst(w, w.position, 4., .09 * e, 1))
			aid(w, w, 0., .12 + .02 * e)
			if w is Player:
				w.veil = 0
			Game.fx.play("ward")
		"requiem", "daybreak":
			Game.fx.play("slam")
			Game.fx.play("ward")
			if w is Player:
				Game.I.shake(.5)
			var r: float = m.reach
			Game.fx.warn(0, p.x, p.z, r, 0, .01, 1, Callable(), c)
			Game.fx.burst(p + Vector3.UP * .5, 50, c, 8., 1.2, .16, 1.1, -1)
			for h in friends(w):
				if h.dead > 0 and n == "daybreak":
					raise(w, h)
				else:
					aid(w, h, .22 if n == "requiem" else .45, 0.)
			grace(w, id)
		"mend":
			var b = w
			for h in friends(w):
				if h.dead <= 0 and h.hp / most(h) < b.hp / most(b):
					b = h
			aid(w, b, .34, 0.)
			if b != w:
				thread(up, b.position + Vector3.UP * 1.2, c)
			grace(w, id)
			Game.fx.play("gem")
static func grace(w, id: String):
	if id == "celestia":
		aid(w, w, 0., .08, 5.)
static func raise(w, h):
	if not real(w):
		return
	if w is Player:
		Gear.raised(w)
	if h is Player:
		Game.I.party.stand(.45)
	elif h is Mate:
		h.stand(.45)
	elif h is Ally and h.peer > 0:
		Game.I.party.up.rpc_id(h.peer)
static func shock(w, p: Vector3, r: float, co: float, st: int, c: String):
	if not is_instance_valid(w):
		return
	for f in near(p, r):
		hit(w, f, co, st)
	Game.fx.warn(0, p.x, p.z, r, 0, .01, 1, Callable(), c)
	Game.fx.burst(p + Vector3.UP * .4, 26, c, r * 1.6, .6, .15, .7, 3)
	Game.fx.play("slam")
	if w is Player:
		Game.I.shake(.3)
## Draven steps from one enemy to the next.
static func hunt(w, c: String, tk: float):
	if not is_instance_valid(w) or w.dead > 0:
		return
	var l := near(w.position, 12.)
	if l.is_empty():
		return
	var f = l.pick_random()
	if real(w):
		var a := randf() * TAU
		var q: Vector3 = f.global_position + Vector3(sin(a), 0, cos(a)) * (f.r + 1.3)
		Game.fx.burst(w.position + Vector3.UP, 10, c, 1.4, .4, .14, .5, 0)
		w.position = Walls.push(Vector3(q.x, w.position.y, q.z), .42)
		w.position.y = Game.H(w.position.x, w.position.z)
		w.yaw = atan2(f.global_position.x - w.position.x, f.global_position.z - w.position.z)
		w.reset_physics_interpolation()
		w.inv = maxf(w.inv, .4)
	src = "hunt"
	hit(w, f, .75 * tk, 1)
	src = ""
	Game.fx.burst(f.global_position + Vector3.UP * 1.2, 16, c, 4., .6, .12, .5, 0)
	Game.fx.play("swing", 1.3)
## A shadow of the hero that stays behind for a moment. Enemies look at it first.
static func ghost(w, id: String):
	var g := Actor.new(model(id, int(Game.S.armour)), Color(.25, .15, .4), false)
	Game.I.add_child(g)
	g.position = w.position
	g.rotation.y = w.yaw
	g.scale = Vector3.ONE * size(id)
	g.outline("#9a5aff:1.0")
	g.play("p_guard", 0)
	var tw := g.create_tween()
	tw.tween_interval(2.5 if w is Player and Gear.w(3) else 1.5)
	tw.tween_property(g, "scale", Vector3(.9, .02, .9), .35)
	tw.tween_callback(g.queue_free)
	if w is Player:
		w.veil = 3
	for f in near(w.position, 14.):
		if small(f) and real(w):
			f.set_meta("slow", now + (2.4 if w is Player and Gear.w(3) else 1.4))
# light only
static func rod(a: Vector3, b: Vector3, r: float, c: String, sec: float):
	var m := MeshInstance3D.new()
	var q := CylinderMesh.new()
	q.top_radius = r
	q.bottom_radius = r
	q.height = a.distance_to(b)
	q.radial_segments = 6
	q.rings = 1
	m.mesh = q
	m.material_override = stuff(c)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Game.I.add_child(m)
	var d := (b - a).normalized()
	m.global_transform = Transform3D(Basis(Quaternion(Vector3.UP, d)) if absf(d.y) < .999 else Basis(), (a + b) / 2)
	m.reset_physics_interpolation()
	var tw := m.create_tween()
	tw.tween_property(m, "scale", Vector3(.01, 1, .01), sec)
	tw.tween_callback(m.queue_free)
static func beam(p: Vector3, d: Vector3, l: float, c: String, r: float):
	rod(p + d * .6, p + d * l, r, c, .35)
	for i in range(1, 6):
		Game.fx.burst(p + d * l * i / 6., 6, c, 1.4, .6, .1, .5, 0)
	Game.fx.flash(p + d * 2., 10, c)
static func thread(a: Vector3, b: Vector3, c: String):
	rod(a, b, .02, c, .4)
static func column(p: Vector3, c: String):
	rod(p, p + Vector3.UP * 7., .16, c, .4)
static func rain(p: Vector3, c: String):
	rod(p + Vector3(0, .1, 0), p + Vector3(.5, 3.4, .2), .02, c, .3)
	Game.fx.burst(p + Vector3.UP * .2, 3, c, 1.2, .8, .07, .4, 3)
# --- motion that nobody recorded: drawing a bow ---
static func clips(lib: AnimationLibrary):
	if lib.has_animation("b_shot"):
		return
	var RU := {"L": Vector3(.085, -.255, -.03).normalized(), "R": Vector3(-.085, -.255, -.03).normalized()}
	var RL := {"L": Vector3(.04, -.25, .11).normalized(), "R": Vector3(-.04, -.25, .11).normalized()}
	var arm_ := func(o: Dictionary, s: String, u: Vector3, l: Vector3, chest: Quaternion):
		var q := chest.inverse()
		var a := Quaternion(RU[s], (q * u).normalized())
		o["ua" + s] = a
		o["fa" + s] = a.inverse() * Quaternion(RL[s], (q * l).normalized())
	var key := func(turn: float, draw_: float, up: float) -> Dictionary:
		var hips := Quaternion.from_euler(Vector3(0, -.45 * turn, 0))
		var ch := Quaternion.from_euler(Vector3(.02, -.55 * turn, 0))
		var body := hips * ch
		var o := {"hips": hips, "chest": ch, "head": Quaternion.from_euler(Vector3(0, .92 * turn, 0)), "thL": hips.inverse() * Quaternion.from_euler(Vector3(-.30 * turn, -.1, .10)), "thR": hips.inverse() * Quaternion.from_euler(Vector3(.22 * turn, -.6 * turn, -.12)), "shL": Quaternion.from_euler(Vector3(.22 * turn, 0, 0)), "shR": Quaternion.from_euler(Vector3(.14 * turn, 0, 0))}
		arm_.call(o, "L", Vector3(.10, -1. + up * .96, .12 + up).normalized(), Vector3(.02, -1. + up * 1.02, .4 + up).normalized(), body)
		var rel := Vector3(-.25, -.95, .1)
		var near_ := Vector3(-.30, -.12, .85)
		var back := Vector3(-.72, .02, -.62)
		var u := rel.lerp(near_.lerp(back, draw_), up)
		var l := Vector3(-.1, -.9, .5).lerp(Vector3(.25, .05, .95).lerp(Vector3(.62, .16, .80), draw_), up)
		arm_.call(o, "R", u.normalized(), l.normalized(), body)
		return o
	var a := Animation.new()
	a.length = 1.05
	var keys := [[0., key.call(.35, 0., .15)], [.18, key.call(.85, 0., .85)], [.30, key.call(1., .15, 1.)], [.58, key.call(1., 1., 1.)], [.64, key.call(1., 1.04, 1.)], [.70, key.call(.98, 1.25, .99)], [.85, key.call(.85, .8, .8)], [1.05, key.call(.35, 0., .15)]]
	for b in ["hips", "chest", "head", "uaL", "faL", "uaR", "faR", "thL", "thR", "shL", "shR"]:
		var t := a.add_track(Animation.TYPE_ROTATION_3D)
		a.track_set_path(t, "Skeleton3D:" + b)
		a.track_set_interpolation_type(t, Animation.INTERPOLATION_CUBIC)
		for k in keys:
			a.rotation_track_insert_key(t, k[0], k[1][b])
	lib.add_animation("b_shot", a)
