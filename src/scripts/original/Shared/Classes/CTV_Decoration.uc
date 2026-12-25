/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_Decoration
*
*  Author        Michel de Messieres
*
*  Date          99-10-08
*
*  Portability   Platform dependent (unreal)
*
*  Description   
*
*********************************************************************************/

class CTV_Decoration expands Decoration;

/***************************
**** Editable Variables ****
****************************/
var()	bool	bShatterOnImpact;	// do we shatter when we hit a wall
var()	sound	ShatterImpactSound;	// if we shatter, what do we explode into
var		Texture FragmentTexture;	// texture of fragments - leave as None for none
var()	int		NumFragments;
var()	float	Bounciness;			// how much we bounce around, irrelevant if bExplodeOnImpact
var()	bool	bTumble;			// do we bounce around

/* To Determines what sides object can land on: */
	/* All Default to True */
	/* Not relevant if bShatterOnImpact = True */

var()	bool    bLandLeft;
var()	bool    bLandRight;
var()	bool    bLandTop;
var()	bool    bLandBottom; // for ex, a cup would not land upright even though it begins upright
var()	bool    bLandFront;
var()	bool    bLandBack;


/***************************
**** Internal Variables ****
****************************/
var		int		UseInt;		// utility

var int	LC_Bottom;
var int	LC_Left;
var int	LC_Right;
var int	LC_Top;
var int	LC_Front;
var int	LC_Back;

var int LandCode;

var vector FlyVelocity; 
var bool bComeToRest;

/*****************************************************************************
  FUNCTION:     Shatter
  DESCRIPTION:
  REVISIONS:    99-10-08 Michel  -started-
*****************************************************************************/
function Shatter()
{
	local float shatterSize;

	shatterSize = 0.05 * (CollisionRadius + CollisionHeight ) /2;

	if( shatterSize > 0.6 )
		shatterSize = 0.6;

	if( ShatterImpactSound != None )
		PlaySound( ShatterImpactSound, Slot_NONE, 1 );

	if( FragmentTexture != None )
        skinnedFrag(class'CTV_Fragment1', FragmentTexture, Vect(20000,0,0), shatterSize, NumFragments );;

	Destroy();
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

	if( VSize( momentum ) > 0 && bTumble )
	{
		Velocity = momentum / VSize( momentum );
		Velocity *= 250;
		if( Velocity.Z < 180 )
			Velocity.Z = 180;
		FlyVelocity = Velocity;
		GotoState( 'Tumbling' );
	}
}

/*****************************************************************************
  STATE:        AtRest
  DESCRIPTION:
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
auto state AtRest
{
	begin:
		SetPhysics( PHYS_None );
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

		if( bShatterOnImpact )
		{
			Shatter();
			return;
		}

		Velocity = 2*Bounciness*(( Velocity dot HitNormal ) * HitNormal * (-2.0) + Velocity);   // Reflect off Wall w/damping
		Speed = VSize(Velocity);
	}

	simulated function Landed ( vector HitNormal )
	{
		local float Speed;

		if( bShatterOnImpact )
		{
			Shatter();
			return;
		}

		Speed = VSize( Velocity );

		Velocity = Bounciness*(( Velocity dot HitNormal ) * HitNormal * (-2.0) + Velocity);   // Reflect off Wall w/damping
		SetPhysics( PHYS_Particle ); // if we keep PHYS_Falling we lose velocity, why ... why ... why ...
										// tick will fix it on next round

		if( bComeToRest && HitNormal.Z > 0.7 )
		{
			SetPhysics( PHYS_None );
		}
		else if( Speed < 30 ) // time to stop
		{
			bComeToRest = true;
		}
//		else
//			RandSpin( 40000 );
	}		


	function float InterpolateAngle( float current, float dest, float rate )
	{
		local float diff;

		if( current < dest )
		{
			diff = dest - current;
			if( diff < rate )
				return dest;
			else if( diff > 65536 - rate )
				return dest;
			else if( diff < 65536/2 )
				return (current + rate);
			else 
				return (current - rate);
		}
		else if( current > dest )
		{
			diff = current - dest;
			if( diff < rate )
				return dest;
			else if( diff > 65536 - rate )
				return dest;
			else if( diff < 65536/2 )
				return (current - rate);
			else 
				return (current + rate);
		}	
		else
			return dest;		
	}


	function DoRotate( float deltaTime )
	{
		local rotator r;
		local float rate;
		r = Rotation;
		rate = 50000 * deltaTime;
		r.Roll	= InterpolateAngle( r.Roll,  DesiredRotation.Roll,	rate  	);
		r.Yaw	= InterpolateAngle( r.Yaw,	 DesiredRotation.Yaw,	rate	);
		r.Pitch = InterpolateAngle( r.Pitch, DesiredRotation.Pitch,	rate	);
		SetRotation( r );

		if( r == DesiredRotation && Physics == PHYS_None )
			GotoState( 'AtRest' );
	}

	function Tick( float deltaTime )
	{
//		if( bComeToRest )
			DoRotate( deltaTime );
//		else
//			SetRotation( rotation + rotationRate * deltaTime );

		if( Physics == PHYS_Particle )
			SetPhysics( PHYS_Falling ); // hack around funny reponse to landed in falling state
	}

	simulated singular function ZoneChange( ZoneInfo NewZone )
	{
		if ( NewZone.bWaterZone )
		{
			Velocity = 0.2 * Velocity;
			RotationRate = 0.2 * RotationRate;
		}
	}

	event BeginState()
	{
		bComeToRest = false;
		GetValidLandCode();
		SetDesiredRotation();
		bRotatetoDesired=False;
		SetPhysics( PHYS_Falling );
	}

	begin:
		Velocity = FlyVelocity; // painful annoying crap why must I do this? 
}

/*****************************************************************************
  FUNCTION:     SetDesiredRotation
  DESCRIPTION: 
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
function SetDesiredRotation()
{
	switch( LandCode )
	{
		case LC_Left:
			DesiredRotation.Yaw = FRand() * 65535;
			DesiredRotation.Pitch = 0;
			DesiredRotation.Roll = -65536/4;
			break;
		case LC_Right:
			DesiredRotation.Yaw = FRand() * 65535;
			DesiredRotation.Pitch = 0;
			DesiredRotation.Roll = 65536/4;
			break;
		case LC_Top:
			DesiredRotation.Yaw = FRand() * 65536;
			DesiredRotation.Pitch = 65536/2;
			DesiredRotation.Roll = 0;
			break;
		case LC_Bottom:
			DesiredRotation.Yaw = FRand() * 65536;
			DesiredRotation.Pitch = 0;
			DesiredRotation.Roll = 0;
			break;
		case LC_Front:
			DesiredRotation.Yaw = 0;
			DesiredRotation.Pitch = -65536/4;
			DesiredRotation.Roll = FRand() * 65536;
			break;
		case LC_Back:
			DesiredRotation.Yaw = 0;
			DesiredRotation.Pitch = 65536/4;
			DesiredRotation.Roll = FRand() * 65536;
			break;
		default:
			DesiredRotation.Yaw = 0;
			DesiredRotation.Pitch = 0;
			DesiredRotation.Roll = 0;
			break;
	}
}

/*****************************************************************************
  STATE:        ValidLandCode
  DESCRIPTION:  can object do this landing
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
function bool ValidLandCode()
{
	switch( LandCode )
	{
		case LC_Left:
			if( !bLandLeft ) return false;
			break;
		case LC_Right:
			if( !bLandRight ) return false;
			break;
		case LC_Top:
			if( !bLandTop ) return false;
			break;
		case LC_Bottom:
			if( !bLandBottom ) return false;
			break;
		case LC_Front:
			if( !bLandFront ) return false;
			break;
		case LC_Back:
			if( !bLandBack ) return false;
			break;
		default:
			return false; // not a real code
			break;
	}
	return true;
}

/*****************************************************************************
  STATE:        GetValidLandCode
  DESCRIPTION:  can object do this landing
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
function GetValidLandCode()
{
	local float x;
	x = FRand();

	LandCode = LC_Bottom; // stupid way of doing LandCode = FRand() + 1
	while( x > 0.17 )
	{
		++LandCode;
		x -= 0.167;
	}

	UseInt=0;
	while( !ValidLandCode() )
	{
		++LandCode;
		if( LandCode > 6 )
			LandCode = 1;
		++UseInt;
		if( UseInt > 6 ) // we are finding nothing
		{
			LandCode = 1; // just pick most obvious
			break;
		}
	}
}

/*****************************************************************************
  FUNCTION:     RandSpin
  DESCRIPTION:	bounce of the walls
  REVISIONS:    99-10-05 Michel  
*****************************************************************************/
simulated final function RandSpin( float spinRate )
{
	DesiredRotation = RotRand();
	RotationRate.Yaw   = spinRate * 2 * FRand() - spinRate;
	RotationRate.Pitch = spinRate * 2 * FRand() - spinRate;
	RotationRate.Roll  = spinRate * 2 * FRand() - spinRate;	
}

/*****************************************************************************
  FUNCTION:     DefaultProperties
  DESCRIPTION:
  REVISIONS:    99-10-08 Michel  -started-
*****************************************************************************/
