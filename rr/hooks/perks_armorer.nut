// The Armorer's perks that need their own hooks: Salvager's Eye, Fair Appraisal, Net Mender.
// (Repairs, salvage, stores and Spare Parts work through the asset manager: rr/perks/effects.nut.)

// ----- Salvager's Eye: enemy armor and helmets are left behind more often -----
// The base game drops an enemy's armor only while enough of it is intact (armor.isDroppedAsLoot,
// helmet.isDroppedAsLoot). With the perk, a piece the base game would throw away is still kept 1 time in 3,
// as long as anything of it is left.
::RR.SalvagersEyeChance <- 33;
local salvagersEye = function( _item, _dropped )
{
	if (_dropped || !_item.m.IsDroppedAsLoot || _item.m.Condition <= 0)
		return _dropped;
	if (_item.m.LastEquippedByFaction == ::Const.Faction.Player || !("State" in ::Tactical) || ::Tactical.State == null || ::Tactical.State.isScenarioMode())
		return _dropped;
	if (!::RR.hasPerk("follower.rr_armorer", "salvagers_eye"))
		return _dropped;
	return ::Math.rand(1, 100) <= ::RR.SalvagersEyeChance;
};
::RR.HooksMod.hook("scripts/items/armor/armor", function(q) {
	q.isDroppedAsLoot = @(__original) { function isDroppedAsLoot()
	{
		return salvagersEye(this, __original());
	}}.isDroppedAsLoot;
});
::RR.HooksMod.hook("scripts/items/helmets/helmet", function(q) {
	q.isDroppedAsLoot = @(__original) { function isDroppedAsLoot()
	{
		return salvagersEye(this, __original());
	}}.isDroppedAsLoot;
});

// ----- Fair Appraisal: damaged items sell as if 20% more of them were intact, up to full value -----
// Weapons, armor, helmets and shields are worth less the more damaged they are (their getValue scales with
// condition). The sell price is worked out with the condition raised for a moment.
::RR.HooksMod.hookTree("scripts/items/item", function(q) {
	q.getSellPrice = @(__original) { function getSellPrice()
	{
		if (this.m.IsBought || this.m.ConditionMax <= 1 || this.m.Condition >= this.m.ConditionMax
			|| !::RR.hasPerk("follower.rr_armorer", "fair_appraisal"))
			return __original();

		local condition = this.m.Condition;
		this.m.Condition = ::Math.minf(this.m.ConditionMax, condition + this.m.ConditionMax * 0.2);
		local ret = __original();
		this.m.Condition = condition;
		return ret;
	}}.getSellPrice;
});

// ----- Net Mender: reinforced nets come back -----
// When an enemy dies caught in a reinforced net thrown by the company, the net drops on its tile as loot.
// This is the feature of the mod Reusable Reinforced Nets; with that mod installed it already happens for everyone,
// so the perk stays quiet and no second net is dropped.
if (!::Hooks.hasMod("mod_reusable_reinforced_nets"))
{
	// Remember on the net effect whether it came from a reinforced net
	::RR.HooksMod.hook("scripts/skills/effects/net_effect", function(q) {
		q.m.RR_IsReinforced <- false;
	});

	::RR.HooksMod.hook("scripts/skills/actives/throw_net", function(q) {
		q.onUse = @(__original) { function onUse( _user, _targetTile )
		{
			local ret = __original(_user, _targetTile);
			if (this.m.IsReinforced && _targetTile.IsOccupiedByActor && _user != null && _user.isPlayerControlled())
			{
				local net = _targetTile.getEntity().getSkills().getSkillByID("effects.net");
				if (net != null)
					net.m.RR_IsReinforced = true;
			}
			return ret;
		}}.onUse;
	});

	// hookTree, because many actor classes override onDeath (and usually call the parent's version too)
	::RR.HooksMod.hookTree("scripts/entity/tactical/actor", function(q) {
		q.onDeath = @(__original) { function onDeath( _killer, _skill, _tile, _fatalityType )
		{
			local net = this.getSkills().getSkillByID("effects.net");
			if (net != null && net.m.RR_IsReinforced && _tile != null && !::Tactical.State.isScenarioMode()
				&& ::RR.hasPerk("follower.rr_armorer", "net_mender"))
			{
				net.m.RR_IsReinforced = false;	// drop only once, even when several onDeath levels run
				::new("scripts/items/tools/reinforced_throwing_net").drop(_tile);
			}
			__original(_killer, _skill, _tile, _fatalityType);
		}}.onDeath;
	});
}
