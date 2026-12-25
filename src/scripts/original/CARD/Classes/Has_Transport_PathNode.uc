/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         Has_Transport_PathNode
*
*  Author        Michel de Messieres
*
*  Date          00-01-24
* 
*********************************************************************************/

/*********************************************************************************

	See Has_Transport for instructions.

*********************************************************************************/

class Has_Transport_PathNode expands Keypoint;

var( Has_Transport_PathNode ) bool bLandingGear;	// toggle landing gear at this point
var( Has_Transport_PathNode ) bool bNoTurn;			// don't rotate as we move to next ( ie - touch down )
var( Has_Transport_PathNode ) float Speed;			// how fast we move to next node

function Has_Transport_PathNode NextNode()
{
	local Has_Transport_PathNode A;
	ForEach AllActors( class'Has_Transport_PathNode', A )
		if( ( A.Tag == Event && Event !='' ) || ( A.Event == Tag && Tag != '' ) )
			return A;
	return None;
}

