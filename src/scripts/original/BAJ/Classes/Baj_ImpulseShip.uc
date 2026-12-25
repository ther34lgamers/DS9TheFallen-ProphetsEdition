/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         Baj_ImpulseShip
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

class Baj_ImpulseShip expands Decoration;

#exec MESH C3DIMPORT MESH=Baj_ImpulseShip C3DFILE=MODELS\Baj_ImpulseShip.c3d

const numLandJets = 6;
var Baj_ImpulseShip_SteamJet landJet[6];

var float SoundPitchF;
var float SoundVolumeF;
var bool bLandFx;
var float jetLength;
var bool bRampMode;

#exec OBJ LOAD FILE=..\textures\ds9arduria.utx		// for environment mapping

#exec AUDIO IMPORT FILE=Sounds\trans_plant1.1.wav		NAME=Baj_ImpulseShip_Land_Sound			GROUP="Baj_ImpulseShip"
#exec AUDIO IMPORT FILE=Sounds\Transport_lp_A.wav		NAME=Baj_ImpulseShip_Ambient_Sound		GROUP="Baj_ImpulseShip"
var sound Land, SteamA, LoopSound;
#exec AUDIO IMPORT FILE=Sounds\trans_steam_A.wav		NAME=Baj_ImpulseShip_SteamA_Sound	GROUP="Baj_ImpulseShip"

/*****************************************************************************
  STATE:     Destroyed
*****************************************************************************/
function Destroyed()
{
	DestroyLandJets();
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
  STATE:     IdleStop
*****************************************************************************/
state() IdleStop
{	
	function Trigger( actor Other, pawn EventInstigator )
	{
		GotoState( 'TakingOff' );
	}

	function Tick( float deltaTime )
	{
		if( jetLength <= 0 )
				return;

		jetLength -= deltaTime * 10;

		if( jetLength <= 1 )
		{
			DestroyLandJets();
			return;
		}

		SetJetLengths( jetLength );
	}

	begin:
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
		SoundVolumeF -= deltaTime * 20;
		if( SoundVolumeF <= 0 )
			AmbientSound = none;
		SoundVolume = SoundVolumeF;

		if( bRampMode )
		{
			jetLength += deltaTime * 14;

			if( jetLength > 30 )
				jetLength = 30;

			SetJetLengths( jetLength );
		}
		else
		{
			if( jetLength <= 0 )
					return;

			jetLength -= deltaTime * 10;

			if( jetLength <= 4 )
				jetLength = 4;

			SetJetLengths( jetLength );
		}
	}

	begin:
		Quake( 0.4 );
		PlayAnim( 'LandingImpact' );
		AmbientSound = None;
		FinishAnim();
		Sleep( 3.0 );
		bRampMode = True;
		PositionLandJets();
//		PlaySound( SteamA, Slot_None, 1, false, 10000, 1.0 );
		PlayAnim( 'RampOpen', 0.1 );
		FinishAnim();
		PlaySound( Land, Slot_None, 0.4, false, 10000, 1 );
		Quake( 0.15 );
//		PlayAnim( 'Landed', , 0.4 );
		GotoState( 'IdleStop' );
}

function Quake( float mag )
{
	local CTV_Earthquake quake;

	quake = Spawn( class'CTV_Earthquake', self,, Location, );
	quake.Duration = 0.3;
	quake.Radius = 1000;
	quake.Magnitude = mag;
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

		SoundVolumeF -= deltaTime * 20;
		if( SoundVolumeF <= 180 )
			SoundVolumeF = 180;
		SoundVolume = SoundVolumeF;

		if( SoundPitchF > 50 )
		SoundPitchF -= 4 * deltaTime;

		SoundPitch = SoundPitchF;

		C3DGetAttachPtCoords( 'Front', v, r );

	//	if( bLandFx && !PointCheck( v - Vect( 0, 0, 120 ) ) )
	//	{
	//		DestroyLandJets();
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
		if( jetLength < 40 )
			jetLength = 40;
		SetJetLengths( jetLength );
	}

	function BeginState()
	{
		AmbientSound=sound'Baj_ImpulseShip_Ambient_Sound';
		bLandFx = True;
		SetPhysics( PHYS_Particle );
		Acceleration = Vect( 0, 0, -20 );
		DestroyLandJets();
		SpawnLandJets();		// back to default long jets
		PlayAnim( 'Landing', 0.1 );
	}

	function EndState()
	{
		Acceleration = Vect( 0,0,0 );
		Velocity = Vect( 0,0,0 );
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
		PlayAnim( 'Hover', 0.3 );		// retract landing gear
		Acceleration = Vect( 0,0,-150 );
		Sleep( 2.87 );
		Acceleration = Vect( 0,0,0 );
		Velocity = Vect( 0,0,0 );
//		DestroyLandJets();
		DoEvent();
		GotoState( 'FollowSpline' );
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
//		GotoState( 'Landing' );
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
		landJet[i] = Spawn( class'Baj_ImpulseShip_SteamJet', self, , Location, );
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
			landJet[i].SetLength( DrawScale * length * 10 );	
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

	if( bRampMode )
	{
		for( i = 0; i < numLandJets; ++i )
		{
			if( landJet[i] != None )
			{
				if( i > 1 )
				{
					landJet[i].Destroy();
					landJet[i] = None;
				}
				else
				{
					if( bSwitch )
					{
						pos = Y * 40 * DrawScale;
						pos += X * 140 * DrawScale;
						landJet[i].SetLocation( Location + pos );
						landJet[i].NewPath( Vect( 0,0,-1 ) );
					}
					else
					{
						pos = Y * -40 * DrawScale;
						pos += X * 140 * DrawScale;
						landJet[i].SetLocation( Location + pos );
						landJet[i].NewPath( Vect( 0,0,-1 ) );			
						bSwitch = True;
					}
				}
			}
		}
		return;
	}

	pos -= Y * 14 * DrawScale;
	pos -= X * 90 * DrawScale;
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
				pos += X * 75 * DrawScale;	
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
