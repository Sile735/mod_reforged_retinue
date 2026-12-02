// Numbers and names shared by the whole mod. Follower data (perks, goals, stories) lives in rr/config/followers/.

// Filled by rr/config/followers/*.nut, one entry per follower (Pathfinder, Steward, Armorer, Herald, Fence, Warden)
::RR.Followers <- {};

::RR.Const <- {
	// Tiers rise with perk points EARNED (finished goal steps), whether the points are spent or not
	TierNames = ["Apprentice", "Journeyman", "Expert", "Master", "Legendary"],
	TierPoints = [0, 2, 4, 6, 8],

	// Retinue slots: renown needed to open each slot.
	// The first slot opens where Reforged opens it (250), the second at 600, then every 600 up to 2400
	// (Reforged: 250 / 750 / 1400 / 2250 / 3350).
	SlotRenown = [250, 600, 1200, 1800, 2400],
	// Hiring price: the cheapest base-game price among the three followers a follower merges (read from the game,
	// see ::RR.getHireCost); these are the base-game prices in case one can't be read
	// Multiplier on that price: followers cost half of their cheapest base-game follower
	HirePriceMult = 0.5,
	FallbackPrices = {
		["follower.scout"] = 2500, ["follower.lookout"] = 2500, ["follower.cartographer"] = 2500,
		["follower.recruiter"] = 3000, ["follower.paymaster"] = 3500, ["follower.bounty_hunter"] = 4000,
		["follower.blacksmith"] = 3000, ["follower.scavenger"] = 3000, ["follower.quartermaster"] = 3000,
		["follower.agent"] = 4000, ["follower.negotiator"] = 3000, ["follower.minstrel"] = 2000,
		["follower.alchemist"] = 2500, ["follower.trader"] = 3500, ["follower.brigand"] = 2500,
		["follower.cook"] = 2000, ["follower.surgeon"] = 3500, ["follower.drill_sergeant"] = 3500
	},
	// Every time a follower is replaced, hiring costs this much more from then on
	SwapCostIncrease = 400,

	// Each cart upgrade at the camp (cart, wagon, big wagon) adds this many stash slots (base game: 27).
	// Taken over from the mod Better Cart and Quartermaster, which this mod replaces.
	CartUpgradeSlots = 45,

	// TEMPORARY playtest switch: every goal needs only 1 (one location, one battle, one crown...), so followers
	// level up fast. Set to false before a release.
	PlaytestGoals = false,

	// Upkeep of each follower in a slot: a flat wage (does not rise with tier) and food like a brother
	DailyWage = 20,
	DailyFood = 2
};
