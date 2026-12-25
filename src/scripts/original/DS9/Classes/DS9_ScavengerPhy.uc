/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_ScavengerPhy
*
*  Author		 Paul Im
*
*  Date          99-10-08
*
*  Portability   Platform dependent (unreal)
*
*  Description   
*
*********************************************************************************/

class DS9_ScavengerPhy expands Decoration;

/***************************
**** Editable Variables ****
****************************/

var()	float	Bounciness;			// how much we bounce around, irrelevant if bExplodeOnImpact

var()   float   zapRate;
var()   float   zapRateAcc;



var float rotatonDirection;

var float timerRotationItPaul;
var float rateRotationItPaul;
var bool  stopRotationItPaul;
var rotator RotationRateRotationItPaul;
var rotator FinialRateRotationItPaul;
var vector FallUp,FallDown;
var rotator FallUpR,FallDownL;
var bool bMakeGriSpark;
var bool bKillself;
var bool bTumbleStartRotation; // start rotation soon as it goes in to Tumble state

var float SparkTimer ;
var float SparkTime ;
var float SparkTimeRate;
var float SparkTimeLandedRate;
var class<Actor> SparkClass;

var float MinRotation;

function SparkOut()
{
	BroadCastMessage("Spark not set Fix Me");
}

function RotationItPaul( rotator start, rotator end, float rate)
{
	RotationRateRotationItPaul.yaw	= (end.yaw - start.yaw)/rate;
	RotationRateRotationItPaul.pitch	= (end.pitch - start.pitch)/rate;
	RotationRateRotationItPaul.roll	= (end.roll - start.roll)/rate;
	timerRotationItPaul	= 0;
	rateRotationItPaul	= rate;
	stopRotationItPaul = true;
	FinialRateRotationItPaul = end;
}

function tickcallRotationItPaul(float DeltaTime)
{
	local rotator tempv;

	timerRotationItPaul+=DeltaTime;
	if(stopRotationItPaul == true)
	{
		if(timerRotationItPaul >= rateRotationItPaul )
		{	//set rotation off
			RotationRate.yaw	= 0;
			RotationRate.pitch	= 0;
			RotationRate.roll	= 0;
			stopRotationItPaul = false;	
			//setRotation( FinialRateRotationItPaul);	
		}
		else
		{
			tempv.yaw	  =	RotationRateRotationItPaul.yaw	 * DeltaTime  + Rotation.yaw  ;	  
			tempv.pitch   = RotationRateRotationItPaul.pitch * DeltaTime  + Rotation.pitch;
			tempv.roll	  = RotationRateRotationItPaul.roll	 * DeltaTime  +	Rotation.roll ;	
			setRotation (tempv);
 		}
	}
}

function tickcallRotationItPaulKeepGoing(float DeltaTime)
{
	local rotator tempv;

	timerRotationItPaul+=DeltaTime;

			tempv.yaw	  =	RotationRateRotationItPaul.yaw	 * DeltaTime  + Rotation.yaw  ;	  
			tempv.pitch   = RotationRateRotationItPaul.pitch * DeltaTime  + Rotation.pitch;
			tempv.roll	  = RotationRateRotationItPaul.roll	 * DeltaTime  +	Rotation.roll ;	
			setRotation (tempv);
}

function SetRandRotaionPaul()
{
		local float rater;	
		local vector tempv;

		rater = MinRotation + Frand();

		tempv.x = (Frand()+rotatonDirection);
		tempv.y = (Frand()+rotatonDirection);
		tempv.z = (Frand()+rotatonDirection);

		RotationItPaul(Rotation,rotator(tempv),rater);
}


function TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation, Vector momentum, name damageType)
{

	local float rater;			
	local vector tempv;

	//broadcastMessage("boom");
	if(bTumbleStartRotation)
	{
		rater = MinRotation + Frand();

		tempv.x = (Frand()+rotatonDirection);
		tempv.y = (Frand()+rotatonDirection);
		tempv.z = (Frand()+rotatonDirection);

		RotationItPaul(Rotation,rotator(tempv),rater);	
	}

	Velocity = momentum + vect(0.0,0.0,1.0)*vsize(momentum);
	gotostate('Tumbling');
}

auto state installed
{
	function Touch( Actor Other )
	{
	}
	function tick(float Deltatime)
	{
	}
	function TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation, Vector momentum, name damageType)
	{
	}
}

state still
{
	function BeginState()
	{
		if(bKillself)
			SetTimer(5.0,false);		
	}
	function Timer()
	{
		local DS9_DisintigrationFX Ob;
		Ob =spawn(class'DS9_GriDisinitFxWSound',self,,);		
	}
	function Touch( Actor Other )
	{
	}
	function tick(float Deltatime)
	{
	}	
}
/*****************************************************************************
  STATE:        AtRest
  DESCRIPTION:
*****************************************************************************/
state AtRest
{

	Function Touch( Actor Other )
	{
	}

	function BeginState()
	{			
		local vector VDistup;
		local vector VDistDown;
		local rotator tempv;
		if(Frand()>0.5)
		{
			rotatonDirection =-1.0;
		}
		else
		{
			rotatonDirection =+1.0;
		}
		
		VDistUp = vector(Rotation) - FallUp;
		VDistDown = vector(Rotation )- FallDown;

	

		if(vsize(VDistUp) >= vsize(VDistDown))
		{
			//do down	
			tempv.yaw=Rotation.yaw;
			tempv.pitch=rotator(FallDown).pitch;
			tempv.roll=rotator(FallDown).roll;
			//tempv = rotator(FallDown + vector(Rotation)/2);
			//tempv = rotator(FallDown );
			RotationItPaul(Rotation,tempv,rateRotationItPaul/2);

		}
		else
		{
			//do up
			tempv.yaw=Rotation.yaw;
			tempv.pitch=rotator(FallUp).pitch;
			tempv.roll=rotator(FallUp).roll;
			//tempv = rotator(FallUp + vector(Rotation)/2);
			//tempv = rotator(FallUp );
			RotationItPaul(Rotation,tempv,rateRotationItPaul/2);
		}	
		
		SetTimer(5.0,false);		
	}
	
	function Timer()
	{
		GotoState('still');
	}

	function tick(float Deltatime)
	{
		tickcallRotationItPaul(Deltatime);
	}
	

	begin:
		SetPhysics( PHYS_Falling );
		bBounce = false;
}

/*****************************************************************************
  STATE:        Tumbling
  DESCRIPTION:
*****************************************************************************/
state Tumbling
{
	simulated function HitWall (vector HitNormal, actor HitWall)
	{
		local float Speed;
		local float rater;		
		local vector tempv;

		rater = MinRotation + Frand();

		tempv.x = (Frand()+rotatonDirection);
		tempv.y = (Frand()+rotatonDirection);
		tempv.z = (Frand()+rotatonDirection);

		RotationItPaul(Rotation,rotator(tempv),rater);


		
		Velocity = 2*Bounciness*(( Velocity dot HitNormal ) * HitNormal * (-2.0) + Velocity);   // Reflect off Wall w/damping
		Speed = VSize(Velocity);

		if(bMakeGriSpark)
		{
			SparkOut();		
		}
	}

	simulated function Landed ( vector HitNormal )
	{
		local float Speed;
		local float rater;			
		local vector tempv;

		rater = MinRotation + Frand();

		tempv.x = (Frand()+rotatonDirection);
		tempv.y = (Frand()+rotatonDirection);
		tempv.z = (Frand()+rotatonDirection);

		RotationItPaul(Rotation,rotator(tempv),rater);	

		Speed = VSize( Velocity );

		Velocity = Bounciness*(( Velocity dot HitNormal ) * HitNormal * (-2.0) + Velocity);   // Reflect off Wall w/damping
		SetPhysics( PHYS_Particle ); // if we keep PHYS_Falling we lose velocity, why ... why ... why ...
										// tick will fix it on next round
		if(vsize(Velocity)<30)
		{
			GotoState( 'AtRest' );
		}
		if ( (Speed < 10 ) && (HitNormal.Z > 0.7) )
		{			
			GotoState( 'AtRest' );
		}
		if(bMakeGriSpark )
		{			
			SparkTime = SparkTime * SparkTimeLandedRate;				
		}
	}			

	function Tick( float deltaTime )
	{	

		if( Physics == PHYS_Particle )
			SetPhysics( PHYS_Falling ); // hack around funny reponse to landed in falling state
		tickcallRotationItPaulKeepGoing(Deltatime);
		if(bMakeGriSpark )
		{
			SparkTimer -= DeltaTime;
			if(SparkTimer < 0)
			{
				SparkTime = SparkTime * SparkTimeRate;
				SparkTimer = SparkTime;
				SparkOut();		
			}
		}
	}

	simulated singular function ZoneChange( ZoneInfo NewZone )
	{
		if ( NewZone.bWaterZone )
		{
			Velocity = 0.2 * Velocity;			
		}
	}

	function Timer()
	{
		GotoState( 'AtRest' );
	}

	simulated function BeginState()
	{	
		

		SetPhysics( PHYS_Falling );		
		SetTimer(3.0,false);
		SparkTimer = SparkTime;
		
	}
}

function bool CanIShutYouDown()
{
	if(bKillself==true)
	{
		destroy();
		return false;
	}
	return true;
}

/*****************************************************************************
  FUNCTION:     DefaultProperties
  DESCRIPTION:
*****************************************************************************/
