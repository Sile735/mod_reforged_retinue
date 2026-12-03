// The Fence's perks that need their own hooks: Bulk Deals, Snake Oil, Strong Stomachs, Mobile Shop.
// (Trade prices, Haggler and Efficient Harvesting work through the asset manager: rr/perks/effects.nut.)

// ----- Bulk Deals: one more of every trade good for sale -----
// Shops fill their stock in building.fillStash; the base game stocks at most 2 of a trade good, 3 with the old
// Trader (Market Contacts). With the perk, every trade good on offer gets one more copy at the same price.
::RR.HooksMod.hook("scripts/entity/world/settlements/buildings/building", function(q) {
	q.fillStash = @(__original) { function fillStash( _list, _stash, _priceMult, _allowDamagedEquipment = false )
	{
		__original(_list, _stash, _priceMult, _allowDamagedEquipment);
		if (!::RR.hasPerk("follower.rr_fence", "bulk_deals"))
			return;

		local seen = {};
		foreach (item in clone _stash.getItems())
		{
			if (item == null || !item.isItemType(::Const.Items.ItemType.TradeGood) || item.getID() in seen)
				continue;
			seen[item.getID()] <- true;
			local extra = ::new(::IO.scriptFilenameByHash(item.ClassNameHash));
			extra.setPriceMult(item.getPriceMult());
			_stash.add(extra);
		}
		_stash.sort();
	}}.fillStash;
});

// ----- Snake Oil: its own perk -----
// The Snake Oil recipes ask whether the old Alchemist is present; while they ask, the answer is the Snake Oil perk
// (everywhere else follower.alchemist is answered by Thrifty Hands, see rr/compat.nut).
local withSnakeOil = function( _fn )
{
	::RR.CompatOverride["follower.alchemist"] <- { Follower = "follower.rr_fence", Perk = "snake_oil" };
	local ret = false;
	try
	{
		ret = _fn();
	}
	catch (e)
	{
		delete ::RR.CompatOverride["follower.alchemist"];
		throw e;
	}
	delete ::RR.CompatOverride["follower.alchemist"];
	return ret;
};
foreach (file in ::IO.enumerateFiles("scripts/crafting/blueprints/"))
{
	if (file.find("snake_oil") == null)
		continue;
	::RR.HooksMod.hook(file, function(q) {
		q.isCraftable = @(__original) { function isCraftable()
		{
			return withSnakeOil(__original.bindenv(this));
		}}.isCraftable;
		q.isQualified = @(__original) { function isQualified()
		{
			return withSnakeOil(__original.bindenv(this));
		}}.isQualified;
	});
}

// ----- Strong Stomachs: potions sit better -----
// - Drinking a potion while another still works may make a man sick (Const.Tactical.Common.checkDrugEffect).
//   With the perk, half of those sicknesses pass without harm, and the rest last half as long.
// - Anatomist potions always make a man sick, and every potion drunk while sick adds days
//   (anatomist_potion_item.onUse). With the perk, the days they add are halved.
// - Addiction (the "gain addiction" event) looks at how many potions a man has drunk (flag PotionsUsed).
//   With the perk, half of the potions drunk don't count towards it.
::RR.StrongStomachs <- {
	function isActive()
	{
		return ::RR.hasPerk("follower.rr_fence", "strong_stomachs");
	}

	// Current sickness days of a man ({ Min, Max }; zero when he isn't sick)
	function getDays( _actor )
	{
		local sickness = _actor.getSkills().getSkillByID("injury.sickness");
		return sickness == null ? { Min = 0, Max = 0 } : { Min = sickness.m.HealingTimeMin, Max = sickness.m.HealingTimeMax };
	}

	// Halves the sickness days added since _before
	function shorten( _actor, _before )
	{
		local sickness = _actor.getSkills().getSkillByID("injury.sickness");
		if (sickness == null)
			return;
		local addedMin = sickness.m.HealingTimeMin - _before.Min;
		local addedMax = sickness.m.HealingTimeMax - _before.Max;
		if (addedMin > 1)
			sickness.m.HealingTimeMin = ::Math.max(1, sickness.m.HealingTimeMin - addedMin / 2);
		if (addedMax > 1)
			sickness.m.HealingTimeMax = ::Math.max(sickness.m.HealingTimeMin, sickness.m.HealingTimeMax - addedMax / 2);
	}

	// Half of the potions drunk don't count towards addiction
	function slowAddiction( _actor )
	{
		if (::Math.rand(1, 100) > 50)
			return;
		local flags = _actor.getFlags();
		flags.set("PotionsUsed", ::Math.max(0, flags.getAsInt("PotionsUsed") - 1));
	}
};

{
	local checkDrugEffect = ::Const.Tactical.Common.checkDrugEffect;
	::Const.Tactical.Common.checkDrugEffect <- function( _actor )
	{
		local hadSickness = _actor.getSkills().hasSkill("injury.sickness");
		checkDrugEffect(_actor);
		if (!::RR.StrongStomachs.isActive())
			return;
		if (!hadSickness && _actor.getSkills().hasSkill("injury.sickness"))
		{
			if (::Math.rand(1, 100) <= 50)
				_actor.getSkills().removeByID("injury.sickness");
			else
				::RR.StrongStomachs.shorten(_actor, { Min = 0, Max = 0 });
		}
		::RR.StrongStomachs.slowAddiction(_actor);
	}
}

// Every anatomist potion (base game and Reforged) runs this shared onUse
::RR.HooksMod.hook("scripts/items/misc/anatomist/anatomist_potion_item", function(q) {
	q.onUse = @(__original) { function onUse( _actor, _item = null )
	{
		local before = ::RR.StrongStomachs.getDays(_actor);
		local ret = __original(_actor, _item);
		if (::RR.StrongStomachs.isActive())
		{
			::RR.StrongStomachs.shorten(_actor, before);
			::RR.StrongStomachs.slowAddiction(_actor);
		}
		return ret;
	}}.onUse;
});

// ----- Mobile Shop: the taxidermist anywhere -----
// The Fence's screen gets a Taxidermist button (ui/mods/rr/follower_screen.js); these build its list and craft,
// exactly as the taxidermist in a town does (town_taxidermist_dialog_module).
::RR.MobileShop <- {
	function isAvailable()
	{
		return ::Const.DLC.Unhold && ::RR.hasPerk("follower.rr_fence", "mobile_shop");
	}

	function getData()
	{
		return {
			Blueprints = ::World.Crafting.getQualifiedBlueprintsForUI(),
			Money = ::World.Assets.getMoney()
		};
	}

	function craft( _blueprintID )
	{
		if (!this.isAvailable())
			return this.getData();
		local blueprint = ::World.Crafting.getBlueprint(_blueprintID);
		if (blueprint == null || !blueprint.isCraftable() || ::World.Assets.getMoney() < blueprint.getCost())
			return this.getData();

		blueprint.craft();
		::World.Assets.addMoney(-blueprint.getCost());
		if (blueprint.getSounds().len() != 0)
			::Sound.play(blueprint.getSounds()[::Math.rand(0, blueprint.getSounds().len() - 1)], 1.0);
		::World.Statistics.getFlags().increment("ItemsCrafted");
		::World.Ambitions.updateUI();
		return this.getData();
	}
};
