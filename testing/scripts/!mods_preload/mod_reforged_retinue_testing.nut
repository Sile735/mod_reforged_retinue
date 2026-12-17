// Reforged Retinue - TESTING build. Only in the "-testing" zip, never in the normal release.
// Loads after Reforged Retinue and makes followers quick to try out:
//  - every "Look for Followers" search finds someone (the drinks and the one-search-a-day rule still apply)
//  - hiring costs 90% less
//  - all five retinue slots are open from day one, at 0 renown
//  - every goal needs only 1 ("Win 30 battles" is done after one win), so a campaign runs through all tiers quickly
::RRTesting <- {
	ID = "mod_reforged_retinue_testing",
	Name = "Reforged Retinue (Testing)",
	Version = "0.2.15"
};

::RRTesting.HooksMod <- ::Hooks.register(::RRTesting.ID, ::RRTesting.Version, ::RRTesting.Name);
::RRTesting.HooksMod.require("mod_reforged_retinue");

::RRTesting.HooksMod.queue(">mod_reforged_retinue", function() {
	::RR.Tavern.getSearchChance = function()
	{
		return 100;
	};

	local getHireCost = ::RR.getHireCost;
	::RR.getHireCost = function( _follower )
	{
		return ::Math.floor(getHireCost(_follower) * 0.1);
	};

	::RR.Const.SlotRenown = [0, 0, 0, 0, 0];
	::RR.Const.PlaytestGoals = true;

	::logInfo("Reforged Retinue (Testing): 100% follower searches, hiring -90%, all slots open, every ambition needs 1");
});
