/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FireOnAi
*
*  Author        Paul Im
*********************************************************************************/
class DS9_FireOnAi expands DS9_Fire;



var name BoneName[15];
var name legStart[4];
var name legEnd[4];

var bool stopfire;

var float startFireParticleRate;

var float dieOutTime;


function PostBeginPlay()
{
	if(!level.bHighDetailMode)
	{
		
		gotostate('shutdown');
	}else{	
		
		if( Owner == Level.Player ||( (CTV_AiPawn(owner)!=none) && !Owner.isa('DS9_GrigariSentryDrone') ) )	
		{
			//broadcastmessage(owner);
			//broadcastmessage("on");
			stopfire=false;
		}
		else
		{
			//broadcastmessage(owner);
			//broadcastmessage("off");
			stopfire=true;
			FireParticleGenTimer=1000.0;
			lifespaned=0.1;
			gotostate('shutdown');
		}	
		super.PostBeginPlay();
	}	
}
function Timer()
{
	local DS9_FireParticle1 ob;
	local vector FLoc;
	local int i;
	local actor obii;
	local vector loc, loce;
	local rotator r;
	local CTVE_MultiMesh mm;
	

	if( Owner == None )
		return;		// added by Michel - Owner below was none after pawn corpse removal

	if(!stopfire)
	{
		for(i=0;i<FireParticleRate;i++)
		{
			owner.C3DGetJointWorldPos( BoneName[rand(15)], loc, r );
			mm=smokepuffs.NewMultiMesh();
			mm.location = loc + vect(0.0,0.0,1.0)*FireHeight*Frand() + Vrand()*FireThick;;
			mm.velocity =  (vrand() * FireRandom) + vect(0.0,0.0,2.0);;
			mm.Angle = 0.0;
			mm.Phase = 0.0;
			mm.lifeSpan = 1.7;
		}		
		if(Frand() < FireSparkRate)
		{
			Spark.makeSmoke();							
		}
		for(i=0;i<FireParticleRate/3;i++)
		{
			owner.C3DGetJointWorldPos( legStart[rand(4)], loc, r );
			owner.C3DGetJointWorldPos( legEnd[rand(4)], loce, r );
			mm=smokepuffs.NewMultiMesh();
			mm.location = (loce + 0.5*(loc - loce)) + vect(0.0,0.0,1.0)*FireHeight*Frand() + Vrand()*FireThick;;
			mm.velocity =  (vrand() * FireRandom) + vect(0.0,0.0,2.0);;
			mm.Angle = 0.0;
			mm.Phase = 0.0;
			mm.lifeSpan = 1.7;
		}
	}	
	SetTimer(FireParticleGenTimer,true);	
}

function tick(float DeltaTime)
{
	lifespaned-=DeltaTime;
	
	if(owner == none  || owner.bhidden==true){		
		stopfire = true;
	}else{
		if(vsize(owner.velocity) > 300)
		{
			stopfire = true;
		}else{
			stopfire = false;
		}					
	}
	//broadcastmessage(lifespaned );
	if(lifespaned < dieOutTime)
	{				
		//broadcastmessage("update");
		//broadcastmessage(TweenRate );
		TweenRate = lifespaned /dieOutTime;		
	}

	if(lifespaned<-1.0)
	{
		//broadcastmessage("dead");
		//broadcastmessage("destroy");		
		smokepuffs.destroy();
		Spark.destroy();	
		destroy();
	}	
	
}
state Shutdown
{
	function tick(float DeltaTime)
	{
		lifespaned-=DeltaTime;
		if(lifespaned<-1.0)
		{
			
			if(smokepuffs == none)
				smokepuffs.destroy();
			if(Spark == none)
				Spark.destroy();	
			destroy();
		}	
	}	
}
