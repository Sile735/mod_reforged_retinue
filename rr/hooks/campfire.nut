// The camp's hire screen
::RR.HooksMod.hook("scripts/ui/screens/world/modules/world_campfire_screen/campfire_hire_dialog_module", function(q) {
	// Followers not yet found in a tavern can't be hired
	q.onHireFollower = @(__original) { function onHireFollower( _followerID )
	{
		local follower = ::World.Retinue.getRRFollower(_followerID);
		if (follower != null && !follower.isDiscovered())
			return { Result = ::Const.UI.Error.RosterEntryNotFound, Assets = null };
		return __original(_followerID);
	}}.onHireFollower;
});
