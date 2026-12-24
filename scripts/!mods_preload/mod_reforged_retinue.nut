// Reforged Retinue - preload / registration
// Replaces the 18 base-game followers with 6 merged followers (Pathfinder, Marshal, Armorer, Herald, Fence, Warden).
// Each follower has 9 perks (a base ability + 8 to learn), earns perk points by finishing goals, rises through
// five tiers (Apprentice to Legendary) and has a story that unfolds as it does.
// Design: see the README.

::RR <- {
	ID = "mod_reforged_retinue",
	Name = "Reforged Retinue",
	Version = "0.2.21",	// keep in sync with the GitHub release tag
	GitHubURL = "https://github.com/Sile735/mod_reforged_retinue"
};

local requiredMods = [
	"mod_msu",
	"mod_reforged >= 0.9.0"
];

::RR.HooksMod <- ::Hooks.register(::RR.ID, ::RR.Version, ::RR.Name);
::RR.HooksMod.require(requiredMods);
// Mods that change the base-game followers or retinue, which this mod replaces
::RR.HooksMod.conflictWith([
	"mod_retinue_ups [Promotes the base-game followers, which Reforged Retinue replaces]",
	"mod_more_followers [Adds base-game style followers; Reforged Retinue replaces the retinue]",
	"tnf_expandedRetinue [Changes the base-game retinue, which Reforged Retinue replaces]"
]);

// Mods that don't register with hooks are found by their file name in the data folder (as Reforged does).
// Better Cart and Quartermaster overwrites the whole retinue manager; its features are part of this mod.
::RR.checkConflictWithFilename <- function()
{
	local conflicts = {
		mod_bettercartandquartermaster = "Better Cart and Quartermaster is not compatible with Reforged Retinue: its bigger cart and Quartermaster are already part of Reforged Retinue. Remove it from your data folder."
	};
	foreach (filePath in ::IO.enumerateFiles("data/"))
	{
		foreach (filename, reason in conflicts)
		{
			if (filePath.find("data/" + filename) != null)
				::Hooks.errorAndQuit(reason);
		}
	}
}

// ">" = load AFTER these mods. Version constraints are stripped down to the mod ID.
local queueLoadOrder = [];
foreach (requirement in requiredMods)
{
	local idx = requirement.find(" ");
	queueLoadOrder.push(">" + (idx == null ? requirement : requirement.slice(0, idx)));
}
// Optional mods we hook into when present: load after them (ignored when they aren't installed)
queueLoadOrder.push(">mod_EIMO");	// repairs at a nearby smith from the inventory screen count for the Armorer

::RR.HooksMod.queue(queueLoadOrder, function() {
	::RR.checkConflictWithFilename();
	::RR.Mod <- ::MSU.Class.Mod(::RR.ID, ::RR.Version, ::RR.Name);

	// In-game "new version available" notification via MSU
	::RR.Mod.Registry.addModSource(::MSU.System.Registry.ModSourceDomain.GitHub, ::RR.GitHubURL);
	::RR.Mod.Registry.setUpdateSource(::MSU.System.Registry.ModSourceDomain.GitHub);

	::include("rr/load.nut");
});
