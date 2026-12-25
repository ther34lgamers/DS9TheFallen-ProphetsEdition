/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         OB_ElecticZap
*
*  Author        Paul Im
*
*  Portability   Platform dependent (unreal)
*
*  Description   Based on Michel's DS9_Spark
*********************************************************************************/
class OB_ElecticZap expands Effects;

var OB_ElecticSpark EMPSparkMain;
var OB_ElecticSpark EMPSparkSide1;
var OB_ElecticSpark EMPSparkSide2;




/*****************************************************************************
  FUNCTION:     PostBeginPlay
*****************************************************************************/
function PostBeginPlay()
{	

	
}


/*****************************************************************************
  FUNCTION:     SetupNewSpark
*****************************************************************************/
function SetupNewSpark(vector TargetPoint, float PowerAngle, float LocRand)
{	
    
    
    local vector   StartPath;
    local int i;
	local vector  AxesX, AxesY, AxesZ  ;
	local float ArcAngle;
	
	ArcAngle = 50+(PowerAngle*Frand());

	GetAxes(Rotation, AxesX, AxesY, AxesZ);
	
																						// the Main zap
    EMPSparkMain = Spawn(class'OB_ElecticSpark', Self,,,);
	if(EMPSparkMain!=None)
	{
		EMPSparkMain.bFade = True;
		//EMPSparkMain.bFade = False;
		EMPSparkMain.FadeSpeed  = 2.0 + 1.0 * FRand();
		EMPSparkMain.StartLoc   = location;
		StartPath				= AxesX * ArcAngle * (Frand()-0.5) - AxesY * ArcAngle * (Frand()-0.5) - AxesZ * ArcAngle * (Frand()-0.5);
		EMPSparkMain.StartPath  = StartPath;
		StartPath				= AxesX * ArcAngle * (Frand()-0.5) - AxesY * ArcAngle * (Frand()-0.5) - AxesZ * ArcAngle * (Frand()-0.5);
		EMPSparkMain.FinishPath = -StartPath;
		EMPSparkMain.FinishLoc  = TargetPoint+(AxesZ*LocRand*Frand());
		EMPSparkMain.Thickness  = 2.0; 
	}
	
}

/*****************************************************************************
  FUNCTION:     SetupNewSparkContral
*****************************************************************************/
function SetupNewSparkContral(vector TargetPoint, float PowerAngle, float LocRand, vector PassPoint)
{	
    
    
    local vector   StartPath;
    local int i;
	local vector  AxesX, AxesY, AxesZ  ;
	local float ArcAngle;
	
	ArcAngle = 50+(PowerAngle*Frand());

	GetAxes(Rotation, AxesX, AxesY, AxesZ);
	
																						// the Main zap
    EMPSparkMain = Spawn(class'OB_ElecticSpark', Self,,,);
	if(EMPSparkMain!=None)
	{
		EMPSparkMain.bFade = True;
		//EMPSparkMain.bFade = False;
		EMPSparkMain.FadeSpeed  = 2.0 + 1.0 * FRand();
		EMPSparkMain.StartLoc   = location;
		StartPath				= PassPoint-location;
		EMPSparkMain.StartPath  = StartPath;
		StartPath				= AxesX * ArcAngle * (Frand()-0.5) - AxesY * ArcAngle * (Frand()-0.5) - AxesZ * ArcAngle * (Frand()-0.5);
		EMPSparkMain.FinishPath = -StartPath;
		EMPSparkMain.FinishLoc  = TargetPoint+(AxesZ*LocRand*Frand())+(AxesY*LocRand*Frand());
		EMPSparkMain.Thickness  = 2.0; 
	}
	
}
//
// defaults
//
