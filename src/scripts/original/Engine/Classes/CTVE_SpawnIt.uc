/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class		CTVE_SpawnIt
*
*  Author		Gary Priest
*
*  Date			00-04-30
*
*  Portability	Platform dependent (unreal)
*
*  Description	Spawn an actor at this location when triggered
*
*********************************************************************************/

class CTVE_SpawnIt expands CTVE_Commander;

//#exec TEXTURE IMPORT NAME=CTVE_CommanderIcon FILE=Textures\CTVE_Commander.pcx

//-----------------------------------
// USAGE - EDITOR VARIABLES
//-----------------------------------

//Editable
var() class<actor>	SpawnType;			// The class type to spawn
var() name			SpawnTag;			// The "Tag" of the spawned actor
var() bool			bDestroyWhenDone;	// Destroy this actor when this commander is Untriggered

//-----------------------------------
// PRIVATE, INTERNAL VARIABLES
//-----------------------------------

//Internal
var actor			SpawnedActor;		// The actor that was spawned

//-----------------------------------
event Trigger( Actor Other, Pawn EventInstigator )
//-----------------------------------
{
	bActive = true;

	SpawnedActor = Spawn( SpawnType, self, SpawnTag, Location, Rotation );

	if ( Next != None )
		Next.Trigger( Self, None );
}

//-----------------------------------
event UnTrigger( Actor Other, Pawn EventInstigator )
//-----------------------------------
{
	if ( !bActive || (bOnlyStopWhenSplineEnds && !Other.IsA('CTVE_Spline')) )
		return;
	bActive = false;

	if ( bDestroyWhenDone && SpawnedActor != None )
		SpawnedActor.Destroy();
}

//-----------------------------------
