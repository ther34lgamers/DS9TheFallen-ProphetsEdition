/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         Baj_Puzzle
*
*********************************************************************************/
class Baj_Puzzle expands Effects;

var() name ActivateTag;
var() name SequenceTag[4];		// in the proper order
var() float OpenDoorDelayTime;
var() float CloseDoorDelayTime;
var() float ResetDelayTime;
var() float AfterResetDelayTime;
var() sound ResetSound;
var() bool bDoorResets;
var() bool bEnabled;

var Baj_PuzzleTrigger theTrigger[4];

var int theState[4];

//--------------------------------
function Trigger( actor Other, pawn EventInstigator )
//--------------------------------
{
	if( !bEnabled )
	{
		bEnabled = true;
		SetTriggers( true );
	}
}

function Activate( int slot )
{
	// all lower sl
	local int i;
	local int count;

	if( theState[slot] == 1 ) // if already on skip
		return;

	On( slot );

	// how many have we done
	for( i = 0; i < 4; ++i )
	{
		if( theState[i] == 1 )
			++count;
	}

	// see if we missed one
	if( count == 1 ) // if only 1 leave them in
		return;

	// for this one to be correct:
	// slot 1 must be valid
	// all higher must be empty
	// all lower must be full

	if( theState[0] != 1 )
	{
		GotoState( 'Reset' );
		return;
	}

	for( i = 0; i < slot; ++i )
	{
		if( theState[i] == 0 ) // if lower one has not been activated
		{
			GotoState( 'Reset' );
			return;   
		}	
	}

	for( i = slot + 1; i < 4; ++i )
	{
		if( theState[i] == 1 ) // if higher one has been activated
		{
			GotoState( 'Reset' );
			return;
		}	
	}

	if( slot == 3 )
		GotoState( 'OpenDoor' );
}

auto state Active
{
	function Trigger( actor Other, pawn EventInstigator )
	{
		local int i;

		Global.Trigger( Other, EventInstigator );

		for( i = 0; i < 4; ++i )
		{

			if( SequenceTag[i] == Other.Tag )
			{
				Activate( i );
				theTrigger[i] = Baj_PuzzleTrigger( Other );
				theTrigger[i].bWorking = false;
			}
		}
	}
}

function PostBeginPlay()
{
	if( ! bEnabled )
		SetTriggers( false );
}

function SetTriggers( bool bOn )
{
	local Baj_PuzzleTrigger A;
	local int i;

	foreach AllActors( class'Baj_PuzzleTrigger', A )
	{
		for( i = 0; i < 4; ++i )
		{
			if( SequenceTag[i] == A.Tag )
			{
				log( "Set " $A.Tag $ " " $ bOn );
				A.bEnabled = bOn;	
			}
		}
	}
}

state OpenDoor
{
	begin:
		Sleep( OpenDoorDelayTime );
		MoverOn( ActivateTag );
		LightOn( ActivateTag );
		DoEvent();

		if( bDoorResets == False )
			GotoState( 'Dormant' );
		else
		{
			Sleep( CloseDoorDelayTime );
			MoverOff( ActivateTag );
			LightOff( ActivateTag );
			DoEvent();
			GotoState( 'Reset' );
		}
}

state Dormant
{
	function Trigger( actor Other, pawn EventInstigator )
	{
		local int i;

		Global.Trigger( Other, EventInstigator );

		for( i = 0; i < 4; ++i )
		{
			if( SequenceTag[i] == Other.Tag )
				return;
		}

		// reset
		GotoState( 'Dormant', 'exit' );

	}

	exit:
		MoverOff( ActivateTag );
		LightOff( ActivateTag );
		DoEvent();
		GotoState( 'Reset' );

	begin:
}

state Reset
{
	begin:
		Sleep( ResetDelayTime );
		if( ResetSound != None )
			PlaySound( ResetSound, Slot_None );
		Sleep( AfterResetDelayTime );
		AllOff();
		Sleep( 1.0 );
		GotoState( 'Active' );
}

function AllOff()
{
	local int i;
	for( i = 0; i < 4; ++i )
	{
		Off( i );
		if( theTrigger[i] != None )
			theTrigger[i].bWorking = true;
	}
}

function On( int i )
{
	if( theState[i] == 1 )
		return;

	theState[i] = 1;

	MoverOn( SequenceTag[i] );
	LightOn( SequenceTag[i] );
}

function Off( int i )
{
	if( theState[i] == 0 )
		return;

	theState[i] = 0;

	MoverOff( SequenceTag[i] );
	LightOff( SequenceTag[i] );
}

function LightOn( name theTag )
{
	local TriggerLight A;

	if( theTag == '' )
		return;

	ForEach AllActors( class'TriggerLight', A, theTag )
	{
		if( A.bInitiallyOn == False )
			A.Trigger( Level.Player, Level.Player );
	}
}

function LightOff( name theTag )
{
	local TriggerLight A;

	if( theTag == '' )
		return;

	ForEach AllActors( class'TriggerLight', A, theTag )
	{
		if( A.bInitiallyOn == True )
			A.Trigger( Level.Player, Level.Player );
	}
}

function MoverOn( name theTag )
{
	local Mover A;

	if( theTag == '' )
		return;

	ForEach AllActors( class'Mover', A, theTag )
		A.GotoState( 'TriggerToggle', 'open' );
}

function MoverOff( name theTag )
{
	local Mover A;

	if( theTag == '' )
		return;

	ForEach AllActors( class'Mover', A, theTag )
			A.GotoState( 'TriggerToggle', 'close' );
}

function DoEvent()
{
	local Actor A;

	if( Event == '' )
		return;

	ForEach AllActors( class'Actor', A, Event )
		A.Trigger( Level.Player, Level.Player );
}

