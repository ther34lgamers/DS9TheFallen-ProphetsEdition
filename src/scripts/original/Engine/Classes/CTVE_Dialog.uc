/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTVE_Dialog
*
*  Author        Michel de Messieres
*
*  Description   Handles dialog betweeen players
*
*********************************************************************************/

/********************************************************************************

	Uses file "DS9_Conversations.int" in DS9\System\

	Commands are executed line by line.
	
		SPEAKER=Player							Makes the speaker the player.
		SPEAKER=cardassianTag					Makes an actor with Tag 'cardassianTag' the speaker.
		PRINT="Some sample text."				Prints the message to the screen.
		PLAY=TestConv							Plays the wave file TestConv.wav
		PLAYNODELAY=TestConv					Plays the wave file but does not wait until it finishes to continue.
		PAUSE=1.5								Pauses the dialog for 1.5 seconds.
		EVENT=blowUpThings						Sends all actors with Tag 'blowUpThings' a Trigger.

	CHECKIF GOTO ELSE commands:

		CHECKIF TIMEPASSED=60.0 GOTO=laterDialog ELSE=initDialog

			This plays dialog [laterDialog] if 60 seconds have passed or [iniDialog] if not.

		The special commands for CHECKIF are:

			TIMEPASSED		- how much time has passed
			HASAMMO			- do we have this much ammo
				ITEM			- CHECKIF HASAMMO=25 ITEM=DS9_Phaser GOTO=dlga ELSE=dlgb

		You can call GOTO directly as:
			GOTO=newDialog	- it's ok to call on running dialog if you want to establish a loop

	Notes on commands:

		'PLAY='
			- begins playing a sound and doesn't execute next command until sound finishes.
			- a delay of PauseBetweenLines is added between lines.
			- customize the delay by adding PAUSE after a SAY command.
			- To print text with the speech, use the 'PRINT' command BEFORE the 'SAY' command.
			- Note: PLAY will execute any sound, not just speech messages.

		'SPEAKER='
			- to make an actor speaker, do SPEAKER=theTag	
			- you can set this to PLAYER, WORF, SISKO, KIRA  ( All are treated equally as the player )
			- you can set speaker as OBRIEN, BASHIR, SHIP ( ALl treated equally as ship )

		
	Notes on features:

		bMultiUse
			Normally, a dialog deletes itself after it is used.
			Set this true to allow the dialog to be used multiple times.


**********************************************************************************/
class CTVE_Dialog expands Actor
	native;

// #exec OBJ LOAD FILE=D:\DS9\Sounds\E3Speech.uax 
#exec AUDIO IMPORT FILE=D:\DS9\Conversations\TestConv.wav	NAME=TestConv GROUP="Conversations"

#exec AUDIO IMPORT FILE=D:\DS9\Conversations\Ensign.wav				NAME=Ensign				GROUP="Conversations"
#exec AUDIO IMPORT FILE=D:\DS9\Conversations\Sisko_ensign.wav		NAME=Sisko_ensign		GROUP="Conversations"
#exec AUDIO IMPORT FILE=D:\DS9\Conversations\Sisko_ensign_en.wav	NAME=Sisko_ensign_en	GROUP="Conversations"

/*** Editable ***/

var( CTVE_Dialog ) float PauseBetweenLines;		// natural pause between lines
var( CTVE_Dialog ) bool  bMultiUse;				// do we keep it around multiple times

var( CTVE_Dialog ) class<Inventory> beamDownItem[8]; // which items to beam down
const MAX_BEAM_DOWN_ITEMS = 8;

/*** Internal ***/
var bool  bCommunication;				// phone call conversation?
var int   Line;							// which line we are on currently
var float TimeDelay;					// the time delay we got from the Wait event
var Actor Speaker;						// who is currently speaking
var Name SpeakerName;					// which dialog we are currently executing
var String DialogName;

native(840) final function PlayDialogLine( String DialogName, Int Line );

event SendEvent( name theEvent );
event DisplayText( String theText );
event TalkSound( String filePath, bool bDelay );
event Pause( float theDelay );
event DialogCompleted();
event SwitchSection( string NewSection );
event BeamDown( string code );
event bool HasItem( name theItem );
event bool HasAmmo( float amount, name theItem );
event bool TouchingClass( name theClass );
event bool TimePassed( float time );

event SetPauseDelay( float theDelay )
{
	PauseBetweenLines = theDelay;
}

/*****************************************************************************
  EVENT:        SetSpeaker
*****************************************************************************/
event SetSpeaker( Name theTag )			// SPEAKER=DS9_Sisko
{
	local Actor A;

	SpeakerName = theTag;

	Speaker = None;

	// check for special case tags
	if( theTag == 'SISKO' ) 
	{
		if( Level.Player.Tag == 'DS9_Sisko' )
			Speaker = Level.Player;
		return;
	}
	else if( theTag == 'KIRA' ) 
	{
		if( Level.Player.Tag == 'DS9_Kira' )
			Speaker = Level.Player;
		return;
	}
	else if( theTag == 'WORF' ) 
	{
		if( Level.Player.Tag == 'DS9_Worf' )
			Speaker = Level.Player;
		return;
	}
	else if( theTag == 'PLAYER' )
	{
		Speaker = Level.Player;	// speaker is now the player
		return;
	}

	foreach AllActors( class 'Actor', A, theTag )
	{
		if( Speaker != None )
			BroadCastMessage( "SPEAKER command found multiple actors with the same Tag!" );
		Speaker = A;
	}
}

/*****************************************************************************
  STATE:        RunCommunication
*****************************************************************************/
function RunCommunication( int talkTo )
{
	// state overrides
	DialogName = "";
}

/*****************************************************************************
  STATE:        Dormant
*****************************************************************************/
auto state Dormant
{
	function Trigger( actor Other, pawn EventInstigator )
	{
		DialogName = TextInfo;
		GotoState( 'ExecutingDialog' );
	}
}

/*****************************************************************************
  STATE:        ExecutingDialog
*****************************************************************************/
state ExecutingDialog
{
	function RunCommunication( int talkTo )
	{
	}

	event BeamDown( string code )
	{
		local int i;
		local int Count;
		
		Count = -1;

		if( code == "ALL" )	   Count = -1;
		else if( code == "1" ) Count = 0;
		else if( code == "2" ) Count = 1;
		else if( code == "3" ) Count = 2;
		else if( code == "4" ) Count = 3;
		else if( code == "5" ) Count = 4;
		else if( code == "6" ) Count = 5;
		else if( code == "7" ) Count = 6;
		else if( code == "8" ) Count = 7;

		if( Count == -1 )
		{
			for( i = 0; i < MAX_BEAM_DOWN_ITEMS; ++i )
			{
				if( beamDownItem[i] != None )
				{
					Level.Player.BeamDownItem( Level.Player.Location, beamDownItem[i] );
				}
			}
		}
		else if( Count >= 0 && Count <= MAX_BEAM_DOWN_ITEMS )
		{
			if( beamDownItem[Count] != None )
				Level.Player.BeamDownItem( Level.Player.Location, beamDownItem[Count] );		
		}
	}

	event bool HasItem( name theItem )
	{
		local Inventory Inv;
		Inv = Level.Player.Inventory;
		while( Inv != None )
		{
			if( Inv.IsA( theItem ) )
				return true;

			Inv = Inv.Inventory;
		}
		return false;
	}

	event bool HasAmmo( float amount, name theItem )
	{
		local Inventory Inv;
		Inv = Level.Player.Inventory;
		while( Inv != None )
		{
			if( Inv.IsA( theItem ) )
			{
				if( Weapon( Inv ) != None )
				{
					if( Weapon( Inv ).AmmoType.AmmoAmount >= amount )
						return true;
					else
						return false;
				}
				else if( Ammo( Inv ) != None )
				{
					if( Ammo( Inv ).AmmoAmount >= amount )
						return true;
					else
						return false;
				}
				else
					return false;
			}

			Inv = Inv.Inventory;
		}
		return false;
	}

	event bool TouchingClass( name theClass )
	{
		local Actor A;
		local vector v;

		ForEach AllActors( class'Actor', A )
		{
			if( A.IsA( theClass ) )
			{
				v = Level.Player.Location - A.Location;
				if( v.Z > -A.CollisionHeight )
				if( v.Z <  A.CollisionHeight )
				{
					v.Z = 0;
					if( VSize( v ) < A.CollisionRadius )
						return true;
				}
			}
		}
		return false;
	}

	event bool TimePassed( float time )
	{
		if( Level.TimeSeconds > time )
			return true;
		return false;
	}

	event SwitchSection( string NewSection )
	{
		DialogName = NewSection;
		Line = 0;	// line will increment to 1 in a moment
	}

	event SendEvent( name theEvent )		// EVENT=someTrigger
	{
		local Actor A;
		if( theEvent != '' )
		{
			foreach AllActors( class 'Actor', A, theEvent )
				A.Trigger( self, Level.Player );	// change this to accept a source actor
		}
	}

	event DisplayText( String theText )		// PRINT="A Message"
	{
		if( Level.Player.myHud != None )
			Level.Player.myHud.HudText( theText, 4 );	// we will set time once we get the talksound() event
	}

	event TalkSound( String filePath, bool bDelay )		// PLAY= 
	{
		local Sound theSound;
		theSound = sound( DynamicLoadObject( "Engine.Conversations." $filePath, class'Sound' ) );
		
		if( Speaker != None )
			Speaker.PlaySound( theSound, SLOT_None, 1.0 );
		else if( bCommunication )
		{
			SetLocation( Level.Player.Location );	// make sure they hear us
			PlaySound( theSound, SLOT_None, 1.0 );	// play sound but not from pawn since no mouth shapes
		}
		else
			BroadCastMessage( "No Speaker!" );

		if( bDelay )
		{
			TimeDelay = GetSoundDuration( theSound ) + PauseBetweenLines;	
			GotoState( 'ExecutingDialog', 'pause' );
			Level.Player.myHud.HudText( "", TimeDelay );	
		}
	}

	event DialogCompleted()
	{
		GotoState( 'ExecutingDialog', 'exit' );
	}

	event Pause( float theDelay )	// PAUSE=1.5
	{
		TimeDelay = theDelay;
		Level.Player.myHud.HudText( "", TimeDelay );
		GotoState( 'ExecutingDialog', 'pause' );
	}

	begin:
		Line = 1;	// start at line 1
//		log( "Playing Dialog: " $DialogName $" First Line: " $Line );

	executeLine:
		PlayDialogLine( DialogName, Line );
		++Line;
		Sleep( 1.0 );

		Goto( 'executeLine' );

	pause:
		Sleep( TimeDelay );
		++Line;
		Goto( 'executeLine' );

	exit:
		if( bMultiUse )
			GotoState( 'Dormant' );	// don't destroy because used multiple time
		else
			Destroy();	// kill it
}

/*****************************************************************************
  STATE:        DefaultProperties
*****************************************************************************/
