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
