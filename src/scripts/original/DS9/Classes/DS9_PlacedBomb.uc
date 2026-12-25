/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_PlacedBomb 
*
*  Author        Michel de Messieres
*
*  Date          00-01-24
* 
*********************************************************************************/

class DS9_PlacedBomb expands Decoration;

#exec MESH C3DIMPORT MESH=DS9_PlacedBomb C3DFILE=MODELS\FedSeqCharge.c3d

var float RotaRate;		// how fast it Rotate
var Rotator r;
event Landed( Vector HitNormal )
{
	SetPhysics( PHYS_None );
	r=Rotation;
	GotoState('FallOver');
}

state FallOver
{
	function Tick(float DeltaTime)
	{
		if(Rotation.roll < 16384)
		{			
			r.roll = Rotation.roll + DeltaTime * RotaRate;
			SetRotation(r);
		}
	}
}

