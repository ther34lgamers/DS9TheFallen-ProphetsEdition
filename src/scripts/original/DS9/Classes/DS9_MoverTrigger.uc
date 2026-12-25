/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_MoverTrigger
*
*  Author        Michel de Messieres
* 
*  Date          00-07-31
*
*	NOTE: This is a debug tool for Steve so he can activate movers without the required items and hear the sound fx.
*
*********************************************************************************/
class DS9_MoverTrigger expands PickUp;

var() float Range;

function Activate()
{
	local Mover A;

	foreach RadiusActors( class'Mover', A, Range )
	{
		if( CTV_ElevatorMover( A ) == None )
			A.Trigger( Level.Player, Level.Player );
	}
}

