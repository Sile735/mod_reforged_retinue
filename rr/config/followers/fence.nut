// The Fence: merges the base game's Alchemist, Trader, Brigand.
// Perks, goal steps and the three origins (the campaign seed picks one). See the README for the rules.
::RR.Followers.Fence <- {
	ID = "follower.rr_fence",
	Name = "The Fence",
	Description = "Buys low, sells high and asks no questions: trade goods, crafted wares and whatever falls off a caravan.",
	Merges = ["follower.alchemist", "follower.trader", "follower.brigand"],

	// IsBase = the base ability, always learned. Needs = perks that must be learned first. Flavor = the italic line under the name.
	Perks = [
		{ ID = "market_contacts", Name = "Market Contacts", Flavor = "Everyone has a cousin who has a cousin with goods to sell.", Needs = [], IsBase = true,
			Description = "One more trade good is for sale at every location that produces it." },
		{ ID = "bulk_deals", Name = "Bulk Deals", Flavor = "Take the whole crate and the price is easier to talk about.", Needs = ["market_contacts"],
			Description = "One more trade good is for sale at every location that produces it, two in total." },
		{ ID = "smugglers_routes", Name = "Smuggler's Routes", Flavor = "Tolls are for honest merchants.", Needs = ["market_contacts"],
			Description = "Trade goods cost 10% less to buy." },
		{ ID = "haggler", Name = "Haggler", Flavor = "Never accept the first offer. Or the second.", Needs = [],
			Description = "Everything you sell fetches 10% more." },
		{ ID = "thrifty_hands", Name = "Thrifty Hands", Flavor = "Waste nothing. The scraps add up.", Needs = [],
			Description = "25% chance that crafting does not use up a component." },
		{ ID = "snake_oil", Name = "Snake Oil", Flavor = "Cures what ails you, or at least helps you forget it.", Needs = ["thrifty_hands"],
			Description = "Unlocks the Snake Oil recipe at the taxidermist." },
		{ ID = "caravan_watch", Name = "Caravan Watch", Flavor = "Paid eyes along the roads. Every cart and wagon gets counted.", Needs = [],
			Description = "Some caravans stay visible on the map at all times." },
		{ ID = "efficient_harvesting", Name = "Efficient Harvesting", Flavor = "Every beast is worth something if you know where to cut.", Needs = [],
			Description = "Beasts leave their trophies behind more often." },
		{ ID = "strong_stomachs", Name = "Strong Stomachs", Flavor = "One more swig won't hurt. Probably.", Needs = ["snake_oil"],
			Description = "Potions sit better: half the sicknesses from drinking them pass, the rest are shorter, anatomist potions make men sick for half as long, and addiction comes slower." },
		{ ID = "mobile_shop", Name = "Mobile Shop", Flavor = "Hooks, knives and a stained apron, always packed and ready.", Needs = ["efficient_harvesting"],
			Description = "Craft at the taxidermist anywhere on the map: right-click the Fence in the camp, or use the button on the Fence's screen." },
	],

	// 9 steps of 1-2 goals; a step pays 1 perk point once all of its goals are done. Goals count in any order.
	Steps = [
		[
			{ ID = "sell_trade_goods", Text = "Sell 10 trade goods", Max = 10 },
		],
		[
			{ ID = "sell_loot", Text = "Sell 5,000 crowns of loot", Max = 5000 },
		],
		[
			{ ID = "raid_caravans", Text = "Raid 3 caravans", Max = 3 },
		],
		[
			{ ID = "buy_potions", Text = "Buy 10 potions from alchemists", Max = 10 },
		],
		[
			{ ID = "craft_items", Text = "Craft 15 items at the taxidermist", Max = 15 },
			{ ID = "craft_trophies", Text = "Craft 3 trophy necklaces", Max = 3 },
		],
		[
			{ ID = "loot_trade_goods", Text = "Loot 25 trade goods from battles", Max = 25 },
		],
		[
			{ ID = "defeat_noble_armies", Text = "Defeat 4 noble house or city state armies", Max = 4 },	// ID kept for saves; southern armies count since 0.2.18
		],
		[
			{ ID = "sell_trade_goods_value", Text = "Sell 10,000 crowns of trade goods", Max = 10000 },
		],
		[
			{ ID = "beast_trophies", Text = "Collect 30 beast trophies from battles", Max = 30 },
		],
	],

	// One chapter per tier: Apprentice (on hire), Journeyman, Expert, Master, Legendary
	Origins = [
		{
			ID = "qadir",
			Name = "Master Qadir",
			Title = "the Distiller",
			Portrait = "ui/campfire/alchemist_01",
			Chapters = [
				{ Title = "The Prince's Cup", Text = "Qadir was an alchemist at a southern court, and a good one, until a prince drank one of his tonics and died. The tonic was not what killed him, but somebody needed to be blamed, and an old foreign alchemist was easy to blame. Qadir fled north with his books and a glass flask that glows faintly in the dark. He brews for the company now, and he tastes everything first." },
				{ Title = "Snake Oil and Honest Oil", Text = "He sells cures to villagers along the road: some real, some mostly honey and colored water. He is unashamed. \"The honey ones make them feel better and harm no one,\" he says. \"The real ones cost more, and I make sure they work.\" The coin pays for better ingredients. The better ingredients go into the brothers." },
				{ Title = "Trophies", Text = "Qadir takes an interest in the beasts the company kills. Alp eyes, Nachzehrer teeth, Hexen hair: he works them into necklaces that do strange and useful things. The brothers wear them, a little nervously. \"In the south they would burn me for this,\" he says, delighted. \"Here you pay me.\"" },
				{ Title = "The Real Poison", Text = "In a southern market he finds a bottle with a familiar stopper: the same poison that killed the prince, sold openly by a man who once served at court. Qadir buys it, tests it, and writes a long letter in the old court script. \"They wanted an alchemist to blame,\" he says. \"Now they'll have the right one.\"" },
				{ Title = "The Remedy", Text = "Word comes from the south that Qadir's name is cleared and his place at court restored, if he wants it. He reads the letter and goes on grinding his herbs. \"At court I made tonics for one prince,\" he says. \"Here I make them for forty men who would die without them. Tell me which is the better use of an old man.\"" },
			]
		},
		{
			ID = "yusuf",
			Name = "Yusuf and Sultana",
			Title = "the Merchant",
			Portrait = "ui/campfire/trader_01",
			Chapters = [
				{ Title = "The Raided Caravan", Text = "Yusuf owned twelve camels, three wagons and a talking parrot called Sultana. Bandits took the camels and the wagons, and very nearly the parrot. He has decided that if the world is going to be run by men with swords, he had better keep company with some. He trades for the company now. Sultana repeats every price he quotes, which he says is very good for business." },
				{ Title = "Buying Cheap", Text = "Yusuf knows where salt is cheap and silk is dear, which roads the tax men watch and which they don't. The trade goods in the wagons start paying for the company's wages. \"A merchant is a sellsword without a sword,\" he says. \"He fights over every coin.\" Sultana agrees, loudly." },
				{ Title = "The Other Side of the Raid", Text = "The first caravan the company raids, Yusuf watches from the treeline with his hands over Sultana's eyes. Afterwards he goes through the goods with a professional's eye and sells them at a fine profit. He is quiet for a long while. \"Now I know how the bandits felt,\" he says at last. \"I hate that it felt good.\"" },
				{ Title = "Old Acquaintances", Text = "Among a captured caravan's drivers is a man Yusuf recognizes: one of the bandits who took his camels, now honestly employed. The brothers wait for the order. Yusuf buys the man a drink instead, and asks which merchant he drives for, and what that merchant pays. A month later Yusuf owns a share of that merchant's business." },
				{ Title = "Twelve Camels", Text = "Yusuf has his own caravans now, under the company's protection, and nobody raids a caravan that this company protects. He bought exactly twelve camels for it. \"No more, no less,\" he says. \"It's a matter of principle.\" Sultana has learned a new word. It's the company's name, and she says it to everyone." },
			]
		},
		{
			ID = "mathis",
			Name = "One-Eyed Mathis",
			Title = "the Old Brigand",
			Portrait = "ui/campfire/brigand_01",
			Chapters = [
				{ Title = "The Last of the Band", Text = "Mathis led the most feared brigand band in three counties for twenty years. Then a noble house hanged every one of them at a crossroads, all but Mathis, who was too slow to reach the gallows and too old to bother with. He knows every road, every ford and every caravan route in the land. \"Raiding caravans is honest work,\" he says. \"You just need the paperwork. You have the paperwork.\"" },
				{ Title = "Old Roads, Old Tricks", Text = "Mathis teaches the company things no captain would teach: where caravans slow down, how to read a merchant's guards, which goods sell without questions. The brothers are a little scandalized and a lot richer. \"I'm not teaching you to be bandits,\" he says. \"I'm teaching you not to be robbed by them.\"" },
				{ Title = "The Crossroads", Text = "The company passes the crossroads where his band was hanged. The gibbets are still there. Mathis stops the wagon, climbs down, and stands under each one in turn, saying a name. He takes a long time. When he climbs back up, he asks which noble house holds this road now. You can guess why." },
				{ Title = "The Lord's Men", Text = "The company meets the soldiers of the house that hanged his band, and beats them. Mathis watches the fight from the wagon, and when it's over he walks among the fallen and takes a single thing: a banner with the house's colors. He folds it carefully and puts it under his bedroll. \"A souvenir,\" he says. \"I'm an old man. I collect things.\"" },
				{ Title = "Paid in Full", Text = "After the company has broken the house's armies a fourth time, Mathis takes out the folded banner, and burns it in the campfire, one corner at a time, saying a name for each piece. When it's ash, he sits back and lights his pipe. \"That's the band paid for,\" he says. \"Now I'm just an old man who rides with a company. It's a good company.\"" },
			]
		},
	]
};
