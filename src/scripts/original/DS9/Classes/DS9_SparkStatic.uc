/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_SparkStatic
*
*  Author        Michel de Messieres
*
*  Date          00-01-24
*
*  Portability   Platform dependent (unreal)
*
*  Description   
*
*********************************************************************************/

class DS9_SparkStatic expands Effects;

var( DS9_SparkStatic ) float Delay;				// average delay between sparks
var( DS9_SparkStatic ) float Range;				// range of jumping sparks
var( DS9_SparkStatic ) bool  bTriggered;			// wait for trigger to begin
var( DS9_SparkStatic ) bool  bAttachToTrigger;	// do we link onto what triggered us
var( DS9_SparkStatic ) int   Power;				// number of possible propagations

var float StartLife;	// save original lifespan
var float StartRange;	// save original range

/*****************************************************************************
  STATE:     Dormant
*****************************************************************************/
auto state Dormant
{
	ignores Tick;

	function Trigger( actor Other, pawn EventInstigator )
	{
		if( bAttachToTrigger )
			SetOwner( Other );
		else
			SetPhysics( PHYS_None );

		GotoState( 'Activated' );
	}

	begin:
		StartLife = LifeSpan;
		StartRange = Range;

		if( bTriggered == False )
			GotoState( 'Activated' );
}

/*****************************************************************************
  STATE:     Activated
*****************************************************************************/
state Activated
{
	function Timer()
	{
		if( Owner == None )
			Destroy();

		Spark();
		SetTimer( TimeDelay(), false );
	}

	function BeginState()
	{
		SetTimer( TimeDelay(), false );
	}
}

/*****************************************************************************
  FUNCTION:     Spark
*****************************************************************************/
function Spark()
{
	local DS9_SparkJump theSpark;
	local vector StartLoc, FinishLoc, FinishPath, StartPath;

	if( Owner == None )
	{
		Destroy();
		return;
	}

	// handle corpse properly
	if( Pawn( Owner ) != None && Pawn( Owner ).Health < 0 )
	{
		StartLoc = Owner.Location + VRand() * Owner.CollisionRadius;
		StartLoc.Z = Owner.Location.Z - Owner.CollisionHeight;
		FinishLoc = StartLoc + VRand() * Range * LifeSpan / StartLife;
		FinishLoc.Z = StartLoc.Z;
		FinishPath = Vect( 0,0,2 );
		StartLoc.Z += 10; // a little height
		StartPath = StartLoc - Owner.Location;
		StartPath *= 3 / VSize( StartPath );
	}
	else
	{
		StartLoc = Owner.Location + VRand() * Owner.CollisionRadius;
		FinishLoc = StartLoc + VRand() * Range * LifeSpan / StartLife;
		FinishLoc.Z = Owner.Location.Z - Owner.CollisionHeight;
		StartPath = StartLoc - Owner.Location;
		StartPath *= 3 / VSize( StartPath );
		FinishPath = Vect( 0,0,2 );
	}

	theSpark = Spawn( class'DS9_SparkJump', self,, StartLoc );

	if( theSpark == None )
		return;

	theSpark.StartLoc   = StartLoc;
	theSpark.StartPath  = StartPath;
	theSpark.FinishLoc  = FinishLoc;
	theSpark.FinishPath = FinishPath;

	theSpark.JumpRange = 50;

	theSpark.bEndJumps   = True;
	theSpark.bStartJumps = False;

	theSpark.Fade( 0.5 );

	theSpark.Power = Power;
	--Power;
}

/*****************************************************************************
  FUNCTION:     TimeDelay
*****************************************************************************/
function float TimeDelay()
{
	local float time;
	time = Delay + StartLife - LifeSpan;

	return( time * 0.5 + time * FRand() );
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
