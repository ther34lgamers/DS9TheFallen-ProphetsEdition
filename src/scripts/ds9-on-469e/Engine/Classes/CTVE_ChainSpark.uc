/*=============================================================================
	CTVE_ChainSpark.uc: CTVE_ChainSpark related functions.
	Copyright 2000 The Collective, Inc. All Rights Reserved.

	Revision history:
		* Created by Michel de Messieres
=============================================================================*/

class CTVE_ChainSpark extends Effects
	native;

/************
Editable
************/

var vector  StartLoc;		// where the spark begins
var Vector	FinishLoc;		// where the spark ends
var Vector	startPath;		// normal of start location
var Vector	FinishPath;		// normal of end location

var float	SpikeMag;		// main nodes hop about
var float	EndSpikeMag;	// how much end points can hop about

var bool	bUpdate;		// set to true if we need immediate setup
var bool    bGrows;			// does it grow out from start location along path
var float   GrowthRate;		// how fast does it grow

var bool    bStartJumps;	// can the start jump
var bool    bEndJumps;		// can the end point jump
var float   JumpRange;		// max distance points can jump
var float   JumpRate;		// how often jump occurs
var bool    bJumpToWalls;	// can we latch onto walls
var bool    bJumpToPawns;	// can we latch onto pawns

var bool    bSinVariation;	// do we alter the bezier with sin loops
var int     WaveLengths;	// num wavelengths in the bezier path
var float   Amplitude;		// max amplitude of the sin variation

var bool    bFade;			// true if spark is dying out
var float   FadeSpeed;		// how fast it fades
var bool    bCycleFade;		// should the spark fade in and out
var float   MinGlow;		// min glow we see
var float   MaxGlow;		// max glow we see   

var int		Power;			// we cycle down power to make sure sparks don't propagate forever

var float   SparkDamage;	

var vector  SparkColor;	

var float   Thickness;
var float   SparkSoundRadius;

var int		NumSegments;

/*************
Internal
*************/
var Vector	P1, P2, P3;		// offset curve to origin
var float   TimeStep;
var float   Growth;
var Vector  Alter;
var float   SinScale;
var bool    bFadePlus;
var vector  TipLocation;	// as spark grows, this tracks end position

var bool    bTravels;		// does this spark move
var vector  StartVelocity;	// start travels 
var vector  FinishVelocity;	// finish travels

native (911) final function ChainSparkTick( float deltaTime );
native (912) final function SpawnChain();
native (913) final function ForceUpdate();

/*****************************************************************************
  FUNCTION:     Update   
*****************************************************************************/
function Update()
{
	ForceUpdate();
}

/*****************************************************************************
  FUNCTION:     Fade   
*****************************************************************************/
function Fade( float time )
{
	bFade = True;

	if( time <= 0 )
		FadeSpeed = 1.0;
	else
		FadeSpeed = 1 / time;
}

/*****************************************************************************
  FUNCTION:     PostBeginPlay   
*****************************************************************************/
function PostBeginPlay()
{
	CreateMultiMeshBase();
	StartLoc = Location;
	StartPath = Vector( Rotation );
	FinishLoc = Location + VRand() * 10;
	FinishPath = FinishLoc - StartLoc;
	LightOn();
	PlaySparkSound();

	if( Level.bHighDetailMode == false )
		NumSegments = 5;

	SpawnChain(); // make it
}

/*****************************************************************************
  FUNCTION:     SetSparkThickness
*****************************************************************************/
function SetSparkThickness( float newThickness )
{
	Thickness = newThickness;
	AxisScale.Y = newThickness;
	AxisScale.Z = newThickness;
}

/*****************************************************************************
  FUNCTION:     Destroyed
*****************************************************************************/
function Destroyed()
{
	AmbientSound = None;
	LightOff();
}

/*****************************************************************************
  FUNCTION:     LightOn   
*****************************************************************************/
function LightOn()
{
	SetLocation( ( StartLoc + FinishLoc ) * 0.5 );
    LightEffect=LE_TorchWaver;
    LightType=LT_Steady;
    LightPeriod=0;
    LightBrightness=150;
    LightSaturation=116;
}

/*****************************************************************************
  FUNCTION:     LightOff   
*****************************************************************************/
function LightOff()
{
     LightType=LT_None;
	 LightEffect=LE_None;
}

/*****************************************************************************
  FUNCTION:     PlaySparkSound  
*****************************************************************************/
function PlaySparkSound()
{
	// derived class can set this up
}

/*****************************************************************************
  FUNCTION:     Tick   
*****************************************************************************/
function Tick( float DeltaTime )
{
	ChainSparkTick( DeltaTime );
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/

defaultproperties
{
      startPath=(X=0.000000,Y=0.000000,Z=1.000000)
      FinishPath=(X=0.000000,Y=0.000000,Z=1.000000)
      SpikeMag=3.000000
      EndSpikeMag=1.000000
      bUpdate=True
      GrowthRate=2.000000
      JumpRange=150.000000
      JumpRate=50.000000
      bJumpToWalls=True
      bJumpToPawns=True
      WaveLengths=1
      Amplitude=10.000000
      FadeSpeed=1.000000
      bCycleFade=True
      MinGlow=0.400000
      MaxGlow=0.800000
      Power=5
      SparkDamage=1.000000
      SparkColor=(X=1.000000,Y=1.000000,Z=1.000000)
      Thickness=1.000000
      SparkSoundRadius=650.000000
      NumSegments=25
      Physics=21
      bDirectional=True
      SoundPitch=80
      LightHue=160
      LightRadius=9
      bMustNotShutDown=True
}
