// Goal events in towns: buying and selling, the smith, the temple, the training hall, the tavern, hiring, crafting.

// Instance ID -> item for every item in a stash
local snapshot = function( _stash )
{
	local ret = {};
	foreach (item in _stash.getItems())
	{
		if (item != null)
			ret[item.getInstanceID()] <- item;
	}
	return ret;
};

// No goal progress from trading items back and forth in one town: an item bought here and sold back here, or sold
// here and bought back here, changes hands at the same price, so it counts for nothing. The game's own sold/bought
// flags can't be trusted for this (other mods change them), so the items are remembered here, for the town visit.
::RR.ShopRoundTrips <- {
	Town = null,
	Bought = {},	// instance ID -> true: bought in this town
	Sold = {},		// instance ID -> true: sold in this town

	function update()
	{
		local town = ::World.State.getCurrentTown();
		local id = town != null ? town.getID() : null;
		if (id != this.Town)
		{
			this.Town = id;
			this.Bought = {};
			this.Sold = {};
		}
	}
};

::RR.HooksMod.hook("scripts/ui/screens/world/modules/world_town_screen/town_shop_dialog_module", function(q) {
	// Buying and selling: compare the stash and the money before and after the swap
	q.onSwapItem = @(__original) { function onSwapItem( _data )
	{
		local before = snapshot(::World.Assets.getStash());
		local moneyBefore = ::World.Assets.getMoney();
		local ret = __original(_data);
		local after = snapshot(::World.Assets.getStash());
		local crowns = ::World.Assets.getMoney() - moneyBefore;
		local goals = ::RR.Goals;
		local trips = ::RR.ShopRoundTrips;
		trips.update();

		// Bought: new in the stash, money went down
		if (crowns < 0)
		{
			local isAlchemist = this.m.Shop != null && this.m.Shop.getID() == "building.alchemist";
			foreach (id, item in after)
			{
				if (id in before)
					continue;
				trips.Bought[id] <- true;
				if (id in trips.Sold)
					continue;	// bought back what was sold here
				if (item.getID() == "supplies.armor_parts")
				{
					goals.progress("tools_bought", -crowns);
					goals.progress("tools_bought_total", -crowns);
				}
				// Potions are drinkables (Usable); antidotes and poisons are accessories
				if (isAlchemist && (item.isItemType(::Const.Items.ItemType.Usable) || item.isItemType(::Const.Items.ItemType.Accessory)))
					goals.progress("buy_potions");
				if (item.isItemType(::Const.Items.ItemType.Food))
					goals.remember("food_kinds", item.getID(), ["buy_food_kinds"]);
			}
		}
		// Sold: gone from the stash, money went up
		else if (crowns > 0)
		{
			local tradeGoods = 0;
			local resold = false;
			foreach (id, item in before)
			{
				if (id in after)
					continue;
				trips.Sold[id] <- true;
				if (id in trips.Bought)
					resold = true;	// sold back what was bought here
				else if (item.isItemType(::Const.Items.ItemType.TradeGood))
					tradeGoods++;
			}
			if (resold)
				return ret;
			// One item changes hands per swap, so the crowns belong to either trade goods or loot
			if (tradeGoods > 0)
			{
				goals.progress("sell_trade_goods", tradeGoods);
				goals.progress("sell_trade_goods_value", crowns);
			}
			else
			{
				goals.progress("sell_loot", crowns);
			}
		}
		return ret;
	}}.onSwapItem;

	// Repairs at a town's smith
	q.onRepairItem = @(__original) { function onRepairItem( _itemIndex )
	{
		local moneyBefore = ::World.Assets.getMoney();
		local ret = __original(_itemIndex);
		if (::World.Assets.getMoney() < moneyBefore)
			::RR.Goals.progress("smith_repairs");
		return ret;
	}}.onRepairItem;
});

::RR.HooksMod.hook("scripts/ui/screens/world/modules/world_town_screen/town_temple_dialog_module", function(q) {
	q.onTreatInjury = @(__original) { function onTreatInjury( _data )
	{
		local moneyBefore = ::World.Assets.getMoney();
		local ret = __original(_data);
		if (::World.Assets.getMoney() < moneyBefore)
			::RR.Goals.progress("temple_treatments");
		return ret;
	}}.onTreatInjury;
});

::RR.HooksMod.hook("scripts/ui/screens/world/modules/world_town_screen/town_training_dialog_module", function(q) {
	q.onTrain = @(__original) { function onTrain( _data )
	{
		local moneyBefore = ::World.Assets.getMoney();
		local ret = __original(_data);
		::RR.Goals.progress("training_hall", moneyBefore - ::World.Assets.getMoney());
		return ret;
	}}.onTrain;
});

// Crowns paid in taverns: paid rumors and rounds of drinks
::RR.HooksMod.hook("scripts/entity/world/settlements/buildings/tavern_building", function(q) {
	q.getRumor = @(__original) { function getRumor( _isPaidFor = false )
	{
		local moneyBefore = ::World.Assets.getMoney();
		local ret = __original(_isPaidFor);
		::RR.Goals.progress("tavern_rumors", moneyBefore - ::World.Assets.getMoney());
		return ret;
	}}.getRumor;

	q.getDrinkResult = @(__original) { function getDrinkResult()
	{
		local moneyBefore = ::World.Assets.getMoney();
		local ret = __original();
		::RR.Goals.progress("tavern_rumors", moneyBefore - ::World.Assets.getMoney());
		return ret;
	}}.getDrinkResult;
});

// Hiring: "Hire 6 men"; men hired while the Marshal (follower.rr_steward) serves are marked for its level goals
::RR.HooksMod.hook("scripts/ui/screens/world/modules/world_town_screen/town_hire_dialog_module", function(q) {
	q.onHireRosterEntry = @(__original) { function onHireRosterEntry( _entityID )
	{
		local before = {};
		foreach (bro in ::World.getPlayerRoster().getAll())
			before[bro.getID()] <- true;

		local ret = __original(_entityID);

		local stewardServes = ::World.Retinue.isInSlot("follower.rr_steward");
		foreach (bro in ::World.getPlayerRoster().getAll())
		{
			if (bro.getID() in before)
				continue;
			::RR.Goals.progress("hire_men");
			if (stewardServes)
				bro.getFlags().set("RR_StewardHire", true);
		}
		return ret;
	}}.onHireRosterEntry;
});

// Crafting at the taxidermist
::RR.HooksMod.hook("scripts/crafting/blueprint", function(q) {
	q.craft = @(__original) { function craft()
	{
		local timesBefore = this.m.TimesCrafted;
		local ret = __original();
		if (this.m.TimesCrafted > timesBefore)
		{
			::RR.Goals.progress("craft_items");
			if (this.getID().find("trophy") != null)
				::RR.Goals.progress("craft_trophies");
		}
		return ret;
	}}.craft;
});

// EIMO (End's Inventory Management Overhaul) can pay a nearby town's smith from the inventory screen.
// Every item it repairs that way counts like a repair at the smith.
if (::Hooks.hasMod("mod_EIMO"))
{
	::RR.HooksMod.hook("scripts/ui/screens/character/character_screen", function(q) {
		q.eimo_paidRepairItem = @(__original) { function eimo_paidRepairItem( _item )
		{
			local damaged = false;
			try
			{
				damaged = _item.getCondition() < _item.getConditionMax();
			}
			catch (e) {}
			__original(_item);
			if (damaged)
				::RR.Goals.progress("smith_repairs");
		}}.eimo_paidRepairItem;
	});
}
