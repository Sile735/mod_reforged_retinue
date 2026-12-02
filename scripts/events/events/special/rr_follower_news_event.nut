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
						return 0;
					}
				}
			],
			function start( _event )
			{
				local news = _event.m.News;
				if (news == null)
					return;

				local follower = news.Follower;
				if (news.IsIntro)
				{
					this.List.push({ id = 10, icon = "ui/icons/special.png", text = follower.getOrigin().Name + " joins the company as an Apprentice " + follower.getName().slice(4) + "." });
					return;
				}
				this.List.push({ id = 10, icon = "ui/icons/special.png", text = "[color=" + ::Const.UI.Color.PositiveValue + "]+1[/color] perk point. Visit the retinue to spend it." });
				if (news.IsTierUp)
				{
					local origin = follower.getOrigin();
					this.List.push({ id = 11, icon = "ui/icons/special.png", text = origin.Name + " is now " + ::RR.getArticle(follower.getTierName()) + " [color=" + ::Const.UI.Color.PositiveValue + "]" + follower.getTierName() + "[/color] " + follower.getName().slice(4) + "." });
				}
			}
		});
	}

	function isValid()
	{
		return ::RR.News.len() > 0;
	}

	// Takes the next piece of news and writes the screen for it
	function onPrepare()
	{
		this.m.News = ::RR.News.remove(0);
		local follower = this.m.News.Follower;
		local origin = follower.getOrigin();
		local screen = this.m.Screens[0];

		if (this.m.News.IsTierUp || this.m.News.IsIntro)
		{
			local chapter = origin.Chapters[follower.getTier()];
			this.m.Title = chapter.Title;
			screen.Text = "[img]gfx/ui/events/event_15.png[/img]" + chapter.Text;
		}
		else
		{
			this.m.Title = follower.getName();
			screen.Text = "[img]gfx/ui/events/event_15.png[/img]" + origin.Name + " has a task to report done: "
				+ ::RR.describeStep(follower, this.m.News.Step) + ".";
		}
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
