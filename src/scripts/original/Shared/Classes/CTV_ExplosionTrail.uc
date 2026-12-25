/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_ExplosionTrail
*
*  Author        Michel de Messieres
*
*  Date          99-09-21
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/

class CTV_ExplosionTrail expands CTVE_Generator;

var float FrameSpeed;

/******************
Editable Variables
*******************/
var float DeltaSize;	// how fast trail grows or fades

function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{	
	MM.Location -= Owner.Velocity * FrameSpeed * FRand();
	MM.Velocity = Owner.Velocity * 0.5;
}

/*****************************************************************************
  STATE:        Tick
  DESCRIPTION:
  REVISIONS:    99-09-20 Michel  -started-
*****************************************************************************/
function Tick( float DeltaTime )
{
	Super.Tick( DeltaTime );
	FrameSpeed = DeltaTime;
}

/*****************************************************************************
  STATE:        defaultproperties
  DESCRIPTION:
  REVISIONS:    99-09-22 Michel  -started-
*****************************************************************************/
