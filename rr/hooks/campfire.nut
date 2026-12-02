// Hiring cost depends on the slot being filled: remember which slot the hire screen was opened for
::RR.HooksMod.hook("scripts/ui/screens/world/modules/world_campfire_screen/campfire_hire_dialog_module", function(q) {
	q.setCurrentSlot = @(__original) { function setCurrentSlot( _s )
	{
		::RR.HireSlot = _s;
		__original(_s);
	}}.setCurrentSlot;
});
