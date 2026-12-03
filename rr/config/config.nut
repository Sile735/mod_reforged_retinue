// Numbers and names shared by the whole mod. Follower data (perks, goals, stories) lives in rr/config/followers/.

// Filled by rr/config/followers/*.nut, one entry per follower (Pathfinder, Marshal, Armorer, Herald, Fence, Warden)
::RR.Followers <- {};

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
		["follower.rr_warden"] = 1500,
		["follower.rr_pathfinder"] = 1500,
		["follower.rr_steward"] = 1250,
		["follower.rr_armorer"] = 1250,
		["follower.rr_herald"] = 1000,
		["follower.rr_fence"] = 750
	},
	// Every time a follower is replaced, hiring costs this much more from then on
	SwapCostIncrease = 400,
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

// The two lines that show a follower's upkeep: in tooltips (game color tags) or on the hiring screen (_html, which
// shows its lines as plain HTML)
::RR.getUpkeepTexts <- function( _id, _html = false )
{
	local upkeep = ::RR.getUpkeep(_id);
	local color = function( _v )
	{
		return _html ? "<span style=\"color:" + ::Const.UI.Color.NegativeValue + "\">" + _v + "</span>"
			: "[color=" + ::Const.UI.Color.NegativeValue + "]" + _v + "[/color]";
	};
	return [
		"Wage: " + color(upkeep.Wage) + " crowns a day",
		"Eats " + color(upkeep.Food) + " food a day"
	];
}
