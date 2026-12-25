/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         CTV_TouchZone
*
*  Author        Michel
*
*  Date          06-07-00
*
*  If something needs to get touch events on a larger zone, say like a subspace mine?
*
*********************************************************************************/
class CTV_TouchZone expands Effects;

event Touch( Actor Other )
{
	if( Owner != None )
		Owner.Touch( Other );
}

// WARNING - This function failing
function UpdateTouching()
{
	local Actor A;

	if( Owner == None )
		return;

	ForEach TouchingActors( class'Actor', A )
		Owner.Touch( A );
}

