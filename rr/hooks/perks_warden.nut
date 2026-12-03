// The Warden's perks that need their own hooks: Field Rations (sickness), Bandage Kits, Grief Counsel, Camp Kitchen.
// Also the hourly camp work and the goals counted by the hour: "Spend 20 hours camping" (Warden),
// "Use 500 tools repairing gear" (Armorer).
// (Provisions, healing, survival, training and reserves work through the asset manager: rr/perks/effects.nut.)

// ----- Field Rations: fewer sickness and food-poisoning events -----
// Spoiling food is handled by the old Cook (rr/compat.nut); these events become half as likely.
foreach (file in ["scripts/events/events/sickness_event", "scripts/events/events/ratcatcher_spreads_disease_event"])
{
	::RR.HooksMod.hook(file, function(q) {
		q.onUpdateScore = @(__original) { function onUpdateScore()
		{
			__original();
			if (this.m.Score > 0 && ::RR.hasPerk("follower.rr_warden", "field_rations"))
				this.m.Score = this.m.Score * 0.5;
		}}.onUpdateScore;
	});
}

// ----- Bandage Kits (1): treating injuries uses 25% fewer medical supplies -----
// Every injury that heals uses medical supplies once a day (injury.onNewDay); a quarter of that is given back.
::RR.HooksMod.hook("scripts/skills/injury/injury", function(q) {
	q.onNewDay = @(__original) { function onNewDay()
	{
		local before = ::World.Assets.getMedicine();
		__original();
		local used = before - ::World.Assets.getMedicine();
		if (used > 0 && ::RR.hasPerk("follower.rr_warden", "bandage_kits"))
			::World.Assets.addMedicine(used * 0.25);
	}}.onNewDay;
});

// ----- Grief Counsel: mood lost when a brother dies is halved -----
// The base game lowers every man's mood with the reason "<name> died in battle" (actor.onDeath).
::RR.HooksMod.hook("scripts/entity/tactical/player", function(q) {
	q.worsenMood = @(__original) { function worsenMood( _a = 1.0, _reason = "" )
	{
		if (_reason != null && _reason.len() > 15 && _reason.slice(_reason.len() - 15) == " died in battle"
			&& ::RR.hasPerk("follower.rr_warden", "grief_counsel"))
			_a = _a * 0.5;
		return __original(_a, _reason);
	}}.worsenMood;
});

// ----- The hourly tick: camping and repairs -----
// The asset manager works once per in-game hour (asset_manager.update): food, healing, repairs. Right after it:
//  - tools used on repairs count for the Armorer's goal
//  - while camping: the Warden's goal hour, and every 2 hours Bandage Kits and Camp Kitchen do their work
::RR.HooksMod.hook("scripts/states/world/asset_manager", function(q) {
	q.update = @(__original) { function update( _worldState )
	{
		local hourBefore = this.m.LastHourUpdated;
		local toolsBefore = this.m.ArmorParts;
		__original(_worldState);
		if (this.m.LastHourUpdated == hourBefore)
			return;

		local toolsUsed = toolsBefore - this.m.ArmorParts;
		if (toolsUsed > 0)
			::RR.Goals.progress("tools_repairing", toolsUsed);

		if (!this.isCamping())
		{
			::RR.State.CampHours = 0;
			return;
		}
		::RR.Goals.progress("camp_hours");
		::RR.State.CampHours++;
		if (::RR.State.CampHours % 2 == 0)
		{
			::RR.Camp.treatOneInjury();
			::RR.Camp.cook();
		}
	}}.update;
});

::RR.Camp <- {
	// Bandage Kits (2): one temporary injury that isn't treated yet is treated, as a temple would
	function treatOneInjury()
	{
		if (!::RR.hasPerk("follower.rr_warden", "bandage_kits"))
			return;
		foreach (bro in ::World.getPlayerRoster().getAll())
		{
			foreach (injury in bro.getSkills().query(::Const.SkillType.TemporaryInjury))
			{
				if (injury.isTreatable() && !injury.isTreated())
				{
					injury.setTreated(true);
					bro.updateInjuryVisuals();
					return;
				}
			}
		}
	}

	// Camp Kitchen: one stack of grain becomes bread and one stack of strange meat becomes cured meat
	Recipes = [
		{ From = "supplies.ground_grains", To = "scripts/items/supplies/bread_item" },
		{ From = "supplies.strange_meat", To = "scripts/items/supplies/rr_cured_meat_item" }
	],
	function cook()
	{
		if (!::RR.hasPerk("follower.rr_warden", "camp_kitchen"))
			return;
		local stash = ::World.Assets.getStash();
		foreach (recipe in this.Recipes)
		{
			local raw = stash.getItemByID(recipe.From);
			if (raw == null)
				continue;
			local food = ::new(recipe.To);
			food.setAmount(raw.getAmount());
			food.m.BestBefore = ::Time.getVirtualTimeF() + food.m.GoodForDays * ::World.getTime().SecondsPerDay;
			stash.remove(raw);
			stash.add(food);
		}
		::World.Assets.updateFood();
	}
};
