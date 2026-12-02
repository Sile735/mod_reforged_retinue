// The Steward (Reforged Retinue). All logic is in scripts/retinue/rr_follower.nut, all data in rr/config/followers/steward.nut.
this.rr_steward_follower <- this.inherit("scripts/retinue/rr_follower", {
	m = {},
	function create()
	{
		this.rr_follower.create();
		this.setDef(::RR.Followers.Steward);
	}
});
