/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         Has_Transport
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

/*********************************************************************************

	Also Uses:
		Has_Transport_PathNode	-	KeyPoint

*********************************************************************************/

class Has_Transport expands Decoration;

#exec MESH C3DIMPORT MESH=Has_Transport C3DFILE=MODELS\Has_Transport.c3d

const numLandJets = 6;
var Has_Transport_SteamJet landJet[6];

var float SoundPitchF;
var bool bLandFx;
var float jetLength;

#exec OBJ LOAD FILE=..\textures\ds9arduria.utx		// for environment mapping

var sound Land, SteamA, LoopSound;

var actor PlayerSoundActor;

/*****************************************************************************
  STATE:     Destroyed
*****************************************************************************/
function Destroyed()
{
	DestroyLandJets();
	
	if( PlayerSoundActor != None )
		PlayerSoundActor.Destroy();

	PlayerSoundActor = None;
	
	Super.Destroyed();	

}

/*****************************************************************************
  FUNCTION:     DoEvent
*****************************************************************************/
function DoEvent()
{
	local Actor A;
	if( Event == '' )
		return;
	ForEach AllActors( class 'Actor', A, Event )	// send the UnTrigger		
		A.Trigger( Self, None );
}

/*****************************************************************************
  STATE:     Idle
*****************************************************************************/
state() Idle
{	
	function Trigger( actor Other, pawn EventInstigator )
	{
		GotoState( 'TakingOff' );
	}

	function Tick( float deltaTime )
	{
		Super.Tick( deltaTIme );
		AmbientSound = LoopSound;
	}

	begin:
		PlayAnim( 'LandLift' );	// settle down animation
		AmbientSound=LoopSound;
		SpawnLandJets();
		SetJetLengths( 30 );
		RandomLandJets();
		PositionLandJets();

	idleGunSweep:
		Sleep( FRand() * 4 );
		if( FRand() < 0.5 )
			PlayAnim( 'idleL', 0.1 );
		else
			PlayAnim( 'idleR', 0.1 );
		FinishAnim();

		Goto( 'idleGunSweep' );
}

/*****************************************************************************
  STATE:     Landing
*****************************************************************************/
state() Landing
{
	function Tick( float deltaTime )
	{
		local vector v;
		local rotator r;

		if( SoundVolume > 0 )
			--SoundVolume;
		if( SoundVolume <= 0 )
		{
			AmbientSound = None;
			if( PlayerSoundActor != None )
			{
				PlayerSoundActor.Destroy();
				PlayerSoundActor = None;
			}
		}

		if( PlayerSoundActor != None )
		{
			PlayerSoundActor.SoundVolume = SoundVolume / 2;
		}

		if( SoundPitchF > 30 )
		SoundPitchF -= 4 * deltaTime;

		SoundPitch = SoundPitchF;

		C3DGetAttachPtCoords( 'Front', v, r );

	//	if( bLandFx && !PointCheck( v - Vect( 0, 0, 120 ) ) )
	//	{
	//		DestroyLandJets();
	//		SpawnLandFX( v.z - 80 );
	//	}

		if( PointCheck( v ) == false )
		{
			Velocity = Vect( 0,0,0 );
			PlaySound( Land, Slot_None, 1, false, 10000, 1 );
			GotoState( 'Idle' );
		}

		if( Velocity.Z < -40 )
			Velocity.Z = -40;

		PositionLandJets();

		jetLength -= deltaTime * 10;
		if( jetLength < 80 )
			jetLength = 80;
		SetJetLengths( jetLength );
	}

	function BeginState()
	{
		AmbientSound=LoopSound;
		bLandFx = True;
		SetPhysics( PHYS_Particle );
		Acceleration = Vect( 0, 0, -20 );
		DestroyLandJets();
		SpawnLandJets();		// back to default long jets
	}

	function EndState()
	{
		Acceleration = Vect( 0,0,0 );
		Velocity = Vect( 0,0,0 );
		DestroyLandJets();
	}

begin:
		log( "Level Name Recorded: " $ Level.LevelName );
		if( Level.LevelName == "CM10_KiraL1A" )
		{
			log( "Spawned Child Sound" );
			// bogus class
			PlayerSoundActor = Spawn( class'CTV_ExplosionSmoke', self, , Level.player.Camera.Location );
			PlayerSoundActor.bHidden = true;
			PlayerSoundActor.AmbientSound = LoopSound;
			PlayerSoundActor.SoundRadius = 100;
			PlayerSoundActor.SoundVolume = 120;
		}
}

/*****************************************************************************
  STATE:     TakingOff
*****************************************************************************/
state() TakingOff
{
	function float GroundHeight()
	{
		local vector v;
		local rotator r;
		C3DGetAttachPtCoords( 'Front', v, r );
		return v.z;
	}

	function Tick( float deltaTime )
	{
		PositionLandJets();

		jetLength -= deltaTime * 12;
		if( jetLength < 80 )
			jetLength = 80;
		SetJetLengths( jetLength );
	}

	begin:
		jetLength = 120;
		AmbientSound=LoopSound;
		DestroyLandJets();
		SpawnLandJets();		// back to default long jets
		Sleep( 5.0 );

	liftOff:
		Acceleration = Vect( 0,0,150 );
		SetPhysics( PHYS_Particle );
//		SpawnLandFx( GroundHeight() + 5 );
		Sleep( 2.87 );
		PlayAnim( 'Up', 0.3 );		// retract landing gear
		Acceleration = Vect( 0,0,-150 );
		Sleep( 2.87 );
		Acceleration = Vect( 0,0,0 );
		Velocity = Vect( 0,0,0 );
//		DestroyLandJets();
		DoEvent();
		GotoState( 'FollowSpline' );
}

/*****************************************************************************
  STATE:     SpawnLandFX
*****************************************************************************/
function SpawnLandFX( float z )
{
	local vector v;
	local Has_Transport_LandFX landfx;

	v.X = Location.X;
	v.Y = Location.Y;
	v.Z = z;

	landfx = Spawn( class'Has_Transport_LandFX', self, , v, );
	landfx.AmbientSound = SteamA;
}

/*****************************************************************************
  STATE:     Frozen
*****************************************************************************/
state Frozen
{
	function Tick( float deltaTime )
	{
		jetLength -= deltaTime * 12;
		if( jetLength < 4 )
			DestroyLandJets();

		Super.Tick( deltaTime );
		PositionLandJets();
	}
}

/*****************************************************************************
  STATE:     FollowSpline
*****************************************************************************/
state() FollowSpline
{
	function Trigger( actor Other, pawn EventInstigator )
	{
		GotoState( 'Landing' );
	}

	begin:
		
}

/*****************************************************************************
  STATE:     SpawnLandJets
*****************************************************************************/
function SpawnLandJets()
{
	local int i;
	for( i = 0; i < numLandJets; ++i )
	{
		landJet[i] = Spawn( class'Has_Transport_SteamJet', self, , Location, );
		landJet[i].MaxGenerated = 0;
		landJet[i].SetLength( DrawScale * 140 );

//		if( i == 0 )
//			landJet[i].AmbientSound = SteamC;
	}

	jetLength = 140;

	PositionLandJets();
}

/*****************************************************************************
  STATE:     SetJetLengths
*****************************************************************************/
function SetJetLengths( float length )
{
	local int i;
	for( i = 0; i < numLandJets; ++i )
	{
		if( landJet[i] != None )
			landJet[i].SetLength( DrawScale * length );
	}
}

/*****************************************************************************
  STATE:     RandomLandJets
*****************************************************************************/
function RandomLandJets()
{
	local int i;

	for( i = 0; i < numLandJets; ++i )
	{
		if( landJet[i] != None )
		{
			landJet[i].AmbientSound = None;
			landJet[i].bIsRepeatable = True;
			landJet[i].RepeatRate = FRand() + 0.5;
			landJet[i].RepeatRateVariance = FRand() * 4;
			landJet[i].MaxGenerated = 60;
	//		landJet[i].SetLength( DrawScale * 10 );
	//		landJet[i].zAccel = 0;
	//		landJet[i].Rate = 0.03;
		}
	}
}

/*****************************************************************************
  STATE:     DestroyLandJets
*****************************************************************************/
function DestroyLandJets()
{
	local int i;
	for( i = 0; i < numLandJets; ++i )
	{
		if( landJet[i] != None )
		{
			landJet[i].MaxGenerated = 30 + Rand(30);
			landJet[i].bIsRepeatable = False;
		}
		landJet[i] = None; // generator will kill itself when jet runs out
	}
}

/*****************************************************************************
  STATE:     PositionLandJets
*****************************************************************************/
function PositionLandJets()
{
	local int i;
	local vector X, Y, Z;
	local vector pos;
	local bool bSwitch;
	local vector p;
	bSwitch = false;

	GetAxes( Rotation, X, Y, Z );

	pos -= Y * 14 * DrawScale;
	pos -= X * 45 * DrawScale;
	pos -= Z * 35 * DrawScale;

	for( i = 0; i < numLandJets; ++i )
	{
		if( landJet[i] != None )
		{
			landjet[i].OwnerSpeed = Velocity;

			if( i == 0 && landJet[0].SoundPitch > 30 )
				--landJet[0].SoundPitch;
	
			landJet[i].SetLocation( Location + pos );

			if( bSwitch )
				p = -Z + Y * 0.5;
			else
				p = -Z - Y * 0.5;
					
			if( i < 2 )
				p -= X * 0.5;
			else if( i < 4 )
				p -= X * 0.25;
			else if( i < 6 )
				p += X * 0.25;
			else
				p += X * 0.5;

			landJet[i].NewPath( p );

			if( bSwitch )
			{
				if( i == 3 )
					pos += X * 48 * DrawScale;
				else
					pos += X * 45 * DrawScale;
					
				pos -= Y * 28 * DrawScale;
				bSwitch = false;
			}
			else
			{
				pos += Y * 28 * DrawScale;
				bSwitch = true;
			}
		}	
	}
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
