/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class		CTVE_PlaySpeech
*
*  Author		Gary Priest
*
*  Date			00-02-13
*
*  Portability	Platform dependent (unreal)
*
*  Description	Makes actor talk
*
*********************************************************************************/

class CTVE_PlaySpeech expands CTVE_Commander;

#exec TEXTURE IMPORT NAME=CTVE_PlaySpeechIcon FILE=Textures\EI_Speech.pcx


// NOTES:
// Use this commander to trigger lines of dialog.
// You must specify a type.
// You must specify either a speaker or a tag (or both).

// Can be attached to the spline / director system, or placed individually like a regular trigger

// TYPES:

// ACK - Acknowledge Orders
// AMB - Ambient
// BAT - Battle Cry (mid-attack)
// CIN - Cinematic Dialogue
// DIE - Dying
// DWN - Drown
// EVT - Event
// EXB - Exertion breathing
// FHE - First Hear Enemy
// FSE - First See Enemy
// GPI - Give player item
// GSP - Gasp
// HAL - Hail
// HUD - Hud Dialogue
// INT - Interrogate
// KIL - Kill Enemy
// LED - Lead Player
// LSE - Lose Sight of Enemy
// PAN - Pain
// REP - Repetitive ambient
// SUR - Surrender, plead to be spared
// TTP - Talk to player

// SPEAKERS

// BFC - Bajoran Fanatic
// BFI - Bajoran Female Injured
// BMI - Bajoran Male Injured
// BMK - Bajoran Monk
// BMN - Bajoran Man
// BNN - Bajoran Nun
// BOF - Bajoran Officer Female
// BOM - Bajoran Officer Male
// BSC - Bajoran Scientist
// BSR - Bashir
// BWN - Bajoran Woman
// CPU - Computer
// DAX - Dax
// GRK - Garak
// JHR - Jem'Hadar
// KRA - Kira
// OBK - Obanek
// OBN - O'Brien
// ODO - Odo
// OOF - Obsidian Order Female
// OOM - Obsidian Order Male
// OSO - Obsidian Soldier / Officer
// PWN - Generic Pawn (test purposes only)
// SFI - Starfleet Female Injured
// SKO - Sisko
// SMI - Starfleet Officer Injured
// SOF - Starfleet Officer Female
// SOM - Starfleet Officer Male
// TRL - Terrel
// VAF - Vorta Female
// VAM - Vorta Male
// WOK - Wraith Obanek
// WRF - Worf

//-----------------------------------
// USAGE - EDITOR VARIABLES
//-----------------------------------

var() bool bCinematicStyle;	// Play this CTVE_PlaySpeech as if it were a mini cut-scene

var() String Type;		// The type of line to speak (must be set)
var() Name SpeakerTag;	// The speakers "speaker_tag" (either this or 'linetag' must be set, or both)
var() Name ListenerTag;	// The listener (totally optional)
var() Name LineTag;		// A special tag specified in the dialog database (either this or 'speakertag' must be set, or both)

var() bool bTriggerOnceOnly; // Trigger once then destroy
// var() bool bTriggerToggles;	 // Other triggers turn this on and off
var() bool bInitiallyActive; // Whether initially on
var() int  DamageThreshold;	 // if TriggerType TT_Damage this much threshold
var() bool bTriggerIfInSameZone;

var() bool bUseDialogueEngineCamera;

var bool bNoChirpSound;

// Trigger type (optional)
var() enum ETriggerType
{
	TT_PlayerProximity,	// Trigger is activated by player proximity.
	TT_PawnProximity,	// Trigger is activated by any pawn's proximity
	TT_ClassProximity,	// Trigger is activated by actor of that class only
	TT_AnyProximity,    // Trigger is activated by any actor in proximity.
	TT_Damage			// Trigger is activated by damage of threshold
} TriggerType;

var() class<actor>	ClassProximityType;	// Specific class type that triggers this event (optional)

//Legacy var() Sound LineToSpeak;

//-----------------------------------
// PRIVATE, INTERNAL VARIABLES
//-----------------------------------

var int				PlayingThread;
var CTVE_PlaySpeech	Manager;
var bool			bInZone;
var float			delayExecute;
var bool			bBlockTick;

//--------------------------------
simulated function PostBeginPlay()
//--------------------------------
{
	// Turn off collision if attached to a spline or other commanders
	if ( Spline != None || Refs != 0 )
		SetCollision(false);
	Disable('Tick');

	if( bTriggerIfInSameZone )
	{
		SetCollision( false ); // has to be a zone match
		SetTimer( 0.5, true ); // every half second check
	}
}

//-----------------------
function Timer()
//-----------------------
{
	if( Region.Zone == Level.Player.Region.Zone )
	{
		if( bInZone == false )
			Touch( Level.Player );	
		bInZone = true;
	}
	else
		bInZone = false;
}

//-----------------------
final function bool IsRelevant( actor Other )
//-----------------------
{
	switch( TriggerType )
	{
		case TT_PlayerProximity:
			return Pawn(Other)!=None && Pawn(Other).bIsPlayer;
		case TT_PawnProximity:
			return Pawn(Other)!=None && ( Pawn(Other).Intelligence > BRAINS_None );
		case TT_ClassProximity:
			return ClassIsChildOf(Other.Class, ClassProximityType);
		case TT_AnyProximity:
			return true;
	}

	return false;
}

//-----------------------
function Touch( actor Other )
//-----------------------
{
	if( IsRelevant( Other ) )
		Trigger( None, None );
}

//-----------------------
function Tick( float DeltaTime )
//-----------------------
{
//	log(self $" - Tick: " $Level.TimeSeconds $"   " $PlayingThread $"   " $Manager );

	if ( IsDialogThreadPlaying( PlayingThread ) )
	{
		if ( bCinematicStyle )
			UpdateCameraPosition();
	}
	else
	{
		PlayingThread = 0;
		if ( Next == None || !Next.IsA('CTVE_PlaySpeech') )
			UnLockControl();
		if ( Next != None )
		{
			if( Next.IsA( 'CTVE_PlaySpeech' ) )
				CTVE_PlaySpeech( Next ).bNoChirpSound = true;

			Next.Trigger( Manager, None );
		}
		if ( !bTriggerOnceOnly )
			bActive = false;
		Disable('Tick');
	}
}

//-----------------------------------
event Trigger( Actor Other, Pawn EventInstigator )
//-----------------------------------
{
	local actor A;

//	log("Trigger: " $Other $" " $EventInstigator );

	if ( !bInitiallyActive )				
		ToggleActive();
	else
		Execute( Other );
}

//-----------------------------------
function ToggleActive()
//-----------------------------------
{
	// right now this will always turn on - but we may decide to use triggertoggle later.
	bInitiallyActive = !bInitiallyActive;
		
	if( bInitiallyActive )
		CheckTouchList();						
}

// Start actor talking
//-----------------------------------
function Execute( actor Other )
//-----------------------------------
{
	if( bActive || !bInitiallyActive || PlayingThread > 0 )
		return;
	bActive = true;

	if ( Other != None && Other.IsA('CTVE_PlaySpeech') )
		Manager = CTVE_PlaySpeech(Other);
	else
		Manager = self;

	if( !CTVE_Hud(Level.Player.myHud).IsLetterBoxOn() && bNoChirpSound == false && ( type == "HAL" || type == "HOP" || type == "HBO" || type == "HCL" || type == "CIN" ) )
	{
		if( Level.Player.myHud != None ) 
			Level.Player.myHud.HudEvent( 1020 ); // we have to inform hud that a new hail is starting so that recording can be done properly
		GotoState( 'FinishExecute', 'delayed' ); // give a second for sound to play
	}
	else
		GotoState( 'FinishExecute' ); // do it now
}


state FinishExecute
{
	function Execute( actor Other )
	{}

	event BeginState()
	{
		Disable( 'Tick' );
	}

delayed:
	Sleep( 0.4 );

begin:
	if ( bCinematicStyle )
	{
		// Turn on letter box
		if ( !CTVE_Hud(Level.Player.myHud).IsLetterBoxOn() )
			CTVE_Hud(Level.Player.myHud).LetterBoxOn( 1.0 );
	}
	PlayingThread = PlayDialog( Type, LineTag, ListenerTag, SpeakerTag );
	if ( PlayingThread > 0 )
	{
		if ( bCinematicStyle )
			LockControl();
		Enable('Tick');
	}
	else
	{
		bActive = false;
		if( bCinematicStyle )
		{
			// Turn off letter box
			if ( CTVE_Hud(Level.Player.myHud).IsLetterBoxOn() )
				CTVE_Hud(Level.Player.myHud).LetterBoxOff( 1.0 );
		}
	}

	GotoState( '' );

// NOTE: Don't destroy if dialogue fails, it may have been a dialogue condition failure that may come true later
//	else if ( bTriggerOnceOnly )
//		Destroy();
}

//-----------------------------------
function CheckTouchList()	// MDM
//-----------------------------------
{
	local int i;
	for( i=0; i<4; i++ )
		if( Touching[i] != None )
			Touch(Touching[i]);
}

//-----------------------------------
function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation, Vector momentum, name damageType)
//-----------------------------------
{
	if( TriggerType == TT_Damage && Damage >= DamageThreshold )
		Execute( None );
}

//-----------------------------------
function LockControl()
//-----------------------------------
{
	// Take control of camera till dialog done
	if ( Level.Player.Camera.Target == None )
	{
		// Grab the camera
		Level.Player.Camera.Target = self;
		Level.Player.CameraFlag = 0;
		// Freeze the player at this location and rotation
		Level.Player.GotoState('Frozen');
		Level.Player.SetLocation(Location);
		Level.Player.SetRotation(Rotation);
		// Play a default animation
		Level.Player.LoopAnim('IdleReady1');
		// Set the starting camera position
		UpdateCameraPosition();
	}
}

//-----------------------------------
function UpdateCameraPosition()
//-----------------------------------
{
	local float	 NewFOV, NewDist;
	local vector NewPos, LookTarget;
	local rotator NewRot;

	NewFOV = 90;

	Level.Player.C3DGetJointWorldPos( 'Bip01_Head', LookTarget, NewRot );
	LookTarget += vect(0,0,1);
	NewPos = LookTarget + (vector(Manager.Rotation) * 50.0f);
	NewRot = rotator(LookTarget-NewPos);

	if ( bUseDialogueEngineCamera )
		GetDialogueCameraData( NewPos, NewRot, NewFOV, NewDist );

	Level.Player.DesiredFOV = NewFOV;
	Level.Player.FOVAngle = NewFOV;
	Level.Player.Camera.SetLocation( NewPos );
	Level.Player.Camera.SetRotation( NewRot );
}

//-----------------------------------
function UnLockControl()
//-----------------------------------
{
	if ( Level.Player.Camera.Target == Manager )
	{
		// Reset the camera
		Level.Player.Camera.Target = None;
		Level.Player.CameraFlag = 0;
		// Turn off letter box
		if ( CTVE_Hud(Level.Player.myHud).IsLetterBoxOn() )
			CTVE_Hud(Level.Player.myHud).LetterBoxOff( 1.0 );
		// Unfreeze the player ( as long as no-one else wants him frozen )
		if ( Level.Player.MoveCommander == None && Level.Player.AnimCommander == None )
			Level.Player.GotoState(Level.Player.PreferredExitFrozenState);
	}
}

//-----------------------------------
