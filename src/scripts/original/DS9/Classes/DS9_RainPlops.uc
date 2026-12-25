/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_RainPlops
*
*  Author        Michel de Messieres
*
*  Date          99-12-01
*
*  Portability   Platform dependent (unreal)
*
*  Description   Management class for rain, snow, hail, typhoons ...
*
*********************************************************************************/

class DS9_RainPlops expands CTVE_Generator;

/*****************************************************************************
  FUNCTION:     PostBeginPlay   
  DESCRIPTION:  Override to speed things up
*****************************************************************************/
function PostBeginPlay()
{
	CreateInitialActor();
}

/*****************************************************************************
  FUNCTION:     Generate   
  DESCRIPTION:  Override to speed things up
*****************************************************************************/
function CustomGenerate( Vector theLoc )
{
	local CTVE_MultiMesh MM;

	MM = InitialActor.NewMultiMesh();

	MM.Velocity = Vect( 0,0,100 );
	MM.Acceleration = Vect( 0,0,-500 );

	MM.Location = theLoc;
	MM.DrawScale = Size + SizeVariance * FRand();
	MM.LifeSpan = ActorLifeSpan + FRand() * ActorLifeSpanVariance;

	Generated++;
	TimeToGenerate = Rate + RateVariance * FRand();
}

/*****************************************************************************
  FUNCTION:     Generate   
  DESCRIPTION:  this is now just dudified
*****************************************************************************/
function Generate()
{
	Generated++;
	TimeToGenerate = Rate + RateVariance * FRand();
}

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:
  REVISIONS:    99-12-01 Michel  -started-
*****************************************************************************/
