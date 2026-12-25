/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FedIsolinearChipReaderRedMossy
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

class DS9_FedIsolinearChipReaderRedMossy expands DS9_FedIsolinearChipDevice;

#exec MESH C3DIMPORT MESH=DS9_FedIsolinearChipReaderRedMossy C3DFILE=MODELS\FedIsolinearChipReaderRedMossy.c3d
#exec MESHMAP NEW MESHMAP=DS9_FedIsolinearChipReaderRedMossy MESH=DS9_FedIsolinearChipReaderRedMossy
#exec MESHMAP SETTEXTURE MESHMAP=DS9_FedIsolinearChipReaderRedMossy NUM=1 TEXTURE=FedCRSROff
#exec MESHMAP SETTEXTURE MESHMAP=DS9_FedIsolinearChipReaderRedMossy NUM=2 TEXTURE=LHOff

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

