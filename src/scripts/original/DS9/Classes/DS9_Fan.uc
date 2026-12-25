/*****************************************************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Fan
*
*  Author        Michel de Messieres
*
*  Date          00-02-25
* 
*  Description	 Basic Fan Implementation
*****************************************************************************************************************/

/******************************************************************************************************************

									Fan Instructions

	Note: Use simple fan classes for fans that simply rotate and have no triggering or changes.

	DS9_Fan Options
	_______________

	bRotating:
		Determines whether the fan is currently rotating.
		Trigger the fan to toggle this on or off. 
			ie: you can set bRotating false and trigger it to have it start up from rest.

	Speed:
		Sets the revolutions per second.
		Speed can be negative causing suction. Blowing out if positive.

	Radius:
		Since fans usually have no collision, this should be set based on the fans size.
		It will affect 2 things:
			how particles move through the fan
			the region where the player can be killed
		This should be set to slightly smaller than the fan's real radius in the world.

	bKillsPlayers
		If false, the fan will not hurt the player.	******** This is not implemented yet. ***********

	DS9_Fan_Cycle Options:
	______________________
	
	bCycle
		Turn the cycling options on or off

	Speed2
		Fan cycles between Speed and Speed2. 

	SpeedChange
		How fast fan transitions from one speed to another per second.
		Ex: 
			Speed  = 3;
			Speed2 = -2;
			SpeedChange = 1; 

			It takes the fan 5 seconds to go from Speed=3 to Speed2=2.
			If SpeedChange was 5, it would take 1 second.

	bTriggerCycle
		Default false.
		Set this to true to cause trigger events to change the cycle.
		The fan starts at Speed.
		When you trigger it, it switches to Speed2 and then back again with next trigger.

	DS9_Fan_Wind Options
	____________________

	bWind
		Turn this off or on to have player get pushed by fan.
		This is independent of the particle fx.

	bZoneBased
		If true, the fan won't push the player unless in the same zone as the fan.

	FanSound
		This sound has a default fan sound but can be changed.

	MaxWindVolume
		Default 1.0
		Reduce this if fan is too loud.

	WindPower
		Default 1.0
		This determines how fast player is pushed by fan.
		Power is also scaled down depending on speed so changing Speed or Speed2 will affect Power.
	
	CutFOV
		If you want to control the region in front of the fan that pushes the player set this.
		0 is unrealistic and means the fan pushes the player always, even if the player is directly to the side of the fan.
		1 means the fov is cut completely.

	DS9_Fan_Particles Options
	_________________________

	bParticles
		Turns particles on or off.

	ParticleSize
		If you set a new particle type, you may need to adjust size to look right.

	ParticleType
		Defaults to a puffy white particle. 
		This can be changed to use any of the simple CTVE_Sprite particles.

	ParticleRange
		Dictates how far from the fan you see particles before the disappear

	ParticleSpeed
		How fast particles will fly through the fan.
		This is also relative to the fan's current speed.

	bParticlesFront
	bParticlesBack
		If the fan is against a wall and the player never sees behind it, 
			you can set bParticlesBack = false so that they disappear immediately behind the fan.
		This makes fan more cpu efficient.

*******************************************************************************************************************/

class DS9_Fan expands Decoration;

/******************************************************************************************************************
  Mesh Data - This is the default mesh for the fans
******************************************************************************************************************/
#exec MESH C3DIMPORT MESH=DS9_Fan C3DFILE=MODELS\DS9_Fan.c3d

/******************************************************************************************************************
  Mesh Data
******************************************************************************************************************/
#exec AUDIO IMPORT FILE=Sounds\fan_huge_1.wav  NAME=DS9_Fan_Sound	
 
/******************************************************************************************************************
  Texture Data
******************************************************************************************************************/
#exec TEXTURE IMPORT NAME=DS9_Fan_Texture FILE=Textures\DS9_Fan_01.pcx GROUP=Skins FLAGS=2
#exec OBJ LOAD FILE=..\textures\ds9enviromaps.utx

/******************************************************************************************************************
  Editable Variables
******************************************************************************************************************/

var( DS9_Fan )	bool			bRotating;			// does this fan rotate - set false and trigger to turn on
var( DS9_Fan )	float			Speed;				// revolutions per seconds
var( DS9_Fan )  float           Radius;				// radius of the fan
var( DS9_Fan )  bool            bKillsPlayer;		// not implemented yet
var( DS9_Fan )  bool            bExplodes;			// can fan be destroyed
var( DS9_Fan )  int             Health;				// damage fan can take
var( DS9_Fan )  float           KillRadius;			// should be exact radius of fan

var( DS9_Fan_Cycle )	bool	bCycle;				// do we cycle between Speed and Speed2
var( DS9_Fan_Cycle )	float	Speed2;				// the second speed we cycle to
var( DS9_Fan_Cycle )	float	SpeedChange;		// how fast speed can change per second
var( DS9_Fan_Cycle )	bool	bTriggerCycle;		// if true, a trigger event will change the cycle + turn on fan if off	

var( DS9_Fan_Wind )	bool	bWind;				// do we blow things around
var( DS9_Fan_Wind )	bool	bZoneBased;			// is the fan wind only applicable to it's zone
var( DS9_Fan_Wind )	sound	FanSound;			// what fan sound do we play as ambient sound
var( DS9_Fan_Wind )	float	MaxWindVolume;		// the max volume 0-1
var( DS9_Fan_Wind ) float	WindPower;			// max wind power at max speed
var( DS9_Fan_Wind ) float   CutFOV;				// 0 - 1 ( 1 - no fov ) ( 0 - full fov )

var( DS9_Fan_Particles )	bool			bParticles;			// do we have particles blowing around
var( DS9_Fan_Particles )	float			ParticleSize;		// size of particles
var( DS9_Fan_Particles )	class<actor>	ParticleType;		// Actor type to generate (Default = CTV_ExplosionSmoke)
var( DS9_Fan_Particles )	float           ParticleRange;		// distance see particles from fan
var( DS9_Fan_Particles )	float           ParticleSpeed;		// speed particles fly
var( DS9_Fan_Particles )	bool            bParticlesFront;	// do we have particles on front side
var( DS9_Fan_Particles )	bool            bParticlesBack;		// do we have particles on back side

/******************************************************************************************************************
  Internal Variables
******************************************************************************************************************/
var	float  ActiveSpeed;					// Speed is the max, but we go smoothly from one to another
var DS9_Fan_Particles dust;				// the particles the fan produces
var bool   bCycleUp;					// are we currently cycling positive
var vector X, Y, Z;
var Texture FragmentTexture;
var bool bKillingPlayer;				// do we have the player in our evil blades
var int OptimizeTick;

/*****************************************************************************
  STATE:		Running   
*****************************************************************************/
auto state Running
{
	function Tick( float deltaTime )
	{
		UpdateSpeed( deltaTime );

		UpdateRotation( deltaTime );

		if( bParticles )
			UpdateParticles();

		if( bWind )
			UpdateWind();

		if( bKillsPlayer )
			CheckKillPlayer( deltaTime );

		if( PlayerInRange() == False )
			GotoState( 'Dormant' );
	}
}

/*****************************************************************************
  STATE:		Dormant   
*****************************************************************************/
state Dormant
{
	function Tick( float deltaTime )
	{
		++OptimizeTick;
		if( OptimizeTick > 20 )
		{
			if( PlayerInRange() )
				GotoState( 'Running' );
			OptimizeTick = 0;
		}

		UpdateRotation( deltaTime );
	}

	begin:
		if( dust != None )
			dust.Destroy();
		dust = None;
}

/*****************************************************************************
  STATE:		PlayerInRange   
*****************************************************************************/
function bool PlayerInRange()
{
	local vector v;
	local float zed;
	v = Level.Player.Location - Location;
	zed = v.z;
	v.Z = 0;
	if( VSize( v ) < CollisionRadius )
	if( zed < CollisionHeight  && zed > -CollisionHeight )
		return true;
	return false;
}

/*************************************************************************************************************
  FUNCTION:     CheckKillPlayer
  DESCRIPTION:  
*************************************************************************************************************/
function CheckKillPlayer( float deltaTime )
{
	local float theDot;
	local vector v;

	if( Level.Player.bCollideWorld == False )
		return;

	if( ActiveSpeed < 1 && ActiveSpeed > -1 )
		return;

	if( bKillingPlayer ) // && Level.Player.Health <= 0 )
	{
		Level.Player.SetLocation( Location + VRand() * 50 );
		Level.Player.RollCamera.Roll -= 120000 * deltaTime;
	}
	else 
	{
		v = Level.Player.Location - Location;
		if( VSize( v ) < KillRadius )
		{
			theDot = v DOT x;
			if( theDot < 60 && theDot > -60 ) 
			{
				if( CTV_Hud( Level.Player.myHud ) != None )
					CTV_Hud( Level.Player.myHud ).FadeOut( 0.7 );

				bKillingPlayer = true;
				Level.Player.TakeDamage( 10000, None, Level.Player.Location, Vect(0,0,0), 'fan' );
			}
		}
	}
}

/*************************************************************************************************************
  FUNCTION:     BlowUp
  DESCRIPTION:  
*************************************************************************************************************/
function BlowUp()
{
	if( !bExplodes )
		return;

	if( FragmentTexture != None )
        skinnedFrag(class'CTV_Fragment1', FragmentTexture, Vect(20000,0,0), 1.0, 6 );

	Destroy();
}

/*************************************************************************************************************
  FUNCTION:     UpdateWind
*************************************************************************************************************/
function UpdateWind()
{
	if( Region.Zone == Level.Player.Region.Zone || !bZoneBased )
		PushPlayer();
}

/*************************************************************************************************************
  FUNCTION:     PushPlayer
*************************************************************************************************************/
function PushPlayer()
{
	local float theDot;
	local vector playerPath;
	local float dist;
	local float mag;

	if( bKillingPlayer )
		return;

	playerPath = Level.Player.Location - Location;
	dist = VSize( playerPath );	
	playerPath /= VSize( playerPath );
	theDot = playerPath DOT X;

	if( theDot > -CutFOV && theDot < CutFOV )
		return;

	mag = 1000000 * WindPower * theDot * ActiveSpeed / ( dist * dist );

	Level.Player.Velocity += playerPath * mag;
}

/*************************************************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:  Init Fan
*************************************************************************************************************/
function PostBeginPlay()
{
	if( bTriggerCycle )
		bCycle = True;

	if( bRotating )
		ActiveSpeed = Speed;
	else
		ActiveSpeed = 0;

	GetAxes( Rotation, X, Y, Z );

	X /= VSize( X );
	Y /= VSize( Y );
	Z /= VSize( Z );

	AmbientSound = FanSound;		
}

/*************************************************************************************************************
  FUNCTION:     Trigger
  DESCRIPTION:  Toggles fan on/off
*************************************************************************************************************/
function Trigger( actor Other, pawn EventInstigator )
{
	if( bTriggerCycle )
	{
		bRotating = True;			// turn it on if off
		bCycleUp = ! bCycleUp;		// cycle the current direction
	}
	else
		bRotating = !bRotating;		// toggle fan
}

/*************************************************************************************************************
  FUNCTION:     UpdateParticles
  DESCRIPTION:  create particles flying around
*************************************************************************************************************/
function UpdateParticles()
{
	if( dust == None )
	{
		if( Level.bHighDetailMode )
		if( Region.Zone == Level.Player.Region.Zone || bZoneBased )
		if( VSize( Level.Player.Location - Location ) < ParticleRange * 3 )
		{
			dust = Spawn( class'DS9_Fan_Particles', Self,, Location, Rotation );
			dust.X = Y * Radius;
			dust.Y = Z * Radius;
			dust.Z = X * ParticleRange;
			dust.Size = ParticleSize;
			dust.Type = ParticleType;

			if( bParticlesFront && bParticlesBack )
				dust.Acceleration.X  = 0;	// use these codes to determine where particles can be
			else if( bParticlesFront )
				dust.Acceleration.X = 1;
			else
				dust.Acceleration.X = -1;
		}
	}
	else
	{
		if( Region.Zone != Level.Player.Region.Zone && bZoneBased )
		{
			dust.Destroy();
			dust = None;
			return;
		}
		else if( VSize( Level.Player.Location - Location ) > ParticleRange * 3 )
		{
			dust.Destroy();
			dust = None;
			return;
		}
		else
		{
			if( bCycle )
				dust.Acceleration.Z = 2 * ParticleSpeed * ActiveSpeed / Abs( Speed + Speed2 );
			else
				dust.Acceleration.Z = ParticleSpeed * ActiveSpeed / Abs( Speed );
			dust.SeedLocation = X; // the axis of the fan
		}
	}
}

/*************************************************************************************************************
  FUNCTION:     UpdateRotation
  DESCRIPTION:  Change Rotation
*************************************************************************************************************/
function UpdateRotation( float deltaTime )
{
	local rotator Rot;
	Rot = Rotation;
	Rot.Roll += ActiveSpeed * 65535.0 * deltaTime;
	SetRotation( Rot );
}

/*************************************************************************************************************
  FUNCTION:     UpdateSpeed
  DESCRIPTION:  Increase / Decrease Speed if necessary
*************************************************************************************************************/
function UpdateSpeed( float deltaTime )
{
	local float pitch;

	if( ! bRotating )	// bring fan to a stop
	{
		if( ActiveSpeed == 0 )
			return;
		else if( ActiveSpeed > 0 )
		{
			ActiveSpeed -= SpeedChange * deltaTime;
			if( ActiveSpeed < 0 )
				ActiveSpeed = 0;
		}
		else if( ActiveSpeed < 0 )
		{
			ActiveSpeed += SpeedChange * deltaTime;
			if( ActiveSpeed > 0 )
				ActiveSpeed = 0;
		}
	}
	else if( bCycle ) // are we cycling
	{
		if( bCycleUp )
		{
			ActiveSpeed += SpeedChange * deltaTime;
			// once we clear maximum of the two speeds, switch
			if( ActiveSpeed > Speed && ActiveSpeed > Speed2 )
			{
				if( bTriggerCycle )
				{
					if( Speed > Speed2 )
						ActiveSpeed = Speed;
					else
						ActiveSpeed = Speed2;
				}
				else
					bCycleUp = false;
			}
		}
		else
		{
			ActiveSpeed -= SpeedChange * deltaTime;
			// once we clear minimum of the two speeds, switch
			if( ActiveSpeed < Speed && ActiveSpeed < Speed2 )
			{
				if( bTriggerCycle )
				{
					if( Speed < Speed2 )
						ActiveSpeed = Speed;
					else
						ActiveSpeed = Speed2;
				}
				else
					bCycleUp = true;		
			}
		}
	}
	else // bring fan to speed
	{
		if( ActiveSpeed != Speed )
		{
			if( ActiveSpeed < Speed )
			{
				ActiveSpeed += SpeedChange * deltaTime;
				if( ActiveSpeed > Speed )
					ActiveSpeed = Speed;
			}
			else
			{
				ActiveSpeed -= SpeedChange * deltaTime;
				if( ActiveSpeed < Speed )
					ActiveSpeed = Speed;
			}
		}
	}

	SoundVolume = MaxWindVolume * 255;

	if( ActiveSpeed == 0.0 )
		AmbientSound = None;
	else
		AmbientSound = FanSound;

	pitch = 64.0 + 50 * Abs( ActiveSpeed );
	if( pitch < 20 )
		pitch = 20;
	if( pitch > 255 )
		pitch = 255;
	SoundPitch = pitch;
}

/*************************************************************************************************************
  FUNCTION:     Destroyed
  DESCRIPTION:  
*************************************************************************************************************/
function Destroyed()
{
	if( dust != None )
		dust.Destroy();
	dust = None;
}

/*************************************************************************************************************
  FUNCTION:     TakeDamage
  DESCRIPTION:  
*************************************************************************************************************/
function TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation, Vector momentum, name damageType)
{
	if( !bExplodes )
		return;

	Health -= NDamage;

	if( Health <= 0 )
		BlowUp();
}

