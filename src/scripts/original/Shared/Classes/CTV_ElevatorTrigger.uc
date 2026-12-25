class CTV_ElevatorTrigger extends Triggers;

/***************************** INSTRUCTION **********************************

Currently you probably have this class set up to execute when the player bumps it.

To use the new CTVE_PlayerActivate class:

	1. Set TriggerType to TT_TriggerOnly
	2. Create a CTVE_PlayerActivate in the proper position
	3. Set Event of CTVE_PlayerActivate to match Tag of CTV_ElevatorTrigger

	NOTE:	If you need AI to use elevator trigger you can still use:
				TriggerType = TT_PawnProximitiy

			If you don't need to use the AI, use TT_TriggerOnly which means
			the trigger from CTVE_PlayerActivate is the only relevant thing.

		- please e-mail Michel if problems / questions with this.

*****************************************************************************/



// A special trigger devised for the ElevatorMover class, since
// detecting one trigger message is not enough to determine 2 or more
// different commands (like up/down).  When an actor is within its'
// radius, it sends a message to the ElevatorMover with the desired
// keyframe change and moving time interval.

var() int 	GotoKeyframe;
var() float	MoveTime;
var() bool   bTriggerOnceOnly;
var() class<actor> ClassProximityType;
var() bool  bUseMoveTime;

// Trigger type.
var() enum ETriggerType
{
	TT_PlayerProximity,	// Trigger is activated by player proximity.
	TT_PawnProximity,	// Trigger is activated by any pawn's proximity
	TT_ClassProximity,	// Trigger is activated by actor of that class only
	TT_AnyProximity,    // Trigger is activated by any actor in proximity.
	TT_Shoot,		    // Trigger is activated by player shooting it.
	TT_TriggerOnly		// Only activated by a trigger event.
} TriggerType;

//
// See whether the other actor is relevant to this trigger.
//
final function bool IsRelevant( actor Other )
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
		case TT_TriggerOnly:
			return false;
	}
}

function Trigger( actor Other, pawn EventInstigator )
{
	Execute();
}

//
// Called when something touches the trigger.
//
function Touch( actor Other )
{
	if( IsRelevant( Other ) )
		Execute();
}

function Execute()
{
	local CTV_ElevatorMover EM;

	// Call the ElevatorMover's Move function
	if( Event != '' )
		foreach AllActors( class 'CTV_ElevatorMover', EM, Event )
		{
			if( bUseMoveTime )
				EM.MoveKeyframe( GotoKeyFrame, MoveTime, self );
			else
				EM.MoveKeyframe( GotoKeyFrame, EM.MoveTime, self );
		}

	if( bTriggerOnceOnly )
		Destroy();
}

