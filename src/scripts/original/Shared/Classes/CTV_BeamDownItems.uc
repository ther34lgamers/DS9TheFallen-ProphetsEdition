//=============================================================================
// CTV_BeamDownItems
//=============================================================================
class CTV_BeamDownItems expands Triggers;

var() class<Inventory> beamDownItem[8];
var() bool bUseOnce;		// destroy when triggered?
var() bool bBeamToThisExactSpot;

// FIX ME - this need
var Inventory beamedDown[8];	// save a pointer to the last beam down - if player doesn't pick it up we have to prevent the next one

function Execute()
{
	local int i;
	local Inventory item;

	for( i = 0; i < 8; ++i )
	{
		if( beamDownItem[i] != None )
		{
			// check if this item was already beamed down
			if( beamedDown[i] == None || beamedDown[i].bDeleteMe || beamedDown[i].bCollideActors == false ) // did we pick it up?
				beamedDown[i] = Level.Player.BeamDownItem( Level.Player.Location, beamDownItem[i] );
		}
	}
}

function Trigger( actor Other, pawn EventInstigator )
{
	Execute();

	if( bUseOnce )
		Destroy();
}

