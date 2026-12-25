/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class		CTVE_Commander
*
*  Author		Gary Priest
*
*  Date			00-02-13
*
*  Portability	Platform dependent (unreal)
*
*  Description	Similar to triggers, mainly used to control Cut-Scene events
*
*********************************************************************************/

class CTVE_Commander expands actor
	native;

#exec TEXTURE IMPORT NAME=CTVE_CommanderIcon FILE=Textures\CTVE_Commander.pcx

// NOTES:
// This default commander just sends trigger events (same as triggers)
// Set the "Event" variable to indicate who to trigger

//-----------------------------------
// USAGE - EDITOR VARIABLES
//-----------------------------------

//Editable
var() float StartTime;			// Time till command is triggered on (time into spline)
var() float StopTime;			// Time till command is untriggered off, optional. (time into spline)
var() bool	bLockToSpline;		// Lock this commanders position on the spline (if it's attached to a spline)
var() bool	bOnlyStopWhenSplineEnds; // Issue an UnTrigger event to this commander when the spline ends
var() bool	bTriggerOnceOnly;	// Only trigger once then never again, even if director or spline is triggered again

//-----------------------------------
// PRIVATE, INTERNAL VARIABLES
//-----------------------------------

//Internal
var(debug) CTVE_Spline		Spline;		// The spline this commander is attached to (if any)
var(debug) CTVE_Commander	Next;		// Next commander attached to this commander chain
var(debug) CTVE_Commander	Commander;	// Next commander attached to the spline
var(debug) int				Refs;		// Number of references to this commander
var(debug) float			TailScale;	// Size of icon if joined to a head commander
var(debug) bool				bActive;	// Whether this commander is active
var(debug) CTVE_Spline		Closest;	// The closest spline before this commander
var(debug) float			ClosestT;	// The "t" ratio along this closest spline segment
var(debug) float			OldStartTime;
var(debug) int				TriggerID;

function int GetAnimationGroup();

//-----------------------
function PreBeginPlay()
//-----------------------
{
	// Adjust texture depending on position in chain
	if ( Spline == None && Refs > 0 )
		DrawScale = TailScale;
}

//-----------------------------------
event Trigger( Actor Other, Pawn EventInstigator )
//-----------------------------------
{
	local actor A;

	if ( bActive && bTriggerOnceOnly )
		return;
	bActive = true;

	// If no event is set, but the caller is a commander, use this commanders event
	if ( Event == '' && Other.IsA('CTVE_Commander') )
		Event = Other.Event;

	if( Event != '' )
	{
		foreach AllActors( class 'Actor', A, Event )
			A.Trigger( self, None );
		foreach GhostActors( class 'Actor', A, Event )
			A.Trigger( self, None );
	}

	if ( Next != None )
		Next.Trigger( Self, None );
}

//-----------------------------------
event UnTrigger( Actor Other, Pawn EventInstigator )
//-----------------------------------
{
	local actor A;

	if ( !bActive || (bOnlyStopWhenSplineEnds && !Other.IsA('CTVE_Spline')) )
		return;

	if ( !bTriggerOnceOnly )
		bActive = false;

	if( Event != '' )
		foreach AllActors( class 'Actor', A, Event )
			A.UnTrigger( self, None );
}

//-----------------------------------

defaultproperties
{
      StopTime=-1.000000
      TailScale=0.550000
      bStatic=True
      bHidden=True
      bDirectional=True
      Style=2
      Texture=Texture'Engine.CTVE_CommanderIcon'
      DrawScale=0.700000
      bMustNotShutDown=True
}
