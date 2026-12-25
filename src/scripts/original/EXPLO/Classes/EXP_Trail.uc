/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         EXP_Trail
*
*  Author        Michel de Messieres
*********************************************************************************/

class EXP_Trail expands CTVE_EXP_Smoke;

var float	Chaos;
var float	Drift;
var vector	TotalDrift;		// the smoke drifts after it is created
var float	Speed;
var float timeToGenerate;
var float rate;
var float CutOffTime;
var vector wind;
var float ParticleLife;
var float growth;

var EXP_Explosion explo;
	
function PostBeginPlay()
{
	explo = EXP_Explosion( Owner );

	if( explo == None )
		return;

	Speed		= explo.Trail_Speed;
	Velocity	= Vector( Rotation ) * Speed;

	ColorFilter	= explo.Trail_Color;
	Chaos		= explo.Trail_Chaos;
	Drift		= explo.Trail_Drift;
	LifeSpan	= explo.Trail_Life + explo.Trail_Particle_Life;
	wind		= explo.Trail_Wind;
	particleLife= explo.Trail_Particle_Life;
	rate = explo.Trail_Rate;

	CutOffTime = LifeSpan - explo.Trail_Life;

	if( explo.Trail_Sprite != None )
		Texture	= explo.Trail_Sprite;

	DrawScale	= explo.Trail_Size;
	growth		= explo.Trail_Growth;

	if( explo.Trail_Style == STY_Translucent )
		Style = STY_Translucent;
	else
		Style = STY_Modulated;

	CreateMultiMeshBase();

	if( MultiMesh != None )
	{
		MultiMesh.Angle = explo.Trail_Torque;
		MultiMesh.Acceleration = VRand();	// torque field
		MultiMesh.Vect2 = explo.Trail_Smoke_Color;
		MultiMesh.Vect1 = explo.Trail_Color;
		MultiMesh.Phase = explo.Trail_Particle_Life;
		MultiMesh.ScaleGlow = explo.Trail_Max_ScaleGlow;
	}
}

function NewMM( float deltaTime )
{
	local CTVE_MultiMesh MM;

	MM = MultiMesh.NewUninitialized();

	MM.Style = Style;	
	MM.Texture = Texture;
	MM.ColorFilter = ColorFilter;
	MM.ScaleGlow = 1.0;
	MM.DrawScale = DrawScale;
	MM.Lifespan = LifeSpan;

	MM.Lifespan = particleLife;
	MM.Location = Location;

	if( MM.LifeSpan > LifeSpan )
		MM.LifeSpan = LifeSpan;

	MM.Velocity = Vect( 0,0,0 );
	MM.Acceleration = TotalDrift + wind;
	TotalDrift += VRand() * Drift * deltaTime;
}

function Tick( float deltaTime )
{
	if( LifeSpan < CutOffTime )
		return;

	if( FRand() < 0.1 && MultiMesh != None )
		MultiMesh.Acceleration = VRand(); // new torque

	DrawScale += deltaTime * growth;

	timeToGenerate -= deltaTime;

	if( timeToGenerate < 0 )
	{
		NewMM( deltaTime );
		timeToGenerate += rate;
	}

	if( FRand() < Chaos )
		Acceleration = VRand() * Speed;
}


