/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_M4L3_OreProcessorPlasmaRing
*
*  Author        Michel de Messieres
*
*  Date          99-09-08 
*
*  Portability   Platform dependent (unreal)
*
*  Description	 Plasma Rings shoot up when ore falls on laser grid.
*********************************************************************************/

class DS9_M4L3_OreProcessorPlasmaRing expands DS9_M4L3_OreProcessorClasses;

/****************
Variables
****************/
var		float	VelocityZ;				// how fast ring is shooting up
var()   float   Acceleration;			// how fast ring accelerates up shaft
var		float	EffectTime;				// how long effect has been in place
var     bool	PlayedRingSound;		// did we request the ring effect sound
var		DS9_M4L3_OreProcessor Manager;

/******************
Load The Mesh
******************/
#exec MESH C3DIMPORT MESH=PlasmaRing C3DFILE=Models\DS9_M4L3_OreProcessor_PlasmaRing.c3d
#exec MESHMAP NEW MESHMAP=PlasmaRing MESH=PlasmaRing
#exec OBJ LOAD FILE=Textures\DS9OreShaftFX.utx PACKAGE=CARD.DS9OreShaftFX
#exec MESHMAP SETTEXTURE MESHMAP=PlasmaRing NUM=0 TEXTURE=OreShaftRing
#exec MESHMAP SETTEXTURE MESHMAP=PlasmaRing NUM=1 TEXTURE=OreShaftFX

/*****************************************************************************
  FUNCTION      PostBeginPlay
  DESCRIPTION:  secondary constructor
  REVISIONS:    99-09-21 Michel  -started-
*****************************************************************************/
function PostBeginPlay()
{
	local Rotator Rot;

	Manager = DS9_M4L3_OreProcessor ( owner );

	Rot.Yaw = 64000 / 16;	// Set Rotation to line up with shaft geometry
	Rot.Pitch = 0;
	Rot.Roll = 0;
	SetRotation( Rot );
}

/*****************************************************************************
  FUNCTION:     Tick
  DESCRIPTION:  event called every frame so we can setup the animation
  REVISIONS:    99-09-07 Michel  -started-
*****************************************************************************/
event Tick(float Delta)
{
	local Vector NewLocation;

	NewLocation = Location;
	NewLocation.Z += VelocityZ * Delta;
	SetLocation( NewLocation );

	ScaleGlow -= 0.9 * Delta; // fade faster as we gow higher
	if( ScaleGlow < 0 )
		ScaleGlow = 0;

	AmbientGlow = ScaleGlow * 255;
	LightBrightness = ScaleGlow * 255;

	LightBrightness = 0;

	VelocityZ += Acceleration * Delta;

	EffectTime += Delta;

	DrawScale += DrawScale * 0.4 * Delta;

	if( Location.Z > 0 && !PlayedRingSound ) // this position is hard coded right now
	{
		Manager.RequestRingSound();
		PlayedRingSound = True;
	}

	if( EffectTime > 4 )
		Destroy();
}

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:  
  REVISIONS:    99-09-07 Michel - started -
*****************************************************************************/
