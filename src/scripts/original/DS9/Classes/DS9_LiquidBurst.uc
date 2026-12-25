/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_LiquidBurst
*
*  Author        Michel de Messieres
*
*  Date          99-10-04
*
*  Portability   Platform dependent (unreal)
*
*  Description   spawns burst of liquid drops
*
*********************************************************************************/

class DS9_LiquidBurst expands effects;

var() class<actor> LiquidType;	// class to spawn 

var bool bBurst;				// do these drops burst into smaller drops
var bool bDirectional;			// does this burst have a direction
var float Speed;				// speed of drops
var float DropSize;				// how big drops are
var float DropSizeVariance;		// range of variance in size of drops
var	float DropLife;				// how long drops live
var float DropLifeVariance;		// varianc in drop life
var() int	NumDrops;			// how many drops
var int   Detail;				// how many meshes in each drop
var float LocationVariance;		// how far from center to spawn drops

/*****************************************************************************
  STATE:        Run
  DESCRIPTION:  
  REVISIONS:    99-11-06 Michel  -started-
*****************************************************************************/
auto state Run
{
	begin:
		Burst();
		Destroy();
}

/*****************************************************************************
  FUNCTION:     Burst
  DESCRIPTION:  Creates a burst of blood trails
  REVISIONS:    99-11-06 Michel  -started-
*****************************************************************************/
function Burst()
{
	local int n;
	local DS9_LiquidDrop drop;
	local vector baseVelocity;


	if( bDirectional )
	{
		baseVelocity = Vector( Rotation );
		baseVelocity *= Speed / VSize( baseVelocity );
	}
	else
		baseVelocity = Vect(0,0,0);

	for( n = 0; n < NumDrops; ++n )
	{

		drop = Spawn( class'DS9_LiquidDrop',,, Location + VRand() * LocationVariance, );
		drop.Type = LiquidType;

		drop.Velocity = baseVelocity + VRand() * Speed;

		drop.Acceleration = Vect( 0,0,-300 );	// apply gravity to drops
		drop.Size = FRand() * DropSizeVariance + DropSize;
		drop.bBurst = bBurst;
		drop.ActorLifeSpan = DropLife + FRand() * DropLifeVariance;
		drop.MaxGenerated = Detail;
	}
}

/*****************************************************************************
  STATE:        DefaultProperties
  DESCRIPTION:
  REVISIONS:    99-09-29 Michel  -started-
*****************************************************************************/
