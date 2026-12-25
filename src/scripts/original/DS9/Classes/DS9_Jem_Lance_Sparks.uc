/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Jem_Lance_Sparks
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
class DS9_Jem_Lance_Sparks expands Effects;

/***********************************************************
  Internal
************************************************************/
var 	int NumSparks;
var		DS9_Jem_Lance_Spark			spark[4];	// the actual spark chains
var		DS9_Jem_Lance_SparkGlow		glow[4];	// glow attached to tip of spark

var		float			StaticDelay;			// used to add static pulses

var		vector			TargetLocation;			// set by projectile or weapon
var     vector          TargetNormal;			// set by projectile or weapon
var		Actor			TargetActor;			// set by projectile or weapon

var bool bKilled;

function AfterTick()
{
	local int i;

	Configure();			// update positions on each tick
	TargetSparks();			// create random sparks at target

	for( i = 0; i < NumSparks; ++i )
	{
		if( spark[i] != None )
		{
			spark[i].Update();
			spark[i].C3DPreRender();
		}
	}
}

/*****************************************************************************
  FUNCTION:     C3DPreRender
*****************************************************************************/
event C3DPreRender()
{
	local vector v;
	local rotator r;

	Super.C3DPreRender();

	if( DS9_Jem_Lance( Owner ) != None )
	{
		DS9_Jem_Lance( Owner ).SetSparkData( self );
		AfterTick();
	}
	else if( DS9_PawnAI( Owner.Owner ) != None )
	{
		DS9_PawnAI( Owner.Owner ).C3DGetAttachPtCoords( 'GunTip', v, r );
		SetLocation( v );
		SetRotation( r );
		AfterTick();
	}
}

/*****************************************************************************
  FUNCTION:     PostBeginPlay
*****************************************************************************/
function PostBeginPlay()
{
	if( Level.bHighDetailMode == false )
		NumSparks = 2;

	SpawnBeams();		// create the sparks
	SpawnSparkGlows();	// create the glow on the spark tips
	Configure();		// call a Configure() to position everything
}

/*****************************************************************************
  FUNCTION:     ActorTarget
*****************************************************************************/
function bool ActorTarget()
{
	if( TargetActor == None || TargetActor == Level )
		return false;
	return true;
}

/*****************************************************************************
  FUNCTION:     AddStatic
*****************************************************************************/
function AddStatic( float deltaTime )
{
	local DS9_SparkStatic newStatic;

	if( Pawn( TargetActor ) != None )
		return; // no static on pawns, it's too messy when you get burned back

	if( Mover( TargetActor ) != None )
		return; // keep it consistent with no sparks on the level

	StaticDelay -= DeltaTime;
	if( StaticDelay < 0 )
	{
		if( ActorTarget() )
		{
			newStatic = Spawn(  class'DS9_SparkStatic', TargetActor,, Location );
			StaticDelay = 1.0;
		}
	}
}

/*****************************************************************************
  FUNCTION:     HeadPoint
  DESCRIPTION:  Get a point on the target's head
*****************************************************************************/
function HeadPoint( out Vector Loc, out Vector Path )
{
	if( Pawn( TargetActor ) == None )
	{
		BodyPoint( Loc, Path );
		return;
	}

	Loc =    TargetActor.Location;
	Loc.Z += TargetActor.CollisionHeight;
	Path = Vect( 0, 0, 1 );
}

/*****************************************************************************
  FUNCTION:     BodyPoint
*****************************************************************************/
function BodyPoint( out Vector Loc, out Vector Path )
{
	if( ActorTarget() == False )
	{
		Loc  = TargetLocation;
		Path = TargetNormal;
		return;
	}

	Loc    = TargetActor.Location;
	Loc.X += TargetActor.CollisionRadius * 0.5 * ( ( FRand() * 2.0 ) - 1.0 );
	Loc.Y += TargetActor.CollisionRadius * 0.5 * ( ( FRand() * 2.0 ) - 1.0 );
	Loc.Z += TargetActor.CollisionHeight * ( ( FRand() * 2.0 ) - 1.0 );
			
	Path = Loc - TargetActor.Location;

	if( Path.Z < 0 )
		Path.Z = 0;

	Path /= VSize( Path );

	if( Path.Z > 0.5 )
		Path.Z = 0.5;
}

/*****************************************************************************
  FUNCTION:     WeaponPoint
*****************************************************************************/
function WeaponPoint( out Vector Loc, out Vector Path )
{
	Loc = Location;
	Path = Vector( Rotation );
	Path /= VSize( Path );
}


/*****************************************************************************
  FUNCTION:     Destroyed
*****************************************************************************/
function Destroyed()
{
	local int s;
	for( s = 0; s < NumSparks; ++s )
	{
		if( spark[s] != None )
			spark[s].Fade( 0.5 );
		if( glow[s] != None )
			glow[s].Destroy();
	}
}

/*****************************************************************************
  FUNCTION:     SpawnBeams
*****************************************************************************/
function SpawnBeams()
{
	local int s;
	for( s = 0; s < NumSparks; ++s )
	{
		if( spark[s] == None )
			spark[s] = Spawn( class'DS9_Jem_Lance_Spark', self,, Location, );
		spark[s].bGrows = False;
	}
}

/*****************************************************************************
  FUNCTION:     SpawnSparkGlows
*****************************************************************************/
function SpawnSparkGlows()
{
	local int s;
	for( s = 0; s < NumSparks; ++s )
	{
		if( glow[s] == None )
			glow[s] = Spawn( class'DS9_Jem_Lance_SparkGlow', self,, Location, );
	}
}

/*****************************************************************************
  FUNCTION:     Kill
*****************************************************************************/
function Kill()
{
	local int s;
	bKilled = true;
	for( s = 0; s < NumSparks; ++s )
	{
		if( spark[s] != None )
			spark[s].Fade( 0.5 );
		if( glow[s] != None )
			glow[s].Destroy();
	}
	AmbientSound=None;
	LifeSpan = 0.6;
}

/*****************************************************************************
  FUNCTION:     TargetSparks
  DESCRIPTION:  Target has a spark attached to it at random intervals
*****************************************************************************/
function TargetSparks()
{
	local DS9_SparkJump theSpark;

	if( ActorTarget() == False )
		return;

	if( spark[0] == None || spark[0].Growth < 1.0 )
		return;

	if( FRand() < 0.96 )
		return;

	theSpark = Spawn( class'DS9_SparkJump', self,, TargetLocation + TargetNormal * 5, );

	theSpark.FinishLoc = theSpark.Location + VRand() * 50;
	theSpark.FinishPath = VRand() * 6;

	theSpark.bEndJumps = True;
	theSpark.bStartJumps = False;
	theSpark.Fade( 0.5 );
}

/*****************************************************************************
  FUNCTION:     Configure
*****************************************************************************/
function Configure()
{
	local int s;
	local float Mag;
	local vector FinishLoc, StartLoc, StartPath, FinishPath;
	local vector shift;

	for( s = 0; s < NumSparks; ++s )
	{
		if( spark[s] == None )
			return;	// quit once we get a bad spark

		if( Mover( TargetActor ) != None )
		{
			WeaponPoint( StartLoc, StartPath );
			FinishLoc  = TargetLocation;
			FinishPath = TargetNormal;
		}
		else if( s == 0 ) // lock to head
		{
			WeaponPoint( StartLoc, StartPath );
			HeadPoint( FinishLoc, FinishPath );
		}
		else
		{
			WeaponPoint( StartLoc, StartPath );
			BodyPoint( FinishLoc, FinishPath );
		}

		if( TargetActor == Level || Mover( TargetActor ) != None )
		{
			FinishPath += VRand() * 0.5;
			Mag = VSize( FinishLoc - StartLoc ) * 0.1;
			spark[s].SpikeMag = FRand() * 5;
		}
		else
		{
			spark[s].SpikeMag = 3;
			Mag = 50;
		}

		StartPath  *= Mag;
		FinishPath *= Mag;

		spark[s].StartLoc   = StartLoc;
		spark[s].FinishLoc  = FinishLoc;
		spark[s].StartPath  = StartPath; 		
		spark[s].FinishPath = FinishPath;

		if( TargetActor == None ) // nothing but air
		{
			spark[s].FinishPath += Mag * 0.9 * VRand();
			spark[s].FInishLoc += VRand() * 5;
		}

		spark[s].bUpdate = True;

		// update the spark tip
		if( glow[s] != None )
		{				
			glow[s].SetLocation( spark[s].FinishLoc );

			glow[s].ScaleGlow = spark[s].Growth;
			glow[s].DrawScale = spark[s].Growth * 0.5 * ( 0.5 + FRand() );	
		
			if( TargetActor == None ) // nothing but air
				glow[s].ScaleGlow = 0;
		
			if( TargetActor == Level || Mover( TargetActor ) != None )
				glow[s].SetRotation( Rotator( TargetNormal ) );
			else
				glow[s].SetRotation( Rotator( Level.Player.OldCameraLocation - glow[s].Location ) );
		}
	}

//	SetLocation( spark[Rand(numSparks)].FinishLoc );

    LightEffect = LE_NonIncidence;
    LightPeriod = 0;
    LightType = LT_Steady;
    LightBrightness = 200;

	if( LifeSpan < 1.0 && LifeSpan > 0 )
		LightBrightness = 200 * LifeSpan;

    LightHue = 120;
    LightSaturation = 116;
    LightRadius = FRand() * 3 + 3;
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
