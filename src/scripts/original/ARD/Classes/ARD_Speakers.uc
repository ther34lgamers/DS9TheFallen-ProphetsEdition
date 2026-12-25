/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         ARD_Speakers
*
*  Author        Simon Hallam / Michel de Messieres
*
*  Date          00-03-08
*********************************************************************************/
class ARD_Speakers expands Decoration;

#exec MESH C3DIMPORT MESH=ARD_SpeakersMesh C3DFILE=MODELS\ARD_Speakers.c3d

var( ARD_Speakers ) int Health;

state BlowingUp
{
	function TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation,
                                        Vector momentum, name damageType)
	{
	}

	begin:
		BlowUp();	
}

function BlowUp()
{
	Spawn( class'Corner_Explosion', self, , Location, Rotation );
	SetCollision( false, false, false );	// so fragments can spawn
    skinnedFrag(class'CTV_Fragment1', MultiSkins[0], Vect(20000,0,0), 0.2, 8 );
	Destroy();
}


function TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation, Vector momentum, name damageType)
{
	return;

	if( bDeleteMe || Health <= 0 )
		return;

	Health -= NDamage;

	if( Health <= 0 )
		GotoState( 'BlowingUp' );
}

