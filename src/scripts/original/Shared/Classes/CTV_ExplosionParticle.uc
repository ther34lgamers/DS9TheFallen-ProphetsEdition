/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_ExplosionParticle
*
*  Author        Michel de Messieres
*
*  Date          99-09-21
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/

class CTV_ExplosionParticle expands Actor;

/******************
Editable Variables
*******************/

var float	TwistDegree;	// 0.0 - 1.0  -  Default 0.5  - Higher makes it spiral more
var bool	bTrail;			// does this particle leave a trail - Default True
var bool	bSpin;			// Default = True
var float	LifeSpan;		// how long the particle survives - Default 2.0 
var float	BurstPower;		// how far particle flies - Default = 300
var float	SourceVariation;// how far origins can deviate - Default = 10
var float	TrailSpeedLag;	// percentage of source velocity trail retains
var vector	TrailForce;		// force applied to trail
var bool	bSpout;			// should smoke spout out in rotation direction, not speed direction - Default False
var bool    bRandomSize;	// should size be randomized
var float   TrailSize;		// size of trail
var float   DeltaTrailSize;	// how fast trail grows / shrinks
var float   TrailLife;		// how long trail survives

var enum EBurstType
{
	Burst_Random,		// all directions - if on floor, particles will bounce straight up
	Burst_Up,			// favors directly up
	Burst_Side		    // favors to the sides
} BurstStyle;			// affects initial velocity of particle - Default Burst_Random

/******************
Internal Variables
*******************/
var	float			EffectTime;		// how long effect has been alive
var	rotator			Spin;			// how fats particle spins
var	vector			TwistForce;		// used by ApplyTwist() cross product for spin effect
var	bool			bDidSetUp;		// need to pass once to handle changes made externally to variables
var	class<actor>	TrailType;		// Actor type to generate for particle trail	
var	class<actor>	Type;			// Actor type to generate for flying particle
var	CTV_ExplosionTrail TheTrail;	// the trailing smoke/fire

var bool            bSprite;

#exec TEXTURE IMPORT NAME=ParticleRedSmoke FILE=Textures\DS9_FirePuff.pcx GROUP=Explosions Mips=Off Mask=Off Flags=2

/*****************************************************************************
  STATE:        SetUp
  DESCRIPTION:
  REVISIONS:    99-09-20 Michel  -started-
*****************************************************************************/
function SetUp()
{
	if( bDidSetUp )
		return;
	bDidSetUp = True;

	if( bSprite )
	{
		DrawType = DT_Sprite;
		Texture = Texture'ParticleRedSmoke';
		Style = STY_Translucent;
	}

	switch( BurstStyle )
	{
		case Burst_Random:
			DetermineVelocity( false, false );
			Velocity.Z = Abs( Velocity.Z ); // temp until bounce works
			break;
		case Burst_Side:
			DetermineVelocity( true, false );
			Velocity.Z *= 0.5;
			break;
		case Burst_Up:
			DetermineVelocity( false, true );
			Velocity.X *= 0.5;
			Velocity.Y *= 0.5;
			break;
		default:
			BroadCastMessage( "Bad BurstStyle in CTV_ExplosionParticle.uc" );
			break;
	}

	SetLocation( Location + VRand() * SourceVariation ); // give it a shift

	if( bTrail )
	{
		TheTrail = Spawn( class'CTV_ExplosionTrail', self,, Location, Rotation );
		TheTrail.Rate = 0.05;
		TheTrail.ActorLifeSpan=TrailLife;
		TheTrail.ActorLifeSpanVariance = TrailLife/4;
		TheTrail.Type = TrailType;
		TheTrail.Size = TrailSize;
		TheTrail.SizeVariance = TrailSize / 4;
		TheTrail.DeltaSize = DeltaTrailSize;
		TheTrail.ActorLifeSpan = TrailLife;
	}
	else
		TheTrail = None;

	if( bSpin )	// init the random particle spin
	{
		Spin.Yaw   = 64000 * FRand();
		Spin.Pitch = 64000 * FRand();
		Spin.Roll  = 64000 * FRand();
	}

	TwistForce = VRand();	// init a field force for use by the ApplyTwist function

	if( bRandomSize )
		DrawScale = DrawScale / 2.0 + FRand() * DrawScale / 2.0;
}

/*****************************************************************************
  STATE:        Tick
  DESCRIPTION:
  REVISIONS:    99-09-20 Michel  -started-
*****************************************************************************/
function Tick( float DeltaTime )
{
	SetUp();

	EffectTime += DeltaTime;

	if ( EffectTime > LifeSpan ) 
		Destroy();

	SetRotation( Rotation + Spin * DeltaTime );

	if( TheTrail != None )
	{
		if( !bSpout )
			TheTrail.SetRotation( rotator(Velocity) );
		else
			TheTrail.SetRotation( Rotation );

		TheTrail.Speed = VSize( Velocity ) * TrailSpeedLag;

		TheTrail.SetLocation( Location );
	}

	ApplyTwist( DeltaTime );
}


/*****************************************************************************
  FUNCTION:     ApplyTwist
  DESCRIPTION:
  REVISIONS:    99-09-22 Michel  -started-
*****************************************************************************/
function ApplyTwist( float DeltaTime )
{
	// apply a cross product force to obtain a cork screw effect in the motion
	// c = v x F
	
	local vector v, c, f;
	local float Mag, PostMag;

	if( TwistDegree == 0 )
		return;

	Mag = VSize( Velocity );

	v = Velocity / Mag;
	f = TwistForce;

	c.X = f.Y * v.Z - f.Z * v.Y;
	c.Y = f.Z * v.X - f.X * v.Z;
	c.Z = f.X * v.Y - f.Y * v.X;

	c *= 2500 * DeltaTime * TwistDegree;

	Velocity += c;

	PostMag = VSize( Velocity );
	Velocity *= Mag / PostMag; // restore original velocity mag
}


/*****************************************************************************
  FUNCTION:     Destroyed
  DESCRIPTION:	Makes velocity but avoids low values
  REVISIONS:    99-09-22 Michel  -started-
*****************************************************************************/
function Destroyed()
{
	if( TheTrail != None )
		TheTrail.Destroy();

//	if( TheParticle != None )
//		TheParticle.Destroy();
}

/*****************************************************************************
  FUNCTION:     DetermineVelocity
  DESCRIPTION:	Makes velocity but avoids low values
  REVISIONS:    99-09-22 Michel  -started-
*****************************************************************************/
function DetermineVelocity( bool XYImportant, bool ZImportant )
{
	local float MinPwr, MaxPwr;
	local float Mag;

	MinPwr = BurstPower / 2;
	MaxPwr = BurstPower;

	if( XYImportant )
	{
		// make sure total mag of xy is greater than minpwr
		Velocity.X = 0.1 + FRand() * ( MaxPwr - 0.1 );
		Velocity.Y = 0.1 + FRand() * ( MaxPwr - 0.1 );

		Mag = Sqrt( Velocity.X*Velocity.X + Velocity.Y*Velocity.Y );
		Velocity /= Mag;
		Mag = MinPwr + FRand() * ( MaxPwr - MinPwr );
		Velocity *= Mag;
	}
	else
	{
		Velocity.X = 0.1 + FRand() * ( MaxPwr - 0.1 );
		Velocity.Y = 0.1 + FRand() * ( MaxPwr - 0.1 );
	}

	if( ZImportant )
		Velocity.Z = MinPwr + FRand() * ( MaxPwr - MinPwr );
	else
		Velocity.Z = 0.1 + FRand() * ( MaxPwr - 0.1 );

	// make direction random
	if( FRand() < 0.5 )
		Velocity.X *= -1;

	if( FRand() < 0.5 )
		Velocity.Y *= -1;

	if( FRand() < 0.5 )
		Velocity.Z *= -1;

	if( !XYImportant && !ZImportant )
	{
		// check for small velocities
		Mag = Sqrt( Velocity.X*Velocity.X + Velocity.Y*Velocity.Y + Velocity.Z*Velocity.Z );
		Velocity /= Mag;
		Mag = MinPwr + FRand() * ( MaxPwr - MinPwr );
		Velocity *= Mag;
	}
}

/*****************************************************************************
  FUNCTION:     HitWall
  DESCRIPTION:	Push fire and particle away form the wall
  REVISIONS:    99-09-22 Michel  -started-
*****************************************************************************/
event HitWall( vector HitNormal, actor Wall)
{
	local Vector n;
	local float mag;

	n = HitNormal;

	n /= VSize( n );

	n *= 100 + FRand() * 50;

	Velocity += n;

	// if we are hitting mostly flat surface, kill faster
	if( n.z > Abs( n.x ) + Abs( n.y ) )
		EffectTime += EffectTime * 0.2; // not deltatimed but who cares
}

/*****************************************************************************
  STATE:        defaultproperties
  DESCRIPTION:
  REVISIONS:    99-09-20 Michel  -started-
*****************************************************************************/
