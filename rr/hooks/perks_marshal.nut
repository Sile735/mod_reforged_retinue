// The Marshal's perks that need their own hooks: Word Gets Around, Eye for Talent, Freed Captives.
// (The Marshal's internal ID is still follower.rr_steward, so saves keep working.)

// ----- Word Gets Around: fighting men seek you out twice as often, and every town offers at least one -----
// A town draws each recruit at random from its list of backgrounds (settlement.updateRoster); the campaign's origin
// adjusts that list last (origin.onUpdateDraftList). With the perk:
//  1) Every fighting background in the list gets a second entry, so it comes up about twice as often. Only
//     backgrounds the origin would keep count (its onUpdateHiringRoster throws the others out after the draw), so the
//     perk never leaves a town with fewer recruits.
//  2) If a refresh brings no new fighter at all, one of the new recruits is swapped for a fighter from the same list
//     (one of the extra men Word of Mouth brings).
::RR.WordGetsAround <- {
	Depth = 0,			// onUpdateDraftList calls nested through parent classes: only the outermost one boosts
	LastList = null,	// the list the last roster refresh drew from (for step 2)
	Fighter = {},		// background script -> is a fighting background (cached)
	Allowed = {},		// background script -> the origin keeps it (cached per origin)
	AllowedOrigin = null,

	// Origins that also want their own people: [origin ID] = background IDs boosted for that origin
	OriginExtras = {
		"scenario.militia": ["background.hackflows_town_watchman"],
		"scenario.manhunters": ["background.slave"],
		"scenario.cultists": ["background.cultist"],
		"scenario.anatomists": ["background.anatomist"]
	},

	function isActive()
	{
		return ::World.Assets.getOrigin() != null && ::RR.hasPerk("follower.rr_steward", "word_gets_around");
	}

	// A fighting background: the game marks it as one, or it gives +10 Melee or Ranged Skill on average,
	// or it is the Executioner (a man of violence the game doesn't count as a soldier)
	function isFighter( _script )
	{
		if (!(_script in this.Fighter))
		{
			local fighter = false;
			try
			{
				local background = ::new("scripts/skills/backgrounds/" + _script);
				local c = background.onChangeAttributes();
				local average = @(_range) (_range[0] + _range[1]) / 2.0;
				fighter = background.isCombatBackground()
					|| ("MeleeSkill" in c && average(c.MeleeSkill) >= 10)
					|| ("RangedSkill" in c && average(c.RangedSkill) >= 10)
					|| background.getID().find("background.executioner") == 0;
				local extras = ::World.Assets.getOrigin().getID() in this.OriginExtras ? this.OriginExtras[::World.Assets.getOrigin().getID()] : [];
				if (extras.find(background.getID()) != null)
					fighter = true;
			}
			catch (e)
			{
				fighter = false;
			}
			this.Fighter[_script] <- fighter;
		}
		return this.Fighter[_script];
	}

	// Whether the origin keeps a man of this background: tested once per background by letting the origin judge a man
	// in the temporary roster, as a town's hiring roster would. Only while that roster is empty (no event is using it);
	// a background that can't be tested yet is simply not boosted this time.
	function isAllowed( _script )
	{
		local origin = ::World.Assets.getOrigin();
		if (_script in this.Allowed)
			return this.Allowed[_script];

		local roster = ::World.getTemporaryRoster();
		if (roster.getSize() != 0)
			return false;
		local allowed = false;
		try
		{
			local dude = roster.create("scripts/entity/tactical/player");
			dude.setStartValuesEx([_script]);
			origin.onUpdateHiringRoster(roster);
			allowed = roster.getSize() == 1;
		}
		catch (e)
		{
			allowed = false;
		}
		roster.clear();
		this.Allowed[_script] <- allowed;
		return allowed;
	}

	function isBoosted( _script )
	{
		// Both caches depend on the campaign's origin: start over when it changes (a new campaign)
		local originID = ::World.Assets.getOrigin().getID();
		if (this.AllowedOrigin != originID)
		{
			this.AllowedOrigin = originID;
			this.Allowed = {};
			this.Fighter = {};
		}
		return this.isFighter(_script) && this.isAllowed(_script);
	}

	// Step 1: a second entry for every boosted background in the town's list
	function boost( _list )
	{
		this.LastList = null;
		if (!this.isActive())
			return;
		foreach (script in clone _list)
		{
			if (this.isBoosted(script))
				_list.push(script);
		}
		this.LastList = clone _list;
	}

	// Step 2: after a refresh, make sure one of the new recruits is a fighter
	function ensureFighter( _roster, _before )
	{
		if (!this.isActive() || this.LastList == null)
			return;
		local fresh = [];
		foreach (bro in _roster.getAll())
		{
			if (!(bro.getID() in _before))
				fresh.push(bro);
		}
		if (fresh.len() == 0)
			return;
		foreach (bro in fresh)
		{
			if (this.isFighterMan(bro))
				return;
		}
		local fighters = [];
		foreach (script in this.LastList)
		{
			if (this.isBoosted(script))
				fighters.push(script);
		}
		if (fighters.len() == 0)
			return;
		_roster.remove(fresh[::Math.rand(0, fresh.len() - 1)]);
		local dude = _roster.create("scripts/entity/tactical/player");
		dude.setStartValuesEx([fighters[::Math.rand(0, fighters.len() - 1)]]);
	}

	// A recruit's background is a boosted one (found by its ID among the town's list)
	function isFighterMan( _bro )
	{
		local id = _bro.getBackground().getID();
		foreach (script in this.LastList)
		{
			if (this.isBoosted(script) && this.getScriptID(script) == id)
				return true;
		}
		return false;
	}

	ScriptIDs = {},
	function getScriptID( _script )
	{
		if (!(_script in this.ScriptIDs))
		{
			local id = "";
			try { id = ::new("scripts/skills/backgrounds/" + _script).getID(); } catch (e) {}
			this.ScriptIDs[_script] <- id;
		}
		return this.ScriptIDs[_script];
	}
};

// Every origin adjusts the list last; the boost wraps that step, so it also works for modded origins
::RR.HooksMod.hookTree("scripts/scenarios/world/starting_scenario", function(q) {
	q.onUpdateDraftList = @(__original) { function onUpdateDraftList( _list )
	{
		::RR.WordGetsAround.Depth++;
		try
		{
			__original(_list);
		}
		catch (e)
		{
			::RR.WordGetsAround.Depth--;
			throw e;
		}
		::RR.WordGetsAround.Depth--;
		if (::RR.WordGetsAround.Depth == 0)
			::RR.WordGetsAround.boost(_list);
	}}.onUpdateDraftList;
});

::RR.HooksMod.hook("scripts/entity/world/settlement", function(q) {
	q.updateRoster = @(__original) { function updateRoster( _force = false )
	{
		local roster = ::World.getRoster(this.getID());
		local before = {};
		if (roster != null)
		{
			foreach (bro in roster.getAll())
				before[bro.getID()] <- true;
		}
		::RR.WordGetsAround.LastList = null;
		local ret = __original(_force);
		if (roster != null)
			::RR.WordGetsAround.ensureFighter(roster, before);
		::RR.WordGetsAround.LastList = null;
		return ret;
	}}.updateRoster;
});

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

// Eye for Talent: a recruit who has been tried out can also be sent away from the hire screen (the Dismiss button,
// ui/mods/rr/hire.js). He leaves the town's recruits just as a hired one does, without joining and without any cost.
::RR.HooksMod.hook("scripts/ui/screens/world/modules/world_town_screen/town_hire_dialog_module", function(q) {
	q.onRRDismissRosterEntry <- { function onRRDismissRosterEntry( _entityID )
	{
		local entry = this.findEntityWithinRoster(_entityID);
		if (entry == null || !entry.isTryoutDone() || !::RR.hasPerk("follower.rr_steward", "eye_for_talent"))
		{
			return {
				Result = ::Const.UI.Error.RosterEntryNotFound,
				Assets = null
			};
		}

		local roster = ::World.getRoster(this.m.RosterID);
		roster.remove(entry);
		if (roster.getSize() == 0)
			this.m.Parent.getMainDialogModule().reload();	// nobody left to hire: the town shows it, as after a hire

		return {
			Result = 0,
			Assets = this.m.Parent.queryAssetsInformation()
		};
	}}.onRRDismissRosterEntry;
});

// ----- Freed Captives -----
// Clearing a camp sometimes frees a prisoner who offers to join for a small price: the event
// scripts/events/events/special/rr_freed_captive_event.nut fires right after the battle.
::RR.FreedCaptives <- {
	Chance = 20,		// % per camp cleared
	PriceMult = 0.25,	// of the man's usual hiring price
	Pending = false,
	Checked = false		// a captive this origin can recruit was found for the pending event
};

// Creates the captive in the temporary roster: a background the game can hire (::Const.CharacterBackgrounds) that
// the campaign's origin also allows. The origin gets its say as in a town's hiring roster (settlement.updateRoster):
// onUpdateDraftList may add backgrounds (Cultists), onUpdateHiringRoster removes the men it won't take
// (Peasant Militia: lowborn only; also modded origins). Returns null when the origin allows none.
::RR.FreedCaptives.createCaptive <- function()
{
	local roster = ::World.getTemporaryRoster();
	local origin = ::World.Assets.getOrigin();
	local backgrounds = clone ::Const.CharacterBackgrounds;
	origin.onUpdateDraftList(backgrounds);
	for (local i = backgrounds.len() - 1; i > 0; i--)
	{
		local j = ::Math.rand(0, i);
		local b = backgrounds[i];
		backgrounds[i] = backgrounds[j];
		backgrounds[j] = b;
	}

	// Each background is tried once, in random order, until the origin keeps the man
	foreach (background in backgrounds)
	{
		roster.clear();
		local dude = roster.create("scripts/entity/tactical/player");
		dude.setStartValuesEx([background]);
		origin.onUpdateHiringRoster(roster);
		foreach (bro in roster.getAll())
		{
			if (bro.getID() == dude.getID())
				return dude;
		}
	}
	roster.clear();
	return null;
}

// The event only fires when the origin can recruit some captive at all (checked once per pending event)
::RR.FreedCaptives.isPossible <- function()
{
	if (!this.Pending)
		return false;
	if (this.Checked)
		return true;
	local found = this.createCaptive() != null;
	::World.getTemporaryRoster().clear();
	if (found)
		this.Checked = true;
	else
		this.Pending = false;
	return found;
}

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
		{
			this.Pending = true;
			this.Checked = false;
		}
	}
}

::RR.HooksMod.hook("scripts/events/event_manager", function(q) {
	q.create = @(__original) { function create()
	{
		__original();
		this.addSpecialEvent("event.rr_freed_captive");
	}}.create;
});
