/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTVE_Bubbles
*
*  Author        Michel de Messieres
*
*  Date          99-10-04
*
*  Portability   Platform dependent (unreal)
*
*  Description   spawns bubbles
*
*********************************************************************************/

class CTVE_Bubbles expands CTVE_Generator;

#exec AUDIO IMPORT NAME=CTVE_Bubble_Splash		FILE=sounds\splash_1.wav

#exec TEXTURE IMPORT NAME=CTVE_Bubbles1 FILE=Textures\WaterBubble01.flc Mips=Off Mask=Off Flags=2
#exec TEXTURE IMPORT NAME=CTVE_Bubbles2 FILE=Textures\WaterBubble02.flc Mips=Off Mask=Off Flags=2
#exec TEXTURE IMPORT NAME=CTVE_Bubbles3 FILE=Textures\WaterBubble03.flc Mips=Off Mask=Off Flags=2

#exec TEXTURE IMPORT NAME=BubblePop FILE=Textures\CTVE_BubblePop.pcx GROUP=Effects // this is only a default purpose
var sound BubbleSplash;

const FlickRate = 0.5;			// how fast we play the bubble flick

var int		BubbleCycle;		// cycle between the flicks
var bool	bDeepWater;			// are we deep sea
var float	SpawnRange;			// max distance from center bubble is spawned ( Def: 30 )
var	float	MaxViewDist;		// max dist bubbles can be seen
var float	FrameRate;			// save tick deltatime to estimate interpolation on fast moving particles
var float   RingDelay;			// delay to next ring
var CTVE_WaterRings theRings;	// the ring generator
var CTVE_WaterRings dirRings;	// the directional ring generator
var rotator  PathRot;			// orientate the open rings
var float    SpawnTime;			// time since spawned
var float	 MinRate;

/*****************************************************************************
  FUNCTION:     CreateInitialActor
  DESCRIPTION:  Spawn the seed actor for the multi meshes.   
*****************************************************************************/
function CreateInitialActor()
{
	Super.CreateInitialActor();
	InitialActor.SetPhysics( PHYS_Bubble );
	InitialActor.bMustNotShutDown = true;
	InitialActor.ColorFilter = ColorFilter;
}

/*****************************************************************************
  FUNCTION:         
  DESCRIPTION:  Creates 1 new element
*****************************************************************************/
function Generate()
{
	local CTVE_MultiMesh MM;
	local vector StartOffset;

	if( Owner == None )
	{
		TimeToGenerate = 9999;	// must break generate loop
		Destroy();
		return;
	}

	if( Owner.bForceStasis )
	{
		TimeToGenerate = 9999;	// must break generate loop
		Destroy();	
		return;
	}

	// Determine the Location Offset
	StartOffset.X = SpawnRange * (FRand() - 0.5) * 2;
	StartOffset.Y = SpawnRange * (FRand() - 0.5) * 2;
	StartOffset.Z = SpawnRange * (FRand() - 0.5) * 2;

	if ( InitialActor == None )
		CreateInitialActor();

	MM = InitialActor.NewMultiMesh();

	MM.Velocity = Vect( 0,0,0 );
	MM.Acceleration = Vect( 0,0,0 );

	MM.Location = Location + StartOffset;
	MM.Location -= Owner.Velocity * FrameRate * FRand();

	MM.LifeSpan = ActorLifeSpan + FRand() * ActorLifeSpanVariance;

	if( MM.Location.Z > SeedLocation.Z ) // too far
	{
		MM.Location = Location + StartOffset;
	}

	MM.Vect1= MM.Location-Owner.Location;


	MM.DrawScale = Size + FRand() * SizeVariance;

	MM.Velocity.Z = Speed * MM.DrawScale / MM.DrawScale;

	MM.Velocity.X = (( 2.0 * FRand() ) - 1.0 ) * 50.0;
	MM.Velocity.Y = (( 2.0 * FRand() ) - 1.0 ) * 50.0;

	if( BubbleCycle == 0 )
		MM.Texture = Texture'CTVE_Bubbles1';
	else if( BubbleCycle == 1 )
		MM.Texture = Texture'CTVE_Bubbles2';
	else 
		MM.Texture = Texture'CTVE_Bubbles3';

	++BubbleCycle;
	if( BubbleCycle > 2 )
		BubbleCycle = 0;

	Generated++;

	TimeToGenerate = Rate + RateVariance * FRand();
}

/*****************************************************************************
  STATE:		Generating   
*****************************************************************************/
state Generating
{
	function Tick( float DeltaTime )
	{
		local int Count;

		Global.Tick( DeltaTime );

		if( InitialActor != None && InitialActor.bForceStasis == True )
			return;

		while ( MaxGenerated == 0 || Generated < MaxGenerated )
		{
			DeltaTime -= TimeToGenerate;
			if ( DeltaTime > 0.0 )
				Generate();
			else
			{
				TimeToGenerate = -DeltaTime;
				break;
			} 

			++Count;

			if( Count > 10000 )
			{
			//	BroadCastMessage( "Crashed Bubble Loop with time to " $TimeToGenerate );
				Destroy();
				break;
			}
		}
		
		if( Generated >= MaxGenerated && MaxGenerated != 0 )	
		{
			if ( bIsRepeatable )
				GotoState('Repeating');
			else
				GotoState('Destroying');
		}
	}

	function UnTrigger( actor Other, pawn EventInstigator )
	{
		Global.Untrigger( Other, EventInstigator );

		if ( bIsTriggeredOff )
			GotoState('Dormant');
	}

	function BeginState()
	{
		Generated = 0;	// start a new generation sequence
	}
}

/*****************************************************************************
  FUNCTION:     Tick
  DESCRIPTION:
  REVISIONS:    99-09-29 Michel  -started-
*****************************************************************************/
function Tick( float deltaTime )
{
	SpawnTime += DeltaTime;

	FrameRate = deltaTime;

	
	if( Level.Player == Owner )
	{
		if( Level.Player.FootRegion.Zone.bWaterZone == False )
		{
//			BroadCastMessage( "Stopping no footzone" );
			StopBubbles();
			return;
		}
	}
	
	if( Owner != Level.Player )
	if( Pawn( Owner ) != None && Pawn( Owner ).Health <= 0 )
	{
		StopBubbles();
		return;
	}
	
	if( Level.Player != Owner )
	if( Owner == None || Owner.Region.Zone.bWaterZone == false )
	{
		StopBubbles();
		return;
	}

	// add bob pulse if close to surface
	if( !bDeepWater ) 
	if( Owner.Location.Z + Owner.CollisionHeight > SeedLocation.Z )
	{
		RingDelay -= DeltaTime;
		if( RingDelay < 0 )
		{
			if( Abs( Owner.Velocity.X ) < 1 && Abs( owner.Velocity.Y ) < 1 )
			{
				if( Owner == Level.Player && Owner.Physics == PHYS_Swimming )
					SpawnImpactRing( 35, Location + Vector( Level.Player.Rotation ) * 14 );
				else
					SpawnImpactRing( 35, Location );
				RingDelay = 1.0;

			}
			else
			{
				SpawnMotionRing();
				RingDelay = 0.2;
			}
		}
	}
	else
		RingDelay = 0;

	// add rings if necessary
	if( bMMEvent && !bDeepWater )
	{
		SpawnRing();
		bMMEvent = False;	
	}	

	// scale rate to min if far away from player
	if( VSize( Level.Player.Location - Location ) > MaxViewDist )
	{
		Rate = 1.0; // slow it way down;
		return;
	}
	// update spawn range
	SpawnRange = Min( Owner.CollisionRadius, Owner.CollisionHeight );
	if( SpawnRange < 5 )
		SpawnRange = 5;

	// update rate
	Rate = 100.0 - VSize( Owner.Velocity );
	if( Rate < 10.0 )
		Rate = 10.0;
	Rate /= 450.0;

	if( Rate < MinRate )
		Rate = MinRate;

	if( Owner == Level.Player )
	if( SpawnTime < 3.3 && Pawn( Owner ) != None && Owner.Velocity.Z < -5 && Owner.CollisionRadius > 10 )
	{
		// spawn super bubbles for the impact time
		// based on the size and velocity
		Rate = 0.003 + SpawnTime * 0.001;
	}
}

/*****************************************************************************
  FUNCTION:     Destroyed
  DESCRIPTION:
  REVISIONS:    99-09-29 Michel  -started-
*****************************************************************************/
function Destroyed()
{
	if( theRings != None )
	{
		theRings.MaxGenerated = theRings.Generated; // phase out rings
		theRings.GotoState( 'Destroying' ); // have to trigger generate phase to activate
		if( theRings.MaxGenerated == 0 )
			theRings.Destroy();
	}

	if( dirRings != None )
	{
		dirRings.MaxGenerated = dirRings.Generated; // phase out rings
		dirRings.GotoState( 'Destroying' ); // have to trigger generate phase to activate
		if( dirRings.MaxGenerated == 0 )
			dirRings.Destroy();
	}

	if( Owner != None )
	if( Owner.bubbles == self )
		Owner.bubbles = None; // reset to none so we can get created again

	Super.Destroyed();
}

/*****************************************************************************
  FUNCTION:     StopBubbles
  DESCRIPTION:
  REVISIONS:    99-09-29 Michel  -started-
*****************************************************************************/
function StopBubbles()
{
	MaxGenerated = Generated;
	if( Generated == 0 )
		Destroy();

	Destroy();
}

/*****************************************************************************
  FUNCTION:     SpawnRing
  DESCRIPTION:
  REVISIONS:    99-09-29 Michel  -started-
*****************************************************************************/
function SpawnRing()
{
	if( Owner == None )
		return;

	if( theRings == None )
		theRings = Spawn( class'CTVE_WaterRings', self, , Location,  );	

	if( ! CheckRingValid( MMEventLocation, 100, 20 ) )
		return;

	theRings.SpawnRing( MMEventLocation );
}

function bool CheckRingValid( vector loc, float size, float Growth, optional vector vel )
{
	// confirm this ring will fit
	// currently all rings are at lifespan 1.0
	local vector finish;
	local float minx, miny, maxx, maxy;
	local float finalSize, w;

	finalSize = size + Growth;

	w = finalSize / 2;

	finish = loc + vel;	// 1 second life

	minx = FMin( loc.X, finish.X ) - w;
	miny = FMin( loc.Y, finish.Y ) - w;
	maxx = FMax( loc.X, finish.X ) + w;
	maxy = FMax( loc.Y, finish.Y ) + w;

	// check the four corners
	if( ValidRingPoint( minx, miny ) )
	if( ValidRingPoint( minx, maxy ) )
	if( ValidRingPoint( maxx, miny ) )
	if( ValidRingPoint( maxx, maxy ) )
		return true;

	return false;
}

function bool ValidRingPoint( float x, float y )
{
	local vector v;
	local PointRegion theRegion;
	v.x = x;
	v.y = y;
	v.z = SeedLocation.Z - 2;	// make sure we drop below water surface

	GetRegion( v, theRegion );

	// fix me - I should be able to get this from the region info?
	if(	PointCheck( v ) == false )
		return true;

	if( theRegion.Zone.bWaterZone )
		return true;


	return false; // not in water
}

/*****************************************************************************
  FUNCTION:     SpawnImpactRing
  DESCRIPTION:
  REVISIONS:    99-09-29 Michel  -started-
*****************************************************************************/
function SpawnImpactRing( float Growth, Vector v )
{
	local CTVE_MultiMesh MM;

	v.Z = SeedLocation.Z;

	if( Owner == None )
		return;

	if( theRings == None )
		theRings = Spawn( class'CTVE_WaterRings', self, , Location,  );	

	theRings.SetLocation( Location );

	if( ! CheckRingValid( v, Owner.CollisionRadius / 1.3, Growth ) )
		return;

	MM = theRings.SpawnRing( v );
	MM.DrawScale = Owner.CollisionRadius / 1.3;
	MM.Angle = Growth;

	if( MM.Angle < 30 )
		MM.Angle = 30;
	if( MM.Angle > 150 )
		MM.Angle = 150;

	if( Projectile( Owner ) != None )
		MM.Phase = 1.0;
	else
		MM.Phase = 0.2;
}


/*****************************************************************************
  FUNCTION:     SpawnMotionRing
  DESCRIPTION:
  REVISIONS:    99-09-29 Michel  -started-
*****************************************************************************/
function SpawnMotionRing()
{
	local CTVE_MultiMesh MM;
	local vector v;
	local vector theVel;
	local rotator Rot;
	local float theSpeed;
	local float Growth;
	local vector tweak;

	v = Location;
	
	v.Z = SeedLocation.Z;

	if( dirRings == None )
	{
		dirRings = Spawn( class'CTVE_WaterRings', self, , Location,  );	
		dirRings.UseDirectional();
	}

	dirRings.SetLocation( Location );

	theSpeed = VSize( Owner.Velocity );
	
	if( theSpeed <= 0 )
		theSpeed = 1;

	theVel = Owner.Velocity / theSpeed;

	if( theSpeed > 40 )
		theSpeed = 40;

	theVel *= theSpeed;

	theVel.Z = 0;

	Growth = VSize(Owner.Velocity) + Owner.CollisionRadius;

	// tweak the positioning for the player
	if( Owner == Level.Player )	
	{
		tweak = Owner.Velocity * 0.22;
		tweak.Z = 0;
		v += tweak;
	}

	if( ! CheckRingValid( v, Owner.CollisionRadius / 4.0, Growth, theVel ) )
		return;

	MM = dirRings.SpawnRing( v );

	MM.DrawScale = Owner.CollisionRadius / 4.0;
	MM.Angle = Growth;

	if( MM.Angle < 30 )
		MM.Angle = 30;
	if( MM.Angle > 150 )
		MM.Angle = 150;

	Rot = Rotator( theVel );

	MM.Rotation.Yaw = Rot.Yaw + 65535 / 4;

	MM.Velocity = theVel;
	MM.ScaleGlow = 0.4;

	if( Projectile( Owner ) != None )
		MM.Phase = 1.0;
	else
		MM.Phase = 0.5;	
}

function bool BubbleHack()
{
	local string title;

	if( Owner == None || Owner != Level.Player )
		return false;

	title = Caps( GetMapTitle() );

	if( title == "M05_SISKOL2" )
	if( Level.TimeSeconds < 1 )
	{
		log( "Executing Bubble Hack for M05_SiskoL2" );
		// we started in the water but we won't find the surface - so we hack it for this level
		SeedLocation.Z = -27777;
		bDeepWater = false;
		return true;
	}

	if( title == "M01_KIRAL1B" )
	if( Level.TimeSeconds < 1 )
	{
		log( "Executing Bubble Hack for M01_KiraL1b" );
		// we started in the water but we won't find the surface - so we hack it for this level
		SeedLocation.Z = 742;
		bDeepWater = false;
		return true;
	}

	return false;
}

// DS9-on-469e helper for the FLIC bubble textures (see the note where it is called)
function SetBubbleFlickRate( string TexName )
{
	local FliTexture T;
	T = FliTexture( DynamicLoadObject( TexName, class'FliTexture', true ) );
	if ( T != None )
		T.Rate = FlickRate;
}

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:
  REVISIONS:    99-09-29 Michel  -started-
*****************************************************************************/
function PostBeginPlay()
{
	local float d;
	local vector v;
	local PointRegion StartRegion, EndRegion, theRegion;
	local vector Start, End;

	local vector WaterSurface;

	Super.PostBeginPlay();

	if( Owner == Level.Player )
	{
		bDestroyOnShutDown = False;
		bMustNotShutDown = True;
	}

	// DS9-on-469e: the FLIC textures cannot be imported by 469e's UCC (they are put into Engine.u after compiling,
	// DECISIONS.md "Assets"), so they are looked up at run time instead of being named as literals.
	SetBubbleFlickRate( "Engine.CTVE_Bubbles1" );
	SetBubbleFlickRate( "Engine.CTVE_Bubbles2" );
	SetBubbleFlickRate( "Engine.CTVE_Bubbles3" );

	if( Level.Player == Owner )
		Start = Level.Player.Location - Vect( 0, 0, 1 ) * Level.Player.CollisionHeight;
	else
		Start = Owner.Location;

	Start.Z -= 1;

	End   = Start - Owner.Velocity * 0.2;
	End.Z += 50;	

	GetRegion( End,		EndRegion	);
	GetRegion( Start,	StartRegion );

	ColorFilter = StartRegion.zone.ColorFilter;

	if( StartRegion.zone.DamageType == 'Lava' )
	{
		Destroy();
		return;
	}

	if( BubbleHack() == false )
	{
		if( StartRegion.zone.bWaterZone && EndRegion.zone.bWaterZone )
		{
			bDeepWater = True;
			Destroy();
			return;

		}	
		else if( EndRegion.zone.bWaterZone != False || StartRegion.zone.bWaterZone != True )
		{
		 //   BroadCastMessage( "Bad Region Points" );
			Destroy();
			return;
		}

		// FIXME -  I want to scale this based on projectile mass or player whatever
		if( Owner.Physics == PHYS_Falling )
			PlaySound( BubbleSplash, SLOT_None, 1.0, false, 1200, 1.0  );
		else
			PlaySound( BubbleSplash, SLOT_None, 0.2, false, 1200, 1.0  );

		WaterSurface = End;
		GetWaterLine( Start, WaterSurface );

		if( Start == WaterSurface )
		{
		//	BroadCastMessage( "Bad Bubbles" );
			Destroy();	// bad water surface
			return;
		}

		SeedLocation = WaterSurface;

		if( ! bDeepWater )
		{
			GetRegion( WaterSurface + Vect( 0,0,2 ), theRegion );
			if( theRegion.zone.bWaterZone != False )
			{
				Destroy();	// had a problem it seems finding the surface
			//	 BroadCastMessage( " Didn't find surface proper" );
				return;
			}

			if( Owner == Level.Player )
			{
				v = Owner.Velocity;
				v.z = 0;

				SpawnImpactRing( VSize(Owner.Velocity) + Owner.CollisionRadius, SeedLocation + v * 0.2 );
			//	v = Level.Player.Location - Vect( 0, 0, 1 ) * Level.Player.CollisionHeight;
				return;
			}

			v = Location;

			// interpolate back along owner velocity to better guess the true strike point
			if( Owner.Velocity.Z < -0.001 )
			{
				d = ( SeedLocation.Z - v.Z ) / Owner.Velocity.Z;	// d is negative
				
				SeedLocation = v + Owner.Velocity * d; 
			
				SeedLocation.Z = WaterSurface.Z;
			
				SpawnImpactRing( VSize(Owner.Velocity) + Owner.CollisionRadius, SeedLocation );
			}
		}
	}
}


/*****************************************************************************
  STATE:        DefaultProperties
  DESCRIPTION:
  REVISIONS:    99-09-29 Michel  -started-
*****************************************************************************/

defaultproperties
{
      BubbleSplash=Sound'Engine.CTVE_Bubble_Splash'
      SpawnRange=30.000000
      MaxViewDist=1600.000000
      ActorLifespanVariance=2.000000
      Speed=40.000000
      Size=0.030000
      SizeVariance=0.070000
      SpecialTexture=Texture'Engine.Effects.BubblePop'
      Physics=12
      Texture=FliTexture'Engine.CTVE_Bubbles1'
      RenderDetail=1
      bMustNotShutDown=True
      bDestroyOnShutDown=True
}
