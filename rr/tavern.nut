// Followers are found in taverns. Buying the men a round can open the "Look for Followers" button
// (1 round: 75%, 2 rounds: 90%, 3 rounds: certain), and each search may turn up one follower not yet found.
// The chance grows with the company's renown and with every search made, and drops with every follower already
// found: about 2-3 are found in the first five nights, all six after about 12-14 nightly searches.
::RR.Tavern <- {
	// Chance that the button has opened after 1, 2, 3 rounds in the same tavern
	OpenChance = [75, 90, 100],

	// Search chance in % = Base + renown / RenownPerPoint + PerSearch x searches made (this one included)
	//   - PerFound x followers already found, between Min and Max
	SearchBase = 20,
	SearchRenownPerPoint = 30,
	SearchPerSearch = 5,
	SearchMax = 95,
	SearchPerFound = 15,	// each follower found makes the next one harder to find
	SearchMin = 5,

	// After a search, the next one has to wait this many days
	CooldownDays = 1,

	// Colour of the person's name in a search result
	NameColor = "#e9c77d",

	// This visit: which tavern, rounds bought there, rounds it takes to open the button (rolled on the first round)
	Visit = { SettlementID = -1, Rounds = 0, Needed = 0, IsOpen = false }
};

::RR.Tavern.getUndiscovered <- function()
{
	local ret = [];
	foreach (follower in ::World.Retinue.getRRFollowers())
	{
		if (!follower.isDiscovered())
			ret.push(follower);
	}
	return ret;
}

// A different tavern (or the first one) starts a fresh visit
::RR.Tavern.enter <- function( _tavern )
{
	local id = _tavern.getSettlement().getID();
	if (this.Visit.SettlementID != id)
		this.Visit = { SettlementID = id, Rounds = 0, Needed = 0, IsOpen = false };
}

// The men got a round: maybe the button opens
::RR.Tavern.onRoundBought <- function( _tavern )
{
	this.enter(_tavern);
	if (this.Visit.IsOpen)
		return;

	if (this.Visit.Needed == 0)
	{
		local roll = ::Math.rand(1, 100);
		this.Visit.Needed = this.OpenChance.len();
		foreach (i, chance in this.OpenChance)
		{
			if (roll <= chance)
			{
				this.Visit.Needed = i + 1;
				break;
			}
		}
	}

	this.Visit.Rounds++;
	if (this.Visit.Rounds >= this.Visit.Needed)
		this.Visit.IsOpen = true;
}

// One search a day: true while today's search has been made
::RR.Tavern.isOnCooldown <- function()
{
	return ::RR.State.LastSearchDay >= 0 && ::World.getTime().Days < ::RR.State.LastSearchDay + this.CooldownDays;
}

::RR.Tavern.canSearch <- function( _tavern )
{
	this.enter(_tavern);
	return this.Visit.IsOpen && !this.isOnCooldown() && this.getUndiscovered().len() > 0;
}

// Shown next to the button (short: the footer has room for two lines)
::RR.Tavern.getHint <- function( _tavern )
{
	this.enter(_tavern);
	if (this.getUndiscovered().len() == 0)
		return "Every follower has been found.";
	if (this.isOnCooldown())
	{
		// Already searched today: a different brush-off each time
		return ::MSU.Array.rand([
			"Nobody here worth meeting tonight.",
			"The tavern is mostly empty. No followers here.",
			"Only drunks and dice players tonight.",
			"The same tired faces as before. Try tomorrow.",
			"Nobody new has come in since you last asked."
		]);
	}
	if (this.Visit.IsOpen)
		return "Tongues are loose. Look around!";
	if (this.Visit.Rounds > 0)
		return "Not lively enough yet. Buy another round.";
	return "Buy your men a round first.";
}

::RR.Tavern.getSearchChance <- function()
{
	local found = ::World.Retinue.getRRFollowers().len() - this.getUndiscovered().len();
	local chance = this.SearchBase + ::World.Assets.getBusinessReputation() / this.SearchRenownPerPoint + this.SearchPerSearch * (::RR.State.TavernSearches + 1)
		- this.SearchPerFound * found;
	return ::Math.max(this.SearchMin, ::Math.min(this.SearchMax, chance));
}

// "Look for Followers": returns the text to show. Closes the button again until the next rounds.
::RR.Tavern.search <- function( _tavern )
{
	if (!this.canSearch(_tavern))
		return null;

	local chance = this.getSearchChance();
	::RR.State.TavernSearches++;
	::RR.State.LastSearchDay = ::World.getTime().Days;
	this.Visit = { SettlementID = _tavern.getSettlement().getID(), Rounds = 0, Needed = 0, IsOpen = false };

	local intro = ::MSU.Array.rand([
		"You leave the men to their cups and work the room, buying an ale here, asking a question there.",
		"While the men sing badly in the corner, you make your way from table to table, asking who might be looking for work that isn't swinging a sword.",
		"You let it be known over the noise that the company is hiring more than sellswords, and wait to see who comes over."
	]);

	local candidates = this.getUndiscovered();
	if (::Math.rand(1, 100) > chance)
	{
		return intro + "\n\n" + ::MSU.Array.rand([
			"A tinker, a drunk and a man who swears he once guarded a king. None of them are worth the coin. Maybe another night.",
			"Plenty of talk, little substance. Whoever you're looking for isn't drinking here tonight.",
			"A few curious looks, one offer to sell you a three-legged mule. Nobody you'd trust with the company's business."
		]);
	}

	local follower = ::MSU.Array.rand(candidates);
	follower.setDiscovered();
	local origin = follower.getOrigin();
	// The person found stands out in gold, the follower they become in green
	local who = "[color=" + this.NameColor + "]" + origin.Name + ", " + origin.Title + "[/color]";
	local role = "[color=" + ::Const.UI.Color.PositiveValue + "]" + follower.getName() + "[/color]";
	return intro + "\n\n" + ::MSU.Array.rand([
		"At a table near the fire you find " + who + ". After a long talk and a longer drink, you shake hands.",
		"Someone taps you on the shoulder: " + who + " has heard of the company and wants to hear your terms.",
		"In the quietest corner sits " + who + ". It takes some convincing, but in the end you have a deal."
	]) + "\n\n" + role + " can now be hired at your camp, in the Retinue.";
}
