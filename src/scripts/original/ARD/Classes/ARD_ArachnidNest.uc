/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         ARD_ArachnidNest
*
*  Author        Michel de Messieres
*
*  Date          99-11-20
*
*  Portability   Platform dependent (unreal)
*
*  Description    
*
*********************************************************************************/
 
/***************************************************************************

				Instructions

		See ARD_Arachnid for Spider Manual

****************************************************************************/

class ARD_ArachnidNest expands Effects;

/************************************
** Editable Variables
*************************************/

var( ARD_ArachnidNest ) float TriggerRange;

/*****************************************************************************
  FUNCTION:     Trigger
  DESCRIPTION:	Find our path and load a spider
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
function Trigger( actor Other, pawn EventInstigator )
{
	local ARD_Arachnid A;
	ForEach RadiusActors( class'ARD_Arachnid', A, TriggerRange )
	{
		A.Trigger( Other, EventInstigator );
		A.bAngry = True;
	}
}

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
