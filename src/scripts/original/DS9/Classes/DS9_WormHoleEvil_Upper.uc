/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_WormHoleEvil_Upper
*
*  Author        Paul Im
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_WormHoleEvil_Upper expands Effects;

#exec MESH C3DIMPORT MESH=DS9_WormHoleEvil_Upper C3DFILE=MODELS\WH_Upper.c3d
#exec TEXTURE IMPORT NAME=DS9_WormHoleEvil_UpperT FILE=Textures\WH_Red_Vortex_Upper.pcx

var float OpenRate,SpinRate,CloseRate;

function PostBeginPlay()
{
	//broadcastmessage("DS9_WormHoleEvil_Upper");	
	MultiSkins[0] = Texture'DS9_WormHoleEvil_UpperT';	

//	bMultiTextureEnvMap		= False;
//	bMultiTextureOn			= True;
//	bMultiTextureOneUnlit	= true;	
///	bMultiTextureTwoUnlit	= true;	
//	MultiTextureOneScaleGlow = 1.0;
//	MultiTextureOneStyle	= STY_Translucent;
//	MultiTextureTwo			= Texture'DS9_WormHoleEvil_UpperT';
//	MultiTextureTwoFatness	= 132;
//	MultiTextureTwoScaleGlow = 1.0;	
//	MultiTextureTwoStyle	= STY_Translucent;
}

Auto state Hide
{
	
begin:
	bhidden = True;
}

state Openwh
{

begin:	
	PlayAnim('WH_Upper_Open',OpenRate,0.0);
	Style=Sty_Translucent;
	bhidden = false;
}

state Closewh
{

begin:
	PlayAnim('WH_Upper_Close',CloseRate,0.0);
	Style=Sty_Translucent;
}

state Spinwh
{

begin:
	LoopAnim('WH_Upper_Spin',SpinRate,0.0);
	Style=Sty_Translucent;
}

//
// defaults
//
