/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         SR3_LeechSchool
*
*  Author        Michel de Messieres
*
*  Date          99-09-22
*
*  Portability   Platform dependent (unreal)
*
*  Description   Leech manager
*
*********************************************************************************/

class SR3_LeechSchool extends CTV_FlockGenerator;

/*********************
Editable Data
*********************/
var(SR3_LeechSchool) float LeechGroundSpeed;// how fast leeches crawl
var(SR3_LeechSchool) float SwarmSpeed;		// 0-1 how fast we swarm over player
var(SR3_LeechSchool) float Grip;			// how much we stick to player
var(SR3_LeechSchool) float LeechAmbientGlow;// 

/*********************
Internal Data
*********************/
var bool bSwarming;
var float WaitSwarm;
var float PlayerFired;

function vector GetSpawnPoint( Vector loc )
{
	local vector v;

	v = Location + VRand() * ( CollisionRadius - 1 );
	v.Z = Location.Z - CollisionHeight;
	v.Z += 2;

	return v;	// try this
}

function Tick( float deltaTime )
{
	local vector Use;

	Super.Tick( deltaTime );

//	if( Level.Player.bAltFire > 0 || Level.Player.bFire > 0 || Level.Player.DesiredFOV != Level.Player.Default.DesiredFOV )
//		PlayerFired = 0.5;

//	PlayerFired -= deltaTime;

//	if( bSwarming )
//		SetLocation( Level.Player.Location );

	if( WaitSwarm > 0 )
		WaitSwarm -= deltaTime;

	if( bSwarming )
	{
		Use = Level.Player.Velocity;
		Use.Z = 0;
		
		if( ( VSize( Use ) > 3 || Level.Player.Health <= 0 ) && FRand() < 1.0 / Grip  )
			StopSwarm();

		if( VSize( Level.Player.Location - StartLocation ) > RoamingRadius )
			StopSwarm();
	}
}

function EditFlockMember( CTV_FlockPawn FlockMember )
{
	FlockMember.GroundSpeed = LeechGroundSpeed;
	FlockMember.AmbientGlow = LeechAmbientGlow;
}

function Swarm()
{
	if( Level.Player.Health <= 0 )
		return;

	if( WaitSwarm > 0 )
		return;

	bSwarming = true;
}

function StopSwarm()
{
	WaitSwarm = 2.0;
	bSwarming = false;
}


