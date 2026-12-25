/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTVE_WaterRings
*
*  Author        Michel de Messieres
*
*  Date          99-10-04
*
*  Portability   Platform dependent (unreal)
*
*  Description   spawns rings - managed by CTVE_Bubbles
*
*********************************************************************************/

class CTVE_WaterRings expands CTVE_Generator;

var rotator TheRot;	// what rotation to spawn quads face up
var vector RingLoc;
var CTVE_MultiMesh MM;
var bool bDirectional;

/*****************************************************************************
  FUNCTION:     SpawnRing
*****************************************************************************/
function CTVE_MultiMesh SpawnRing( Vector Loc )
{
	Generate();
	MM.Location = Loc;
	MM.DrawScale = size;
	MM.LifeSpan = 1.0;
	return MM;
}

function UseDirectional()
{
	if ( InitialActor == None )
		CreateInitialActor();

	bDirectional = true;

	CTVE_WaterRing(InitialActor).UseDirectional();
}

/*****************************************************************************
  FUNCTION:     Generate   
  DESCRIPTION:  Creates 1 new element
*****************************************************************************/
function Generate()
{
	if ( InitialActor == None )
		CreateInitialActor();

	MM = InitialActor.NewMultiMesh();
	MM.Rotation = TheRot;
	MM.Rotation.Yaw = Level.Player.OldCameraRotation.Yaw + 10000;
	MM.Velocity = Vect( 0,0,0 );
	MM.Acceleration = Vect( 0,0,0 );
	MM.Phase = 1.0;
	MM.Angle = 20.0;
	MM.ScaleGlow = 0.6;
	MM.DrawScale = 100;
	
	Generated++;

	TimeToGenerate = Rate + RateVariance * FRand();
}

/*****************************************************************************
  FUNCTION:     PostBeginPlay
*****************************************************************************/
function PostBeginPlay()
{
	TheRot = Rotator( Vect( 0,0,1 ) );
}

function CreateInitialActor()
{
	Super.CreateInitialActor();
	InitialActor.bMustNotShutDown = true;
	if( Owner != None )
	{
		InitialActor.ColorFilter = Owner.ColorFilter;
		ColorFilter = Owner.ColorFilter;
	}
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/

defaultproperties
{
      Type=Class'Engine.CTVE_WaterRing'
      Rate=0.000000
      ActorLifespan=1.500000
      Size=2.000000
      DeltaSize=20.000000
      bFadeSize=False
      bIsTriggeredOn=True
      Physics=12
      bUnlit=True
      bMustNotShutDown=True
}
