// Goal events on the world map: locations discovered, settlements visited, contracts, renown, the daily checks.

// Locations discovered on your own (where the old Cartographer was paid)
::RR.HooksMod.hook("scripts/entity/world/location", function(q) {
	q.onDiscovered = @(__original) { function onDiscovered()
	{
		__original();
		if (this.isHiddenToPlayer() || this.getTypeID() == "location.battlefield"
			|| this.isLocationType(::Const.World.LocationType.Settlement) || this.isLocationType(::Const.World.LocationType.AttachedLocation))
			return;

		local goals = ::RR.Goals;
		local type = goals.getFactionType(this.getFaction());
		goals.progress("discover_any");
		goals.progress("discover_total");
		if (goals.isGreenskin(type))
			goals.progress("discover_greenskin");
		if (goals.isUndead(type))
			goals.progress("discover_undead");
		if (type == ::Const.FactionType.OrientalBandits)
			goals.progress("discover_nomad");
		if (type == ::Const.FactionType.Barbarians)
			goals.progress("discover_barbarian");
		if (goals.isBarrowkin(type))
			goals.progress("discover_barrowkin");

		if (this.isLocationType(::Const.World.LocationType.Unique))
		{
			// The Ship Wreck and the Ancient Temple have their own goals; "2 other legendary locations" skips them
			if (this.getTypeID() == "location.land_ship")
				goals.reach("find_ship_wreck", 1);
			else if (this.getTypeID() == "location.ancient_temple")
				goals.reach("find_ancient_temple", 1);
			else
				goals.progress("discover_legendary");
		}
	}}.onDiscovered;
});

::RR.HooksMod.hook("scripts/states/world_state", function(q) {
	// Settlements visited: "Visit 12 settlements", "Visit every settlement"
	q.enterLocation = @(__original) { function enterLocation( _location )
	{
		local ret = __original(_location);
		if (_location != null && _location.isLocationType(::Const.World.LocationType.Settlement))
		{
			::RR.Goals.remember("settlements", _location.getID(), ["visit_settlements"]);
			local total = ::World.EntityManager.getSettlements().len();
			foreach (follower in ::RR.Goals.getActive())
			{
				if (follower.hasGoal("visit_all") && follower.remember("settlements", _location.getID()) >= total)
					follower.setGoalProgress("visit_all", 1);
			}
		}
		return ret;
	}}.enterLocation;
});

// Contracts completed (not cancelled). The active contract is read before the original clears it.
::RR.HooksMod.hook("scripts/contracts/contract_manager", function(q) {
	q.finishActiveContract = @(__original) { function finishActiveContract( _isCancelled = false )
	{
		local contract = this.m.Active;
		local done = contract != null && !_isCancelled;
		local type = done ? contract.getType() : "";
		local factionID = done ? contract.getFaction() : 0;
		local threeSkulls = done && contract.getDifficultyMult() > 1.1;	// the game shows three skulls above 1.1

		__original(_isCancelled);

		if (!done)
			return;

		local goals = ::RR.Goals;
		goals.progress("contracts");
		if (goals.getFactionType(factionID) == ::Const.FactionType.NobleHouse)
		{
			goals.progress("noble_contracts");
			goals.remember("noble_houses", factionID, ["every_house"]);
		}
		if (type == "contract.slave_uprising")
			goals.progress("slave_uprisings");
		if (type == "contract.arena" || type == "contract.arena_tournament")
			goals.checkRoster();	// a man may have just become an Arena Veteran
		if (type == "contract.escort_caravan")
			goals.progress("escort_caravans");
		if (threeSkulls)
			goals.progress("contracts_3skull");
	}}.finishActiveContract;
});

// Renown gained (only gains count, at the amount actually added)
::RR.HooksMod.hook("scripts/states/world/asset_manager", function(q) {
	q.addBusinessReputation = @(__original) { function addBusinessReputation( _f )
	{
		local before = this.m.BusinessReputation;
		__original(_f);
		local gained = this.m.BusinessReputation - before;
		if (gained > 0)
		{
			::RR.Goals.progress("renown_500", gained);
			::RR.Goals.progress("renown_2500", gained);
		}
	}}.addBusinessReputation;
});

// Once a day: wages, roster, relations, crisis, items owned
::RR.HooksMod.hook("scripts/retinue/retinue_manager", function(q) {
	q.onNewDay = @(__original) { function onNewDay()
	{
		__original();
		::RR.Goals.onNewDay();
	}}.onNewDay;
});
