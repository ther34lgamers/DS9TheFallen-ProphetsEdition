/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class		CTVE_SloMo
*
*  Author		Gary Priest
*
*  Date			00-04-30
*
*  Portability	Platform dependent (unreal)
*
*  Description	Change the game speed
*
*********************************************************************************/

class CTVE_SloMo expands CTVE_Commander;

//-----------------------------------
// USAGE - EDITOR VARIABLES
//-----------------------------------

//Editable
var() bool	bRevertToOldSpeedWhenDone;
var() float	NewSloMo;

//-----------------------------------
// PRIVATE, INTERNAL VARIABLES
//-----------------------------------

//Internal
var float OldGameSpeed;

// Slomo the game
//-----------------------------------
event Trigger( Actor Other, Pawn EventInstigator )
//-----------------------------------
{
	if ( bActive )
		return;
	bActive = true;

	OldGameSpeed = Level.Game.GameSpeed;
	Level.Player.SloMo(NewSloMo);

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
	bActive=false;

	if ( bRevertToOldSpeedWhenDone )
		Level.Player.SloMo(OldGameSpeed);
}

//-----------------------------------
