/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         Baj_ImpulseShip_SteamJet
*
*  Author        Michel de Messieres
*
*  Date          00-01-24
* 
*********************************************************************************/

class Baj_ImpulseShip_SteamJet expands CTVE_Generator;

var( Baj_ImpulseShip_SteamJet ) float  JetLength;		// how far
var( Baj_ImpulseShip_SteamJet ) float  JetPuffTime;	// how long particles float about after jetting

var float  JetSpeed;	// how fast
var vector SpawnPath;
var float zAccel;
var vector OwnerSpeed;

function CreateInitialActor()
{
	Super.CreateInitialActor();
	InitialActor.SetPhysics( PHYS_SteamJet );
}

function Destroyed()
{
	Super.Destroyed();
	AmbientSound = None;
}

function SetLength( float length )
{
	JetLength = length;
	JetSpeed = length;
	Size = length / 100.0;
	zAccel = length * 2;
}

function PostBeginPlay()
{
	SpawnPath = Vector( Rotation );
	SpawnPath /= VSize( SpawnPath );
	
	if( JetLength == 0 )
		Destroy(); // invalid settings

	SetLength( JetLength );
}

function NewPath( Vector path )
{
	SpawnPath = path;
	SpawnPath /= VSize( SpawnPath );	
}

function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{	
	local float ran;
	ran = FRand() * 30;

	MM.Velocity = JetSpeed * SpawnPath + OwnerSpeed;

	MM.Velocity += VRand() * JetSpeed * 0.1 + Owner.Velocity;

	MM.Acceleration = SpawnPath * -zAccel;

	MM.Vect1 = Location;

	// adjust to keep particles from overlapping
	MM.Location += SpawnPath * ran;

	MM.LifeSpan = ( JetLength - ran ) / JetSpeed + JetPuffTime;
	MM.LifeSpan /= 4.0;
	MM.Phase = JetPuffTime + 0.5; // so mm knows when to start puffing

	MM.ScaleGlow = 0.1;
}

