/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_EventManager
*
*  Author        Michel de Messieres
*
*  Date          00-05-07
*
*  Description   Sends a trigger if it gets a series of events in order.
*
*********************************************************************************/

/***************************************************************************

	For each Actor which is sending events to CTV_EventManager:
		Actor's Event = CTV_EventManager's Tag
		Actor's Tag is unique and listed in InputTags[]

	Set WrongEvent to the event when the sequence resets.

	Set Event for when the sequence is correctly finished.

****************************************************************************/

class CTV_EventManager expands Triggers;

const MaxInputs = 8;

var(CTV_EventManager) name WrongEvent[8];	// Events to generate when wrong result.
var(CTV_EventManager) bool bRepeatable;		// can we repeat

var(CTV_EventManager) name InputTags[8];	// The actors we receive events from

var int NumTags;

var int Count;		// how many inputs we received
var bool bWrong;	// were any inputs wrong yet

function PostBeginPlay()
{
	local int i;

	for( i = 0; i < MaxInputs; ++i )	// get the number of inputs
	{	
		if( InputTags[i] == '' )
			break;
		else
			++NumTags;
	}
}

function SendAnEvent( name theEvent )
{
	local Actor A;

	if( theEvent == '' )
		return;

	ForEach AllActors( class 'Actor', A, theEvent )	// send the event		
		A.Trigger( Self, None );
}

function Reset()
{
	local int i;

	for( i = 0; i < MaxInputs; ++i )
		SendAnEvent( WrongEvent[i] ); // need to send a bunch of events since objects may not be afford to have all the same tag
	bWrong = False;
	Count = 0;
}

function SequenceCompleted()
{
	SendAnEvent( Event );

	if( bRepeatable )
		Reset();
	else
		Destroy();
}

function Trigger( actor Other, pawn EventInstigator )
{
	if( Other.Tag != InputTags[ Count ] )
		bWrong = True;
		
	++Count;

	if( Count >= NumTags )	// are we finished
	{
		if( bWrong )
			Reset();
		else
			SequenceCompleted();
	}
}

