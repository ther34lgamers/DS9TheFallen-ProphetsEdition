/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTVE_Condition
*
*  Author        Michel de Messieres
*
*  Date          99-08-09
*
*  Description   Used by Dialog Input Engine - Match Condition to Condition string.
*
*********************************************************************************/

class CTVE_Condition expands CTVE_Engine;

#exec TEXTURE IMPORT NAME=CTVE_ConditionIcon FILE=Textures\EI_Condition.pcx

var() bool bTrue;			// is the condition true
var() bool bApplyToZone;	// if a InPlace condition
var() bool bToggleOnce;		// if true, only can toggle once
var() string Condition;		// match this to the condition in the excel input engine
							// NOTE: You don't need to int this one

var bool bToggled; // used by bToggleOnce
							
/*****************************************************************************
  FUNCTION:     Trigger   
*****************************************************************************/
function Trigger( actor Other, pawn EventInstigator )
{
	if( bToggleOnce && bToggled )
		return;

	bTrue = !bTrue;

	bToggled = true;
}


/*****************************************************************************
  FUNCTION:     PlayerInThisPlace   
*****************************************************************************/
function bool PlayerInThisPlace()
{
	local CTVE_PlayerPawn A;

	if( Level.Player == None )
		return false;

	if( bTrue == false )
		return false;

	if( bApplyToZone )
	{
		if( Region.Zone == Level.Player.Region.Zone )
			return true;
	}
	else
	{
		foreach TouchingActors( class'CTVE_PlayerPawn', A )
			return true;
	}

	return false;
}

/*****************************************************************************
  FUNCTION:     Trigger   
*****************************************************************************/

defaultproperties
{
      Condition="UnNamedCondition"
      bHidden=True
      Style=2
      Texture=Texture'Engine.CTVE_ConditionIcon'
      bCollideActors=True
}
