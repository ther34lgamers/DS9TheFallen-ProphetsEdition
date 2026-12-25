/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_BubbleGenerator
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

class DS9_BubbleGenerator expands CTVE_Generator;

var()	float	RisingSpeed;	// about how fast bubbles float to surface ( Def: 50 )
var()	float	BubbleLife;		// how long bubbles last	( Def: 2 )
var()	float	BubbleSize;		// average bubble size	( Def: 0.04 )
var()   float	SpawnRange;		// max distance from center bubble is spawned ( Def: 30 )
var()	float   BubbleRate;		// how fast we spawn bubbles
var()	float	MaxViewDist;	// max dist bubbles can be seen

#exec TEXTURE IMPORT NAME=DS9_Bubbles FILE=Textures\DS9_Bubble.pcx Mips=Off Mask=Off Flags=2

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

	MM.LifeSpan = BubbleLife/2 + rand * BubbleLife;

	MM.DrawScale = BubbleSize/2 + rand * BubbleSize;

	MM.Velocity = Vect( 0, 0, 0 );
	MM.Velocity.Z = RisingSpeed * MM.DrawScale / BubbleSize;

	MM.ScaleGlow = rand / 2 + 0.5;	
}

/*****************************************************************************
  FUNCTION:     Tick
  DESCRIPTION:
  REVISIONS:    99-09-29 Michel  -started-
*****************************************************************************/
function Tick( float deltaTime )
{
	local float distToPlayer;
	local float adjustRateFactor;

	distToPlayer = VSize( Level.Player.Location - Location );


	// scale rate from bubblerate to 1.0 for min rate
	if( distToPlayer > MaxViewDist )
		Rate = 1.0; // slow it way down
//	else if( distToPlayer < MaxViewDist/2 )
//		Rate = BubbleRate;
	else
	{
		adjustRateFactor = distToPlayer / MaxViewDist;
		Rate = (1-BubbleRate) * adjustRateFactor + BubbleRate;
		if( Rate < BubbleRate )
			Rate = BubbleRate;
		if( Rate > 1.0 )
			Rate = 1.0;
	}
}

/*****************************************************************************
  FUNCTION:     DefaultProperties
  DESCRIPTION:
  REVISIONS:    99-09-29 Michel  -started-
*****************************************************************************/
function PostBeginPlay()
{
	Super.PostBeginPlay();
}


/*****************************************************************************
  STATE:        DefaultProperties
  DESCRIPTION:
  REVISIONS:    99-09-29 Michel  -started-
*****************************************************************************/
