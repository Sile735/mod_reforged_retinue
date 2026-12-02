// Saving: our state goes into MSU flags before the world writes its flags (the flags are written first in a save)
::RR.HooksMod.hook("scripts/states/world_state", function(q) {
	q.onSerialize = @(__original) { function onSerialize( _out )
	{
		::RR.saveState();
		__original(_out);
	}}.onSerialize;
});
