// Compatibility layer: the base game, Reforged and other mods ask World.Retinue.hasFollower("follower.scout") etc.
// in about 60 places (events, negotiation, crafting, injuries, settlements, champions, ...).
// Each of those old followers now answers "yes" when the merged follower that took over its job is in a slot
// AND has learned the perk listed here. So every existing check keeps working, now per perk.
//
// Effects the old followers applied themselves (asset flags in onUpdate) are re-created per perk in rr/perks/effects.nut.
::RR.Compat <- {
	// Pathfinder
	["follower.scout"] = { Follower = "follower.rr_pathfinder", Perk = "sure_footed" },			// no terrain sickness or accidents
	["follower.lookout"] = { Follower = "follower.rr_pathfinder", Perk = "keen_eyes" },
	["follower.cartographer"] = { Follower = "follower.rr_pathfinder", Perk = "surveyor" },		// pays for discovered locations

	// Steward
	["follower.recruiter"] = { Follower = "follower.rr_steward", Perk = "good_eye" },
	["follower.paymaster"] = { Follower = "follower.rr_steward", Perk = "loyal_coin" },			// desertion, pay-raise events
	["follower.bounty_hunter"] = { Follower = "follower.rr_steward", Perk = "bounty_board" },		// pays for slain champions

	// Armorer
	["follower.blacksmith"] = { Follower = "follower.rr_armorer", Perk = "mending_the_fallen" },
	["follower.scavenger"] = { Follower = "follower.rr_armorer", Perk = "field_salvage" },
	["follower.quartermaster"] = { Follower = "follower.rr_armorer", Perk = "packed_stores" },

	// Herald
	["follower.agent"] = { Follower = "follower.rr_herald", Perk = "informants" },				// contracts and situations everywhere
	["follower.negotiator"] = { Follower = "follower.rr_herald", Perk = "silver_tongue" },		// negotiation rounds
	["follower.minstrel"] = { Follower = "follower.rr_herald", Perk = "songs_of_valor" },

	// Fence
	["follower.alchemist"] = { Follower = "follower.rr_fence", Perk = "thrifty_hands" },			// crafting components (Snake Oil: own perk)
	["follower.trader"] = { Follower = "follower.rr_fence", Perk = "market_contacts" },			// extra trade goods
	["follower.brigand"] = { Follower = "follower.rr_fence", Perk = "caravan_watch" },

	// Warden
	["follower.cook"] = { Follower = "follower.rr_warden", Perk = "field_rations" },				// food going bad
	["follower.surgeon"] = { Follower = "follower.rr_warden", Perk = "chirurgeon" },				// injuries heal a day sooner
	["follower.drill_sergeant"] = { Follower = "follower.rr_warden", Perk = "drillmaster" }		// experience (vanilla + Reforged)
};

// Instances of the old followers, kept only so getFollower("follower.bounty_hunter").onChampionKilled() and
// getFollower("follower.cartographer").onLocationDiscovered() still find an object to call. Filled by the retinue manager.
::RR.OldFollowers <- {};

// True for the six followers of this mod (checked by ID: method lookups with "in" don't see inherited functions)
::RR.isOurFollower <- function( _follower )
{
	return _follower != null && _follower.getID().find("follower.rr_") == 0;
}

// True when the old follower _id counts as present (see the table above)
::RR.isCompatActive <- function( _id )
{
	local entry = ::RR.Compat[_id];
	local follower = ::World.Retinue.getRRFollower(entry.Follower);
	return follower != null && ::World.Retinue.isInSlot(entry.Follower) && follower.hasPerk(entry.Perk);
}
