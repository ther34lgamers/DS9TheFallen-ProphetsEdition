/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FedIsolinearChipReaderBlueMossy
*
*  Author        Michel de Messieres
*
*  Date          99-12-12
*
*  Portability   Platform dependent (unreal)
*
*  Description   
*
*********************************************************************************/

class DS9_FedIsolinearChipReaderBlueMossy expands DS9_FedIsolinearChipDevice;

// #exec OBJ LOAD FILE=..\Textures\DS9_FedChipRead.utx

#exec MESH C3DIMPORT MESH=DS9_FedIsolinearChipReaderBlueMossy C3DFILE=MODELS\FedIsolinearChipReaderBlueMossy.c3d
#exec MESHMAP NEW MESHMAP=DS9_FedIsolinearChipReaderBlueMossy MESH=DS9_FedIsolinearChipReaderBlueMossy
#exec MESHMAP SETTEXTURE MESHMAP=DS9_FedIsolinearChipReaderBlueMossy NUM=1 TEXTURE=FedCRSBOff
#exec MESHMAP SETTEXTURE MESHMAP=DS9_FedIsolinearChipReaderBlueMossy NUM=2 TEXTURE=LHOff

function On()
{
	GreenLight();
}

function Off()
{
	RedLight();
}

function GreenLight()
{
	if( RedLightTex == None )
		RedLightTex = MultiSkins[2];
	MultiSkins[2] = Texture'LOCKNKEY.GreenLightTex';
}

