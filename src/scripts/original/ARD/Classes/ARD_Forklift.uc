/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         ARD_Forklift
*
*  Author        Simon Hallam
*
*  Date          00-03-08
*********************************************************************************/
class ARD_Forklift expands DS9_Decoration_Generic;


//  \/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/
//  Instructions for placing & tuning forklifts:
//  /\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\
//
//  Revision history:  <Simon 00-03-08> First pass forklift documentation.
//
//  General Notes:                         Forklifts are setup by level designers to follow pre-defined paths using attached movers.
//                                         The script code causes animations to play in a preset order each time a Trigger event is
//                                         recieved (plays one animation per trigger event).  The Default behaviour is set up as
//                                         follows:
//
//                                         Trigger 0: Side arms clamp onto object.
//                                         Trigger 1: Lift raises..
//                                         Trigger 2: Lift lowers.
//                                         Trigger 3: Side arms unclamp from object.
//                                         Trigger 4: Side arms clamp onto object (event pointer has jumped back to the 1st entry)
//
//                                         It's important to note that there is currently no script support for actually lifting an
//                                         object, the LD's will need to coordinate a second attached mover synchronised with the one
//                                         moving the forklift.
//
//  ForkliftActionList:                    This is a list of events that are stepped through in order (0, 1, 2, etc...) each time a
//                                         trigger event ocurrs (one trigger = one step through the list).  The available list of
//                                         animation events are as follows:
//
//                                         ClampOntoObject:     Lift is down, animates side arms clamping onto an object.
//                                         UnclampFromObject:   Lift is down, animates side arms releasing an object.
//                                         RaiseLift:           Side arms are clamped onto an object, animates lift raising.
//                                         LowerLift:           Side arms are clamped onto an object, animates lift lowering.
//
//  ForkliftActionCount:                   The total number of animation event slots used (see ForkliftActionList above), the maximum
//                                         value that can be used here is 8.  Once the number of Trigger events recieved reaches this
//                                         value the next trigger forces the cycle to restart from the first animation event in the list.
//


//
// import the graphic resources we need
//
#exec MESH C3DIMPORT MESH=ARD_ForkliftMesh C3DFILE=MODELS\ARD_Forklift.c3d

//
// variables
//
enum ForkliftAction
{
	ClampOntoObject,
	UnclampFromObject,
	RaiseLift,
	LowerLift,
};

var() ForkliftAction ForkliftActionList[8];
var() int ForkliftActionCount;

var int ForkliftActionIndex;

/*****************************************************************************
  FUNCTION      Trigger
  DESCRIPTION:
  REVISIONS:    00-03-08 Simon  -started-
*****************************************************************************/
function Trigger(actor Other, pawn EventInstigator)
{
    switch(ForkliftActionList[ForkliftActionIndex])
    {
        case ClampOntoObject:
            PlayAnim('Close');
            break;

        case UnclampFromObject:
            PlayAnim('open');
            break;

        case RaiseLift:
            PlayAnim('up');
            break;

        case LowerLift:
            PlayAnim('down');
            break;
    }

    ForkliftActionIndex++;

    if(ForkliftActionIndex >= ForkliftActionCount)
        ForkliftActionIndex = 0;
}

