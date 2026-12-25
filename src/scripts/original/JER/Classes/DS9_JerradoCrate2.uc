/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_JerradoCrate2
*
*  Author        Michel de Messieres
*
*  Date          99-09-22
*
*  Portability   Platform dependent (unreal)
*
*  Description
*
*********************************************************************************/

class DS9_JerradoCrate2 expands DS9_Drum;

#exec MESH C3DIMPORT MESH=DS9_JerradoCrate2 C3DFILE=MODELS\DS9_JerradoCrate2.c3d

#exec TEXTURE IMPORT NAME=DS9_JerradoCrate2Fragment FILE=Textures\DS9_JerradoCrate2_01.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

function PostBeginPlay()
{
	if( Contents == None )
		Contents = class'DS9.DS9_FederationPhaserRifleAmmo';

	Super.PostBeginPlay();
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
