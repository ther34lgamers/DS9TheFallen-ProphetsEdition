/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class		CTVE_AttachDetach
*
*  Author		Gary Priest
*
*  Date			00-04-30
*
*  Portability	Platform dependent (unreal)
*
*  Description	Manipulate bones
*
*********************************************************************************/

class CTVE_AttachDetach expands CTVE_Commander;

//-----------------------------------
// USAGE - EDITOR VARIABLES
//-----------------------------------

//Editable
var() class<Actor> ItemToAttach;
var() name	ItemAttachPointName;
var() name	ItemToAttachTag;
var() float ItemToAttachDrawScale;
var() name	HoldingActorTag;
var() name	HoldingActorAttachPointName;
var() rotator	ItemRotationAdjust;
var() vector	ItemPositionAdjust;

//-----------------------------------
// PRIVATE, INTERNAL VARIABLES
//-----------------------------------

//Internal
var actor AttachedActor;
var actor HoldingActor;

//-----------------------------------
function DetachItem()
//-----------------------------------
{
	bActive=false;
	if ( AttachedActor != None )
	{
		if ( HoldingActor != None )
			AttachedActor.C3DDetach( HoldingActor );
		AttachedActor.Destroy();
		AttachedActor = None;
	}
}

//-----------------------------------
event Trigger( Actor Other, Pawn EventInstigator )
//-----------------------------------
{
	// Is the actor already attached? If so, detach and destroy it.
	if ( bActive )
	{
		DetachItem();
		return;
	}
	bActive = true;

	// If no event is set, but the caller is a commander, use this commanders event
	if ( Event == '' && Other.IsA('CTVE_Commander') )
		Event = Other.Event;

	// Find the target actor
	if ( HoldingActorTag != '' )
		foreach AllActors( class 'Actor', HoldingActor, HoldingActorTag )
			break;

	// Find the actor to control
	if ( HoldingActor != None )
	{
		// Spawn an actor to attach to this actor
		if ( ItemToAttach != None )
		{	
			AttachedActor = Spawn( ItemToAttach, HoldingActor, ItemToAttachTag );
//			log("New Attached Actor: " $AttachedActor $"   " $AttachedActor.Tag );
			if ( AttachedActor != None )
			{
				AttachedActor.GotoState('Frozen');
				AttachedActor.SetCollision(False,False,False);
				AttachedActor.DrawScale = ItemToAttachDrawScale;
				AttachedActor.PrePivot = ItemPositionAdjust;
				AttachedActor.PreRotate = ItemRotationAdjust;
				AttachedActor.C3DAttach( HoldingActor, HoldingActorAttachPointName, ItemAttachPointName ); 
				if ( AttachedActor.IsA('Inventory') )
					Inventory(AttachedActor).bAmbientGlow = false;
			}
		}
	}

	if ( Next != None )
		Next.Trigger( Self, None );
}

// Stop moving & animating actors and trigger next commander
//-----------------------------------
event UnTrigger( Actor Other, Pawn EventInstigator )
//-----------------------------------
{
	if ( !bActive || (bOnlyStopWhenSplineEnds && !Other.IsA('CTVE_Spline')) )
		return;
	DetachItem();
}

//-----------------------------------
