// Goal tracking: game events (rr/goals/hooks/) report here, and every follower IN A SLOT that has the goal gets
// the progress. Followers outside a slot don't progress, as designed. Unknown goal IDs are ignored by the follower.
::RR.Goals <- {
	// The followers currently in a slot
	function getActive()
	{
		local ret = [];
		foreach (follower in ::World.Retinue.getRRFollowers())
		{
			if (::World.Retinue.isInSlot(follower.getID()))
				ret.push(follower);
		}
		return ret;
	}

	// Counter goals: "Win 20 battles", "Pay 2,000 crowns in wages", ...
	function progress( _goalID, _amount = 1 )
	{
		if (_amount <= 0)
			return;
		foreach (follower in this.getActive())
			follower.addGoalProgress(_goalID, _amount);
	}

	// State goals: "Have 16 men", "Own 3 named items" (progress never goes back down)
	function reach( _goalID, _value )
	{
		foreach (follower in this.getActive())
			follower.setGoalProgress(_goalID, _value);
	}

	// Set goals: "Visit 12 settlements", "Win battles in every landscape". _item is added to the follower's set _key,
	// and every goal in _goalIDs is set to the size of the set.
	function remember( _key, _item, _goalIDs )
	{
		foreach (follower in this.getActive())
		{
			local relevant = false;
			foreach (id in _goalIDs)
			{
				if (follower.hasGoal(id))
					relevant = true;
			}
			if (!relevant)
				continue;

			local size = follower.remember(_key, _item);
			foreach (id in _goalIDs)
				follower.setGoalProgress(id, size);
		}
	}

	// ----- Helpers -----

	function getFactionType( _factionID )
	{
		local faction = ::World.FactionManager.getFaction(_factionID);
		return faction == null ? ::Const.FactionType.None : faction.getType();
	}

	function isGreenskin( _type )
	{
		return _type == ::Const.FactionType.Orcs || _type == ::Const.FactionType.Goblins;
	}

	function isUndead( _type )
	{
		return _type == ::Const.FactionType.Undead || _type == ::Const.FactionType.Zombies;
	}

	// Reforged's Barrowkin (Draugr barrows, crypts and fanes) have a faction of their own
	function isBarrowkin( _type )
	{
		return "RF_Draugr" in ::Const.FactionType && _type == ::Const.FactionType.RF_Draugr;
	}

	// The eight landscapes of "Win battles in every landscape", by world terrain type
	Landscapes = null,
	function getLandscape( _terrainType )
	{
		if (this.Landscapes == null)
		{
			local t = ::Const.World.TerrainType;
			this.Landscapes = {};
			foreach (type in [t.Plains, t.Farmland]) this.Landscapes[type] <- "plains";
			foreach (type in [t.Forest, t.LeaveForest, t.AutumnForest]) this.Landscapes[type] <- "forest";
			this.Landscapes[t.Swamp] <- "swamp";
			this.Landscapes[t.Hills] <- "hills";
			this.Landscapes[t.Mountains] <- "mountains";
			foreach (type in [t.SnowyForest, t.Snow, t.Tundra]) this.Landscapes[type] <- "frozen";
			foreach (type in [t.Steppe, t.Badlands, t.Shore]) this.Landscapes[type] <- "steppe";
			foreach (type in [t.Desert, t.Oasis]) this.Landscapes[type] <- "desert";
		}
		return _terrainType in this.Landscapes ? this.Landscapes[_terrainType] : null;
	}
};

// ----- Battles -----

// Filled during a battle by rr/goals/hooks/battle.nut and read when it ends
::RR.Battle <- {
	Deaths = 0,
	Injuries = 0
};

// Called after a battle on the world map ends (not arena). _info: see rr/goals/hooks/battle.nut
::RR.Goals.onBattleFinished <- function( _info )
{
	if (!_info.Won)
	{
		foreach (follower in this.getActive())
			follower.m.Memory["streak"] <- { Count = 0 };
		return;
	}

	this.progress("win_battles");
	this.progress("win_battles_100");

	local landscape = this.getLandscape(_info.TerrainType);
	if (landscape != null)
		this.remember("landscapes", landscape, ["landscapes_half", "landscapes_all"]);

	// nobles: armies of a noble house or a southern city state (Fence goal "defeat_noble_armies")
	local beasts = false, nobles = 0, caravans = 0, camps = 0;
	foreach (party in _info.Defeated)
	{
		if (party.FactionType == ::Const.FactionType.Beasts)
			beasts = true;
		if (party.IsCaravan)
			caravans++;
		else if ((party.FactionType == ::Const.FactionType.NobleHouse || party.FactionType == ::Const.FactionType.OrientalCityState) && !party.IsLocation)
			nobles++;

		if (party.IsLocation)
		{
			if (party.IsLegendary)
				this.progress("clear_legendary");
			else
				camps++;
			if (party.FactionType == ::Const.FactionType.Bandits)
				this.progress("clear_brigand_camps");
			if (this.isUndead(party.FactionType))
				this.progress("clear_undead");
			if (this.isGreenskin(party.FactionType))
				this.progress("clear_greenskin");
			if (party.FactionType == ::Const.FactionType.Barbarians || party.FactionType == ::Const.FactionType.OrientalBandits)
				this.progress("clear_barbarian_nomad");
			if (this.isBarrowkin(party.FactionType))
				this.progress("clear_barrowkin");
		}
	}
	if (beasts)
	{
		this.progress("beast_wins");
		this.progress("beast_wins_total");
	}
	::RR.FreedCaptives.onCampsCleared(camps);
	this.progress("raid_caravans", caravans);
	this.progress("defeat_noble_armies", nobles);

	// Flawless streak: wins in a row without a death or an injury
	local flawless = ::RR.Battle.Deaths == 0 && ::RR.Battle.Injuries == 0;
	foreach (follower in this.getActive())
	{
		if (!follower.hasGoal("flawless_streak"))
			continue;
		local streak = "streak" in follower.m.Memory ? follower.m.Memory.streak.Count : 0;
		streak = flawless ? streak + 1 : 0;
		follower.m.Memory["streak"] <- { Count = streak };
		follower.setGoalProgress("flawless_streak", streak);
	}
}

// ----- Daily checks (called once a day from the retinue, rr/goals/hooks/world.nut) -----

::RR.Goals.onNewDay <- function()
{
	if (this.getActive().len() == 0)
		return;

	// Wages the men were paid today
	local wages = 0;
	foreach (bro in ::World.getPlayerRoster().getAll())
		wages += bro.getDailyCost();
	this.progress("pay_wages", wages);
	this.progress("pay_wages_total", wages);

	this.reach("roster_16", ::World.getPlayerRoster().getSize());

	// Relations: Very Friendly from 80, Allied from 90 (Const.Strings.Relations)
	local best = 0;
	foreach (type in [::Const.FactionType.NobleHouse, ::Const.FactionType.OrientalCityState])
	{
		foreach (faction in ::World.FactionManager.getFactionsOfType(type))
			best = ::Math.max(best, faction.getPlayerRelation());
	}
	if (best >= 80) this.reach("very_friendly", 1);
	if (best >= 90) this.reach("allied", 1);

	// A late-game crisis ended since yesterday
	local crises = ::World.Statistics.getFlags().getAsInt("GreaterEvilsDefeated");
	if (crises > ::RR.State.CrisesDefeated)
		this.progress("win_crisis", crises - ::RR.State.CrisesDefeated);
	::RR.State.CrisesDefeated = crises;

	this.checkOwnedItems();
	this.checkRoster();
}

// Items in the stash and on the men: legendary, named, heavy armor
::RR.Goals.checkOwnedItems <- function()
{
	local items = clone ::World.Assets.getStash().getItems();
	foreach (bro in ::World.getPlayerRoster().getAll())
		items.extend(bro.getItems().getAllItems());

	local legendary = 0, named = 0, heavy = 0, reliquary = false;
	foreach (item in items)
	{
		if (item == null)
			continue;
		if (item.getID() == "weapon.miasma_flail")
			reliquary = true;
		// Legendary items count, except ammunition and the Fangshire helm every campaign starts with
		if (item.isItemType(::Const.Items.ItemType.Legendary) && !item.isItemType(::Const.Items.ItemType.Ammo) && item.getID() != "armor.head.fangshire")
			legendary++;
		if (item.isItemType(::Const.Items.ItemType.Named) && (item.isItemType(::Const.Items.ItemType.Armor) || item.isItemType(::Const.Items.ItemType.Helmet) || item.isItemType(::Const.Items.ItemType.Shield)))
			named++;
		if (item.isItemType(::Const.Items.ItemType.Armor) && item.getArmorMax() >= 250)
			heavy++;
	}
	this.reach("own_legendary", legendary);
	this.reach("own_named", named);
	this.reach("own_heavy_armor", heavy);
	// Cleared before 0.2.17, when these battles didn't count: the Miasma Flail is only won at the Artifact Reliquary
	if (reliquary || ::World.Flags.get("IsLorekeeperDefeated"))
		this.reach("clear_legendary", 1);
}

// Men with a weapon mastery perk; Arena Veterans (the base game's top arena trait, 12 arena wins)
::RR.Goals.checkRoster <- function()
{
	local masteries = 0;
	local arenaVeterans = 0;
	foreach (bro in ::World.getPlayerRoster().getAll())
	{
		if (bro.getSkills().hasSkill("trait.arena_veteran"))
			arenaVeterans++;
		foreach (skill in bro.getSkills().m.Skills)
		{
			if (!skill.isGarbage() && skill.getID().find("perk.mastery.") == 0)
			{
				masteries++;
				break;
			}
		}
	}
	this.reach("weapon_masteries", masteries);
	this.reach("arena_veterans", arenaVeterans);
}
