/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_SecurityCardDevice
*
*  Author        Michel de Messieres
*
*  Date          00-03-02
*
*  Portability   Platform dependent (unreal)
*
*  Description
*
*********************************************************************************/

/*********************************************************************************

								Security Lock

	To use this class as a security lock, set
		bSecurityLock = True

	When the player activates the lock it will send the device's trigger.

								Alarm System Insructions

	Uses the following classes:

	- DS9_SecurityCardDevice
		- DS9_SecurityCardDeviceLevel1
		- DS9_SecurityCardDeviceLevel2
		- DS9_SecurityCardDeviceLevel3

	- DS9_SecurityCard
		- DS9_SecurityCardLevel1
		- DS9_SecurityCardLevel2
		- DS9_SecurityCardLevel3
		- DS9_SecurityCardSpecial - currently for the special light component

	To set up an alarm box:

	1. Create 2 DS9_SecurityMover's

		- Set the Kind variable to Kind_AlarmOff or Kind_AlarmOn - one of each
		- Both brushes should be located at KeyNum 0 when the level loads.
		- KeyNum 0 - Brush is in visible position
		- KeyNum 1 - Brush is in hidden position
		- Note: the DS9_SecurityDevice scans for the closest movers and links to them automatically

	2. Create a DS9_SecurityDevice and place it correctly on the mover.
		- the mesh of the security device is invisible but appears as a card in the editor.
		- it should be placed at the exact point the IK will move the card to in order to activate the alarm.

	3. Link events
		- when alarm is activated all event links from device get Trigger Event
		- when alarm is deactivated, all links get UnTrigger Event
		- Note: Force Fields will turn on if triggered and turn off if untriggered.

	Alarm Box Notes:

		When an alarm box is activated or deactivated, it will pass that to all alarm boxes of same level code.
		Each alarm box will send it's trigger events to all tags when activated.

*************************************************************************************/
class DS9_SecurityCardDevice expands Decoration
	abstract;

/*************************************************************************************
  Sound Variables
**************************************************************************************/

#exec AUDIO IMPORT NAME=DS9_SecurityCardDevice_Activate FILE=sounds\jem_klaxon_actv8.wav
#exec AUDIO IMPORT NAME=DS9_SecurityCardDevice_Alarm FILE=sounds\jem_klax_lp1.wav
#exec AUDIO IMPORT NAME=DS9_SecurityCardDevice_Failure FILE=sounds\telem_failure_02.wav

#exec OBJ LOAD FILE=..\sounds\DS9_Telemetry.uax


/*************************************************************************************
  Data that really shouldn't be here but we can't access in FliTexture.uc
**************************************************************************************/
enum	EPlayMode	// these should match those in FliTexture.uc
{
	PLAY_Stop,
	PLAY_Once,
	PLAY_Loop,
	Play_Stop_Immediate
};

/*************************************************************************************
  Editable Variables
**************************************************************************************/

var()	bool  bSecurityLock;	
var()	bool  bUseLockOnce;		// set false to allow multiple uses
var()	bool  bActivated;		// set true if alarm is activated when level starts
var()	Name  UserTag;			// AI link for Matt
var()	int   LevelCode;		// 1,2,3 or any
var()	bool  bUseOnce;			// set to true to destory device after using
var()   Name  LocalEvent;		// only set off when this specific alarm is activated
var()   Name  TriggeredBy;		// if you set this, only someone with this tag can touch alarm system ( or player )

/*************************************************************************************
  Internal Variables
**************************************************************************************/

//<Simon 00-06-06> var DS9_SecurityMover	SlaveOn;		// points to the mover we handle
//<Simon 00-06-06> var DS9_SecurityMover	SlaveOff;		// points to the mover we handle

var localized String TricorderBig1b;
var localized String SecurityLockName;

var float WaitBumpMessage;

var bool bMovers;						// does this lock use movers

var bool bLocalActivated;

var localized String MilitaryPass;
var localized String SciencePass;

var localized String FailureMessage;

var() sound ActivateSound;
var() sound FailureSound;

var localized string Bump1;
var localized string Bump2;

/*****************************************************************************
  FUNCTION:     IKPosition	- So IK knows where to go
*****************************************************************************/
function IKPosition( out Vector loc, out Rotator rot )
{ 
	loc = Vector( Rotation );
	loc *= ( 5 * DrawScale );
	loc += Location;
	loc.z -= 4 * DrawScale;

	rot = Rotator( Vector( Rotation ) * -1 );
}

event Touch( Actor Other )
{
	if( WaitBumpMessage > 0 )
		return;

	if( Level.Player == Other && Level.Player.myHud != None )
	{
		Level.Player.myHud.HudMessage( GetBumpMessage() );
		WaitBumpMessage = 5.0;
	}
}

event Bump( Actor Other )
{
	if( WaitBumpMessage > 0 )
		return;

	if( Level.Player == Other && Level.Player.myHud != None )
	{
		Level.Player.myHud.HudMessage( GetBumpMessage() );
		WaitBumpMessage = 5.0;
	}
}

function Tick( float deltaTime )
{
	WaitBumpMessage -= deltaTime;
}

function String GetBumpMessage()
{
	local string str;

	if( LevelCode > 20 )
		return "";	// temp hack to fix Nicks box from causing any issues in Kira's level

	str = Bump1 $ " " $ LevelCode $ " " $ Bump2;

	return( str );
}

/*****************************************************************************
  FUNCTION:     Failure
*****************************************************************************/
function Failure()
{
	if( FailureSound != None )
		PlaySound( FailureSound, Slot_None, 0.25 );

	if( Level.Player.myHud != None )
		Level.Player.myHud.HudMessage( FailureMessage );
}

/*****************************************************************************
  FUNCTION:     GetTricorderText
*****************************************************************************/
function String GetLevelString()
{
	local string str;
	str = TricorderBig1 $ " ";

	if( LevelCode != 9999 )
		str = str $ levelCode;
	else
		str = str $ "1";
	str = str $ " ";
	str = str $ TricorderBig1b;
	return ( str );
}

/*****************************************************************************
  FUNCTION:     GetTricorderText
*****************************************************************************/
function String GetTricorderText( int Line )
{
	switch( Line )
	{
		case 1:
			return TricorderName;
			break;
		case 2:
			return GetLevelString();
			break;
		case 3:
			return TricorderBig2;
			break;
		case 4:
			return TricorderSub1;
			break;
		case 5:
			return TricorderSub2;
			break;
		case 6:
			return TricorderSub3;
			break;	
	}
}

/*************************************************************************************************************
  FUNCTION:     PostBeginPlay
*************************************************************************************************************/
function PostBeginPlay()
{
	GetMovers();

	if( bActivated )
	{
		BrushOn();
		MeshOn();
		if( !bSecurityLock )
			AmbientSound = Sound'DS9_SecurityCardDevice_Alarm';
	}
}

/*************************************************************************************************************
  FUNCTION:     ActivateAll
*************************************************************************************************************/
function ActivateAll()
{
	local DS9_SecurityCardDevice A;

	foreach AllActors( class 'DS9_SecurityCardDevice', A )
	{
		if( A.LevelCode == LevelCode )
		if( A.bSecurityLock == False )
		if( A != self )
			A.NoCheckActivate();
	}
}

/*************************************************************************************************************
  FUNCTION:     DeactivateAll
*************************************************************************************************************/
function DeactivateAll()
{
	local DS9_SecurityCardDevice A;

	foreach AllActors( class 'DS9_SecurityCardDevice', A )
	{
		if( A.LevelCode == LevelCode )
		if( A.bSecurityLock == False )
		if( A != self )
			A.NoCheckDeactivate();
	}
}

/*************************************************************************************************************
  FUNCTION:     DoTrigger
*************************************************************************************************************/
function DoTrigger()
{
	local Actor A;
	if( Event != '' )
	{
		foreach AllActors( class 'Actor', A, Event )
		{
			A.Trigger( self, Level.Player );
		}

		foreach GhostActors( class 'Actor', A, Event )
			A.Trigger( self, Level.Player );
	}
}

/*************************************************************************************************************
  FUNCTION:     DoUnTrigger
*************************************************************************************************************/
function DoUnTrigger()
{
	local Actor A;
	if( Event != '' )
	{
		foreach AllActors( class 'Actor', A, Event )
			A.Trigger( self, Level.Player );	// currently based on a toggle ideology
	}
}

/*************************************************************************************************************
  FUNCTION:     DoLocalUnTrigger
*************************************************************************************************************/
function DoLocalUnTrigger()
{
	local Actor A;

	if( bLocalActivated == False )
		return;

	bLocalActivated = False;

	if( LocalEvent != '' )
	{
		foreach AllActors( class 'Actor', A, LocalEvent )
			A.Trigger( self, Level.Player );	// currently based on a toggle ideology
	}
}

/*************************************************************************************************************
  FUNCTION:     DoLocalTrigger
*************************************************************************************************************/
function DoLocalTrigger( actor Other, pawn EventInstigator )
{
	local Actor A;

	if( bLocalActivated )
		return;

	bLocalActivated = True;

	if( LocalEvent != '' )
	{
		foreach AllActors( class 'Actor', A, LocalEvent )
			A.Trigger( Other, EventInstigator );	// currently based on a toggle ideology

		foreach GhostActors( class 'Actor', A, LocalEvent )
			A.Trigger( Other, EventInstigator );	
	}
}

/*************************************************************************************************************
  FUNCTION:     GetMovers
*************************************************************************************************************/
function GetMovers()
{
//<Simon 00-06-06> 	local DS9_SecurityMover A;

	if( !bMovers )
		return;

//<Simon 00-06-06> 	ForEach RadiusActors( class 'DS9_SecurityMover', A, 50 )
//<Simon 00-06-06> 	{	
//<Simon 00-06-06> 		if( A.Kind == Kind_AlarmOn )
//<Simon 00-06-06> 			SlaveOn = A;	
//<Simon 00-06-06> 		if( A.Kind == Kind_AlarmOff )
//<Simon 00-06-06> 			SlaveOff = A;
//<Simon 00-06-06>
//<Simon 00-06-06> 		if( SlaveOn != None && SlaveOff != None )
//<Simon 00-06-06> 			break;
//<Simon 00-06-06> 	}

//<Simon 00-06-06> 	if( SlaveOn == None )
//<Simon 00-06-06> 		BroadCastMessage( "Failed to find SlaveOn" );
//<Simon 00-06-06> 	if( SlaveOff == None )
//<Simon 00-06-06> 		BroadCastMessage( "Failed to find SlaveOff" );
}


/*************************************************************************************************************
  FUNCTION:     SetLights
*************************************************************************************************************/
function SetLights( bool bOn )
{
	local DS9_SecurityCardLight A;

	if( bSecurityLock )
		return;

	ForEach AllActors( class 'DS9_SecurityCardLight', A )
	{	
		if( A.LevelCode == LevelCode )
		{
			if( bOn )
				A.On();
			else
				A.Off();
		}
	}
}

/*****************************************************************************
  FUNCTION:     BrushOn
*****************************************************************************/
function BrushOn()
{
	if( !bMovers )
		return;

//<Simon 00-06-06> 	if( SlaveOn != None )
//<Simon 00-06-06> 		SlaveOn.On();
//<Simon 00-06-06> 	if( SlaveOff != None )
//<Simon 00-06-06> 		SlaveOff.Off();
}

/*****************************************************************************
  FUNCTION:     BrushOff
*****************************************************************************/
function BrushOff()
{
	if( !bMovers )
		return;

//<Simon 00-06-06> 	if( SlaveOn != None )
//<Simon 00-06-06> 		SlaveOn.Off();
//<Simon 00-06-06> 	if( SlaveOff != None )
//<Simon 00-06-06> 		SlaveOff.On();
}

/*****************************************************************************
  FUNCTION:     ToggleBrush
*****************************************************************************/
function ToggleBrush()
{
//<Simon 00-06-06> 	if( SlaveOn == None )
//<Simon 00-06-06> 		return;
//<Simon 00-06-06>
//<Simon 00-06-06> 	if( SlaveOn.IsOn() )
//<Simon 00-06-06> 		BrushOff();
//<Simon 00-06-06> 	else
//<Simon 00-06-06> 		BrushOn();
}

/*****************************************************************************
  FUNCTION:     NoCheckActivate
*****************************************************************************/
function NoCheckActivate()
{
	if( bActivated )
		return;

	bActivated = True;

	BrushOn();

	MeshOn();

	DoTrigger();
	PlaySound( ActivateSound, Slot_None,0.25, false, , 1.2 );

	if( !bSecurityLock )
		AmbientSound = Sound'DS9_SecurityCardDevice_Alarm';
}

/*****************************************************************************
  FUNCTION:     MeshOn
*****************************************************************************/
function MeshOn()
{
}

/*****************************************************************************
  FUNCTION:     MeshOff
*****************************************************************************/
function MeshOff()
{
}

/*****************************************************************************
  FUNCTION:     Activate
*****************************************************************************/
function Activate()
{
	if( bActivated )
		return;

	NoCheckActivate();

	if( !bSecurityLock )
	{
		if( Level.DialogInput != None )
			Level.DialogInput.bAlarmTriggered = true;
		ActivateAll();
	}

	SetLights( true );

	if( bUseOnce )
		Destroy();	// never more never more
}

/*************************************************************************************************************
  FUNCTION:     Trigger
*************************************************************************************************************/
function Trigger( actor Other, pawn EventInstigator )
{
	if( TriggeredBy != '' )
	if( Other.Tag != TriggeredBy )
		return;	// this pawn not allowed to touch this alarm

	// NOTE
	// this check fails if pawn is in trigger zone when it becomes alarmed
	// the fix is to make the trigger repeatable every half second say so that it will trigger it
	if( Pawn( Other ) != None )
	if( Pawn( Other ).IsInState( 'Sequence' ) == False )
	if( DS9_TurretController( Other ) == None ) 
		return;	// pawn is randomly walking by and should not affect alarm

	// check to send local event
	DoLocalTrigger( Other, EventInstigator );		// this only goes if it is off

	if( bActivated )
		return;			// pawns NEVER turn off alarm systems

	Activate();			// turn on the entire system
}

function TurnOn()
{
	if( bActivated )
		return;

	DoLocalTrigger( self, Level.Player );		// this only goes if it is off

	Activate();			// turn on the entire system
}

function TurnOff()
{
	if( ! bActivated )
		return;

	DoLocalUnTrigger();		// this only goes if it is off

	Deactivate();			// turn on the entire system
}

/*****************************************************************************
  FUNCTION:     NoCheckDeactivate
*****************************************************************************/
function NoCheckDeactivate()
{
	if( bSecurityLock && bUseLockOnce )
		return;

	if( ! bActivated )
		return;

	bActivated = False;

	BrushOff();

	MeshOff();

	DoLocalUnTrigger();	// we turn off with the system but only turn on with a local trigger

	DoUnTrigger();

	PlaySound( ActivateSound, Slot_None, 0.25, false, , 0.8 );
	AmbientSound = None;
}

/*****************************************************************************
  FUNCTION:     Deactivate
*****************************************************************************/
function Deactivate()
{
	if( ! bActivated )
		return;

	NoCheckDeactivate();

	SetLights( false );

	if( !bSecurityLock )
	{
		if( Level.DialogInput != None )
			Level.DialogInput.bAlarmTriggered = true;

		DeactivateAll();
	}
}

/*****************************************************************************
  FUNCTION:     Destroyed
*****************************************************************************/
function Destroyed()
{
	AmbientSound = None;
}

/*****************************************************************************
  FUNCTION      SetFlick
  DESCRIPTION:
  REVISIONS:    99-09-13 Michel  -started-
*****************************************************************************/
function SetFlick( Texture theTex, EPlayMode mode )
{
	local FliTexture theFlick;

	theFlick = FliTexture( theTex );
	if( theFlick == None )
		return;

	switch( mode )
	{
		case Play_Loop:
				theFlick.Mode = Play_Loop;
			break;
		case Play_Once:
				theFlick.Mode = Play_Once;
			break;		
		case Play_Stop:
			if( theFlick.Mode != Play_Stop )
				theFlick.Mode = Play_Once;		// let it finish
			break;
		case Play_Stop_Immediate:
				theFlick.Mode = Play_Stop;	
			break;
	}
}


/*****************************************************************************
  FUNCTION      SetFlickSpeed
  DESCRIPTION:
  REVISIONS:    99-09-13 Michel  -started-
*****************************************************************************/
function SetFlickSpeed( Texture theTex, float newRate )
{
	local FliTexture theFlick;

	theFlick = FliTexture( theTex );
	if( theFlick == None )
		return;

	theFlick.Rate = newRate;
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
