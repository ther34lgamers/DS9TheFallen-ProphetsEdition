/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_BeamOutActor
*
*  Author        Michel de Messieres
*********************************************************************************/
class CTV_BeamOutActor expands Triggers;

const MaxTags = 10;
var() name BeamOutTag[10];

event Trigger(actor Other, pawn EventInstigator)
{
	local actor A;
	local int i;

	if( Event != '' )
	{
		foreach AllActors( class'Actor', A, Event )
			Spawn( class'CTV_TransporterBeamOut', A, , A.Location );			

		foreach GhostActors( class'Actor', A, Event )
			A.Destroy();	
	}

	for( i = 0; i < MaxTags; ++i )
	{
		if( BeamOutTag[i] != '' )
		{
			foreach AllActors( class'Actor', A, BeamOutTag[i] )
				Spawn( class'CTV_TransporterBeamOut', A, , A.Location );			

			foreach GhostActors( class'Actor', A, BeamOutTag[i] )
				A.Destroy();		
		}
	}

	Destroy(); // never repeats
}

