/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         SR3_Bird
*
*  Author        Michel de Messieres
*
*  Date          99-10-26
*
*  Portability   Platform dependent (unreal)
*
*  Description   An ambient bird
*
*********************************************************************************/

class SR3_Bird expands DS9_Creature;

#exec MESH C3DIMPORT MESH=SR3_Bird C3DFILE=MODELS\SR3_Bird.c3d

/************************************
** Editable Variables
*************************************/

var(SR3_Bird)	float	SoarRadius;			// the radius of soaring

/************************************
** Internal Variables
*************************************/

var float	SoarAngle;						// used to maintain a circualar soaring
var bool	bSoarClockWise;					// do we soar clockwise
var float   AdjustSoarRadius;				// cycle in or out
var float	AdjustSoarHeight;				// rising or falling thermal
var	bool	bRisingThermal;					// is the thermal we are soaring on rising or falling

/*****************************************************************************
  STATE:		Activate
  DESCRIPTION:
  REVISIONS:    99-10-26 Michel  -started-
*****************************************************************************/
state Activate
{
	begin:
		OriginalPosition();
		GotoState( 'Flying' );
}

/*****************************************************************************
  STATE:		Flying
  DESCRIPTION:
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
auto state Flying
{
	function Tick( float DeltaTime )
	{
		if( VSize( Destination - Location ) < 80 )
			PickDestination();
		DesiredRotation = Rotator( Velocity );
		SetRotation( DesiredRotation );

		if( FRand() < 0.01 )
			bAnimLoop = false; // stop potential flying
	}

	function PickDestination()
	{
		local float rad;
		rad = SoarRadius + AdjustSoarRadius;

		AdjustSoarRadius += FRand() * 50 - 25;
		if( AdjustSoarRadius > 200 || AdjustSoarRadius < -200 )
			AdjustSoarRadius = 0;

		IncrementSoarAngle();
		Destination.X = StartLocation.X + rad * Sin( SoarAngle );
		Destination.Y = StartLocation.Y + rad * Cos( SoarAngle );
		Destination.Z = StartLocation.Z + AdjustSoarHeight;

		if( bRisingThermal )
		{
			AdjustSoarHeight += FRand() * 25;
			if( AdjustSoarHeight > 300 )
			{
				bRisingThermal = false;
				PlayAnim( 'Fly', , 0.1 );	// stop flying and start gliding
			}
		}
		else
		{
			AdjustSoarHeight -= FRand() * 25;
			if( AdjustSoarHeight < -50 )
			{
				bRisingThermal = true;
				LoopAnim( 'Flying', , 0.1 );	// flap as we rise
			}
		}
	}

	function IncrementSoarAngle()
	{
		if( bSoarClockWise )
			SoarAngle += 0.8;
		else
			SoarAngle -= 0.8;

		while( SoarAngle < 0 )
			SoarAngle += 6.28;
		while( SoarAngle > 6.28 )
			SoarAngle -= 6.28;
	}

	begin:
		if( FRand() < 0.5 )
			bSoarClockWise = true;
		else
			bSoarClockWise = false;

		SetPhysics( PHYS_Newtonian );
		SetRotationRate( 40000 );
		bRotateToDesired = False;
		AirSpeed = 250;
		AccelRate = 50;
		SoarAngle = FRand() * 6.28;
		PlayAnim( 'Flying' );	// start with fly because we glide on last frame not first

	soar:
		PickDestination();
		MoveTo( Destination, AirSpeed );
		if( !Visible() )
			GotoState( 'Shutdown' );
		Goto( 'soar' );
}

/*****************************************************************************
  FUNCTION:     SetRotationRate
  DESCRIPTION:	
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
function SetRotationRate( float rate )
{
	RotationRate.Yaw	= rate;
	RotationRate.Pitch	= rate;
	RotationRate.Roll	= rate;		
}

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:
  REVISIONS:    99-10-26 Michel  -started-
*****************************************************************************/
