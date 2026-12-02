// The Herald: merges the base game's Agent, Negotiator, Minstrel.
// Perks, goal steps and the three origins (the campaign seed picks one). See the README for the rules.
::RR.Followers.Herald <- {
	ID = "follower.rr_herald",
	Name = "The Herald",
	Description = "Speaks for the company: to employers, to noble houses, and to every tavern that will listen.",
	Merges = ["follower.agent", "follower.negotiator", "follower.minstrel"],

	// IsBase = the base ability, always learned. Needs = perks that must be learned first.
	Perks = [
		{ ID = "songs_of_valor", Name = "Songs of Valor", Needs = [], IsBase = true,
			Description = "The company earns 5% more renown." },
		{ ID = "famed_company", Name = "Famed Company", Needs = ["songs_of_valor"],
			Description = "The company earns a further 10% more renown, 15% in total." },
		{ ID = "town_crier", Name = "Town Crier", Needs = ["songs_of_valor"],
			Description = "Contracts pay 5% more." },
		{ ID = "sung_deeds", Name = "Sung Deeds", Needs = ["famed_company"],
			Description = "Renown lost from failed contracts and retreats is halved." },
		{ ID = "loose_tongues", Name = "Loose Tongues", Needs = [],
			Description = "Tavern rumors are more likely to be useful." },
		{ ID = "informants", Name = "Informants", Needs = ["loose_tongues"],
			Description = "Settlement tooltips show available contracts and situations, wherever you are." },
		{ ID = "silver_tongue", Name = "Silver Tongue", Needs = [],
			Description = "More rounds of contract negotiation, with no hit to relations." },
		{ ID = "diplomat", Name = "Diplomat", Needs = ["silver_tongue"],
			Description = "Good relations decay slower and bad relations recover faster." },
		{ ID = "letters_of_introduction", Name = "Letters of Introduction", Needs = ["silver_tongue"],
			Description = "Factions you meet for the first time start with better relations." },
	],

	// 8 steps of 1-2 goals; a step pays 1 perk point once all of its goals are done. Goals count in any order.
	Steps = [
		[
			{ ID = "visit_settlements", Text = "Visit 12 settlements", Max = 12 },
		],
		[
			{ ID = "contracts", Text = "Complete 10 contracts", Max = 10 },
		],
		[
			{ ID = "renown_500", Text = "Gain 500 renown", Max = 500 },
			{ ID = "tavern_rumors", Text = "Pay 1,000 crowns in tavern rumors", Max = 1000 },
		],
		[
			{ ID = "noble_contracts", Text = "Complete 10 noble house contracts", Max = 10 },
		],
		[
			{ ID = "very_friendly", Text = "Reach Very Friendly with a noble house or city state", Max = 1 },
			{ ID = "slave_uprisings", Text = "Quell 5 slave uprisings in the south", Max = 5 },
		],
		[
			{ ID = "every_house", Text = "Complete a contract for every noble house", Max = 3 },
			{ ID = "visit_all", Text = "Visit every settlement", Max = 1 },
		],
		[
			{ ID = "allied", Text = "Become allied with a noble house or city state", Max = 1 },
			{ ID = "renown_2500", Text = "Gain 2,500 renown in total", Max = 2500 },
		],
		[
			{ ID = "win_crisis", Text = "Win a late-game crisis", Max = 1 },
		],
	],

	// One chapter per tier: Apprentice (on hire), Journeyman, Expert, Master, Legendary
	Origins = [
		{
			ID = "saida",
			Name = "Saida al-Rimal",
			Title = "the Whisperer",
			Portrait = "ui/campfire/agent_01",
			Chapters = [
				{ Title = "The Fallen Vizier", Text = "Saida carried secrets for a vizier in the south: who owed whom, who slept where, who would turn for gold. When the vizier fell, everyone who knew his secrets was hunted, and she ran north with nothing but a fan and a very good memory. She sells what she knows to the company now, a little at a time. \"Information is like water in the desert,\" she says. \"Never pour it all out at once.\"" },
				{ Title = "Every Gate a Rumor", Text = "She knows the gossip of every town before the company arrives: which lord is short of men, which guild master is desperate, which town is quietly afraid. Contracts appear where there were none. A brother asks how she does it. \"I listen,\" she says. \"Everyone else is too busy talking.\"" },
				{ Title = "Old Debts", Text = "A man in a southern cloak watches the camp for two days. Saida knows him; he served the vizier's enemies. She doesn't run. She walks out to meet him with a cup of wine, and an hour later he leaves, looking ill. \"He owed a debt to a man I once knew,\" she says. \"I reminded him that I still remember it.\"" },
				{ Title = "A Seat at the Table", Text = "The noble houses know the company's name now, and Saida knows theirs: their marriages, their feuds, their debts. She takes the captain's place at the table when terms are discussed, and the terms get better. \"Nobles don't fear swords,\" she says. \"They have plenty. They fear people who know things.\"" },
				{ Title = "The Offer", Text = "When the great crisis is over, a letter arrives from the south, sealed in gold. The new vizier wants her back: wealth, a palace, a place at court. Saida reads it, smiles, and holds it to a candle. \"At court I was a secret someone else kept,\" she says. \"Here I am the one who keeps them. I like it better.\"" },
			]
		},
		{
			ID = "aldwin",
			Name = "Brother Aldwin",
			Title = "the Peacemaker",
			Portrait = "ui/campfire/negotiator_01",
			Chapters = [
				{ Title = "The Broken Truce", Text = "Aldwin was a monastery's envoy, sent to make peace between two quarreling lords. He made it, and he was proud of it. A week later one lord broke the truce at night and burned the other's village, using Aldwin's own terms to get his men inside. Aldwin left the monastery. \"Sellswords at least admit what they are,\" he says. \"I'll bargain for men who don't pretend.\"" },
				{ Title = "Every Word Written", Text = "Aldwin reads every contract three times and argues every line. Employers learn to dread him, and the company learns to love him: the pay is better, and there are no surprises at the end. \"A treaty is only as honest as its worst clause,\" he says. \"So I find the worst clause first.\"" },
				{ Title = "The Lords' Errand", Text = "The noble houses begin offering the company their own work, delicate work, and they ask for Aldwin by name. He takes their errands with a sour face. \"They want my old trade,\" he says, \"with a company of swords behind it, so this time it holds.\" He doesn't sound pleased. He doesn't refuse, either." },
				{ Title = "The Village", Text = "One of the contracts takes the company past the burned village of his old truce. People live there again, new houses on old ash. An old woman recognizes Aldwin and spits at his feet. He kneels and asks her what the village needs. He spends his share of the next contract on it, and he won't say a word about it to anyone." },
				{ Title = "A Peace That Holds", Text = "When the crisis is over, it's Aldwin's terms the lords sign, with the company's banner at his back. This time no one breaks them, because everyone knows who will come if they do. He sits by the fire afterwards with his hands steepled, as always. \"Turns out a peace needs teeth,\" he says. \"I should have learned that years ago.\"" },
			]
		},
		{
			ID = "lorenz",
			Name = "Lorenz the Lark",
			Title = "the Minstrel",
			Portrait = "ui/campfire/minstrel_01",
			Chapters = [
				{ Title = "The Wrong Song", Text = "Lorenz sang at a duke's feast and, having had too much of the duke's wine, sang a song about the duke's nose. It was a very good song. He was banished from the duchy by morning and nearly lost his tongue. He sings for the company now, for a share and a seat by the fire. \"Sellswords appreciate good material,\" he says. \"And none of you has a nose worth mocking.\"" },
				{ Title = "A Song for Every Fight", Text = "Every battle becomes a verse. Lorenz embroiders shamelessly: the brothers face twice as many enemies in his songs, the enemies are twice as big, and somehow everyone looks taller. Then he sings them in taverns, and people start knowing the company's name before it rides into town." },
				{ Title = "They're Singing It", Text = "In a tavern three towns away, a stranger sings one of Lorenz's songs back at him, wrong in every second line, and the whole room joins the chorus. Lorenz sits stunned through all of it. \"I've written songs for twenty years,\" he says on the way back to camp. \"That's the first time one walked off without me.\"" },
				{ Title = "The Duke's Hall", Text = "A noble house hires the company, and a messenger asks whether the famous Lark might sing at their hall. It's the duke's brother's hall. Lorenz goes, and sings, and does not mention anyone's nose. The brother laughs anyway, and pays double. \"He hates the duke,\" Lorenz explains later. \"So now he loves me.\"" },
				{ Title = "The Company's Song", Text = "The great crisis gives Lorenz the song he has been waiting for all his life. He sings it once, at the fire, the night after the last battle, and the company is silent until the final line. Within a year it's sung across the realm. People don't know Lorenz's name. They know the company's. \"That's how it should be,\" he says. \"Mine was always the wrong song.\"" },
			]
		},
	]
};
