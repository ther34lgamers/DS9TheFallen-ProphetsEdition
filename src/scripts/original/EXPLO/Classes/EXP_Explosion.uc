/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         EXP_Explosion
*
*  Author        Michel de Messieres
*********************************************************************************/

class EXP_Explosion expands Effects;

#exec OBJ LOAD FILE=..\sounds\explodebris.uax

#exec MESH C3DIMPORT MESH=EXP_Explosion C3DFILE=MODELS\EXP_Quad.c3d

// Standard Explosion
#exec TEXTURE IMPORT NAME=EXP_01 FILE=Textures\EXP_Explo01.pcx
#exec TEXTURE IMPORT NAME=EXP_02 FILE=Textures\EXP_Explo02.pcx
#exec TEXTURE IMPORT NAME=EXP_03 FILE=Textures\EXP_Explo03.pcx
#exec TEXTURE IMPORT NAME=EXP_04 FILE=Textures\EXP_Explo04.pcx
#exec TEXTURE IMPORT NAME=EXP_05 FILE=Textures\EXP_Explo05.pcx
#exec TEXTURE IMPORT NAME=EXP_06 FILE=Textures\EXP_Explo06.pcx
#exec TEXTURE IMPORT NAME=EXP_07 FILE=Textures\EXP_Explo07.pcx
#exec TEXTURE IMPORT NAME=EXP_08 FILE=Textures\EXP_Explo08.pcx
#exec TEXTURE IMPORT NAME=EXP_09 FILE=Textures\EXP_Explo09.pcx
#exec TEXTURE IMPORT NAME=EXP_10 FILE=Textures\EXP_Explo10.pcx
#exec TEXTURE IMPORT NAME=EXP_11 FILE=Textures\EXP_Explo11.pcx
#exec TEXTURE IMPORT NAME=EXP_12 FILE=Textures\EXP_Explo12.pcx

// Flick Explosions
#exec TEXTURE IMPORT NAME=EXP_Mine			FILE=Textures\EXP_Mine.flc			GROUP=Skins Mips=Off Mask=Off Flags=2
#exec TEXTURE IMPORT NAME=EXP_Grenade		FILE=Textures\EXP_Grenade.flc		GROUP=Skins Mips=Off Mask=Off Flags=2
#exec TEXTURE IMPORT NAME=EXP_SubSpaceMine	FILE=Textures\EXP_SubSpaceMine.flc	GROUP=Skins Mips=Off Mask=Off Flags=2

// Icon
#exec TEXTURE IMPORT NAME=EXP_Icon	FILE=Textures\EXP_Icon.pcx	GROUP=Icons Mips=Off

var( EXP_Flash )		vector	Flash_Color;
var( EXP_Flash )		float	Flash_Size;
var( EXP_Flash )		bool	Flash_bFlash;
var( EXP_Flash )		float	Flash_Life;

var( EXP_Flash )		float	Flash_BurnInTime;
var( EXP_Flash )		float	Flash_BurnOutTime;
var( EXP_Flash )		vector	Flash_BurnColor;
var( EXP_Flash )		float	Flash_BurnRange;

var( EXP_Crater )		float	Crater_Size;
var( EXP_Crater )		float   Crater_Range;

var( EXP_FlatRing )		int		FlatRing_Count;
var( EXP_FlatRing )		float	FlatRing_LowRadius;
var( EXP_FlatRing )		float	FlatRing_HighRadius;
var( EXP_FlatRing )		float	FlatRing_GrowthRate;
var( EXP_FlatRing )		vector	FlatRing_Color;
var( EXP_FlatRing )		float	FlatRing_RiseRate;
var( EXP_FlatRing )		float	FlatRing_Life;
var( EXP_FlatRing )		texture FlatRing_Sprite;
var( EXP_FlatRing )		float	FlatRing_MaxScaleGlow;
var( EXP_FlatRing )		int		FlatRing_SpinRate;

var( EXP_Column )		bool	Column_bColumn;
var( EXP_Column )		vector	Column_Color;
var( EXP_Column )		float	Column_Speed;
var( EXP_Column )		float	Column_Life;
var( EXP_Column )		float	Column_Chaos;
var( EXP_Column )		vector	Column_Forces;
var( EXP_Column )		float	Column_ParticleLife;
var( EXP_Column )		float   Column_ParticleSize;
var( EXP_Column )		float	Column_GrowthRate;
var( EXP_Column )		float	Column_Rate;
var( EXP_Column )		float	Column_HeightVariance;
var( EXP_Column )		enum	EColumnStyle
{
	STY_Modulated,
	STY_Translucent
} Column_Style;

var( EXP_Projectile )	int		Projectile_Count;
var( EXP_Projectile )	vector	Projectile_Color;
var( EXP_Projectile )	bool	Projectile_bFlickerColor;
var( EXP_Projectile )	vector	Projectile_FlickerColor;
var( EXP_Projectile )	float	Projectile_Speed;
var( EXP_Projectile )	float	Projectile_DirectionVariance;
var( EXP_Projectile )	float	Projectile_LocationVariance;
var( EXP_Projectile )	float	Projectile_Size;
var( EXP_Projectile )	bool	Projectile_bBounce;
var( EXP_Projectile )	bool	Projectile_bImpacts;
var( EXP_Projectile )	mesh	Projectile_Mesh;
var( EXP_Projectile )	texture Projectile_Sprite;
var( EXP_Projectile )	float	Projectile_Torque;
var( EXP_Projectile )	float	Projectile_Life;
var( EXP_Projectile )	vector	Projectile_Forces;
var( EXP_Projectile )	float	Projectile_ImpactSize;
var( EXP_Projectile )	float	Projectile_ImpactSpeed;
var( EXP_Projectile )	int		Projectile_ImpactCount;

var( EXP_Halo )			texture Halo_Sprite;
var( EXP_Halo )			float	Halo_Size;
var( EXP_Halo )			bool	Halo_bGrowAndShrink;
var( EXP_Halo )			float	Halo_GrowthRate;
var( EXP_Halo )			bool	Halo_bHalo;
var( EXP_Halo )			float	Halo_Life;
var( EXP_Halo )			vector	Halo_Color;

var( EXP_Fragment )		int		Fragment_Count;
var( EXP_Fragment )		float	Fragment_Size;
var( EXP_Fragment )		texture	Fragment_Texture;
var( EXP_Fragment )		float	Fragment_Speed;

var( EXP_Cinders )		float	Cinder_Life;
var( EXP_Cinders )		int		Cinder_Count;
var( EXP_Cinders )		vector	Cinder_Color;
var( EXP_Cinders )		float	Cinder_Size;
var( EXP_Cinders )		float	Cinder_Chaos;
var( EXP_Cinders )		vector	Cinder_Forces;
var( EXP_Cinders )		bool	Cinder_bFlickerColor;
var( EXP_Cinders )		vector	Cinder_FlickerColor;
var( EXP_Cinders )		texture Cinder_Sprite;
var( EXP_Cinders )		float	Cinder_LocationVariance;
var( EXP_Cinders )		int		Cinder_Sparkles;
var( EXP_Cinders )		float	Cinder_Speed;
var( EXP_Cinders )		float	Cinder_Torque;
var( EXP_Cinders )		float	Cinder_DirectionVariance;

var( EXP_Smoke )		float	Smoke_Time;
var( EXP_Smoke )		vector	Smoke_Forces;
var( EXP_Smoke )		float	Smoke_Size;
var( EXP_Smoke )		float	Smoke_GrowthRate;
var( EXP_Smoke )		float	Smoke_Life;
var( EXP_Smoke )		vector	Smoke_Color;
var( EXP_Smoke )		float	Smoke_Drift;
var( EXP_Smoke )		float	Smoke_LocationVariance;
var( EXP_Smoke )		texture Smoke_Sprite;
var( EXP_Smoke )		float	Smoke_Speed;
var( EXP_Smoke )		float	Smoke_Shift;
var( EXP_Smoke )		float	Smoke_Rate;
var( EXP_Smoke )		enum	ESmokeStyle
{
	STY_Modulated,
	STY_Translucent
} Smoke_Style;

var( EXP_Particles )	float	Particle_Life;
var( EXP_Particles )	int		Particle_Count;
var( EXP_Particles )	float	Particle_Chaos;
var( EXP_Particles )	vector	Particle_Color;
var( EXP_Particles )	float	Particle_Speed;
var( EXP_Particles )	float	Particle_Size;
var( EXP_Particles )	float	Particle_DirectionVariance;
var( EXP_Particles )	vector	Particle_Forces;
var( EXP_Particles )	float   Particle_LocationVariance;
var( EXP_Particles )	bool	Particle_bFlickerColor;
var( EXP_Particles )	vector	Particle_FlickerColor;
var( EXP_Particles )	texture	Particle_Sprite;
var( EXP_Particles )	int		Particle_Sparkles;
var( EXP_Particles )	float	Particle_Torque;

var( EXP_Ring )			vector	Ring_Color;
var( EXP_Ring )			float	Ring_GrowthRate;
var( EXP_Ring )			float	Ring_VerticalGrowthRate;
var( EXP_Ring )			int		Ring_SpinRate;
var( EXP_Ring )			float   Ring_RiseRate;
var( EXP_Ring )			float	Ring_Radius;
var( EXP_Ring )			float	Ring_Life;
var( EXP_Ring )			float	Ring_Height;
var( EXP_Ring )			bool	Ring_bRing;

var( EXP_Base )			vector  Base_Color;
var( EXP_Base )			bool	Base_bCameraQuad;

var( EXP_Base )			enum	EQuadMode
{
	OneQuad,
	WallQuads,
	NoQuads
}	Base_QuadMode;

var( EXP_Base )			float	Base_Size;
var( EXP_Base )			float	Base_PlayTime;
var( EXP_Base )			vector	Base_Forces;
var( EXP_Base )			texture Base_Sprite;
var( EXP_Base )			float	Base_PushOffWalls;	
var( EXP_Base )			float	Base_WallQuadLife;
var( EXP_Base )			enum	EExp_Flic
{
	Mine,
	Grenade,
	Standard,
	SubSpaceMine
}	Base_Animation;

var( EXP_Trigger )		float	Trigger_SendEventDelay;
var( EXP_Trigger )		float	Trigger_Delay;

var( EXP_Trail )		int		Trail_Count;
var( EXP_Trail )		float	Trail_Size;
var( EXP_Trail )		texture Trail_Sprite;
var( EXP_Trail )		float	Trail_Chaos;
var( EXP_Trail )		float	Trail_Drift;
var( EXP_Trail )		float	Trail_Speed;
var( EXP_Trail )		vector	Trail_Color;
var( EXP_Trail )		vector  Trail_Smoke_Color;
var( EXP_Trail )		float	Trail_Life;
var( EXP_Trail )		float	Trail_Particle_Life;
var( EXP_Trail )		float	Trail_Torque;
var( EXP_Trail )		float   Trail_LocationVariance;
var( EXP_Trail )		float	Trail_Max_ScaleGlow;
var( EXP_Trail )		float	Trail_Rate;
var( EXP_Trail )		float	Trail_Growth;
var( EXP_Trail )		float	Trail_DirectionVariance;
var( EXP_Trail )		vector	Trail_Wind;
var( EXP_Trail )		float	Trail_DirectionFocus;
var( EXP_Trail )		enum	ETrailStyle
{
	STY_Modulated,
	STY_Translucent
} Trail_Style;

var( EXP_Quake )		float	Quake_Magnitude;
var( EXP_Quake )		float	Quake_Duration;
var( EXP_Quake )		float	Quake_Radius;

var( EXP_Damage )		float	Damage_Amount;
var( EXP_Damage )		float	Damage_Radius;
var( EXP_Damage )		name	Damage_Type;
var( EXP_Damage )		float	Damage_Momentum;
var( EXP_Damage )		bool	Damage_bTriggerFromDamage;

var( EXP_Sound )		float	Sound_NearDist;
var( EXP_Sound )		sound	Sound_Near;
var( EXP_Sound )		sound	Sound_Far;
var( EXP_Sound )		float	Sound_NearLowPitch;
var( EXP_Sound )		float	Sound_NearHighPitch;
var( EXP_Sound )		float	Sound_FarLowPitch;
var( EXP_Sound )		float	Sound_FarHighPitch;
var( EXP_Sound )		float	Sound_NearVolume;
var( EXP_Sound )		float	Sound_FarVolume;
var( EXP_Sound )		float	Sound_NearRadius;
var( EXP_Sound )		float	Sound_FarRadius;
var( EXP_Sound )		bool	Sound_bAlwaysPlayFar;

var( EXP_Texture )		texture Texture_Sprite[12];
var( EXP_Texture )		int		Texture_Count;
var( EXP_Texture )		bool	Texture_bRecycleFrames;
var( EXP_Texture )		int		Texture_RecycleStart;
var( EXP_Texture )		int		Texture_RecycleFinish;

var( EXP_Special )		float	Special_ShiftToCamera;
var( EXP_Special )		bool	Debug_bBroadCastTitle;
var( EXP_Special )		String	Title;

/****************************************************************************
	Internal
*****************************************************************************/
var CTVE_Quad	quad;
var CTVE_Quad	wallQuad[6];
var int			countWallQuads;
var int			texFrame;
var bool		bPlayForward;
var float		PlayedTime;
var vector		PushVector;
var int			PushCount;
var	byte		StartLightBrightness;
var byte		StartLightRadius;
var bool		bDidTrigger;
var bool		bFlick;
var float		wallQuadLife;
var bool		bWet;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
*****************************************************************************/
function PostBeginPlay()
{
	bWet = Region.Zone.bWaterZone;

	LightType = LT_Steady;

	Style = STY_Translucent;

	wallQuadLife = Base_WallQuadLife;

	StartLightBrightness = LightBrightness;
	StartLightRadius = LightRadius;

	LightBrightness = 0;
	LightRadius = 0;

	if( Special_ShiftToCamera > 0 )
		Execute_Shift();

	LoadFlick();

	if( Base_Sprite == None )
		Base_Sprite = Texture_Sprite[0];

	if( Base_Sprite != None && FliTexture( Base_Sprite ) != None )
		bFlick = true;

	if( bFlick )
		SetFlickData();

	DrawType = DT_Mesh;
}

/*****************************************************************************
  FUNCTION:     Execute_Shift
*****************************************************************************/
function Execute_Shift()
{
	local vector v;
	v = Level.Player.OldCameraLocation - Location;

	if( VSize( v ) > Special_ShiftToCamera )
		SetLocation( Location + Normal( v ) * Special_ShiftToCamera );
}

/*****************************************************************************
  FUNCTION:     LoadFlick
*****************************************************************************/
function LoadFlick()
{
	switch( Base_Animation )
	{
		case Mine:
			Base_Sprite = Texture'EXP_Mine';
			break;
		case Grenade:
			Base_Sprite = Texture'EXP_Grenade';
			break;
		case SubSpaceMine:
			Base_Sprite = Texture'EXP_SubSpaceMine';
			break;
	}
}

/*****************************************************************************
  FUNCTION:     SetFlickSpeed
*****************************************************************************/
function SetFlickData()
{
	local FliTexture flick;

	if( FliTexture( Base_Sprite ) == None )
		return;

	FliTexture( Base_Sprite ).Rate = FliTexture( Base_Sprite ).Length / Base_PlayTime;

	FliTexture( Base_Sprite ).Mode = Play_Once;

	AmbientGlow = 255;
	ScaleGlow = 1.0;
}

/*****************************************************************************
  STATE:     Spawned
*****************************************************************************/
function Spawned()
{
	Trigger( Level.Player, Level.Player );
}

/*****************************************************************************
  STATE:     Dormant
*****************************************************************************/
auto state() Dormant
{
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation, Vector momentum, name damageType)
	{
		if( Damage_bTriggerFromDamage )
			GotoState( 'Dormant', 'exit' );
	}

	function Trigger( actor Other, pawn EventInstigator )
	{
		GotoState( 'Dormant', 'exit' );
	}

	exit:
		Sleep( Trigger_Delay );
		
		if( Debug_bBroadCastTitle )
			BroadCastMessage( Title );
		
		GotoState( 'BlowingUp' );
}

/*****************************************************************************
  STATE:     BlowingUp
*****************************************************************************/
state() BlowingUp
{
	function UpdateAnimation()
	{
		if( bPlayForward )
			++texFrame;
		else
			--texFrame;

		if( Texture_bRecycleFrames )
		{
			if( texFrame >= Texture_RecycleFinish )
				bPlayForward = false;

			if( ! bPlayForward && texFrame <= Texture_RecycleStart )
				bPlayForward = true;
		}
		
		if( texFrame < 0 )
			texFrame = 0;
		if( texFrame >= Texture_Count )
			texFrame = Texture_Count - 1;

		MultiSkins[0] = Texture_Sprite[ texFrame ];
	}

	function Tick( float deltaTime )
	{
		local int i;
		local float phase;

		wallQuadLife -= deltaTime;

		PlayedTime += deltaTime;

		phase = 1.0 - PlayedTime / Base_PlayTime;

		if( phase < 0 )
			phase = 0;

		if( !bFlick )
			UpdateAnimation();

		if( !bFlick )
		{
			ScaleGlow = phase;
			AmbientGlow = phase * 255;
		}

		LightBrightness = StartLightBrightness * phase;
		LightRadius = StartLightRadius * phase;

		phase = wallQuadLife / Base_WallQuadLife;

		if( phase < 0 )
			phase = 0;


		if( ScaleGlow <= 0 || ( bFlick && FliTexture( Base_Sprite ).Mode == Play_Stop ) )
		{
			if( PlayedTime < Base_PlayTime / 2.0 && bFlick )
				FliTexture( Base_Sprite ).Mode = Play_Once; // never kicked in
			else if( bDidTrigger )
				Destroy();
			else
				bHidden = true;
		}

		if( quad != None )
		{
			quad.ScaleGlow = phase;
			quad.AmbientGlow = phase * 255;
			quad.MultiSkins[0] = MultiSkins[0];
		}

		if( Base_QuadMode == WallQuads )
		{
			for( i = 0; i < countWallQuads; ++i )
			{
				if( wallQuad[i] != None )
				{
					wallQuad[i].MultiSkins[0] = MultiSkins[0];
					wallQuad[i].ScaleGlow = phase;
					wallQuad[i].AmbientGlow = phase * 255;
				}
			}
		}

		SetRotation( Rotator( Level.Player.OldCameraLocation - Location ) );
	}

	function BeginState()
	{
		Execute();
	}

	begin:
		if( Trigger_SendEventDelay > 0 )
			Sleep( Trigger_Delay );
		DoTrigger();
}

/*****************************************************************************
  FUNCTION:     Destroyed
*****************************************************************************/
function Destroyed()
{
	DestroyQuad();
}

/*****************************************************************************
  FUNCTION:     DestroyQuad
*****************************************************************************/
function DestroyQuad()
{
	local int i;

	if( quad != None )
		quad.Destroy();

	if( Base_QuadMode == WallQuads )
	{
		for( i = 0; i < countWallQuads; ++i )
		{
			if( wallQuad[i] != None )
				wallQuad[i].Destroy();
			wallQuad[i] = None;
		}
	}

	quad = none;
}

/*****************************************************************************
  FUNCTION:     SpawnAlignedQuad
*****************************************************************************/
function SpawnAlignedQuad()
{
	local vector HitLocation, HitNormal;
	local actor A;
	local rotator rot;

	A = Trace( HitLocation, HitNormal, Location - Vector( Rotation ) * Base_Size * Base_PushOffWalls * 0.5, Location + Vector( Rotation ) * 1, False );

	if( A != Level )
		HitNormal = Vector( rotation );

	rot = Rotator( HitNormal );

	quad = Spawn( class'EXP_Quad', self, , Location + Vector( rot ) * 1, rot );

	if( quad == None )
		return;
}

/*****************************************************************************
  FUNCTION:     CheckWalls
*****************************************************************************/
function CheckWalls()
{
	local float size;

	size = Base_PushOffWalls * Base_Size * 0.5;

	CheckWall( Vect(   0,   0,  1 ) * size );
	CheckWall( Vect(   0,   0, -1 ) * size );
	CheckWall( Vect(   0,  1,   0 ) * size );
	CheckWall( Vect(   0, -1,   0 ) * size );
	CheckWall( Vect(  1,   0,   0 ) * size );
	CheckWall( Vect( -1,   0,   0 ) * size );
}

/*****************************************************************************
  FUNCTION:     CheckWall
*****************************************************************************/
function CheckWall( Vector shift )
{
	local vector HitLocation, HitNormal;
	local actor A;
	local vector push;
	
	A = Trace( HitLocation, HitNormal, Location + shift, Location + Vector( Rotation ) * 1, False );
	if( A == Level && countWallQuads < 6 )
	{
		if( Base_QuadMode == WallQuads )
		{
			wallQuad[countWallQuads] = Spawn( class'EXP_Quad', self, , HitLocation + HitNormal, Rotator( HitNormal ) );
			++countWallQuads;
		}

		PushVector += HitNormal * ( VSize( shift ) - VSize( Location - HitLocation ) );
		++PushCount;

	}
}

/*****************************************************************************
  FUNCTION:     DoTrigger
*****************************************************************************/
function DoTrigger()
{
	local Actor A;

	bDidTrigger = true;

	if( Event == '' )
		return;

	ForEach AllActors( class 'Actor', A, Event )	// send the event		
		A.Trigger( Self, None );
}

/*****************************************************************************
  FUNCTION:     Execute
*****************************************************************************/
function Execute()
{
	Execute_Damage();	
	Execute_Impact();
	Execute_Base();			
	Execute_Particles();
	Execute_Cinders();
	Execute_Fragment();
	Execute_Halo();
	Execute_Projectile();
	Execute_Flash();
	Execute_Ring();
	Execute_Trail();
	Execute_Quake();
	Execute_Sound();
	Execute_Smoke();
	Execute_FlatRing();
}

/*****************************************************************************
  FUNCTION:     Execute_Flash
*****************************************************************************/
function Execute_Flash()
{
	if( ! Level.bHighDetailMode )
		return;

	if( Flash_bFlash )
		Spawn( class'EXP_Flash', self );

	if( Flash_BurnRange > 0 && VSize( Location - Level.Player.OldCameraLocation ) < Flash_BurnRange )
		Spawn( class'EXP_BurnFlash', self );
}

/*****************************************************************************
  FUNCTION:     Execute_Halo
*****************************************************************************/
function Execute_Halo()
{
	if( Halo_bHalo )
		Spawn( class'EXP_Halo', self, , Location );
}

/*****************************************************************************
  FUNCTION:     Execute_Smoke
*****************************************************************************/
function Execute_Smoke()
{
	if( ! Level.bHighDetailMode )
		return;

	if( Smoke_Time > 0 && ! bWet )
		Spawn( class'EXP_Smoke', self, , Location, Rotation );
}

/*****************************************************************************
  FUNCTION:     Execute_Particles
*****************************************************************************/
function Execute_Particles()
{
	if( ! Level.bHighDetailMode )
		return;

	if( Particle_Count > 0 )
		Spawn( class'EXP_Particle', self, , Location, Rotation );
}

/*****************************************************************************
  FUNCTION:     Execute_Cinders
*****************************************************************************/
function Execute_Cinders()
{
	if( ! Level.bHighDetailMode )
		return;

	if( Cinder_Count > 0 )
		Spawn( class'EXP_Cinder', self, , Location, Rotation );
}

/*****************************************************************************
  FUNCTION:     Execute_Ring
*****************************************************************************/
function Execute_Ring()
{
	if( ! Level.bHighDetailMode )
		return;

	if( Ring_bRing )
		Spawn( class'EXP_Ring', self, , Location, Rotation );
}

/*****************************************************************************
  FUNCTION:     Execute_Base
*****************************************************************************/
function Execute_Base()
{
	local float maxDist;

	Skin = Base_Sprite;
	Texture = Skin;
	MultiSkins[0] = Skin;
	ColorFilter = Base_Color;

	DrawScale = Base_Size;

	Acceleration = Base_Forces;
	Velocity += Acceleration * 0.2;

	if( Base_QuadMode == OneQuad )
		SpawnAlignedQuad();	

	if( Base_PushOffWalls > 0 )
		CheckWalls();

	if( Base_bCameraQuad )
		bHidden = False;

	if( PushCount > 0 )
	{
		maxDist = Base_Size * 0.5 * Base_PushOffWalls;

		if( VSize( pushVector ) > maxDist )
			pushVector *= maxDist / VSize( pushVector );
		SetLocation( Location + pushVector );
	}
}

/*****************************************************************************
  FUNCTION:     Execute_Sound
*****************************************************************************/
function Execute_Sound()
{
	if( VSize( Level.Player.OldCameraLocation - Location ) < Sound_NearDist )
	{
		if( Sound_Near != None )
			PlaySound( Sound_Near, Slot_None, Sound_NearVolume, false, Sound_NearRadius,
					   Sound_NearLowPitch + FRand() * ( Sound_NearHighPitch - Sound_NearLowPitch ) );

		if( ! Sound_bAlwaysPlayFar )
			return;
	}

	if( Sound_Far != None )
		PlaySound( Sound_Far, Slot_None, Sound_FarVolume, false, Sound_FarRadius,
		  Sound_FarLowPitch + FRand() * ( Sound_FarHighPitch - Sound_FarLowPitch ) );

}

/*****************************************************************************
  FUNCTION:     Execute_Damage
*****************************************************************************/
function Execute_Damage()
{
	if( Instigator == None )
		Instigator = self;

	HurtRadius( Damage_Amount, Damage_Radius, Damage_Type, Damage_Momentum, Location );
}

/*****************************************************************************
  FUNCTION:     Execute_Projectile
*****************************************************************************/
function Execute_Projectile()
{
	local int i;
	local EXP_Projectile theProj;

	if( ! Level.bHighDetailMode )
		return;

	for( i = 0; i < Projectile_Count; ++i )
	{
		theProj = Spawn( class'EXP_Projectile', self, , Location  );
		if( i == 0 && theProj != None )
			theProj.bToPlayer = true;
	}
}

/*****************************************************************************
  FUNCTION:     Execute_FlatRing
*****************************************************************************/
function Execute_FlatRing()
{
	local int i;
	local EXP_Quad_Ring theRing;
	local float stepRadius;
	local float radius;
	local float time;

	if( ! Level.bHighDetailMode )
		return;

	stepRadius = ( FlatRing_HighRadius - FlatRing_LowRadius ) / float( FlatRing_Count );

	radius = FlatRing_LowRadius;

	for( i = 0; i < FlatRing_Count; ++i )
	{
		time = radius / FlatRing_GrowthRate;

		theRing = Spawn( class'EXP_Quad_Ring', self, , Location + Vect( 0,0,1) * FlatRing_RiseRate * time, Rotation  );
		theRing.DrawScale = radius;
		radius += stepRadius;
	}
}

/*****************************************************************************
  FUNCTION:     Execute_Trail
*****************************************************************************/
function Execute_Trail()
{
	local int i;
	local vector v;

	local rotator r;
	local float DirVar;

	local rotator focus;

	DirVar = Trail_DirectionVariance / 90 * 16384 * 2;

	for( i = 0; i < Trail_Count; ++i )
	{
		r.Pitch = DirVar * (FRand() - 0.5);
		r.Roll  = DirVar * (FRand() - 0.5);
		r.Yaw   = DirVar * (FRand() - 0.5);
		r += Rotation;
		v = Location + Vector( r ) * Trail_LocationVariance;
		Spawn( class'EXP_Trail', self, , v, r );
	}
}

/*****************************************************************************
  FUNCTION:     Execute_Quake
*****************************************************************************/
function Execute_Quake()
{
	local CTV_Earthquake quake;

	if( Quake_Magnitude <= 0.0 )
		return;

	quake = Spawn( class'CTV_Earthquake', self,, Location, );
	quake.Duration	= Quake_Duration;
	quake.Radius	= Quake_Radius;
	quake.Magnitude = Quake_Magnitude;
}

/*****************************************************************************
  FUNCTION:     Execute_Impact
*****************************************************************************/
function Execute_Impact()
{
	local actor result;
	local vector HitLocation, HitNormal;

	if( Crater_Range == 0.0 )
		Crater_Range = Base_Size * 0.5;

	if( Crater_Size <= 0 && !Column_bColumn )
		return;
		
	result = Trace( hitLocation, hitNormal, Location - Vector( Rotation ) * Crater_Range, Location , false );

	if( result == Level && ! bWet )
	{
		if( Crater_Size > 0 )
			SpawnDecal( HitLocation, Rotator(HitNormal), Texture'EXP_Crater', Crater_Size / 110.0 ); // New Decal Code
	
		if( Column_bColumn && Level.bHighDetailMode )
			Spawn(class'EXP_Column', self,, hitLocation );
	}
}

/*****************************************************************************
  FUNCTION:     Execute_Fragment
*****************************************************************************/
function Execute_Fragment()
{
	local int i;
	local Fragment s;
	local vector momentum;

	if( ! Level.bHighDetailMode )
		return;

	if( Fragment_Texture == None ) // do we auto texture?
		Fragment_Texture = GetSurfaceTexture( Location, Location - Vector( Rotation ) * 2000 );	

	if( Fragment_Texture == None )
		Fragment_Texture = Base_Sprite;

	if( Fragment_Count > 0 && Fragment_Texture != None )
	{
		momentum.X = Fragment_Speed;

		for( i = 0; i < Fragment_Count; ++i )
		{
			s = Spawn( class'CTV_Fragment1', self );

			if( s != None )
			{
				s.Velocity = VRand() * Fragment_Speed + Vector( Rotation ) * Fragment_Speed;
				s.Skin = Fragment_Texture;
				s.DrawScale = Fragment_Size * 0.5 + Fragment_Size / 2;
			}
		}
	}
}

