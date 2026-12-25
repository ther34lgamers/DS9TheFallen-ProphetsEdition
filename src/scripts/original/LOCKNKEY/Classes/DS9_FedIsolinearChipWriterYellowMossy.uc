/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FedIsolinearChipWriterYellowMossy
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

class DS9_FedIsolinearChipWriterYellowMossy expands DS9_FedIsolinearChipDevice;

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

