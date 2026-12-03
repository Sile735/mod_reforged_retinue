// Upkeep: every follower in a slot eats and draws a daily wage, each its own amount (::RR.Const.Upkeep).
// The wage itself is paid in rr_follower.onNewDay; these totals are what the top bar shows and what is eaten.
local sumUpkeep = function( _key )
{
	local total = 0;
	foreach (follower in ::World.Retinue.m.Slots)
	{
		if (follower != null)
			total += ::RR.getUpkeep(follower.getID())[_key];
	}
	return total;
};

::RR.HooksMod.hook("scripts/states/world/asset_manager", function(q) {
	q.getDailyMoneyCost = @(__original) { function getDailyMoneyCost()
	{
		return __original() + sumUpkeep("Wage");
	}}.getDailyMoneyCost;

	q.getDailyFoodCost = @(__original) { function getDailyFoodCost()
	{
		return __original() + sumUpkeep("Food");
	}}.getDailyFoodCost;
});
