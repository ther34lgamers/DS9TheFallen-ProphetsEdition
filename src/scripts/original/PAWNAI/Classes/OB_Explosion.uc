/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         OB_Explosion
*
*  Author        Paul Im
*********************************************************************************/

class OB_Explosion expands CTV_Quad;

#exec TEXTURE IMPORT NAME=OB_Explosion FILE=Textures\BF_Explo.flc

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
	//StationaryMM.ColorFilter = vect(1.0, 1.0, 0.0);

    CameraFacingMM = NewMultiMesh();
	//CameraFacingMM.ColorFilter = vect(1.0, 1.0, 0.0);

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

