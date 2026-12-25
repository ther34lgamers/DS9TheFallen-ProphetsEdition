//=============================================================================
// CTVE_PlayerActivate
// Created by Gary Priest - 07-17-00
//=============================================================================
class CTVE_PlayerActivate extends Triggers;

#exec TEXTURE IMPORT NAME=CTVE_ActivateIcon FILE=Textures\CTVE_ActivateIcon.pcx

// This actor is used to make the player play a "activate" animation prior to
// causing an event (using the usual "event" tag). It is activated by the player
// simply touching it, or by the player pressing "use" whilst touching it.

// If the player is disturbed (such as taking damage from an enemy) whilst
// trying to play the animation the event will not happen and the player will
// have to perform the action again.

// The player can either animate using IK (simply move his left arm to a the 
// world location of this actor) or by playing one of the "activate" animations.

// The player knows where he needs to stand and face by looking at the location
// and direction of this actor. The animation or IK tries to sync the hand
// movement to hook up with this actors location. The actor defaults to
// "bDirectional = true" and the direction indicates the direction the player
// must be facing to activate the trigger (used if the trigger is on a wall).
// If this variable is set to false then the direction of the player is
// irrelevant, just as long as the player is actually facing towards the triggers
// location (used if the trigger is on a pedestal that can be approached from
// any angle).

// You can also specify whether you think the player should crouch before playing
// the activate animation (or IK) by setting the "bCrouch" variable to true.

// You can have the action perform automatically if the player simply walks into
// the trigger (rather than pressing "use") by setting the "bAutomaticPlay"
// variable to true. Otherwise, the player has to actually press the "use" key
// empty handed, or when using an item of inventory. Mover buttons should be
// set to play automatically.

// The action will only happen (automatically or manually) if the player is 
// facing the actor and is within the actors collision radius.

// You can specify inventory items that work with this trigger in the "Items"
// array, and by setting the variable "bUsesInventoryItem" to true. You can specify
// whether the inventory item gets destroyed after use by setting the variable
// "bDestroyItemWhenDone" to true;

// You can specify sounds to play when the player "taps" in front of him
// ("TapSound") and the sound to play when the event actually gets triggered
// ("ActivateSound")

// Animations worth considering include:
// Pickup - Pick up object from floor
// ActivateCard - Insert a card (or other object) at chest height
// ActivateCon - Activate a console at waist height, single tap
// ActivateConMulti - Same as above but multiple taps
// ActivateWall - Activate wall console at chest height, single tap
// ActivateWallMulti - Same as above but multiple taps
// (or just let the IK handle it)

// Imports
#exec AUDIO IMPORT NAME=CTVE_PlayerActivate FILE=sounds\CTVE_PlayerActivate.wav


// Editable Variables.
var() bool			bInitiallyActive;			// Whether this trigger is active initially or needs to be triggered on
var() bool			bTriggerOnceOnly;			// Only trigger once, then deactivate (only if successful of course)
var() bool			bCrouch;					// Crouch when activating
var() name			ActivateAnim;				// Optional animation to play when activating (or else use IK)

var() bool			bUsesInventoryItem;			// Flag that indicates this trigger works off an inventory item(s)
var() class<Inventory> Items[4];				// Valid Inventory types this trigger works with
var() bool			bDestroyItemWhenDone;		// Destroy the inventory item upon success

var() sound			TapSound;					// Sound to play when fingers tap target
var() sound			ActivateSound;				// Sound to play upon activation

var() sound			FailureSound;				// Sound to play if it fails

var() localized String FailureMessage;			// Message to play upon failure

// Internal variables.
var bool			bTouched;					// Is currently being touched by player
var bool			bWaiting;					// Waiting for outcome of activate animation
var Inventory		UseItem;					// The item being "used" on this trigger
var bool			bRecursion;

// Legacy
var   bool			bAutomaticPlay;				// Trigger automatically, without player pressing "use"

//-----------------------------
function bool AutomaticActivate()
//-----------------------------
{
	return ( !bUsesInventoryItem && Level.Player.bAutomaticActivate );
}

//********************************
state() OtherTriggerToggles
//********************************
{
	function Trigger( actor Other, pawn EventInstigator )
	{
		if ( Other == None || Other.IsA('Inventory') )
		{
			if ( bInitiallyActive )
				Global.Trigger( Other, EventInstigator );
		}
		else
		{
			bInitiallyActive = !bInitiallyActive;
			if ( bInitiallyActive )
			{
				TurnOn();
//				Global.Trigger( Other, EventInstigator );
			}
			else
				TurnOff();
		}
	}
}

//********************************
state() OtherTriggerTurnsOn
//********************************
{
	ignores Tick, Touch, UnTouch;

	function Trigger( actor Other, pawn EventInstigator )
	{
		if ( Other == None || Other.IsA('Inventory') )
			return;
		bInitiallyActive = true;
		GotoState('');
		TurnOn();
//		Global.Trigger( Other, EventInstigator );
	}

	function BeginState()
	{
		bInitiallyActive = false;
		TurnOff();
	}
}

//--------------------------------
function TurnOn()
//--------------------------------
{
	local CTVE_PlayerPawn P;

	// Actor should remain dumb until activated
	Disable('Tick');
	foreach TouchingActors( class'CTVE_PlayerPawn', P )
		Touch( P );
}

//--------------------------------
function TurnOff()
//--------------------------------
{
	local CTVE_PlayerPawn P;

	Disable( 'Tick' );
	foreach TouchingActors( class'CTVE_PlayerPawn', P )
		UnTouch( P );
}

//--------------------------------
function PostBeginPlay()
//--------------------------------
{
	Role = ROLE_Authority;
	RemoteRole = ROLE_DumbProxy;

	if ( bInitiallyActive )
		TurnOn();
	else
		TurnOff();
}

// Tick can only be active if the trigger is set to play activate automatically
// but the player was not facing the correct direction when initially entering
// the collision radius and receiving the "touch" event.
//--------------------------------
function Tick( float DeltaTime )
//--------------------------------
{
	// Keep checking whether positioned correctly (happens until actor is "untouched" or success)
	bRecursion = true;
	if ( TryToActivate() )
		Disable('Tick');
	bRecursion = false;
}

// Received a touch event, try to activate automatically
//--------------------------------
function Touch( actor Other )
//--------------------------------
{
	if ( bRecursion || !bInitiallyActive || !AutomaticActivate() )
		return;
	bRecursion = true;

	if( !bTouched && Other.IsA('CTVE_PlayerPawn') && !TryToActivate() )
	{
		Enable('Tick');
		bTouched = true;
	}

	bRecursion = false;
}

// Received a untouch event, so ensure tick is disabled
//--------------------------------
function UnTouch( actor Other )
//--------------------------------
{
	if( Other.IsA('CTVE_PlayerPawn') )
	{
		Disable('Tick');
		bTouched = false;
	}
}

//--------------------------------
function Trigger( actor Other, pawn EventInstigator )
//--------------------------------
{
	// Turn on for next time if not initially active
	if ( !bInitiallyActive )
	{
		if ( Other == None || Other.IsA('Inventory') )
			return;
		bInitiallyActive = true;
		return;
	}

	// Don't trigger if it's automatic play only
//	if ( AutomaticActivate() && !bUsesInventoryItem )
//		return;

	// If other is an inventory item we have to check whether it will actually work with this trigger
	if ( bUsesInventoryItem )
	{
		UseItem = Inventory(Other);
// We now let the player try anything with the trigger, we'll trap the failure later and play a sound if incorrect
//		if ( UseItem == None || !CanActivateItem() )
//			return;
	}

	TryToActivate();
}

//--------------------------------
function bool TryToActivate()
//--------------------------------
{
	// Determine whether the player is facing this actor before activating
	if ( !bWaiting && IsPositionedCorrectly() )
	{
		// Call the player code to perform animation
		bWaiting = Level.Player.SetPlayerActivate( Location, Rotation, bDirectional, bCrouch, ActivateAnim, self );
	}
	return bWaiting;
}

// Can only get here if the player is touching the actor, so just check that he's facing the trigger correctly
//--------------------------------
function bool IsPositionedCorrectly()
//--------------------------------
{
	local vector Dir;

	Dir = Location - Level.Player.Location;
	Dir.Z = 0;
	Dir = Normal(Dir);
	// If bDirectional is set, player must be facing the same way as the trigger
	if ( bDirectional )
	{
		if ( (vector(Rotation) dot vector(Level.Player.Rotation)) < 0.7 )
		{
//			log("Activate: Failed because player is not facing the same way as 'bDirectional=true' trigger");
			return false;
		}
	}
	// Check that the player is actually facing the trigger location
	else if ( (vector(Level.Player.Rotation) dot Dir) < 0.7 )
	{
//		log("Activate: Failed because player is not facing trigger location");
		return false;
	}
	return true;
}

// Call back that happens if the animation succeeded. Actually calls the trigger event.
//--------------------------------
function BeginEvent()
//--------------------------------
{
	local actor A;

	// Success!!!
	if ( bUsesInventoryItem )
	{
		if ( UseItem == None || !CanActivateItem() )
		{
			EndEvent();
			return;
		}
		ProcessItemActivate();
	}
	else
	{
		if( Event != '' )
		{
			foreach AllActors( class 'Actor', A, Event )
				A.Trigger( Level.Player, None );
			foreach GhostActors( class 'Actor', A, Event )
				A.Trigger( Level.Player, None );
		}
	}
	PlayActivateSound();

	// Destroy if trigger once only
	if ( bTriggerOnceOnly )
		Destroy();
	else
		bWaiting = false;
}

// Call back that happens if the animation fails. No event triggered.
//--------------------------------
function EndEvent()
//--------------------------------
{
	// Failure...
	if( Level.Player.myHud != None )
		Level.Player.myHud.HudMessage( FailureMessage );

	PlayFailureSound();

	bWaiting = false;
}

// Check whether this item of inventory works with this trigger
//--------------------------------
function bool CanActivateItem()
//--------------------------------
{
	local int i;

	for ( i = 0; i < 4; i++ )
		if ( Items[i] != None && ClassIsChildOf( UseItem.Class, Items[i] ) )
			return true;
}

// Actually use the inventory item
//--------------------------------
function ProcessItemActivate()
//--------------------------------
{
	local Actor A;
	local int i;

	for ( i = 0; i < 4; i++ )
	{
		if ( Items[i] != None && ClassIsChildOf( UseItem.Class, Items[i] ) )
		{
			if( Event != '' )
			{
				foreach AllActors( class 'Actor', A, Event )
					A.Trigger( UseItem, Level.Player );	
				foreach GhostActors( class 'Actor', A, Event )
					A.Trigger( UseItem, Level.Player );	
			}
			if( bDestroyItemWhenDone )
				UseItem.Destroy();
		}
	}
}

// Gets called by the player (animation events)
//--------------------------------
	function PlayTapSound()
//--------------------------------
{
	if ( TapSound != None )
		PlaySound( TapSound, Slot_None, float(SoundVolume)/128.0, false, float(SoundRadius)*25, float(SoundPitch)/64.0 );
}

//--------------------------------
	function PlayActivateSound()
//--------------------------------
{
	if ( ActivateSound != None )
		PlaySound( ActivateSound, Slot_None, float(SoundVolume)/128.0, false, float(SoundRadius)*25, float(SoundPitch)/64.0 );
}

//--------------------------------
	function PlayFailureSound()
//--------------------------------
{
	if ( FailureSound != None )
		PlaySound( FailureSound, Slot_None, float(SoundVolume)/128.0, false, float(SoundRadius)*25, float(SoundPitch)/64.0 );
}

