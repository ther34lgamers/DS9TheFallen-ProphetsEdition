/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTVE_Hud
*
*  Author        Michel de Messieres
*
*  Date          00-01-08
*
*  Portability   Platform dependent (unreal)
*
*  Description   Delete me class - Add subclasses below this of removed classes
*
*********************************************************************************/

class CTVE_Hud expands HUD
	native;

var bool  bLetterBox;
var bool  bFading;
var float ScreenOpacity;
var float LetterBoxOpacity;
var float ScreenFadeSpeed;
var float LetterBoxSpeed;	

native(844) final function DrawLoadGameList();
native(845) final function LoadByFileID( int id );
native(846) final function DeleteByFileID( int id );

event DrawLoadGameFile( int id, String theName, String theTime );
event HudLoadFile( String theFileName );

// kludge to give CIN_Player some tricorder data

// DS9-on-469e: a touch or click at window pixel (X, Y) in the HUD's menus (DS9_Console; DS9_Hud picks the item under it).
// True when the menu took it.
function bool TouchMenu( float X, float Y )
{
	return false;
}

function mesh GameTricorderMesh() {}
function sound GameTricorderSound() {}

/************************************************************
  FUNCTION: PostBeginPlay
************************************************************/
function PostBeginPlay()
{
	Level.Player.DesiredFlashScale = 0;
	Level.Player.FlashScale = 0 * vect(1,1,1);

	Super.PostBeginPlay();
}

/************************************************************
  FUNCTION: GetCommunicateActor
************************************************************/
function actor GetCommunicateActor( name Speaker, optional bool bForceUseHudMeshActor )
{
	return None;	// base class DS9_Hud overrides this
}

/************************************************************
  FUNCTION: IsLetterBoxOn
************************************************************/
function bool IsLetterBoxOn()
{
	return (bLetterBox); // || LetterBoxOpacity > 0);
}

/************************************************************
  FUNCTION: IsScreenFadingUp
************************************************************/
function bool IsScreenFadingUp()
{
	return (!bFading && ScreenOpacity > 0);
}

/************************************************************
  FUNCTION: IsScreenFadingDown
************************************************************/
function bool IsScreenFadingDown()
{
	return (bFading && ScreenOpacity < 1);
}

/************************************************************
  FUNCTION: IsScreenFadedUp
************************************************************/
function bool IsScreenFadedUp()
{
	return (!bFading && ScreenOpacity == 0);
}

/************************************************************
  FUNCTION: IsScreenFadedDown
************************************************************/
function bool IsScreenFadedDown()
{
	return (ScreenOpacity == 1);
}

/************************************************************
  FUNCTION: LetterBoxOn
************************************************************/
function LetterBoxOn( float time )
{
	bLetterBox = True;
	LetterBoxFadeSpeed( time );
}

/************************************************************
  FUNCTION: LetterBoxOff
************************************************************/
function LetterBoxOff( float time )
{
	bLetterBox = False;
	LetterBoxFadeSpeed( time );
}

/************************************************************
  FUNCTION: FadeIn
************************************************************/
function FadeIn( float time )
{
	ScreenOpacity = 1;
	Level.Player.DesiredFlashScale = -ScreenOpacity;
	Level.Player.FlashScale = -ScreenOpacity * vect(1,1,1);
	bFading = False;
	FadeSpeed( time );
}

/************************************************************
  FUNCTION: FadeOut
************************************************************/
function FadeOut( float time )
{
	bFading = True;
	FadeSpeed( time );
}

/************************************************************
  FUNCTION: LetterBoxFadeSpeed
************************************************************/
function LetterBoxFadeSpeed( float time )
{
	if( time < 0.001 )
		LetterBoxSpeed = 9999999;
	else
		LetterBoxSpeed = 1.0 / time;
}

/************************************************************
  FUNCTION: FadeSpeed
************************************************************/
function FadeSpeed( float time )
{
	if( time < 0.001 )
		ScreenFadeSpeed = 9999999;
	else
		ScreenFadeSpeed = 1.0 / time;
}

/************************************************************
  FUNCTION: SetLetterBoxMargins
************************************************************/
function SetLetterBoxMargins( float top, float bottom ) {}

/************************************************************
  FUNCTION: DeleteFile
************************************************************/
exec function DeleteFile() {}

/************************************************************
  FUNCTION: ChooseNextWeaponEvent
************************************************************/
function ChooseNextWeaponEvent() {}

/************************************************************
  FUNCTION: ChoosePrevWeaponEvent
************************************************************/
function ChoosePrevWeaponEvent() {}

//-----------------------------------------
function  BeamDownAmmo() {}	// DS9_Hud handles this 
//-----------------------------------------
//-----------------------------------------
function  BeamDownHealth() {}	// DS9_Hud handles this 
//-----------------------------------------
//-----------------------------------------
function  BeamDownShield() {}	// DS9_Hud handles this 
//-----------------------------------------
//-----------------------------------------
function  BeamDownMedKit() {}	// DS9_Hud handles this 
//-----------------------------------------

defaultproperties
{
      ObstructionFactor=0.000000
      bMustNotShutDown=True
}
