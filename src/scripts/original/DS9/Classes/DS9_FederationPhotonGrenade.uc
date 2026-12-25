/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
* 
*  Class         DS9_FederationPhotonGrenade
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
class DS9_FederationPhotonGrenade expands Projectile;

#exec MESH C3DIMPORT MESH=DS9_FederationPhotonGrenade C3DFILE=MODELS\FedGrenade.c3d

var(DS9_FederationPhotonGrenade) float  ExploDamage;			// damage of mine
var(DS9_FederationPhotonGrenade) float  ExploDamageRadius;		// damage in this radius

var rotator Spin;
var	DS9_FederationPhotonGrenadeTrail TheTrail;	// the trailing smoke/fire
var float   BurnTime;				// how long we maintain altitude
var int numParticles;
var bool bRandomTrajectory;
var int Bounces;

var DS9_FederationProjectileDummy dummy;


/************************************
** Sound Data
*************************************/

var sound BounceSnd[3];

var float LiveTime;

#exec AUDIO IMPORT FILE="Sounds\DS9_GrenadeBounce_1.wav" NAME=DS9_PhotonGrenade_Bounce1Snd GROUP="Grenade"
#exec AUDIO IMPORT FILE="Sounds\DS9_GrenadeBounce_2.wav" NAME=DS9_PhotonGrenade_Bounce2Snd GROUP="Grenade"
#exec AUDIO IMPORT FILE="Sounds\DS9_GrenadeBounce_3.wav" NAME=DS9_PhotonGrenade_Bounce3Snd GROUP="Grenade"

function GotDummyHit( Actor Other, Vector HitLocation )
{
	if( Other == Level.Player )
		return;	// don't bump player if player running forward

	ProcessTouch( Other, HitLocation );

	DestroyDummy();
}

function Timer()
{
	PlayDummySound( 1.0, 1200 );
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
 
	function AddTrail()
	{
		if( Region.Zone.bWaterZone == False )
			TheTrail = Spawn( class'DS9_FederationPhotonGrenadeTrail', self,, Location, Rotation );
	}
	
	function InitGrenade()
	{
		local playerpawn p;

		if( DS9_FederationPhotonGrenadeLauncher( Owner ) != None )
		p = PlayerPawn( DS9_FederationPhotonGrenadeLauncher( Owner ).Owner );

		SetPhysics( PHYS_Falling );
		Velocity = Vector( Rotation );
		Velocity *= ( Speed + FRand() * 50 ) / VSize( Velocity );
		
		if( p != None )
			Velocity += p.Velocity * 0.1;

		if( bRandomTrajectory )
			Velocity += VRand() * 70;
	}

	function BeginState()
	{
		InitGrenade();
		AddTrail();
	}

	begin:
		Sleep( BurnTime );
}

/*****************************************************************************
  STATE:		ZoneChange
*****************************************************************************/
event ZoneChange(ZoneInfo newZone)
{
	if ( newZone.bWaterZone  )
	{
		if( TheTrail != None )
		{
			TheTrail.MaxGenerated = 1; // this will queue it to die out
			TheTrail = None;
		}
	}

	if( NewZone.IsA( 'DS9_LavaZone' ) )
		Destroy();
}

/*****************************************************************************
  STATE:		AtRest
  DESCRIPTION:  grenade is firing out
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
state AtRest
{
	begin:
		if( TheTrail != None )
		{
			TheTrail.MaxGenerated = 1; // this will queue it to die out
			TheTrail = None;
		}
		bBounce = False;
		SetPhysics( PHYS_None );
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

simulated function ProcessTouch(Actor Other, Vector HitLocation)
{
	if( Pawn( Other ) == None && Decoration( Other ) == None )
		return;
		
	if( DS9_FederationPhotonGrenade ( Other ) != None )
		return;

	Destroy();
}


function PostBeginPlay()
{
	SearchForObjectsToAlert();

	SpawnDummy();

	SetTimer( 0.25, true ); // to call dummy sound over and over
}

function SpawnDummy()
{
	if( dummy != None )
		return;

	dummy = Spawn( class'DS9_FederationProjectileDummy', self, , Location, Rotation );

	dummy.Velocity = Velocity;
	dummy.Acceleration = Acceleration;
	dummy.Speed = Speed;
}

function DestroyDummy()
{
	if( dummy != None )
		dummy.Destroy();
	dummy = none;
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
	Velocity *= 0.8;

	Speed = VSize( Velocity );

	Spin.Pitch	= FRand() * 1400 - 700;
	Spin.Yaw	= FRand() * 1400 - 700;
	Spin.Roll	= FRand() * 1400 - 700;

	DestroyDummy();

	if ( Speed < 40 )
		GotoState( 'AtRest' );
	else
		PlayBounceSound( VSize( Velocity ) / 140 ); // pass the volume for the sound
}

/*****************************************************************************
  EVENT:		Touch
  DESCRIPTION:	
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
event Touch( Actor Other )
{
	if( Pawn( Other ) == None && Decoration( Other ) == None )
		return;

	if( DS9_FederationPhotonGrenade ( Other ) != None )
		return;

	Destroy();
}

/*****************************************************************************
  EVENT:		Bump
  DESCRIPTION:	
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
event Bump( Actor Other )
{
	if( Pawn( Other ) != None && Decoration( Other ) != None )
		return;
		
	if( Mover( Other ) != None )
		return;

	if( DS9_FederationPhotonGrenade ( Other ) != None )
		return;

	Destroy();
}

/*****************************************************************************
  FUNCTION:		PlayBounceSound
  DESCRIPTION:
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
function PlayBounceSound( float volume )
{
	local sound theSound;
	theSound = BounceSnd[Rand(ArrayCount(BounceSnd))];

	++Bounces;

	if( volume > 1 )
		volume = 1;

	if ( theSound != None )
		PlaySound( theSound, SLOT_NONE, volume, false, 250 ,1.0 );
}

/*****************************************************************************
  EVENT:		Destroyed
  DESCRIPTION:	
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
event Destroyed()
{
	Spawn(class'Explo.PhotonGrenade_Explosion', Self,, Location, Rotator( Vect(0,0,1) ) );

	if( TheTrail != None )
	{	
		TheTrail.Destroy();
		TheTrail = None;
	}

	SearchForObjectsToNotify();

	DestroyDummy();
	AmbientSound = None;
}

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:  
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
