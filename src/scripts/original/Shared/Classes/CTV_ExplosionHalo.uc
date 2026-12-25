/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_ExplosionHalo
*
*  Author        Michel de Messieres
*
*  Date          99-09-21
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/

class CTV_ExplosionHalo extends CTVE_Sprite;

/******************
Editable Variables
*******************/

var float  VelocityZ;		// useful for vertical rising smoke plumes - Default 0 - Get it off floor for best
var float  DeltaScale;		// how fast it grows or shrinks - Default 3 ( 3x in 3 seconds )
var float  LifeSpan;		// how long it survives - Default 1.0
var bool   GrowAndShrink;	// does glow shrink or just keep expanding - Default True
var float  BurnLevel;		// Default 1.0 - Higher means faster fade at end and start, longer bright time		
var class<actor> Type;		// Actor type to generate - ex: Class'CTV_ExplosionRedSmoke' is default

/******************
Internal Variables
*******************/

var float		 EffectTime;	// uses to time finish

var actor		 Spawned;		// what we must destory
var bool		 bDidSetUp;		// tick calls setup on first pass only

/*****************************************************************************
  STATE:        SetUp
  DESCRIPTION:
  REVISIONS:    99-09-22 Michel  -started-
*****************************************************************************/
function SetUp()
{
	if( bDidSetUp )
		return;
	bDidSetUp = True;

	if( Type != None )
		Spawned = Spawn( Type ,,, Location, );
}

/*****************************************************************************
  FUNCTION:     Tick
  DESCRIPTION:
  REVISIONS:    99-09-22 Michel  -started-
*****************************************************************************/
function Tick( float DeltaTime )
{
	local Vector NewLoc;

	SetUp(); // called only on first pass

	EffectTime += DeltaTime;

	if( GrowAndShrink )
	{
		if( EffectTime > LifeSpan / 2 )
			Spawned.DrawScale -= DrawScale * DeltaScale * DeltaTime;
		else
			Spawned.DrawScale += DrawScale * DeltaScale * DeltaTime;
	}
	else
		Spawned.DrawScale += DrawScale * DeltaScale * DeltaTime;

	Spawned.ScaleGlow = BurnLevel * ( LifeSpan - EffectTime ) / LifeSpan;

	NewLoc = Location;
	NewLoc.Z += VelocityZ * DeltaTime;
	SetLocation( NewLoc );
	Spawned.SetLocation( NewLoc );

	if( EffectTime > LifeSpan )
		Destroy();
}

/*****************************************************************************
  FUNCTION:     Destroyed
  DESCRIPTION:
  REVISIONS:    99-09-22 Michel  -started-
*****************************************************************************/
function Destroyed()
{
	if( Spawned != None )
		Spawned.Destroy();
	Spawned = None;
}

/*****************************************************************************
  STATE:        defaultproperties
  DESCRIPTION:
  REVISIONS:    99-09-22 Michel  -started-
*****************************************************************************/
