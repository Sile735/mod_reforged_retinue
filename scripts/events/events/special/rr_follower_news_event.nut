// Follower news on the world map: a follower's first hire (the opening chapter of its story), a finished goal step
// (+1 perk point) or a new tier (the next chapter). Registered as a special event (rr/hooks/events.nut): it fires as soon as the player is
// on the world map with nothing else open, once per entry in ::RR.News.
this.rr_follower_news_event <- this.inherit("scripts/events/event", {
	m = {
		News = null
	},

	function create()
	{
		this.m.ID = "event.rr_follower_news";
		this.m.Title = "Your Retinue";
		this.m.IsSpecial = true;
		this.m.Screens.push({
			ID = "A",
			Text = "",
			Image = "",
			List = [],
			Characters = [],
			Options = [
				{
					Text = "Very well.",
					function getResult( _event )
					{
						// The news is only taken off the list once the player has read it
						if (::RR.News.len() > 0 && ::RR.News[0] == _event.m.News)
							::RR.News.remove(0);
						return 0;
					}
				}
			],
			function start( _event )
			{
				this.List = [];		// the screen can be prepared more than once before it is shown
				local news = _event.m.News;
				if (news == null)
					return;

				local follower = news.Follower;
				if (news.IsIntro)
				{
					this.List.push({ id = 10, icon = "ui/icons/special.png", text = follower.getOrigin().Name + " joins the company as an Apprentice " + follower.getName().slice(4) + "." });
					return;
				}
				// The ambitions of the finished step, one line each, then the perk point they earned
				foreach (i, goal in follower.getDef().Steps[news.Step])
					this.List.push({ id = 20 + i, icon = "ui/icons/papers.png", text = "Ambition fulfilled: " + goal.Text });
				this.List.push({ id = 10, icon = "ui/icons/special.png", text = "[color=" + ::Const.UI.Color.PositiveValue + "]+1[/color] perk point. Visit the retinue to spend it." });
				if (news.IsTierUp)
				{
					local origin = follower.getOrigin();
					local tierName = "Tier" in news ? ::RR.Const.TierNames[news.Tier] : follower.getTierName();
					this.List.push({ id = 11, icon = "ui/icons/special.png", text = origin.Name + " is now " + ::RR.getArticle(tierName) + " [color=" + ::Const.UI.Color.PositiveValue + "]" + tierName + "[/color] " + follower.getName().slice(4) + "." });
				}
			}
		});
	}

	function isValid()
	{
		return ::RR.News.len() > 0;
	}

	// Writes the screen for the next piece of news. The game may prepare a special event again while it waits to be
	// shown (for example while the company is in a town), so the news stays on the list until it has been read.
	function onPrepare()
	{
		if (::RR.News.len() == 0)
		{
			this.m.News = null;
			return;
		}
		this.m.News = ::RR.News[0];
		local follower = this.m.News.Follower;
		local origin = follower.getOrigin();
		local screen = this.m.Screens[0];

		if (this.m.News.IsTierUp || this.m.News.IsIntro)
		{
			local tier = "Tier" in this.m.News ? this.m.News.Tier : follower.getTier();
			local chapter = origin.Chapters[::Math.min(tier, origin.Chapters.len() - 1)];
			this.m.Title = chapter.Title;
			screen.Text = "[img]gfx/ui/events/event_15.png[/img]" + chapter.Text;
		}
		else
		{
			this.m.Title = follower.getName();
			screen.Text = "[img]gfx/ui/events/event_15.png[/img]" + origin.Name + " has fulfilled " + ["an ambition", "an ambition", "two ambitions", "three ambitions"][::Math.min(3, follower.getDef().Steps[this.m.News.Step].len())] + ": "
				+ ::RR.describeStep(follower, this.m.News.Step) + ".";
		}
	}

	// The follower the news is about stands on the left of the event, as on the camp screen (its origin's portrait)
	function getUICharacterImage( _index = 0 )
	{
		if (_index == 0 && this.m.News != null)
			return { Image = this.m.News.Follower.getImage() + ".png", IsProcedural = false };
		return null;
	}

	function onUpdateScore()
	{
	}

	function onPrepareVariables( _vars )
	{
	}

	function onClear()
	{
		this.m.News = null;
	}
});
