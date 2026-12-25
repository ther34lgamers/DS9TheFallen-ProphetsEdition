/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FedIsolinearChip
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

class DS9_FedIsolinearChip expands CTVE_Inventory
	abstract;

var( DS9_FedIsolinearChip ) bool    bUseOnce;			// does the chip get eaten up by the device
var( DS9_FedIsolinearChip ) bool	bProgrammed;		// has this chip been programmed

var int		ColorCode;			// blue 1 - red 2 - yellow 3

var localized String ChipBusy;
var localized String RemoveChipFirst;
var localized String ItemNameProg;
var localized String IsolinearProg;

var DS9_FedIsolinearChipDevice device;

/*****************************************************************************
  FUNCTION:     ItemReady()
*****************************************************************************/
function bool ItemReady()
{
	return bProgrammed;
}

/*****************************************************************************
  FUNCTION:     HudReport()
*****************************************************************************/
function HudReport()
{
	if( Level.Player.myHud != None )
		Level.Player.myHud.HudMessage( ChipName() );
}

/*****************************************************************************
  FUNCTION:     ChipName()
*****************************************************************************/
function String ChipName()
{
	if( bProgrammed )
		return ItemNameProg;
	else
		return ItemName;
}

/*****************************************************************************
  FUNCTION:     GetReportText
*****************************************************************************/
function String GetReportText()
{
	return ChipName();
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
			return TricorderBig1;
			break;
		case 3:
			if( bProgrammed )
				return IsolinearProg;
			else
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

/*****************************************************************************
  FUNCTION:     Activate
*****************************************************************************/
function Activate()
{
	local DS9_FedIsolinearChipDevice A;
	local DS9_FedIsolinearChipDevice BestA;
	local float bestDist;

	bestDist = 99999;

	ForEach RadiusActors( class'DS9_FedIsolinearChipDevice', A, 75, Level.Player.Location )
	{
		if( VSize( Level.Player.Location - A.Location ) < BestDist )
		if( Level.Player.CanSeeActor( A ) )
		{
			BestA = A;
			BestDist = VSize( Level.Player.Location - A.Location );
		}
	}

	A = BestA;

	if( A == None )
		return;

	if( !A.IsInState( 'Dormant' ) )
	{
		HudMessage( ChipBusy );
		return;
	}
			
	if( A.chip != None )
	{
		HudMessage( RemoveChipFirst );
		return;
	}

	device = A;

	GotoState( 'IdleWaiting' );

}

state IdleWaiting
{
	event BeginEvent()
	{
		device.ReceiveChip( self );
		GotoState( '' );
	}

	event EndEvent()
	{
		GotoState( '' );
	}

	function Activate()
	{
	}

	event BeginState()
	{
		local bool bCrouch;
		local bool bUseRot;
		local vector v;
		local rotator r;

		if( device != None )
			bUseRot = device.IKPosition( v, r );
		else
		{
			GotoState( '' );
			return;
		}

		if( v.Z < Level.Player.Location.Z - 10 )
			bCrouch = true;

		if( Level.Player.SetPlayerActivate( v, r, bUseRot, bCrouch, 'ActivateCard', self ) == false )
			GotoState( '' );
	}
}

state InBank
{

}

function bool HandlePickupQuery( inventory Item )
{
	// we intentionally cut out all the blocking here for multiple copies
	// player CAN HAVE two red chip cards ( ie - one might get programmed )
	if ( Inventory == None )
		return false;

	return Inventory.HandlePickupQuery(Item);
}

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:
  REVISIONS:    99-12-12 Michel  -started-
*****************************************************************************/
