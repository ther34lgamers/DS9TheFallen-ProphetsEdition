/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_Crosshair
*
*  Author        Simon Hallam
*
*  Date          99-09-14
*
*  Portability   Platform dependent (unreal)
*
*  Description  Replaces CTV_Crosshair, provides functionality to project an
*               animating crosshair quad onto a target object.
*               NOTE: This class is designed to be spawned by & work in
*                     conjunction with CTV_Weapon
*********************************************************************************/
class CTV_Crosshair expands CTV_Quad;


#exec TEXTURE IMPORT NAME=CH_A		FILE=Textures\CH_A01.flc GROUP=Skins
#exec TEXTURE IMPORT NAME=CH_B		FILE=Textures\CH_B01.flc GROUP=Skins
#exec TEXTURE IMPORT NAME=CH_C		FILE=Textures\CH_C01.flc GROUP=Skins
#exec TEXTURE IMPORT NAME=CH_D		FILE=Textures\CH_D01.flc GROUP=Skins
#exec TEXTURE IMPORT NAME=CH_E		FILE=Textures\CH_E01.flc GROUP=Skins
#exec TEXTURE IMPORT NAME=CH_F		FILE=Textures\CH_F01.flc GROUP=Skins
#exec TEXTURE IMPORT NAME=CH_G		FILE=Textures\CH_G01.flc GROUP=Skins
	
#exec TEXTURE IMPORT NAME=CH_APCX	FILE=Textures\CH_A01.PCX GROUP=Skins Mips=0
#exec TEXTURE IMPORT NAME=CH_BPCX	FILE=Textures\CH_B01.PCX GROUP=Skins Mips=0
#exec TEXTURE IMPORT NAME=CH_CPCX	FILE=Textures\CH_C01.PCX GROUP=Skins Mips=0
#exec TEXTURE IMPORT NAME=CH_DPCX	FILE=Textures\CH_D01.PCX GROUP=Skins Mips=0
#exec TEXTURE IMPORT NAME=CH_EPCX	FILE=Textures\CH_E01.PCX GROUP=Skins Mips=0
#exec TEXTURE IMPORT NAME=CH_FPCX	FILE=Textures\CH_F01.PCX GROUP=Skins Mips=0
#exec TEXTURE IMPORT NAME=CH_GPCX	FILE=Textures\CH_G01.PCX GROUP=Skins Mips=0

const NumCrosshairs = 7;
var Texture TargetTexture[7];
var Texture NoTargetTexture[7];

var int CrosshairID;

/*****************************************************************************
  FUNCTION:     Target
*****************************************************************************/
function Target()
{
	if( Level.Player.myHud != None )
	    Texture = TargetTexture[Level.Player.myHud.Crosshair];
	else
	    Texture = TargetTexture[0];
}

/*****************************************************************************
  FUNCTION:     NoTarget
*****************************************************************************/
function NoTarget()
{
	if( Level.Player.myHud != None )
	    Texture = NoTargetTexture[Level.Player.myHud.Crosshair];
	else
	    Texture = NoTargetTexture[0];
}

/*****************************************************************************
  FUNCTION:     Cycle
*****************************************************************************/
function Cycle()
{
	if( Level.Player.myHud != None )
	{
		++Level.Player.myHud.Crosshair;

		if( Level.Player.myHud.Crosshair >= NumCrosshairs )
			Level.Player.myHud.Crosshair = 0;
	}

	// changed to the above configged system - mdm
	/*
		local CTV_Crosshair ch;

		ForEach AllActors( class'CTV_Crosshair', ch )
		{
			++ch.CrosshairID;
			if( ch.CrosshairID >= NumCrosshairs )
				ch.CrosshairID = 0;
		}
	*/
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
