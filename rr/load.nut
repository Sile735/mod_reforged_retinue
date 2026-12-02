// Reforged Retinue - loads every part of the mod in order.

// Numbers and follower data (perks, goal steps, stories)
::include("rr/config/config.nut");
foreach (file in ::IO.enumerateFiles("rr/config/followers"))
	::include(file);
::include("rr/config/layouts.nut");

// Old follower IDs answered per perk, perk effects, campaign state and saving
::include("rr/compat.nut");
::include("rr/perks/effects.nut");
::include("rr/state.nut");
::include("rr/tavern.nut");

// Goal tracking: the API, then the game events that feed it
::include("rr/goals/goals.nut");
foreach (file in ::IO.enumerateFiles("rr/goals/hooks"))
	::include(file);

// Hooks
foreach (file in ::IO.enumerateFiles("rr/hooks"))
	::include(file);

// The follower screen in the camp (perk tree, story, goals)
::include("rr/ui/follower_screen.nut");
::Hooks.registerJS("ui/mods/rr/follower_screen.js");
::Hooks.registerCSS("ui/mods/rr/css/follower_screen.css");

// The tavern's "Look for Followers" button
::Hooks.registerJS("ui/mods/rr/tavern.js");
::Hooks.registerCSS("ui/mods/rr/css/tavern.css");

// The camp's hire screen: "Person - The Role"
::Hooks.registerJS("ui/mods/rr/hire.js");
::Hooks.registerCSS("ui/mods/rr/css/hire.css");
