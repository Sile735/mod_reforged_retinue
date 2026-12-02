// Reforged Retinue: "Look for Followers" in the tavern footer. It opens after buying the men a round
// (the backend decides, see rr/tavern.nut); the search result is shown where the drinking result usually goes.
"use strict";

var rrTavernCreateDIV = WorldTownScreenTavernDialogModule.prototype.createDIV;
WorldTownScreenTavernDialogModule.prototype.createDIV = function (_parentDiv)
{
	rrTavernCreateDIV.call(this, _parentDiv);
	var self = this;

	var footer = this.mDialogContainer.findDialogFooterContainer();
	var layout = $('<div class="rr-tavern-search-button"/>');
	footer.append(layout);
	this.mRRSearchButton = layout.createTextButton('Look for Followers', function ()
	{
		self.rrLookForFollowers();
	}, '', 1);
	this.mRRSearchButton.enableButton(false);

	// The hint sits in a small framed panel next to the button; the inner cell centres one or two lines
	var hintBox = $('<div class="rr-tavern-search-hint"/>');
	footer.append(hintBox);
	this.mRRSearchHint = $('<div class="rr-tavern-search-hint-text text-font-small font-bottom-shadow font-color-description"/>');
	hintBox.append(this.mRRSearchHint);
};

var rrTavernUpdateButtons = WorldTownScreenTavernDialogModule.prototype.updateButtons;
WorldTownScreenTavernDialogModule.prototype.updateButtons = function (_data)
{
	rrTavernUpdateButtons.call(this, _data);
	if (this.mRRSearchButton === undefined || this.mRRSearchButton === null || _data === null || _data === undefined)
		return;

	if ('RRCanSearch' in _data)
		this.mRRSearchButton.enableButton(_data.RRCanSearch === true);
	if ('RRHint' in _data && _data.RRHint !== null)
		this.mRRSearchHint.html(_data.RRHint);
};

WorldTownScreenTavernDialogModule.prototype.rrLookForFollowers = function ()
{
	var self = this;
	SQ.call(this.mSQHandle, 'rr_onLookForFollowers', null, function (_data)
	{
		if (_data === null || _data === undefined)
			return;
		if ('Assets' in _data && _data.Assets !== null)
			self.mAssets.loadFromData(_data.Assets);

		if (_data.Text !== null)
		{
			var parsed = XBBCODE.process({ text: _data.Text, removeMisalignedTags: false, addInLineBreaks: true });
			self.mRightDetailsPanel.Result.empty();
			self.mRightDetailsPanel.Result.append($('<div class="text-font-medium font-bottom-shadow font-color-description"/>').html(parsed.html));
		}
		self.updateButtons(_data);
	});
};
