// Campaign-wide state of the retinue and how it is saved.
//
// Saving goes through MSU flags (stored in World.Flags), never into the vanilla save stream. So a save made with
// this mod still loads without it: the slots then hold unknown follower IDs, which the base game simply skips.

::RR.State <- {
	Swaps = 0		// how often a follower was replaced; each time makes hiring cost SwapCostIncrease more
};

// Slot the hire screen is filling right now (set when the hire screen opens, rr/hooks/campfire.nut)
::RR.HireSlot <- 0;

::RR.getHireCost <- function()
{
	local slot = ::Math.min(::Math.max(0, ::RR.HireSlot), ::RR.Const.HireCost.len() - 1);
	return ::RR.Const.HireCost[slot] + ::RR.State.Swaps * ::RR.Const.SwapCostIncrease;
}

::RR.resetState <- function()
{
	::RR.State.Swaps = 0;
	foreach (follower in ::World.Retinue.getRRFollowers())
		follower.resetState();
}

// Called right before the world is saved (rr/hooks/world_state.nut)
::RR.saveState <- function()
{
	local followers = {};
	foreach (follower in ::World.Retinue.getRRFollowers())
		followers[follower.getID()] <- follower.getStateTable();

	::RR.Mod.Serialization.flagSerialize("State", {
		Version = 1,
		Swaps = ::RR.State.Swaps,
		Followers = followers
	});
}

// Called while the world loads, after the retinue slots were read (rr/hooks/retinue_manager.nut)
::RR.loadState <- function()
{
	::RR.resetState();
	local saved = ::RR.Mod.Serialization.flagDeserialize("State", null);
	if (saved == null)
		return;		// a campaign started without this mod: everyone starts fresh

	::RR.State.Swaps = saved.Swaps;
	foreach (follower in ::World.Retinue.getRRFollowers())
	{
		if (follower.getID() in saved.Followers)
			follower.setStateTable(saved.Followers[follower.getID()]);
	}
}

// A follower finished a goal step and earned a perk point. Phase 2 shows the popup / story event here.
::RR.onStepFinished <- function( _follower, _stepIndex, _isTierUp )
{
	::logInfo("Reforged Retinue: " + _follower.getName() + " finished step " + (_stepIndex + 1) + (_isTierUp ? ", now " + _follower.getTierName() : ""));
}

// A perk became active (learned while in a slot, or brought along when hired).
// Reforged reveals the details of open contracts when the old Agent is hired; Informants takes over that job.
::RR.onPerkGained <- function( _follower, _perkID )
{
	if (_perkID != "informants")
		return;

	foreach (contract in ::World.Contracts.getOpenContracts())
	{
		if ("RF_fakeStart" in contract)		// added by Reforged
			contract.RF_fakeStart();
	}
}
