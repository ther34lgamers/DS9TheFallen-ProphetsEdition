/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_GrigariSentryDrone_SparkFX
*  Author        Michel de Messieres
*
*********************************************************************************/
class DS9_GrigariSentryDrone_SparkFX expands CTVE_Sparks;

function PostBeginPlay()
{
	SetRotation( Rotator( Vect(0,0,1) ) );

	Super.PostBeginPlay();
}

function Tick( float deltaTime )
{
	Super.Tick( deltaTime );

	if( Owner != None )
	{
		SetLocation( Owner.Location - Vect(0,0,1) * Owner.CollisionHeight );
		SeedLocation = Location;
	}
	else
		Destroy();
}

