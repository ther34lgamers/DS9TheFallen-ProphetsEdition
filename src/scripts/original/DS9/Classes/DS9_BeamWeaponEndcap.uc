/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_BeamWeaponEndcap
*
*  Author        Simon Hallam
*
*  Date          99-09-20
*
*  Portability   Platform dependent (unreal)
*
*  Description  the cap that gets stuck to the ends of 'asterix' based beam
*               geometry
*********************************************************************************/
class DS9_BeamWeaponEndcap expands CTV_Quad;

//
// import the graphic resources we need
//
#exec TEXTURE IMPORT NAME=FederationPhaserRifleEndcap FILE=Textures\DS9_FederationPhaserRifleEndcapFX.PCX GROUP=Skins

//
// variables
//
var  sound   AudioBeamSound1;

/*****************************************************************************
  FUNCTION      PlayBeamSound
  DESCRIPTION:  we're the endcap that makes sound - presumably because we're
                at the "head end" of the beam
  REVISIONS:    99-09-20 Simon  -started-
*****************************************************************************/
function PlayBeamSound()
{
//    PlaySound(AudioBeamSound1, SLOT_Talk, 500);
}

