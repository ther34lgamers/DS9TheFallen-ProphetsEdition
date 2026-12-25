/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_BeamZone
*
*  Author        Michel de Messieres
*
*  Date          00-11-00
*
*  Portability   Platform dependent (unreal)
*
*  Description	 Max depth of signal is location - collisionheight
*
*********************************************************************************/
class DS9_BeamZone extends CTVE_TricorderInfo;

var( DS9_BeamZone ) bool bSoftSignal;
var( DS9_BeamZone ) bool bEnabled;

#exec TEXTURE IMPORT NAME=DS9_BeamZoneIcon FILE=Textures\EI_BeamZone.pcx

function Trigger( actor Other, pawn EventInstigator )
{
	bEnabled = !bEnabled;
}

