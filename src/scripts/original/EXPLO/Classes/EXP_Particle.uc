/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         EXP_Particle
*
*  Author        Michel de Messieres
*********************************************************************************/

class EXP_Particle expands CTVE_Sprite;

#exec TEXTURE IMPORT NAME=EXP_Particle FILE=Textures\EXP_Particle.pcx

var int		NumParticles;
var float	ParticleLife;
var float   Chaos;
var float   ParticleSpeed;
var float	DirectionVariance;
var vector  ParticleForces;
var float	LocationVariance;
var int		NumToSpawnPerTick;
var bool	bSparkle;
var int SparklePerTick;
var int TotalParticles;


function PostBeginPlay()
{
	local EXP_Explosion explo;
	local int i;

	explo = EXP_Explosion( Owner );

	if( explo == None )
		return;

	Chaos				= explo.Particle_Chaos;
	NumParticles		= explo.Particle_Count;
	ParticleLife		= explo.Particle_Life;
	ColorFilter			= explo.Particle_Color;
	ParticleSpeed		= explo.Particle_Speed;
	DirectionVariance	= explo.Particle_DirectionVariance;
	DrawScale			= explo.Particle_Size;
	ParticleForces		= explo.Particle_Forces;
	LocationVariance	= explo.Particle_LocationVariance;
	SparklePerTick		= explo.Particle_Sparkles * NumParticles;

	if( SparklePerTick > 3 )
		SparklePerTick /= 4;

	if( SparklePerTick > 0 )
		bSparkle = true;

	if( explo.Particle_Sprite != None )
		Texture = explo.Particle_Sprite;

	CreateMultiMeshBase();

	if( MultiMesh == None )
	{
		Destroy();
		return;
	}

	MultiMesh.Angle			= explo.Particle_Torque;
	MultiMesh.bUse			= explo.Particle_bFlickerColor;
	MultiMesh.ColorFilter	= explo.Particle_FlickerColor;
	MultiMesh.Vect1			= ColorFilter; // we lose it over time?

	for( i = 0; i < NumParticles; ++i )
		NewMM();

	LifeSpan = ParticleLife + 1.0;
}

function NewMM()
{
	local CTVE_MultiMesh MM;
	local rotator r;
	local float DirVar;
	
	DirVar = DirectionVariance / 90 * 16384 * 2;
	r.Pitch = DirVar * (FRand() - 0.5);
	r.Roll  = DirVar * (FRand() - 0.5);
	r.Yaw   = DirVar * (FRand() - 0.5);

	r += Rotation;

	MM = MultiMesh.NewUninitialized();

	MM.Style = 3;		// translucent
	MM.Texture = Texture;
	MM.ColorFilter = ColorFilter;
	MM.ScaleGlow = 1.0;

	MM.Lifespan = ParticleLife;
	MM.Velocity = Vector( r ) * ParticleSpeed + ParticleForces;
	MM.DrawScale = DrawScale * ( FRand() / 2 + 0.5 );
	MM.Location = Location + LocationVariance * FRand() * Vector( r );
	MM.Vect2 = VRand();	// torque field
	MM.Phase = DrawScale;
	MM.Angle = 0;
	MM.bUse = false;
}


