// Campaign-wide state of the retinue and how it is saved.
//
// Saving goes through MSU flags (stored in World.Flags), never into the vanilla save stream. So a save made with
// this mod still loads without it: the slots then hold unknown follower IDs, which the base game simply skips.

::RR.State <- {
	Swaps = 0,				// how often a follower was replaced; each time makes hiring cost SwapCostIncrease more
	CrisesDefeated = 0,		// crises ended so far (Statistics flag GreaterEvilsDefeated), for "Win a late-game crisis"
	TavernSearches = 0,		// times the company looked for followers in a tavern; each makes the next search likelier
	LastSearchDay = -1		// day of the last search (one search a day)
};

// Half the cheapest base-game price among the followers _follower merges (Pathfinder 1250, Steward 1500,
// Armorer 1500, Herald 1000, Fence 1250, Warden 1000), plus SwapCostIncrease for every follower replaced so far
::RR.getHireCost <- function( _follower )
{
	local cheapest = null;
	foreach (id in _follower.getDef().Merges)
	{
		local price = id in ::RR.OldFollowers ? ::RR.OldFollowers[id].getCost() : ::RR.Const.FallbackPrices[id];
		if (cheapest == null || price < cheapest)
			cheapest = price;
	}
	return ::Math.floor(cheapest * ::RR.Const.HirePriceMult) + ::RR.State.Swaps * ::RR.Const.SwapCostIncrease;
}

::RR.resetState <- function()
{
	::RR.State.Swaps = 0;
	::RR.State.TavernSearches = 0;
	::RR.State.LastSearchDay = -1;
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
	::RR.News.push({ Follower = _follower, Step = _stepIndex, IsTierUp = _isTierUp, IsIntro = false });
}

// A follower is hired for the first time: the opening chapter of its story
::RR.onFirstHire <- function( _follower )
{
	::RR.News.push({ Follower = _follower, Step = -1, IsTierUp = false, IsIntro = true });
}

// "Discover 5 locations on your own and win 5 battles against beasts"
::RR.describeStep <- function( _follower, _stepIndex )
{
	local parts = [];
	foreach (goal in _follower.getDef().Steps[_stepIndex])
		parts.push(goal.Text.slice(0, 1).tolower() + goal.Text.slice(1));
	local ret = parts[0];
	for (local i = 1; i < parts.len(); i++)
		ret += " and " + parts[i];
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

// A recruit joined the company (town hire screen). Signing Bonus (phase 4) acts here.
::RR.onRecruitHired <- function( _bro )
{
}
