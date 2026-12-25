/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         OB_ElecticZapGlow
*
*  Author        Paul Im
*
*********************************************************************************/
class OB_ElecticZapGlow expands CTV_Quad;

#exec TEXTURE IMPORT NAME=OB_ElecticZapGlow FILE=Textures\OBArcLead.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

function tick(float DeltaTime)
{
	DrawScale = 0.2 + Frand()*0.5;
	ScaleGlow = 1.0 - DrawScale;
}


