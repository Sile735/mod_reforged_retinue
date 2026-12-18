// Goal events from battles: who was beaten and where, deaths and injuries, champions, armor and shields destroyed,
// ammunition and bandages used, loot taken.

// Battle end on the world map. PartiesInCombat is emptied by the original, so it is read first.
::RR.HooksMod.hook("scripts/states/world_state", function(q) {
	q.onCombatFinished = @(__original) { function onCombatFinished()
	{
		local info = null;
		if (!::World.Statistics.getFlags().get("LastCombatWasArena"))
		{
			local defeated = [], hostile = 0, beaten = 0;
			foreach (party in this.m.PartiesInCombat)
			{
				if (party == null || party.isAlliedWithPlayer())
					continue;
				hostile++;
				if (party.isAlive() && party.getTroops().len() == 0)
				{
					beaten++;
					defeated.push({
						FactionType = ::RR.Goals.getFactionType(party.getFaction()),
						IsLocation = party.isLocation(),
						IsLegendary = party.isLocation() && party.isLocationType(::Const.World.LocationType.Unique),
						IsCaravan = party.getFlags().get("IsCaravan") == true
					});
				}
			}
			if (hostile > 0)
			{
				info = {
					Won = beaten == hostile && ::World.getPlayerRoster().getSize() > 0,
					Defeated = defeated,
					TerrainType = this.getPlayer().getTile().Type
				};
			}
		}

		__original();

		if (info != null)
			::RR.Goals.onBattleFinished(info);
	}}.onCombatFinished;
});

// Some legendary locations start their battle from an event (Artifact Reliquary, Abandoned Village, Sunken Library, Icy
// Cave). The game leaves those out of PartiesInCombat, so the hook above never sees them. A win is reported to the event
// here. OnEnter is checked because the last location entered may be an old one when some other event starts a battle.
::RR.HooksMod.hook("scripts/events/event_manager", function(q) {
	q.onCombatVictory = @(__original) { function onCombatVictory( _combatID )
	{
		local event = this.m.VictoryScreen != null ? this.m.ActiveEvent : null;
		__original(_combatID);
		if (event == null)
			return;
		local location = ::World.State.getLastLocation();
		if (location != null && location.isLocationType(::Const.World.LocationType.Unique) && location.m.OnEnter == event.getID())
			::RR.Goals.progress("clear_legendary");
	}}.onCombatVictory;
});

::RR.HooksMod.hook("scripts/states/tactical_state", function(q) {
	// A new battle: reset the counters
	q.onInit = @(__original) { function onInit()
	{
		::RR.Battle.Deaths = 0;
		::RR.Battle.Injuries = 0;
		__original();
	}}.onInit;

	// Battle start: the Herald's Battle Songs, then "Enter a battle with every man at Confident morale"
	q.init = @(__original) { function init()
	{
		__original();
		if (this.isScenarioMode())
			return;

		::RR.applyBattleSongs();

		local men = ::Tactical.Entities.getInstancesOfFaction(::Const.Faction.Player);
		if (men.len() == 0)
			return;
		foreach (actor in men)
		{
			if (actor.getMoraleState() != ::Const.MoraleState.Confident)
				return;
		}
		::RR.Goals.reach("confident_start", 1);
	}}.init;

	// Loot after a won battle: armor and helmets from fallen enemies, trade goods, beast trophies
	q.gatherLoot = @(__original) { function gatherLoot()
	{
		__original();
		if (this.isScenarioMode())
			return;

		local armor = 0, goods = 0, trophies = 0;
		foreach (item in this.m.CombatResultLoot.getItems())
		{
			if (item == null)
				continue;
			if (item.isItemType(::Const.Items.ItemType.Armor) || item.isItemType(::Const.Items.ItemType.Helmet))
				armor++;
			if (item.isItemType(::Const.Items.ItemType.TradeGood))
				goods++;
			// Beast trophies are the crafting ingredients of the taxidermist (pelts, glands, teeth...)
			if (item.isItemType(::Const.Items.ItemType.Crafting))
				trophies++;
		}
		::RR.Goals.progress("armor_looted", armor);
		::RR.Goals.progress("loot_trade_goods", goods);
		::RR.Goals.progress("beast_trophies", trophies);
	}}.gatherLoot;
});

// Deaths of our men during a battle
::RR.HooksMod.hook("scripts/entity/tactical/player", function(q) {
	q.onDeath = @(__original) { function onDeath( _killer, _skill, _tile, _fatalityType )
	{
		if (!::Tactical.State.isScenarioMode())
			::RR.Battle.Deaths++;
		__original(_killer, _skill, _tile, _fatalityType);
	}}.onDeath;

	// Levels reached: "Raise 4 men to level 6", "Reach level 11 with 4 men", the Marshal's hires
	q.updateLevel = @(__original) { function updateLevel()
	{
		local before = this.m.Level;
		__original();
		if (this.m.Level <= before)
			return;

		if (before < 5 && this.m.Level >= 5 && this.getFlags().get("RR_StewardHire"))
			::RR.Goals.progress("raise_hires");
		if (before < 6 && this.m.Level >= 6)
			::RR.Goals.progress("raise_level_6");
		if (before < 11 && this.m.Level >= 11)
		{
			::RR.Goals.progress("level_11_four");
			::RR.Goals.progress("level_11_twelve");
			if (this.getFlags().get("RR_StewardHire"))
				::RR.Goals.progress("hire_level_11");
		}
	}}.updateLevel;
});

// The character holding a skill or item, or null. A used-up item (a bandage, the last throwing axe) can lose
// its owner while it is being used, so this is read BEFORE calling the original and never throws.
::RR.getOwner <- function( _obj )
{
	try
	{
		local container = _obj.getContainer();
		if (container == null)
			return null;
		local actor = container.getActor();
		if (actor == null || ::MSU.isNull(actor))
			return null;
		return actor;
	}
	catch (e)
	{
		return null;
	}
}

// True if _actor is one of our men, in a real battle (not the combat simulator / scenario)
::RR.isOurManInBattle <- function( _actor )
{
	try
	{
		return _actor != null && ("State" in ::Tactical) && ::Tactical.State != null && !::Tactical.State.isScenarioMode()
			&& _actor.isPlayerControlled();
	}
	catch (e)
	{
		return false;
	}
}

// Injuries our men take during a battle (for the flawless streak)
::RR.HooksMod.hook("scripts/skills/injury/injury", function(q) {
	q.onAdded = @(__original) { function onAdded()
	{
		local actor = ::RR.getOwner(this);
		__original();
		if (::RR.isOurManInBattle(actor))
			::RR.Battle.Injuries++;
	}}.onAdded;
});

::RR.HooksMod.hook("scripts/entity/tactical/actor", function(q) {
	// Champions slain by our men
	q.kill = @(__original) { function kill( _killer = null, _skill = null, _fatalityType = ::Const.FatalityType.None, _silent = false )
	{
		local isChampionKill = this.m.IsMiniboss && !::Tactical.State.isScenarioMode() && _killer != null && _killer.isAlive() && _killer.isPlayerControlled();
		__original(_killer, _skill, _fatalityType, _silent);
		if (isChampionKill)
		{
			::RR.Goals.progress("slay_champions");
			::RR.Goals.progress("slay_champions_more");
		}
	}}.kill;

	// Enemy armor destroyed by our men: body armor and helmet before and after the hit
	q.onDamageReceived = @(__original) { function onDamageReceived( _attacker, _skill, _hitInfo )
	{
		local counts = !::Tactical.State.isScenarioMode() && _attacker != null && _attacker.isPlayerControlled() && !this.isPlayerControlled();
		local before = counts ? this.getArmor(::Const.BodyPart.Body) + this.getArmor(::Const.BodyPart.Head) : 0;
		local ret = __original(_attacker, _skill, _hitInfo);
		if (counts)
		{
			local destroyed = before - (this.getArmor(::Const.BodyPart.Body) + this.getArmor(::Const.BodyPart.Head));
			if (destroyed > 0)
			{
				::RR.Goals.progress("armor_destroyed", destroyed);
				::RR.Goals.progress("armor_destroyed_10k", destroyed);
				::RR.Goals.progress("armor_destroyed_25k", destroyed);
			}
		}
		return ret;
	}}.onDamageReceived;
});

// Enemy shields broken
::RR.HooksMod.hook("scripts/items/shields/shield", function(q) {
	q.applyShieldDamage = @(__original) { function applyShieldDamage( _damage, _playHitSound = true )
	{
		local wasIntact = this.getCondition() > 0;
		local owner = ::RR.getOwner(this);	// before: a broken shield is taken off its owner
		local ret = __original(_damage, _playHitSound);
		if (wasIntact && this.getCondition() <= 0 && owner != null && !owner.isPlayerControlled()
			&& ("State" in ::Tactical) && ::Tactical.State != null && !::Tactical.State.isScenarioMode())
		{
			::RR.Goals.progress("shields_destroyed");
		}
		return ret;
	}}.applyShieldDamage;
});

// Ammunition used by our men: quivers and powder (ammo) and throwing weapons (weapons with ammo)
local countAmmo = function( _owner )
{
	if (::RR.isOurManInBattle(_owner))
		::RR.Goals.progress("ammo_used");
};
::RR.HooksMod.hook("scripts/items/ammo/ammo", function(q) {
	q.consumeAmmo = @(__original) { function consumeAmmo()
	{
		local owner = ::RR.getOwner(this);
		local ret = __original();
		countAmmo(owner);
		return ret;
	}}.consumeAmmo;
});
::RR.HooksMod.hook("scripts/items/weapons/weapon", function(q) {
	q.consumeAmmo = @(__original) { function consumeAmmo()
	{
		local owner = ::RR.getOwner(this);
		local ret = __original();
		countAmmo(owner);
		return ret;
	}}.consumeAmmo;
});

// Bandages used in battle: carried bandages, and the Medic perk's own Bandage (mod_okrane_personal 0.6.3+, a separate
// skill that uses up no bandages, once per turn)
::RR.BandageSkills <- ["actives.bandage_ally", "actives.rf_medic_bandage"];
::RR.HooksMod.hook("scripts/skills/skill", function(q) {
	q.use = @(__original) { function use( _targetTile, _forFree = false )
	{
		// The bandage is used up and removed during the original call, so its owner is read first
		local isBandage = ::RR.BandageSkills.find(this.getID()) != null;
		local owner = isBandage ? ::RR.getOwner(this) : null;
		local ret = __original(_targetTile, _forFree);
		if (ret && isBandage && ::RR.isOurManInBattle(owner))
			::RR.Goals.progress("bandages_used");
		return ret;
	}}.use;
});
