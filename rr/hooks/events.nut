// Follower news (finished goal steps, new tiers) is a special event: it fires as soon as the player is free on the map
::RR.HooksMod.hook("scripts/events/event_manager", function(q) {
	q.create = @(__original) { function create()
	{
		__original();
		this.addSpecialEvent("event.rr_follower_news");
	}}.create;
});
