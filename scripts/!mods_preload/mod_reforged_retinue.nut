// Reforged Retinue - preload / registration
// Replaces the 18 base-game followers with 6 merged followers (Pathfinder, Steward, Armorer, Herald, Fence, Warden).
// Each follower has 9 perks (a base ability + 8 to learn), earns perk points by finishing goals, rises through
// five tiers (Apprentice to Legendary) and has a story that unfolds as it does.
// Design: see the README.

::RR <- {
	ID = "mod_reforged_retinue",
	Name = "Reforged Retinue",
	Version = "0.1.0",	// keep in sync with the GitHub release tag
	GitHubURL = "https://github.com/Sile735/mod_reforged_retinue"
};

local requiredMods = [
	"mod_msu",
	"mod_reforged >= 0.9.0"
];

::RR.HooksMod <- ::Hooks.register(::RR.ID, ::RR.Version, ::RR.Name);
::RR.HooksMod.require(requiredMods);
// Retinue Ups promotes the base-game followers, which this mod replaces
::RR.HooksMod.conflictWith("mod_retinue_ups");

// ">" = load AFTER these mods. Version constraints are stripped down to the mod ID.
local queueLoadOrder = [];
foreach (requirement in requiredMods)
{
	local idx = requirement.find(" ");
	queueLoadOrder.push(">" + (idx == null ? requirement : requirement.slice(0, idx)));
}

::RR.HooksMod.queue(queueLoadOrder, function() {
	::RR.Mod <- ::MSU.Class.Mod(::RR.ID, ::RR.Version, ::RR.Name);

	// In-game "new version available" notification via MSU
	::RR.Mod.Registry.addModSource(::MSU.System.Registry.ModSourceDomain.GitHub, ::RR.GitHubURL);
	::RR.Mod.Registry.setUpdateSource(::MSU.System.Registry.ModSourceDomain.GitHub);

	::include("rr/load.nut");
});
