// The Pathfinder: merges the base game's Scout, Lookout, Cartographer.
// Perks, goal steps and the three origins (the campaign seed picks one). See the README for the rules.
::RR.Followers.Pathfinder <- {
	ID = "follower.rr_pathfinder",
	Name = "The Pathfinder",
	Description = "A guide who knows the land: how to cross it quickly, how to see what moves on it, and where the forgotten places lie.",
	Merges = ["follower.scout", "follower.lookout", "follower.cartographer"],

	// IsBase = the base ability, always learned. Needs = perks that must be learned first. Flavor = the italic line under the name.
	Perks = [
		{ ID = "trailblazer", Name = "Trailblazer", Flavor = "Where there is no path, make one. Then walk it twice.", Needs = [], IsBase = true,
			Description = "The company travels 5% faster on any terrain, and a faint shadow on the world map shows how far it can see." },
		{ ID = "forced_march", Name = "Forced March", Flavor = "Sore feet heal. Late contracts don't.", Needs = ["trailblazer"],
			Description = "The company travels a further 15% faster on any terrain, 20% in total." },
		{ ID = "old_roads", Name = "Old Roads", Flavor = "The old empire's roads are cracked and overgrown, but they still go somewhere.", Needs = ["forced_march", "sure_footed"],
			Description = "The company travels a further 5% faster on any terrain, 25% in total." },
		{ ID = "sure_footed", Name = "Sure-Footed", Flavor = "Every bog has a dry way through, if you know where to step.", Needs = [],
			Description = "No sickness or accidents from the terrain you cross." },
		{ ID = "keen_eyes", Name = "Keen Eyes", Flavor = "Smoke on the horizon, birds scattering from the trees. Nothing hides for long.", Needs = [],
			Description = "Your sight radius on the world map is 25% larger." },
		{ ID = "owl_watch", Name = "Owl Watch", Flavor = "The dark is only dark to those who never learned to look.", Needs = ["keen_eyes"],
			Description = "Night shrinks your sight radius only half as much." },
		{ ID = "tracker", Name = "Tracker", Flavor = "Bent grass, a dropped strap, the depth of a heel. The ground keeps every secret.", Needs = ["keen_eyes"],
			Description = "Footprints reveal more: who left them and how many there were." },
		{ ID = "surveyor", Name = "Surveyor", Flavor = "Lords pay well for a good map, and better for one that shows what's in the hills.", Needs = [],
			Description = "Every location you discover on your own pays 100 to 400 crowns, more the farther it lies from towns. Legendary locations pay double." },
		{ ID = "treasure_hunter", Name = "Treasure Hunter", Flavor = "Glints in the dark, shapes in the barrow. Someone's fortune is waiting to change hands.", Needs = ["surveyor"],
			Description = "The tooltip of a location in sight shows whether a named item waits inside." },
		{ ID = "cartographer", Name = "Cartographer", Flavor = "Ink, vellum and a steady hand. The blank places grow smaller every day.", Needs = ["surveyor"],
			Description = "Locations are spotted from farther away." },
	],

	// 9 steps of 1-2 goals; a step pays 1 perk point once all of its goals are done. Goals count in any order.
	// After = this goal only starts counting once the named goal is done ("10 MORE"). Counting: rr/goals/.
	Steps = [
		[
			{ ID = "discover_any", Text = "Discover 5 locations on your own", Max = 5 },
		],
		[
			{ ID = "beast_wins", Text = "Win 5 battles against beasts", Max = 5 },
		],
		[
			{ ID = "discover_greenskin", Text = "Discover 10 locations belonging to goblins and orcs", Max = 10 },
			{ ID = "discover_nomad", Text = "Discover 5 locations belonging to nomads", Max = 5 },
		],
		[
			{ ID = "landscapes_half", Text = "Win battles in 4 of the 8 landscapes", Max = 4 },
		],
		[
			{ ID = "discover_undead", Text = "Discover 10 locations belonging to the undead", Max = 10 },
			{ ID = "beast_wins_total", Text = "Win 25 battles against beasts in total", Max = 25 },
		],
		[
			{ ID = "discover_greenskin_more", Text = "Discover 10 more locations belonging to orcs and goblins", Max = 10, After = "discover_greenskin" },
			{ ID = "landscapes_all", Text = "Win battles in every landscape", Max = 8 },
		],
		[
			{ ID = "find_ship_wreck", Text = "Find the Curious Ship Wreck", Max = 1 },
			{ ID = "find_ancient_temple", Text = "Find the Ancient Temple", Max = 1 },
		],
		[
			{ ID = "discover_legendary", Text = "Discover 2 other legendary locations", Max = 2 },
			{ ID = "clear_legendary", Text = "Clear 1 legendary location", Max = 1 },
		],
		[
			{ ID = "discover_total", Text = "Discover 50 locations on your own in total", Max = 50 },
		],
	],

	// One chapter per tier: Apprentice (on hire), Journeyman, Expert, Master, Legendary
	Origins = [
		{
			ID = "wren",
			Name = "Wren Ashby",
			Title = "the Finder of the Lost",
			Portrait = "ui/campfire/lookout_01",
			Chapters = [
				{ Title = "The Finder", Text = "Wren was six when the huntsmen of a noble house took her in, and ten when she found her first lost child: a miller's girl, asleep in a badger's den two valleys over. By twenty she was the house's Finder. Runaway heirs, stolen horses, deserters who thought the forest would hide them. Then the lord's own son went missing. She found him. The house said she found him too late, and that she lied about the trail. They struck her name from the rolls. She tracks for sellswords now, and says she has forgotten the rest." },
				{ Title = "Two Sets of Tracks", Text = "Somewhere between the tenth ruin and the eleventh, Wren starts talking. The boy's trail, that winter, was never one trail. There were two sets of tracks: his, light and frightened, and a heavier pair in good boots that walked in his steps to hide them. She wrote it all in her report. The report vanished, and so did her place at the house. \"I wasn't wrong,\" she says to no one in particular. \"I was inconvenient.\"" },
				{ Title = "The Girl Who Finds", Text = "Word of the company's beast hunts travels, and Wren's name travels with it. In a tavern a minstrel sings of 'the girl who finds': badly, but by name. That night a letter finds her instead. The house's old steward writes that the lord is dead, and his brother holds the seat now. The same brother whose men wore good boots." },
				{ Title = "Old Marks", Text = "Among the ruins at the edge of the world, Wren goes very still. Carved into a fallen stone is a mark she has seen once before, on the boots she followed that winter. The new lord's men have been here, digging for something old. \"He's searching for something,\" she says. \"Good. Now I know where he walks.\"" },
				{ Title = "A Name Restored", Text = "With what you found in the deep places, Wren has her proof: the mark, the digging, the boots. She rides out alone and comes back a week later with a herald's writ. Her name is written back on the rolls, the brother's struck off. Noble houses send riders offering her a place. She burns their letters in the campfire. \"A house cheated me once. This company never has.\"" },
			]
		},
		{
			ID = "haldor",
			Name = "Haldor Crowfeather",
			Title = "the Outlaw",
			Portrait = "ui/campfire/scout_01",
			Chapters = [
				{ Title = "Rope or Road", Text = "Haldor grew up in the deep woods with his grandmother, a hedge witch who could call a shrike down from the sky. At sixteen he shot a lord's stag in a hard winter and was given a choice: the rope, or the road as a scout for the lord's army. He chose the road. The army he guided walked into an ambush, and someone had to be blamed. He has been an outlaw since, with a shrike on his shoulder and very little to say." },
				{ Title = "The Old Path", Text = "Ten new places on the map, and Haldor finally says more than three words at the fire. His grandmother told him of the Old Path: places where the first trees stood and the world was thin. Before she died she made him promise to find them and leave her token there, a knot of hair and feather. \"Thought they were stories,\" he mutters. \"Then I saw your maps.\"" },
				{ Title = "What the Beasts Know", Text = "After the beast hunts, Haldor spends nights reading tracks in the mud of the camp, though nothing has passed. The beasts, he says, walk toward the old places the way water runs downhill. The shrike seems to agree. At least it no longer leaves his shoulder when the brothers come near." },
				{ Title = "Where the World Is Thin", Text = "When the company finds a place out of legend, Haldor kneels and laughs until he chokes. It is exactly as she told it: the stones, the silence, the smell of rain that never falls. \"She wasn't mad,\" he says. \"She was just early.\" He keeps the token in his fist. Not here, he says. Not yet." },
				{ Title = "The Promise Kept", Text = "Deep in the cleared legendary place, Haldor ties his grandmother's token to the oldest branch he can find. The shrike watches, then flies off and doesn't come back. Haldor watches it go for a long time. \"Thought I'd want to go with it,\" he says at last, and turns back toward the wagons. Nobody who rides with you has called him an outlaw since." },
			]
		},
		{
			ID = "aldric",
			Name = "Master Aldric Venn",
			Title = "the Mapmaker",
			Portrait = "ui/campfire/cartographer_01",
			Chapters = [
				{ Title = "The Laughing Court", Text = "Master Aldric spent forty years drawing one map: every road, ford and village of the realm, true to the last mile. His apprentice presented it to the court under his own name. When Aldric protested, the court laughed at the shaking old man with ink on his sleeves. He packed his quills that night. Sellswords go where no court surveyor dares, he reasons, so a sellsword company is where a new map begins." },
				{ Title = "A Second Map", Text = "The new map grows faster than the first. Aldric spreads it out at the fire and shows where his old one was wrong: a river bent the other way, a village that was only ever ash. He does not mention the apprentice. When a brother asks, he only says: \"My son was always quicker with his hands than his heart.\"" },
				{ Title = "The Bestiary", Text = "In the margins, beasts appear. Aldric sketches each thing the company kills, with notes in a cramped hand: weak at the throat, hates fire, travels in threes. The brothers have started bringing him teeth and claws to draw. \"A map tells you where,\" he says. \"This tells you what. A good map needs both.\"" },
				{ Title = "Here Be Nothing", Text = "Two places now sit on the map where his old one said only: here be nothing. Aldric stares at them for a long time. His son's map, copied from his, is wrong in the same places, and the court paid a fortune for it. For the first time since you met him, the old man smiles." },
				{ Title = "The Company's Map", Text = "The map is finished, or as finished as maps ever are. Aldric makes a fair copy and sends it to the court under the company's name instead of his own. A second copy goes to his son, with a letter you aren't allowed to read. \"I'm too old for another forty years of drawing,\" he says. \"But I'll draw whatever you lot stumble into next.\"" },
			]
		},
	]
};
