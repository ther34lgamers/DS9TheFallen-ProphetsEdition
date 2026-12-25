/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_LiquidDrop
*
*  Author        Michel de Messieres
*
*  Date          99-10-04
*
*  Portability   Platform dependent (unreal)
*
*  Description   spawns drop of liquid
*
*********************************************************************************/

class DS9_LiquidDrop expands CTVE_Generator;
var bool bBurst;	// does this explode into little drops
var float SpawnRange;

/*****************************************************************************
  FUNCTION      SetUpMultiMesh
  DESCRIPTION:  
  REVISIONS:    99-11-06 Michel  -started-
*****************************************************************************/
function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{
	local float indexScale;
	local float distAdjust;
	local float timeAdjust;
	local float baseSpeed;
	local float velocityAdjust;

	baseSpeed = VSize( Velocity );

	indexScale = float( MaxGenerated - Index ) / float(MaxGenerated);	// DS9-on-469e: written out as the original compiler built it (469e's UCC picks the other operator)

	MM.Velocity = Velocity;

	distAdjust = -SpawnRange * Index / MaxGenerated;
	timeAdjust = distAdjust / baseSpeed;
	velocityAdjust = timeAdjust * Acceleration.Z;

	MM.Location += distAdjust * Velocity / baseSpeed;
	MM.DrawScale = Size * indexScale;
	MM.Acceleration = Acceleration;
	MM.Velocity.Z += velocityAdjust;
}

/*****************************************************************************
  STATE:        DefaultProperties
  DESCRIPTION:
  REVISIONS:    99-09-29 Michel  -started-
*****************************************************************************/
