/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FederationPhotonGrenadeCanister
*
*  Author        Michel de Messieres
*
*  Date          99-11-23
*
*  Portability   Platform dependent (unreal)
*
*  Description
*
*********************************************************************************/
class DS9_FederationPhotonGrenadeCanister expands Projectile;

#exec MESH C3DIMPORT MESH=DS9_FederationPhotonGrenadeCanister C3DFILE=MODELS\FedGrenadeCharge.c3d

var rotator Spin;

var	CTV_ExplosionTrail TheTrail;	// the trailing smoke/fire

/************************************
** Sound Data
*************************************/
var sound	CanisterBounce[3];
#exec AUDIO IMPORT FILE=Sounds\FPDG_shell_1.wav	NAME=DS9_FederationPhotonGrenadeCanister_CanisterBounceSound1	GROUP="SR3_DeepSeaFish"
#exec AUDIO IMPORT FILE=Sounds\FPDG_shell_2.wav	NAME=DS9_FederationPhotonGrenadeCanister_CanisterBounceSound2	GROUP="SR3_DeepSeaFish"
#exec AUDIO IMPORT FILE=Sounds\FPDG_shell_3.wav	NAME=DS9_FederationPhotonGrenadeCanister_CanisterBounceSound3	GROUP="SR3_DeepSeaFish"

function AddTrail()
{
	TheTrail = Spawn( class'CTV_ExplosionTrail', self,, Location, Rotation );
	TheTrail.Rate = 0.01;
	TheTrail.ActorLifeSpan=0.6;
	TheTrail.ActorLifeSpanVariance = 0.0;
	TheTrail.Type = Class'CTV_ExplosionSmoke';
	TheTrail.Size = 0.2;
	TheTrail.SizeVariance = 0.01;
}

/*****************************************************************************
  STATE:		Launch
  DESCRIPTION:  grenade is firing out
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
auto state Launch
{
	event Tick(float deltatime)
	{
		SetRotation( Rotation + Spin );
	}

	function LaunchToSide()
	{
		local vector path;
		local rotator rot;
		rot = Rotation;
		rot.Yaw += 65535 / 4;
		if( rot.Yaw > 65535 )
			rot.Yaw -= 65535;

		Velocity = Vector( rot );
		Velocity *= Speed / VSize( Velocity );
		Velocity.Z = -Speed;
		Velocity += VRand() * 20;
	}

	begin:
		Spin.Pitch	= FRand() * 1400 - 700;
		Spin.Yaw	= FRand() * 1400 - 700;
		Spin.Roll	= FRand() * 1400 - 700;

		SetPhysics( PHYS_Falling );
		LaunchToSide();
		AddTrail();
}

/*****************************************************************************
  STATE:		AtRest
  DESCRIPTION:  grenade is firing out
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
state AtRest
{
	begin:
		bBounce = False;
		DesiredRotation = Rotation;
		DesiredRotation.Pitch = 0;
		SetRotation( DesiredRotation );
		SetPhysics( PHYS_None );

	wait:
		if( TheTrail != None )
			TheTrail.MaxGenerated = 1; // this will queue it to die out

		Sleep( 10.0 );
		if( VSize( Location - Level.Player.Location ) > 400 )
			Destroy();
		Goto( 'wait' );
}

/*****************************************************************************
  FUNCTION:     Trigger
  DESCRIPTION:  
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
function Trigger( actor Other, pawn EventInstigator )
{
	Destroy();
}

/*****************************************************************************
  EVENT:		TakeDamage
  DESCRIPTION:	
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
event TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation, Vector momentum, name damageType)
{
	Destroy();
}

/*****************************************************************************
  EVENT:		Landed
  DESCRIPTION:	
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
event Landed( Vector HitNormal )
{
	HitWall( HitNormal, None );
}

/*****************************************************************************
  EVENT:		HitWall
  DESCRIPTION:	
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
event HitWall( vector HitNormal, actor Wall)
{
	local vector XYVel;

	HitNormal / VSize( HitNormal );

	Velocity += -1.6 * ( Velocity dot HitNormal ) * HitNormal;	// reflect off wall with dampening
	Velocity *= 0.5;

	Speed = VSize( Velocity );

	if ( Speed < 50 )
		GotoState( 'AtRest' );
	else
		PlayBounceSound( VSize( Velocity ) / 140 ); // pass the volume for the sound
}

/*****************************************************************************
  FUNCTION:		PlayBounceSound
  DESCRIPTION:
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
function PlayBounceSound( float volume)
{
	local float pitch, ran;
	local sound theSound;

	pitch = 1.0;

	theSound = CanisterBounce[Rand(ArrayCount(CanisterBounce))];

	if ( theSound != None )
		PlaySound( theSound, SLOT_NONE, volume, false, 1000 ,pitch );
}

/*****************************************************************************
  EVENT:		Destroyed
  DESCRIPTION:	
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
event Destroyed()
{
	if( TheTrail != None )
		TheTrail.Destroy(); // this will queue it to die out

}

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:  
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
