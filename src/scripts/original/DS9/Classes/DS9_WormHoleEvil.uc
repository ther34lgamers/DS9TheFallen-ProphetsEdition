/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_WormHoleEvil 
*
*  Author        Paul Im
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_WormHoleEvil expands Effects;


#exec OBJ LOAD FILE=..\Sounds\ElectricSFX.uax
#exec TEXTURE IMPORT NAME=HAS_LaserGridSourceT FILE=Textures\DS9_SparkSource.pcx 
/********************************************************************************
How to:

  Need to put DS9_WormHoleEvil_DeathLocation in a dark room where is going when he sucked in and dieing.

*********************************************************************************/


var() float OpenRate,SpinRate,CloseRate,SpinTime;		// Animation Play speed can be adjusted.
var() float WH_Size;									// Size of the Worm Hole can be Adjusted.
var() float SuckRadius;									// Raduius of the Sucking in starts
var() float SuckPower;									// How strong the Sucking is



var float Timing;
var int steps;
var float TimerM;
var bool bAnim;
var DS9_WormHoleEvil_Lower DS9_WormHoleEvil_LowerOb;
var DS9_WormHoleEvil_Upper DS9_WormHoleEvil_UpperOb;
var DS9_WormHoleEvil_Central DS9_WormHoleEvil_CentralOb;
var DS9_WormHoleEvil_Petals DS9_WormHoleEvil_PetalsOb;
var DS9_WormHoleEvil_Outer DS9_WormHoleEvil_OuterOb;
var DS9_WormHoleEvil_ParticleSuck	DS9_WormHoleEvil_ParticleSuckOb;



/*****************************************************************************
  FUNCTION:     PostBeginPlay
*****************************************************************************/
function PostBeginPlay()
{
	local actor ob;
	//broadcastmessage("DS9_WormHoleEvil");
	DS9_WormHoleEvil_LowerOb = Spawn(class'DS9_WormHoleEvil_Lower',self,,location,Rotation);
	DS9_WormHoleEvil_LowerOb.bhidden = true;
	DS9_WormHoleEvil_LowerOb.OpenRate=OpenRate;
	DS9_WormHoleEvil_LowerOb.SpinRate=SpinRate;
	DS9_WormHoleEvil_LowerOb.CloseRate=CloseRate;
	DS9_WormHoleEvil_LowerOb.DrawScale=WH_Size;

	DS9_WormHoleEvil_UpperOb = Spawn(class'DS9_WormHoleEvil_Upper',self,,location,Rotation );
	DS9_WormHoleEvil_UpperOb.bhidden = true;
	DS9_WormHoleEvil_UpperOb.OpenRate=OpenRate;
	DS9_WormHoleEvil_UpperOb.SpinRate=SpinRate;
	DS9_WormHoleEvil_UpperOb.CloseRate=CloseRate;
	DS9_WormHoleEvil_UpperOb.DrawScale=WH_Size;

	DS9_WormHoleEvil_CentralOb = Spawn(class'DS9_WormHoleEvil_Central',self,,location,Rotation );
	DS9_WormHoleEvil_CentralOb.bhidden = true;
	DS9_WormHoleEvil_CentralOb.OpenRate=OpenRate;
	DS9_WormHoleEvil_CentralOb.SpinRate=SpinRate;
	DS9_WormHoleEvil_CentralOb.CloseRate=CloseRate;
	DS9_WormHoleEvil_CentralOb.DrawScale=WH_Size;

	DS9_WormHoleEvil_PetalsOb = Spawn(class'DS9_WormHoleEvil_Petals',self,,location,Rotation);
	DS9_WormHoleEvil_PetalsOb.bhidden = true;
	DS9_WormHoleEvil_PetalsOb.OpenRate=OpenRate;
	DS9_WormHoleEvil_PetalsOb.SpinRate=SpinRate;
	DS9_WormHoleEvil_PetalsOb.CloseRate=CloseRate;
	DS9_WormHoleEvil_PetalsOb.DrawScale=WH_Size;

	DS9_WormHoleEvil_OuterOb = Spawn(class'DS9_WormHoleEvil_Outer',self,,location,Rotation );
	DS9_WormHoleEvil_OuterOb.bhidden = true;
	DS9_WormHoleEvil_OuterOb.OpenRate=OpenRate;
	DS9_WormHoleEvil_OuterOb.SpinRate=SpinRate;
	DS9_WormHoleEvil_OuterOb.CloseRate=CloseRate;
	DS9_WormHoleEvil_OuterOb.DrawScale=WH_Size;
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
	DS9_WormHoleEvil_LowerOb.bhidden	= True;						
	DS9_WormHoleEvil_UpperOb.bhidden	= True;						
	DS9_WormHoleEvil_CentralOb.bhidden	= True;						
	DS9_WormHoleEvil_PetalsOb.bhidden	= True;						
	DS9_WormHoleEvil_OuterOb.bhidden	= True;	
	//SetTimer( 0.01, false );
	TimerM=0.001;
	bAnim=true;
}

/*****************************************************************************
  FUNCTION:     Tick
*****************************************************************************/
function Tick(float DeltaTime)
{
	local pawn Ob;
	local vector DistSuck;
	local float SuckPowerl;
	local DS9_WormHoleEvil_DeathLocation DeathLocation;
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

			foreach RadiusActors(class'Pawn',Ob,SuckRadius)
			{			
				DistSuck = Location - Ob.Location;
				if(DistSuck Dot vector(Rotation) < 0){
					SuckPowerl = vsize(DistSuck);
					if(SuckPowerl < 30)
					{// beam out to death location
						foreach AllActors(class'DS9_WormHoleEvil_DeathLocation',DeathLocation)
						{
							if(DeathLocation != None)
							{
								ob.SetLocation(DeathLocation.location);
								ob.TakeDamage( 10000, None, Ob.Location , vect(0.0,0.0,0.0), 'DeathLocation' );
								Spawn(class'DS9_DisintigrationFX',ob);
							}
							else
							{
								//BroadCastMessage("No DS9_WormHoleEvil_DeathLocation in map");
							}
						}
					}
					else
					{ // do Sucking
						if(SuckPowerl!=0)
						{
							SuckPowerl =  SuckPower*(1-(SuckPowerl/SuckRadius));
						}
						else
						{
							SuckPowerl = 0;
						}
						Ob.Velocity += Normal(DistSuck)*SuckPowerl ;
						//broadCastMessage(SuckPowerl);
					}
				}
			}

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
	//broadcastmessage("DS9_WormHoleEvil timer");
	switch(steps)
	{
		case 0:
			//broadcastmessage("Flash");
			Spawn(class'DS9_WormHoleEvil_Flash',self,,location);
			SoundRadius=200;
			SoundVolume=0;
			SoundPitch=64;
			// MDM - Removed - bad sounds from pitch -needs to be fixed.
			// AmbientSound=Sound'Ore_energy';			
			PlaySound( sound'ore_ring1', SLOT_NONE, 500.0, false, 20000 , 0.75 + FRand() * 0.25 );
			//PlaySound( sound'vorta_blast', SLOT_NONE, 500.0, false, 20000 , 0.75 + FRand() * 0.25 );
			steps++;
			//SetTimer( 0.3, false );	
			TimerM=0.3;
			break;
		case 1:
			//broadcastmessage("openning");			
			DS9_WormHoleEvil_UpperOb.gotoState('openwh');			
			DS9_WormHoleEvil_LowerOb.gotoState('openwh');
			DS9_WormHoleEvil_CentralOb.gotoState('openwh');			
			DS9_WormHoleEvil_PetalsOb.gotoState('openwh');		
			DS9_WormHoleEvil_OuterOb.gotoState('openwh');
			steps++;
			//SetTimer( 1.0 / OpenRate, false );	
			TimerM=1.0 / OpenRate;
			break;		
		case 2:
			//broadcastmessage("Spinning");
			DS9_WormHoleEvil_ParticleSuckOb = Spawn(class'DS9_WormHoleEvil_ParticleSuck',self,,location,Rotation );
			
			DS9_WormHoleEvil_LowerOb.gotoState('Spinwh');
			DS9_WormHoleEvil_UpperOb.gotoState('Spinwh');
			DS9_WormHoleEvil_CentralOb.gotoState('Spinwh');
			DS9_WormHoleEvil_PetalsOb.gotoState('Spinwh');
			DS9_WormHoleEvil_OuterOb.gotoState('Spinwh');
			steps++;
			//SetTimer( SpinTime / SpinRate, false );	
			TimerM=SpinTime / SpinRate;
			break;
		case 3:
			//broadcastmessage("Closing");
			DS9_WormHoleEvil_ParticleSuckOb.Kill();
			DS9_WormHoleEvil_ParticleSuckOb.Destroy();
			DS9_WormHoleEvil_LowerOb.gotoState('closewh');
			DS9_WormHoleEvil_UpperOb.gotoState('closewh');
			DS9_WormHoleEvil_CentralOb.gotoState('closewh');
			DS9_WormHoleEvil_PetalsOb.gotoState('closewh');
			DS9_WormHoleEvil_OuterOb.gotoState('closewh');
			steps++;
			//SetTimer( 0.1 / CloseRate, false );	
			TimerM=0.1 / CloseRate;
			break;
		case 4:			
			//broadcastmessage("Hide");			
			AmbientSound=None;
			PlaySound( sound'ore_ring1', SLOT_NONE, 500.0, false, 20000 , 0.75 + FRand() * 0.25 );
			PlaySound( sound'ore_rock_zap_3', SLOT_NONE, 500.0, false, 20000 , 0.75 + FRand() * 0.25 );
			Spawn(class'DS9_WormHoleEvil_Flash',self,,location);
			DS9_WormHoleEvil_LowerOb.bhidden = True;						
			DS9_WormHoleEvil_UpperOb.bhidden = True;						
			DS9_WormHoleEvil_CentralOb.bhidden = True;						
			DS9_WormHoleEvil_PetalsOb.bhidden = True;						
			DS9_WormHoleEvil_OuterOb.bhidden = True;						
			steps++;
			bAnim=false;
			break;			
	}
	
}

//
// defaults
//
