//--------------------
class CTVE_NavigationAssist expands NavigationPoint
//--------------------
	native;

//-----------------------------
// Used by player and pawns to assist in navigating around the world
//-----------------------------
// VARIABLES:
//
// bNarrowOpening - Denotes a narrow opening (a narrow doorway) where pawns and players
//					should be assisted moving through to avoid colliding with edges.
//					Point the directional arrow in the direction of flow through opening.
//
// MaxStepHeightOverride  - Overrides the normal MaxStepHeight of pawns. Forces step up tests 
//							to use this height in order to fit through low openings. Also
//							effects path node building.
//-----------------------------

#exec Texture Import File=Textures\CTVE_NaviMagnet.pcx Name=CTVE_NaviMagnet Mips=Off Flags=2

var() bool	bNarrowOpening;
var() float MaxStepHeightOverride;

//-----------------------------
function Touch( actor Other )
//-----------------------------
{
}

//-----------------------------
function UnTouch( actor Other )
//-----------------------------
{
}

//-----------------------------

defaultproperties
{
      bCollideWhenPlacing=False
      bDirectional=True
      Texture=Texture'Engine.CTVE_NaviMagnet'
      CollisionRadius=40.000000
      bCollideActors=True
}
