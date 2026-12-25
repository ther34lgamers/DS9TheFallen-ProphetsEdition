/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         Has_Transport_LandFX
*
*  Author        Michel de Messieres
*
*  Date          00-01-24
* 
*********************************************************************************/

class Has_Transport_LandFX expands Effects;

const numJets = 8;
var Has_Transport_SteamJet jet[8];

function Tick( float deltaTime )
{
	local float x;
	local int i;
	x = Sin( 3.14 * Lifespan / Default.Lifespan );

	SoundVolume = 25 * x;

	for( i = 0; i < numJets; ++i )
	{
		jet[i].SetLength( x * 600 + 300 );
		jet[i].Size *= 3;
		if( jet[i].Size < 3 )
			jet[i].Size = 3;
	}
}

function PostBeginPlay()
{
	local int i;
	for( i = 0; i < numJets; ++i )
	{
		jet[i] = Spawn( class'Has_Transport_SteamJet', self, , Location,  );
		jet[i].MaxGenerated = 0;
		jet[i].Size = 5;
		jet[i].Rate = 1.3;
		jet[i].JetSpeed *= 20;
	}
	PositionJets();
}

function PositionJets()
{
	local int i;
	local rotator r;

	r = Rotator( Vect( 0, 1, 0 ) );

	for( i = 0; i < numJets; ++ i )
	{
		if( jet[i] != None )
			jet[i].NewPath( Vector( r ) + Vect( 0, 0, 0.3 ) );
		r.Yaw += 65536 / 8;

		jet[i].SetLocation( Location + Vector(r) * 40 );
	}
}

function Destroyed()
{
	local int i;
	for( i = 0; i < numJets; ++ i )
		jet[i].MaxGenerated = 1; // shut it off
	AmbientSound = None;
}

