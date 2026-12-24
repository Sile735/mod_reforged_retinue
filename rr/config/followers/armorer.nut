// The Armorer: merges the base game's Blacksmith, Scavenger, Quartermaster.
// Perks, goal steps and the three origins (the campaign seed picks one). See the README for the rules.
::RR.Followers.Armorer <- {
	ID = "follower.rr_armorer",
	Name = "The Armorer",
	Description = "Mends what battle breaks, salvages what the enemy leaves behind and keeps the wagons stocked.",
	Merges = ["follower.blacksmith", "follower.scavenger", "follower.quartermaster"],

	// IsBase = the base ability, always learned. Needs = perks that must be learned first. Flavor = the italic line under the name.
	Perks = [
		{ ID = "hammer_and_anvil", Name = "Hammer and Anvil", Flavor = "The ring of the hammer never stops while the company rests.", Needs = [], IsBase = true,
			Description = "Repairs are 33% faster." },
		{ ID = "mending_the_fallen", Name = "Mending the Fallen", Flavor = "Torn mail, split shields, dented helms. Nothing is beyond saving.", Needs = ["hammer_and_anvil"],
			Description = "Your men's gear is never lost: when a man falls, his armor, helmet, shield and weapon are always left behind, and a shield broken in battle can be picked up and mended afterwards." },
		{ ID = "spare_parts", Name = "Spare Parts", Flavor = "Every rivet saved is a rivet you won't have to buy.", Needs = ["hammer_and_anvil"],
			Description = "Repairs use 20% fewer tools." },
		{ ID = "field_salvage", Name = "Field Salvage", Flavor = "What the enemy wore yesterday patches your armor today.", Needs = [],
			Description = "Recover tools from every armor you destroy in battle." },
		{ ID = "hardened_steel", Name = "Hardened Steel", Flavor = "Well-tempered steel holds its edge, blow after blow.", Needs = ["field_salvage"],
			Description = "Your men's weapons lose 1 less durability when attacking: 2 instead of 3 for a melee hit, 1 instead of 2 for a shot or throw." },
		{ ID = "arrow_gathering", Name = "Arrow Gathering", Flavor = "Pull them from the dead, straighten the shafts, sharpen the heads.", Needs = [],
			Description = "Recover part of the ammunition used in battle." },
		{ ID = "packed_stores", Name = "Packed Stores", Flavor = "Pack it tight, strap it down, and there's always room for more.", Needs = [],
			Description = "Carry 100 more medical supplies and 100 more tools." },
		{ ID = "ammo_wagon", Name = "Ammo Wagon", Flavor = "Bolts, arrows, javelins, stacked to the canvas.", Needs = ["packed_stores"],
			Description = "Carry 200 more ammunition." },
		{ ID = "fair_appraisal", Name = "Fair Appraisal", Flavor = "A dent is just a dent, and the Armorer won't let a merchant forget it.", Needs = [],
			Description = "Damaged items sell as if 20% more of them were intact, up to full value." },
		{ ID = "net_mender", Name = "Net Mender", Flavor = "A good net is worth more than the beast it caught.", Needs = ["arrow_gathering"],
			Description = "Reinforced nets come back: when an enemy caught in one dies, the net is left behind to be picked up." },
	],

	// 9 steps of 1-2 goals; a step pays 1 perk point once all of its goals are done. Goals count in any order.
	Steps = [
		[
			{ ID = "smith_repairs", Text = "Have 5 items repaired at a town's smith", Max = 5 },
		],
		[
			{ ID = "armor_destroyed", Text = "Destroy 2,000 points of enemy armor", Max = 2000 },
		],
		[
			{ ID = "escort_caravans", Text = "Complete 3 caravan escort contracts", Max = 3 },
		],
		[
			{ ID = "ammo_used", Text = "Use 300 ammunition in battle", Max = 300 },
			{ ID = "tools_bought", Text = "Spend 3,000 crowns on tools", Max = 3000 },
		],
		[
			{ ID = "armor_destroyed_10k", Text = "Destroy 10,000 points of enemy armor in total", Max = 10000 },
			{ ID = "own_legendary", Text = "Own a legendary item", Max = 1 },
		],
		[
			{ ID = "armor_looted", Text = "Take 30 pieces of armor and helmets from fallen enemies", Max = 30 },
			{ ID = "tools_bought_total", Text = "Spend 10,000 crowns on tools in total", Max = 10000 },
		],
		[
			{ ID = "shields_destroyed", Text = "Destroy 25 enemy shields", Max = 25 },
			{ ID = "own_named", Text = "Own 3 named armors, helmets or shields", Max = 3 },
		],
		[
			{ ID = "own_heavy_armor", Text = "Own 5 body armors with 250 or more durability", Max = 5 },
			{ ID = "armor_destroyed_25k", Text = "Destroy 25,000 points of enemy armor in total", Max = 25000 },
		],
		[
			{ ID = "tools_repairing", Text = "Use 500 tools repairing gear", Max = 500 },
		],
	],

	// One chapter per tier: Apprentice (on hire), Journeyman, Expert, Master, Legendary
	Origins = [
		{
			ID = "gerold",
			Name = "Gerold Stahl",
			Title = "the Disgraced Smith",
			Portrait = "ui/campfire/blacksmith_01",
			Chapters = [
				{ Title = "The Masterpiece", Text = "Gerold's masterwork was a harness of plate for a young lord, fit for a king. In its first battle a rivet gave way under a mace, then another, and the lord died in it. The smiths' guild stripped Gerold of his mark. He swears on his father's anvil that the rivets he set would never have failed. Now he mends armor for sellswords, and he checks every rivet twice." },
				{ Title = "Other Men's Work", Text = "Gerold studies the armor the company strips from fallen enemies the way other men study scripture. He has opinions about every buckle. \"Lazy,\" he mutters over a mail shirt. \"Cheap,\" over a helmet. Then one evening he holds up a breastplate in silence. Someone has filed the heads of its rivets half through, so neatly you'd never see it." },
				{ Title = "The Same Hand", Text = "He finds it again on a second piece, and a third: filed rivets, always the same careful work. The armor all came from one workshop, the shop of the man who took Gerold's place in the guild. \"He did it to mine,\" Gerold says, very quietly. \"And he's still doing it to men who trust him.\"" },
				{ Title = "Fine Steel", Text = "The company's stash fills with famous gear, named and storied, and Gerold handles every piece like an old friend. He knows who forged most of them, and some of the smiths were his teachers. \"This is what the craft is for,\" he says, polishing a dent from a lord's old helm. \"Not guild marks. Not prizes. Men walking home.\"" },
				{ Title = "A Mark Restored", Text = "Gerold sends the filed rivets to the guild with a letter, and the guild sends men to look. A month later a rider brings him a small iron stamp: his mark, returned. He weighs it in his hand, then sets it aside. \"They can have their guild,\" he says. \"I'll put my mark on this company's armor, and every man who wears it will know it holds.\"" },
			]
		},
		{
			ID = "pip",
			Name = "Pip",
			Title = "the Field Rat",
			Portrait = "ui/campfire/scavenger_01",
			Chapters = [
				{ Title = "After the Battle", Text = "Pip doesn't know how old he is or where he was born. He knows how to strip a corpse before the crows come, how to tell good steel from bad by its ring, and how to run when the camp followers fight over the spoils. He followed the company after a battle and wouldn't leave. Somebody gave him an apple, and that was that." },
				{ Title = "Worth Keeping", Text = "It turns out the boy can sort a battlefield's leavings faster than three brothers together, and he never misses a usable buckle or a broken arrow worth fletching again. The men stop calling him \"the rat\" and start calling him Pip. He pretends not to notice, but he's started washing his face." },
				{ Title = "A Trade", Text = "The company's smith puts a hammer in Pip's hand and shows him how to close a mail ring. He's clumsy for a week and then he isn't. \"Never had anything that was mine to learn,\" he says, turning a repaired helmet in the firelight. He sleeps by the armor wagon now, like a dog guarding its bone." },
				{ Title = "A Name", Text = "A brother asks Pip his family name for the company roll. He doesn't have one. The men argue about it for an evening, and in the end they write him down as Pip of the company, which they all agree is better than any village. Pip goes red and leaves the fire. Later you hear him practicing saying it." },
				{ Title = "The Oldest Helm", Text = "Pip keeps a battered old helmet on a peg in the armor wagon, the first piece he ever mended on his own. Every veteran in the company has worn it at some point, and every one of them came home. The recruits touch it for luck before a fight. \"It's only a helmet,\" Pip says. He has never let anyone sell it." },
			]
		},
		{
			ID = "jorund",
			Name = "Jorund Pell",
			Title = "the Quartermaster",
			Portrait = "ui/campfire/quartermaster_01",
			Chapters = [
				{ Title = "The Empty Wagons", Text = "Jorund was quartermaster to a lord's army during a long siege. One night bandits took the supply wagons, every one, and the army starved in its trenches until the siege broke. Jorund was blamed. He counts everything now, twice: the arrows, the tools, the bandages, the bread. \"You'll find me tedious,\" he says. \"Everyone does, until the wagons are full and theirs are empty.\"" },
				{ Title = "The Count", Text = "He runs the stores like a temple. Nothing comes in or goes out without a mark in his book, and he knows to the arrow what the company can fight with tomorrow. The brothers grumble about it. Then a long march leaves another company you meet half-starved while yours eats every night, and the grumbling stops." },
				{ Title = "Caravan Duty", Text = "Escorting caravans does something to Jorund. He rides beside the wagons with his hand on his sword, watching the treeline like a hawk, and he sleeps less than the sentries. When the first caravan reaches its town untouched, he sits down on the tailboard and doesn't move for an hour. \"Twelve wagons,\" he says. \"All twelve.\"" },
				{ Title = "The Ledger of the Siege", Text = "He finally shows you the old ledger, the one from the siege. Every page balances except the last, where the wagons were taken. Someone inside the camp told the bandits where they were; Jorund always knew it, and could never prove it. \"I've stopped needing to,\" he says. \"I know whose wagons arrive now.\"" },
				{ Title = "Nothing Missing", Text = "Years of marches, and the company has never once gone short of arrows, tools or bread. Jorund draws a line under the last page of his newest ledger and writes one word: complete. Then he takes out the old siege ledger and, very carefully, writes the same word under its last page. \"Close enough,\" he says. \"It balances now.\"" },
			]
		},
	]
};
