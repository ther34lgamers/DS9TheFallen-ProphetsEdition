/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_CloakFX
*
*  Author        Michel de Messieres
*
*  Date          00-01-24
*
*  Portability   Platform dependent (unreal)
*
*  Description   
*
*********************************************************************************/

/***********************************************************************************************************
										
										Instructions

		Spawn DS9_CloakFX from actor which needs to cloak.

		Then call Cloak() or UnCloak() on the DS9_CloakFX actor as needed.

		The default state is Uncloaked so pawn will not cloak until Cloak() is called.

		DS9_CloakFX will destroy itself if Owner becomes None but should be destroyed by owner for cleanliness.

		DS9_CloakFX should not be spawned on actors using multitexture fx.
			- spawn after beaming in.

		You can turn sounds off with bSoundFx.

		For temp cloaking ( player cloaking ) set lifespan.
			- device will cloak out just before it dies

***********************************************************************************************************/

class DS9_CloakFX expands Effects;

/***********************************************************************************************************
  Editable Variables
***********************************************************************************************************/

var() Texture CloakIn;
var() Texture CloakOut;
var() float CloakTime;	// seconds to cloak or decloak
var() sound InSound;
var() sound OutSound;
var() float PlayerMinGlow;

/***********************************************************************************************************
  Import Textures
***********************************************************************************************************/

#exec TEXTURE IMPORT NAME=DS9_CloakFX_In  FILE=Textures\JemCloakFXIn.pcx Mips=Off Mask=Off Flags=2
#exec TEXTURE IMPORT NAME=DS9_CloakFX_Out FILE=Textures\JemCloakFXOut.pcx Mips=Off Mask=Off Flags=2
#exec OBJ LOAD FILE=textures\DS9JemCloakFX.utx PACKAGE=PAWNAI.DS9JemCloakFX

/***********************************************************************************************************
  Import Sounds
***********************************************************************************************************/

#exec OBJ LOAD FILE=..\sounds\electricsfx.uax



/***********************************************************************************************************
  Internal Variables
***********************************************************************************************************/

var float CloakPhase;
var bool  bSoundFX;

function PostBeginPlay()
{
	local Actor A;

	if( Event == '' )
		return;

	ForEach AllActors( class'Actor', A, Event )
	{
		SetOwner( A );
		break;
	}
}

/*****************************************************************************
  STATE:     UnCloaked
*****************************************************************************/
auto state() UnCloaked
{
	function Trigger(actor Other, pawn EventInstigator)
	{
		Cloak();
	}

	function Cloak()
	{
		GotoState( 'CloakingIn' );
	}

	function Tick( float deltaTime )
	{
		if( Owner == None )
			Destroy();
	}

	begin:
		Owner.bMultiTextureOn = false;			// shut off cloaking
		Owner.MultiTextureOneStyle = STY_Blended;
		Owner.MultiTextureTwoStyle = STY_Translucent;
		Owner.MultiTextureOneScaleGlow = 1.0;
		Owner.MultiTextureTwoScaleGlow = 0.0;

		HandlePlayerItems( true );
		
		CloakPhase = 0;
}

/*****************************************************************************
  STATE:     CloakingIn
*****************************************************************************/
state() CloakingIn
{
	function Trigger(actor Other, pawn EventInstigator)
	{
		UnCloak();
	}

	function UnCloak()
	{
		GotoState( 'CloakingOut' );
	}

	function Tick( float deltaTime )
	{
		local float halfPhase;

		if( Owner == None )
		{
			Destroy();
			return;
		}

		CloakPhase += deltaTime;

		if( CloakPhase > CloakTime )
			CloakPhase = CloakTime;

		halfPhase = CloakPhase / CloakTime;

		Owner.MultiTextureOneScaleGlow = 1 - CloakPhase / CloakTime;

		if( halfPhase < 0.5 )
			Owner.MultiTextureTwoScaleGlow = halfPhase * 2.0;
		else
			Owner.MultiTextureTwoScaleGlow = ( 1 - halfPhase ) * 2.0;

		Owner.MultiTextureOneStyle = STY_Blended;
		Owner.MultiTextureTwoStyle = STY_Translucent;

		ShadowOpacity( Owner.MultiTextureOneScaleGlow );

		if( Owner == Level.Player && Owner.MultiTextureTwoScaleGlow > PlayerMinGlow )
			Owner.MultiTextureTwoScaleGlow = PlayerMinGlow;

		if( CloakPhase > CloakTime )
			GotoState( 'Cloaked' );

		HandlePlayerItems();
	}

	function BeginState()
	{
		Owner.MultiTextureOneStyle = STY_Blended;
		Owner.MultiTextureTwoStyle = STY_Translucent;

		if( bSoundFX && InSound != None )
			PlaySound( InSound, Slot_None, 1.0 );

		Owner.bMultiTextureOn = true;

		if( Event == '' )
			Owner.MultiTextureTwoFatness = 140;

		if( Owner == Level.Player )
			Owner.MultiTextureTwo = CloakOut;
		else
			Owner.MultiTextureTwo = CloakIn;

		HandlePlayerItems();
	}
}

/*****************************************************************************
  STATE:     CloakingOut
*****************************************************************************/
state() CloakingOut
{
	function Trigger(actor Other, pawn EventInstigator)
	{
		Cloak();
	}

	function Cloak()
	{
		GotoState( 'CloakingIn' );
	}

	function Tick( float deltaTime )
	{
		local float halfPhase;

		if( Owner == None )
		{
			Destroy();
			return;
		}

		CloakPhase -= deltaTime;

		if( CloakPhase < 0 )
			CloakPhase = 0;

		halfPhase = CloakPhase / CloakTime;
	
		Owner.MultiTextureOneScaleGlow = 1 - CloakPhase / CloakTime;
	
		if( halfPhase < 0.5 )
			Owner.MultiTextureTwoScaleGlow = halfPhase * 2.0;
		else
			Owner.MultiTextureTwoScaleGlow = ( 1 - halfPhase ) * 2.0;

		Owner.MultiTextureOneStyle = STY_Blended;
		Owner.MultiTextureTwoStyle = STY_Translucent;

		if( Owner == Level.Player && Owner.MultiTextureTwoScaleGlow > PlayerMinGlow )
			Owner.MultiTextureTwoScaleGlow = PlayerMinGlow;	// visible while cloaked

		ShadowOpacity( 1 - CloakPhase / CloakTime );
	
		if( CloakPhase <= 0 )
			GotoState( 'UnCloaked' );

		HandlePlayerItems();
	}

	begin:
		if( bSoundFX && OutSound != None )
			PlaySound( OutSound, Slot_None, 1.0 );

		if( Event == '' )
			Owner.MultiTextureTwoFatness = 140;
		Owner.MultiTextureTwo = CloakOut;

		HandlePlayerItems();
}

/*****************************************************************************
  STATE:     Cloaked
*****************************************************************************/
state() Cloaked
{
	function BeginState()
	{
		CloakPhase = CloakTime;
	}

	function Trigger(actor Other, pawn EventInstigator)
	{
		UnCloak();
	}

	function UnCloak()
	{
		Owner.bHidden = False;
		GotoState( 'CloakingOut' );
	}

	function Tick( float deltaTime )
	{
		if( Owner == None )
		{
			Destroy();
			return;
		}

		if( Owner == Level.Player )
			Owner.MultiTextureTwo = CloakOut;
		else
			Owner.MultiTextureTwo = CloakIn;

		ShadowOpacity( 0 );

		Owner.bMultiTextureOn = true;
		Owner.MultiTextureOneStyle = STY_Blended;
		Owner.MultiTextureTwoStyle = STY_Translucent;
		Owner.MultiTextureOneScaleGlow = 0.0;
		Owner.MultiTextureTwoScaleGlow = 0.0;

		if( Owner != Level.Player )
			Owner.bHidden = True;

		if( Owner == Level.Player && Owner.MultiTextureTwoScaleGlow < PlayerMinGlow )
			Owner.MultiTextureTwoScaleGlow = PlayerMinGlow;	// visible while cloaked

		if( LifeSpan != 0 && LifeSpan  < CloakTime )
			GotoState( 'CloakingIn' );

		HandlePlayerItems();
	}

	begin:
}

/*****************************************************************************
  FUNCTION:     ShadowOpacity
*****************************************************************************/
function ShadowOpacity( float Opacity )
{
	if( Owner == None )
		return;
	
	if( Owner.FloorShadow == None )
		return;

	if( Owner.FloorShadow != None )
		Owner.FloorShadow.AmbientGlow = Opacity * 255;

/* GARY - Don't need to do this
	if( Opacity == 0 )
		Owner.FloorShadow.bHidden = True;
	else
		Owner.FloorShadow.bHidden = False;
*/
}


/*****************************************************************************
  FUNCTION:     Destroyed
*****************************************************************************/
function Destroyed()
{
	if( Owner == None )
		return;

	Owner.bMultiTextureOn = false;			// shut off cloaking
	Owner.MultiTextureOneStyle = STY_Normal;
	Owner.MultiTextureOneScaleGlow = 1.0;
	Owner.bHidden = False;
	HandlePlayerItems();
	ShadowOpacity( 1 ); // make sure it is visible
}

/*****************************************************************************
  FUNCTION:     HandlePlayerItems
*****************************************************************************/
function MatchCloak( Actor A, bool bFinal )
{ 
	if( A == None )
		return;

	A.bMultiTextureOn = Owner.bMultiTextureOn;
	A.MultiTextureOneStyle = Owner.MultiTextureOneStyle;
	A.MultiTextureTwoStyle = Owner.MultiTextureTwoStyle;
	A.MultiTextureOneScaleGlow = Owner.MultiTextureOneScaleGlow;
	A.MultiTextureTwoScaleGlow = Owner.MultiTextureTwoScaleGlow;

	if( bFinal )
	if( CTV_Weapon( A ) != None )
		CTV_Weapon( A ).RestoreMultiTexture();
}

/*****************************************************************************
  FUNCTION:     HandlePlayerItems
*****************************************************************************/
function HandlePlayerItems( optional bool bFinal )
{
	// this checks the following and cloaks them with the player
	//	Weapon
	//	Armor Belt
	//  Fed Breather
	//	Flashlight

	local inventory inv;

	if( Owner != Level.Player )
		return;

	MatchCloak( Level.Player.Weapon, bFinal );

	// check the items
	inv = Level.Player.Inventory;

	while( inv != None )
	{
		if( DS9_FederationBreather( inv ) != None )
			MatchCloak( DS9_FederationBreather( inv ), bFinal );
		if( DS9_Flashlight( inv ) != None )
			MatchCloak( DS9_Flashlight( inv ), bFinal );
		if( DS9_ArmorBelt( inv ) != None )
			MatchCloak( DS9_ArmorBelt( inv ), bFinal );
		inv = inv.inventory;
	}
}

/*****************************************************************************
  FUNCTION:     Cloak
*****************************************************************************/
function Cloak()
{
	// handled by state function
}

/*****************************************************************************
  FUNCTION:     UnCloak
*****************************************************************************/
function UnCloak()
{
	// handled by state function
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
