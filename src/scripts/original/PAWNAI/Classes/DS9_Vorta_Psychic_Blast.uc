/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Vorta_Psychic_Blast
*
*  Author        Michel de Messieres AND very minor MODIFICATIONS BY:
*
*                 SSSS  IIII MM     MM  OOOO  NN    NN
*                SS  SS  II  MMM   MMM OO  OO NNN   NN
*                SS      II  MM M M MM OO  OO NN NN NN
*                 SSSS   II  MM MMM MM OO  OO NN  NNNN
*                    SS  II  MM     MM OO  OO NN   NNN
*                SS  SS  II  MM     MM OO  OO NN    NN
*                 SSSS  IIII MM     MM  OOOO  NN    NN
*
*  Date          00-02-08
*
*  Portability   Platform dependent (unreal)
*
*  Description	 Vorta unleashes this when he/she dies.
*
*********************************************************************************/
class DS9_Vorta_Psychic_Blast expands DS9_ProjectileHoming;

#exec TEXTURE IMPORT NAME=DS9_Vorta_Psychic_Blast1 FILE=Textures\vortfx01.pcx GROUP=Skins FLAGS=2
#exec TEXTURE IMPORT NAME=DS9_Vorta_Psychic_Blast2 FILE=Textures\vortfx02.pcx GROUP=Skins FLAGS=2
#exec TEXTURE IMPORT NAME=DS9_Vorta_Psychic_Blast3 FILE=Textures\vortfx03.pcx GROUP=Skins FLAGS=2
#exec TEXTURE IMPORT NAME=DS9_Vorta_Psychic_Blast4 FILE=Textures\vortfx04.pcx GROUP=Skins FLAGS=2
#exec TEXTURE IMPORT NAME=DS9_Vorta_Psychic_Blast5 FILE=Textures\vortfx05.pcx GROUP=Skins FLAGS=2

#exec OBJ LOAD FILE=..\sounds\electricsfx.uax

var sound		BlastSound;	

const numTex  = 5;	
var texture		vortaTex[5];	// holds the fx
var int			texCount;		// current showing texture

var DS9_Vorta_Psychic_Corona corona;

/*****************************************************************************
  STATE:     Growing
*****************************************************************************/
auto state Growing
{
	function Tick( float deltaTime )
	{
		DrawScale += deltaTime;
		corona.DrawScale = DrawScale * 2;
		ScaleGlow += deltaTime * 1;
		LightBrightness = 255 * ScaleGlow;
		if( ScaleGlow >= 1 )
			GotoState( 'Flying' );

		NextTexture( deltaTime );
	}

	function BeginState()
	{
		corona = Spawn( class'DS9_Vorta_Psychic_Corona', self );
		PlaySound( BlastSound, Slot_None, 1.0, false, 2560,, FALSE );
		Velocity = Vect( 0, 0, 100 );
		SetPhysics( PHYS_Projectile );
	}
}

/*****************************************************************************
  STATE:     Flying
*****************************************************************************/
state Flying
{
	function Tick( float deltaTime )
	{
        Super.Tick(deltaTime);
		NextTexture( deltaTime );
	}

	function BeginState()
	{
		SetRotation( Rotator( Level.Player.Location - Location ) );
		Velocity = Speed * vector(Rotation);
		Acceleration = 100.0 * vector(Rotation);

        PlayDummySound(1.0, 2560);
	}
}


/*****************************************************************************
  FUNCTION:     Destroyed
*****************************************************************************/
function Destroyed()
{
	corona.Destroy();
}

/*****************************************************************************
  FUNCTION:     ProcessTouch
*****************************************************************************/
simulated function ProcessTouch(Actor Other, Vector HitLocation)
{
    PlayDummySound(1.0, 1024);

	if( Other.IsA( 'DS9_Vorta' ) )
		return;
	Super.ProcessTouch( Other, HitLocation );
}

event HitWall( Vector HitNormal, Actor Other )
{
	Explode( Location, HitNormal );
}

/*****************************************************************************
  FUNCTION:     Explode
  DESCRIPTION:	Called by base class
*****************************************************************************/
simulated function Explode(vector HitLocation, vector HitNormal)
{
    PlayDummySound(1.0, 1024);

	if( Owner == None || Pawn( Owner ) == None )
		Instigator = Level.Player;
	else
		Instigator = Pawn( Owner );

    CustomHurtRadius( Damage, 96.0, 'exploded', 150, HitLocation);
	Spawn( class'DS9_Vorta_Psychic_Explosion', self, , HitLocation + HitNormal, Rotator( HitNormal ) );
    Level.Player.FlashScale = vect(0.0, 0.0, 0.0);
   	Level.Player.FlashFog   = vect(0.0, 0.0, 1.0);
	Destroy();
}



function CustomHurtRadius( float DamageAmount, float DamageRadius, name DamageName, float Momentum, vector HitLocation )
{
	local actor Victims;
	local float damageScale, dist;
	local vector dir;
	local int hitDamage;
	
	if( bHurtEntry )
		return;

	bHurtEntry = true;
	foreach VisibleCollidingActors( class 'Actor', Victims, DamageRadius, HitLocation )
	{
		if( Victims != self )
		{
			dir = Victims.Location - HitLocation;
			dist = FMax(1,VSize(dir));
			dir = dir/dist;
			damageScale = 1 - FMax(0,(dist - Victims.CollisionRadius)/DamageRadius);

			hitDamage = damageScale * DamageAmount;

			if( hitDamage > DamageAmount )
				hitDamage = DamageAmount;

			if( hitDamage < 20 )	// we want 20 - 25 range
				hitDamage = 20;

			Victims.TakeDamage
			(
				hitDamage,
				Instigator,
				Victims.Location - 0.5 * (Victims.CollisionHeight + Victims.CollisionRadius) * dir,
				(damageScale * Momentum * dir),
				DamageName
			);
		}
	}
	bHurtEntry = false;
}

/*****************************************************************************
  FUNCTION:     Bump
  DESCRIPTION:
  REVISIONS:    00-03-05 Michel  -started-
*****************************************************************************/
event Bump( Actor Other )
{
	if( Other.IsA( 'DS9_Vorta' ) )
		return;
	Super.Bump( Other );
}

/*****************************************************************************
  FUNCTION:     Touch
  DESCRIPTION:
  REVISIONS:    00-03-05 Michel  -started-
*****************************************************************************/
event Touch( Actor Other )
{
	if( Other.IsA( 'DS9_Vorta' ) )
		return;
	Super.Touch( Other );
}

/*****************************************************************************
  FUNCTION:     NextTexture
*****************************************************************************/
function NextTexture( float deltaTime )
{
	++texCount;
	if( texCount >= numTex )
		texCount = 0;
	texture=vortaTex[texCount];

}

