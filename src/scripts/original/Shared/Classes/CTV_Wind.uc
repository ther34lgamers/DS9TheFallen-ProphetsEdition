/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_Wind
*
*  Author        Michel de Messieres
*
*  Date          00-02-16
*
*  Portability   Platform dependent (unreal)
*
*  Description   Wind cycles between WindA and WindB
*
*********************************************************************************/

class CTV_Wind expands ZoneInfo;

/*********************************************************************************
  Editable Variables
**********************************************************************************/
var( CTV_Wind ) vector  WindA;					// mag will be controlled by maxwind and min wind
var( CTV_Wind ) vector  WindB;					// mag will be controlled by maxwind and min wind
var( CTV_Wind ) float   PhaseTime;				// total time for 1 cycle
var( CTV_Wind ) bool    bParticles;				// do we show particles 
var( CTV_Wind ) float   ParticleSpeedRatio;		// adjusts particle speed to wind speed
var( CTV_Wind ) float   ParticleSize;			// size of particles
var( CTV_Wind ) class<actor> ParticleType;		// Actor type to generate (Default = CTV_ExplosionSmoke)
var( CTV_Wind ) sound	WindSound;				// what wind sound do we play as ambient sound
var( CTV_Wind ) float	MaxWindVolume;			// the max volume 0-1
var( CTV_Wind ) float	MinWindVolume;			// the min volume 0-1

/*********************************************************************************
  Internal Variables
**********************************************************************************/
var float TimeCount;
var CTV_WindParticles Particles;
var float MaxWindMag;

/*****************************************************************************
  STATE:     Activated
*****************************************************************************/
state Activated
{
	function Tick( float deltaTime )
	{
		local rotator rot;

		TimeCount += deltaTime;
		if( TimeCount > PhaseTime )
			TimeCount = 0;
		// set the new wind speed
		UpdateWind( 3.14 * TimeCount / PhaseTime );
	}

	begin:
		log( "CTV_Wind Activated" );
		AmbientSound = WindSound;

		MaxWindMag = Max( VSize( WindA ), VSize( WindB ) );

		if( Particles == None && bParticles )
		{
			log( "CTV_Wind Creating Particles" );
			Particles = Spawn( class'CTV_WindParticles', self,, Location, );	
			Particles.Ratio = ParticleSpeedRatio;
			Particles.Size = ParticleSize;
			Particles.SizeVariance = ParticleSize / 5;
			if( ParticleType != None )
				Particles.Type = ParticleType;
			log( "CTV_Wind Triggering Particles" );
			Particles.Trigger( self, None );
		}
}

/*****************************************************************************
  STATE:     Activated
*****************************************************************************/
auto state Dormant
{
	ignores tick;

	begin:
		log( "CTV_Wind Dormant" );

		AmbientSound = None;
		if( Particles != None )
			Particles.MaxGenerated = Particles.Generated;
		Particles = None;
}

/*****************************************************************************
  FUNCTION:     UpdateWind
*****************************************************************************/
function UpdateWind( float phase )
{
	local float phase2;

	if( phase < 0 )
		phase += 3.14;
	if( phase > 3.14 )
		phase -= 3.14;

	phase2 = phase + 3.14 / 2;
	if( phase2 > 3.14 )
		phase2 -= 3.14;

	ZoneVelocity = WindA * Sin( phase ) + WindB * Sin( phase2 );

	if( Particles != None )
		Particles.WindMag = ZoneVelocity;

	SoundVolume = MaxWindVolume * 255.0 * VSize( ZoneVelocity ) / MaxWindMag; // set the ambient volume
	if( SoundVolume < 255.0 * MinWindVolume )
		SoundVolume = 255.0 * MinWindVolume;	// minimize it

	SetLocation( Level.Player.Location );
}

/*****************************************************************************
  EVENT:     ActorEntered
*****************************************************************************/
event ActorEntered( actor Other )
{
	log( "ActorEntered " $Other );
	if( Other == Level.Player )
		GotoState( 'Activated' );
}

/*****************************************************************************
  EVENT:     ActorLeaving
*****************************************************************************/
event ActorLeaving( actor Other )
{
	log( "ActorLeaving " $Other );
	if( Other == Level.Player )
		GotoState( 'Dormant' );
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
