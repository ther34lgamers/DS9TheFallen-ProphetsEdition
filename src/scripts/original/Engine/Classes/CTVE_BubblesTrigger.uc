/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class		CTVE_BubblesTrigger
*
*  Author		Michel de Messieres
*
*  Wacky levels have multiple water levels for one pool so we need to trigger the new heights - 
*
*********************************************************************************/

class CTVE_BubblesTrigger expands Triggers;

function Trigger( actor Other, pawn EventInstigator )
{
	if( Other.Bubbles != None )
		Other.Bubbles.SeedLocation.Z = Location.Z + CollisionHeight;
}
