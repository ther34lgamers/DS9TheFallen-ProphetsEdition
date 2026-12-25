/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_WormHole 
*
*  Author        Paul Im
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_WormHole expands Effects;


#exec OBJ LOAD FILE=..\Sounds\ElectricSFX.uax
#exec TEXTURE IMPORT NAME=HAS_LaserGridSourceT FILE=Textures\DS9_SparkSource.pcx 

var() float OpenRate,SpinRate,CloseRate,SpinTime;	// Animation Play speed can be adjusted.
var() float WH_Size;								// Size of the Worm Hole can be Adjusted.



var float Timing;
var int steps;
var float TimerM;
var bool bAnim;
var DS9_WormHole_Lower DS9_WormHole_LowerOb;
var DS9_WormHole_Upper DS9_WormHole_UpperOb;
var DS9_WormHole_Central DS9_WormHole_CentralOb;
var DS9_WormHole_Petals DS9_WormHole_PetalsOb;
var DS9_WormHole_Outer DS9_WormHole_OuterOb;
//var DS9_WormHole_ParticleSuck	DS9_WormHole_ParticleSuckOb;


/*****************************************************************************
  FUNCTION:     PostBeginPlay
*****************************************************************************/
function PostBeginPlay()
{
	local actor ob;
	//broadcastmessage("DS9_WormHole");
	DS9_WormHole_LowerOb = Spawn(class'DS9_WormHole_Lower',self,,location,Rotation );
	DS9_WormHole_LowerOb.bhidden = true;
	DS9_WormHole_LowerOb.OpenRate=OpenRate;
	DS9_WormHole_LowerOb.SpinRate=SpinRate;
	DS9_WormHole_LowerOb.CloseRate=CloseRate;
	DS9_WormHole_LowerOb.DrawScale=WH_Size;

	DS9_WormHole_UpperOb = Spawn(class'DS9_WormHole_Upper',self,,location,Rotation );
	DS9_WormHole_UpperOb.bhidden = true;
	DS9_WormHole_UpperOb.OpenRate=OpenRate;
	DS9_WormHole_UpperOb.SpinRate=SpinRate;
	DS9_WormHole_UpperOb.CloseRate=CloseRate;
	DS9_WormHole_UpperOb.DrawScale=WH_Size;

	DS9_WormHole_CentralOb = Spawn(class'DS9_WormHole_Central',self,,location ,Rotation);
	DS9_WormHole_CentralOb.bhidden = true;
	DS9_WormHole_CentralOb.OpenRate=OpenRate;
	DS9_WormHole_CentralOb.SpinRate=SpinRate;
	DS9_WormHole_CentralOb.CloseRate=CloseRate;
	DS9_WormHole_CentralOb.DrawScale=WH_Size;

	DS9_WormHole_PetalsOb = Spawn(class'DS9_WormHole_Petals',self,,location ,Rotation);
	DS9_WormHole_PetalsOb.bhidden = true;
	DS9_WormHole_PetalsOb.OpenRate=OpenRate;
	DS9_WormHole_PetalsOb.SpinRate=SpinRate;
	DS9_WormHole_PetalsOb.CloseRate=CloseRate;
	DS9_WormHole_PetalsOb.DrawScale=WH_Size;

	DS9_WormHole_OuterOb = Spawn(class'DS9_WormHole_Outer',self,,location,Rotation);
	DS9_WormHole_OuterOb.bhidden = true;
	DS9_WormHole_OuterOb.OpenRate=OpenRate;
	DS9_WormHole_OuterOb.SpinRate=SpinRate;
	DS9_WormHole_OuterOb.CloseRate=CloseRate;
	DS9_WormHole_OuterOb.DrawScale=WH_Size;
}

/*****************************************************************************
  FUNCTION:     Trigger
*****************************************************************************/
function Trigger( actor Other, pawn EventInstigator )
{ 
	//broadCastmessage("triggered");
	if(steps==5)
	{
		StartAnim();	
	}else{
			steps=3;
			TimerM=0.001;
	}
}
/*****************************************************************************
  FUNCTION:     StartAnim
*****************************************************************************/
function StartAnim()
{
	steps=0;
	DS9_WormHole_LowerOb.bhidden = True;						
	DS9_WormHole_UpperOb.bhidden = True;						
	DS9_WormHole_CentralOb.bhidden = True;						
	DS9_WormHole_PetalsOb.bhidden = True;						
	DS9_WormHole_OuterOb.bhidden = True;	
	//SetTimer( 0.01, false );
	TimerM=0.001;
	bAnim=true;
}
/*****************************************************************************
  FUNCTION:     Tick
*****************************************************************************/
function Tick(float DeltaTime)
{
	switch(steps)
	{		
		case 1:
		case 2:
			SoundVolume += 255*(1.0 / OpenRate)*DeltaTime;
			SoundPitch  += 100;
			break;
		case 3:
			SoundVolume = 255;
			SoundPitch  = 64;
			break;
		case 4:
			SoundVolume -= 255*(0.1 / CloseRate)*DeltaTime;
			SoundPitch  = 5;
			break;
		case 4:
			break;
	}
	TimerM -= DeltaTime;
	if(TimerM < 0 && bAnim )
	{
		TimerManual();
	}
}
/*****************************************************************************
  FUNCTION:     Timer
*****************************************************************************/
function TimerManual()
{
	//broadcastmessage("DS9_WormHole timer");
	switch(steps)
	{
		case 0:
			//broadcastmessage("Flash");
			Spawn(class'DS9_WormHole_Flash',self,,location);
			SoundRadius=200;
			SoundVolume=0;
			SoundPitch=64;
			AmbientSound=Sound'Ore_energy';			
			PlaySound( sound'ore_ring1', SLOT_NONE, 500.0, false, 20000 , 0.75 + FRand() * 0.25 );
			//PlaySound( sound'vorta_blast', SLOT_NONE, 500.0, false, 20000 , 0.75 + FRand() * 0.25 );
			steps++;
			//SetTimer( 0.3, false );
			TimerM=0.3;
			break;
		case 1:
			//broadcastmessage("openning");			
			DS9_WormHole_UpperOb.gotoState('openwh');
			
			DS9_WormHole_LowerOb.gotoState('openwh');
			DS9_WormHole_CentralOb.gotoState('openwh');			
			DS9_WormHole_PetalsOb.gotoState('openwh');		
			DS9_WormHole_OuterOb.gotoState('openwh');
			steps++;
			//SetTimer( 1.0 / OpenRate, false );
			TimerM=1.0 / OpenRate;
			break;		
		case 2:
			//broadcastmessage("Spinning");
			//DS9_WormHole_ParticleSuckOb = Spawn(class'DS9_WormHole_ParticleSuck',self,,location,Rotation );
			
			DS9_WormHole_LowerOb.gotoState('Spinwh');
			DS9_WormHole_UpperOb.gotoState('Spinwh');
			DS9_WormHole_CentralOb.gotoState('Spinwh');
			DS9_WormHole_PetalsOb.gotoState('Spinwh');
			DS9_WormHole_OuterOb.gotoState('Spinwh');
			steps++;
			//SetTimer( SpinTime / SpinRate, false );	
			TimerM=SpinTime / SpinRate;
			break;
		case 3:
			//broadcastmessage("Closing");						
			//DS9_WormHole_ParticleSuckOb.Kill();
			//DS9_WormHole_ParticleSuckOb.Destroy();
			DS9_WormHole_LowerOb.gotoState('closewh');
			DS9_WormHole_UpperOb.gotoState('closewh');
			DS9_WormHole_CentralOb.gotoState('closewh');
			DS9_WormHole_PetalsOb.gotoState('closewh');
			DS9_WormHole_OuterOb.gotoState('closewh');
			steps++;
			//SetTimer( 0.1 / CloseRate, false );	
			TimerM=0.1 / CloseRate;
			break;
		case 4:			
			//broadcastmessage("Hide");			
			AmbientSound=None;
			PlaySound( sound'ore_ring1', SLOT_NONE, 500.0, false, 20000 , 0.75 + FRand() * 0.25 );
			PlaySound( sound'ore_rock_zap_3', SLOT_NONE, 500.0, false, 20000 , 0.75 + FRand() * 0.25 );
			Spawn(class'DS9_WormHole_Flash',self,,location);
			DS9_WormHole_LowerOb.bhidden = True;						
			DS9_WormHole_UpperOb.bhidden = True;						
			DS9_WormHole_CentralOb.bhidden = True;						
			DS9_WormHole_PetalsOb.bhidden = True;						
			DS9_WormHole_OuterOb.bhidden = True;						
			steps++;
			bAnim=false;
			break;			
	}
	
}

//
// defaults
//
