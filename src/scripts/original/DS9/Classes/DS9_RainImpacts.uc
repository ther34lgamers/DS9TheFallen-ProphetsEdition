/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_RainImpacts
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

class DS9_RainImpacts expands CTVE_Generator;

#exec TEXTURE IMPORT NAME=DS9_RainSplash1 FILE=Textures\RainSplash_01.pcx GROUP=Skins Mips=Off Mask=Off Flags=2
#exec TEXTURE IMPORT NAME=DS9_RainSplash2 FILE=Textures\RainSplash_02.pcx GROUP=Skins Mips=Off Mask=Off Flags=2
#exec TEXTURE IMPORT NAME=DS9_RainSplash3 FILE=Textures\RainSplash_03.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

var DS9_RainPlops plops;
var int VaryPlop;

/*****************************************************************************
  FUNCTION:     PostBeginPlay   
  DESCRIPTION:  Override to speed things up
*****************************************************************************/
function PostBeginPlay()
{
	CreateInitialActor();
	CustomGenerate( Vect( 0,0,-999999 ) ); // to clear out stuff and set up
//	plops = Spawn( class'DS9_RainPlops', self,, Level.Player.Location + Vect( 0,0,200 ) ,  );
}

/*****************************************************************************
  FUNCTION:     Destroyed   
  DESCRIPTION:  
*****************************************************************************/
function Destroyed()
{
	if( plops != None )
		plops.Destroy();
}

/*****************************************************************************
  FUNCTION:     Generate   
  DESCRIPTION:  Override to speed things up
*****************************************************************************/
function CustomGenerate( Vector theLoc )
{
	local CTVE_MultiMesh MM;
	local vector loc;

	local actor result;

	local vector HitLocation, HitNormal;
	
	theLoc.Z = Level.Player.Location.Z - Level.Player.CollisionHeight;

	result = Trace( loc, hitNormal, theLoc - Vect( 0,0,100 ), theLoc + Vect( 0,0,100 ) , false, );

	if( result != Level )
		return;

	if( hitNormal.Z < 0.8 )
		return; // only works on flat surfaces

	MM = InitialActor.NewMultiMesh();

	MM.Location = loc;
	MM.DrawScale = Size;
	MM.LifeSpan = ActorLifeSpan;

	MM.ScaleGlow = 0.5;

	++VaryPlop;
	if( VaryPlop > 3 )
		VaryPlop = 0;

	if( VaryPlop == 1 )
		MM.Texture = Texture'DS9_RainSplash1';
	else if( VaryPlop == 2 )
		MM.Texture = Texture'DS9_RainSplash2';
	else 
		MM.Texture = Texture'DS9_RainSplash3';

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
