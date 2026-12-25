/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_M4L3_OreProcessorParticle
*
*  Author        Michel de Messieres
*
*  Date          99-09-1
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/

class DS9_M4L3_OreProcessorParticle expands DS9_M4L3_OreProcessorClasses;

var float ZVelocity;		// current rate of up or down
var float Angle;			// current angle
var float EnergyBase;		// adjustment to manager's energy
var float Energy;			// current energy - always goes back to energy base
var float Radius, R;		// the radius we are spinning on
var float ZHeight;			// height of particle in cyclinder		
var int   Index;			// which particle we are in manager array
var float OriginalScale;	// the original draw scale
var float  EffectTime;

var CTV_ExplosionTrail SmokeTrail;  

var DS9_M4L3_OreProcessor Manager;

var float DrawSizeCycle;

// #exec OBJ LOAD FILE=..\Textures\DS9OreShaftFX.utx

/*****************************************************************************
  FUNCTION      PostBeginPlay
  DESCRIPTION:  secondary constructor
  REVISIONS:    99-09-01 Michel  -started-
*****************************************************************************/
function PostBeginPlay()
{
	Manager = DS9_M4L3_OreProcessor ( owner );

	Radius = Manager.Radius / 3 * FRand() + 60;
	Radius = 40 + FRand() * 80;
	R = Radius;

	Angle  = FRand() * 6.28;
	EnergyBase = FRand() + 0.5;  // 0.5-1.5
	Energy = EnergyBase;

	ZHeight = FRand() * Manager.Height + FRand() * 50;
	ZVelocity = FRand() * 8 + 1;
	if( FRand() < 0.5 )
		ZVelocity *= -1;

	DrawScale = ( FRand() + 0.5 ) / 4.0;
	OriginalScale = DrawScale;

return;

	SmokeTrail = Spawn( class'CTV_ExplosionTrail', self,, Location, Rotation );
	SmokeTrail.Rate = 0.01;
	SmokeTrail.Size = 0.003;
	SmokeTrail.SizeVariance = 0.001;
	SmokeTrail.Type = Class'CTV_ExplosionRedSmoke';
	SmokeTrail.Forces.Z = 100;
	SmokeTrail.ActorLifeSpan = 0.03;
}

/*****************************************************************************
  FUNCTION      DeterminePosition
  DESCRIPTION:  sets the position from Angle and ZHeight
  REVISIONS:    99-09-01 Michel  -started-
*****************************************************************************/
simulated function DeterminePosition()
{
	local vector Offset;
	local float SinOffset, TheSin, SinOffset2, TheSin2;
	local float Speed;
	local vector lastPos;

	lastPos = Location;

	SinOffset = ZHeight - Manager.SinOffset;
	SinOffset /= Manager.Height;
	SinOffset *= 6.28 * 3;
	TheSin = Sin( SinOffset );

	SinOffset2 = ZHeight - Manager.SinOffset2;
	SinOffset2 /= Manager.Height;
	SinOffset2 *= 6.28 * 3;
	TheSin2 = Sin( SinOffset2 );
	
	TheSin += 1;
	TheSin2 += 1;

	TheSin /= 2;
	TheSin2 /= 2;

	R = Radius * ( TheSin + TheSin2 ) + 20 + ZHeight/6;
	if( R < 40 )
		R = 40;

	if( R > 130 )
		R = 130; // don't leave field

	Offset.X = R * Cos( Angle );
	Offset.Y = R * Sin( Angle );
	Offset.Z = ZHeight;

	SetLocation( Offset + Manager.Base );

	Speed = VSize( Location - lastPos );

	DrawSizeCycle = FRand();
}

/*****************************************************************************
  FUNCTION:     Tick
  DESCRIPTION:  event called every frame so we can setup the animation
  REVISIONS:    99-09-01 Michel  -started-
*****************************************************************************/
event Tick( float Delta )
{
	local float OffCenter, DeltaAngle, RadiusFactor, Range;
	local vector OldPos;

/***************

	EffectTime += Delta;

	if( EffectTime > 6 )
		Destroy();

	OldPos = Vect(0,0,0);
	SetLocation( OldPos );
	return;

****************/

	if( Manager == None )
		return;

	EffectTime += Delta;

	OldPos = Location;

	RadiusFactor = 2500 / ( R * R );

	DeltaAngle = Manager.Energy * Energy * RadiusFactor * 0.3;

	if( DeltaAngle > 7 )
		DeltaAngle = 7;

	if( DeltaAngle < 2 )
		DeltaAngle = 2;

	if( ZVelocity > 3 && EffectTime > 1.6 )
		ZVelocity -= Delta * 3;

	ZHeight += ZVelocity + Delta;
	Angle += DeltaAngle * Delta;

	// gradually return to EnergyBase
	if( Energy > EnergyBase )
		Energy -= Energy * Delta;
	else
		Energy += Energy * Delta;

	ScaleGlow = Energy / 1.5; // 1.5 is max EnergyBase

	DrawSizeCycle += FRand() * Delta / 3;

	if( DrawSizeCycle > 1 )
		DrawSizeCycle = -1;

	DrawScale = OriginalScale * ABS( DrawSizeCycle );


	// adjust z velocity to keep them floating

	ScaleGlow = ( 6 - EffectTime ) / 6;

	if( Manager.ShuttingDown )
	{
		ZVelocity -= 1 * Delta;

		if( ZHeight < Manager.LowZ )
			Destroy();
	}
	else
	{
		Range = Manager.HighZ - Manager.LowZ;
		OffCenter = ZHeight - Range / 2;
		OffCenter /= Range/2;
	
		if( Abs( OffCenter ) > Range / 4 )
			OffCenter *= 2;	
		
		if( Abs( OffCenter ) > Range / 3 )
			OffCenter *= 2;

		ZVelocity += -0.3 * OffCenter * FRand() * Delta;
	}

	DeterminePosition();  // place it on it's position

	Velocity = Location - OldPos;

//	SmokeTrail.Speed = VSize( Velocity ) / 4;
//	SmokeTrail.SetRotation( rotator(Velocity) );

	if( EffectTime > 6 )
		Destroy();
}

/*****************************************************************************
  FUNCTION:     Destroyed
  DESCRIPTION:  
  REVISIONS:    99-09-01 Michel  -started-
*****************************************************************************/
function Destroyed()
{
	Manager.Particle[Index] = None;
//	SmokeTrail.Destroy();
}

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:  
  REVISIONS:    99-09-01 Michel  -started-
*****************************************************************************/
