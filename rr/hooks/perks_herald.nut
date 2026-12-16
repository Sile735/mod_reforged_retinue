// The Herald's perks that need their own hooks: Town Crier (daily crowns), Loose Tongues (rumor marks on the map),
// Dangerous Work, Right of Way, Courier. Battle Songs acts at the start of a battle (rr/goals/hooks/battle.nut).
// (Renown, contract pay, rumors and relations work through the asset manager: rr/perks/effects.nut.)

// ----- Town Crier: once a day, the first settlement entered pays 20-40 crowns (x2 towns, x3 cities) -----
::RR.HooksMod.hook("scripts/states/world_state", function(q) {
	q.enterLocation = @(__original) { function enterLocation( _location )
	{
		local ret = __original(_location);
		if (_location != null && _location.isLocationType(::Const.World.LocationType.Settlement)
			&& ::World.getTime().Days > ::RR.State.LastCrierDay && ::RR.hasPerk("follower.rr_herald", "town_crier"))
		{
			::RR.State.LastCrierDay = ::World.getTime().Days;
			local crowns = ::Math.rand(20, 40) * ::Math.max(1, _location.getSize());
			::World.Assets.addMoney(crowns);
			::Sound.play(::Const.Sound.MoneyTransaction[::Math.rand(0, ::Const.Sound.MoneyTransaction.len() - 1)], ::Const.Sound.Volume.Inventory);
			this.updateTopbarAssets();
		}
		return ret;
	}}.enterLocation;
});

// ----- Battle Songs: each man has a 10% chance to start a battle Confident -----
::RR.BattleSongsChance <- 10;
::RR.applyBattleSongs <- function()
{
	if (!::RR.hasPerk("follower.rr_herald", "battle_songs"))
		return;
	foreach (actor in ::Tactical.Entities.getInstancesOfFaction(::Const.Faction.Player))
	{
		if (actor.getMoraleState() < ::Const.MoraleState.Confident && ::Math.rand(1, 100) <= ::RR.BattleSongsChance)
			actor.setMoraleState(::Const.MoraleState.Confident);
	}
}

// ----- Loose Tongues: question the patrons further, and the place a rumor speaks of is marked on the map -----
// The base game remembers the location a paid rumor is about (tavern_building.m.Location). With the perk, the tavern
// offers "Grease a Palm" for that rumor (ui/mods/rr/tavern.js); paying again reveals the location with a rumor marker,
// which stays until the company has seen the place with its own eyes.
::RR.RumorSprite <- "rr_rumor";
::RR.HooksMod.hook("scripts/entity/world/settlements/buildings/tavern_building", function(q) {
	q.m.RR_Questionable <- null;	// the location the last paid rumor named, until questioned

	q.getRumor = @(__original) { function getRumor( _isPaidFor = false )
	{
		if (!_isPaidFor)
			return __original(_isPaidFor);

		// Find out whether this rumor names a place: clear the remembered one, and put it back if nothing new is named
		local before = this.m.Location;
		this.m.Location = null;
		local ret = __original(_isPaidFor);
		local named = this.m.Location != null && !this.m.Location.isNull() && this.m.Location.isAlive();
		if (!named)
			this.m.Location = before;
		this.m.RR_Questionable = named ? this.m.Location : null;
		return ret;
	}}.getRumor;

	q.rr_canQuestion <- function()
	{
		return this.m.RR_Questionable != null && !this.m.RR_Questionable.isNull() && this.m.RR_Questionable.isAlive()
			&& ::RR.hasPerk("follower.rr_herald", "loose_tongues");
	}

	q.rr_getQuestionPrice <- function()
	{
		return this.getRumorPrice();
	}

	// Pays, reveals the place and marks it; returns the line shown under the rumor (null when it can't be done)
	q.rr_question <- function()
	{
		if (!this.rr_canQuestion() || ::World.Assets.getMoney() < this.rr_getQuestionPrice())
			return null;
		::World.Assets.addMoney(-this.rr_getQuestionPrice());
		::Sound.play(::Const.Sound.TavernRumor[::Math.rand(0, ::Const.Sound.TavernRumor.len() - 1)]);
		local location = this.m.RR_Questionable;
		this.m.RR_Questionable = null;
		location.getFlags().set("RR_Rumored", true);
		location.setDiscovered(true);
		::RR.uncoverLocation(location);
		::RR.updateRumorMark(location);
		return "Location on the map revealed.";
	}
});

::RR.updateRumorMark <- function( _location )
{
	local marked = _location.getFlags().get("RR_Rumored") == true;
	if (!_location.hasSprite(::RR.RumorSprite))
	{
		if (!marked)
			return;
		local sprite = _location.addSprite(::RR.RumorSprite);
		sprite.setBrush(::RR.RumorSprite);
		_location.setSpriteOffset(::RR.RumorSprite, ::createVec(0, 60));
	}
	_location.getSprite(::RR.RumorSprite).Visible = marked;
}

::RR.HooksMod.hook("scripts/entity/world/location", function(q) {
	// The marker goes once the company has the location in sight; loaded saves get their markers back here too
	q.onUpdate = @(__original) { function onUpdate()
	{
		__original();
		if (this.getFlags().get("RR_Rumored") != true)
			return;
		local player = ::World.State.getPlayer();
		if (player != null && ::RR.getDistance(this, player) <= player.getVisionRadius())
			this.getFlags().set("RR_Rumored", false);
		::RR.updateRumorMark(this);
	}}.onUpdate;

	q.getTooltip = @(__original) { function getTooltip()
	{
		local ret = __original();
		if (this.getFlags().get("RR_Rumored") == true)
			ret.push({ id = 31, type = "hint", icon = "ui/icons/papers.png", text = "Tavern talk speaks of this place." });
		return ret;
	}}.getTooltip;
});

// ----- Dangerous Work: harder, better paid contracts are offered more often -----
// A contract rolls its difficulty when created (contract.create): easy, normal or hard (three skulls). With the perk,
// 1 contract in 2 is moved up one step, and its pay follows the difficulty as in the base game.
::RR.DangerousWorkChance <- 50;
::RR.HooksMod.hook("scripts/contracts/contract", function(q) {
	q.create = @(__original) { function create()
	{
		__original();
		if (!("State" in ::World) || ::World.State == null || !::RR.hasPerk("follower.rr_herald", "dangerous_work"))
			return;
		if (::Math.rand(1, 100) > ::RR.DangerousWorkChance)
			return;
		if (this.m.DifficultyMult < 0.9)
			this.m.DifficultyMult = ::Math.rand(95, 105) * 0.01;
		else if (this.m.DifficultyMult <= 1.1)
			this.m.DifficultyMult = ::Math.rand(115, 135) * 0.01;
	}}.create;

	// ----- Courier: noble house contracts can be turned in at any settlement of that house -----
	// Contracts check the return to their employer with isPlayerAt(Home); any settlement of the same noble house
	// counts as well.
	q.isPlayerAt = @(__original) { function isPlayerAt( _location )
	{
		if (__original(_location))
			return true;
		if (_location == null || this.m.Home == null || this.m.Home.isNull() || _location.getID() != this.m.Home.getID())
			return false;
		if (!::RR.hasPerk("follower.rr_herald", "courier"))
			return false;

		local faction = ::World.FactionManager.getFaction(this.getFaction());
		if (faction == null || faction.getType() != ::Const.FactionType.NobleHouse)
			return false;
		foreach (settlement in faction.getSettlements())
		{
			if (settlement != null && settlement.isAlive() && __original(settlement))
				return true;
		}
		return false;
	}}.isPlayerAt;
});

// ----- Right of Way: caravans you escort travel twice as fast -----
// The company travels with the caravan during the escort, so the whole contract goes twice as fast.
::RR.HooksMod.hook("scripts/contracts/contracts/escort_caravan_contract", function(q) {
	q.spawnCaravan = @(__original) { function spawnCaravan()
	{
		__original();
		if (this.m.Caravan != null && !this.m.Caravan.isNull() && ::RR.hasPerk("follower.rr_herald", "right_of_way"))
			this.m.Caravan.setMovementSpeed(this.m.Caravan.getBaseMovementSpeed() * 2.0);
	}}.spawnCaravan;
});

// The tooltip of the tavern's "Grease a Palm" button
::RR.Mod.Tooltips.setTooltips({
	Tavern = {
		QuestionMore = ::MSU.Class.BasicTooltip("Grease a Palm", "A few more coins slide across the table, and the talker remembers exactly where the place from the last rumor lies. Costs the same as a rumor. The place is revealed and marked on your map.")
	}
});
