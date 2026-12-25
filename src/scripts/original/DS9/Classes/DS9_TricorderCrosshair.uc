/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_TricorderCrosshair
*
*  Author        Simon Hallam
*
*  Date          99-09-14
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_TricorderCrosshair expands CTV_Crosshair;

#exec TEXTURE IMPORT NAME=DS9_TricorderCrosshairOn  FILE=textures\CH_T02.flc GROUP="Icons" MIPS=OFF FLAGS=2 LODSET=2
#exec TEXTURE IMPORT NAME=DS9_TricorderCrosshairOff FILE=textures\CH_T01.flc GROUP="Icons" MIPS=OFF FLAGS=2 LODSET=2

/*****************************************************************************
  FUNCTION:     Target
*****************************************************************************/
function Target()
{
	Texture = TargetTexture[0];
}

/*****************************************************************************
  FUNCTION:     NoTarget
*****************************************************************************/
function NoTarget()
{
    Texture = NoTargetTexture[0];
}

/*****************************************************************************
  FUNCTION:     Cycle
*****************************************************************************/
function Cycle()
{
	// we override because there is no cycling with tricorder
}

