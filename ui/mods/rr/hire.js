// Reforged Retinue: the camp's hire screen shows "Person - The Role" (built in rr/hooks/campfire.nut).
// Long names are shrunk until they fit their row, in the list and in the details panel.
"use strict";

var rrHireFitName = function (_name)
{
	if (_name === null || _name === undefined || _name.length === 0 || _name.find('.rr-hire-name').length === 0)
		return;
	var available = _name.parent().width() - _name.position().left - 10;
	if (available <= 0)
		return;	// not laid out yet
	_name.css('font-size', '');
	var size = parseFloat(_name.css('font-size'));
	while (_name[0].scrollWidth > available && size > 11)
	{
		size -= 1;
		_name.css('font-size', size + 'px');
	}
};

var rrHireFitAll = function (_module)
{
	if (_module.mListScrollContainer)
	{
		_module.mListScrollContainer.find('.name').each(function ()
		{
			rrHireFitName($(this));
		});
	}
	if (_module.mDetailsPanel && _module.mDetailsPanel.CharacterName)
		rrHireFitName(_module.mDetailsPanel.CharacterName);
};

var rrHireAddListEntry = WorldCampfireScreenHireDialogModule.prototype.addListEntry;
WorldCampfireScreenHireDialogModule.prototype.addListEntry = function (_data)
{
	var ret = rrHireAddListEntry.call(this, _data);
	var self = this;
	setTimeout(function () { rrHireFitAll(self); }, 50);
	return ret;
};

var rrHireUpdateDetailsPanel = WorldCampfireScreenHireDialogModule.prototype.updateDetailsPanel;
WorldCampfireScreenHireDialogModule.prototype.updateDetailsPanel = function (_element)
{
	rrHireUpdateDetailsPanel.call(this, _element);
	rrHireFitName(this.mDetailsPanel.CharacterName);
	rrHireShowUpkeep(this, _element);
};

// Wage and food a day, in the Costs row after the up-front price, in the same style:
// Up Front [crowns] 150      Wage [daily crowns] 20      Food [food] 2.5
// The row becomes three groups (name, icon, value) spread evenly across the panel (css/hire.css).
var rrHireShowUpkeep = function (_module, _element)
{
	var costs = _module.mDetailsPanel.InitialMoneyCostsText;
	if (costs === null || costs === undefined)
		return;
	var row = costs.closest('.row.is-initial-costs');
	row.find('.rr-upkeep').remove();
	var data = (_element !== null && _element !== undefined) ? _element.data('entry') : null;
	if (data === null || data === undefined || data.RR_Wage === undefined)
	{
		row.removeClass('rr-costs-row');
		return;
	}

	// The game's own "Up Front" name and price become the first group (once)
	if (row.children('.rr-cost-group').length === 0)
	{
		var first = $('<div class="rr-cost-group"/>');
		first.append(row.children('.costs-label'));
		first.append(row.children('.l-costs-container'));
		row.append(first);
	}
	row.addClass('rr-costs-row');

	var add = function (_name, _icon, _value)
	{
		var group = $('<div class="rr-cost-group rr-upkeep"/>');
		group.append($('<div class="costs-label title-font-normal font-bold font-bottom-shadow font-color-title">' + _name + '</div>'));
		var box = $('<div class="l-costs-container"/>');
		box.append($('<img src="' + Path.GFX + _icon + '"/>'));
		box.append($('<div class="label text-font-normal font-bottom-shadow font-color-description">' + _value + '</div>'));
		group.append(box);
		row.append(group);
	};
	add('Wage', 'ui/icons/asset_daily_money.png', data.RR_Wage);
	add('Food', 'ui/icons/asset_food.png', data.RR_Food);
};

// ----- The Marshal's Eye for Talent: talents on the town's hire screen after a tryout -----
// The backend sends RR_Talents (rr/hooks/perks_marshal.nut) only with the perk and after a tryout. If another mod
// already shows talents (it sends Talents), that mod's display is kept and nothing is added.
var rrTalentIcons = [Asset.ICON_HEALTH, Asset.ICON_BRAVERY, Asset.ICON_FATIGUE, Asset.ICON_INITIATIVE,
	Asset.ICON_MELEE_SKILL, Asset.ICON_RANGE_SKILL, Asset.ICON_MELEE_DEFENCE, Asset.ICON_RANGE_DEFENCE];

var rrTownHireUpdateDetailsPanel = WorldTownScreenHireDialogModule.prototype.updateDetailsPanel;
WorldTownScreenHireDialogModule.prototype.updateDetailsPanel = function (_element)
{
	rrTownHireUpdateDetailsPanel.call(this, _element);
	try
	{
		if (_element === null || _element === undefined || _element.length === 0)
			return;
		var data = _element.data('entry');
		if (!data || !data.IsTryoutDone || !data.RR_Talents || data.Talents !== undefined)
			return;

		var container = this.mDetailsPanel.CharacterTraitsContainer;
		for (var i = 0; i < data.RR_Talents.length; ++i)
		{
			var talent = data.RR_Talents[i];
			var entry = $('<span class="rr-talent"/>');
			entry.append($('<img class="rr-talent-attribute" src="' + Path.GFX + rrTalentIcons[talent.Attribute] + '"/>'));
			entry.append($('<img class="rr-talent-stars" src="' + Path.GFX + 'ui/icons/talent_' + talent.Stars + '.png"/>'));
			container.append(entry);
		}
	}
	catch (e)
	{
		console.error('Reforged Retinue (Eye for Talent): ' + e);
	}
};

// ----- Eye for Talent: send a recruit away after his tryout -----
// A Dismiss button in the place of "Try out", which the game hides once the tryout is done. Shown on the same terms as
// the talents above (RR_Talents is only sent with the perk and after a tryout).
// It ignores clicks for a moment after it appears: it comes up right under the cursor that just clicked "Try out", and
// the next recruit's comes up right after a dismissal, so a double click would send a man away by accident.
var rrDismissDelay = 500;

var rrTownHireCreateDIV = WorldTownScreenHireDialogModule.prototype.createDIV;
WorldTownScreenHireDialogModule.prototype.createDIV = function (_parentDiv)
{
	rrTownHireCreateDIV.call(this, _parentDiv);
	this.mRRDismissLayout = null;
	this.mRRDismissShownAt = 0;
	if (this.mDetailsPanel.DismissButton)
		return;	// another mod already has one

	var self = this;
	var layout = $('<div class="l-tryout-button"/>');	// same place and size as "Try out"
	this.mDetailsPanel.Container.find('.is-button-container').append(layout);
	layout.createTextButton("Dismiss", function ()
	{
		if (self.mSelectedEntry === null || new Date().getTime() - self.mRRDismissShownAt < rrDismissDelay)
			return;
		self.rrDismissRosterEntry(self.mSelectedEntry.data('entry').ID);
	}, '', 1);
	layout.hide();
	this.mRRDismissLayout = layout;
};

var rrTownHireDestroyDIV = WorldTownScreenHireDialogModule.prototype.destroyDIV;
WorldTownScreenHireDialogModule.prototype.destroyDIV = function ()
{
	this.mRRDismissLayout = null;	// removed along with the panel
	rrTownHireDestroyDIV.call(this);
};

var rrTownHireUpdateDetailsPanelDismiss = WorldTownScreenHireDialogModule.prototype.updateDetailsPanel;
WorldTownScreenHireDialogModule.prototype.updateDetailsPanel = function (_element)
{
	rrTownHireUpdateDetailsPanelDismiss.call(this, _element);
	if (!this.mRRDismissLayout)
		return;
	var data = (_element !== null && _element !== undefined && _element.length > 0) ? _element.data('entry') : null;
	if (data && data.IsTryoutDone && data.RR_Talents)
	{
		this.mRRDismissShownAt = new Date().getTime();
		this.mRRDismissLayout.show();
	}
	else
	{
		this.mRRDismissLayout.hide();
	}
};

WorldTownScreenHireDialogModule.prototype.rrDismissRosterEntry = function (_entryID)
{
	var self = this;
	SQ.call(this.mSQHandle, 'onRRDismissRosterEntry', _entryID, function (_data)
	{
		if (!_data || _data.Result !== 0)
		{
			console.error('Reforged Retinue (Eye for Talent): could not dismiss the recruit');
			return;
		}

		// As after a hire: take him off the list (which selects the next man) and refresh the screen
		for (var i = 0; i < self.mRoster.length; ++i)
		{
			if (self.mRoster[i].ID === _entryID)
			{
				self.removeRosterEntry({ item: self.mRoster[i], index: i });
				break;
			}
		}
		self.mParent.loadAssetData(_data.Assets);
		self.updateListEntryValues();
		self.updateDetailsPanel(self.mSelectedEntry);
	});
};
