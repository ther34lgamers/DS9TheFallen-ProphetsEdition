/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_CardassianWallTurretMuzzleFlash
*
*  Author        Michel de Messieres
*
*  Date          99-09-13
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_CardassianWallTurretMuzzleFlash expands CTV_Quad;

#exec TEXTURE IMPORT NAME=DS9_CardassianWallTurretMuzzleFlash FILE=Textures\DS9_CardTurretImpactHalo.pcx GROUP=Skins Mips=Off Mask=Off Flags=2


var float SizeVelocity;
Var float SizeAcceleration;

var float FadeVelocity;
var float FadeAcceleration;

/*****************************************************************************
  STATE:        Astate
  DESCRIPTION:
  REVISIONS:    99-09-19 Michel  -started-
*****************************************************************************/
auto state Astate
{
    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:  the sprite gets bigger
      REVISIONS:    99-09-19 Michel -started-
    *****************************************************************************/
    function Tick(float DeltaTime)
    {
		DrawScale    += SizeVelocity * DeltaTime;
		SizeVelocity += SizeAcceleration * DeltaTime;

		ScaleGlow += FadeVelocity * DeltaTime;

		if(ScaleGlow < 0.0)
		   Destroy();

		LightBrightness = 255 * ScaleGlow;
		AmbientGlow = 255 * ScaleGlow;
	}
}


/*****************************************************************************
  STATE:        PostBeginPlay
  DESCRIPTION:
  REVISIONS:    99-09-13 Michel  -started-
*****************************************************************************/
function PostBeginPlay()
{
	local rotator Rotate;
	local vector NewLoc;

	Rotate = Rotation;
	// Rotate.Yaw += FRand() * 64000;
	// Rotate.Pitch += FRand() * 64000;
	Rotate.Roll += FRand() * 64000;
	SetRotation( Rotate );

	NewLoc = Location;
	NewLoc.X += FRand() * 2 - 1;
	NewLoc.X += FRand() * 2 - 1;
	NewLoc.X += FRand() * 2 - 1;
	SetLocation( NewLoc );

	FadeVelocity     = -16.0;
	SizeVelocity     =  1.0;
	SizeAcceleration = 600.0;
}

/*****************************************************************************
  STATE:        defaultproperties
  DESCRIPTION:
  REVISIONS:    99-09-25 Michel  -started-
*****************************************************************************/
