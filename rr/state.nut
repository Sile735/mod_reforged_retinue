// Campaign-wide state of the retinue and how it is saved.
//
// Saving goes through MSU flags (stored in World.Flags), never into the vanilla save stream. So a save made with
// this mod still loads without it: the slots then hold unknown follower IDs, which the base game simply skips.

::RR.State <- {
	Swaps = 0,				// how often a follower was replaced; once any was, hiring costs SwapCostIncrease more
	CrisesDefeated = 0,		// crises ended so far (Statistics flag GreaterEvilsDefeated), for "Win a late-game crisis"
	TavernSearches = 0,		// times the company looked for followers in a tavern; each makes the next search likelier
	LastSearchDay = -1,		// day of the last search (one search a day)
	LastCrierDay = -1,		// day the Herald's Town Crier last paid out (once a day)
	CampHours = 0,			// hours camped in a row, for the Warden's 2-hour camp work (Bandage Kits, Camp Kitchen)
	LastSwapTime = -1.0		// game time (virtual seconds) of the last swap of one follower for another
};

// Hours left before followers can be swapped again (0 when free to swap)
::RR.getSwapCooldownHours <- function()
{
	if (::RR.State.LastSwapTime < 0)
		return 0;
	local hour = ::World.getTime().SecondsPerDay / 24.0;
	local left = ::RR.State.LastSwapTime + ::RR.Const.SwapCooldownHours * hour - ::Time.getVirtualTimeF();
	return left <= 0 ? 0 : ::Math.ceil(left / hour);
}

// The follower's price (::RR.Const.HirePrices), plus SwapCostIncrease once any follower has been replaced
// (it doesn't stack: one replacement or ten, the surcharge is the same)
::RR.getHireCost <- function( _follower )
{
	return ::RR.Const.HirePrices[_follower.getID()] + (::RR.State.Swaps > 0 ? ::RR.Const.SwapCostIncrease : 0);
}

::RR.resetState <- function()
{
	::RR.State.Swaps = 0;
	::RR.State.TavernSearches = 0;
	::RR.State.LastSearchDay = -1;
	::RR.State.LastCrierDay = -1;
	::RR.State.CampHours = 0;
	::RR.State.LastSwapTime = -1.0;
	::RR.State.CrisesDefeated = ::World.Statistics.getFlags().getAsInt("GreaterEvilsDefeated");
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
		CrisesDefeated = ::RR.State.CrisesDefeated,
		TavernSearches = ::RR.State.TavernSearches,
		LastSearchDay = ::RR.State.LastSearchDay,
		LastCrierDay = ::RR.State.LastCrierDay,
		LastSwapTime = ::RR.State.LastSwapTime,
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
	if ("CrisesDefeated" in saved)
		::RR.State.CrisesDefeated = saved.CrisesDefeated;
	if ("TavernSearches" in saved)
		::RR.State.TavernSearches = saved.TavernSearches;
	if ("LastSearchDay" in saved)
		::RR.State.LastSearchDay = saved.LastSearchDay;
	if ("LastCrierDay" in saved)
		::RR.State.LastCrierDay = saved.LastCrierDay;
	if ("LastSwapTime" in saved)
		::RR.State.LastSwapTime = saved.LastSwapTime;
	foreach (follower in ::World.Retinue.getRRFollowers())
	{
		if (follower.getID() in saved.Followers)
			follower.setStateTable(saved.Followers[follower.getID()]);
	}
}

// News waiting to be shown on the world map (scripts/events/events/special/rr_follower_news_event.nut). Not saved:
// news still waiting when the game is saved is simply not shown, the perk point itself is kept.
::RR.News <- [];

// A follower finished a goal step and earned a perk point: a short note, or the next story chapter on a tier-up
::RR.onStepFinished <- function( _follower, _stepIndex, _isTierUp )
{
	// The tier is kept with the news, so two tier-ups waiting together each tell their own chapter
	::RR.News.push({ Follower = _follower, Step = _stepIndex, IsTierUp = _isTierUp, IsIntro = false, Tier = _follower.getTier() });
}

// A follower is hired for the first time: the opening chapter of its story
::RR.onFirstHire <- function( _follower )
{
	::RR.News.push({ Follower = _follower, Step = -1, IsTierUp = false, IsIntro = true, Tier = 0 });
}

// "Discover 5 locations on your own and win 5 battles against beasts"
::RR.describeStep <- function( _follower, _stepIndex )
{
	local parts = [];
	foreach (goal in _follower.getDef().Steps[_stepIndex])
		parts.push(goal.Text.slice(0, 1).tolower() + goal.Text.slice(1));
	local ret = parts[0];
	for (local i = 1; i < parts.len(); i++)
		ret += (i == parts.len() - 1 ? " and " : ", ") + parts[i];
	return ret;
}

::RR.getArticle <- function( _word )
{
	return "AEIOU".find(_word.slice(0, 1)) != null ? "an" : "a";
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

// ::RR.onRecruitHired (a recruit joined the company): rr/hooks/perks_marshal.nut
