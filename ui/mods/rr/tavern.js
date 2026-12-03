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

	// The Herald's Loose Tongues: "Grease a Palm" on the left of the footer, shown only while it can be used
	var questionLayout = $('<div class="rr-tavern-question-button display-none"/>');
	footer.append(questionLayout);
	this.mRRQuestionLayout = questionLayout;
	this.mRRQuestionButton = questionLayout.createTextButton('Grease a Palm', function ()
	{
		self.rrQuestionMore();
	}, '', 1);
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

	if (this.mRRQuestionButton !== undefined && 'RRCanQuestion' in _data)
	{
		if (_data.RRCanQuestion === true)
		{
			this.mRRQuestionLayout.removeClass('display-none').addClass('display-block');
			this.mRRQuestionButton.enableButton(_data.RRQuestionPrice <= this.mAssets.getValues().Money);
			// The price sits in the label, with the game's crown icon
			this.mRRQuestionButton.changeButtonText('Grease a Palm <img class="rr-tavern-price-icon" src="' + Path.GFX + 'ui/tooltips/money.png"/>' + _data.RRQuestionPrice);
			this.mRRQuestionButton.bindTooltip({ contentType: 'msu-generic', modId: 'mod_reforged_retinue', elementId: 'Tavern.QuestionMore' });
		}
		else
		{
			this.mRRQuestionLayout.removeClass('display-block').addClass('display-none');
		}
	}
};

WorldTownScreenTavernDialogModule.prototype.rrQuestionMore = function ()
{
	var self = this;
	SQ.call(this.mSQHandle, 'rr_onQuestionMore', null, function (_data)
	{
		if (_data === null || _data === undefined)
			return;
		if ('Assets' in _data && _data.Assets !== null)
			self.mAssets.loadFromData(_data.Assets);
		if (_data.Text !== null)
			self.mLeftDetailsPanel.Result.append($('<div class="rr-tavern-question-result text-font-medium font-bottom-shadow font-color-positive-value"/>').text(_data.Text));
		self.updateButtons(_data);
	});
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
