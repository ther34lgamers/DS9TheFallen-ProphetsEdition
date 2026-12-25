/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_SparkSource
*
*  Author        Michel de Messieres
*
*  Date          00-01-24
*
*********************************************************************************/

/********************************************************************************

								Instructions

	Set the event of DS9_SparkSource to match the Tag of each DS9_SparkNode

	Remember, rotation matters for sparks.
		set direction to the normal of the wall or whatever.

	Nodes will be destroyed at init time so don't look for them.
		They are copied to the source.

	If player is in collision zone, sparks will be active.

	Send trigger events if you wish to cause shutdown or turn on with trigger control.

	Each trigger event will toggle bSparking - so you can start it false to have sparks trigger on.

	Damage
		how much damage sparks cause

	bSparking
		set false to have the sparks off until a trigger occurs

	bLightFX
		do we have light fx with the spark

	GrabRange
		approximate distance from center of spark that player can be grabbed

	bRandomSparking
		if true:
			time between sparks will be (0-1) * TimeDelay

		if false: - more controlled
			TimeDelay
			TimeDelayVariance
				the time between sparks will be TimeDelay + (0-1) * TimeDelayVariance

	CurveFactor
		longer is loopier

	bHitAllNodes
		if true, each sparking sends a spark to every node at the same time

	bAlwaysFromSource
		if true, sparks always originate from source.
		if false, sparks sometime shoot from node back to source.

	HoldPlayerTime
		how long to hold player when grabbed

	LinkRange
		other DS9_SparkSource in this range connected so they don't trap player

	RehitDelay
		once hit, wait this long before next strike

	UnifyRange
		other DS9_SparkSource in this range will fire in unision with this DS9_SparkSource

	var bool   bUseLineOfSight;


*********************************************************************************/

class DS9_SparkSource expands Effects;

#exec TEXTURE IMPORT NAME=DS9_SparkSource FILE=Textures\DS9_SparkSource.pcx 

#exec TEXTURE IMPORT NAME=OrangeSpark FILE=Textures\SparkSegOR.pcx 

// #exec OBJ LOAD FILE=..\textures\DS9_JemLance.utx
const MaxTravelNodes = 5;
const MaxNodes = 5;

struct NodeStruct
{
	var Vector  v;
	var Vector  path;
	var Vector  Travel[5];		// travel nodes for nodes
	var int numTravelNodes;
};

var NodeStruct Node[5];

var vector Travel[5];			// travel nodes for source

var( DS9_SparkSource ) int	 Damage;			// damage of spark
var( DS9_SparkSource ) float TimeDelay;			// time delay
var( DS9_SparkSource ) float TimeDelayVariance;	// time delay variance
var( DS9_SparkSource ) bool  bSparking;			// are we sparking
var( DS9_SparkSource ) bool  bLightFX;			// create lights?
var( DS9_SparkSource ) float GrabRange;			// range spark can cling to player
var( DS9_SparkSource ) bool  bRandomSparking;	// breaks down the time delay into more random sequences
var( DS9_SparkSource ) float CurveFactor;		// longer is loopier
var( DS9_SparkSource ) bool bHitAllNodes;		// do we shoot to all the nodes
var( DS9_SparkSource ) bool bAlwaysFromSource;	// makes all sparks originate from source instead of random
var( DS9_SparkSource ) float HoldPlayerTime;	// how long player is held
var( DS9_SparkSource ) byte SparkLightRadius;	// range of light
var( DS9_SparkSource ) byte SparkLightHue;		// hue of light
var( DS9_SparkSource ) Vector SparkColor;		// color of sparks
var( DS9_SparkSource ) float LinkRange;			// other ds9_sparksource in this range treated as one unit so they don't trap player
var( DS9_SparkSource ) float RehitDelay;		// once hit, wait this long before next strike
var( DS9_SparkSource ) float UnifyRange;		// other sources in this range will fire in sync
var( DS9_SparkSource ) float Thickness;			// spark thickness
var( DS9_SparkSource ) bool  bUseLineOfSight;	// do we use line of sight check
var( DS9_SparkSource ) name  HitThisActorTag;	// spark will always hit this actor
var( DS9_SparkSource ) texture GlowFXTexture;
var( DS9_SparkSource ) bool bUseOrangeSpark;
var( DS9_SparkSource ) float VerticalTargetOffset;

var actor HitThisActor;
var int NumNodes;
var int NumTravelNodes;
var vector StartPath;
var float sparkWait;
var Actor JoltActor;
var float ElectrocuteTime;
var vector LastLoc;
var float LastSparkTime;
var float LastHitTime;
var bool bUnified;	// if true, we have to wait for a unify queue
const MaxUnify = 4;
var DS9_SparkSource UnifyTarget[4];
var int NumUnify;
var vector ApproxCenter;
var int NodePhase;

function FindTravelNodes( DS9_SparkNode SN, int slot )
{
	local DS9_SparkTravelNode A;
	local int x;

	ForEach AllActors( class 'DS9_SparkTravelNode', A )
	{
		if( ( A.Tag == SN.Event && SN.Event != '' ) || ( A.Event == SN.Tag && SN.Tag != '' ) )	// look for a link
		{
			x = Node[slot].numTravelNodes;
			if( x < MaxTravelNodes )
			{
				Node[slot].Travel[x] = A.Location;
				A.Destroy(); // don't need it no more
				++Node[slot].numTravelNodes;
			}
			else
				BroadCastMessage( "Too many travel nodes for spark node." );
		}
	}
}

function FindSourceTravelNodes()
{
	local DS9_SparkTravelNode A;

	ForEach AllActors( class 'DS9_SparkTravelNode', A )
	{
		if( ( A.Tag == Event && Event != '' ) || ( A.Event == Tag && Tag != '' ) )	// look for a link
		{
			if( numTravelNodes < MaxTravelNodes )
			{
				Travel[numTravelNodes] = A.Location;
				A.Destroy(); // don't need it no more
				++numTravelNodes;
			}
			else
				BroadCastMessage( "Too many travel nodes for spark node." );
		}
	}
}

function FindNodes()
{
	local DS9_SparkNode A;
	local vector min, max;

	max = Vect( -999999, -999999, -999999 );
	min = Vect(  999999,  999999,  999999 );

	ForEach AllActors( class 'DS9_SparkNode', A )
	{
		if( ( A.Tag == Event && Event != '' ) || ( A.Event == Tag && Tag != '' ) )	// look for a link
		{
			if( NumNodes < 5 )
			{
				Node[NumNodes].v = A.Location;
				Node[NumNodes].path = Vector( A.Rotation );
				Node[NumNodes].path *= CurveFactor / VSize( Node[NumNodes].path );

				FindTravelNodes( A, NumNodes );

				if( A.Location.X < min.X )
					min.X = A.Location.X;
				if( A.Location.Y < min.Y )
					min.Y = A.Location.Y;
				if( A.Location.Z < min.Z )
					min.Z = A.Location.Z;

				if( A.Location.X > max.X )
					max.X = A.Location.X;
				if( A.Location.Y > max.Y )
					max.Y = A.Location.Y;
				if( A.Location.Z > max.Z )
					max.Z = A.Location.Z;

				ApproxCenter += A.Location;
				A.Destroy(); // don't need it no more
				++NumNodes;
			}
			else
				BroadCastMessage( "Too many nodes for spark" );
		}
	}

	if( NumNodes == 0 )
	{
		BroadCastMessage( "DS9_SparkSource has 0 nodes!!! Goodbye." );
		Destroy();
	}

	ApproxCenter = ( min + max ) * 0.5;
}

function Unify()
{
	local DS9_SparkSource A;

	if( UnifyRange == 0.0 )
		return;

	ForEach RadiusActors( class'DS9_SparkSource', A, UnifyRange )
	{
		if( A != self )
		{
			UnifyTarget[ NumUnify ] = A;
			A.bUnified = True;

			++NumUnify;

			if( NumUnify >= MaxUnify )
				break;	// no room for more
		}
	}
}

function FindHitThisActor()
{
	local actor a;

	if( HitThisActorTag == '' )
		return;

	foreach AllActors( class'Actor', a, HitThisActorTag )
	{
		HitThisActor = a;
		return;
	}
}

function PostBeginPlay()
{
	FindHitThisActor();
	Unify();
	FindSourceTravelNodes();
	FindNodes();

	StartPath = Vector( Rotation );
	StartPath /= VSize( StartPath );
}

function ChangeJoltActor( Actor newJolt )
{
	GlowFXOff();
	JoltActor = newJolt;
}

auto state Sparking
{
	function BeginState()
	{
		LastSparkTime = 100;
		LastHitTime = 100;

		if( !bSparking )
			GotoState( 'Dormant' );
	}

	function Tick( float deltaTime )
	{
		LastSparkTime += deltaTime;
		LastHitTime += deltaTime;

		if( LastHitTime > RehitDelay && LastSparkTime < 0.85 )
		if( VSize( Level.Player.Location - LastLoc ) < GrabRange )
			SpawnSpark( -1 );

		if( ElectrocuteTime > 0 )
		{
			ElectrocuteTime -= deltaTime;
			if( ElectrocuteTime <= 0 )
				GlowFXOff();
			else
			{
				GlowFX();
				if( JoltActor != None )
					JoltActor.Velocity = VRand() * 20;
			}
		}

		if( bRandomSparking == False )
		{
			sparkWait -= deltaTime;
			if( sparkWait < 0 )
			{
				if( LastHitTime > 3.5 )
				{
					Execute();
					if( bHitAllNodes )
						GotoState( 'Sparking', 'doNodes' );
				}

				sparkWait = TimeDelay + FRand() * TimeDelayVariance;

				if( !bSparking )
					GotoState( 'Dormant' );
			}
		}
	}

	doNodes:
		NodePhase = 0;
		while( NodePhase < NumNodes )
		{
			Sleep( 0.001 );
			SpawnSpark( NodePhase );
			++NodePhase;
		}

	begin:

	if( PlayerInRange() == False )
		GotoState( 'Dormant' );

	if( bRandomSparking )
	{	
		if( LastHitTime > 3.5 )
		{
			Execute();
			if( bHitAllNodes )
			{
				GotoState( 'Sparking', 'doNodes' );
				Sleep( 0.001 );
			}
		}

		Sleep( FRand() * TimeDelay );

		Goto( 'begin' );
	}
}

function UnifyCalls()
{
	local int i;
	for( i = 0; i < NumUnify; ++i )
	{
		UnifyTarget[i].Execute( true );
	}
}

function Execute( optional bool bUnifyCall )
{
	if( bUnified && !bUnifyCall )
		return;	// can't call independent of unify call

	if( !bUnified && UnifyRange > 0 )
	UnifyCalls();	// send queue to all partners

	if( bHitAllNodes )
	{
	}
	else
	{
		SpawnSpark( -1 );

		if( FRand() < 0.5 )
			SpawnSpark( -1 );

		if( FRand() < 0.5 )
			SpawnSpark( -1 );
	}
}

function Timer()
{
	Trigger( None, None );	// toggle it
}

function Trigger( actor Other, pawn EventInstigator )
{
	bSparking = !bSparking;

	if( bSparking )
		GotoState( 'Sparking' );
	else
		GotoState( 'Dormant' );
}

state Dormant
{
	ignores Tick;

	begin:
		Sleep( 2.0 );
		if( PlayerInRange() )
		if( bSparking )
			GotoState( 'Sparking' );
		Goto( 'begin' );
}

function bool InPlayerSight()
{
	local vector a, b;

	if( Trace( a, b, ApproxCenter, Level.Player.OldCameraLocation, false ) != Level )
		return true;
	return false;
}

function bool PlayerInRange()
{
	local vector v;
	local float zed;

	if( bUseLineOfSight && InPlayerSight() )
		return true;

	v = Level.Player.Location - Location;
	zed = v.z;
	v.Z = 0;
	if( VSize( v ) < CollisionRadius )
	if( zed < CollisionHeight  && zed > -CollisionHeight )
		return true;
	return false;
}

function Quake()
{
	local CTV_Earthquake quake;

	quake = Spawn( class'CTV_Earthquake', self,, Location, );
	quake.Duration = 0.3;
	quake.Radius = 1000;
	quake.Magnitude = 1.0;
}

function SpawnSpark( int s )
{
	local DS9_Spark spark;
	local int x, y;		// which random node
	local float dist;
	local float time;
	local vector a, b, half;
	local bool bHit;
	local float advance;
	local vector travelDest, t1, t2, t3;

	if( !bSparking )
		return;

	if( numNodes == 0 )
		Destroy();

	spark = Spawn( class'DS9_Spark', self, , Location );

	if( bUseOrangeSpark )
		spark.MultiSkins[0] = texture'OrangeSpark';

	LastSparkTime = 0;

	spark.bFade = True;
	spark.FadeSpeed = 0.5 + 2.0 * FRand();

	spark.StartLoc  = Location;

	if( s == -1 )
		x = Rand( NumNodes );
	else
		x = s;

	spark.FinishLoc = Node[x].v;

	dist = VSize( spark.StartLoc - spark.FinishLoc );

	spark.Amplitude = dist;

	if(bLightFX)
		spark.LightOn();
	
	dist /= 5;

	spark.SparkColor = SparkColor;

	spark.StartPath = StartPath * dist;

	spark.FinishPath = Node[x].path * dist;
	
	a = spark.StartLoc;
	b = spark.FinishLoc;

	half = ( a + b ) * 0.5;

	if( HitThisActor != None )
	{
		if( VSize( HitThisActor.Location - node[x].v ) < GrabRange )
		{
			bHit = true;
			if( bAlwaysFromSource )
				b = HitThisActor.Location + Vect(0,0,1) * VerticalTargetOffset;
			else
			{			
				if( FRand() < 0.5 )
					b = HitThisActor.Location + Vect(0,0,1) * VerticalTargetOffset;
				else
					a = HitThisActor.Location + Vect(0,0,1) * VerticalTargetOffset;
			}
			ChangeJoltActor( HitThisActor );		
		}
	}
	else if( Level.Player.Health > 0 )
	{
		if( VSize( half - Level.Player.Location ) < GrabRange )
		{
			bHit = true;
			LastHitTime = 0;
			LinkToOtherSparks();
			if( bAlwaysFromSource )
				b = Level.Player.Location;
			else
			{			
				if( FRand() < 0.5 )
					b = Level.Player.Location;
				else
					a = Level.Player.Location;
			}
			ChangeJoltActor( Level.Player );
		}
	}

	LastLoc = half;

	spark.StartLoc = a;
	spark.FinishLoc = b;

	spark.LightHue = SparkLightHue;
	spark.LightRadius = SparkLightRadius;

	spark.SetSparkThickness( Thickness );

	if( bHit )
	{
		JoltActor.TakeDamage( Damage, None, Location, Vect(0,0,0), 'electricity' ); 
		GlowFX();
		ElectrocuteTime = HoldPlayerTime;
		JoltActor.Velocity = VRand() * 50;
		Quake();
	}
	else // might make it a traveling spark
	{
		time = 1 / spark.FadeSpeed;

		if( Node[x].numTravelNodes > 0 )
		{
			y = Rand( Node[x].numTravelNodes );
			travelDest = Node[x].Travel[y];
			spark.bTravels = true;
			spark.FinishVelocity = ( travelDest - spark.FinishLoc ) / time;
		}

		// start might travel
		if( numTravelNodes > 0 )
		{
			y = Rand( numTravelNodes );
			travelDest = Travel[y];
			spark.bTravels = true;
			spark.StartVelocity = ( travelDest - spark.StartLoc ) / time;
		}

		// maybe swap direction of finish
		if( FRand() < 0.5 )
		{
			spark.FinishLoc += spark.FinishVelocity * time;
			spark.FinishVelocity *= -1;
		}		
		
		// maybe swap direction of start
		if( FRand() < 0.5 )
		{
			spark.StartLoc += spark.StartVelocity * time;
			spark.StartVelocity *= -1;
		}		
		
		// and maybe close up spark moving distance

		// randomly move spark forward along path
		advance = FRand();
		spark.StartLoc += spark.StartVelocity * advance * time;
		spark.StartVelocity *= ( 1 - advance );

		
		advance = FRand();
		spark.FinishLoc += spark.FinishVelocity * advance * time;
		spark.FinishVelocity *= ( 1 - advance );
	}
}

function LinkToOtherSparks()
{
	local DS9_SparkSource A;

	ForEach RadiusActors( class'DS9_SparkSource', A, LinkRange, Location )
	{
		if( VSize( A.Location - Location ) < LinkRange )
			A.LastHitTime = 0;	// so sparks working together don't trap player
	}
}

function CheckHit( bool bReal )
{

}

/*****************************************************************************
  FUNCTION:     GlowFX
  DECRIPTION:   Turn the electricity effect on on the target JoltActor
*****************************************************************************/
function GlowFX()
{
	if( JoltActor == None || GlowFXTexture == None )
		return;

	JoltActor.bMultiTextureOn = True;
	JoltActor.MultiTextureTwo = GlowFXTexture;
	JoltActor.MultiTextureOneScaleGlow = 1.0;
	JoltActor.MultiTextureTwoScaleGlow = FRand();
	JoltActor.MultiTextureOneStyle = STY_Normal;
	JoltActor.MultiTextureTwoStyle = STY_Translucent;
	JoltActor.MultiTextureTwoFatness = 150;
	JoltActor.bMultiTextureOneUnlit = true;	
	JoltActor.bMultiTextureTwoUnlit = true;	
}

/*****************************************************************************
  FUNCTION:     GlowFXOff
  DECRIPTION:   Turn the electricity effect off on the target JoltActor
*****************************************************************************/
function GlowFXOff()
{
	if( JoltActor == None )
		return;

	JoltActor.bMultiTextureOn = False;
	JoltActor.bMultiTextureOneUnlit = false;	
	JoltActor.bMultiTextureTwoUnlit = false;
}

