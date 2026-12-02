// Bigger cart upgrades at the camp: each one adds ::RR.Const.CartUpgradeSlots stash slots instead of 27.
// Taken over from the mod Better Cart and Quartermaster, which this mod replaces (it overwrote the whole retinue manager).
::RR.HooksMod.hook("scripts/retinue/retinue_manager", function(q) {
	q.upgradeInventory = @() { function upgradeInventory()
	{
		++this.m.InventoryUpgrades;
		::World.Assets.getStash().resize(::World.Assets.getStash().getCapacity() + ::RR.Const.CartUpgradeSlots);
	}}.upgradeInventory;
});

// The upgrade offer names the number of slots; copy of the base game with our number
::RR.HooksMod.hook("scripts/ui/screens/world/modules/world_campfire_screen/campfire_main_dialog_module", function(q) {
	q.onCartClicked = @() { function onCartClicked()
	{
		local upgrades = ::World.Retinue.getInventoryUpgrades();
		if (upgrades >= ::Const.World.InventoryUpgradeCosts.len())
			return;

		local header = ::Const.Strings.InventoryUpgradeHeader[upgrades];
		local action = ::Const.Strings.InventoryUpgradeText[upgrades];
		local cost = ::Const.Strings.InventoryUpgradeCosts[upgrades];
		if (::World.Assets.getMoney() >= ::Const.World.InventoryUpgradeCosts[upgrades])
			this.showDialogPopup(header, "You can choose to " + action + " in order to gain " + ::RR.Const.CartUpgradeSlots + " more inventory slots for the cost of " + cost + " crowns. Is this what you want to do?", this.onUpgradeInventorySpace.bindenv(this), null);
		else
			this.showDialogPopup(header, "Sadly, you can not afford the " + cost + " crowns necessary to " + action + " and gain more inventory space at this time.", null, null, true);
	}}.onCartClicked;
});
