/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FederationPhaserMineExplosion
*
*  Author        Michel de Messieres
*
*  Date          99-11-23
*
*  Portability   Platform dependent (unreal)
*
*  Description	
*
*********************************************************************************/
class DS9_FederationPhaserMineExplosion expands CTVE_Sprite;

#exec TEXTURE IMPORT NAME=DS9_FederationPhaserMineExplosion FILE=Textures\FPMexp05.flc GROUP=Skins Mips=Off Mask=Off Flags=2

function Quake()
{
	local CTV_Earthquake quake;

	quake = Spawn( class'CTV_Earthquake', self,, Location, );
	quake.Duration = 1.0;
	quake.Radius = 1000;
	quake.Magnitude = 1.0;
}

function PostBeginPlay()
{
	ScorchMark();
}

function SpawnRing( float drawSize ) 
{
	local DS9_FederationPhaserMineRing ring;
	ring = Spawn( class'DS9_FederationPhaserMineRing', self,, Location, Rotation );
	ring.DrawScale = drawSize;
}

function MineHurtRadius( float DamageAmount, float DamageRadius, name DamageName, float Momentum, vector HitLocation )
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

			if( hitDamage < 40 )
				hitDamage = 40;

			// ok, if pawn is within anything but outer perimeter, waste him
			if( VSize( Victims.Location - HitLocation ) < DamageRadius - 10 )
				hitDamage = DamageAmount;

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

function TriggerDamageMovers()
{
	local Mover M;
	foreach RadiusActors( class'Mover', M, 350 )
		M.TakeDamage( 20, self, Location, Vect(0,0,0), 'Exploded' );
}

function Hurt() 
{
	local Actor A;

	Instigator = Level.Player;

	// special call with minimum damage of 20
	MineHurtRadius( 75, 250, 'Exploded', 850, Location );

	TriggerDamageMovers();
}

function SetFlickSingle()
{
	local FliTexture theFlick;

	theFlick = FliTexture( Texture );
	if( theFlick != None )
		theFlick.Mode = Play_Once;
}

function AddHalo()
{
	local vector loc;
	loc = Location - Level.Player.Location;
	loc *= 15 / VSize( loc );
	loc += Location;

	Spawn( class'DS9_FederationPhaserMineHalo', self,, loc );	
}

function CheckGround()
{
	local actor result;
	local vector hitLocation, hitNormal;

	result = Trace( hitLocation, hitNormal, Location - Vector( Rotation ) * 50, Location , false, );

	if( result == Level )
		SetLocation( hitLocation + Vector( Rotation ) * 50 );
}

auto state execute
{
	function Tick( float deltaTime )
	{
		local FliTexture theFlick;
		theFlick = FliTexture( Texture );
		if( theFlick != None )
		if( theFlick.Mode == Play_Stop )
			Destroy();

		Global.Tick( deltaTime );
	}

	function BeginState()
	{
		SetFlickSingle();
	}

	begin:
		LightType = LT_Steady;

		CheckGround();

		Quake();

		Spawn( class'DS9_ExplosionSound', self,, Location, );

		AddHalo();

		SpawnRing( 0 );
		SpawnRing( 0.5 );
		SpawnRing( 1.0 );
		Spawn( class'DS9_ParticleExplosion', self,, Location, );
		Hurt();

		Sleep( 0.001 );

		Sleep( 0.05 );

//		Spawn( class'DS9_FederationPhaserMineEmbers', self,, Location, );	
}

function Tick( float deltaTime )
{
	local float factor;
	local float bright;

	bright = LifeSpan * 3.14;
	if( bright > 3.13 )
		bright = 3.13;

	factor = Sin( bright );
	if( factor < 0 )
		factor = 0;
	LightRadius = factor * 8;
	LightBrightness = factor * 255;

	if( LifeSpan < 0.25 )
		ScaleGlow = LifeSpan * 4;
}
 
function ScorchMark()
{
	local actor result;
	local CTV_SmokeGenerator theSmoke;
	local vector HitLocation, HitNormal;

	result = Trace( hitLocation, hitNormal, Location - Vect( 0,0,60 ), Location , false, );

	if( result == Level )
	if( hitNormal.Z > 0.9 )
	{
		Spawn(class'DS9_GrenadeScorchMark', self,, hitLocation, Rotator( hitNormal ) );

		theSmoke = Spawn(class'CTV_SmokeGenerator', self, , hitLocation, Rotator( Vect( 0,0,1 ) ) );
		theSmoke.Lifespan = 6.0;
		theSmoke.Rate = 0.04;
		theSmoke.Forces = Vect( 0, 0, 80 );
	}
}

