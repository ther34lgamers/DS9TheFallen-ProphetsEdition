/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         Ds9_FieryBanshee
*
*  Author        Paul Im
*********************************************************************************/
class Ds9_FieryBanshee expands DS9_Projectile;

//#exec OBJ LOAD FILE=textures\DS9_FireBanshee.utx

#exec MESH C3DIMPORT MESH=Ds9_FieryBanshee C3DFILE=MODELS\FrieBanchee.c3d

#exec OBJ LOAD FILE=Textures\DS9_FireBanshee.utx PACKAGE=DS9.DS9_FireBanshee

var vector  startLoc,startPath,endLoc;
var float   TimePassed;

var Ds9_FieryBansheeTail tailMaster;

var float Momentum;
var float DamagePoints;
var bool hitPlayer;
var vector StartLocation;
var vector finialDes;
var bool	IsActive;

var() float Radi;
var() float Height;
var() float TailUpdateRate;
var() float HangTime;
var() float IncludeArea;
var() float FirstFlyOutLength;
var() name	StartTarget;
var() name	EndTarget;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
*****************************************************************************/
simulated function PostBeginPlay()
{	
	local CTVE_MultiMesh MMnew;
	local int i;

	Velocity = vector(Rotation) * 10;

	tailMaster = Spawn(class 'Ds9_FieryBansheeTail', self, , Location );
	
	for(i=0;i<15;i++)
	{		
		MMnew = tailMaster.NewMultiMesh();		
		MMnew.Location = location;	
		MMnew.ScaleGlow = float(i)*0.1;		
		//MMnew.DrawScale = float(i)*0.01;	
	}

	SetTimer(TailUpdateRate,True);
	
	StartLocation = Location;	
	// Start bhidden
	bhidden=true;
	tailMaster.bhidden=true;
	multiskins[0]=texture'bansheebody';
	multiskins[1]=texture'bansheefront';

}

function MakeStartPath()
{	
		local vector newLoc;
		local Ds9_FieryBansheeTargets A;	
		//broadcastmessage("Findstart");
		ForEach RadiusActors( class 'Ds9_FieryBansheeTargets', A, IncludeArea )
		{											
			if (A.Tag == StartTarget)
			{
				//broadcastmessage("found");				
				newLoc = a.location;	
				//broadcastmessage(newLoc);
			}
		}	
		StartLocation = newLoc;
		TimePassed = 0.0;


		startLoc  = Location;
		startPath =	Location + Normal(Location - startPath)*(Radi/4);
		endLoc    = newLoc;
}

function MakePath()
{	
		local vector newLoc;
		local int count;
		//broadcastmessage("MakePath");
		count=0;
		do
		{
			count++;
			newLoc   = Normal(Vrand())*(Radi/3);
			newLoc.z = 0;
			newLoc   += Location;
			//broadCastMessage(vsize(StartLocation - newLoc));
		}
		Until( vsize(StartLocation - newLoc) < Radi || count < 20); 
		if(count == 20)
			newLoc = StartLocation;

		newLoc.z = StartLocation.z +  (Frand() * Height);

		startLoc  = Location;
		startPath =	Location + Normal(Location - startPath)*(Radi/4);
		endLoc    = newLoc;
}

function EndPath()
{	
		local vector newLoc;
		local Ds9_FieryBansheeTargets A;	
		//broadcastmessage("Findend");
		ForEach RadiusActors( class 'Ds9_FieryBansheeTargets', A, IncludeArea )
		{											
			if (A.Tag == EndTarget)
			{
				//broadcastmessage("found");				
				newLoc = a.location;	
				//broadcastmessage(newLoc);
			}
		}		
		StartLocation = newLoc;
		TimePassed = 0.0;

		

		startLoc  = Location;
		startPath =	Location + Normal(Location - vrand())*(Radi/4);
		endLoc    = newLoc;
}

/*****************************************************************************
  FUNCTION:     timer
*****************************************************************************/
function timer()
{
	local CTVE_MultiMesh MM;
	local vector tmpLocation,tmpLocation2;
	
	//broadcastMessage("t");
	if(bhidden==false)
	{
		MM = tailMaster.MultiMesh.GetFirst();

		tmplocation = location;
		while(MM != None)
		{
			tmplocation2 = MM.Location;
			MM.Location = tmpLocation;
			tmplocation = tmplocation2;
					
			MM = tailMaster.MultiMesh.GetNext();
		}	
	}
}


/*****************************************************************************
  FUNCTION:     Trigger
*****************************************************************************/
function Trigger( actor Other, pawn EventInstigator )
{ 	
	if(IsActive==false)
	{
		bhidden=false;
		tailMaster.bhidden=false;
		IsActive=true;
		MakeStartPath();
	}else{
		IsActive=false;
		EndPath();
		
	}
}

/*****************************************************************************
  FUNCTION:     Tick
*****************************************************************************/
function Tick(float DeltaTime)
{
	local CTVE_MultiMesh MM;						// muti mesh stuff
	local vector newLocation;	
	
	if(bhidden==false)
	{	
		//DrawScale += DeltaTime*0.2 ;
		//ScaleGlow = 1.0 - DrawScale;

		TimePassed+=DeltaTime/2;
		
		if(TimePassed > 1.0)
		{	
			//broadcastmessage("over 1sec");
			if(IsActive==true)
			{
				SetLocation(endLoc);		
				TimePassed=0;						
				MakePath();
			}else{
				//broadcastmessage("killing");
				destroy();
				tailMaster.destroy();
			}
			
		}else{
			newLocation = startLoc * (1-TimePassed) * (1-TimePassed)   +   
						startPath * 2 * TimePassed * (1-TimePassed) +  
						endLoc * TimePassed * TimePassed;
			SetRotation(rotator(newLocation - location));
			SetLocation(newLocation);			
		};			
		//Spawn(class 'Ds9_FieryBansheeTail2', self, , location ,Rotation);
	}
}

/*****************************************************************************
  FUNCTION:     ProcessTouch

*****************************************************************************/
simulated function ProcessTouch(Actor Other, Vector HitLocation)
{
   // HitActor = Other;
   // Explode(HitLocation,Normal(HitLocation-Other.Location));
}

/*****************************************************************************
  FUNCTION:     Explode

*****************************************************************************/
simulated function Explode(vector HitLocation, vector HitNormal)
{

}

//	
//
// defaults
//
