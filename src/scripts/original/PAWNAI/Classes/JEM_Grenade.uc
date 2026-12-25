/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         JEM_Grenade
*
*  Author        Paul Im
*********************************************************************************/
class JEM_Grenade expands DS9_PhaseGrenade;

#exec MESH C3DIMPORT MESH=JEM_Grenade C3DFILE=MODELS\JemHadarGrenade.c3d mlod=0


function Explosion( Vector HitLocation )
{
//	BroadCastMessage("Grenade Travelled -"$VSize(Location - StartVec));

	if (FRand() < 0.05 )	// 5% chance of a dud
		return;

	if( Instigator == None )
		Instigator = Level.Player;

//	Log("GRENADE : MomentumTransfer = "$MomentumTransfer);	
	HurtRadius(damage, 200, 'Exploded', MomentumTransfer, HitLocation);

	Spawn( class'ARD_ExplosionSmallBlue',,, HitLocation, Rotator(HitLocation));

	Destroy();	// now destroy the grenade and create fragments

//	PlayExplosion();

//	BroadCastMessage("AFTER DESTROY");

}



