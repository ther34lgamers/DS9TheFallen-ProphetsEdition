/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_ActorDestroyer
*
*  Author        Simon Hallam
*
*  Date          00-01-27
*
*  Portability   Platform dependent (unreal)
*
*  Description   Object designed to work with a trigger to destroy a specific
*                object identified by it's event tag info
*********************************************************************************/
class CTV_ActorDestroyer expands Triggers;

//
// import the graphic resources we need
//
#exec Texture Import File=Textures\ActorDestroyer.pcx Name=ActorDestroyerTexture Mips=Off Flags=2

//
// variables
//
var() bool bDestroyMyselfAswell;

/*****************************************************************************
  FUNCTION      Trigger
  DESCRIPTION:
  REVISIONS:    00-01-27 Simon  -started-
*****************************************************************************/
event Trigger(actor Other, pawn EventInstigator)
{
	local actor MatchingActor;

    if(Event == '')
        return;

	foreach AllActors(class'actor', MatchingActor, Event)
        MatchingActor.Destroy();

    if(bDestroyMyselfAswell)
        Destroy();
}

//
// default properties
//
