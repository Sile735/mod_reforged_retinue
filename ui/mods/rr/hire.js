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
