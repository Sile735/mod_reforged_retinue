// Base-game texts that send the player to the retinue screen now also say where followers are found: in taverns.

// "Along the way..." when a new retinue slot opens
::RR.HooksMod.hook("scripts/events/events/special/retinue_slot_event", function(q) {
	q.create = @(__original) { function create()
	{
		__original();
		this.m.Screens[0].Text += "\n\n[color=" + ::Const.UI.Color.NegativeValue + "]Followers must be found before they can be hired: look for them in taverns. The best way to meet one is to buy your men a round of drinks, then look around for people willing to join.[/color]";
		this.m.Screens[0].Options[0].Text = "I'll ask around in the taverns.";
	}}.create;
});

// The ambition to hire a first follower
::RR.HooksMod.hook("scripts/ambitions/ambitions/hire_follower_ambition", function(q) {
	q.create = @(__original) { function create()
	{
		__original();
		this.m.TooltipText = "Gain a renown of at least 'Recognized' (250) to unlock the first slot for a non-combat follower in your retinue. Followers must first be found in taverns: buy your men a round of drinks, then look for followers. Once found, hire them at your camp.";
	}}.create;
});
