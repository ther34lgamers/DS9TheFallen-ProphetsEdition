/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_ExplosionRing
*
*  Author        Michel de Messieres
*
*  Date          99-09-22
*
*  Portability   Platform dependent (unreal)
*
*  Description   Explosion ring: Growing spinning ring of sprites / particles
*
*********************************************************************************/

class CTV_ExplosionRing expands CTVE_Generator;

/*****************
Editable Variables
*****************/
var() float	Radius;			// the starting radius
var() float	ExpandSpeed;	// how fast the radius is expanding
var() float DeltaAngle;		// how fast we spin around center - in radians
var() float	RisingSpeed;	// speed we float up off the floor
var() float GrowLevel;		// how fast ring grows

/*****************************************************************************
  FUNCTION      TickMultiMesh
  DESCRIPTION:  
  REVISIONS:    99-09-28 Michel  -started-
*****************************************************************************/
function TickMultiMesh( CTVE_MultiMesh MM, float DeltaTime )
{	
	MM.Angle += DeltaAngle * DeltaTime / Radius;

	while( MM.Angle > 6.28 )
		MM.Angle -= 6.28;

	// set the position in the ring
	MM.Location.X = Radius * Cos( MM.Angle ) + Location.X;
	MM.Location.Y = Radius * Sin( MM.Angle ) + Location.Y;
	MM.Location.Z = Location.Z;

	MM.DrawScale += DeltaTime * GrowLevel;
}

/*****************************************************************************
  FUNCTION      SetUpMultiMesh
  DESCRIPTION:  
  REVISIONS:    99-09-28 Michel  -started-
*****************************************************************************/
function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{
	MM.Angle = float(Index) / float(MaxGenerated) * 6.28; // position in ring

	// set the position in the ring
	MM.Location.X = Radius * Cos( MM.Angle ) + Location.X;
	MM.Location.Y = Radius * Sin( MM.Angle ) + Location.Y;
	MM.Location.Z = Location.Z;
}

/*****************************************************************************
  STATE:        Tick
  DESCRIPTION:
  REVISIONS:    99-09-29 Michel  -started-
*****************************************************************************/
event Tick( float DeltaTime )
{
	local Vector NewLoc;

	Super.Tick( DeltaTime );

	NewLoc = Location;
	NewLoc.Z += RisingSpeed * DeltaTime;

	Radius += ExpandSpeed * DeltaTime;

	SetLocation( NewLoc );
}

/*****************************************************************************
  STATE:        DefaultProperties
  DESCRIPTION:
  REVISIONS:    99-09-29 Michel  -started-
*****************************************************************************/
