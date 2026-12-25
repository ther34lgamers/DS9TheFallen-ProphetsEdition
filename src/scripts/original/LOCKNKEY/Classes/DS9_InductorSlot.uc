//=============================================================================
// DS9_InductorSlot - Michel
//
// Place exactly where the inductor begins to slide into the slot
// Make direction arrow point out of the slot.
// This will send its event when the inductor is placed.
//=============================================================================
class DS9_InductorSlot expands CTVE_TricorderInfo;

function DoTrigger()
{
	local Actor A;
	if( Event != '' )
	{
		foreach AllActors( class 'Actor', A, Event )
		{
			A.Trigger( self, Level.Player );
		}
	}
}

