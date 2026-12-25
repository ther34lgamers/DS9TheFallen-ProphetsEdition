/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Fire
*
*  Author        Paul Im
*********************************************************************************/
class DS9_Fire expands Decoration;

#exec TEXTURE IMPORT NAME=DS9_Fire FILE=Textures\DS9_Fire.pcx
#exec OBJ LOAD FILE=..\sounds\DS9_Defiant.uax

var() int FireRandom;		// Adds Ramdomness
var() float FireHeight;		// Height of the Center of the Fire
var() float FireThick;		// Thickness of the Center of the Fire

var() float FireParticleGenTimer;	// FireParticleGenTimer of a second will make FireParticleRate amount of fire puff
var() int	FireParticleRate;		

var() float FireParticleSize;		//Size of fire puff over all
var() float FireSmokeRate;			// chance of getting smoke
var() float FireSparkRate;			// chance of getting spark
var() float FireFlyOutSpeed;		// the speed of fire going up

var() bool PlasmaFire;				// Makes it in to a green plasma fire
var() bool FireShowParticleNumOnScrn;	//in the log file prints out number of puff this fire is using on screen

var() float DamageCycle; //how frequently Damage is given in a second
var() float DamageGive;  //Damage deal to pawn
var() bool bFireStartOff;
var() bool  soundused;
var() float FireSoundVolume;
var() float FireSoundRadius;


var DS9_FireParticle1 FBuffer[2];
var int FBufferNum;
var int ObSpawned;
var int MaxSpawned;
//var DS9_SmallFireSmoke smoke;
var DS9_FireSpark      Spark;
var ELightType prevType; 

var float FadeOutPartical;

var float DamageRadi;
var float DamageRateTimer;

var DS9_FireParticle1 smokepuffs;

var int NumPawnin;
var bool  bFireDieOut;
var float lifespaned;



function PostBeginPlay()
{
	if(!level.bHighDetailMode)
	{
		FireParticleRate = FireParticleRate/3;
	}
	SetTimer(FireParticleGenTimer,false);
	FBufferNum=0;
	ObSpawned=0;
	DamageRateTimer=DamageCycle;
	DamageRadi=CollisionRadius+100;
	smokepuffs = spawn(class'DS9_FireParticle1' ,self,,Location );
	smokepuffs.SetPhysics(PHYS_Fire_Gas);
	smokepuffs.LifeSpan = 0.0;
	smokepuffs.DrawScale = 0.0;	
	
	DrawScale=FireParticleSize;
	ScaleGlow=FireFlyOutSpeed;
	colorfilter.x=FireSmokeRate;
	if(FireShowParticleNumOnScrn == true)
	{
		colorfilter.y = 1.0;
	}else{
		colorfilter.y = 0.0;
	}
	
	if(PlasmaFire == false)
	{
		colorfilter.z = 1.0;
	}else{
		colorfilter.z = 0.0;
	}
	
	Spark = spawn(class'DS9_FireSpark' ,self,,Location );
	Spark.DrawStart=0.3 * FireParticleSize;
	Spark.DrawEnd=0.0 * FireParticleSize;
	Spark.TimerFade=0.7;	
	Spark.VelRate=2 * FireFlyOutSpeed;
	Spark.VelStart=50 * FireFlyOutSpeed ;
	Spark.CaluateRates();
	LightBrightness=200;
	if(bFireStartOff ==  true)
	{
		FadeOutPartical = FireParticleGenTimer;
		prevType = LightType;
		LightType = LT_None;
		LightBrightness = 0;
		// set up sound stuff
		
		SoundVolume=0;
		SoundRadius=0;
		gotoState('FireOff');
	}else{
		if(soundused){
			
			SoundVolume=FireSoundVolume;
			SoundRadius=FireSoundRadius;
		}
	}
}

event Touch( Actor Other )
{
	if(pawn(other)!=none)
	{
		
		
		if(NumPawnin<0)
			NumPawnin=0;
		NumPawnin++;
		
	}	
}

function UnTouch( Actor Other )
{
	if(pawn(other)!=none)
	{
		
		NumPawnin--;
		
	}
}
function Recycle( DS9_FireParticle1 ob)
{
	FBufferNum++;
	FBuffer[FBufferNum] = ob;
}

function DoFireDamage(float DeltaTime)
{
	local int i;
	local Pawn ob;

	DamageRateTimer -=DeltaTime;
	
	
	if(NumPawnin>0)
	{
		if(DamageRateTimer<0)
		{

			
			i=0;
			foreach RadiusActors( class'Pawn', ob, DamageRadi )
			{
				i++;
				if(ob.health > 0)
				{
					ob.takeDamage(DamageGive,ob,Location,vect(0.0,0.0,0.0),'Fire');
					if( (ob.health - DamageGive) < 0)
					{
						if(PlasmaFire)
						{
							Spawn( class'DS9_FireOnAiByFirePlasma', ob ,,ob.Location); 
						}else{
							Spawn( class'DS9_FireOnAiByFire', ob ,,ob.Location); 
						}
					}
				}
			}
			if(i==0)
			{
				
				NumPawnin=0;
			}
			DamageRateTimer=DamageCycle;
		}
	}		
}

function Timer()
{
	local DS9_FireParticle1 ob;
	local vector FLoc;
	local int i;
	local actor obii;
	local CTVE_MultiMesh mm;
//	broadcastmessage(FireParticleRate);
	if(!smokepuffs.bForceStasis)
	{
	//	broadcastmessage("G");
		for(i=0;i<FireParticleRate;i++)
		{
			mm=smokepuffs.NewMultiMesh();
			mm.location = Location + vect(0.0,0.0,1.0)*FireHeight*Frand() + Vrand()*FireThick;;
			mm.velocity =  (vrand() * FireRandom) + vect(0.0,0.0,2.0);;
			mm.Angle = 0.0;
			mm.Phase = 0.0;
			mm.lifeSpan = 1.7;
		}		
		if(Frand() < FireSparkRate)
		{
			Spark.makeSmoke();							
		}
	}
	SetTimer(FireParticleGenTimer,false);	
}

function Tick(float DeltaTime)
{		
	DoFireDamage(DeltaTime);
	lifespaned-=DeltaTime;
	if(bFireDieOut)
		if(lifespaned<0.0)
			gotoState('FireDieoff');
		
}

function Trigger( actor Other, pawn EventInstigator )
{
	
	FadeOutPartical = FireParticleGenTimer;
	prevType = LightType;	
	GotoState('FireGoingOff');
}


state FireGoingOff
{
	function beginstate()
	{
		
		SoundVolume=0;
		SoundRadius=0;
	}
	function Trigger( actor Other, pawn EventInstigator )
	{		
		SetTimer(FireParticleGenTimer,false);
		LightType = prevType ;
		GotoState('FireStart');
	}
	function Timer()
	{	
		local DS9_FireParticle1 ob;
		local vector FLoc;
		local int i;
		local actor obii;
		local CTVE_MultiMesh mm;

		for(i=0;i<FireParticleRate;i++)
		{
			mm=smokepuffs.NewMultiMesh();
			mm.location = Location + vect(0.0,0.0,1.0)*FireHeight*Frand() + Vrand()*FireThick;;
			mm.velocity =  (vrand() * FireRandom) + vect(0.0,0.0,2.0);;
			mm.Angle = 0.0;
			mm.Phase = 0.0;
		}
		
		FadeOutPartical += 0.01;
		SetTimer(FadeOutPartical,false);
	}
	function Tick(float DeltaTime)
	{
		if(LightBrightness > 0)
		{
			if(DeltaTime*200 < LightBrightness)
			{
				LightBrightness -= DeltaTime*200;
			}else
			{
				LightBrightness = 0;
			}	

		}else
		{
			LightType =LT_None;
			GotoState('FireOff');
		}
	}
}

state FireOff
{
	function Trigger( actor Other, pawn EventInstigator )
	{		
		SetTimer(FireParticleGenTimer,false);
		LightType = prevType ;
		GotoState('FireStart');
	}
	function Timer()
	{		
	}
	function Tick(float DeltaTime)
	{	
	}
}

auto state FireStart
{
	function BeginState()
	{
		if(soundused){
			
			SoundVolume=FireSoundVolume;
			SoundRadius=FireSoundRadius;
		}
	}
	function Tick(float DeltaTime)
	{
		if(LightBrightness < 200)
		{
			LightBrightness += DeltaTime*200;
		}else
		{		
			GotoState('');
			SetTimer(FireParticleGenTimer,false);
		}
	}
}

state FireDieoff
{
	function Trigger( actor Other, pawn EventInstigator )
	{			
	}

	function Timer()
	{		
	}

	function Tick(float DeltaTime)
	{	
		lifespaned -= DeltaTime;		
		if(lifespaned<-5.0)
		{
			
			smokepuffs.destroy();
			Spark.destroy();	
			destroy();
		}

		if(LightBrightness > 0)
		{
			if(DeltaTime*200 < LightBrightness)
			{
				LightBrightness -= DeltaTime*200;
			}else
			{
				LightBrightness = 0;
			}	

		}else
		{
			LightType =LT_None;			
		}
	}
	function BeginState()
	{			
		prevType = LightType;			
	}
}

