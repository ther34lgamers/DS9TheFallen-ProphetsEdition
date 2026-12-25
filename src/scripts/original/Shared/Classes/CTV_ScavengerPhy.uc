/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_ScavengerPhy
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

class CTV_ScavengerPhy expands Decoration;

/***************************
**** Editable Variables ****
****************************/

var()	float	Bounciness;			// how much we bounce around, irrelevant if bExplodeOnImpact
var()   float   FallCollisionRadius;
var()   float   FallCollisionHeight;
var()   float   zapRate;
var()   float   zapRateAcc;



var float rotatonDirection;

var float timerRotationItPaul;
var float rateRotationItPaul;
var bool  stopRotationItPaul;
var rotator RotationRateRotationItPaul;
var rotator FinialRateRotationItPaul;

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


/*****************************************************************************
  FUNCTION:		TakeDamage
  DESCRIPTION:	Bug becomes hostile
  REVISIONS:    99-10-04 Michel  -started-
*****************************************************************************/
function TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation,
                                        Vector momentum, name damageType)
{
	
	
	if( instigatedBy == Self )
		return;

//	Super.TakeDamage( NDamage, instigatedBy, hitLocation, momentum, damageType );

	Velocity = momentum / mass;
	Velocity = Velocity*9;
	Velocity.z = 600;
	
	
	GotoState( 'Tumbling' );
}



/*****************************************************************************
  STATE:        AtRest
  DESCRIPTION:
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
state AtRest
{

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
		SetCollisionSize( FallCollisionRadius, FallCollisionHeight);
		VDistUp = vector(Rotation) - vect(0,0,1);
		VDistDown = vector(Rotation )- vect(0,0,-1);

	

		if(vsize(VDistUp) >= vsize(VDistDown))
		{
			//do down	
			tempv.yaw=Rotation.yaw;
			tempv.pitch=rotator(vect(0,0,-1)).pitch;
			tempv.roll=Rotation.roll;
			RotationItPaul(Rotation,tempv,rateRotationItPaul/2);

		}
		else
		{
			//do up
			tempv.yaw=Rotation.yaw;
			tempv.pitch=rotator(vect(0,0,1)).pitch;
			tempv.roll=Rotation.roll;
			RotationItPaul(Rotation,tempv,rateRotationItPaul/2);
		}	
		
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
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
state Tumbling
{
	simulated function HitWall (vector HitNormal, actor HitWall)
	{
		local float Speed;
		local float rater;		
		local vector tempv;

		rater = Frand();

		tempv.x = (Frand()+rotatonDirection);
		tempv.y = (Frand()+rotatonDirection);
		tempv.z = (Frand()+rotatonDirection);

		RotationItPaul(Rotation,rotator(tempv),rater);


		
		Velocity = 2*Bounciness*(( Velocity dot HitNormal ) * HitNormal * (-2.0) + Velocity);   // Reflect off Wall w/damping
		Speed = VSize(Velocity);
	}

	simulated function Landed ( vector HitNormal )
	{
		local float Speed;
		local float rater;			
		local vector tempv;

		rater = Frand();

		tempv.x = (Frand()+rotatonDirection);
		tempv.y = (Frand()+rotatonDirection);
		tempv.z = (Frand()+rotatonDirection);

		RotationItPaul(Rotation,rotator(tempv),rater);	

		Speed = VSize( Velocity );

		Velocity = Bounciness*(( Velocity dot HitNormal ) * HitNormal * (-2.0) + Velocity);   // Reflect off Wall w/damping
		SetPhysics( PHYS_Particle ); // if we keep PHYS_Falling we lose velocity, why ... why ... why ...
										// tick will fix it on next round

		if ( (Speed < 10 ) && (HitNormal.Z > 0.7) )
		{			
			GotoState( 'AtRest' );
		}
	}		

	function Tick( float deltaTime )
	{	

		if( Physics == PHYS_Particle )
			SetPhysics( PHYS_Falling ); // hack around funny reponse to landed in falling state
		tickcallRotationItPaul(Deltatime);
	}

	simulated singular function ZoneChange( ZoneInfo NewZone )
	{
		if ( NewZone.bWaterZone )
		{
			Velocity = 0.2 * Velocity;			
		}
	}

	simulated function BeginState()
	{	
		SetCollisionSize( FallCollisionRadius, FallCollisionHeight);
		SetPhysics( PHYS_Falling );		
	}
}

/*****************************************************************************
  FUNCTION:     DefaultProperties
  DESCRIPTION:
  REVISIONS:    99-10-08 Michel  -started-
*****************************************************************************/
