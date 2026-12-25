/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         DS9_LaserCore
*
*  Author        Michel de Messieres  
*
*********************************************************************************/

/********************************************************************************

	Position this actor at the exact center of the laser core system.

	Match this actor's event to all DS9_SparkSource that will be used for charging up.

*********************************************************************************/

class DS9_LaserCore expands Effects;

#exec OBJ LOAD FILE=..\sounds\electricsfx.uax

#exec AUDIO IMPORT NAME=DS9_LaserCore_Fire FILE=sounds\lazer_coreA.wav

var sound FireSound;
var bool bOneWay;

struct LaserSegmentStruct
{
	var Vector Start;						// where this segment starts
	var Vector Finish;						// where this segment ends
	var DS9_LaserCoreBeam beam;				// the beam
};

struct LaserPathStruct
{
	var LaserSegmentStruct LaserSegment[3];	
};

var( DS9_LaserCore ) float FullOnPulseTime;
var( DS9_LaserCore ) float PulseDelay;		// how much time between each pulse
var( DS9_LaserCore ) float ChargeDelay;		// how much time charging at each segment
var( DS9_LaserCore ) float BeamLife;		// how long a beam lives after full extension

var LaserPathStruct LaserPath[4];			// 1 path for each direction
var int PathIndex;							// which laser path we fire
var int SegmentIndex;						// which segment we fire next

function PostBeginPlay()
{
	LoadPath( Vect(  1,  0,  0 ), LaserPath[0] );
	LoadPath( Vect(  0, -1,  0 ), LaserPath[1] );
	LoadPath( Vect( -1,  0,  0 ), LaserPath[2] );
	LoadPath( Vect(  0,  1,  0 ), LaserPath[3] );

	MakeSureSparksOff();

	AmbientSound = sound'laser_grid_lp_1';
}

function MakeSureSparksOff()
{
	local DS9_SparkSource A;
	ForEach AllActors( class'DS9_SparkSource', A, Event )
		A.bSparking = False;
}

function FindPoints( Vector Loc, Vector Path, out Vector Start, out Vector Finish )
{
	local Vector HitNormal;
	
	if( Trace( Finish, HitNormal, Loc + Path * 5000, Loc, false ) != Level )
	{
		BroadCastMessage( "DS9_LaserCore unable to find finish." );
		Destroy();
	}

	if( Trace( Start, HitNormal, Loc - Path * 5000, Loc, false ) != Level )
	{
		BroadCastMessage( "DS9_LaserCore unable to find start." );
		Destroy();
	}
}

function LoadPath( Vector Path, out LaserPathStruct p )
{
	FindPoints( Location + Path * 200,		Path, p.LaserSegment[0].Start, p.LaserSegment[0].Finish );
	FindPoints( p.LaserSegment[0].Finish + Path * 700,	Path, p.LaserSegment[1].Start, p.LaserSegment[1].Finish );
	FindPoints( p.LaserSegment[1].Finish + Path * 700,	Path, p.LaserSegment[2].Start, p.LaserSegment[2].Finish );
}

function FireBeam( int Path, int Segment, optional bool bSpark, optional bool bSound )
{
	local vector Start, Finish;
	local DS9_EMPulseRifleProj proj;
	local rotator r;

	Start  = LaserPath[ Path ].LaserSegment[ Segment ].Start;
	Finish = LaserPath[ Path ].LaserSegment[ Segment ].Finish;

	r = Rotator( Finish - Start );
	proj = Spawn( class'Ard_LaserCoreProj', self, , Start, r );
	proj.bTestCase = true;
	proj.bNPCOwned = false;

	ShakeIt( Start );

	ActivateSparks( Path, Segment );
}

function ActivateSparks( int Path, int Segment )
{
	local DS9_SparkSource A;
	local vector s, f, p, v1, v2;		// start, finish, path

	if( Segment > 1 )
		return;

	s = LaserPath[ Path ].LaserSegment[ Segment ].Finish;
	f = LaserPath[ Path ].LaserSegment[ Segment + 1 ].Start;
	p = f - s;
	

	ForEach AllActors( class'DS9_SparkSource', A, Event )
	{
		// is this spark in the proper zone
		v1 = A.Location - s;
		v2 = A.Location - f;
		if( ( v1 DOT p ) > 0 && ( v2 DOT p ) < 0 )
		{
			if( ! A.bSparking )
			{
				A.Trigger( None, None );	// turns the sparks on
				A.SetTimer( ChargeDelay, False );	// will shut off sparks in ChargeDelay time
			}
		}
	}
}


function ShutDownBeam( int Path )
{
	local int i;
	for( i = 0; i < 3; ++i )
	{
		if( LaserPath[ Path ].LaserSegment[ i ].beam != None )
			LaserPath[ Path ].LaserSegment[ i ].beam.LifeSpan = BeamLife;
		LaserPath[ Path ].LaserSegment[ i ].beam = None;
	}
}

state() On
{
	function Trigger( actor Other, pawn EventInstigator )
	{
		GotoState( 'Pulsing' );
	}

	function Timer()
	{
		if( bOneWay )
		{
			FireBeam( 0, 0 );
			FireBeam( 2, 0 );
		}
		else
		{
			FireBeam( 1, 0 );
			FireBeam( 3, 0 );
		}

		bOneWay = ! bOneWay;
	}

begin:
//	AmbientSound = sound'laser_grid_lp_1';
	SetTimer( FullOnPulseTime, true );
	// StartUp();
}

state() Pulsing
{
	function Trigger( actor Other, pawn EventInstigator )
	{
		GotoState( 'Off' );
	}

	begin:
		FireBeam( PathIndex, SegmentIndex, true, true );
		Sleep( 0.2 );
		FireBeam( PathIndex, SegmentIndex, true, true );
		Sleep( 0.2 );
		FireBeam( PathIndex, SegmentIndex, true, true );

		++SegmentIndex;

		if( SegmentIndex > 2 )
		{
			SegmentIndex = 0;

			++ PathIndex;

			if( PathIndex > 3 )
				PathIndex = 0;

			Sleep( PulseDelay );
		}
		else
			Sleep( ChargeDelay );

		Goto( 'begin' );
}

function ShakeIt( vector v )
{
	local CTV_Earthquake Earthquake;

    Earthquake = Spawn(class'CTV_Earthquake', self,, v,);
    Earthquake.Duration = 0.5;
    Earthquake.Radius = 400;
    Earthquake.Magnitude = 0.1;
    Earthquake.Speed= 200.0;
}

state() Off
{
	function BeginState()
	{
		AmbientSound = None;
	}

	function Trigger( actor Other, pawn EventInstigator )
	{
		GotoState( 'On' );
	}
}

