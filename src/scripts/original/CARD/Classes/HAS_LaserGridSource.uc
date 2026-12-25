/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         HAS_LaserGridSource
*
*  Author        Paul Im
*
*  Date          00-3-5
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
/*********************************************************************************
 H O W   T O :

1.  put LaserGridNodes
		- where you want the web to be spwan out from
		- put more then one
		- Make Node Point away from the wall.
2.	put LaserGridScorce 
		set Collition area 
			- if the actor is in this area laser will be active
		set IncludeArea  
			- node in the area will be made in to web nodes

*********************************************************************************/
class HAS_LaserGridSource extends Decoration;

#exec TEXTURE IMPORT NAME=HAS_LaserGridSourceT FILE=Textures\DS9_SparkSource.pcx 

/*************
  Editable
**************/

var() float IncludeArea;			// all nodes in this range are used
var() float OffFadeRateBeam;
var() float OffFadeRateCorona;
var() float WindowPeriod;
var() float PulseRate;
var() float PulseGlowRageB;
var() float PulseScaleRageB;
var() float PulseGlowRageC;
var() float PulseScaleRageC;
var() bool	bAutoBackOn;



/*************
	Sounds
*************/

#exec OBJ LOAD FILE=..\sounds\ds9AmbIndus.uax

#exec OBJ LOAD FILE=..\sounds\electricsfx.uax

#exec OBJ LOAD FILE=..\sounds\DS9_Defiant.uax

var sound SparkSound[10];

// loaded from ds9
// #exec AUDIO IMPORT NAME=DS9_SparkBreak01 FILE=sounds\breaker_1.wav
// #exec AUDIO IMPORT NAME=DS9_SparkBreak02 FILE=sounds\breaker_2.wav
// #exec AUDIO IMPORT NAME=DS9_SparkBreak03 FILE=sounds\breaker_3.wav

var sound SparkBreak[3];

/****************
	Internal
*****************/
var  bool					PlayerUsed;
var  HAS_LaserGridWeb		GridMaster;		// multi mesh stuff
var  HAS_LaserGridCorona	NodeMaster;		// multi mesh stuff

const MaxNode = 32;					// used to add nodes and create beam
var  Has_LaserGridNode Nodes[32];	// were the nodes go.

var  int NumNode;			// number of node added			

var  int ActorIn;			// how many actors in the touch zone

var	 bool StartBool;		// used to do every other trace on the bean
var  bool TraceSelect;


var   float NormalGlow;				// what the normal glow is
var   float MaxGlow	;				// what the MAX glow is when player is hit
var   float MinGlow	;				// when it goes off glow is

var  float FlashFactor;				// How much it should flash up to

var	 float PushBackV;				// how much Pawn get pushed back when it

var float CoronaNormalGlow;		// End cap Corona glow

var  float Flashoff;				// interal use for off state
var  int PowerOffByNpc;
var  float WindowPeriodTimer;
var  float PulseTimer;
var  float CoronaDrawScale;
var  float BeamDrawScale;
var  HAS_LaserGridImpactParticle2 smokeMater;




/*****************************************************************************
  FUNCTION:     PostBeginPlay
*****************************************************************************/
function PostBeginPlay()
{												
	GridMaster = Spawn(class 'HAS_LaserGridWeb',    self, , Location );
	NodeMaster = Spawn(class 'HAS_LaserGridCorona', self, , Location );
	smokeMater = Spawn(class 'HAS_LaserGridImpactParticle2', self, , Location );
	smokeMater.drawScale = 0.0001;
												
	FindLaserGridNodes();
	CreateLasers();	
}

/*****************************************************************************
  FUNCTION:     FindLaserGridNodes
*****************************************************************************/
function FindLaserGridNodes()
{
	local HAS_LaserGridNode A;	
	local vector ab,bb;
	local CTVE_MultiMesh MMnew;
	
	ForEach RadiusActors( class 'HAS_LaserGridNode', A, IncludeArea )
	{
		MMnew = NodeMaster.NewMultiMesh();			
		MMnew.Location= A.location;
		MMnew.colorFilter.y = 0.5;
		MMnew.colorFilter.z = 0.5;
		MMnew.ScaleGlow = CoronaNormalGlow;
		

		if( A.SingleMode == False )
		{	
			if( NumNode < MaxNode )
			{
				Nodes[NumNode]=A;
				NumNode++;					
			}
			else
				//BroadCastMessage( "Too many Laser Gride Node." );				
		}
	}
}

/*****************************************************************************
  FUNCTION:     CreateLasers
*****************************************************************************/
function CreateLasers()					// create the Beams and color...and Destroy nodes
{
	local int i,j,k;
	local CTVE_MultiMesh MMnew;
	local HAS_LaserGridNode A, B;	

	for(i=0;i<NumNode;i++)
	{
		for(j=k;j<NumNode;j++)
		{
			if(i!=j) // don't want to connect to self
			{
				if( (vector(Nodes[j].Rotation) dot vector(Nodes[i].Rotation))<0.3 )
				{				

					MMnew = GridMaster.NewMultiMesh();			
					MMnew.Location= Nodes[i].Location;
					MMnew.Rotation=Rotator(Nodes[j].Location-Nodes[i].Location);								
					MMnew.AxisScale.X = vsize(Nodes[j].Location - Nodes[i].Location)/128;										
					MMnew.colorFilter.y = 0.5;
					MMnew.colorFilter.z = 0.5;
					MMnew.AxisScale.y = BeamDrawScale;
					MMnew.AxisScale.z = BeamDrawScale;
					MMnew.ScaleGlow = NormalGlow;
					
				}
			}
		}
		k++;
	}

	for( i = 0; i < NumNode; ++i )
		Nodes[i].Destroy();

	ForEach RadiusActors( class 'HAS_LaserGridNode', A, IncludeArea )
	{
		if( A.SingleMode && A.bDeleteMe == False )
		{
			ForEach RadiusActors( class 'HAS_LaserGridNode', B, IncludeArea )
			{
				if( B.SingleMode && B.bDeleteMe == False )
				{
					if( A.Tag == B.Tag && A != B )
					{					
						MMnew = GridMaster.NewMultiMesh();			
						MMnew.Location= A.Location;
						MMnew.Rotation=Rotator(B.Location-A.Location);								
						MMnew.AxisScale.X = vsize(B.Location - A.Location)/128;										
						MMnew.colorFilter.y = 0.5;
						MMnew.colorFilter.z = 0.5;
						MMnew.AxisScale.y = BeamDrawScale;
						MMnew.AxisScale.z = BeamDrawScale;
						MMnew.ScaleGlow = NormalGlow;
						
						
						A.Destroy();		
						B.Destroy();		
					}																					
				}
			}
		}
	}

	/*ForEach RadiusActors( class 'HAS_LaserGridNode', A, IncludeArea )
	{
		if(A.bNoDelete == true )
		{
			log(">>>>>>>>>>>>>>>>>>>>>>>bNoDelete is ture");
		}else{
			log(">>>>>>>>>>>>>>>>>>>>>>>bNoDelete is false");
		}
		if(A.bDeleteMe == False )
		{
			log(">>>>>>>>>>>>>>>>>>>>>>>>>>>>>bDeleteMe is still false");
		}else{
			log(">>>>>>>>>>>>>>>>>>>>>>>>>>>>>bDeleteMe is still ture");
			
		}
	}*/


}

/*****************************************************************************
  FUNCTION:     PlaySparkSound  
*****************************************************************************/
function PlaySparkSound()
{
	PlaySound( SparkSound[ Rand( ArrayCount(SparkSound) ) ], Slot_None, 1.0, false,  , 0.97 + FRand() * 0.75 );

	if( FRand() < 0.25 )
		PlaySound( SparkBreak[ Rand( ArrayCount(SparkBreak) ) ], Slot_None, 1.0, false,  , 0.97 + FRand() * 0.75 );
}


/*****************************************************************************
  FUNCTION:     Tick
*****************************************************************************/
function Tick(float DeltaTime)
{
	local CTVE_MultiMesh MM;						// muti mesh stuff
	local Vector HitLocation, HitNormal, OtherHit;	// finding hits
	local Vector End, Start, ax;					// where to trace
	local actor HitActor;							// who?
	local bool quakedone;							// shake player once
	local CTV_Earthquake quake;			
	local Bool IsAllDead;							// check if all dead
	local Pawn ap;
	local CTVE_MultiMesh tempmm;
	local int i;

	if(ActorIn>0)														// anyOne here?
	{
		MM = GridMaster.MultiMesh.GetFirst();
		StartBool = !StartBool;
		TraceSelect=StartBool;
		QuakeDone = false;
		while(MM != None)
		{
			TraceSelect=!TraceSelect;
			if(TraceSelect)
			{															//set up trace
				ax = Vector(MM.Rotation);
				Start = mm.location;
				End	  = mm.location + ax*(128*MM.axisScale.x);
				HitActor = Trace( HitLocation, HitNormal, End, Start, TRUE );		
						
				if( HitActor != None && HitActor.isa('Pawn'))								// do hit stuff
				{														// get mid of hit pawn
											
						HitActor = Trace( OtherHit, HitNormal, Start, End, TRUE);		
						if( HitActor != None && HitActor != none ){
							HitLocation = (HitLocation + OtherHit) * 0.5;
						}
						if(HitActor != None )
						{					
							if( HitActor == Level.Player ){					//Isplayer shake
								if(Level.Player.health > 0){				//if dead don't
									if(!QuakeDone){
										QuakeDone = true;
										quake = Spawn( class'CTV_Earthquake', self,, Location, );
										quake.Duration = 0.3;
										quake.Radius = 3000;
										quake.Magnitude = 1.0;
									}
									//broadCastmessage("blow away");
									HitActor.TakeDamage(30,							//give it good wack		
										None,
										HitLocation,
										-(Normal(HitActor.Velocity)*PushBackV),'LaserGridWeb'
										);
									PlaySparkSound();
									Spawn(class'HAS_LaserGridImpactParticle1',self, , HitLocation);		
									//Spawn(class'HAS_LaserGridImpactParticle2',self, , HitLocation);										
									for(i=0;i<3;i++)
									{
										tempmm = smokeMater.NewMultiMesh();
										tempmm.location = HitLocation + vRand()*9;
										tempmm.lifespan = 0.7;
										tempmm.DrawScale = 0.5 + Frand()*0.5;
									}
									Spawn(class'HAS_LaserGridImpactParticle3',self, , HitLocation);								
								}
								GotoState('FlashGrid');							//get flashy state
							}else{								
								PowerOffByNpc ++;
								GotoState('OffState');										
							}
						}						
				}
							
			}
			//
			// move to the next multimesh element
			//	
			MM.ScaleGlow = NormalGlow;			
			MM = GridMaster.MultiMesh.GetNext();
		}

		IsAllDead=True;											// if all is dead touching then no trace needed
		ForEach TouchingActors(class 'Pawn',ap)
		{				
			If (ap.Health > 0)
			{
				IsAllDead =False;
			}
		}
		If (IsAllDead)
		{
			ActorIn = 0;
		}
	}	
		PulseTimer += DeltaTime * PulseRate;		
		MM = NodeMaster.MultiMesh.GetFirst();			
		while(MM != None)
		{		
		    MM.ScaleGlow   = CoronaNormalGlow + sin(PulseTimer)*PulseGlowRageC;
			MM.DrawScale   = CoronaDrawScale + sin(PulseTimer)*PulseScaleRageC;					
			
			MM = NodeMaster.MultiMesh.GetNext();
		}

		MM = GridMaster.MultiMesh.GetFirst();		
		while(MM != None)
		{		
		    MM.ScaleGlow   =  NormalGlow + sin(PulseTimer)*PulseGlowRageB;
			MM.AxisScale.y =  BeamDrawScale + sin(PulseTimer)*PulseScaleRageB;
			MM.AxisScale.z =  BeamDrawScale + sin(PulseTimer)*PulseScaleRageB;			
						
			MM = GridMaster.MultiMesh.GetNext();
		}

}

/*****************************************************************************
  FUNCTION:     Touch
*****************************************************************************/
function Touch( Actor Other )
{
	if(Other.isa('Pawn'))
	{
		ActorIn ++;		
	}
}

/*****************************************************************************
  FUNCTION:     UnTouch
*****************************************************************************/
function UnTouch( Actor Other )
{		
	if(Other.isa('Pawn'))
	{
		ActorIn --;
		if(ActorIn < 0 )
		{
			ActorIn = 0;
		}
	}
}

/*****************************************************************************
  FUNCTION:     Trigger
*****************************************************************************/
function Trigger( actor Other, pawn EventInstigator )
{
	PlayerUsed=true;
	GoToState('OffState');
}

/*****************************************************************************
  STATE:        O f f S t a t e
  DESCRIPTION:  
  REVISIONS:    00-3-07  Paul -started-
*****************************************************************************/
state OffState
{
	Function BeginState()
	{	
		local HAS_LaserGridBlocker A;

		PlaySound( sound'DS9_Defiant.Energy.turbo_pwr1', Slot_None ); // mdm
		AmbientSound = None;
		WindowPeriodTimer = 0;
		FlashOff = CoronaNormalGlow;
		
		if(PlayerUsed == true)
		{
			//broadCastMessage("timer set");
			if(bAutoBackOn)
				SetTimer(5.0,false);
			PlayerUsed=false;
		}
		ForEach RadiusActors( class 'HAS_LaserGridBlocker', A, IncludeArea )
		{
			A.bBlockPlayers=false;		
			//broadcastmessage("blocker off");
		}
	}
/*****************************************************************************
  FUNCTION:      Timer
*****************************************************************************/
	function Timer()
	{
		PlaySound( sound'DS9_Defiant.Energy.turbo_pwr2', Slot_None ); // mdm

		PowerOnLG();
	}
/*****************************************************************************
  FUNCTION:      Touch
*****************************************************************************/
	function Touch( Actor Other )
	{		
		if(Other.isa('Pawn'))
		{
			ActorIn ++;
		}
	}

/*****************************************************************************
  FUNCTION:     UnTouch
*****************************************************************************/
	function UnTouch( Actor Other )
	{	
		
		if(Other.isa('Pawn'))
		{
			ActorIn --;
			if(ActorIn < 0 )
			{
				ActorIn = 0;
			}			
		}
	}
/*****************************************************************************
  FUNCTION:     Tick
*****************************************************************************/

	Function Tick(float DeltaTime)
	{
		local CTVE_MultiMesh MM;						// muti mesh stuff	
		
		
		
		if(GridMaster.bhidden == False)					// beam off first
		{
			MM = GridMaster.MultiMesh.GetFirst();	
			while(MM != None)
			{			
			
				MM.ScaleGlow -= DeltaTime * OffFadeRateBeam;			
				if(MM.ScaleGlow <= 0)
				{
					GridMaster.bhidden = True;
					
				}
				//
				// move to the next multimesh element
				//	
				MM = GridMaster.MultiMesh.GetNext();
			}
		}
		if(NodeMaster.bhidden == False && GridMaster.bhidden == True)	// Corona flashs and off
		{
			MM = NodeMaster.MultiMesh.GetFirst();	
			while(MM != None)
			{			
				
				FlashOff -= DeltaTime * OffFadeRateCorona;			
				MM.ScaleGlow = FlashOff * FRand();
				if(FlashOff <= 0)
				{				
					NodeMaster.bhidden = True;
				}
				//
				// move to the next multimesh element
				//	
				MM = NodeMaster.MultiMesh.GetNext();
			}
		}

		if(PowerOffByNpc!=0)
		{
			WindowPeriodTimer += DeltaTime;
		
			if( WindowPeriod <= WindowPeriodTimer)
			{
				if(!TracePath())
				{
					PowerOnLG();		
					PowerOffByNpc=0;
				}
			}
		}

	}
/*****************************************************************************
  FUNCTION:     TracePath
*****************************************************************************/
Function Bool TracePath()
{	local CTVE_MultiMesh MM;						// muti mesh stuff	
	local Vector HitLocation, HitNormal, OtherHit;	// finding hits
	local Vector End, Start, ax;					// where to trace
	local actor HitActor;							// who?	
		
	


	//BroadCastMessage( "in tracePath" );				
	MM = GridMaster.MultiMesh.GetFirst();	
	while(MM != None)
	{			
		ax = Vector(MM.Rotation);
		Start = mm.location;
		End	  = mm.location + ax*(128*MM.axisScale.x);
		HitActor = Trace( HitLocation, HitNormal, End, Start, TRUE );		
		
					
		if( HitActor != None && HitActor.isa('Pawn') && HitActor != level.player)	
		{
			Return True;
		}			
		MM = GridMaster.MultiMesh.GetNext();
	}
	Return False;

}

/*****************************************************************************
  FUNCTION:     Trigger
*****************************************************************************/
	Function Trigger( actor Other, pawn EventInstigator )
	{
		PowerOnLG();
	}
/*****************************************************************************
  FUNCTION:     PowerOnLG
*****************************************************************************/
	Function PowerOnLG()
	{
		local CTVE_MultiMesh MM;						// muti mesh stuff
		local HAS_LaserGridBlocker A;
	

	
		MM = GridMaster.MultiMesh.GetFirst();			// beam on
		while(MM != None)
		{			
			//
			// move to the next multimesh element
			//	
			MM.ScaleGlow = NormalGlow;	
			MM = GridMaster.MultiMesh.GetNext();
		}
		
		MM = NodeMaster.MultiMesh.GetFirst();			// corona on
		while(MM != None)
		{			
			//
			// move to the next multimesh element
			//	
			MM.ScaleGlow = CoronaNormalGlow;	
			MM = NodeMaster.MultiMesh.GetNext();
		}

		GridMaster.bhidden = False;
		NodeMaster.bhidden = False;
		AmbientSound = sound'ordrn_lp2';
		ForEach RadiusActors( class 'HAS_LaserGridBlocker', A, IncludeArea )
		{
			A.bBlockPlayers=true;	
			
		}
		GoToState('');
	}
}

/*****************************************************************************
  STATE:         F l a s h G r i d  
  DESCRIPTION:  
  REVISIONS:    00-3-07  Paul -started-
*****************************************************************************/
state FlashGrid
{
	Function BeginState()
	{	
		FlashFactor = 1.0;
	}

	Function Tick(float DeltaTime)
	{
		local CTVE_MultiMesh MM;						// muti mesh stuff	
		local Vector HitLocation, HitNormal,OtherHit;	// finding hits
		local Vector End, Start, ax;					// where to trace
		local actor HitActor;							// who?		
		local CTVE_MultiMesh tempmm;
		local int i;

		if(ActorIn!=0)											// Anyone here
		{
			
			StartBool = !StartBool;
			TraceSelect=StartBool;
			MM = GridMaster.MultiMesh.GetFirst();
			while(MM != None)
			{													// Glow setting

				MM.ScaleGlow = (FRand() * (1.5 - NormalGlow) * FlashFactor) + NormalGlow;

															
				TraceSelect=!TraceSelect;						// do every other
				if(TraceSelect)
				{												// trace Lasers
					ax = Vector(MM.Rotation);
					Start = mm.location;
					End	  = mm.location + ax*(128*MM.axisScale.x);
					HitActor = Trace( HitLocation, HitNormal, End, Start, TRUE );	
									
					if(HitActor != None && HitActor.isa('Pawn'))					// hit dos	
					{											// get mid of hit pawn								
							HitActor = Trace( OtherHit, HitNormal, Start, End, TRUE);
							if( HitActor != none ){
								HitLocation = (HitLocation + OtherHit) * 0.5;
							}						
							
							if( HitActor != None && HitActor == Level.Player ){		// is player
								if(Level.Player.health > 0){	// if player is not dead
									//broadCastmessage("blow away flash");
									HitActor.TakeDamage(30,							//give it good wack		
										None,
										HitLocation,
										vect(0.0,0.0,0.0),'LaserGridWeb'
										);
									PlaySparkSound();
									Spawn(class'HAS_LaserGridImpactParticle1',self, , HitLocation);		
									//Spawn(class'HAS_LaserGridImpactParticle2',self, , HitLocation);	
									for(i=0;i<3;i++)
									{
										tempmm = smokeMater.NewMultiMesh();
										tempmm.location = HitLocation + vRand()*9;
										tempmm.lifespan = 0.7;
										tempmm.DrawScale = 0.5 + Frand()*0.5;
									}
									Spawn(class'HAS_LaserGridImpactParticle3',self, , HitLocation);								
								}
							}else{								// normal pawn stuff
									PowerOffByNpc ++;
									GotoState('OffState');							
							}						
							
					}					
				}

				//
				// move to the next multimesh element
				//				
				MM = GridMaster.MultiMesh.GetNext();				
			}															
			
		}	

		FlashFactor -= DeltaTime;								// time to go back to noraml State
		if(FlashFactor<=0.0)
		{
			gotoState('');
		}
	}

Begin:

}

