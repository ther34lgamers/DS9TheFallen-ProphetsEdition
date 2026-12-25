/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_BigBubbleBurst
*
*  Author        Michel de Messieres
*
*  Date          99-10-04
*
*  Portability   Platform dependent (unreal)
*
*  Description   spawns bubbles - rotation dictates flipped direction - for ex: fish, just pass rotation
*
*********************************************************************************/

class DS9_BigBubbleBurst expands CTVE_Generator;

var()	float	RisingSpeed;	// about how fast bubbles float to surface ( Def: 50 )
var()	float	BubbleLife;		// how long bubbles last	( Def: 2 )
var()	float	BubbleSize;		// average bubble size	( Def: 0.04 )
var()   float	SpawnRange;		// max distance from center bubble is spawned ( Def: 30 )
var()	float   BubbleRate;		// how fast we spawn bubbles

/*****************************************************************************
  FUNCTION      SetUpMultiMesh
  DESCRIPTION:  
  REVISIONS:    99-09-28 Michel  -started-
*****************************************************************************/
function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{
	MM.Location += VRand() * SpawnRange;

	MM.LifeSpan = BubbleLife/2 + FRand() * BubbleLife;

	MM.DrawScale = BubbleSize/2 + FRand() * BubbleSize;

	MM.Velocity = Vector( Rotation );

	MM.Velocity *= -50 / VSize( MM.Velocity ); // flip it

	MM.Velocity += VRand() * 10;

	MM.Velocity.Z = RisingSpeed * MM.DrawScale / BubbleSize;

	Rate = BubbleRate;

	MM.ScaleGlow = FRand() / 2 + 0.5;
}

/*****************************************************************************
  STATE:        DefaultProperties
  DESCRIPTION:
  REVISIONS:    99-09-29 Michel  -started-
*****************************************************************************/
