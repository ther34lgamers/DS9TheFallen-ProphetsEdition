/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FederationPhotonGrenadeExplosion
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
class DS9_FederationPhotonGrenadeExplosion expands CTVE_Sprite;

#exec TEXTURE IMPORT NAME=DS9_FederationPhotonGrenadeExplosion FILE=Textures\Fglexp01.flc GROUP=Skins Mips=Off Mask=Off Flags=2

/************************************
** Sound Data
*************************************/
var bool bGrounded;
var int NumParticles;

function Quake()
{
	local CTV_Earthquake quake;

	quake = Spawn( class'CTV_Earthquake', self,, Location, );
	quake.Duration = 1.0;
	quake.Radius = 1000;
	quake.Magnitude = 1.0;
}

function Explode()
{
	local int count;
	local DS9_FederationPhotonGrenadeParticle particle;
	local rotator rot;
	local vector path, path2;

	path = Level.Player.OldCameraLocation - Location;
	path.Z = 0;
	path2.X = path.Y * -1;
	path2.Y = path.X;

	Quake();

	Spawn( class'DS9_ExplosionSound', self,, Location, );

	for( count = 0; count < NumParticles; ++count )
	{
		particle = Spawn( class'DS9_FederationPhotonGrenadeParticle', self,, Location, );
		
		if( particle != None )
		{
			particle.Speed = 300;

			if( count < 2 && NumParticles > 5 )
				particle.bToPlayer = true;
			else
				particle.DrawScale = 1.4;
		}
	}
		
	Acceleration = Vect( 0, 0, 50 );
	Velocity = Vect( 0, 0, 50 );	
}

function SetFlickSingle()
{
	local FliTexture theFlick;

	theFlick = FliTexture( Texture );
	if( theFlick != None )
		theFlick.Mode = Play_Once;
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
		Explode();
		CheckGround();
		Sleep( 0.001 );
	//	Spawn( class'DS9_ParticleExplosion', self,, Location, );
		Sleep( 0.1 );
		Hurt();
}

function Hurt()
{
	Instigator = Level.Player;
	HurtRadius( 150, 250, 'Exploded', 700, Location );
}

function Tick( float deltaTime )
{
	local float factor;
	local float bright;

	bright = LifeSpan * 2;
	if( bright > 2 )
		bright = 2;

	factor = Sin( bright );
	LightRadius = factor * 8;
	LightBrightness = factor * 255;	
}

function CheckGround()
{
	local actor result;
	local vector hitLocation, hitNormal;

	result = Trace( hitLocation, hitNormal, Location - Vect( 0,0,50 ), Location , false, );

	if( result == Level )
	{
		SetLocation( hitLocation + Vect( 0, 0, 65 ) );
		bGrounded = true;
	}
}

