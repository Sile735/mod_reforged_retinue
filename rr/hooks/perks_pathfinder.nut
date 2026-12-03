// The Pathfinder's perks that need their own hooks: Owl Watch, Treasure Hunter, Cartographer.
// (Travel speed, Keen Eyes and Tracker work through the asset manager: rr/perks/effects.nut.)

::RR.HooksMod.hook("scripts/entity/world/player_party", function(q) {
	// Owl Watch: night shrinks the sight radius only half as much.
	// The base game multiplies the radius by the world's visibility (1.0 by day, lower at night); this undoes half
	// of that loss.
	q.getVisionRadius = @(__original) { function getVisionRadius()
	{
		local ret = __original();
		if (!::RR.hasPerk("follower.rr_pathfinder", "owl_watch"))
			return ret;

		local light = ::World.getGlobalVisibilityMult();
		if (light <= 0 || light >= 1.0)
			return ret;
		return ret / light * (1.0 - (1.0 - light) * 0.5);
	}}.getVisionRadius;
});

::RR.HooksMod.hook("scripts/entity/world/location", function(q) {
	// Treasure Hunter: the tooltip of a location in sight tells whether a named item waits inside.
	// Named items are put into the location's loot when it spawns (location.onSpawned).
	q.getTooltip = @(__original) { function getTooltip()
	{
		local ret = __original();
		// The hint must never cost the player the whole tooltip: any error is logged and the tooltip shown without it
		try
		{
			local hint = ::RR.getTreasureHint(this);
			if (hint != null)
				ret.push(hint);
		}
		catch (e)
		{
			::logError("Reforged Retinue (Treasure Hunter) on " + this.getName() + ": " + e);
			::MSU.Log.printStackTrace();
		}
		return ret;
	}}.getTooltip;

	// Cartographer: locations are spotted from farther away. The base game sets an entity's visibility every update
	// (world_entity.onUpdate); a location that is easier to see is noticed from farther away.
	q.onUpdate = @(__original) { function onUpdate()
	{
		__original();
		if (::RR.CartographerActive && this.m.IsAlive && !this.isLocationType(::Const.World.LocationType.Settlement))
			this.setVisibility(this.m.VisibilityMult * ::Const.World.TerrainTypeVisibilityMult[this.getTile().Type] * ::RR.CartographerVisibility);
	}}.onUpdate;
});

// Treasure Hunter's tooltip line for a location, or null when it doesn't apply
::RR.getTreasureHint <- function( _location )
{
	if (_location.isAlliedWithPlayer() || _location.isHiddenToPlayer() || !::RR.hasPerk("follower.rr_pathfinder", "treasure_hunter"))
		return null;

	local player = ::World.State.getPlayer();
	if (player == null || ::RR.getDistance(_location, player) > player.getVisionRadius())
		return null;

	local loot = _location.getLoot();
	if (loot == null)
		return null;
	local treasure = false;
	foreach (item in loot.getItems())
	{
		if (item != null && (item.isItemType(::Const.Items.ItemType.Named) || item.isItemType(::Const.Items.ItemType.Legendary)))
			treasure = true;
	}
	return {
		id = 30,
		type = "hint",
		icon = "ui/icons/bag.png",
		text = treasure ? "Your Pathfinder spies a glint inside: something of rare make waits here." : "Your Pathfinder sees nothing here worth the risk but coin and scraps."
	};
}

// Map distance between two world entities (the units of the vision radius)
::RR.getDistance <- function( _a, _b )
{
	local a = _a.getPos(), b = _b.getPos();
	// The game's Math has no sqrt; pow(x, 0.5) is the same
	return ::Math.pow((a.X - b.X) * (a.X - b.X) + (a.Y - b.Y) * (a.Y - b.Y), 0.5);
}

// Cartographer also raises the visibility of the locations around the company twice a second, for locations the game
// doesn't update every frame
::RR.HooksMod.hook("scripts/entity/world/player_party", function(q) {
	q.m.RR_CartographerNextCheck <- 0.0;
	q.onUpdate = @(__original) { function onUpdate()
	{
		__original();
		if (!::RR.CartographerActive)
			return;
		local now = ::Time.getRealTimeF();
		if (now < this.m.RR_CartographerNextCheck)
			return;
		this.m.RR_CartographerNextCheck = now + 0.5;

		foreach (entity in ::World.getAllEntitiesAtPos(this.getPos(), this.getVisionRadius() * 2.0))
		{
			if (entity.isLocation() && entity.isAlive() && !entity.isLocationType(::Const.World.LocationType.Settlement))
				entity.setVisibility(entity.m.VisibilityMult * ::Const.World.TerrainTypeVisibilityMult[entity.getTile().Type] * ::RR.CartographerVisibility);
		}
	}}.onUpdate;
});

// Cartographer's state, refreshed with the assets (cheaper than checking the retinue in every location's update)
::RR.CartographerActive <- false;
::RR.CartographerVisibility <- 1.3;
::RR.HooksMod.hook("scripts/states/world/asset_manager", function(q) {
	q.resetToDefaults = @(__original) { function resetToDefaults()
	{
		__original();
		::RR.CartographerActive = ::RR.hasPerk("follower.rr_pathfinder", "cartographer");
	}}.resetToDefaults;
});
