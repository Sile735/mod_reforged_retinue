// The Marshal's perks that need their own hooks: Signing Bonus, Eye for Talent, Freed Captives.
// (The Marshal's internal ID is still follower.rr_steward, so saves keep working.)

// Signing Bonus: new recruits join in a good mood (called for every man hired in a town: rr/goals/hooks/town.nut)
::RR.onRecruitHired <- function( _bro )
{
	if (::RR.hasPerk("follower.rr_steward", "signing_bonus"))
		_bro.improveMood(1.0, "Got a fair signing bonus");
}

// Eye for Talent: after a tryout, the hire screen also shows the recruit's talents (ui/mods/rr/hire.js).
// Sent as RR_Talents; if another mod already shows talents (it fills Talents), the screen leaves it to that mod.
::RR.HooksMod.hook("scripts/ui/global/data_helper", function(q) {
	q.convertEntityHireInformationToUIData = @(__original) { function convertEntityHireInformationToUIData( _entity )
	{
		local ret = __original(_entity);
		if (ret != null && _entity.isTryoutDone() && ::RR.hasPerk("follower.rr_steward", "eye_for_talent"))
		{
			local talents = [];
			foreach (i, stars in _entity.getTalents())
			{
				if (stars > 0)
					talents.push({ Attribute = i, Stars = stars });
			}
			ret.RR_Talents <- talents;
		}
		return ret;
	}}.convertEntityHireInformationToUIData;
});

// ----- Freed Captives -----
// Clearing a camp sometimes frees a prisoner who offers to join for a small price: the event
// scripts/events/events/special/rr_freed_captive_event.nut fires right after the battle.
::RR.FreedCaptives <- {
	Chance = 20,		// % per camp cleared
	PriceMult = 0.25,	// of the man's usual hiring price
	Pending = false
	// The captive's background is any the game can hire (::Const.CharacterBackgrounds), see rr_freed_captive_event
};

// Called after a won battle on the world map with the camps that were cleared (rr/goals/goals.nut)
::RR.FreedCaptives.onCampsCleared <- function( _count )
{
	if (_count <= 0 || !::RR.hasPerk("follower.rr_steward", "freed_captives"))
		return;
	if (::World.getPlayerRoster().getSize() >= ::World.Assets.getBrothersMax())
		return;
	// Every camp cleared has its own chance to hold a captive; one is offered at most
	for (local i = 0; i < _count && !this.Pending; i++)
	{
		if (::Math.rand(1, 100) <= this.Chance)
			this.Pending = true;
	}
}

::RR.HooksMod.hook("scripts/events/event_manager", function(q) {
	q.create = @(__original) { function create()
	{
		__original();
		this.addSpecialEvent("event.rr_freed_captive");
	}}.create;
});
