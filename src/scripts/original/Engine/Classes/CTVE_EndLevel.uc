//=============================================================================
// CTVE_EndLevel
// Michel - 06-07-00
//=============================================================================
class CTVE_EndLevel extends Teleporter;

var( CTVE_EndLevel ) bool bExecuteWhenTriggered;
var( CTVE_EndLevel ) localized string NotFinishedMessage;
var( CTVE_EndLevel ) bool bLinksLevelParts;
var( CTVE_EndLevel ) bool bBeamsOut;
var( CTVE_EndLevel ) bool bLeavesDS9;
var( CTVE_EndLevel ) bool bPreserveRotation;
var( CTVE_EndLevel ) bool bInitiallyActive;

var Name oldWeaponName;

var int OriginalMasterVolume;
var float FadingVolume;

// Teleporter was touched by an actor.
function UnrealTouch( actor Other )
{
	local Teleporter Dest;
	local int i;
	local Actor A;
	local string tagClass;
	
	if ( !bEnabled )
		return;

	if( bLeavesDS9 )
	{
		log( "Leaving Deep Space Nine: Clearing Ops Codes" );
		Level.Player.OpsPhase = 0; // actually, this should not be necessary since leaving ds9 never travels inventory - but who knows
	}

	if( Level.Player.OpsPhase != 0 )
	{
		tagClass = "?Class=" $ Level.Player.Class;
		log("TAGCLASS: " $tagClass );
		URL = URL $ tagClass;
	}

	Level.Player.bPreserveRotation = bPreserveRotation;
	Level.Player.PreservedRotation = Level.Player.Rotation;

	if ( Level.Player.bCheatConsole )
	{
		BroadCastMessage( "Loading URL: " $ URL );
		log( "*** LD NOTE *** Loading URL: " $ URL ); 
	}

	if( Other.bCanTeleport && Other.PreTeleport(Self)==false )
	{
		// Teleport to a level on the net.
		if( (Role == ROLE_Authority) && (PlayerPawn(Other) != None) )
			Level.PLayer.ClientTravel( URL, TRAVEL_Relative, bLinksLevelParts );
	}
}

function Trigger( actor Other, pawn EventInstigator )
{
	if( bInitiallyActive == false )
	{
		bInitiallyActive = true;
		return;
	}

	if( Level.Player.Health <= 0 )
		return;

	Super.Trigger( Other, EventInstigator );

	if( bExecuteWhenTriggered )
	{
		bEnabled = True;
		Touch( Level.Player );
	}
}

function bool MissionCriticalIncomplete()
{
	local int i;
	local bool returner;

	returner = false;

	for( i = 1; i < Level.MaxObjectives; ++i )
	{
		if( Level.Objective_Title[i] != "" )
		if( Level.Objective_State[i] == 0 )
		if( Level.Objective_bCritical[i] == 1 )
		{
			if( Level.Player.myHud != None )
			{
				if( NotFinishedMessage != "" )
					Level.Player.myHud.HudMessage( NotFinishedMessage $ " " $ Level.Objective_Title[i] );
				else
					Level.Player.myHud.HudMessage( Level.Objective_Title[i] );
			}

			log( "Objective " $ Level.Objective_Title[i] $ " is incomplete." );
			returner = true;
		}
	}

	return returner;
}

state BeamingOut
{
	event BeginState()
	{
		if( Level.Player.Camera.Target != None )
			Level.Player.Camera.Target = self;
	}

	begin:
		Level.Player.BeamOut();
		if( bLinksLevelParts == false && Level.Player.myHud != None )
			CTVE_Hud( Level.Player.myHud ).FadeOut( 5.0 );
		Sleep( 5.0 );
		bBeamsOut = false;
		GotoState( 'FadingOut' );
}

state FadingOut
{
	function Tick( float deltaTime )
	{
		FadingVolume -= OriginalMasterVolume * deltaTime;
		Level.Player.ConsoleCommand("SetMasterVolume "$FadingVolume );
	}

	event BeginState()
	{
		if( Level.Player.Camera.Target != None )
			Level.Player.Camera.Target = self;

		Level.Player.GotoState( 'Frozen' );
		Level.Player.bAnimLoop = false; // freeze player
		OriginalMasterVolume = int(Level.Player.ConsoleCommand("get ini:Engine.Engine.AudioDevice MasterVolume"));
		FadingVolume = OriginalMasterVolume;
		if( Level.Player.myHud != None )
			Level.Player.myHud.ShowLoadScreen();
	}

	begin:
		CTVE_Hud( Level.Player.myHud ).FadeOut( 1.0 );

		Sleep( 1.0 );
		if( Level.Player.myHud != None )
			Level.Player.myHud.HideLoadScreen();

		Level.Player.ConsoleCommand( "KillSound" ); // so it doesn't pop
		
		Level.Player.ConsoleCommand("set ini:Engine.Engine.AudioDevice MasterVolume " $OriginalMasterVolume );

		FinishTouch();
}

function FinishTouch()
{	
	if( bLinksLevelParts )
	{
		if( Level.Player.Weapon != None )
			Level.Player.RestoreWeaponSlot = Level.Player.Weapon.InventoryGroup;
		Level.Player.bPreserveInventory = true;
	}
	else
		Level.Player.ResetStats();
			
	UnrealTouch( Level.Player );	// LOADS THE NEXT LEVEL
}

simulated function Touch( actor Other )
{
	if( Other != Level.Player )
		return;

	if( Level.Player.Health <= 0 )
		return;

	if( bEnabled == False || MissionCriticalIncomplete()  )
	{
	//	if( Level.Player.myHud != None )
	//		Level.Player.myHud.HudMessage( NotFinishedMessage );
	}
	else
	{
		if( bBeamsOut )
		{
			GotoState( 'BeamingOut' );
		}
		else
		{
			GotoState( 'FadingOut' );
		}
	}
}

