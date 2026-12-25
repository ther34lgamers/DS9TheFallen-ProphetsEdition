/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_WormHoleEvil_Lower
*
*  Author        Paul Im
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_WormHoleEvil_Lower expands Effects;


#exec MESH C3DIMPORT MESH=DS9_WormHoleEvil_Lower C3DFILE=MODELS\WH_Lower.c3d
#exec TEXTURE IMPORT NAME=DS9_WormHoleEvil_LowerT FILE=Textures\WH_Red_Vortex_Lower.pcx

var float OpenRate,SpinRate,CloseRate;

function PostBeginPlay()
{
	//broadcastmessage("DS9_WormHoleEvil_Lower");	
	MultiSkins[0] = Texture'DS9_WormHoleEvil_LowerT';

//	bMultiTextureEnvMap		= False;
//	bMultiTextureOn			= True;
//	bMultiTextureOneUnlit	= true;	
//	bMultiTextureTwoUnlit	= true;	
//	MultiTextureOneScaleGlow = 1.0;
//	MultiTextureOneStyle	= STY_Translucent;
//	MultiTextureTwo			= Texture'DS9_WormHoleEvil_LowerT';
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
	PlayAnim('WH_Lower_Open',OpenRate,0.0);
	bhidden = false;
}

state Closewh
{

begin:
	PlayAnim('WH_Lower_Close',CloseRate,0.0);
}

state Spinwh
{

begin:
	LoopAnim('WH_Lower_Spin',SpinRate,0.01);
}

//
// defaults
//
