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

// ----- Arrows from each required perk to the perk that needs it -----
// A line runs from circle edge to circle edge and ends in an arrowhead touching the later perk. Returns the
// segments (field units), so the perk names can be placed clear of them (rrPlaceNames).
WorldCampfireScreen.prototype.rrDrawArrows = function (_layer, _perks, _byId)
{
	var S = RRFollowerScreen;
	var radius = S.toField(S.NodeRadius + 2);
	var arrowLength = S.toField(S.ArrowLength);
	var segments = [];
	for (var i = 0; i < _perks.length; ++i)
	{
		var perk = _perks[i];
		for (var n = 0; n < perk.Needs.length; ++n)
		{
			var from = _byId[perk.Needs[n]];
			var dx = perk.X - from.X, dy = perk.Y - from.Y;
			var distance = Math.sqrt(dx * dx + dy * dy);
			if (distance <= 2 * radius)
				continue;
			var ux = dx / distance, uy = dy / distance;
			var angle = Math.atan2(dy, dx) * 180 / Math.PI;
			var rotate = '-webkit-transform:rotate(' + angle + 'deg);transform:rotate(' + angle + 'deg);';	// the game's UI needs -webkit-
			var cls = perk.Owned ? 'is-owned' : (from.Owned ? 'is-open' : '');

			var startX = from.X + ux * radius, startY = from.Y + uy * radius;
			var tipX = perk.X - ux * radius, tipY = perk.Y - uy * radius;
			var lineLength = Math.max(0, distance - 2 * radius - arrowLength);
			_layer.append($('<div class="rr-line ' + cls + '" style="left:' + S.toRem(startX) + ';top:' + S.toRem(startY)
				+ ';width:' + S.toRem(lineLength) + ';' + rotate + '"/>'));
			_layer.append($('<div class="rr-arrow-head ' + cls + '" style="left:' + S.toRem(tipX) + ';top:' + S.toRem(tipY) + ';' + rotate + '"/>'));
			segments.push({ X: startX, Y: startY, DX: tipX - startX, DY: tipY - startY });
		}
	}
	return segments;
};

// ----- Perk names placed clear of the arrows -----
// Each name is measured, then tried in turn below its perk (the usual place), above, right, left and the four
// diagonals, a little further out each round. It takes the first place that crosses no arrow, no other perk and no
// name already placed, and stays inside the field; if none is free, the place with the fewest crossings.
WorldCampfireScreen.prototype.rrPlaceNames = function (_field, _labels, _segments, _perks)
{
	var S = RRFollowerScreen;
	var fieldUnits = 700;	// the field is 700 units wide (80.5rem at Scale 1.15)
	var fieldHeight = 600;
	var pxPerUnit = _field.innerWidth() > 0 ? _field.innerWidth() / fieldUnits : S.Scale;
	var radius = S.toField(S.NodeRadius);
	var margin = 3;	// field units kept clear around a name

	// The part [t0, t1] of the segment P + t * D (t from 0 to 1) inside a rectangle, or null (Liang-Barsky)
	var crosses = function (_s, _r)
	{
		var t0 = 0, t1 = 1;
		var p = [-_s.DX, _s.DX, -_s.DY, _s.DY];
		var q = [_s.X - _r.x1, _r.x2 - _s.X, _s.Y - _r.y1, _r.y2 - _s.Y];
		for (var k = 0; k < 4; ++k)
		{
			if (p[k] === 0)
			{
				if (q[k] < 0)
					return false;
				continue;
			}
			var t = q[k] / p[k];
			if (p[k] < 0) { if (t > t1) return false; if (t > t0) t0 = t; }
			else { if (t < t0) return false; if (t < t1) t1 = t; }
		}
		return t1 > t0;
	};
	var overlaps = function (_a, _b)
	{
		return _a.x1 < _b.x2 && _b.x1 < _a.x2 && _a.y1 < _b.y2 && _b.y1 < _a.y2;
	};
	var hitsCircle = function (_r, _cx, _cy)
	{
		var nx = Math.max(_r.x1, Math.min(_cx, _r.x2)), ny = Math.max(_r.y1, Math.min(_cy, _r.y2));
		return (nx - _cx) * (nx - _cx) + (ny - _cy) * (ny - _cy) < (radius + margin) * (radius + margin);
	};

	var placed = [];
	for (var l = 0; l < _labels.length; ++l)
	{
		var label = _labels[l];
		var perk = label.Perk;
		var w = label.Span.outerWidth() / pxPerUnit, h = label.Span.outerHeight() / pxPerUnit;
		if (!(w > 0) || !(h > 0))
		{
			w = perk.Name.length * 6.6;	// not laid out yet: an estimate
			h = 20 / S.Scale;
		}

		var best = null, bestScore = 1e9;
		for (var ring = 0; ring < 3 && bestScore > 0; ++ring)
		{
			var gap = 2 + ring * 10;
			var d = radius + gap;
			var places = [
				[perk.X - w / 2, perk.Y + d],				// below
				[perk.X - w / 2, perk.Y - d - h],			// above
				[perk.X + d, perk.Y - h / 2],				// right
				[perk.X - d - w, perk.Y - h / 2],			// left
				[perk.X + d * 0.7, perk.Y + d * 0.7],		// below right
				[perk.X - d * 0.7 - w, perk.Y + d * 0.7],	// below left
				[perk.X + d * 0.7, perk.Y - d * 0.7 - h],	// above right
				[perk.X - d * 0.7 - w, perk.Y - d * 0.7 - h]	// above left
			];
			for (var c = 0; c < places.length && bestScore > 0; ++c)
			{
				var r = { x1: places[c][0] - margin, y1: places[c][1] - margin, x2: places[c][0] + w + margin, y2: places[c][1] + h + margin };
				var score = 0;
				if (r.x1 < 0 || r.y1 < 0 || r.x2 > fieldUnits || r.y2 > fieldHeight)
					score += 50;
				for (var s = 0; s < _segments.length; ++s)
					if (crosses(_segments[s], r)) score += 10;
				for (var o = 0; o < _perks.length; ++o)
					if (hitsCircle(r, _perks[o].X, _perks[o].Y)) score += 20;
				for (var q = 0; q < placed.length; ++q)
					if (overlaps(r, placed[q])) score += 20;
				score += ring + c * 0.01;	// the usual place first, then the nearest
				if (score < bestScore - 0.5 || best === null)
				{
					best = r;
					bestScore = score;
				}
				if (score < 1)
					bestScore = 0;	// free: take it
			}
		}
		placed.push(best);

		// The name's box sits inside the 7rem perk, whose top left corner is 3.5rem up and left of its centre
		var nodeLeft = perk.X - S.toField(35), nodeTop = perk.Y - S.toField(35);
		label.Div.css({ left: S.toRem(best.x1 + margin - nodeLeft), top: S.toRem(best.y1 + margin - nodeTop) });
	}
};

// ----- "Unlock Perk": the same box a brother's perk tree shows before a perk is learned -----
// Its Cancel button is added by hand: the game's own Cancel also closes on Escape, but in the camp Escape already
// leaves the camp. While the box is open the backend sends Escape here instead (rr/ui/follower_screen.nut).
WorldCampfireScreen.prototype.rrShowPerkPopup = function (_perk)
{
	try
	{
		var self = this;
		this.rrClosePerkPopup();
		if (this.mRRLayer === undefined || this.mRRLayer === null)
			return;
		SQ.call(this.mSQHandle, 'rr_setPopupOpen', true);

		// On the camp screen itself, not inside the follower layer: the game's popup layer (z-index 99999) then sits
		// above the whole follower screen
		var popup = this.mContainer.createPopupDialog('Unlock Perk', null, null, 'rr-unlock-perk-popup');
		this.mRRPopup = popup;

		var content = $('<div class="rr-unlock-perk-content"/>');
		var left = $('<div class="rr-unlock-left"/>');
		content.append(left);
		left.append($('<div class="rr-unlock-back"/>'));
		left.append($('<img class="rr-unlock-icon" src="' + Path.GFX + _perk.Icon + '"/>'));
		left.append($('<img class="rr-unlock-ring" src="' + Path.GFX + Asset.PERK_SELECTION_FRAME + '"/>'));
		var right = $('<div class="rr-unlock-right"/>');
		content.append(right);
		right.append($('<div class="rr-unlock-name title-font-normal font-bold font-color-title">' + _perk.Name + '</div>'));
		if (_perk.Flavor)
			right.append($('<div class="rr-unlock-flavor description-font-small font-style-italic">' + _perk.Flavor + '</div>'));
		right.append($('<div class="rr-unlock-text description-font-small font-color-description">' + _perk.Description + '</div>'));
		popup.addPopupDialogContent(content);

		popup.addPopupDialogOkButton(function ()
		{
			self.rrClosePerkPopup();
			if (self.mRRData === null)
				return;
			SQ.call(self.mSQHandle, 'rr_onLearnPerk', [self.mRRData.ID, _perk.ID, self.mRRData.Slot], function (_newData)
			{
				if (_newData !== null && _newData !== undefined && self.mRRDialog !== null)
					self.rrFillFollower(_newData);
			});
		});
		popup.addPopupDialogButton('Cancel', 'l-cancel-button', function ()
		{
			self.rrClosePerkPopup();
		});
	}
	catch (e)
	{
		this.rrReportError('rrShowPerkPopup', e);
	}
};

WorldCampfireScreen.prototype.rrClosePerkPopup = function ()
{
	if (this.mRRPopup === undefined || this.mRRPopup === null)
		return;
	this.mRRPopup.destroyPopupDialog();
	this.mRRPopup = null;
	if (this.mSQHandle !== null)
		SQ.call(this.mSQHandle, 'rr_setPopupOpen', false);
};

WorldCampfireScreen.prototype.rrCloseFollower = function ()
{
	this.rrClosePerkPopup();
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
		var sub = t < _data.Tier ? '&#10003; Complete' : (t === _data.Tier ? 'Current tier' : _data.TierPoints[t] + ' perk points');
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
			// Same look as the reputation bars in the Relations screen (vanilla classes from controls.css)
			var bar = $('<div class="rr-bar ui-control-stats-progressbar-container-relations"/>');
			bar.append($('<div class="rr-bar-fill ui-control-stats-progressbar relations"/>').css('width', Math.min(100, 100 * goal.Progress / goal.Max) + '%'));
			bar.append($('<div class="rr-bar-text text-font-small font-color-progressbar-label">' + goal.Progress + ' / ' + goal.Max + '</div>'));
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

	// The arrows, in a layer under the perks; the perk names are then placed clear of them (rrPlaceNames, below)
	var arrowLayer = $('<div class="rr-arrow-layer"/>');
	field.append(arrowLayer);
	var arrowSegments = this.rrDrawArrows(arrowLayer, _data.Perks, byId);
	var nameLabels = [];
	var tip = $('<div class="rr-tip display-none"/>');

	// Perks look like a brother's: a gold ring once learned (the game's own perk frame), the picture in grey until
	// then, and faded while its requirements are missing. A perk that can be learned gets the ring on mouse-over.
	for (i = 0; i < _data.Perks.length; ++i)
	{
		(function (perk)
		{
			var cls = perk.Owned ? 'is-owned' : (perk.CanLearn ? 'is-available' : (perk.Reachable ? 'is-reachable' : 'is-locked'));
			var node = $('<div class="rr-node ' + cls + '"/>');
			node.css({ left: RRFollowerScreen.toRem(perk.X), top: RRFollowerScreen.toRem(perk.Y) });
			node.append($('<div class="rr-node-back"/>'));
			node.append($('<img class="rr-node-icon' + (perk.Owned ? '' : ' is-grayscale') + '" src="' + Path.GFX + perk.Icon + '"/>'));
			var ring = $('<img class="rr-node-ring' + (perk.Owned || perk.CanLearn ? '' : ' display-none') + '" src="' + Path.GFX + Asset.PERK_SELECTION_FRAME + '"/>');
			node.append(ring);
			var name = $('<span>' + perk.Name + '</span>');
			var nameDiv = $('<div class="rr-node-name text-font-small"/>').append(name);
			node.append(nameDiv);
			field.append(node);
			nameLabels.push({ Perk: perk, Span: name, Div: nameDiv });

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
				// As for a brother: the game's "Unlock Perk" box asks first
				node.click(function ()
				{
					tip.addClass('display-none');
					self.rrShowPerkPopup(perk);
				});
			}
		})(_data.Perks[i]);
	}

	this.rrPlaceNames(field, nameLabels, arrowSegments, _data.Perks);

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

// Right-click on a follower's seat in the camp: the backend decides what it does (the Fence opens the Taxidermist
// while Mobile Shop is learned, rr/ui/follower_screen.nut). Left-click stays as it was.
var rr_createSlot = WorldCampfireScreenMainDialogModule.prototype.createSlot;
WorldCampfireScreenMainDialogModule.prototype.createSlot = function (_data, _i, _content)
{
	rr_createSlot.call(this, _data, _i, _content);
	if (_data == null || _data.Image == null || _data.Image == '' || _data.ID == 'locked')
		return;
	var self = this;
	// The seat's own picture (the highlighted copy behind it takes no clicks)
	_content.find('.slot' + _i).not('.no-pointer-events').mousedown(function (_event)
	{
		if (_event.which !== 3)
			return;
		if (self.mParent.mSQHandle !== null)
			SQ.call(self.mParent.mSQHandle, 'rr_onSlotRightClicked', _i);
		return false;
	});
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
