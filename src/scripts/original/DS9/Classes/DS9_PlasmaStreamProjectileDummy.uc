/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_PlasmaStreamProjectileDummy
*
*  Author        Michel de Messieres 
*
*  Date          99-09-30
*
*  Description   Used to help projectile find pawns it is close to.
*
*********************************************************************************/

class DS9_PlasmaStreamProjectileDummy expands Projectile;

simulated function ProcessTouch(Actor Other, Vector HitLocation)
{
	if( Owner == None || DS9_PlasmaStreamProjectile( Owner ) == None )
	{
		Destroy();
		return;
	}

	DS9_PlasmaStreamProjectile( Owner ).GotDummyHit( Other, HitLocation );
}

