//=============================================================================
// HUD: Superclass of the heads-up display.
//=============================================================================
class HUD extends Actor
	abstract
	native
	config(user);

//=============================================================================
// Variables.

var globalconfig int HudMode;	
var globalconfig int Crosshair;
var() class<menu> MainMenuType;
var() string HUDConfigWindowType;

var globalconfig bool bDisplayDialog;
var globalconfig bool bDisplaySubtitles;

var	Menu MainMenu;

struct HUDLocalizedMessage
{
	var Class<LocalMessage> Message;
	var int Switch;
	var PlayerReplicationInfo RelatedPRI_1;
	var PlayerReplicationInfo RelatedPRI_2;
	var Object OptionalObject;
	var float EndOfLife;

	var bool bIsString;
	var string StringMessage;
};

//=============================================================================
// Status drawing.

simulated event PreRender( canvas Canvas );
simulated event PostRender( canvas Canvas );
simulated function InputNumber(byte F);
simulated function ChangeHud(int d);
simulated function ChangeCrosshair(int d);
simulated function DrawCrossHair( canvas Canvas, int StartX, int StartY);

// CTV

// added by MA
simulated function CycleCrosshair2();
simulated function CycleHud2();

simulated function HudDrawString( String theText, int currentColor, int currentSize, int currentJust );
simulated function HudDrawPicture( Texture theTex, byte just, byte style );
simulated function DrawLevelAction( String theMessage );

// End CTV

//<NOTE> this function may have to be moded so it complies with the new windowing code
simulated event RenderOverlays( canvas Canvas )
{
	local Pawn P;

	// Have the owner's weapon draw its first person view
	P = Pawn(Owner);
	if ( (P != None) && (P.Weapon != None) )
		P.Weapon.RenderOverlays(Canvas);
}
//=============================================================================
// Messaging.

simulated function Message( PlayerReplicationInfo PRI, coerce string Msg, name N );
simulated function LocalizedMessage( class<LocalMessage> Message, optional int Switch, optional PlayerReplicationInfo RelatedPRI_1, optional PlayerReplicationInfo RelatedPRI_2, optional Object OptionalObject, optional string CriticalString );

simulated function PlayReceivedMessage( string S, string PName, ZoneInfo PZone )
{
	PlayerPawn(Owner).ClientMessage(S);
	if (PlayerPawn(Owner).bMessageBeep)
		PlayerPawn(Owner).PlayBeepSound();
}

// DisplayMessages is called by the Console in PostRender.
// It offers the HUD a chance to deal with messages instead of the
// Console.  Returns true if messages were dealt with.
simulated function bool DisplayMessages(canvas Canvas)
{
	return false;
}

// begin CTV Hud Functions

function bool GetKeyEvent( byte Key )
{return false;}

event bool HudEvent( int code )				// ctv
{
	return false; // can be overridden by class
}

function bool BlockEvents()
{
	return false;	// ds9_hud override
}

event HudMessage( String Message )						// ctv
{
	// can be overridden by sub class hud to display messages
}

event HudText( string message, optional float time, optional name Speaker, optional Actor speakerPtr ) // ctv
{
	// can be overridden by sub class hud to display subtitles or communication dialog
}

function BadSound() {}	// used to access generic failure sound

function ShowObjective( int theObjective )  {} // ctv

function ToggleBreather() {}	// ctv

function ToggleFlashlight() {}  // ctv

function SwitchWeaponByInventoryGroup( Byte F )  {}  // ctv

event bool IsCommunicationActive(); // ctv

function PlaySoundWhenVolumeChanged() {}	// ctv

function bool InBeamZone()
{
	return false;		// DS9_Hud handles this one
}

function bool SpecialCommunicationBlock()
{
	return false;		// DS9_Hud handles this one
}

function ShowLoadScreen()	{}	// for ds9_hud
function HideLoadScreen()	{}	// for ds9_hud

function ConfirmQuickLoad() {} // handled by DS9_Hud

function bool DoDialogEvents()  { return true; }

event bool IsLetterBoxOn(); // ctv handled by DS9_Hud

function PlayActivateSound() {}	// ctv handled by DS9_Hud
function PlayFailureSound() {}	// ctv handled by DS9_Hud

function pawn HudMeshActor() { return none; }
// end CTV

