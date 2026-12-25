/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FallingAsh
*
*  Author        Michel de Messieres
*
*  Date          99-12-01
*
*  Portability   Platform dependent (unreal)
*
*  Description   let it snow, let it snow . . .
*
*********************************************************************************/

class DS9_FallingAsh expands DS9_Weather;

/*****************************************************************************
  FUNCTION:     RandomWeatherZone   
  DESCRIPTION:  Spawn a new weather element at this location
*****************************************************************************/
function Vector RandomWeatherZone()
{
	local vector v;

	v = SeedLocation;

	v.x += FRand() * SpawnRange - SpawnRange * 0.5;
	v.y += FRand() * SpawnRange - SpawnRange * 0.5;
	v.z += DropHeight + FRand() * DropHeightRange;

	return v;
}

/*****************************************************************************
  FUNCTION:     FallingEmberLoc   
  DESCRIPTION:  
*****************************************************************************/
function Vector FallingEmberLoc()
{
	local vector v;

	v = Level.Player.Location + VRand() * 500;
	v.Z = Level.Player.Location.Z + 500;

	return v;
}

/*****************************************************************************
  FUNCTION:     Tick   
  DESCRIPTION:  Drop occasional ash
*****************************************************************************/
function Tick( float deltaTime )
{
	Super.Tick( deltaTime );

	if( FRand() < 0.04 )
		Spawn( class'DS9_FallingEmber',,, FallingEmberLoc(), );
}

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:
  REVISIONS:    99-12-01 Michel  -started-
*****************************************************************************/
