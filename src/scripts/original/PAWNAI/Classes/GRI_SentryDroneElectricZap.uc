/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         Gri_SentryDroneElectricZap
*
*  Author        Paul Im
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class Gri_SentryDroneElectricZap expands Effects;

var DS9_Spark EMPSparkMain;
var DS9_Spark EMPSparkSide1;
var DS9_Spark EMPSparkSide2;


/*****************************************************************************
  FUNCTION:     PostBeginPlay
*****************************************************************************/
function PostBeginPlay()
{	

	SetupNewSpark();	
}

/*****************************************************************************
  FUNCTION:     SetupNewSpark
*****************************************************************************/
function SetupNewSpark()
{	
    local float RandAngle1;
    local vector TraceStart, TraceEnd;
    local vector HitLocation, HitNormal, TraceVect,  StartPath;
    local int i;
	local vector  AxesX, AxesY, AxesZ, unitVA ,downVector, TargetPoint;
	local Actor HitActor;
	local float ArcAngle;
	local float PlayerDist,FloorDist;

	// Can we hit the player
	
	HitActor = Trace(HitLocation , HitNormal, Level.Player.Location, Owner.Location, False );
	if (HitActor == Level)
		return;

	downVector.x=0;
	downVector.y=0;
	downVector.z=-1;

    
	TargetPoint = Level.Player.Location + AxesX ;
	PlayerDist = Vsize(Location - TargetPoint );
	ArcAngle = 50+(200*Frand());	

	GetAxes(Rotation, AxesX, AxesY, AxesZ);

	unitVA = AxesX+ AxesY+ AxesZ;
																						// the Main zap
    EMPSparkMain = Spawn(class'Gri_SentryDroneElectricZapSpark', Self,,,);
	if(EMPSparkMain!=None)
	{
		EMPSparkMain.bFade = True;
		//EMPSparkMain.bFade = False;
		EMPSparkMain.FadeSpeed  = 1.0 + 1.0 * FRand();
		EMPSparkMain.StartLoc   = location;
		StartPath				= AxesX - AxesY * ArcAngle * Frand() - AxesZ * ArcAngle * Frand();
		EMPSparkMain.StartPath  = StartPath;
		StartPath				= AxesX - AxesY * ArcAngle * Frand() - AxesZ * ArcAngle * Frand();
		EMPSparkMain.FinishPath = -StartPath;
		EMPSparkMain.FinishLoc  = TargetPoint+(AxesZ*30*Frand());
		EMPSparkMain.Thickness  = 2.0; 
	}

	Level.Player.TakeDamage( 5, None, Level.Player.Location, Vect(0,0,0), 'electricity' );

	 																					// Small zap to floor
	TraceEnd = Location - AxesZ*300 + (AxesY * 100 * Frand());
	TraceStart = Location;
	HitActor = Trace( HitLocation, HitNormal, TraceEnd, TraceStart, TRUE );		
	ArcAngle = 30;
	
	EMPSparkSide1 = Spawn(class'Gri_SentryDroneElectricZapSpark', Self,,,);
	if(EMPSparkSide1!=None && HitActor!=None)
	{
		EMPSparkSide1.bFade = True;
		//EMPSparkMain.bFade = False;
		EMPSparkSide1.FadeSpeed  = 1.2 + 1.0 * FRand();
		EMPSparkSide1.StartLoc   = location;
		EMPSparkSide1.StartPath  = HitLocation - Location + (AxesY * ArcAngle * Frand());
		EMPSparkSide1.FinishPath = Location - HitLocation - (AxesY * ArcAngle * Frand());
		EMPSparkSide1.FinishLoc  = HitLocation; 
		EMPSparkSide1.Thickness  = 0.7;
	}

																						// Small zap to floor
	TraceEnd = Location - AxesZ*300 - (AxesY * 100 * Frand());
	TraceStart = Location;
	HitActor = Trace( HitLocation, HitNormal, TraceEnd, TraceStart, TRUE );		
	ArcAngle = 30;

	EMPSparkSide2 = Spawn(class'Gri_SentryDroneElectricZapSpark', Self,,,);
	if(EMPSparkSide2!=None && HitActor!=None)
	{
		EMPSparkSide2.bFade		 = True;
		//EMPSparkMain.bFade = False;
		EMPSparkSide2.FadeSpeed  = 1.2 + 1.0 * FRand();
		EMPSparkSide2.StartLoc   = location;
		EMPSparkSide2.StartPath  = HitLocation - Location - (AxesY * ArcAngle * Frand());
		EMPSparkSide2.FinishPath = Location - HitLocation - (AxesY * ArcAngle * Frand());
		EMPSparkSide2.FinishLoc  = HitLocation; 
		EMPSparkSide2.Thickness  = 0.7;
	}

	
}


//
// defaults
//
