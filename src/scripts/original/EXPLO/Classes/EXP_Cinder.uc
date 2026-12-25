/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         EXP_Cinder
*
*  Author        Michel de Messieres
*********************************************************************************/

class EXP_Cinder expands CTVE_Sprite;

var int NumCinders;
var float CinderLife;
var float Chaos;
var float LocationVariance;
var vector wind;
var int TotalCinders;
var bool bSparkle;
var int SparklePerTick;
var float DirectionVariance;
var float Speed;

#exec TEXTURE IMPORT NAME=EXP_Cinder FILE=Textures\EXP_Cinder.pcx

function PostBeginPlay()
{
	local EXP_Explosion explo;
	local int i;

	explo = EXP_Explosion( Owner );

	if( explo == None )
		return;

	ColorFilter			= explo.Cinder_Color;
	NumCinders			= explo.Cinder_Count;
	CinderLife			= explo.Cinder_Life;
	Chaos				= explo.Cinder_Chaos;
	DrawScale			= explo.Cinder_Size;
	Wind				= explo.Cinder_Forces;
	Speed				= explo.Cinder_Speed;
	DirectionVariance	= explo.Cinder_DirectionVariance;
	LocationVariance	= explo.Cinder_LocationVariance;
	SparklePerTick = explo.Cinder_Sparkles * NumCinders;

	if( SparklePerTick > 3 )
		SparklePerTick /= 4;

	if( SparklePerTick > 0 )
		bSparkle = true;

	if( explo.Cinder_Sprite != None )
		Texture = explo.Cinder_Sprite;

	CreateMultiMeshBase();

	if( MultiMesh == None )
	{
		Destroy();
		return;
	}

	MultiMesh.Angle		= explo.Cinder_Torque;

	MultiMesh.bUse	= explo.Cinder_bFlickerColor;
	MultiMesh.ColorFilter = explo.Cinder_FlickerColor;
	MultiMesh.Vect1			= ColorFilter; // we lose it over time?

	for( i = 0; i < NumCinders; ++i )
		NewMM();

	LifeSpan = CinderLife + 1.0;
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
	
	MM.Texture = Texture;	
	MM.ColorFilter = ColorFilter;
	MM.ScaleGlow = 1.0;
	MM.Lifespan = CinderLife;
	MM.Phase = Chaos;
	MM.DrawScale = DrawScale * ( FRand() / 2 + 0.5 );
	MM.Location = Location + Vector( r ) * LocationVariance * FRand();
	MM.Velocity = Vector( r ) * Speed + wind;
	MM.bUse = false;
	MM.Vect2 = VRand();	// torque field
	MM.Style = 3;
	MM.Use1 = DrawScale;
	MM.Angle = 0;
}

