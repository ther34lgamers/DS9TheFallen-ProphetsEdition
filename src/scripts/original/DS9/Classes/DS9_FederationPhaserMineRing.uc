/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FederationPhaserMineRing
* 
*  Author        Michel de Messieres
*
*  Date          99-12-16
* 
*  Portability   Platform dependent (unreal)
*
*  Description	 ring of energy that blows outward
*********************************************************************************/
class DS9_FederationPhaserMineRing expands CTV_Quad;
 
// #exec OBJ LOAD FILE=..\textures\DS9_FedPhseMine.utx

#exec TEXTURE IMPORT NAME=DS9_FederationPhaserMineRing FILE=Textures\FPMring.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

var float startZ;

/*****************************************************************************
  STATE:        Expanding
  DESCRIPTION:
  REVISIONS:    99-09-19 Michel  -started-
*****************************************************************************/
auto state Expanding
{
    function Tick(float DeltaTime)
    {
		local vector newLoc;

		DrawScale += 4.0 * DeltaTime;

		newLoc = Location;
		newLoc.Z = startZ - DrawScale * 14;
		SetLocation( newLoc );

		ScaleGlow -= 1.6 * DeltaTime;

		if( ScaleGlow < 0.0 )
		   Destroy();
	}

	function MakeFlat()
	{
		DesiredRotation.Roll    = 0;
		DesiredRotation.Pitch   = 65536 / 4;
		DesiredRotation.Yaw		= 0;
		SetRotation( DesiredRotation );
	}

	function BeginState()
	{
		startZ = Location.Z;
	}

	begin:
		MakeFlat();
}

/*****************************************************************************
  STATE:        defaultproperties
  DESCRIPTION:
  REVISIONS:    99-09-25 Michel  -started-
*****************************************************************************/
