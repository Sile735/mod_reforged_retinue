// Numbers and names shared by the whole mod. Follower data (perks, goals, stories) lives in rr/config/followers/.

// Filled by rr/config/followers/*.nut, one entry per follower (Pathfinder, Marshal, Armorer, Herald, Fence, Warden)
::RR.Followers <- {};

// Perks replaced by another in a later version: a save that owns the old one gets the new one (rr_follower.setStateTable)
::RR.RenamedPerks <- {
	signing_bonus = "word_gets_around",		// 0.2.12: the Marshal's Signing Bonus became Word Gets Around
	salvagers_eye = "hardened_steel"		// 0.2.21: the Armorer's Salvager's Eye became Hardened Steel
};

::RR.Const <- {
	// Tiers rise with perk points EARNED (finished goal steps), whether the points are spent or not
	TierNames = ["Apprentice", "Journeyman", "Expert", "Master", "Legendary"],
	TierPoints = [0, 2, 4, 6, 9],

	// Retinue slots: renown needed to open each slot.
	// The first slot opens where Reforged opens it (250), the second at 600, then every 600 up to 2400
	// (Reforged: 250 / 750 / 1400 / 2250 / 3350).
	SlotRenown = [250, 600, 1200, 1800, 2400],
	// Hiring price of each follower, by how much it does for the company: the Warden (life-saving, experience)
	// and the Pathfinder (speed) are worth the most, the Fence the least
	HirePrices = {
		["follower.rr_warden"] = 3000,
		["follower.rr_pathfinder"] = 3000,
		["follower.rr_steward"] = 2500,
		["follower.rr_armorer"] = 2500,
		["follower.rr_herald"] = 2000,
		["follower.rr_fence"] = 1500
	},
	// Once a follower has been replaced, hiring costs this much more from then on (only once, it doesn't stack)
	SwapCostIncrease = 500,
	// After one follower is swapped for another, the next swap must wait this many hours (hiring into a free slot
	// and dismissing are not affected)
	SwapCooldownHours = 24,

	// Each cart upgrade at the camp (cart, wagon, big wagon) adds this many stash slots (base game: 27).
	// Taken over from the mod Better Cart and Quartermaster, which this mod replaces.
	CartUpgradeSlots = 45,

	// Playtest switch: every goal needs only 1 (one location, one battle, one crown...), so followers level up
	// fast. Always false here; the testing add-on (testing/) turns it on.
	PlaytestGoals = false,

	// Upkeep of each follower in a slot: a daily wage (flat, does not rise with tier) and food (a brother eats 2).
	// The Pathfinder and the Fence ask more; the others a little less. (user 2026-12-03)
	Upkeep = {
		["follower.rr_pathfinder"] = { Wage = 22, Food = 1.5 },
		["follower.rr_fence"] = { Wage = 22, Food = 2.0 },
		["follower.rr_warden"] = { Wage = 20, Food = 2.5 },
		["follower.rr_armorer"] = { Wage = 19, Food = 3.0 },
		["follower.rr_steward"] = { Wage = 19, Food = 2.5 },
		["follower.rr_herald"] = { Wage = 18, Food = 1.5 }
	}
};

// Upkeep of one follower: { Wage, Food }
::RR.getUpkeep <- function( _id )
{
	return _id in ::RR.Const.Upkeep ? ::RR.Const.Upkeep[_id] : { Wage = 20, Food = 2.0 };
}


