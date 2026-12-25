/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_ElevatorMover
*
*  Author        Michel de Messieres
* 
*  Date          00-05-04
*  
*********************************************************************************/
class CTV_ElevatorMover extends Mover;

//#exec OBJ LOAD FILE=..\sounds\DS9_Telemetry.uax

var( CTV_ElevatorMover ) name DoorKeyNum0; 
var( CTV_ElevatorMover ) name DoorKeyNum1; 
var( CTV_ElevatorMover ) name DoorKeyNum2; 
var( CTV_ElevatorMover ) float DoorDelay; 
var( CTV_ElevatorMover ) bool bIsShutDown;								// trigger event toggles if bCanShutDown = true
var( CTV_ElevatorMover ) localized String ElevatorOffString;		
var( CTV_ElevatorMover ) localized String ElevatorActivatedString;		
var( CTV_ElevatorMover ) localized String ElevatorDeactivatedString;	

var() sound FailureSound;
var() sound ExecuteSound;

var float MoveTimeInterval;
var bool  bMoveKey;
var bool  bInitDoors;
var float WaitForDoorsToClose;

// some data for ramping
var float percentRampUp, percentRampDown;
var vector source;
var float dist;

var( CTV_ElevatorMover ) name AttachTag;

var int WantKeyNum;

var Mover MoverKeyNum0A, MoverKeyNum1A, MoverKeyNum0B, MoverKeyNum1B, MoverKeyNum2A, MoverKeyNum2B;

function HudMessage( String theText )
{
	if( Level.Player.myHud != None )
		Level.Player.myHud.HudMessage( theText );
}

function bool HasDoors()
{
	if( DoorKeyNum0 == '' )
	if( DoorKeyNum1 == '' )
	if( DoorKeyNum2 == '' )
		return false;
	return true;
}

function PostBeginPlay()
{
	local Mover A;
	local Actor Act;
	local Mover Mov;

	Super.PostBeginPlay();

	// do attachment

	// Initialize all slaves.
	if ( AttachTag != '' )
		foreach AllActors( class 'Actor', Act, AttachTag )
		{
			Mov = Mover(Act);
			if (Mov == None) {

				Act.SetBase( Self );
			}
			else if (Mov.bSlave) {
			
				Mov.GotoState('');
				Mov.SetBase( Self );
			}
		}

	// find our doors

	if( DoorKeyNum0 != '' || DoorKeyNum1 != '' || DoorKeyNum2 != '' )
	{
		ForEach AllActors( class'Mover', A )
		{
			if( A.Tag == DoorKeyNum0 )
			{
				if( MoverKeyNum0A == None )
					MoverKeyNum0A = A;
				else
					MoverKeyNum0B = A;
			}

			if( A.Tag == DoorKeyNum1 )
			{
				if( MoverKeyNum1A == None )
					MoverKeyNum1A = A;
				else
					MoverKeyNum1B = A;
			}

			if( A.Tag == DoorKeyNum2 )
			{
				if( MoverKeyNum2A == None )
					MoverKeyNum2A = A;
				else
					MoverKeyNum2B = A;
			}
		}
	}
}

function MakeGroupReturn()
{
	AmbientSound = None;
	WantKeyNum = PrevKeyNum;
	DoTheMove();
}

function bool EncroachingOn( actor Other )
{
	local Pawn P;
	if ( Other.IsA('Carcass') || Other.IsA('Decoration') )
	{
		Other.TakeDamage(10000, None, Other.Location, vect(0,0,0), 'Crushed');
		return false;
	}
	if ( Other.IsA('Fragment') || (Other.IsA('Inventory') && (Other.Owner == None)) )
	{
		Other.Destroy();
		return false;
	}

	// Damage the encroached actor.
	if( EncroachDamage != 0 )
		Other.TakeDamage( EncroachDamage, Instigator, Other.Location, vect(0,0,0), 'Crushed' );

	// If we have a bump-player event, and Other is a pawn, do the bump thing.
	P = Pawn(Other);
	if( P!=None && P.bIsPlayer )
	{
		if ( PlayerBumpEvent!='' )
			Bump( Other );
		if ( (MyMarker != None) && (P.Base != self) 
			&& (P.Location.Z < MyMarker.Location.Z - P.CollisionHeight - 0.7 * MyMarker.CollisionHeight) )
			// pawn is under lift - tell him to move
			P.UnderLift(self);
	}

	// Stop, return, or whatever.
	if( MoverEncroachType == ME_StopWhenEncroach )
	{
		MakeGroupStop();
		return true;
	}
	else if( MoverEncroachType == ME_ReturnWhenEncroach )
	{
		MakeGroupReturn();
		if ( Other.IsA('Pawn') )
		{
			if ( Pawn(Other).bIsPlayer )
				Pawn(Other).PlaySound(Pawn(Other).Land, SLOT_Talk);
			else
				Pawn(Other).PlaySound(Pawn(Other).HitSound1, SLOT_Talk);
		}	
		return true;
	}
	else if( MoverEncroachType == ME_CrushWhenEncroach )
	{
		Other.KilledBy( Instigator );
		return false;
	}
	else if( MoverEncroachType == ME_IgnoreWhenEncroach )
		return false;
}

function BeginPlay() 
{
	Super.BeginPlay();
	bMoveKey = true;
	MoveTimeInterval = MoveTime;	// default speed to elevator move time
}

function SetDoorPosition( Mover theDoor, int theKeyNum )
{
	if( theDoor == None )
		return;

	if( theDoor.KeyNum == theKeyNum )
		return;

	if( theDoor.IsInState( 'TriggerToggle' ) == False )
		return;

	if( theKeyNum == 0 )	
		theDoor.GotoState( 'TriggerToggle', 'close' );
	else
		theDoor.GotoState( 'TriggerToggle', 'open' );
}

function bool CloseDoor( int keyNum )
{
	switch( keyNum )
	{
		case 0:
			SetDoorPosition( MoverKeyNum0A, 0 );
			SetDoorPosition( MoverKeyNum0B, 0 );
			break;
		case 1:
			SetDoorPosition( MoverKeyNum1A, 0 );
			SetDoorPosition( MoverKeyNum1B, 0 );
			break;
		case 2:
			SetDoorPosition( MoverKeyNum2A, 0 );
			SetDoorPosition( MoverKeyNum2B, 0 );
			break;
	}

	return true;
}


function OpenDoor( int KeyNum )
{
	switch( keyNum )
	{
		case 0:
			SetDoorPosition( MoverKeyNum0A, 1 );
			SetDoorPosition( MoverKeyNum0B, 1 );
			break;
		case 1:
			SetDoorPosition( MoverKeyNum1A, 1 );
			SetDoorPosition( MoverKeyNum1B, 1 );
			break;
		case 2:
			SetDoorPosition( MoverKeyNum2A, 1 );
			SetDoorPosition( MoverKeyNum2B, 1 );
			break;
	}
}

function CloseDoors()
{
	SetDoorPosition( MoverKeyNum2A, 0 );
	SetDoorPosition( MoverKeyNum2B, 0 );
	SetDoorPosition( MoverKeyNum1A, 0 );
	SetDoorPosition( MoverKeyNum1B, 0 );
	SetDoorPosition( MoverKeyNum0A, 0 );
	SetDoorPosition( MoverKeyNum0B, 0 );	
}

function bool DoorClosed( Mover A )
{
	if( A == None )
		return true;

	if( A.KeyNum == 0 && A.PrevKeyNum == 0 && A.bInterpolating == False )
		return true;
}

function bool DoorOpen( Mover A )
{
	if( A == None )
		return true;

	if( A.KeyNum == 1 && A.PrevKeyNum == 1 && A.bInterpolating == False )
		return true;
}

function bool DoorsClosed()
{
	if( DoorClosed( MoverKeyNum0A ) )
	if( DoorClosed( MoverKeyNum0B ) )
	if( DoorClosed( MoverKeyNum1A ) )
	if( DoorClosed( MoverKeyNum1B ) )	
	if( DoorClosed( MoverKeyNum2A ) )
	if( DoorClosed( MoverKeyNum2B ) )
		return true;

	return false;
}

// Open the mover.
function DoOpen()
{
}

// Close the mover.
function DoClose()
{
}

function Tick( float deltaTime )
{
	local float currentDist;
	local float percent;
	local float intensity;

	if( bInterpolating == False || AmbientSound == None || ( RampTime <= 0 && RampDownTime <= 0 ) || ( percentRampUp == 0.0 && percentRampDown == 0.0 ) )
		return;

	currentDist = VSize( location - source );

	percent = currentDist / Dist; // percent of mover we have done

	if( percent < percentRampUp )
		intensity = 1.0 - ( percentRampUp - percent ) / percentRampUp;
	else if( percent > 1.0 - percentRampDown )
		intensity = ( 1.0 - percent ) / percentRampDown;
	else
		intensity = 1.0;

	if( bRampVolume )
		SoundVolume = LowRampVolume + ( startSoundVolume - LowRampVolume ) * Intensity;

	if( bRampPitch )
		SoundPitch  = LowRampPitch + ( startSoundPitch - LowRampPitch ) * Intensity;
}

function InitRamp()
{
	source = location;
	dist = VSize( KeyPos[KeyNum] - KeyPos[PrevKeyNum] );
	percentRampUp = RampTime / MoveTimeInterval;
	percentRampDown = RampDownTime / MoveTimeInterval;
}

function DoTheMove() 
{
	PrevKeyNum = KeyNum;
	InterpolateTo( WantKeyNum, MoveTimeInterval );
	PlaySound( OpeningSound );
	AmbientSound = MoveAmbientSound;
	InitRamp();
}

function MoveKeyframe( int newKeyNum, float newMoveTime, CTV_ElevatorTrigger triggeredBy )
{
	if( !bMoveKey )
		return;

	if( KeyNum == newKeyNum )
		return;

	WantKeyNum = newKeyNum;

	if( bIsShutDown )
	{
		HudMessage( ElevatorOffString );

		if( triggeredBy != None && FailureSound != None )
			triggeredBy.PlaySound( FailureSound, Slot_None );

		return;
	}

	if( triggeredBy != None && ExecuteSound != None )
		triggeredBy.PlaySound( ExecuteSound, Slot_None );

	MoveTimeInterval = newMoveTime;
	bMoveKey = False;
	GotoState('ElevatorTriggerGradual', 'DoMove' );
}

state() ElevatorTriggerGradual 
{
	function Trigger( actor Other, pawn EventInstigator )
	{
		// currently not allowing elevators to be deactivated, just activated
		if( bIsShutDown )
		{
			bIsShutDown = false;
			OpenDoor( KeyNum );
		}
		else
		{
			bIsShutDown = true;
			CloseDoors();
		}

		if( bIsShutDown )
			HudMessage( ElevatorDeactivatedString );
		else
			HudMessage( ElevatorActivatedString );
	}

	function bool HandleDoor( pawn Other )
	{
		if( ( BumpType == BT_PlayerBump ) && !Other.bIsPlayer )
			return false;

		if( HasDoors() )
			Other.SpecialPause = MoveTimeInterval + 2.0;	// extra seconds for doors to open / close
		else
			Other.SpecialPause = MoveTimeInterval;
	
		return true;
	}

	function Bump( actor Other )
	{
		local pawn  P;
		local Actor A;

		if( !bMoveKey )
			return;

		if( BumpType == BT_None )
			return;

		if ( (BumpType != BT_AnyBump) && ( Pawn(Other) == None ) )
			return;
		if ( (BumpType == BT_PlayerBump) && !Pawn(Other).bIsPlayer )
			return;
		if ( (BumpType == BT_PawnBump) && ( Other.Mass < 10 ) )
			return;

		if( bIsShutDown )
		{
			HudMessage( ElevatorOffString );
			return;
		}

		P = Pawn( Other );

		if ( P != None )
		{
			if( P.bIsPlayer && (PlayerBumpEvent!='') )
					foreach AllActors( class 'Actor', A, PlayerBumpEvent )
						A.Trigger( Self, P );

			if ( P.SpecialGoal == self )
				P.SpecialGoal = None;
		}

		bMoveKey = False;

		if( KeyNum == 0 )
			WantKeyNum = 1;
		else if( KeyNum == 1 )
			WantKeyNum = 0;

		GotoState( 'ElevatorTriggerGradual', 'Delay' );
	}
	
	
	function InterpolateEnd(actor Other) 
	{	
		SoundVolume = StartSoundVolume;
		SoundPitch  = StartSoundPitch;
		PlaySound( ClosedSound );
		OpenDoor( KeyNum );
		AmbientSound = None;
	}

	Delay:
		if ( DelayTime > 0 )
			Sleep(DelayTime);		// wait to trigger
	
	DoMove:	
		CloseDoors();	
		WaitForDoorsToClose = 0;

	Try:
		if( DoorsClosed() )
			Goto( 'Finish' );

		Sleep( 0.1 );
		WaitForDoorsToClose += 0.1;

		if( WaitForDoorsToClose > 1.5 ) // not closing
			Goto( 'done' );
			
		Goto( 'Try' );

	Finish:
		Sleep( DoorDelay );
		DoTheMove();
		FinishInterpolation();	// latent
		FinishedMoving();
		Goto( 'Done' );

	Done:
		bMoveKey = True;
		OpenDoor( KeyNum );

	begin:
		if( bInitDoors )
		{
			if( ! bIsShutDown )
				OpenDoor( KeyNum );
		
			bInitDoors = False;
		}
}

// Handle when the mover finishes opening.
function FinishedMoving()
{
	bRampUp = false;	// ctv - kill off sound
	PlaySound( CLosedSound, SLOT_None );
	FinishNotify();
}

