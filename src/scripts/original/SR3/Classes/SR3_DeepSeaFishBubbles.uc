/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         SR3_DeepSeaFishBubbles
*
*  Author        Michel de Messieres
*
*  Date          99-10-04
*
*  Portability   Platform dependent (unreal)
*
*  Description   spawns bubbles
*
*********************************************************************************/

class SR3_DeepSeaFishBubbles expands CTVE_Generator;

var()	float	RisingSpeed;	// about how fast bubbles float to surface ( Def: 50 )
var()	float	BubbleLife;		// how long bubbles last	( Def: 2 )
var()	float	BubbleSize;		// average bubble size	( Def: 0.04 )
var()   float	SpawnRange;		// max distance from center bubble is spawned ( Def: 30 )
var()	float   BubbleRate;		// how fast we spawn bubbles
var()	float	MaxViewDist;	// max dist bubbles can be seen

var float surfaceHeight;

/*****************************************************************************
  FUNCTION      SetUpMultiMesh
  DESCRIPTION:  
  REVISIONS:    99-09-28 Michel  -started-
*****************************************************************************/
function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{
	local float rand;

	rand = FRand();

	MM.Location += VRand() * SpawnRange;

	MM.DrawScale = BubbleSize/2 + rand * BubbleSize;

	if( FRand() < 0.3 )
		MM.DrawScale *= 5;

	MM.Velocity = VRand() * 20;

//	MM.Acceleration.Z = 5 * RisingSpeed * MM.DrawScale / BubbleSize;
	MM.Velocity.Z = RisingSpeed * MM.DrawScale / BubbleSize;

	if( surfaceHeight > MM.Location.Z )
		MM.LifeSpan = ( surfaceHeight - MM.Location.Z ) / MM.Velocity.Z;
	else
		MM.LifeSpan = BubbleLife / 2.0 + rand * BubbleLife;
//	MM.Velocity.Z = 0;

	MM.ScaleGlow = rand / 2 + 0.5;
}

/*****************************************************************************
  FUNCTION:     DefaultProperties
  DESCRIPTION:
  REVISIONS:    99-09-29 Michel  -started-
*****************************************************************************/
function PostBeginPlay()
{
	if( Level.Player.bubbles != None )
		surfaceHeight = Level.Player.bubbles.SeedLocation.Z;

	Super.PostBeginPlay();
}

/*****************************************************************************
  FUNCTION:     Tick
  DESCRIPTION:
  REVISIONS:    99-09-29 Michel  -started-
*****************************************************************************/
function Tick( float deltaTime )
{
	Rate += deltaTime / 100;
}


/*****************************************************************************
  STATE:        DefaultProperties
  DESCRIPTION:
  REVISIONS:    99-09-29 Michel  -started-
*****************************************************************************/
