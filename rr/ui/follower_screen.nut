// The follower screen: clicking a follower in the camp opens its perk tree, story and goals
// (ui/mods/rr/follower_screen.js). This builds the data the screen shows and answers its buttons.
::RR.UI <- {};

::RR.UI.getFollowerData <- function( _f, _slot )
{
	local origin = _f.getOrigin();
	local layout = ::RR.Layouts[_f.getID()];

	local perks = [];
	foreach (perk in _f.getDef().Perks)
	{
		local needs = [];
		local reachable = true;	// every required perk learned
		foreach (id in perk.Needs)
		{
			needs.push(_f.getPerkDef(id).Name);
			if (!_f.hasPerk(id))
				reachable = false;
		}
		local place = perk.ID in layout ? layout[perk.ID] : { X = 50, Y = 50, Icon = "special" };
		perks.push({
			ID = perk.ID,
			Name = perk.Name,
			Flavor = "Flavor" in perk ? perk.Flavor : "",
			Description = perk.Description,
			Needs = perk.Needs,
			NeedsNames = needs,
			IsBase = "IsBase" in perk && perk.IsBase,
			Owned = _f.hasPerk(perk.ID),
			CanLearn = _f.canLearn(perk.ID),
			Reachable = reachable,
			X = place.X,
			Y = place.Y,
			Icon = place.Icon.find("/") != null ? place.Icon : "ui/icons/" + place.Icon + ".png"	// a full path for any other picture
		});
	}

	local steps = [];
	foreach (i, step in _f.getDef().Steps)
	{
		local goals = [];
		foreach (goal in step)
			goals.push({ Text = goal.Text, Progress = _f.getGoalProgress(goal.ID), Max = _f.getGoalMax(goal), Done = _f.isGoalDone(goal) });
		steps.push({ Done = _f.isStepDone(i), Goals = goals });
	}

	local tier = _f.getTier();
	local chapters = [];
	foreach (i, chapter in origin.Chapters)
	{
		local unlocked = i <= tier;
		chapters.push({ Title = unlocked ? chapter.Title : "???", Text = unlocked ? chapter.Text : "", Tier = ::RR.Const.TierNames[i], Unlocked = unlocked });
	}

	local next = tier + 1 < ::RR.Const.TierPoints.len() ? { Name = ::RR.Const.TierNames[tier + 1], Points = ::RR.Const.TierPoints[tier + 1] } : null;

	return {
		Slot = _slot,
		ID = _f.getID(),
		Title = ::RR.Const.TierNames[tier] + " " + _f.getName().slice(4),	// "Journeyman Pathfinder"
		Name = origin.Name,
		OriginTitle = origin.Title,
		Portrait = origin.Portrait + ".png",
		Tier = tier,
		TierNames = ::RR.Const.TierNames,
		TierPoints = ::RR.Const.TierPoints,
		Earned = _f.getEarnedPoints(),
		FreePoints = _f.getFreePoints(),
		NextTier = next,
		Perks = perks,
		Steps = steps,
		Chapters = chapters,
		// The Fence's Mobile Shop: a Taxidermist button on its screen (rr/hooks/perks_fence.nut)
		MobileShop = _f.getID() == "follower.rr_fence" && ::RR.MobileShop.isAvailable(),
		// Hours before this follower can be swapped for another (0 = now)
		SwapCooldown = ::RR.getSwapCooldownHours()
	};
}

::RR.HooksMod.hook("scripts/ui/screens/world/world_campfire_screen", function(q) {
	// A click on one of our followers opens its screen; free slots still open the hire screen
	q.onSlotClicked = @(__original) { function onSlotClicked( _data )
	{
		if (this.isAnimating())
			return;

		local follower = ::World.Retinue.m.Slots[_data];
		if (::RR.isOurFollower(follower))
		{
			::Tooltip.hide();
			this.m.JSHandle.asyncCall("rrShowFollower", ::RR.UI.getFollowerData(follower, _data));
			return;
		}
		__original(_data);
	}}.onSlotClicked;

	// [followerID, perkID, slot] -> the refreshed screen data
	q.rr_onLearnPerk <- function( _data )
	{
		local follower = ::World.Retinue.getRRFollower(_data[0]);
		if (follower == null)
			return null;
		::Tooltip.hide();
		follower.learnPerk(_data[1]);
		::World.State.updateTopbarAssets();
		return ::RR.UI.getFollowerData(follower, _data[2]);
	}

	// Swap Follower: the hire screen for this slot
	q.rr_onSwap <- function( _slot )
	{
		this.m.HireDialogModule.setCurrentSlot(_slot);
		this.showHireDialog();
	}

	// The screen reports its own script errors here, so they show up in the game log
	q.rr_onJSError <- function( _message )
	{
		::logError("Reforged Retinue follower screen: " + _message);
	}

	// Close: leave the camp entirely, back to the world map (same path as the camp's own Leave button)
	q.rr_onClose <- function()
	{
		this.m.LastActiveModule = null;
		this.onModuleClosed();
	}

	// Mobile Shop: the game's Taxidermist screen (rr/hooks/perks_fence.nut)
	q.rr_onMobileShop <- function()
	{
		::RR.MobileShop.open();
	}

	// The "Unlock Perk" box is open (ui/mods/rr/follower_screen.js): Escape closes the box, not the camp
	q.m.RR_PopupOpen <- false;
	q.rr_setPopupOpen <- function( _open )
	{
		this.m.RR_PopupOpen = _open;
	}

	// Right-click on a seat in the camp (ui/mods/rr/follower_screen.js): the Fence opens the Taxidermist
	// while Mobile Shop is learned; other seats do nothing
	q.rr_onSlotRightClicked <- function( _slot )
	{
		if (this.isAnimating())
			return;
		local follower = ::World.Retinue.m.Slots[_slot];
		if (follower != null && follower.getID() == "follower.rr_fence" && ::RR.MobileShop.isAvailable())
			::RR.MobileShop.open();
	}

	q.rr_onBack <- function()
	{
		this.showMainDialog();
	}
});

// While the "Unlock Perk" box is open, Escape closes only the box (the camp's Escape would leave the camp)
::RR.HooksMod.hook("scripts/states/world_state", function(q) {
	q.helper_handleCampfireScreenKeyInput = @(__original) { function helper_handleCampfireScreenKeyInput( _key )
	{
		local camp = this.m.CampfireScreen;
		if (camp != null && camp.m.RR_PopupOpen)
		{
			if (_key.getKey() == 41)	// Escape
				camp.m.JSHandle.asyncCall("rrClosePerkPopup", null);
			return;
		}
		return __original(_key);
	}}.helper_handleCampfireScreenKeyInput;
});

// A perk's tooltip in the follower screen: the game's tooltip box, as on a brother's perks
::RR.Mod.Tooltips.setTooltips({
	Follower = {
		Perk = ::MSU.Class.CustomTooltip(function( _data ) {
			local follower = ::World.Retinue.getRRFollower(_data.followerId);
			if (follower == null)
				return null;
			local perk = follower.getPerkDef(_data.perkId);
			if (perk == null)
				return null;

			// As before 0.2.19: the flavour line in a muted gold, then whether the perk is learned, then what it does
			local owned = follower.hasPerk(perk.ID);
			local isBase = "IsBase" in perk && perk.IsBase;
			local ret = [{ id = 1, type = "title", text = perk.Name }];
			if ("Flavor" in perk && perk.Flavor != "")
				ret.push({ id = 2, type = "description", text = "[color=#a8946c]" + perk.Flavor + "[/color]" });
			ret.push({ id = 3, type = "description", text = "[color=#8f7e5f]" + (isBase ? "Base ability, always learned" : (owned ? "Learned" : "Not learned")) + "[/color]" });
			ret.push({ id = 4, type = "description", text = perk.Description });

			if (owned)
				return ret;

			// Requirements: the missing ones in red
			if (perk.Needs.len() > 0)
			{
				local names = "";
				local missing = false;
				foreach (i, id in perk.Needs)
				{
					local name = follower.getPerkDef(id).Name;
					if (!follower.hasPerk(id))
					{
						name = "[color=" + ::Const.UI.Color.NegativeValue + "]" + name + "[/color]";
						missing = true;
					}
					names += (i > 0 ? ", " : "") + name;
				}
				ret.push({ id = 11, type = "text", icon = missing ? "ui/tooltips/warning.png" : "ui/icons/special.png", text = "Requires " + names });
			}

			if (follower.canLearn(perk.ID))
				ret.push({ id = 12, type = "hint", icon = "ui/icons/mouse_left_button.png", text = "Learn (1 perk point)" });
			else if (follower.getFreePoints() <= 0)
				ret.push({ id = 12, type = "text", icon = "ui/tooltips/warning.png", text = "[color=" + ::Const.UI.Color.NegativeValue + "]No perk points. Fulfil ambitions to earn one.[/color]" });
			return ret;
		})
	}
});
