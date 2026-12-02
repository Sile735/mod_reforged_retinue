// The locked slot's tooltip names the renown it needs; the base game reads that from its own slot table,
// so it is rewritten here with ::RR.Const.SlotRenown.
::RR.HooksMod.hook("scripts/ui/screens/tooltip/tooltip_events", function(q) {
	q.onQueryFollowerTooltipData = @(__original) { function onQueryFollowerTooltipData( _followerID )
	{
		if (typeof _followerID != "integer" || _followerID >= ::RR.Const.SlotRenown.len())
			return __original(_followerID);

		local needed = ::RR.Const.SlotRenown[_followerID];

		// The renown title the company has at that amount, e.g. 'Competent'
		local title = ::Const.Strings.BusinessReputation[0];
		foreach (i, threshold in ::Const.BusinessReputation)
		{
			if (needed >= threshold)
				title = ::Const.Strings.BusinessReputation[i];
		}

		return [
			{ id = 1, type = "title", text = "Locked Seat" },
			{ id = 4, type = "description", text = "Your company lacks the renown necessary to hire more non-combat followers. Attain at least '" + title + "' (" + needed + ") renown in order to unlock this seat. Gain renown by completing ambitions and contracts, as well as by winning battles." }
		];
	}}.onQueryFollowerTooltipData;
});
