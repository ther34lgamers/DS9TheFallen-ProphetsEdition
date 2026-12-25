/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         BAJ_Device
*
*  Author        Michel de Messieres
*
*  Date          99-12-12
*********************************************************************************/

class BAJ_Device expands DS9_FedIsolinearChipDevice
	abstract;

var Texture NewTexture;

function ReceiveChip( DS9_FedIsolinearChip theChip )
{
	chip = theChip;
	GotoState( 'Processing' );
}

/*****************************************************************************
  FUNCTION:     IKPosition	- So IK knows where to go
*****************************************************************************/
function bool IKPosition( out Vector loc, out Rotator rot )
{ 
	loc = Location + Vector( Rotation ) * 20;	// has no slot - wave it in front

	rot = Rotation;
	rot.Yaw += 65536/2;		
	if( rot.Yaw > 65535 )
		rot.Yaw -= 65536;

	return true;
}

/*****************************************************************************
  STATE:		Processing
*****************************************************************************/
state Processing
{
	function DoTrigger()
	{
		local Actor A;
		if( Event != '' )
			foreach AllActors( class 'Actor', A, Event )
				A.Trigger( self, Level.Player );
	}

	function bool ValidChip()
	{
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
			return false;
		}

		return true;
	}

	begin:
		if( ValidChip() )
		{
			if( ! bUsed || bMultipleUses )
			{
				if( ReceiveChipSound != None )
					PlaySound( ReceiveChipSound, Slot_None, 0.25 );

				HudMessage( ProcessingChipMessage );
				LightOn();
				Sleep( ProcessTime );
				DoTrigger();
				bUsed = true;
				LightOff();
			}
			else
			{
				PlayAccessDeniedSound();
				HudMessage( DeviceAlreadyReadMessage );
			}
		}

		GotoState( 'Dormant' );
}

function SwapTexture()
{
	local vector source;
	local vector X, Y, Z;
	local vector shift;
	GetAxes( Rotation, X, Y, Z );

	shift = Y + Z;
	shift.Z = 0;
	shift *= 4;

	source = Location + Vector( Rotation ) * 50 + shift;	// have to move off hole

	SetSurfaceTexture( source, source - Vector( Rotation ) * 200, NewTexture, false );
}

