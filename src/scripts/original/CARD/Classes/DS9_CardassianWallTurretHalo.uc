/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_CardassianWallTurretHalo
*
*  Author        Michel de Messieres
*
*  Date          99-09-13
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_CardassianWallTurretHalo expands CTVE_Sprite;

#exec TEXTURE IMPORT NAME=DS9_CardassianWallTurretHalo FILE=Textures\DS9_CardTurretImpactHalo.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

var float SizeVelocity;
Var float SizeAcceleration;

var float FadeVelocity;
var float FadeAcceleration;

/*****************************************************************************
  FUNCTION:     Tick
  DESCRIPTION:  the sprite gets bigger
  REVISIONS:    99-09-23 Michel -started-
*****************************************************************************/
function Tick(float DeltaTime)
{
    DrawScale    += SizeVelocity * DeltaTime;

    ScaleGlow += FadeVelocity * DeltaTime;

    if(ScaleGlow < 0.0)
            Destroy();

	LightBrightness = 255 * ScaleGlow;
	AmbientGlow = 255 * ScaleGlow;
}

/*****************************************************************************
  STATE:        PostBeginPlay
  DESCRIPTION:
  REVISIONS:    99-09-13 Michel  -started-
*****************************************************************************/
function PostBeginPlay()
{
	FadeVelocity     = -16.0;
	SizeVelocity     =  4.0;
	SizeAcceleration = 600.0;
}

/*****************************************************************************
  STATE:        defaultproperties
  DESCRIPTION:
  REVISIONS:    99-09-25 Michel  -started-
*****************************************************************************/
