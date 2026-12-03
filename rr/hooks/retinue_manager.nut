// The retinue manager: our six followers replace the base game's, slots open by renown, and old follower checks
// are answered per perk (rr/compat.nut).
::RR.HooksMod.hook("scripts/retinue/retinue_manager", function(q) {
	// The base game creates every script in scripts/retinue/followers/, ours included. Keep only ours as hireable;
	// the old ones stay available to the compatibility layer.
	q.create = @(__original) { function create()
	{
		__original();
		// A new world: nothing replaced, no crisis ended, no news (a loaded save restores its own state)
		::RR.State.Swaps = 0;
		::RR.State.CrisesDefeated = 0;
		::RR.State.TavernSearches = 0;
		::RR.State.LastSearchDay = -1;
		::RR.State.LastCrierDay = -1;
		::RR.State.CampHours = 0;
		::RR.State.LastSwapTime = -1.0;
		::RR.Tavern.Visit = { SettlementID = -1, Rounds = 0, Needed = 0, IsOpen = false };
		::RR.News.clear();

		local ours = [];
		foreach (follower in this.m.Followers)
		{
			if (follower.getID().find("follower.rr_") == 0)
				ours.push(follower);
			else
				::RR.OldFollowers[follower.getID()] <- follower;
		}
		this.m.Followers = ours;
	}}.create;

	q.getRRFollowers <- function()
	{
		return this.m.Followers;
	}

	q.getRRFollower <- function( _id )
	{
		foreach (follower in this.m.Followers)
		{
			if (follower.getID() == _id)
				return follower;
		}
		return null;
	}

	q.isInSlot <- function( _id )
	{
		foreach (follower in this.m.Slots)
		{
			if (follower != null && follower.getID() == _id)
				return true;
		}
		return false;
	}

	// Old follower IDs count as present when the merged follower has the matching perk
	q.hasFollower = @(__original) { function hasFollower( _id )
	{
		if (_id in ::RR.Compat)
			return ::RR.isCompatActive(_id);
		return __original(_id);
	}}.hasFollower;

	// Only the Bounty Hunter and the Cartographer are fetched to call their methods (champion and location rewards)
	q.getFollower = @(__original) { function getFollower( _id )
	{
		if (_id in ::RR.Compat)
			return ::RR.isCompatActive(_id) && _id in ::RR.OldFollowers ? ::RR.OldFollowers[_id] : null;
		return __original(_id);
	}}.getFollower;

	// Slots open at fixed renown (::RR.Const.SlotRenown) instead of the base game's reputation levels
	q.getNumberOfUnlockedSlots = @() { function getNumberOfUnlockedSlots()
	{
		local renown = ::World.Assets.getBusinessReputation();
		local unlocked = 0;
		foreach (needed in ::RR.Const.SlotRenown)
		{
			if (renown >= needed)
				unlocked++;
		}
		return ::Math.min(unlocked, this.m.Slots.len());
	}}.getNumberOfUnlockedSlots;

	// Copy of the base game with our slot unlocks
	q.getCurrentFollowersForUI = @() { function getCurrentFollowersForUI()
	{
		local ret = [];
		ret.resize(this.m.Slots.len());
		local unlocked = this.getNumberOfUnlockedSlots();

		foreach (i, follower in this.m.Slots)
		{
			if (follower != null)
				ret[i] = { Image = follower.getImage(), ID = follower.getID(), Slot = i };
			else if (i >= unlocked)
				ret[i] = { Image = "ui/campfire/locked_slot", ID = "locked", Slot = i };
			else
				ret[i] = { Image = "ui/campfire/free_slot", ID = "free", Slot = i };
		}
		return ret;
	}}.getCurrentFollowersForUI;

	// Replacing a follower makes every later hire more expensive; a newly hired follower fixes its story
	q.setFollower = @(__original) { function setFollower( _slot, _follower )
	{
		local previous = this.m.Slots[_slot];
		if (previous != null && (_follower == null || previous.getID() != _follower.getID()))
			::RR.State.Swaps++;
		// One follower swapped for another starts the swap cooldown (::RR.Const.SwapCooldownHours)
		if (previous != null && _follower != null && previous.getID() != _follower.getID())
			::RR.State.LastSwapTime = ::Time.getVirtualTimeF();

		if (::RR.isOurFollower(_follower))
			_follower.onHired();

		__original(_slot, _follower);

		// Perks the follower brings along take effect now (e.g. Informants reveals open contracts)
		if (::RR.isOurFollower(_follower))
		{
			foreach (perk in _follower.getDef().Perks)
			{
				if (_follower.hasPerk(perk.ID))
					::RR.onPerkGained(_follower, perk.ID);
			}
		}
	}}.setFollower;

	// The slots are read from the save here; our own state comes from MSU flags right after
	q.onDeserialize = @(__original) { function onDeserialize( _in )
	{
		__original(_in);
		::RR.loadState();
		::World.Assets.resetToDefaults();
	}}.onDeserialize;
});
