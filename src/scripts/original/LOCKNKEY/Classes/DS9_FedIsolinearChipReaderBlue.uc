/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FedIsolinearChipReaderBlue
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

class DS9_FedIsolinearChipReaderBlue expands DS9_FedIsolinearChipDevice;

#exec OBJ LOAD FILE=Textures\DS9_FedChipRead.utx PACKAGE=LOCKNKEY.DS9_FedChipRead

#exec MESH C3DIMPORT MESH=DS9_FedIsolinearChipReaderBlue C3DFILE=MODELS\FedIsolinearChipReaderBlue.c3d
#exec MESHMAP NEW MESHMAP=DS9_FedIsolinearChipReaderBlue MESH=DS9_FedIsolinearChipReaderBlue
#exec MESHMAP SETTEXTURE MESHMAP=DS9_FedIsolinearChipReaderBlue NUM=1 TEXTURE=FedCRSBOff
#exec MESHMAP SETTEXTURE MESHMAP=DS9_FedIsolinearChipReaderBlue NUM=2 TEXTURE=LHOff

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

