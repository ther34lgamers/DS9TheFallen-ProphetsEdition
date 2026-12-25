//=============================================================================
// DS9_PawnShield
//=============================================================================
class DS9_PawnShield expands Effects;

#exec OBJ LOAD FILE=..\sounds\ElectricSFX.uax

var float GlowPhase;
var bool  bWasGlowing;
var float GlowTime;

var sound ShieldHit1, ShieldHit2;

function DoShieldFX()
{
	GlowPhase = GlowTime;
}

function Tick( float deltaTime )
{
	if( GlowPhase > 0 )
	{
		GlowOn();
		GlowPhase -= deltaTime;
	}
	else if( bWasGlowing )
		GlowOff();
}

function GlowOff()
{
	local Actor p;
	
	bWasGlowing = false;
	p = Owner;
	p.bMultiTextureOn = false;
	p.MultiTextureTwoFatness = 128;	
}

function GlowOn()
{
	local Actor p;
	
	bWasGlowing = true;

	p = Owner;
	
	p.bMultiTextureOn = true;
	p.MultiTextureOneStyle = STY_Normal;
	p.MultiTextureTwoStyle = STY_Translucent;
	p.MultiTextureOneScaleGlow = 1.0;
	p.MultiTextureTwoScaleGlow = GlowPhase;
	p.MultiTextureTwoFatness = 200;
	p.bMultiTextureTwoUnlit = True;		
	p.MultiTextureTwo = Texture'FedShieldFx';
}

