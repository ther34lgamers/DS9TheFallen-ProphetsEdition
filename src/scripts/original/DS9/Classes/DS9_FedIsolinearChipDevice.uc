/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FedIsolinearChipDevice
*
*  Author        Michel de Messieres
*
*  Date          99-12-12
*
*  Portability   Platform dependent (unreal)
*
*  Description   
*
*********************************************************************************/

/********************************************************************************

FEDERATION ISOLINEAR CHIP SYSTEM

The chip system is composed of 3 parts:
	Chip    -    Reader    -    Writer

There are 3 different systems, color coded as:
	Red    -    Yellow    -    Blue

	 A writer will program an unprogrammed chip of matching color.
	 A reader will read a programmed chip of matching color.
	 When a reader gets a valid chip, it sends its event to all actors with matching tags.

DEMO MAP

	 The demo map demonstrates all three chip systems.
	 Each chip must be programmed at a writer.
	 The chip can then be used to shut down one of the steam jets.

 
TYPICAL EXECUTION

	1.	Player finds unprogrammed chip somewhere.
	2.	Player takes chip to a Writer of matching color.
	3.	Player selects chip in inventory.
	4.	Writer programs the chip.
	5.	Player gets chip back from Writer.
	6.	Player takes chip to a Reader of matching color.
	7.	Player selects chip in inventory.
	8.	Reader sends an event which opens a door, shuts down something, etc.

CLASSES

	Actor -> DS9_FedIsolinearChipDevice ->

		DS9_FedIsolinearChipReaderRed
		DS9_FedIsolinearChipReaderYellow
		DS9_FedIsolinearChipReaderBlue

		DS9_FedIsolinearChipWriterRed
		DS9_FedIsolinearChipWriterYellow
		DS9_FedIsolinearChipWriterBlue

		DS9_FedIsolinearChipReaderRedMossy
		DS9_FedIsolinearChipReaderYellowMossy
		DS9_FedIsolinearChipReaderBlueMossy

		DS9_FedIsolinearChipWriterRedMossy
		DS9_FedIsolinearChipWriterYellowMossy
		DS9_FedIsolinearChipWriterBlueMossy

		Note: Mossy devices are the same, they just look older.

	Inventory -> CTVE_Inventory -> DS9_FedIsolinearChip

		DS9_FedIsolinearChipRed
		DS9_FedIsolinearChipYellow
		DS9_FedIsolinearChipBlue


VARIABLES

	DS9_FedIsolinearChipDevice

		bMultipleUses
			Set true if you want player to be able to use device multiple times.

	DS9_FedIsolinearChip

		bUseOnce
			Set true if you want device to only be used once.	

		bProgrammed
			Set this true if the chip is already programmed when the player picks it up.

BUG NOTES

	 IK system is not implemented yet. 
		-	To insert a chip, get close to the device and select chip in the inventory.
		-	To remove a chip from a device, bump into it.

	 The flashing light on the devices is messed up.

***********************************************************************************/

class DS9_FedIsolinearChipDevice expands Decoration
	abstract;

#exec OBJ LOAD FILE=..\sounds\DS9_Defiant.uax
#exec OBJ LOAD FILE=..\sounds\DS9_Telemetry.uax

var Texture RedLightTex;

var( DS9_FedIsolinearChipDevice ) float InsertTime;		// how long it takes for reader to pull card in
var( DS9_FedIsolinearChipDevice ) float ReadTime;		// how long it takes for reader to determine if card is good
var( DS9_FedIsolinearChipDevice ) float EjectTime;		// how long it takes to process a successful chip
var( DS9_FedIsolinearChipDevice ) float ProcessTime;	// how long it takes for reader to begin ejection
var( DS9_FedIsolinearChipDevice ) float EjectPercent;	// percent of dist we eject
var( DS9_FedIsolinearChipDevice ) bool  bMultipleUses;	// can we use this one over and over

var DS9_FedIsolinearChip chip;	// the chip in our slot, if any

var float	SlideTime;			// how long we have been sliding
var vector	StartSlide;			// where chip begin auto slide in
var vector	EndSlide;			// where chip ends auto slide in
var int		ColorCode;			// blue 1 - red 2 - yellow 3
var bool	bWriter;			// the device is either a reader or writer
var bool    bUsed;
var float   StandDistance;

var() localized string WriteChipMessage; 
var() localized string ProcessingChipMessage;      
var() localized string NeedRedChipMessage; 
var() localized string NeedBlueChipMessage; 
var() localized string NeedYellowChipMessage; 
var() localized string ChipNotProgrammedMessage; 
var() localized string ChipAlreadyProgrammedMessage;  
var() localized string DeviceAlreadyReadMessage;  
var() localized string DeviceAlreadyWroteMessage;  
var() localized string BankFullMessage;
var() localized string DeviceBusyMessage;
var() localized string BumpMessage;

var() sound ReceiveChipSound;
var() sound RejectChipSound;
var() sound ProcessChipSound;
var() sound BadProgramSound;
var() sound WriteChipSound;

/*****************************************************************************
  STATE:		Dormant
  DESCRIPTION:
  REVISIONS:    99-12-12 Michel  -started-
*****************************************************************************/
auto state Dormant
{
	sliding:
		GotoState( 'Sliding' );

	begin:
		if( chip != None && GetChipBack( chip ) == false )
			Touch( Level.Player ); // give the player back the chip
}

/*****************************************************************************
  STATE:		Active
  DESCRIPTION:
  REVISIONS:    99-12-12 Michel  -started-
*****************************************************************************/
state Active
{
	begin:
		if( ProcessChipSound != None )
			PlaySound( ProcessChipSound, Slot_None, 0.25 );

		Sleep( ReadTime );

		if( ColorCode != chip.ColorCode )
		{
			switch( ColorCode )
			{
				case 1:
					HudMessage( NeedBlueChipMessage );
					break;
				case 2:
					HudMessage( NeedRedChipMessage );
					break;
				case 3:
					HudMessage( NeedYellowChipMessage );
					break;
			}
		
			PlayAccessDeniedSound();

			Sleep( EjectTime );
			
			GotoState( 'Ejecting' );
		}

		if( bWriter )
		{
			if( bUsed && !bMultipleUses )
			{
				HudMessage( DeviceAlreadyWroteMessage );
				GotoState( 'Ejecting' );
				Sleep( 0.2 );
			}
			
			if( chip.bProgrammed )
			{
				HudMessage( ChipAlreadyProgrammedMessage );
				GotoState( 'Ejecting' );
				Sleep( 0.2 );
			}
			
			LightOn();
			Sleep( 0.3 );
			LightOff();
			HudMessage( WriteChipMessage );
			chip.bProgrammed = True;
			DoTrigger();
			bUsed = True;
			PlayWriteChipSound();
			GotoState( 'Ejecting' );

		}
		else
		{
			if( bUsed && !bMultipleUses )
			{
				HudMessage( DeviceAlreadyReadMessage );
				GotoState( 'Ejecting' );
				Sleep( 0.2 );
			}

			if( !chip.bProgrammed )
			{
				HudMessage( ChipNotProgrammedMessage );
				PlayBadProgramSound();
				Sleep( EjectTime );
				GotoState( 'Ejecting' );
			}
			else
			{
				bUsed = True;
				GotoState( 'Processing' );
			}
		}
}

/*****************************************************************************
  STATE:		DoTrigger
*****************************************************************************/
function DoTrigger()
{
		local Actor A;

		if( Event != '' )
			foreach AllActors( class 'Actor', A, Event )
				A.Trigger( self, Level.Player );
}

/*****************************************************************************
  STATE:		Processing
  DESCRIPTION:	Programmed chip is being read, do the event
  REVISIONS:    99-12-12 Michel  -started-
*****************************************************************************/
state Processing
{


	begin:
		HudMessage( ProcessingChipMessage );
		LightOn();
		Sleep( ProcessTime );
		LightOff();
		DoTrigger();

		if( chip.bUseOnce )
			GotoState( 'EatChip' );
		else
		{
			Sleep( EjectTime );
			GotoState( 'Ejecting' );
		}
}

/*****************************************************************************
  STATE:		EatChip
  DESCRIPTION:	Card slides into device and is destroyed
  REVISIONS:    99-12-12 Michel  -started-
*****************************************************************************/
state EatChip
{
	function Tick( float deltaTime )
	{
		SlideTime += deltaTime;
		SetCardPosition();
		if( SlideTime > InsertTime * 2 )
		{
			chip.Destroy();
			chip = None;
			LightOff();
			GotoState( 'Dormant' );				
		}
	}

	begin:
}

/*****************************************************************************
  STATE:		Ejecting
  DESCRIPTION:	Card slides EjectPercent out of slot
  REVISIONS:    99-12-12 Michel  -started-
*****************************************************************************/
state Ejecting
{
	function Tick( float deltaTime )
	{
		SlideTime -= deltaTime;
		if( SlideTime < InsertTime * EjectPercent )
			GotoState( 'Ejecting', 'dormant' );
		SetCardPosition();
	}

	dormant:
		GotoState( 'Dormant' );

	begin:
		LightOff();

		if( GetChipBack( chip ) )
			GotoState( 'Dormant' );
}

/*****************************************************************************
  STATE:		Finished
*****************************************************************************/
state Finished
{
}

/*****************************************************************************
  STATE:		Sliding
  DESCRIPTION:	Card slides into slot
  REVISIONS:    99-12-12 Michel  -started-
*****************************************************************************/
state Sliding
{
	function Tick( float deltaTime )
	{
		SlideTime += deltaTime * 2;
		if( SlideTime > InsertTime )
			GotoState( 'Sliding', 'active' );
		SetCardPosition();
	}

	function BeginState()
	{
		SlideTime = 0;
		if( GetChipBack( chip ) )
			GotoState( 'Active' );
	}
		
	active:
		GotoState( 'Active' );

	failed:
		GotoState( 'Dormant' );
}

/*****************************************************************************
  FUNCTION:     SetCardPosition
  DESCRIPTION:
  REVISIONS:    99-12-12 Michel  -started-
*****************************************************************************/
function SetCardPosition()
{
	local vector path;

	if( chip == None )
		return;

	path = EndSlide - StartSlide;
	path *= ( SlideTime / InsertTime );
	path += StartSlide;

	chip.SetLocation( path );
}

/*****************************************************************************
  FUNCTION:     SetUpChipSlide
  DESCRIPTION:
  REVISIONS:    99-12-12 Michel  -started-
*****************************************************************************/
function SetUpChipSlide()
{ 
	local vector v;
	local rotator r;
	local vector align;
	local vector x, y, z;

	GetAxes( Rotation, x, y, z );

	r = Rotation; 

	align = Vector( r );
	align /= VSize( align );
	v = Location + align * 5 * DrawScale; 
	v += z * 2.5;

	r = Rotator( Vector( Rotation ) * -1 );

	chip.SetRotation( r ); // only need to do this once here

	StartSlide = v;
	EndSlide = v - align * 4 * DrawScale;	
}

/*****************************************************************************
  FUNCTION:     IKPosition	- So IK knows where to go
*****************************************************************************/
function bool IKPosition( out Vector loc, out Rotator rot )
{ 
	// returns true if player should face it, false if direction not matter ( flat on ground consoles )
	local vector x, y, z;

	GetAxes( Rotation, x, y, z );

	loc = Vector( Rotation );

	if( Abs( loc.z ) > 0.1 ) // we got a tilted device - use the base as a location
	{
		// chip is probably on a table top or console so we need some room 
		loc = Level.Player.Location - Location;
		loc /= VSize( loc );
		loc *= StandDistance;
		loc += Location;
		rot = Rotator( Location - loc );
		return false;
	}
	else
	{
		loc.Z = 0;	// to handle angled devices
		loc /= VSize( loc );
		loc *= ( 15 * DrawScale );
		loc += Location;
		loc += z * 2.5;

		rot = Rotation;
		rot.Yaw += 65536/2;		
		if( rot.Yaw > 65535 )
			rot.Yaw -= 65536;

		return true;
	}

	return true;
}

/*****************************************************************************
  FUNCTION:     Touch
  DESCRIPTION:
  REVISIONS:    99-12-12 Michel  -started-
*****************************************************************************/
function Touch( Actor Other )
{
	if( chip == None )
	{
		if( bMultipleUses || ! bUsed )
			HudMessage( BumpMessage );
		return;
	}

	if( chip == None || !IsInState( 'Dormant' ) || Other != Level.Player )
		return;

	chip.GiveTo( Level.Player );
	chip = None;
}

function bool GetChipBack( DS9_FedIsolinearChip theChip )
{
	if( bWriter )
		return true;

	if( theChip.bUseOnce == false )
		return true;

	if( theChip.bProgrammed == false )
		return true;
}

/*****************************************************************************
  FUNCTION:     ReceiveChip
  DESCRIPTION:
  REVISIONS:    99-12-12 Michel  -started-
*****************************************************************************/
function ReceiveChip( DS9_FedIsolinearChip theChip )
{
	if( IsInState( 'Finished' ) )
	{
		HudMessage( BankFullMessage );
		return;

	}
	if( !IsInState( 'Dormant' ) )
	{
		HudMessage( DeviceBusyMessage );
		return;
	}

	if( ReceiveChipSound != None )
		PlaySound( ReceiveChipSound, Slot_None, 0.25 );

	chip = theChip;

	if( GetChipBack( theChip ) )
	{
		// process instantly
		GotoState( 'Active' );
	}
	else
	{
		chip.DropFrom( Level.Player.Location ); // player no longer has chip
		chip.GotoState('');	// so we can't pick it up
		chip.SetPhysics( PHYS_None );
		SetUpChipSlide();
		GotoState( 'Sliding' );
	}
}

/*****************************************************************************
  FUNCTION:     PlayWriteChipSound
*****************************************************************************/
function PlayWriteChipSound()
{ 
	if( WriteChipSound != None )
		PlaySound( WriteChipSound, Slot_None, 0.25 );
}

/*****************************************************************************
  FUNCTION:     PlayAccessDeniedSound
*****************************************************************************/
function PlayAccessDeniedSound()
{ 
	if( RejectChipSound != None )
		PlaySound( RejectChipSound, Slot_None, 0.25 );
	else if( Level.Player.myHud != None )
		Level.Player.myHud.BadSound();
}

/*****************************************************************************
  FUNCTION:     PlayBadProgramSound
*****************************************************************************/
function PlayBadProgramSound()
{ 
	if( BadProgramSound != None )
		PlaySound( BadProgramSound, Slot_None, 0.25 );
	else if( Level.Player.myHud != None )
		Level.Player.myHud.BadSound();
}

/*****************************************************************************
  FUNCTION:		LightOn
  DESCRIPTION:	
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
event LightOn()
{
	On();

	return;	// swap texture here

	LightBrightness=255;
	LightHue=90;
	LightSaturation=69;
	LightPeriod=0;
	LightRadius=4;
	LightEffect=LE_CloudCast;
	LightType=LT_SubtlePulse;
}

/*****************************************************************************
  FUNCTION:		LightOff
  DESCRIPTION:	
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
event LightOff()
{
	Off();

	return;

	LightEffect=LE_None;
	LightType=LT_None;
}

function On()
{

}

function Off()
{

}

function GreenLight()
{
	// each base class has to handle this one so that we don't import an asset here

//	if( RedLightTex == None )
//		RedLightTex = MultiSkins[2];
//	MultiSkins[2] = Texture'GreenLightTex';
}

function RedLight()
{
	if( RedLightTex != None )
		MultiSkins[2] = RedLightTex;
}

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:
  REVISIONS:    99-12-12 Michel  -started-
*****************************************************************************/
