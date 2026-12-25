/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         ARD_ExplosionSmallBlue
*
*  Author        Simon Hallam
*
*  Date          00-03-12
*********************************************************************************/

class ARD_ExplosionSmallBlue expands CTV_Quad;

#exec TEXTURE IMPORT NAME=ArdExplosionSmallBlueFlic FILE=Textures\JemSM01.flc

var CTVE_MultiMesh StationaryMM, CameraFacingMM;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
*****************************************************************************/
function PostBeginPlay()
{
    Spawn( class'DS9_ExplosionSound', self,, location, rotation);

	FliTexture(Texture).Mode = Play_Once;

    SetLocation( Location + vector(Rotation) * 16.0 );

    StationaryMM   = NewMultiMesh();
    CameraFacingMM = NewMultiMesh();

	StationaryMM.Rotation = Rotator( Vect( 0, 0, 1 ) );
}

/*****************************************************************************
  STATE:        Explode
*****************************************************************************/
auto state Explode
{
	function Tick( float deltaTime )
	{
        CameraFacingMM.Rotation = rotator( Level.Player.OldCameraLocation - Location);

	    if( FliTexture(Texture).Mode == Play_Stop )
		   	Destroy();
	}
}

