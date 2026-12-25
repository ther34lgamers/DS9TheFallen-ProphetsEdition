/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_MeteorShower
*
*  Author        Michel de Messieres
*
*  Date          99-12-01
*
*  Portability   Platform dependent (unreal)
*
*  Description   Note: Meteors are spawned inside the collision zone
*
*********************************************************************************/

class DS9_MeteorShower expands Effects;

var( DS9_MeteorShower ) float AverageTime;			// average delay between meteors
var( DS9_MeteorShower ) float MaxDamage;		
var( DS9_MeteorShower ) float DamageRadius;	
var( DS9_MeteorShower ) bool  bEarthquakes;	
var( DS9_MeteorShower ) float EarthquakeRadius;
var( DS9_MeteorShower ) float Distance;
var( DS9_MeteorShower ) float GrowthRate;

function SpawnMeteor()
{
	local Vector SpawnLocation;

	if( Level.bHighDetailMode == false )
		return;

	SpawnLocation = Location + VRand() * CollisionRadius;
	SpawnLocation.Z = Location.Z + CollisionHeight * ( FRand() * 2 - 1 );

	if( ! PointCheck( SpawnLocation ) )
		return;

	Spawn( class'DS9_Meteor', self,, SpawnLocation, Rotation );
}

function PostBeginPlay()
{
	MarkTime();
}

function MarkTime()
{
	SetTimer( AverageTime/2 + FRand() * AverageTime, false );
}

function Timer()
{
	SpawnMeteor();
	MarkTime();
}

