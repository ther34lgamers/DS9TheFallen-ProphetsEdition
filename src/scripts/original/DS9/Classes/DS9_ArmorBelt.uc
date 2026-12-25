//=============================================================================
// DS9_ArmorBelt.
//=============================================================================
class DS9_ArmorBelt expands Pickup;

#exec MESH C3DIMPORT MESH=DS9_ArmorBelt C3DFILE=MODELS\ShieldBelt.c3d
#exec MESH C3DIMPORT MESH=DS9_ArmorBelt_Kira C3DFILE=MODELS\ShieldBeltKira.c3d
#exec MESH C3DIMPORT MESH=DS9_ArmorBelt_PickUp C3DFILE=MODELS\ShieldBeltPickUp.c3d

#exec OBJ LOAD FILE=textures\DS9FedShieldFx.utx PACKAGE=DS9.DS9FedShieldFx
#exec OBJ LOAD FILE=..\sounds\ElectricSFX.uax

#exec Texture Import Name=DS9_ArmorBelt_Flick File=textures\SB_L01.flc Mips=Off Mask=Off Flags=2

#exec MESHMAP NEW MESHMAP=DS9_ArmorBelt MESH=DS9_ArmorBelt
#exec MESHMAP SETTEXTURE MESHMAP=DS9_ArmorBelt NUM=2 TEXTURE=DS9_ArmorBelt_Flick

#exec MESHMAP NEW MESHMAP=DS9_ArmorBelt_Kira MESH=DS9_ArmorBelt_Kira
#exec MESHMAP SETTEXTURE MESHMAP=DS9_ArmorBelt_Kira NUM=2 TEXTURE=DS9_ArmorBelt_Flick


var float GlowPhase;
var bool bWasGlowing;

var sound ShieldHit1, ShieldHit2;

function PostBeginPlay()
{
	local float scaleAdjustor;

	scaleAdjustor = 1.0;

	if( CTV_Female( Level.Player ) != None )
	{
		scaleAdjustor = 1.0;
		Mesh = Mesh'DS9_ArmorBelt_Kira';
		PlayerViewMesh = Mesh'DS9_ArmorBelt_Kira';
		PickUpViewMesh = Mesh'DS9_ArmorBelt_PickUp';
	}

	PlayerViewScale = Default.PlayerViewScale * scaleAdjustor;
	PickUpViewScale = Default.PickUpViewScale * scaleAdjustor;
	DrawScale = Default.DrawScale * scaleAdjustor;

	Super.PostBeginPlay();

//	if( Owner == Level.Player )
//		DoAttach();
}

function DoAttach()
{
	bHidden = false;
	C3DAttach( Level.Player, 'Waist', 'Waist' );

	if( InSoftwareMode() )
		bHidden = true;
	else
		bHidden = false;
}

function DoDetach()
{
	bHidden = true;
	C3DDetach( Level.Player );	
}

function bool DoBeamVisualFX()
{
	return ( ! bHidden );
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
	
	bWasGlowing = False;

	p = Level.Player;
	
	p.bMultiTextureOn = false;
	p.MultiTextureTwoFatness = 128;
	p.AmbientGlow = 8;		
}

function GlowOn()
{
	local Actor p;
	
	bWasGlowing = True;

	p = Level.Player;
	
	p.bMultiTextureOn = true;
	p.MultiTextureOneStyle = STY_Normal;
	p.MultiTextureTwoStyle = STY_Translucent;
	p.MultiTextureOneScaleGlow = 1.0;
	p.MultiTextureTwoScaleGlow = GlowPhase;
	p.MultiTextureTwoFatness = 160;
	p.bMultiTextureTwoUnlit = True;
	p.AmbientGlow = 255;		
	p.MultiTextureTwo = Texture'FedShieldFx';
}

// i use hud report to notify when item got picked up
// this way, when we change levels, the pick up effect is not spawned again
//		- which is why i DO NOT use BecomeItem()
function HudReport()
{
	Super.HudReport();	

	if( Level.TimeSeconds > 0.5 )	// if we are starting level skip fx
		GlowPhase = 1.0;

	DoAttach();

	if( DS9_Hud( Level.Player.MyHud ) != None )
	{
		DS9_Hud( Level.Player.MyHud ).ArmorBeltPtr = self;
		DS9_Hud( Level.Player.MyHud ).lastSHield = Charge; // so we don't get a flash on hud display
	}
}

function bool HandlePickupQuery( inventory Item )
{
	if ( Item.Class == Class )
	{
		if( Charge < 100 )
		{
			GlowPhase = 1.0;
			Charge = 100;
			Item.Destroy();
		}
		return true;
	}

	if ( Inventory == None )
		return false;

	return Inventory.HandlePickupQuery(Item);
}

function bool BlocksType( name DamageType )
{
	switch( DamageType )
	{
		case 'electricity':
			return true;
			break;
		case 'Disintigrated':
			return true;
			break;
		case 'Energy':
			return true;
			break;
		case 'M4Rifle':
			return true;
			break;
	}

	return false;
}

function int ArmorAbsorbDamage( int Damage, name DamageType, vector HitLocation)
{
	local int absorb;

	if( Charge <= 0 )
		return Damage;	// can't do nothing

	if( ! BlocksType( DamageType ) )
		return Damage; // can't help

	if( FRand() < 0.5 )
		Level.Player.PlaySound( ShieldHit1 );
	else
		Level.Player.PlaySound( ShieldHit2 );

	absorb = Charge;
	if( absorb > Damage )
		absorb = Damage;

	Damage -= absorb;
	Charge -= absorb;

	GlowPhase = 1.0;

	return Damage;
}


