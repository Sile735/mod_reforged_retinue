// The camp's hire screen
::RR.HooksMod.hook("scripts/ui/screens/world/modules/world_campfire_screen/campfire_hire_dialog_module", function(q) {
	// Followers not yet found in a tavern can't be hired
	q.onHireFollower = @(__original) { function onHireFollower( _followerID )
	{
		local follower = ::World.Retinue.getRRFollower(_followerID);
		if (follower != null && !follower.isDiscovered())
			return { Result = ::Const.UI.Error.RosterEntryNotFound, Assets = null };
		// Swapping one follower for another waits out the swap cooldown (the follower screen shows the hours left)
		local current = ::World.Retinue.m.Slots[this.m.CurrentSlot];
		if (current != null && current.getID() != _followerID && ::RR.getSwapCooldownHours() > 0)
			return { Result = ::Const.UI.Error.RosterEntryNotFound, Assets = null };
		return __original(_followerID);
	}}.onHireFollower;
});

// The hire list names the person as well as the role, once they have been found: "Wren Ashby - The Pathfinder".
// The role gets its own colour (rr-hire-role in ui/mods/rr/css/hire.css); hire.js shrinks long names to fit.
::RR.HooksMod.hook("scripts/retinue/retinue_manager", function(q) {
	q.getFollowersForUI = @(__original) { function getFollowersForUI()
	{
		local ret = __original();
		foreach (entry in ret)
		{
			local follower = this.getRRFollower(entry.ID);
			if (follower == null || !follower.isDiscovered())
				continue;
			entry.Name = "<span class=\"rr-hire-name\"><span class=\"rr-hire-person\">" + follower.getOrigin().Name + "</span>"
				+ " - <span class=\"rr-hire-role\">" + follower.getName() + "</span></span>";
			// Wage and food, shown in the Costs row next to the price (ui/mods/rr/hire.js)
			local upkeep = ::RR.getUpkeep(entry.ID);
			entry.RR_Wage <- upkeep.Wage;
			entry.RR_Food <- upkeep.Food;
		}
		return ret;
	}}.getFollowersForUI;
});
