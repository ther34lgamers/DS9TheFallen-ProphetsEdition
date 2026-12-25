/*=============================================================================
	CTVE_Sparks.uc: CTVE_Sparks related functions.
	Copyright 2000 The Collective, Inc. All Rights Reserved.

	Revision history:
		* Created by Michel de Messieres
=============================================================================*/

class CTVE_Sparks extends Effects
	native;

/*=============================================================================
	
=============================================================================*/

#exec TEXTURE IMPORT NAME=CTVE_Spark_Icon FILE=Textures\EI_Spark.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

#exec TEXTURE IMPORT NAME=CTVE_Spark FILE=Textures\CTVE_Spark.pcx 

#exec AUDIO IMPORT NAME=CTVE_Sparks_Sound	FILE=sounds\CTVE_Sparks_Sound.wav

/************************************
** Editable Variables
*************************************/

var() float		RangeWidth;				// on a square with bDirectional arrow normal to square
var() float		RangeHeight;			// on a square with bDirectional arrow normal to square
var() float		Speed;					// about how fast sparks fly out
var() float		Size;					// size of sparks
var() vector	Color;					// color of sparks
var() bool		bActive;				// trigger toggles on or off
var() float		AverageBurstTime;		// average time for a burst
var() int		MinSparksPerBurst;		// min sparks in a burst
var() int		MaxSparksPerBurst;		// max sparks in a burst
var() float		MaxWaitTime;			// wait time between bursts
var() float     SizeVariance;			// variance in size of a spark
var() float		SparkLife;				// minimum lifespan of a spark
var() float		SparkLifeVariance;		// variance in lifespan of a spark
var bool		bLightFX;				// do flashing light with sparks
var() bool		bSoundFX;				// play default sound fx
var() sound		SparkSound[4];			// sounds to play when sparking
var() float		MaxScaleGlow;			// maximum opacity of sparks

var	  float		BurstDelay;	
var   vector	XAxis, YAxis, ZAxis;	// store the orientation
var   vector    SeedLocation;
var	  ELightType saveLightType;

native (910) final function SparkTick( float deltaTime );

/*****************************************************************************
  FUNCTION:     PostBeginPlay   
*****************************************************************************/
function PostBeginPlay()
{
	CreateMultiMeshBase();

	SeedLocation = Location;

	GetAxes( Rotation, xAxis, yAxis, zAxis );

	saveLightType = LightType;
	LightType = LT_None;

	Texture = Texture'CTVE_Spark';

	bLightFX = true;
}

/*****************************************************************************
  FUNCTION:     NewAngle   
*****************************************************************************/
function NewAngle( rotator r )
{
	SetRotation( r );
	GetAxes( Rotation, xAxis, yAxis, zAxis );
}

/*****************************************************************************
  FUNCTION:     Tick   
*****************************************************************************/
function Tick( float deltaTime )
{
	if( ! bActive || Level.bHighDetailMode == false )
		return;

	BurstDelay -= deltaTime;

	if( BurstDelay <= 0 )
		PlaySparkSound();

	SparkTick( deltaTime );
}

/*****************************************************************************
  FUNCTION:     PlaySparkSound   
*****************************************************************************/
function PlaySparkSound()
{
	local sound theSound;

	if( ! bSoundFX )
		return;

	theSound = SparkSound[Rand(ArrayCount(SparkSound))];

	if ( theSound != None )
		PlaySound( theSound, SLOT_NONE, , false, , 0.8 + FRand() * 0.4 );
}

/*****************************************************************************
  FUNCTION:     Trigger   
*****************************************************************************/
function Trigger( actor Other, pawn EventInstigator )
{
	bActive = !bActive;

	LightType = LT_None; // turn it off
}

/*****************************************************************************
  FUNCTION:     defaultproperties   
*****************************************************************************/

defaultproperties
{
      RangeWidth=30.000000
      RangeHeight=30.000000
      Speed=125.000000
      Size=0.100000
      Color=(X=1.000000,Y=1.000000,Z=1.000000)
      bActive=True
      MinSparksPerBurst=5
      MaxSparksPerBurst=10
      MaxWaitTime=1.000000
      SizeVariance=0.030000
      SparkLife=0.600000
      SparkLifeVariance=0.400000
      bLightFX=True
      bSoundFX=True
      SparkSound=Sound'Engine.CTVE_Sparks_Sound'
      SparkSound(1)=Sound'Engine.CTVE_Sparks_Sound'
      SparkSound(2)=Sound'Engine.CTVE_Sparks_Sound'
      SparkSound(3)=Sound'Engine.CTVE_Sparks_Sound'
      MaxScaleGlow=1.000000
      Physics=53
      bDirectional=True
      DrawType=1
      Texture=Texture'Engine.Skins.CTVE_Spark_Icon'
      TransientSoundVolume=0.200000
      TransientSoundRadius=500.000000
      LightType=1
      LightBrightness=255
      LightHue=37
      LightSaturation=90
      LightRadius=5
      bMustNotShutDown=True
}
