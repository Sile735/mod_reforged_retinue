// Base class of the six Reforged Retinue followers. Each follower script only picks its data from ::RR.Followers.
//
// State (saved through MSU flags, see rr/state.nut, never in the vanilla save stream):
//  - Owned: learned perks (the base ability is always owned)
//  - Progress: goal ID -> progress, Paid: indices of steps that already paid their perk point
//  - Memory: sets some goals count (visited settlements, landscapes, food kinds, ...): key -> { item -> true }
//  - Origin: which of the three stories this follower tells (picked from the campaign seed)
//  - WasHired: hired at least once (perks and progress are kept when the follower is dismissed)
//  - Discovered: met in a tavern; only then can the follower be hired (rr/tavern.nut)
this.rr_follower <- this.inherit("scripts/retinue/follower", {
	m = {
		Def = null,
		Owned = null,
		Progress = null,
		Paid = null,
		Memory = null,
		Origin = -1,
		WasHired = false,
		Discovered = false
	},

	function create()
	{
		this.follower.create();
		this.m.Owned = {};
		this.m.Progress = {};
		this.m.Paid = {};
		this.m.Memory = {};
	}

	// Called by each follower script with its entry from ::RR.Followers
	function setDef( _def )
	{
		this.m.Def = _def;
		this.m.ID = _def.ID;
		this.m.Name = _def.Name;
		this.m.Description = _def.Description;
		this.m.Requirements = [];
		this.resetState();
	}

	function getDef()
	{
		return this.m.Def;
	}

	// Back to a fresh Apprentice: only the base ability, no progress. Used on create and for a new campaign.
	function resetState()
	{
		this.m.Owned = {};
		this.m.Progress = {};
		this.m.Paid = {};
		this.m.Memory = {};
		this.m.Origin = -1;
		this.m.WasHired = false;
		this.m.Discovered = false;
		foreach (perk in this.m.Def.Perks)
		{
			if ("IsBase" in perk && perk.IsBase)
				this.m.Owned[perk.ID] <- true;
		}
	}

	// ----- Origin -----

	// The campaign seed picks one of the three origins, so it differs between campaigns but never within one
	function getOriginIndex()
	{
		if (this.m.Origin >= 0)
			return this.m.Origin;

		local key = ::World.Assets.getSeedString() + this.m.ID;
		local hash = 0;
		for (local i = 0; i < key.len(); i++)
			hash = (hash * 31 + key[i]) % 1000003;
		return hash % this.m.Def.Origins.len();
	}

	function getOrigin()
	{
		return this.m.Def.Origins[this.getOriginIndex()];
	}

	function getImage()
	{
		return this.getOrigin().Portrait;
	}

	// ----- Perks -----

	function getPerkDef( _perkID )
	{
		foreach (perk in this.m.Def.Perks)
		{
			if (perk.ID == _perkID)
				return perk;
		}
		return null;
	}

	function hasPerk( _perkID )
	{
		return _perkID in this.m.Owned;
	}

	function getLearnedCount()
	{
		return this.m.Owned.len();
	}

	// Points earned = finished goal steps; the base ability is free, so spent = learned - 1
	function getEarnedPoints()
	{
		return this.m.Paid.len();
	}

	function getFreePoints()
	{
		return this.getEarnedPoints() - (this.getLearnedCount() - 1);
	}

	function canLearn( _perkID )
	{
		local perk = this.getPerkDef(_perkID);
		if (perk == null || this.hasPerk(_perkID) || this.getFreePoints() <= 0)
			return false;

		foreach (need in perk.Needs)
		{
			if (!this.hasPerk(need))
				return false;
		}
		return true;
	}

	function learnPerk( _perkID )
	{
		if (!this.canLearn(_perkID))
			return false;

		this.m.Owned[_perkID] <- true;
		if (::World.Retinue.isInSlot(this.m.ID))
		{
			::World.Assets.resetToDefaults();	// apply the new perk right away
			::RR.onPerkGained(this, _perkID);
		}
		return true;
	}

	// ----- Tiers -----

	function getTier()
	{
		local earned = this.getEarnedPoints();
		local tier = 0;
		foreach (i, points in ::RR.Const.TierPoints)
		{
			if (earned >= points)
				tier = i;
		}
		return tier;
	}

	function getTierName()
	{
		return ::RR.Const.TierNames[this.getTier()];
	}

	// ----- Goals -----

	function getGoalProgress( _goalID )
	{
		return _goalID in this.m.Progress ? this.m.Progress[_goalID] : 0;
	}

	function isGoalDone( _goal )
	{
		return this.getGoalProgress(_goal.ID) >= this.getGoalMax(_goal);
	}

	function isStepDone( _stepIndex )
	{
		foreach (goal in this.m.Def.Steps[_stepIndex])
		{
			if (!this.isGoalDone(goal))
				return false;
		}
		return true;
	}

	function getGoalDef( _goalID )
	{
		foreach (step in this.m.Def.Steps)
		{
			foreach (goal in step)
			{
				if (goal.ID == _goalID)
					return goal;
			}
		}
		return null;
	}

	// How much a goal needs (1 for every goal while ::RR.Const.PlaytestGoals is on)
	function getGoalMax( _goal )
	{
		return ::RR.Const.PlaytestGoals ? 1 : _goal.Max;
	}

	function hasGoal( _goalID )
	{
		return this.getGoalDef(_goalID) != null;
	}

	// A goal with After ("Slay 5 MORE champions") only starts counting once that other goal is done
	function isGoalCounting( _goalID )
	{
		local goal = this.getGoalDef(_goalID);
		if (goal == null)
			return false;
		if ("After" in goal && !this.isGoalDone(this.getGoalDef(goal.After)))
			return false;
		return true;
	}

	// Adds progress to a goal (counters: battles won, crowns paid, ...)
	function addGoalProgress( _goalID, _amount = 1 )
	{
		if (!this.isGoalCounting(_goalID))
			return;
		this.setGoalProgress(_goalID, this.getGoalProgress(_goalID) + _amount);
	}

	// Adds _item to the set _key; returns the size of the set (used for "visit 12 settlements", "every landscape", ...)
	function remember( _key, _item )
	{
		if (!(_key in this.m.Memory))
			this.m.Memory[_key] <- {};
		this.m.Memory[_key][_item.tostring()] <- true;		// string keys keep the saved data simple
		return this.m.Memory[_key].len();
	}

	function getMemory( _key )
	{
		return _key in this.m.Memory ? this.m.Memory[_key] : {};
	}

	// Sets progress directly (states: "have 16 men", "own 3 named items"). Progress never goes back down,
	// so a goal that was reached once stays reached.
	function setGoalProgress( _goalID, _value )
	{
		local goal = this.getGoalDef(_goalID);
		if (goal == null || !this.isGoalCounting(_goalID) || _value <= this.getGoalProgress(_goalID))
			return;

		this.m.Progress[_goalID] <- ::Math.min(_value, this.getGoalMax(goal));
		this.checkSteps();
	}

	// Pays a perk point for every finished step that hasn't paid yet, and reports tier-ups
	function checkSteps()
	{
		foreach (i, step in this.m.Def.Steps)
		{
			if (i in this.m.Paid || !this.isStepDone(i))
				continue;

			local tierBefore = this.getTier();
			this.m.Paid[i] <- true;
			::RR.onStepFinished(this, i, this.getTier() > tierBefore);
		}
	}

	// ----- Hiring -----

	// The cheapest base-game price of the three merged followers, plus the swap surcharge (::RR.getHireCost)
	function getCost()
	{
		return ::RR.getHireCost(this);
	}

	function onHired()
	{
		if (!this.m.WasHired)
		{
			this.m.Origin = this.getOriginIndex();	// fix the story from now on
			::RR.onFirstHire(this);
		}
		this.m.WasHired = true;
	}

	// The hire screen lists the perks learned so far
	function getEffects()
	{
		local ret = [this.getTierName() + " (" + this.getLearnedCount() + " of " + this.m.Def.Perks.len() + " perks)"];
		foreach (perk in this.m.Def.Perks)
		{
			if (this.hasPerk(perk.ID))
				ret.push(perk.Name + ": " + perk.Description);
		}
		return ret;
	}

	// Followers have to be found in a tavern before they can be hired
	function isDiscovered()
	{
		return this.m.Discovered;
	}

	function setDiscovered()
	{
		this.m.Discovered = true;
	}

	function isUnlocked()
	{
		return this.m.Discovered;
	}

	// The hire screen shows this as the follower's requirement while it is locked
	function getRequirements()
	{
		return [{ IsSatisfied = this.m.Discovered, Text = "Found in a tavern: buy your men a round, then look for followers" }];
	}

	// The base class expects followers to reset an unlock flag here; ours have no requirements
	function onEvaluate()
	{
	}

	function onUpdate()
	{
		::RR.PerkEffects[this.m.ID](this, ::World.Assets);
	}

	// Daily wage (flat, see ::RR.Const.Upkeep). Called only for followers in a slot.
	function onNewDay()
	{
		local wage = ::Math.min(::RR.getUpkeep(this.m.ID).Wage, ::Math.max(0, ::World.Assets.getMoney()));
		::World.Assets.addMoney(-wage);
	}

	function getTooltip()
	{
		local ret = [
			{ id = 1, type = "title", text = this.getName() },
			{ id = 2, type = "description", text = this.getOrigin().Name + ", " + this.getOrigin().Title + ". " + this.getTierName() + "."
				// Upkeep on the next line of the name section: "Paid [coin]20, eats [food]2.5 daily" (food icon sized in css)
				+ "\nPaid [img]gfx/ui/tooltips/money.png[/img]" + ::RR.getUpkeep(this.m.ID).Wage
				+ ", eats [img]gfx/ui/icons/asset_food.png[/img]" + ::RR.getUpkeep(this.m.ID).Food + " daily" }
		];
		foreach (i, effect in this.getEffects())
		{
			if (i == 0)
				continue;
			ret.push({ id = 10 + i, type = "text", icon = "ui/icons/special.png", text = effect });
		}
		ret.push({ id = 3, type = "hint", icon = "ui/icons/mouse_left_button.png", text = "Open Hiring Screen to replace" });
		// The Fence's Mobile Shop: right-click the seat for the Taxidermist (rr/ui/follower_screen.nut)
		if (this.m.ID == "follower.rr_fence" && ::RR.MobileShop.isAvailable())
			ret.push({ id = 4, type = "hint", icon = "ui/icons/mouse_right_button.png", text = "Open the Taxidermist" });
		return ret;
	}

	// ----- Saving: nothing goes into the vanilla stream (rr/state.nut saves through MSU flags) -----

	function onSerialize( _out )
	{
	}

	function onDeserialize( _in )
	{
	}

	function getStateTable()
	{
		local owned = [];
		foreach (id, _ in this.m.Owned)
			owned.push(id);
		local paid = [];
		foreach (i, _ in this.m.Paid)
			paid.push(i);
		return {
			Owned = owned,
			Progress = clone this.m.Progress,
			Paid = paid,
			Memory = clone this.m.Memory,
			Origin = this.m.Origin,
			WasHired = this.m.WasHired,
			Discovered = this.m.Discovered
		};
	}

	function setStateTable( _t )
	{
		this.resetState();
		foreach (id in _t.Owned)
		{
			if (id in ::RR.RenamedPerks)			// perks replaced in a later version carry over
				id = ::RR.RenamedPerks[id];
			if (this.getPerkDef(id) != null)		// perks removed in a later version are dropped
				this.m.Owned[id] <- true;
		}
		foreach (id, value in _t.Progress)
		{
			if (this.hasGoal(id))
				this.m.Progress[id] <- value;
		}
		foreach (i in _t.Paid)
		{
			if (i < this.m.Def.Steps.len())
				this.m.Paid[i] <- true;
		}
		if ("Memory" in _t)
			this.m.Memory = _t.Memory;
		this.m.Origin = _t.Origin;
		this.m.WasHired = _t.WasHired;
		// Saves from before taverns existed: anyone hired before counts as found
		this.m.Discovered = ("Discovered" in _t && _t.Discovered) || this.m.WasHired;
	}
});
