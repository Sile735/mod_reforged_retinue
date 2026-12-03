// The Warden: merges the base game's Cook, Surgeon, Drill Sergeant.
// Perks, goal steps and the three origins (the campaign seed picks one). See the README for the rules.
::RR.Followers.Warden <- {
	ID = "follower.rr_warden",
	Name = "The Warden",
	Description = "Keeps the men fed, patched up and drilled, and in a mood to keep fighting.",
	Merges = ["follower.cook", "follower.surgeon", "follower.drill_sergeant"],

	// IsBase = the base ability, always learned. Needs = perks that must be learned first. Flavor = the italic line under the name.
	Perks = [
		{ ID = "hearty_meals", Name = "Hearty Meals", Flavor = "A full belly fights better than an empty one.", Needs = [], IsBase = true,
			Description = "Provisions last 2 days longer." },
		{ ID = "field_rations", Name = "Field Rations", Flavor = "Boil the water, salt the meat, and never eat what the ratcatcher brings.", Needs = ["hearty_meals"],
			Description = "Fewer sickness and food-poisoning events." },
		{ ID = "field_dressing", Name = "Field Dressing", Flavor = "Clean the wound, bind it tight, and pray it doesn't fester.", Needs = [],
			Description = "Hitpoints heal 33% faster." },
		{ ID = "bandage_kits", Name = "Bandage Kits", Flavor = "Linen, needle and thread, and a steady hand by the fire.", Needs = ["field_dressing"],
			Description = "Treating injuries uses 25% fewer medical supplies. While camped, one injury is treated every 2 hours." },
		{ ID = "chirurgeon", Name = "Chirurgeon", Flavor = "Hold him down. This will hurt, but it's the only way.", Needs = ["field_dressing"],
			Description = "Injuries heal a day sooner." },
		{ ID = "not_today", Name = "Not Today", Flavor = "Death came, and the Warden turned it away.", Needs = ["chirurgeon"],
			Description = "Men without a permanent injury are sure to survive an otherwise fatal blow." },
		{ ID = "drillmaster", Name = "Drillmaster", Flavor = "Again! Until you can do it in your sleep!", Needs = [],
			Description = "Your men gain 40% more experience at level 1, 4% less at each further level." },
		{ ID = "idle_hands", Name = "Idle Hands", Flavor = "Sharpen your blade, mend your boots. There's always work for those who wait.", Needs = [],
			Description = "Men in reserve never lose mood from sitting out battles." },
		{ ID = "grief_counsel", Name = "Grief Counsel", Flavor = "Raise a cup to the fallen, then march on.", Needs = ["idle_hands"],
			Description = "Mood lost when a brother dies is halved." },
		{ ID = "camp_kitchen", Name = "Camp Kitchen", Flavor = "Smoke rises from the cookfire, and the smell of salted meat fills the camp.", Needs = ["hearty_meals"],
			Description = "While camped, every 2 hours a stack of grain is baked into bread and a stack of strange meat is salted into cured meat." },
	],

	// 9 steps of 1-2 goals; a step pays 1 perk point once all of its goals are done. Goals count in any order.
	Steps = [
		[
			{ ID = "buy_food_kinds", Text = "Buy 10 different kinds of food", Max = 10 },
		],
		[
			{ ID = "temple_treatments", Text = "Treat 10 injuries at a temple", Max = 10 },
		],
		[
			{ ID = "win_battles", Text = "Win 20 battles", Max = 20 },
		],
		[
			{ ID = "raise_level_6", Text = "Raise 4 men to level 6", Max = 4 },
			{ ID = "training_hall", Text = "Pay 3,000 crowns at the training hall", Max = 3000 },
		],
		[
			{ ID = "bandages_used", Text = "Use 25 bandages in battle", Max = 25 },
			{ ID = "confident_start", Text = "Enter a battle with every man at Confident morale", Max = 1 },
		],
		[
			{ ID = "level_11_four", Text = "Reach level 11 with 4 men", Max = 4 },
			{ ID = "weapon_masteries", Text = "Have 12 men with a weapon mastery perk", Max = 12 },
		],
		[
			{ ID = "flawless_streak", Text = "Win 10 battles in a row without losing a man or taking an injury", Max = 10 },
		],
		[
			{ ID = "level_11_twelve", Text = "Reach level 11 with 12 men", Max = 12 },
			{ ID = "win_battles_100", Text = "Win 100 battles", Max = 100 },
		],
		[
			{ ID = "camp_hours", Text = "Spend 20 hours camping", Max = 20 },
		],
	],

	// One chapter per tier: Apprentice (on hire), Journeyman, Expert, Master, Legendary
	Origins = [
		{
			ID = "hilde",
			Name = "Hilde Kessel",
			Title = "the Camp Cook",
			Portrait = "ui/campfire/cook_01",
			Chapters = [
				{ Title = "The Burned Inn", Text = "Hilde ran an inn on a busy road until a passing army took everything in her larder and burned the rest. She followed that army for a month, feeding it out of a borrowed pot, because, as she says, a hungry soldier is a dangerous one. When the army marched off she stayed with the next company that paid her. That was yours. \"Feed men well,\" she says, \"and they'll do the rest.\"" },
				{ Title = "Every Market", Text = "Hilde haunts every market the company passes, looking for something new: smoked fish, dried fruit, strange southern spices. The brothers complain about the variety until they taste it. Their mood lifts; their wounds close faster. \"Bread and beer keep a man alive,\" she says. \"Good food makes him want to stay that way.\"" },
				{ Title = "The Hospital Kitchen", Text = "After a hard battle Hilde moves her pot next to the wounded, and broth goes into every man who can swallow. She sits with the dying and talks to them about their mothers' cooking. \"I can't stitch a wound,\" she says. \"But I can make sure a man has something warm in his belly while someone else does.\"" },
				{ Title = "The Army Returns", Text = "You meet the army that burned her inn, ragged and half-starved after a long campaign. Their quartermaster begs to buy food. Hilde stares at them for a long time, then ladles out bowls for every man. \"I don't feed armies for their lords,\" she says afterwards. \"I feed them because I know what hunger does.\"" },
				{ Title = "The Feast", Text = "When the great crisis is over, Hilde cooks for three days straight. Every brother eats until he can't move, and some cry, and nobody pretends they didn't. She sits down at the end with her own bowl, the first time anyone has seen her eat. \"There,\" she says. \"That's what we were fighting for. A good meal and the people to share it with.\"" },
			]
		},
		{
			ID = "hakim",
			Name = "Hakim Nasser",
			Title = "the Barber-Surgeon",
			Portrait = "ui/campfire/surgeon_01",
			Chapters = [
				{ Title = "The Forbidden Lessons", Text = "Hakim studied medicine in the great southern academies, and learned more than they wanted to teach: he opened the dead to see how the living were made. When the academy found out, it cast him out. Northern sellswords care less about how he learned, and a great deal about whether he can keep them alive. \"In the south, I was a heretic,\" he says. \"Here, I am a miracle. It is the same knife.\"" },
				{ Title = "Trust", Text = "The brothers watch him at first like a stranger with a blade, which he is. Then a man everyone thought was dead walks again in a week, and another keeps a leg that should have come off. They start calling him the Hakim, and they mean it as a title. He pretends not to notice that they cross themselves when he passes." },
				{ Title = "The Book", Text = "Hakim writes at night, in a large book with careful drawings: wounds, how they were made, what healed them and what didn't. A brother looks over his shoulder and sees his own scar in the book. \"You are teaching me,\" Hakim says. \"Every man who bleeds teaches me something. I only ask that you not do it on purpose.\"" },
				{ Title = "The Academy's Letter", Text = "A letter arrives from the south. The academy has heard of a foreign surgeon in the north who saves men they would have lost, and they wish to know his methods. Hakim reads it aloud at the fire and laughs until he wheezes. \"They cast me out for these methods,\" he says. \"Now they want them by letter.\"" },
				{ Title = "Nobody Left Behind", Text = "The company comes home from battle after battle with every man alive, and the book is nearly full. Hakim sends a copy south, not to the academy, but to a young physician who wrote to him in secret. \"Let him be the heretic now,\" he says. \"It is a good thing to be, if you are right.\"" },
			]
		},
		{
			ID = "ottokar",
			Name = "Sergeant Ottokar Rand",
			Title = "the Drillmaster",
			Portrait = "ui/campfire/drill_01",
			Chapters = [
				{ Title = "Too Fast", Text = "Ottokar trained a company of green recruits for a lord who wanted them ready in two weeks. He did as he was told. The company was wiped out in its first battle, and Ottokar survived under a pile of the boys he had trained. He has never trained anyone fast since. \"I'll make you ready,\" he tells the new brothers, chewing on a joint of meat. \"When you're ready. Not a day sooner.\"" },
				{ Title = "The Hard Way", Text = "The drills are long, dull and brutal: shields up, step, again, again. The young brothers hate him. Then they fight their first real battle in a tight line and walk away from it, all of them, and suddenly the drills don't seem so stupid. Ottokar grunts when they thank him. \"Don't thank me. Do it again tomorrow.\"" },
				{ Title = "Graves", Text = "Ottokar keeps count of the graves the company digs. Not the enemy's, his own men's. He scratches the number into the hilt of his sword. When a brother asks why, he shows the old notches below: forty of them, from the first company. \"I'll stop counting,\" he says, \"when this number stays the same for a year.\"" },
				{ Title = "His Old Recruits", Text = "You meet a company of sellswords on the road, and their captain walks over and salutes Ottokar. He was one of the boys in the first company, one of the very few who survived. \"You taught us too fast,\" the captain says. \"But you taught us something.\" Ottokar doesn't say anything. He just nods, for a long time." },
				{ Title = "Twelve Veterans", Text = "The company's battle line is all veterans now, every man of them scarred and steady and alive. Ottokar watches them drill the recruits without being asked, the same way he taught them: slowly. That night he takes out his sword, looks at the notches for a long while, and puts it away without adding one. \"A year,\" he says. \"No new ones. I can stop counting now.\"" },
			]
		},
	]
};
