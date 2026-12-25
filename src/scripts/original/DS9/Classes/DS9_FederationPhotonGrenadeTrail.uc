/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FederationPhotonGrenadeTrail
*
*  Author        Michel de Messieres
*
*  Date          00-01-03
*
*  Portability   Platform dependent (unreal)
*
*  Description	
*
*********************************************************************************/
class DS9_FederationPhotonGrenadeTrail expands CTV_ExplosionTrail;

#exec TEXTURE IMPORT NAME=DS9_FederationPhotonGrenadeTrail1 FILE=Textures\FedGLSmoke01.pcx GROUP=Skins Mips=Off Mask=Off Flags=2
#exec TEXTURE IMPORT NAME=DS9_FederationPhotonGrenadeTrail2 FILE=Textures\FedGLSmoke02.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

var bool cycleTex;

function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{	
	MM.Location -= Owner.Velocity * FrameSpeed * FRand();

	MM.Velocity = Owner.Velocity * 0.5;

	MM.Acceleration = Vect( 0, 0, 100 );
	MM.Acceleration.Z += FRand() * 100;
	MM.Acceleration += VRand() * 50;

	MM.ScaleGlow = 0.3;

	if( cycleTex )
		MM.Texture = Texture'DS9_FederationPhotonGrenadeTrail1';
	else
		MM.Texture = Texture'DS9_FederationPhotonGrenadeTrail2';

	cycleTex = !cycleTex;
}

