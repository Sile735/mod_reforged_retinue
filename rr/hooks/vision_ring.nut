// While the Pathfinder is in a retinue slot, a faint shadow on the world map marks how far the company can see.
// It follows the real vision radius (terrain, time of day, camping).
// If the mod Vision Radius is installed, it already shows this all the time, so this part does nothing.

::RR.VisionRing <- {
	Sprite = "rr_vision_ring",
	Brush = "rr_vision_ring",
	BrushRadius = 500.0,	// radius of the circle in the image, in pixels: sprite scale = vision radius / this
	CheckInterval = 0.5,	// seconds between checks for the Pathfinder
	OtherModFound = null	// null until checked
};

// Vision Radius registers no known ID, so look for it by mod ID and by file name in the data folder
::RR.VisionRing.isOtherModInstalled <- function()
{
	if (this.OtherModFound != null)
		return this.OtherModFound;

	this.OtherModFound = false;
	foreach (id in ["mod_vision_radius", "mod_visionradius", "vision_radius"])
	{
		if (::Hooks.hasMod(id))
			this.OtherModFound = true;
	}
	if (!this.OtherModFound)
	{
		foreach (filePath in ::IO.enumerateFiles("data/"))
		{
			local name = filePath.tolower();
			if (name.find("vision_radius") != null || name.find("visionradius") != null || name.find("vision radius") != null)
			{
				this.OtherModFound = true;
				break;
			}
		}
	}
	return this.OtherModFound;
}

::RR.VisionRing.isActive <- function()
{
	if (this.isOtherModInstalled())
		return false;
	return ("Retinue" in ::World) && ::World.Retinue != null && ::World.Retinue.isInSlot("follower.rr_pathfinder");
}

::RR.HooksMod.hook("scripts/entity/world/player_party", function(q) {
	q.m.RR_VisionRingNextCheck <- 0.0;
	q.m.RR_VisionRingActive <- false;

	q.onInit = @(__original) { function onInit()
	{
		__original();
		if (::RR.VisionRing.isOtherModInstalled())
			return;

		local ring = this.addSprite(::RR.VisionRing.Sprite);
		ring.setBrush(::RR.VisionRing.Brush);
		ring.Visible = false;
		this.setSpriteColorization(::RR.VisionRing.Sprite, false);
		// Sprite scaling is left on, as on the game's own debug vision circle: with it off the circle changed size
		// with the zoom instead of staying fixed to the map
	}}.onInit;

	q.onUpdate = @(__original) { function onUpdate()
	{
		__original();
		if (!this.hasSprite(::RR.VisionRing.Sprite))
			return;

		local now = ::Time.getRealTimeF();
		if (now >= this.m.RR_VisionRingNextCheck)
		{
			this.m.RR_VisionRingNextCheck = now + ::RR.VisionRing.CheckInterval;
			this.m.RR_VisionRingActive = ::RR.VisionRing.isActive();
		}

		local ring = this.getSprite(::RR.VisionRing.Sprite);
		ring.Visible = this.m.RR_VisionRingActive;
		if (ring.Visible)
			ring.Scale = this.getVisionRadius() / ::RR.VisionRing.BrushRadius;
	}}.onUpdate;
});
