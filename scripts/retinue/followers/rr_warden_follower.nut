// The Warden (Reforged Retinue). All logic is in scripts/retinue/rr_follower.nut, all data in rr/config/followers/warden.nut.
this.rr_warden_follower <- this.inherit("scripts/retinue/rr_follower", {
	m = {},
	function create()
	{
		this.rr_follower.create();
		this.setDef(::RR.Followers.Warden);
	}
});
