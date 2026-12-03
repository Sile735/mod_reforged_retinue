// Cured Meat: what the Warden's Camp Kitchen makes of strange meat (rr/hooks/perks_warden.nut).
// Exactly like Cured Venison (value, shelf life, icon, prices), under its own name.
this.rr_cured_meat_item <- this.inherit("scripts/items/supplies/cured_venison_item", {
	m = {},
	function create()
	{
		this.cured_venison_item.create();
		this.m.ID = "supplies.rr_cured_meat";
		this.m.Name = "Cured Meat";
		this.m.Description = "Provisions. Meat of uncertain origin, salted and smoked over the campfire until nobody asks anymore. Fine food for a travelling sellsword.";
	}
});
