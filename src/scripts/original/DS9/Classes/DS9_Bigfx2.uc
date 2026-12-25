/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Bigfx2
*
*  Author        Paul Im
*
*********************************************************************************/

class DS9_Bigfx2 expands Effects;

//#exec MESH C3DIMPORT MESH=DS9_ArmorBelt C3DFILE=MODELS\ShieldBelt.c3d
//#exec MESH C3DIMPORT MESH=DS9_ArmorBelt_Kira C3DFILE=MODELS\ShieldBeltKira.c3d

//exec OBJ LOAD FILE=..\textures\DS9_ForceFields.utx
#exec OBJ LOAD FILE=..\Sounds\ElectricSFX.uax

var float GlowPhase;
var bool bWasGlowing;
var float TimePassed;
var float TrueDrawScale;
var float ShakeSize;
var float ShakeSizeX;
var float ShakeSizeY;
var float ShakeSizeZ;
var texture ShieldTextrue;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
*****************************************************************************/
function PostBeginPlay()
{		

}	
/*****************************************************************************
  FUNCTION:     Tick
*****************************************************************************/

function Tick( float deltaTime )
{
	//TimePassed += DeltaTime;
	//GlowPhase  -= DeltaTime*2.0;
	if(bWasGlowing )
	{
		GlowPhase -= deltaTime;
		if(GlowPhase < 0)
		{
			GlowOff();
			owner.destroy();
			destroy();
		}else{
			GlowOn();
				Owner.DrawScale = TrueDrawScale + ShakeSize * (FRand());
				Owner.AxisScale.z = TrueDrawScale + ShakeSize * ShakeSizeZ * (FRand());
				Owner.AxisScale.x = TrueDrawScale + ShakeSize * ShakeSizeX * (FRand());
				Owner.AxisScale.y = TrueDrawScale + ShakeSize * ShakeSizeY * (FRand());

		}
	}

}
/*****************************************************************************
  FUNCTION:     GlowOff
*****************************************************************************/
function Settings(float Tsize, float Ssize , float ShakeSizeXi, float ShakeSizeYi ,float ShakeSizeZi, float Timei, texture ShieldTextruei)
{
	TrueDrawScale = Tsize;
	ShakeSize = Ssize;
	ShakeSizeX=ShakeSizeXi;
	ShakeSizeY=ShakeSizeYi;
	ShakeSizeZ=ShakeSizeZi;
	GlowPhase=timei;
	ShieldTextrue = ShieldTextruei;

	GlowOn();		
	if(Frand()<0.5)
	{
		PlaySound( sound'shield_hit1', SLOT_NONE, 500.0, false, 20000 , 0.75 + FRand() * 0.25 );
	}else
	{
		PlaySound( sound'shield_hit2', SLOT_NONE, 500.0, false, 20000 , 0.75 + FRand() * 0.25 );
	}
}

/*****************************************************************************
  FUNCTION:     GlowOff
*****************************************************************************/
function GlowOff()
{
	local Actor p;
	
	bWasGlowing = False;	
	p = Owner;
	
	p.bMultiTextureOn = false;
	p.MultiTextureTwoFatness = 0;
	p.AmbientGlow = 0;	
}
/*****************************************************************************
  FUNCTION:     GlowOn
*****************************************************************************/
function GlowOn()
{
	local actor p;
	
	bWasGlowing = True;

	p = Owner;
	
	p.bMultiTextureOn = true;
	p.MultiTextureOneStyle = STY_Translucent;
	p.MultiTextureTwoStyle = STY_Translucent;
	p.MultiTextureOneScaleGlow = 0.0;
	p.MultiTextureTwoScaleGlow = (GlowPhase * (0.5 + FRand()) );
	//log(p.MultiTextureTwoScaleGlow);
	p.MultiTextureTwoFatness = 10;
	p.bMultiTextureTwoUnlit = True;
	p.AmbientGlow = 253;		
	p.MultiTextureTwo = ShieldTextrue ;
}

