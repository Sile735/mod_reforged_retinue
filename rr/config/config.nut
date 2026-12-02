// Numbers and names shared by the whole mod. Follower data (perks, goals, stories) lives in rr/config/followers/.

// Filled by rr/config/followers/*.nut, one entry per follower (Pathfinder, Steward, Armorer, Herald, Fence, Warden)
::RR.Followers <- {};

::RR.Const <- {
	// Tiers rise with perk points EARNED (finished goal steps), whether the points are spent or not
	TierNames = ["Apprentice", "Journeyman", "Expert", "Master", "Legendary"],
	TierPoints = [0, 2, 4, 6, 8],

	// Retinue slots: renown needed to open each slot, and the hiring cost for that slot.
	// The first slot opens where Reforged opens it (250), the second at 600, then every 600 up to 2400
	// (Reforged: 250 / 750 / 1400 / 2250 / 3350).
	SlotRenown = [250, 600, 1200, 1800, 2400],
	HireCost = [200, 400, 800, 1200, 1600],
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
