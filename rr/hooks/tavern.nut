// The tavern screen gets a "Look for Followers" button (ui/mods/rr/tavern.js). Buying the men a round can open it;
// the search itself is in rr/tavern.nut. Every answer to the screen carries the button state.
::RR.HooksMod.hook("scripts/ui/screens/world/modules/world_town_screen/town_tavern_dialog_module", function(q) {
	q.rr_addState <- function( _data )
	{
		if (_data == null || this.m.Tavern == null)
			return _data;
		_data.RRCanSearch <- ::RR.Tavern.canSearch(this.m.Tavern);
		_data.RRHint <- ::RR.Tavern.getHint(this.m.Tavern);
		// The Herald's Loose Tongues: "Grease a Palm" about the place the last rumor named (rr/hooks/perks_herald.nut)
		_data.RRCanQuestion <- this.m.Tavern.rr_canQuestion();
		_data.RRQuestionPrice <- this.m.Tavern.rr_getQuestionPrice();
		return _data;
	}

	q.queryData = @(__original) { function queryData()
	{
		return this.rr_addState(__original());
	}}.queryData;

	q.onQueryRumor = @(__original) { function onQueryRumor()
	{
		return this.rr_addState(__original());
	}}.onQueryRumor;

	// A round for the men (Drink is null when it couldn't be paid)
	q.onDrink = @(__original) { function onDrink()
	{
		local ret = __original();
		if (ret != null && ret.Drink != null)
			::RR.Tavern.onRoundBought(this.m.Tavern);
		return this.rr_addState(ret);
	}}.onDrink;

	q.rr_onQuestionMore <- function()
	{
		local text = this.m.Tavern.rr_question();
		return this.rr_addState({ Text = text, Assets = this.m.Parent.queryAssetsInformation() });
	}

	q.rr_onLookForFollowers <- function()
	{
		local text = ::RR.Tavern.search(this.m.Tavern);
		return this.rr_addState({ Text = text, Assets = this.m.Parent.queryAssetsInformation() });
	}
});
