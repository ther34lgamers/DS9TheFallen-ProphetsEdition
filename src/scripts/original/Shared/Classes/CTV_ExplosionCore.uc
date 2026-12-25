/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_ExplosionCore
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

class CTV_ExplosionCore expands CTVE_Generator;

/******************
Editable Variables
******************/
var() float	Radius;			// the starting radius
var() float	ExpandSpeed;	// how fast the radius is expanding
var() float DeltaAngle;		// how fast we spin around center - in radians
var() float	RisingSpeed;	// speed we float up off the floor

/*****************************************************************************
  FUNCTION      TickMultiMesh
  DESCRIPTION:  
  REVISIONS:    99-09-28 Michel  -started-
*****************************************************************************/
function TickMultiMesh( CTVE_MultiMesh MM, float DeltaTime )
{	
	MM.Use1 += DeltaAngle * DeltaTime;
	MM.Use2 += DeltaAngle * DeltaTime;
	MM.Use3 += DeltaAngle * DeltaTime;

	while( MM.Use1 > 6.28 )
		MM.Use1 -= 6.28;
	while( MM.Use2 > 6.28 )
		MM.Use2 -= 6.28;
	while( MM.Use3 > 6.28 )
		MM.Use3 -= 6.28;

	// set the position in the ring
	MM.Location.X = Radius * Sin( MM.Use1 ) + Location.X;
	MM.Location.Y = Radius * Sin( MM.Use2 ) + Location.Y;
	MM.Location.Z = Radius * Sin( MM.Use3 ) + Location.Z;
}

/*****************************************************************************
  FUNCTION      SetUpMultiMesh
  DESCRIPTION:  
  REVISIONS:    99-09-28 Michel  -started-
*****************************************************************************/
function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{
	MM.Use1 = FRand() * 6.28; // rot x
	MM.Use2 = FRand() * 6.28; // rot y	
	MM.Use3 = FRand() * 6.28; // rot z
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
