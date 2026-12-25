/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         EXP_Column
*
*  Author        Michel de Messieres
*********************************************************************************/

class EXP_Column expands CTVE_EXP_Smoke;

var float ParticleLife;
var float ParticleSpeed;
var vector wind;
var vector forces;
var float chaos;
var float size;
var float growth;
var float rate;
var float timeToGenerate;
var float speed;
var float heightVariance;

function PostBeginPlay()
{
	local EXP_Explosion explo;

	explo = EXP_Explosion( Owner );

	if( explo == None )
	{
		Destroy();
		return;
	}

	LifeSpan = explo.Column_Life;
	ParticleLife = explo.Column_ParticleLife;
	ParticleSpeed = explo.Column_Speed;
	ColorFilter = explo.Column_Color;
	forces = explo.Column_Forces;
	chaos = explo.Column_Chaos;
	wind = forces;
	size = explo.Column_ParticleSize;
	growth = explo.Column_GrowthRate;
	rate = explo.Column_Rate;
	timeToGenerate = rate;
	speed = explo.column_Speed;
	heightVariance = explo.column_HeightVariance;

	if( explo.Column_Style == STY_Translucent )
		Style = STY_Translucent;
	else
		Style = STY_Modulated;

	CreateMultiMeshBase();
}

function Tick( float deltaTime )
{
	timeToGenerate -= deltaTime;
	
	if( timeToGenerate < 0 )
	{
		NewMM();

		if( FRand() < 0.1 && Chaos > 0.0 )
			wind = forces + VRand() * Chaos;
		
		timeToGenerate += rate;
	}
}

function NewMM()
{
	local CTVE_MultiMesh MM;

	MM = MultiMesh.NewUninitialized();

	MM.Style = Style;	
	MM.Texture = Texture;
	MM.ColorFilter = ColorFilter;
	MM.ScaleGlow = 1.0;


	MM.Lifespan = particleLife;

	MM.Phase = particleLife;

	if( particleLife > Lifespan )
		MM.Lifespan = Lifespan;
	else
		MM.Lifespan = particleLife;

	MM.Velocity.Z = speed;
	MM.Acceleration = wind;
	MM.Location = Location;
	MM.Location.Z += FRand() * heightVariance;

	MM.DrawScale = size * FRand() + size / 2.0;

	MM.Angle = growth;
}

