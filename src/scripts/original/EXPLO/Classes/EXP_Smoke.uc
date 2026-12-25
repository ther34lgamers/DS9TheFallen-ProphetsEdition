/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         EXP_Smoke
*
*  Author        Michel de Messieres
*********************************************************************************/

class EXP_Smoke expands CTVE_EXP_Smoke;

var float	Drift;
var vector	TotalDrift;		// the smoke drifts after it is created
var vector wind;
var float ParticleLife;
var float LocationVariance;
var EXP_Explosion explo;
var float growth;
var float speed;
var float cutOffTime;
var float rate;
var float timeToGenerate;
	
function PostBeginPlay()
{	
	local int i;

	explo = EXP_Explosion( Owner );

	if( explo == None )
	{
		Destroy();
		return;
	}

	SetLocation( Location + Vector( Rotation ) * explo.Smoke_Shift );

	ColorFilter	= explo.Smoke_Color;
	Drift		= explo.Smoke_Drift;
	LifeSpan	= explo.Smoke_Time + explo.Smoke_Life;
	cutOffTime  = LifeSpan - explo.Smoke_Time;
	wind		= explo.Smoke_Forces;
	Growth		= explo.Smoke_GrowthRate;
	Speed		= explo.Smoke_Speed;
	rate		= explo.Smoke_Rate;

	if( explo.Smoke_Sprite != None )
		Texture	= explo.Smoke_Sprite;

	DrawScale	= explo.Smoke_Size;
	timeToGenerate = rate;

	if( explo.Smoke_Style == STY_Translucent )
		Style = STY_Translucent;
	else
		Style = STY_Modulated;

	CreateMultiMeshBase();
}

function NewMM( float deltaTime )
{
	local CTVE_MultiMesh MM;

	MM = MultiMesh.NewUninitialized();

	MM.Style = Style;		
	MM.Texture = Texture;
	MM.ColorFilter = ColorFilter;
	MM.ScaleGlow = 1.0;
	MM.Lifespan = LifeSpan;

	MM.Location = Location + LocationVariance * VRand();

	if( MM.LifeSpan > LifeSpan )
		MM.LifeSpan = LifeSpan;

	MM.DrawScale = DrawScale * ( FRand() / 2 + 0.5 );

	MM.Phase = Growth;

	MM.Velocity = Vect( 0,0,0 );
	MM.Velocity.Z = Speed;
	MM.Velocity += VRand() * Speed * 0.3;
	MM.Acceleration = TotalDrift + wind;
	TotalDrift += VRand() * Drift * deltaTime;
	timeToGenerate += rate;
}

function Tick( float deltaTime )
{
	if( LifeSpan > cutOffTime )
	{
		timeToGenerate -= deltaTime;
		if( timeToGenerate < 0 )
			NewMM( deltaTime );
	}
}


