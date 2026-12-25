/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         OB_Zaps
*
*  Author        Paul Im
*********************************************************************************/
class OB_Zaps expands Effects;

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
	local OB_ElecticSpark EMPSparkMain;

	if(owner == none)
		return;
	for(i=0;i<numOut;i++)
	{		
		EMPSparkMain = Spawn(class'OB_ElecticSpark', Self,,,);
		if(EMPSparkMain!=None)
		{
			EMPSparkMain.bFade = True;					
			owner.C3DGetJointWorldPos( BoneName[rand(14)], loc, r );
			EMPSparkMain.StartLoc   = loc;		
			EMPSparkMain.StartPath  = Vrand()* (Glowp*frand());		
			owner.C3DGetJointWorldPos( BoneName[rand(14)], loc, r );
			EMPSparkMain.FinishPath = Vrand()* (Glowp*frand());
			EMPSparkMain.FinishLoc  = loc ;
			EMPSparkMain.Thickness  = 2.0; 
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
