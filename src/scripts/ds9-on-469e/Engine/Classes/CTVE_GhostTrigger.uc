//=============================================================================
// CTVE_GhostTrigger.
//=============================================================================
class CTVE_GhostTrigger extends Triggers;

#exec TEXTURE IMPORT NAME=CTVE_GhostIcon FILE=Textures\CTVE_GhostIcon.pcx

// Variables.
var() bool			bInitiallyActive;			// Whether this trigger is active at game start
var() bool			bTriggerOnceOnly;			// Only trigger once, then deactivate
var() class<actor>	ClassProximityType;			// Specific class type that triggers this event

// Trigger type.
var() enum ETriggerType
{
	TT_PlayerProximity,	// Trigger is activated by player proximity.
	TT_PawnProximity,	// Trigger is activated by any pawn's proximity
	TT_ClassProximity,	// Trigger is activated by actor of that class only
	TT_AnyProximity,    // Trigger is activated by any actor in proximity.
	TT_Shoot,		    // Trigger is activated by player shooting it.
} TriggerType;

//--------------------------------
function ToggleGhosts()
//--------------------------------
{
	local actor A;

	if( Event != '' )
	{
		// "UnGhost" Ghost and "Ghost" normal actors
		foreach GhostActors( class 'Actor', A, Event )
			A.Tag = 'toggled101ghost';
		foreach AllActors( class 'Actor', A, Event )
		{
			A.MakeGhost( true );
			A.Tag = 'toggled101ghost';
		}
		// Fix up tags
		foreach GhostActors( class 'Actor', A, 'toggled101ghost', true )
			A.Tag = Event;
		foreach AllActors( class 'Actor', A, 'toggled101ghost' )
			A.Tag = Event;
	}
	if ( bTriggerOnceOnly )
		Destroy();
}

//-------------------------------
function Trigger( actor Other, pawn EventInstigator )
//-------------------------------
{
	if ( bInitiallyActive )
		ToggleGhosts();
}

//********************************
state() OtherTriggerToggles
//********************************
{
	function Trigger( actor Other, pawn EventInstigator )
	{
		bInitiallyActive = !bInitiallyActive;
		if ( bInitiallyActive )
			ToggleGhosts();
	}
}

//********************************
state() OtherTriggerTurnsOn
//********************************
{
	function Trigger( actor Other, pawn EventInstigator )
	{
		bInitiallyActive = true;
		GotoState('');
	}

	function BeginState()
	{
		bInitiallyActive = false;
	}
}

//********************************
state() OtherTriggerTurnsOff
//********************************
{
	function Trigger( actor Other, pawn EventInstigator )
	{
		bInitiallyActive = false;
		GotoState('');
	}

	function BeginState()
	{
		bInitiallyActive = true;
	}
}

//--------------------------------
simulated function PostBeginPlay()
//--------------------------------
{
	Disable( 'Tick' );
}

//--------------------------------
final function bool IsRelevant( actor Other )
//--------------------------------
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
		case TT_Shoot:
			return ( Projectile(Other) != None );
	}
}

//--------------------------------
function Touch( actor Other )
//--------------------------------
{
	if( bInitiallyActive && IsRelevant( Other ) )
		ToggleGhosts();
}

defaultproperties
{
      bInitiallyActive=True
      Style=2
      Texture=Texture'Engine.CTVE_GhostIcon'
      DrawScale=0.800000
}
