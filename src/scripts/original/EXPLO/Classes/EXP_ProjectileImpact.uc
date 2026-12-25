/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         EXP_ProjectileImpact
*
*  Author        Michel de Messieres
*********************************************************************************/

class EXP_ProjectileImpact expands CTVE_Sprite;

var float speed, size, life;

function PostBeginPlay()
{
	local EXP_Projectile theProj;
	local int i;

	theProj = EXP_Projectile( Owner );

	if( theProj == None )
	{
		Destroy();
		return;
	}

	ColorFilter = theProj.ColorFilter;

	speed = theProj.ImpactSpeed;
	size = theProj.ImpactSize;
	life = 1.0;

	for( i = 0; i < theProj.ImpactCount; ++i )
		NewMM();

	LifeSpan = life + life * 0.5;
	DrawScale = 0.0;	// not visible
}

function NewMM()
{
	local CTVE_MultiMesh MM;

	MM = NewMultiMesh();
	MM.DrawScale = size * FRand() + size / 2.0;
	MM.Lifespan = life * FRand() + life / 2.0;
	MM.Velocity = ( Vect( 0,0,1 ) + VRand() ) * ( Speed * FRand() + Speed / 2 );
	MM.ColorFilter = ColorFilter * FRand();
	MM.Acceleration = Vect( 0,0,-500 );
}


