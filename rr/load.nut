// Reforged Retinue - loads every part of the mod in order.

// Numbers and follower data (perks, goal steps, stories)
::include("rr/config/config.nut");
foreach (file in ::IO.enumerateFiles("rr/config/followers"))
	::include(file);

// Old follower IDs answered per perk, perk effects, campaign state and saving
::include("rr/compat.nut");
::include("rr/perks/effects.nut");
::include("rr/state.nut");

// Hooks
foreach (file in ::IO.enumerateFiles("rr/hooks"))
	::include(file);
