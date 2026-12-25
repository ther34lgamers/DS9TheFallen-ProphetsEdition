/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FedIsolinearChipReaderYellow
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

class DS9_FedIsolinearChipReaderYellow expands DS9_FedIsolinearChipDevice;

// #exec OBJ LOAD FILE=..\Textures\DS9_FedChipRead.utx

#exec MESH C3DIMPORT MESH=DS9_FedIsolinearChipReaderYellow C3DFILE=MODELS\FedIsolinearChipReaderYellow.c3d
#exec MESHMAP NEW MESHMAP=DS9_FedIsolinearChipReaderYellow MESH=DS9_FedIsolinearChipReaderYellow
#exec MESHMAP SETTEXTURE MESHMAP=DS9_FedIsolinearChipReaderYellow NUM=1 TEXTURE=FedCRSYOff
#exec MESHMAP SETTEXTURE MESHMAP=DS9_FedIsolinearChipReaderYellow NUM=2 TEXTURE=LHOff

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

