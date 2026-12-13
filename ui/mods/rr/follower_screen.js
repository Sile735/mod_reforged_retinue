// Reforged Retinue: the follower screen inside the camp (WorldCampfireScreen). Shows a follower's perk tree,
// the story told so far, the goals and the perk points. Opened by the backend (rr/ui/follower_screen.nut) when a
// follower's slot is clicked; Back returns to the camp, Swap Follower opens the hire screen for that slot.
"use strict";

// Perk positions come in a 700 x 600 field and are scaled up to the 80.5 x 69rem perk field; 1rem = 10px in the game's UI
var RRFollowerScreen = {
	Scale: 1.15,
	NodeRadius: 35,		// px on screen (the 7rem circle)
	ArrowLength: 16,	// px on screen
	toRem: function (_px) { return (_px * RRFollowerScreen.Scale / 10) + 'rem'; },
	// Screen px -> field units
	toField: function (_px) { return _px / RRFollowerScreen.Scale; }
};

// Script errors are sent to the game log (they would otherwise vanish silently)
WorldCampfireScreen.prototype.rrReportError = function (_where, _error)
{
	var message = _where + ': ' + (_error && _error.message ? _error.message : String(_error)) + (_error && _error.stack ? ' | ' + _error.stack : '');
	console.error(message);
	if (this.mSQHandle !== null)
		SQ.call(this.mSQHandle, 'rr_onJSError', message);
};

WorldCampfireScreen.prototype.rrShowFollower = function (_data)
{
	try
	{
		this.rrShowFollowerInner(_data);
	}
	catch (e)
	{
		this.rrReportError('rrShowFollower', e);
	}
};

WorldCampfireScreen.prototype.rrShowFollowerInner = function (_data)
{
	var self = this;
	this.rrCloseFollower();

	var layer = $('<div class="rr-follower-layer"/>');
	this.mContainer.append(layer);
	this.mRRLayer = layer;

	var holder = $('<div class="rr-follower-dialog"/>');
	layer.append(holder);
	this.mRRDialog = holder.createDialog(_data.Title, _data.Name + ', ' + _data.OriginTitle, null, false, 'dialog-1024-768');

	// Footer: Back (to the camp), Swap Follower, Close (straight back to the world map)
	var bar = $('<div class="l-button-bar rr-button-bar"/>');
	this.mRRDialog.findDialogFooterContainer().append(bar);
	var back = $('<div class="rr-footer-button is-left"/>');
	bar.append(back);
	back.createTextButton('Back', function ()
	{
		self.rrCloseFollower();
		SQ.call(self.mSQHandle, 'rr_onBack');
	}, '', 1);
	var swap = $('<div class="rr-footer-button is-middle"/>');
	bar.append(swap);
	var swapButton = swap.createTextButton('Swap Follower', function ()
	{
		var slot = self.mRRData.Slot;
		self.rrCloseFollower();
		SQ.call(self.mSQHandle, 'rr_onSwap', slot);
	}, '', 1);
	// After a swap, the next one waits (::RR.Const.SwapCooldownHours): the button counts down the hours
	if (_data.SwapCooldown > 0)
	{
		swapButton.enableButton(false);
		swapButton.changeButtonText('Swap in ' + _data.SwapCooldown + (_data.SwapCooldown === 1 ? ' hour' : ' hours'));
	}
	var close = $('<div class="rr-footer-button is-right"/>');
	bar.append(close);
	close.createTextButton('Close', function ()
	{
		self.rrCloseFollower();
		SQ.call(self.mSQHandle, 'rr_onClose');
	}, '', 1);
	this.rrFillFollower(_data);
};

WorldCampfireScreen.prototype.rrCloseFollower = function ()
{
	if (this.mRRLayer !== undefined && this.mRRLayer !== null)
	{
		this.mRRLayer.empty();
		this.mRRLayer.remove();
	}
	this.mRRLayer = null;
	this.mRRDialog = null;
	this.mRRData = null;
};

// Builds the content from the backend data; called again after every perk learned
WorldCampfireScreen.prototype.rrFillFollower = function (_data)
{
	try
	{
		this.rrFillFollowerInner(_data);
	}
	catch (e)
	{
		this.rrReportError('rrFillFollower', e);
	}
};

WorldCampfireScreen.prototype.rrFillFollowerInner = function (_data)
{
	var self = this;
	this.mRRData = _data;

	// The title shows the tier, which can change
	this.mRRDialog.find('.header .title').first().html(_data.Title);

	var content = this.mRRDialog.findDialogContentContainer();
	content.empty();

	// ----- Tier track across the top: five badges joined by arrows -----
	var track = $('<div class="rr-track"/>');
	content.append(track);
	var badgeWidth = 17.0, gapWidth = 7.0;
	var trackLeft = (130.0 - (5 * badgeWidth + 4 * gapWidth)) / 2;
	for (var t = 0; t < _data.TierNames.length; ++t)
	{
		var state = t < _data.Tier ? 'is-done' : (t === _data.Tier ? 'is-current' : 'is-future');
		var sub = t < _data.Tier ? '&#10003; Reached' : (t === _data.Tier ? 'Current tier' : _data.TierPoints[t] + ' perk points');
		var badge = $('<div class="rr-tier ' + state + '"/>').css('left', (trackLeft + t * (badgeWidth + gapWidth)) + 'rem');
		badge.append($('<div class="rr-tier-name title-font-normal font-bold">' + _data.TierNames[t] + '</div>'));
		badge.append($('<div class="rr-tier-sub text-font-small">' + sub + '</div>'));
		track.append(badge);

		if (t < _data.TierNames.length - 1)
		{
			// The arrow to the next tier turns gold once that tier is reached
			var arrow = $('<div class="rr-tier-arrow' + (t < _data.Tier ? ' is-done' : '') + '"/>').css('left', (trackLeft + t * (badgeWidth + gapWidth) + badgeWidth + 1.0) + 'rem');
			arrow.append($('<div class="rr-tier-arrow-bar"/>'));
			arrow.append($('<div class="rr-tier-arrow-head"/>'));
			track.append(arrow);
		}
	}

	// ----- Left column: story, goals -----
	var left = $('<div class="rr-left"/>');
	content.append(left);

	var storyBox = $('<div class="rr-box rr-story-box"/>');
	left.append(storyBox);
	storyBox.append($('<div class="rr-box-title title-font-normal font-bold font-color-title">Story</div>'));
	var storyListHolder = $('<div class="rr-list-holder"/>');
	storyBox.append(storyListHolder);
	var storyList = storyListHolder.createList(2.0, null, true).findListScrollContainer();
	for (var c = 0; c < _data.Chapters.length; ++c)
	{
		var chapter = _data.Chapters[c];
		var block = $('<div class="rr-chapter' + (chapter.Unlocked ? '' : ' is-locked') + '"/>');
		block.append($('<div class="rr-chapter-title title-font-small font-bold font-color-title">' + chapter.Title + '<span class="rr-chapter-tier text-font-small">' + chapter.Tier + '</span></div>'));
		block.append($('<div class="rr-chapter-text text-font-normal font-color-description">' + (chapter.Unlocked ? chapter.Text : 'Reach ' + chapter.Tier + ' to learn more.') + '</div>'));
		storyList.append(block);
	}

	var goalsBox = $('<div class="rr-box rr-goals-box"/>');
	left.append(goalsBox);
	var doneSteps = 0;
	for (var s = 0; s < _data.Steps.length; ++s)
		if (_data.Steps[s].Done) doneSteps++;
	goalsBox.append($('<div class="rr-box-title title-font-normal font-bold font-color-title">Ambitions <span class="rr-box-count text-font-small">' + doneSteps + ' of ' + _data.Steps.length + ' steps</span></div>'));
	var goalsListHolder = $('<div class="rr-list-holder"/>');
	goalsBox.append(goalsListHolder);
	var goalsList = goalsListHolder.createList(2.0, null, true).findListScrollContainer();
	for (s = 0; s < _data.Steps.length; ++s)
	{
		var step = _data.Steps[s];
		var stepDiv = $('<div class="rr-step' + (step.Done ? ' is-done' : '') + '"/>');
		stepDiv.append($('<div class="rr-step-head title-font-small font-bold font-color-title">' + (step.Done ? '&#10003; ' : '') + 'Step ' + (s + 1)
			+ '<span class="rr-step-reward text-font-small">' + (step.Done ? 'Perk point earned' : '+1 perk point') + '</span></div>'));
		for (var g = 0; g < step.Goals.length; ++g)
		{
			var goal = step.Goals[g];
			var goalDiv = $('<div class="rr-goal' + (goal.Done ? ' is-done' : '') + '"/>');
			goalDiv.append($('<div class="rr-goal-text text-font-normal font-color-description">' + goal.Text + '</div>'));
			var bar = $('<div class="rr-bar"/>');
			bar.append($('<div class="rr-bar-fill"/>').css('width', Math.min(100, 100 * goal.Progress / goal.Max) + '%'));
			bar.append($('<div class="rr-bar-text text-font-small">' + goal.Progress + ' / ' + goal.Max + '</div>'));
			goalDiv.append(bar);
			stepDiv.append(goalDiv);
		}
		goalsList.append(stepDiv);
	}

	// ----- Right: the perk tree over the faded portrait -----
	var field = $('<div class="rr-field"/>');
	content.append(field);
	field.append($('<img class="rr-portrait" src="' + Path.GFX + _data.Portrait + '"/>'));

	var byId = {};
	for (var i = 0; i < _data.Perks.length; ++i)
		byId[_data.Perks[i].ID] = _data.Perks[i];

	// Arrows from each required perk to the perk that needs it (drawn first, under the circles).
	// The line runs from circle edge to circle edge and ends in an arrowhead touching the later perk.
	var radius = RRFollowerScreen.toField(RRFollowerScreen.NodeRadius + 2);
	var arrowLength = RRFollowerScreen.toField(RRFollowerScreen.ArrowLength);
	for (i = 0; i < _data.Perks.length; ++i)
	{
		var perk = _data.Perks[i];
		for (var n = 0; n < perk.Needs.length; ++n)
		{
			var from = byId[perk.Needs[n]];
			var dx = perk.X - from.X, dy = perk.Y - from.Y;
			var distance = Math.sqrt(dx * dx + dy * dy);
			var ux = dx / distance, uy = dy / distance;
			var angle = Math.atan2(dy, dx) * 180 / Math.PI;
			var rotate = '-webkit-transform:rotate(' + angle + 'deg);transform:rotate(' + angle + 'deg);';	// the game's UI needs -webkit-
			var cls = perk.Owned ? 'is-owned' : (from.Owned ? 'is-open' : '');

			var startX = from.X + ux * radius, startY = from.Y + uy * radius;
			var tipX = perk.X - ux * radius, tipY = perk.Y - uy * radius;
			var lineLength = Math.max(0, distance - 2 * radius - arrowLength);
			field.append($('<div class="rr-line ' + cls + '" style="left:' + RRFollowerScreen.toRem(startX) + ';top:' + RRFollowerScreen.toRem(startY)
				+ ';width:' + RRFollowerScreen.toRem(lineLength) + ';' + rotate + '"/>'));
			field.append($('<div class="rr-arrow-head ' + cls + '" style="left:' + RRFollowerScreen.toRem(tipX) + ';top:' + RRFollowerScreen.toRem(tipY) + ';' + rotate + '"/>'));
		}
	}

	var tip = $('<div class="rr-tip display-none"/>');

	for (i = 0; i < _data.Perks.length; ++i)
	{
		(function (perk)
		{
			var cls = perk.Owned ? 'is-owned' : (perk.CanLearn ? 'is-available' : 'is-locked');
			if (perk.IsBase) cls += ' is-base';
			var node = $('<div class="rr-node ' + cls + '"/>');
			node.css({ left: RRFollowerScreen.toRem(perk.X), top: RRFollowerScreen.toRem(perk.Y) });
			node.append($('<img class="rr-node-icon" src="' + Path.GFX + perk.Icon + '"/>'));
			node.append($('<div class="rr-node-name text-font-small">' + perk.Name + '</div>'));
			field.append(node);

			node.mouseenter(function ()
			{
				var html = '<div class="rr-tip-title title-font-normal font-bold font-color-title">' + perk.Name + '</div>';
				if (perk.Flavor)
					html += '<div class="rr-tip-flavor text-font-small">' + perk.Flavor + '</div>';
				html += '<div class="rr-tip-state text-font-small">' + (perk.IsBase ? 'Base ability, always learned' : (perk.Owned ? 'Learned' : 'Not learned')) + '</div>';
				html += '<div class="rr-tip-text text-font-normal font-color-description">' + perk.Description + '</div>';
				if (perk.NeedsNames.length > 0)
					html += '<div class="rr-tip-req text-font-small">Requires: ' + perk.NeedsNames.join(', ') + '</div>';
				if (perk.CanLearn)
					html += '<div class="rr-tip-act text-font-small">Click to learn (1 perk point)</div>';
				else if (!perk.Owned && self.mRRData.FreePoints <= 0)
					html += '<div class="rr-tip-req is-bad text-font-small">No perk points. Fulfil ambitions to earn one.</div>';
				tip.html(html);
				// Show the tip beside the perk, on whichever side has room
				var left = perk.X < 420 ? perk.X + 40 : perk.X - 330;
				var top = Math.min(perk.Y - 20, 430);
				tip.css({ left: RRFollowerScreen.toRem(left), top: RRFollowerScreen.toRem(top) });
				tip.removeClass('display-none');
				// Keep the whole tip visible: the perk field cuts off anything past its edges, and the window's bottom
				// border may cover its lower part. A tip that would run past either is moved up until it fits.
				var fieldTop = field.offset().top;
				var bottom = fieldTop + field.innerHeight();
				var footer = field.closest('.ui-control.dialog').find('.footer');
				if (footer.length > 0 && footer.offset().top > fieldTop)
					bottom = Math.min(bottom, footer.offset().top);
				var margin = 8;
				var maxTop = bottom - fieldTop - tip.outerHeight() - margin;
				var topPx = tip.position().top;
				if (topPx > maxTop)
					tip.css({ top: Math.max(margin, maxTop) + 'px' });
			});
			node.mouseleave(function ()
			{
				tip.addClass('display-none');
			});

			if (perk.CanLearn)
			{
				node.click(function ()
				{
					SQ.call(self.mSQHandle, 'rr_onLearnPerk', [self.mRRData.ID, perk.ID, self.mRRData.Slot], function (_newData)
					{
						if (_newData !== null && _newData !== undefined && self.mRRDialog !== null)
							self.rrFillFollower(_newData);
					});
				});
			}
		})(_data.Perks[i]);
	}

	// Perk points and the next tier, bottom left of the field
	var points = $('<div class="rr-points"/>');
	points.append($('<div class="rr-points-number title-font-big font-bold' + (_data.FreePoints > 0 ? ' has-points' : '') + '">' + _data.FreePoints + '</div>'));
	points.append($('<div class="rr-points-label text-font-small">Perk points</div>'));
	field.append(points);
	var nextText = _data.NextTier !== null
		? _data.NextTier.Name + ' at ' + _data.NextTier.Points + ' perk points earned (' + _data.Earned + ' / ' + _data.NextTier.Points + ')'
		: 'Every perk point earned';
	field.append($('<div class="rr-next text-font-small">' + nextText + '</div>'));

	field.append(tip);

	// The Fence's Mobile Shop: a Taxidermist button in the footer while the perk is learned
	var footer = this.mRRDialog.findDialogFooterContainer().find('.rr-button-bar');
	footer.find('.rr-footer-button.is-shop').remove();
	if (_data.MobileShop)
	{
		var shop = $('<div class="rr-footer-button is-shop"/>');
		footer.append(shop);
		shop.createTextButton('Taxidermist', function ()
		{
			SQ.call(self.mSQHandle, 'rr_onMobileShop');
		}, '', 1);
	}
};

// ----- Mobile Shop: the game's own Taxidermist screen, opened from the camp -----
// The backend (rr/hooks/perks_fence.nut) hides the camp and calls this on the town screen: it fades in straight on
// the Taxidermist page, without a town. Leaving the Taxidermist steps back to the camp.
WorldTownScreen.prototype.rr_showTaxidermistOnly = function (_data)
{
	this.mContainer.velocity('finish', true);
	this.mContainer.css({ opacity: 1 }).removeClass('display-none').addClass('display-block');
	this.mActiveModule = null;
	this.showTaxidermistDialog(_data);
	this.notifyBackendOnShown();
};

// Leaving the Taxidermist opened from the camp: the page is closed at once, and the town's main page is put back
// where a town expects it, so the next town shows its own main page
WorldTownScreen.prototype.rr_hideTaxidermistOnly = function ()
{
	var module = this.mTaxidermistDialogModule;
	module.mContainer.velocity('finish', true);
	module.mContainer.removeClass('display-block').addClass('display-none');
	module.mIsVisible = false;
	module.notifyBackendModuleHidden();
	// Opening the Taxidermist slid the town's main page off-screen. A town opened later only fades that page back in
	// (it never slides it back, as the game always does when you return from a building), so it would stay
	// off-screen and the town window would seem not to open. Put it back in place, hidden, ready for the next town.
	var main = this.mMainDialogModule.mContainer;
	main.velocity('finish', true);
	main.velocity({ translateX: 0 }, { duration: 0 });
	main.removeClass('display-block').addClass('display-none');
	this.mMainDialogModule.mIsVisible = false;
	this.mActiveModule = null;
};
