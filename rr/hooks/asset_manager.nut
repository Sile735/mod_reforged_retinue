// Upkeep: every follower in a slot eats like a brother and draws a flat daily wage (::RR.Const).
// The wage itself is paid in rr_follower.onNewDay; these totals are what the top bar shows and what is eaten.
::RR.HooksMod.hook("scripts/states/world/asset_manager", function(q) {
	q.getDailyMoneyCost = @(__original) { function getDailyMoneyCost()
	{
		return __original() + ::World.Retinue.getNumberOfCurrentFollowers() * ::RR.Const.DailyWage;
	}}.getDailyMoneyCost;

	q.getDailyFoodCost = @(__original) { function getDailyFoodCost()
	{
		return __original() + ::World.Retinue.getNumberOfCurrentFollowers() * ::RR.Const.DailyFood;
	}}.getDailyFoodCost;
});
