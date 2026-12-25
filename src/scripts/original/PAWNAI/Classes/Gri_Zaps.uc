/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         Gri_Zaps
*
*  Author        Paul Im
*********************************************************************************/
class Gri_Zaps expands Effects;

/***********************************************************************************************************
  Editable Variables
***********************************************************************************************************/


var name BoneName[15];

var float         ZapRate;				// interval of zap
var int			  ZapPower;				// how many to spawn

var float         ZapRateTimer;			// interal use


function SparkBoneOut(int numOut,float Glowp)
{	
	local int i;
	local vector loc;
	local rotator r;
	local Gri_ElecticSpark EMPSparkMain;
 

	
	if(owner == none)
		return;
	for(i=0;i<numOut;i++)
	{		
		EMPSparkMain = Spawn(class'Gri_ElecticSpark', Self,,,);
		if(EMPSparkMain!=None)
		{
			
			EMPSparkMain.bFade = True;					
			owner.C3DGetJointWorldPos( BoneName[rand(14)], loc, r );
			
			EMPSparkMain.StartLoc   = loc;		
			EMPSparkMain.StartPath  = Vrand()* (Glowp*frand());;		
			owner.C3DGetJointWorldPos( BoneName[rand(14)], loc, r );
			
			EMPSparkMain.FinishPath = Vrand()* (Glowp*frand());;
			EMPSparkMain.FinishLoc  = loc ;
			EMPSparkMain.Thickness  = 1.0; 
			EMPSparkMain.FadeSpeed = 1.0;
			EMPSparkMain.lifespan = 0.0;
			//log("Paul>> end zap");			
		}		
	}
}
	
	



/*****************************************************************************
  FUNCTION:     PostBeginPlay
*****************************************************************************/
function PostBeginPlay()
{
	//broadcastmessage("DS9_FireOnAi");	
}

function tick(float deltaTime)
{	
	ZapRateTimer-=deltaTime;	
	if(ZapRateTimer<0)
	{			
		if(lifespan<1.0){
			ZapRate = ZapRate * 2;
			ZapPower -=1;
			if(ZapPower<1)
				ZapPower=1;
		}
		SparkBoneOut(ZapPower,50);
		ZapRateTimer = ZapRate * (frand() + 0.3);
	}	
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
