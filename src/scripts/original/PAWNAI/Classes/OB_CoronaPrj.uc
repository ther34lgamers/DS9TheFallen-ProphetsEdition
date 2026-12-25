/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         OB_CoronaPrj
*
*  Author        Paul IM
*********************************************************************************/
class OB_CoronaPrj expands DS9_Projectile;

//#exec OBJ LOAD FILE=..\textures\DS9_ObanakFx.utx

var vector  startLoc,startPath,endLoc;
var float   TimePassed;

var OB_CoronaTail tailMaster;

var float Momentum;
var float DamagePoints;
var bool hitPlayer;

var float TrackingPower;
var bool  bHoming;
var float StopHomingDis;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
*****************************************************************************/
simulated function PostBeginPlay()
{	
	local CTVE_MultiMesh MMnew;
	local int i;

	Velocity = Speed * vector(Rotation);

	tailMaster = Spawn(class 'OB_CoronaTail', self, , Location );
	
	for(i=0;i<5;i++)
	{		
		MMnew = tailMaster.NewMultiMesh();		
		MMnew.Location = location;	
		MMnew.ScaleGlow = float(i)*0.15;		
		MMnew.DrawScale = float(5-i)*0.15;	
	}
	SetTimer(0.1,True);
	
}
/*****************************************************************************
  FUNCTION:     timer
*****************************************************************************/
function timer()
{
	local CTVE_MultiMesh MM;
	local vector tmpLocation,tmpLocation2;
	
	//broadcastMessage("t");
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

/*****************************************************************************
  FUNCTION:     Tick
*****************************************************************************/
function Tick(float DeltaTime)
{
	local float dist;
	local float time;
	dist = vsize( Level.Player.Location - Location );

	if( dist > StopHomingDis && bHoming && CTVE_Hud( Level.Player.myHud ).bLetterBox == false ) 
	{
//		velocity = Normal(Level.player.location - location) * TrackingPower ;	

		// michel - 
		time = dist / speed;
		velocity += Normal( Level.Player.Location + Level.Player.Velocity * time - Location ) * TrackingPower;
		Velocity *= Speed / VSize( Velocity );
	}
	else
	{
		bHoming=false;
	}


	//local CTVE_MultiMesh MM;						// muti mesh stuff
	//local vector newLocation;	
	
	/*
	//DrawScale += DeltaTime*0.2 ;
	//ScaleGlow = 1.0 - DrawScale;

	TimePassed+=DeltaTime*2;
	
	if(TimePassed > 1.0)
	{						
		SetLocation(endLoc);
		Explode(endLoc,Normal(startPath-endLoc));				
	}
	else
	{

		newLocation = startLoc * (1-TimePassed) * (1-TimePassed)   +   
					startPath * 2 * TimePassed * (1-TimePassed) +  
					endLoc * TimePassed * TimePassed;
		SetLocation(newLocation);			
	};
	
	//Spawn(class 'OB_CoronaTail2', self, , location ,Rotation);*/
}

/*****************************************************************************
  FUNCTION:     ProcessTouch

*****************************************************************************/
simulated function ProcessTouch(Actor Other, Vector HitLocation)
{
    HitActor = Other;
    Explode(HitLocation,Normal(HitLocation-Other.Location));
}

/*****************************************************************************
  FUNCTION:     Explode

*****************************************************************************/
simulated function Explode(vector HitLocation, vector HitNormal)
{
	local OB_Explosion ad;
	
	
	tailMaster.Destroy();
	ad = Spawn(class'OB_Explosion',self,,Hitlocation,rotator(HitNormal));	
	Spawn(class'OB_ScreenShake',self,,Hitlocation,rotator(HitNormal));	
	if(Pawn(HitActor)!=None)
		Pawn(HitActor).TakeDamage( DamagePoints, None, Level.Player.Location, Normal(Level.Player.location - location) * Momentum, 'OB_Alt' );
    Destroy();
}

//	
//
// defaults
//

