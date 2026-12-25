/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_GunNestShield
*
*  Author        Paul Im
*
*********************************************************************************/

class DS9_GunNestShield expands Effects;

//#exec MESH C3DIMPORT MESH=DS9_ArmorBelt C3DFILE=MODELS\ShieldBelt.c3d
//#exec MESH C3DIMPORT MESH=DS9_ArmorBelt_Kira C3DFILE=MODELS\ShieldBeltKira.c3d

// #exec OBJ LOAD FILE=..\textures\ds9_Desintegrate1.utx
#exec OBJ LOAD FILE=..\textures\DS9_ForceFields.utx

var float GlowPhase;
var bool bWasGlowing;
var bool bTextureIndex;
var byte oldAG;



function PostBeginPlay()
{	
	GlowPhase = 1.0;	
	GlowOn();	
	
}	

function Tick( float deltaTime )
{
	GlowPhase -= deltaTime;
	
			
	if(GlowPhase <= 0)
	{
		
		GlowOff();			
	}else{
		GlowOn();			
	}
	
}

function GlowOff()
{
	local Actor p;
	
	bWasGlowing = False;

	p = Owner;
	
	p.bMultiTextureOn = false;
	p.MultiTextureTwoFatness = 128;
	p.AmbientGlow = 24;		
	destroy();
}



function GlowOn()
{
	local actor p;
	
	bWasGlowing = True;
	p = Owner;	
	p.bMultiTextureOn = true;
	p.MultiTextureOneStyle = STY_Normal;
	p.MultiTextureTwoStyle = STY_Translucent;
	p.MultiTextureOneScaleGlow = 1.0;
	p.MultiTextureTwoScaleGlow = GlowPhase  * FRand();
	p.MultiTextureTwoFatness = 250;
	p.bMultiTextureTwoUnlit = True;		
	
	
	p.AmbientGlow = 255;		
if(bTextureIndex == true)
{
		p.MultiTextureTwo = Texture'CardassianFFHit';
	}else{
		p.MultiTextureTwo = Texture'CardassianFF';
	}
}

