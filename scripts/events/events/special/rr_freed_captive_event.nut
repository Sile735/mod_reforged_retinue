// Freed Captives (the Marshal's perk): after a camp is cleared, a prisoner found there offers to join the company
// for a small price. Registered as a special event (rr/hooks/perks_marshal.nut); it fires once after the battle when
// ::RR.FreedCaptives.Pending is set.
this.rr_freed_captive_event <- this.inherit("scripts/events/event", {
	m = {
		Dude = null,
		Price = 0
	},

	function create()
	{
		this.m.ID = "event.rr_freed_captive";
		this.m.Title = "Freed Captive";
		this.m.IsSpecial = true;
		this.m.Screens.push({
			ID = "A",
			Text = "[img]gfx/ui/events/event_53.png[/img]Among the ruins of the camp your men find a cage, and in it a captive, thin and filthy but alive. %name% rubs at the marks the ropes left and looks over the company. He was %background_article%[color=" + ::Const.UI.Color.PositiveValue + "]%background%[/color] before they took him. Your Marshal is already sizing the man up.%SPEECH_ON%Seen worse join up for more,%SPEECH_OFF%the Marshal says.%SPEECH_ON%Pay his debts in the nearest town, give him a blade, and he'll owe us the rest.%SPEECH_OFF%",
			Image = "",
			List = [],
			Characters = [],
			Options = [],
			function start( _event )
			{
				this.Characters.push(_event.m.Dude.getImagePath());
				if (::World.Assets.getMoney() >= _event.m.Price)
				{
					this.Options.push({
						Text = "Welcome to the company. (" + _event.m.Price + " crowns)",
						function getResult( _event )
						{
							::World.Assets.addMoney(-_event.m.Price);
							::World.getPlayerRoster().add(_event.m.Dude);
							::World.getTemporaryRoster().clear();
							_event.m.Dude.onHired();
							_event.m.Dude = null;
							return 0;
						}
					});
				}
				this.Options.push({
					Text = ::World.Assets.getMoney() >= _event.m.Price ? "Give him some bread and send him home." : "We can't pay what he owes. Send him home.",
					function getResult( _event )
					{
						::World.getTemporaryRoster().clear();
						_event.m.Dude = null;
						return 0;
					}
				});
			}
		});
	}

	function isValid()
	{
		return ::RR.FreedCaptives.isPossible();
	}

	function onPrepare()
	{
		::RR.FreedCaptives.Pending = false;
		::RR.FreedCaptives.Checked = false;
		// Only a background the campaign's origin can recruit (Peasant Militia: lowborn only); isValid made sure one exists
		this.m.Dude = ::RR.FreedCaptives.createCaptive();
		if (this.m.Dude == null)
		{
			::logWarning("Reforged Retinue: no captive the origin can recruit, using any background");
			local backgrounds = ::Const.CharacterBackgrounds;
			this.m.Dude = ::World.getTemporaryRoster().create("scripts/entity/tactical/player");
			this.m.Dude.setStartValuesEx([backgrounds[::Math.rand(0, backgrounds.len() - 1)]]);
		}
		this.m.Dude.getBackground().m.RawDescription = "%name% was a captive in a camp your company cleared. Your Marshal paid what was owed for the man, and he swore to fight for the company in return.";
		this.m.Dude.getBackground().buildDescription(true);
		this.m.Dude.worsenMood(0.5, "Was held captive");
		this.m.Price = ::Math.max(10, ::Math.round(this.m.Dude.getHiringCost() * ::RR.FreedCaptives.PriceMult));
	}

	function onPrepareVariables( _vars )
	{
		// With Reforged, the name can be hovered to see the man's stats, traits and gear
		_vars.push([
			"name",
			this.m.Dude != null ? this.m.Dude.getNameOnly() : ""
		]);
		local background = this.m.Dude != null ? this.m.Dude.getBackground().m.Name : "";
		_vars.push([
			"background",
			background
		]);
		_vars.push([
			"background_article",
			background != "" ? ::Const.Strings.getArticle(background) : ""
		]);
	}

	// The captive stands on the left (his own portrait, which Reforged lets you hover); the Marshal on the right
	function getUICharacterImage( _index = 0 )
	{
		if (_index == 1)
		{
			local marshal = ::World.Retinue.getRRFollower("follower.rr_steward");
			if (marshal != null)
				return { Image = marshal.getImage() + ".png", IsProcedural = false };
			return null;
		}
		return this.event.getUICharacterImage(_index);
	}

	function onUpdateScore()
	{
	}

	function onClear()
	{
		this.m.Dude = null;
		this.m.Price = 0;
	}
});
