/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_WindParticles
*
*  Author        Michel de Messieres
*
*  Date          00-01-24
*
*  Portability   Platform dependent (unreal)
*
*  Description   
*
*********************************************************************************/

class CTV_WindParticles expands CTVE_Generator;

var float ParticleDistance;	// how far we spawn from location
var vector WindMag;			// the direction we go
var float Ratio;

/*****************************************************************************
  FUNCTION:     SetUpMultiMesh   
*****************************************************************************/
function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{
	MM.Acceleration = VRand() * 50;
}

/*****************************************************************************
  FUNCTION:     Tick
*****************************************************************************/
function Tick( float DeltaTime )
{
	local vector path;
	path = WindMag / VSize( WindMag );
	SetLocation( Level.Player.Location - path * ParticleDistance );
	Speed = Ratio * 30 * VSize( WindMag ); // this is how fast the particles fly
	
	if( Speed < 120 * Ratio )
		Speed = 120 * Ratio;

	ActorLifeSpan = 3 * ParticleDistance / Speed;
	SetRotation( Rotator( Level.Player.Location - Location ) );
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
