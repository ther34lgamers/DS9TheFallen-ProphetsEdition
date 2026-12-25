//=============================================================================
// Collective's Player start location.
//=============================================================================
class CTVE_PlayerStart extends PlayerStart
	native
	abstract;

var() bool						bPlayBeamInEffect;
var() float						PauseBeforeBeamIn;
var() float						FadeUpTime;
var() name						StartingDirector;
var() class<CTVE_PlayerPawn>	Player;
var() class<CTVE_Weapon>		Weapons[10];
var() class<Inventory>			Items[10];
var() sound						OpeningSoundTrack;
var() name						AllowedEndLevels;	// if don't match destroy
var() int						OpsPhase; // setting this will initialize the ops state
var() bool						bNoAutoTriggerDialog;

function InitAtLoad()
{
	local CTVE_EndLevel el;
	local CTVE_OpsTrigger ops;
	local Actor A;

	// wipe end levels
	if( AllowedEndLevels != '' )
	{
		foreach AllActors( class'CTVE_EndLevel', el )
		{
			if( el.Tag != AllowedEndLevels )
				el.Destroy();	// see ya
		}
	}

	// send triggers
	if( Event != '' )
	{
		foreach AllActors( class 'Actor', A, Event )
			A.Trigger( None, None );
		foreach GhostActors( class 'Actor', A, Event )
			A.Trigger( None, None );	
	}

	// trigger special ops triggers
	if( OpsPhase != 0 )
	{
		Level.Player.OpsPhase = OpsPhase;			 // save it
	}

	if( Level.Player.OpsPhase != 0 )
	{
		foreach AllActors( class'CTVE_OpsTrigger', ops )
		{
			if( ops.OpsPhase == Level.Player.OpsPhase )
			if( ops.MatchesPlayer() )
				ops.Execute();
		}
	}

	if( Level.Player.OpsPhase != 0 )
	{
		Level.Player.FOVAngle = 60.0;
		Level.Player.DesiredFOV = 60.0;
	}
	else
	{
		Level.Player.FOVAngle = 90.0;
		Level.Player.DesiredFOV = 90.0;
	}

	if( Level.Player.bPreserveRotation )
		Level.Player.SetRotation( Level.Player.PreservedRotation );
}

