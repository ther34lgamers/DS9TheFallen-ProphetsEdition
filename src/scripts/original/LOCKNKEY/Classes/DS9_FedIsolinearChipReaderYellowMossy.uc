/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FedIsolinearChipReaderYellowMossy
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

class DS9_FedIsolinearChipReaderYellowMossy expands DS9_FedIsolinearChipDevice;

// #exec OBJ LOAD FILE=..\Textures\DS9_FedChipRead.utx

#exec MESH C3DIMPORT MESH=DS9_FedIsolinearChipReaderYellowMossy C3DFILE=MODELS\FedIsolinearChipReaderYellowMossy.c3d
#exec MESHMAP NEW MESHMAP=DS9_FedIsolinearChipReaderYellowMossy MESH=DS9_FedIsolinearChipReaderYellowMossy
#exec MESHMAP SETTEXTURE MESHMAP=DS9_FedIsolinearChipReaderYellowMossy NUM=1 TEXTURE=FedCRSYOff
#exec MESHMAP SETTEXTURE MESHMAP=DS9_FedIsolinearChipReaderYellowMossy NUM=2 TEXTURE=LHOff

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

