// The Marshal (internal ID follower.rr_steward, kept so saves keep working): merges the base game's Recruiter, Paymaster, Bounty Hunter.
// Perks, goal steps and the three origins (the campaign seed picks one). See the README for the rules.
::RR.Followers.Steward <- {
	ID = "follower.rr_steward",
	Name = "The Marshal",
	Description = "Musters the men, keeps their pay honest and hunts the heads that carry a price.",
	Merges = ["follower.recruiter", "follower.paymaster", "follower.bounty_hunter"],

	// IsBase = the base ability, always learned. Needs = perks that must be learned first. Flavor = the italic line under the name.
	Perks = [
		{ ID = "word_of_mouth", Name = "Word of Mouth", Flavor = "Every tavern hears about the company that pays on time.", Needs = [], IsBase = true,
			Description = "One more recruit is available in every settlement." },
		{ ID = "recruiting_drive", Name = "Recruiting Drive", Flavor = "Drums in the square, coin on the table, and a line of farm boys by noon.", Needs = ["word_of_mouth"],
			Description = "One to three more recruits are available in every settlement, two to four in total." },
		{ ID = "word_gets_around", Name = "Word Gets Around", Flavor = "Coin talks, and fighting men listen.", Needs = ["word_of_mouth"],
			Description = "Fighting men seek you out twice as often, and every town offers at least one." },
		{ ID = "good_eye", Name = "Good Eye", Flavor = "A firm handshake tells you more than a long story.", Needs = [],
			Description = "Hiring costs 10% less and tryouts 50% less." },
		{ ID = "eye_for_talent", Name = "Eye for Talent", Flavor = "Watch how a man holds a borrowed sword, and you'll know what he'll become.", Needs = ["good_eye"],
			Description = "A tryout also reveals a recruit's talents." },
		{ ID = "tight_purse", Name = "Tight Purse", Flavor = "Every crown is counted twice, and the men know better than to ask for a third count.", Needs = [],
			Description = "Daily wages are 15% lower." },
		{ ID = "loyal_coin", Name = "Loyal Coin", Flavor = "Paid in full, paid on time. Few men walk away from that.", Needs = ["tight_purse"],
			Description = "Men are half as likely to desert and never demand more pay in events." },
		{ ID = "bounty_board", Name = "Bounty Board", Flavor = "Every famous head has a price. The Marshal knows them all.", Needs = [],
			Description = "Every champion slain pays a bounty in crowns." },
		{ ID = "big_game", Name = "Big Game", Flavor = "Let it be known the company is looking. The proud ones always come.", Needs = ["bounty_board"],
			Description = "Champions appear much more often." },
		{ ID = "freed_captives", Name = "Freed Captives", Flavor = "Cut the ropes, open the cage, and a debt is born.", Needs = ["bounty_board"],
			Description = "Clearing a camp sometimes frees a prisoner who offers to join the company for a small price." },
	],

	// 9 steps of 1-2 goals; a step pays 1 perk point once all of its goals are done. Goals count in any order.
	Steps = [
		[
			{ ID = "hire_men", Text = "Hire 6 men", Max = 6 },
		],
		[
			{ ID = "pay_wages", Text = "Pay 2,000 crowns in wages", Max = 2000 },
		],
		[
			{ ID = "slay_champions", Text = "Slay 2 champions", Max = 2 },
		],
		[
			{ ID = "clear_brigand_camps", Text = "Clear 5 locations belonging to brigands", Max = 5 },
		],
		[
			{ ID = "raise_hires", Text = "Raise 3 men hired while the Marshal serves to level 5", Max = 3 },
			{ ID = "roster_16", Text = "Have 16 men in the company", Max = 16 },
		],
		[
			{ ID = "clear_undead", Text = "Clear 10 locations belonging to the undead", Max = 10 },
			{ ID = "clear_barrowkin", Text = "Clear 5 Barrowkin locations", Max = 5 },
		],
		[
			{ ID = "clear_greenskin", Text = "Clear 10 locations belonging to orcs and goblins", Max = 10 },
			{ ID = "slay_champions_more", Text = "Slay 5 more champions", Max = 5, After = "slay_champions" },
		],
		[
			{ ID = "hire_level_11", Text = "A man hired while the Marshal serves reaches level 11", Max = 1 },
			{ ID = "pay_wages_total", Text = "Pay 10,000 crowns in wages in total", Max = 10000 },
		],
		[
			{ ID = "clear_barbarian_nomad", Text = "Clear 10 locations belonging to barbarians or nomads", Max = 10 },
		],
	],

	// One chapter per tier: Apprentice (on hire), Journeyman, Expert, Master, Legendary
	Origins = [
		{
			ID = "konrad",
			Name = "Konrad Hale",
			Title = "the Smiling Recruiter",
			Portrait = "ui/campfire/recruiter_01",
			Chapters = [
				{ Title = "Silver and Promises", Text = "Konrad once filled a lord's levy with farm boys. He had the smile for it, and a purse of silver, and a story about glory and a full belly. Forty boys marched behind the lord's banner that spring. Six came home. Konrad still has the smile, but he tells a different story now: the pay, the food, the odds, all of it true. \"A man who signs knowing the worst,\" he says, \"is a man who stays.\"" },
				{ Title = "The Widow at the Gate", Text = "A woman waits at the gate of the last town you visited, and Konrad goes pale when he sees her. Her eldest was one of the forty. She has a younger son now, and the boy wants to sign. Konrad tries to send him home. The boy signs with you anyway. Konrad says nothing for two days, then starts teaching the lad to keep his shield up." },
				{ Title = "Names in the Book", Text = "Konrad keeps a book now. Every man the company hires goes in it, with the name of his village and who to write to if it comes to that. He reads it some nights by the fire. \"The lord never knew their names,\" he says. \"Didn't need to. I knew them, and I sold them anyway. Not again.\"" },
				{ Title = "The Boy Who Stayed", Text = "The widow's son is a veteran now, scarred and steady, and the younger recruits follow him without being told. Konrad watches him drill them and finally laughs, really laughs, for the first time since you've known him. \"Look at that. One of mine, still standing.\" He crosses the boy's name off the list of letters he dreads writing." },
				{ Title = "The Honest Banner", Text = "Recruits seek the company out now, from towns you've never visited. They've heard that this captain pays what he promises and that his recruiter tells you exactly how you might die. Konrad sends a letter to the widow, the first he's written that isn't bad news. \"Tell her,\" he says to the messenger, \"that he's the best man in the company. Tell her I said so.\"" },
			]
		},
		{
			ID = "ebbo",
			Name = "Ebbo Fennick",
			Title = "the Ledger-Keeper",
			Portrait = "ui/campfire/paymaster_01",
			Chapters = [
				{ Title = "The Honest Clerk", Text = "For thirty years Ebbo kept the books of a merchant guild, and for twenty-nine of them he didn't look too closely. In the thirtieth he did. He told a magistrate what he found, and the guild burned his house down while the magistrate was still thanking him. Now he keeps the company's purse. \"Sellswords are honest thieves,\" he says. \"You can always see the knife.\"" },
				{ Title = "Coin on the Nail", Text = "Ebbo has one rule: every man is paid on the day, to the crown, before the captain takes a single coin. The men laughed at first. They've stopped laughing. Desertions dry up, and grumbling turns into dice games. \"A man who trusts his pay,\" Ebbo says, counting, \"will trust the man beside him. It costs less than you'd think.\"" },
				{ Title = "The Dead Men's Column", Text = "The ledger has a column nobody asked for: the pay owed to men who died, and where their families live. Ebbo sends the money on, every crown of it, with a note in his careful hand. A brother catches him at it and asks why. \"Because the guild never did,\" the old man says, and closes the book." },
				{ Title = "The Guild Comes Calling", Text = "A rider from his old guild finds the camp with an offer: come back, keep the books, all forgiven. Ebbo reads the letter twice. Then he asks the rider how much the guild pays its men, and whether they're paid on the day. The rider doesn't know. Ebbo hands the letter back. \"Then you can't afford me.\"" },
				{ Title = "The Chronicle", Text = "Somewhere along the way the ledger became more than a ledger. Every battle, every hire, every death and every crown is written in it, in the same careful hand. The brothers ask Ebbo to read from it at the fire, the way other companies have songs. \"It's only numbers,\" he protests. They make him read anyway. He reads until the fire burns down." },
			]
		},
		{
			ID = "ulfric",
			Name = "Ulfric Brand",
			Title = "the Bounty Man",
			Portrait = "ui/campfire/bounty_hunter_01",
			Chapters = [
				{ Title = "The Paper", Text = "Ulfric has hunted men for coin since he was old enough to carry a crossbow, and he's good at it. He keeps one wanted paper apart from the rest, folded so many times the ink has worn through. He won't say whose face is on it. \"Every bounty man has one he didn't collect,\" he says. \"Mine's a long story and you're not paying for it.\"" },
				{ Title = "Big Game", Text = "The company starts hunting the champions of the wild, the ones that come with a price on their heads, and Ulfric comes alive. He talks tactics for hours: where they sleep, how they fight, what they're worth. A brother asks him why he cares so much about coin. \"I don't,\" Ulfric says. \"I care about finishing things.\"" },
				{ Title = "A Brother's Face", Text = "The paper falls out of his coat one night, and a brother picks it up before Ulfric can. The face on it could be Ulfric's own, younger and thinner. \"My brother,\" Ulfric says, taking it back. \"Killed a reeve. I let him go once, years ago. Swore I'd bring him in if I ever saw him again.\" He hasn't seen him since. He looks at every champion's face anyway." },
				{ Title = "Among the Camps", Text = "In a camp you cleared, Ulfric finds a gambling chit with his family's mark scratched into it. His brother rode with this band, or with one like it, and not long ago. Ulfric is quiet for a day. Then he starts asking after every camp in the region, and he stops looking at the champions' faces quite so hard." },
				{ Title = "The Last Bounty", Text = "It ends at a fire in the wilds: two old men who look alike, and no crossbows. Ulfric comes back alone at dawn with no prisoner and no head. That night he burns the paper. \"There's no bounty on him anymore,\" he says. \"The reeve's family took my coin instead.\" He seems lighter than you've ever seen him. \"Turns out I can finish things without killing them.\"" },
			]
		},
	]
};
