/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_SecurityCard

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

								Alarm System Insructions

						Please see DS9_SecurityCardDevice for Instructions

*************************************************************************************/

class DS9_SecurityCard expands CTVE_Inventory
	abstract;

var( DS9_SecurityCard ) int		LevelCode;			// 1, 2, 3
var localized String TricorderBig1b;
var Sound NoDeviceSound;
var DS9_SecurityCardDevice device;

/*****************************************************************************
  FUNCTION:     PlayNoDeviceSound - when you use card and there is no device
*****************************************************************************/
function PlayNoDeviceSound()
{
	if( NoDeviceSound != None )
		PlaySound( NoDeviceSound );
}

/*****************************************************************************
  FUNCTION:     GetReportText
*****************************************************************************/
function String GetReportText()
{
	return GetLevelString();
}

/*****************************************************************************
  FUNCTION:     GetLevelString
*****************************************************************************/
function String GetLevelString()
{
	local string str;
	str = TricorderBig1 $ " ";
	str = str $ levelCode;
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

/*****************************************************************************
  FUNCTION:     Activate
*****************************************************************************/
function Activate()
{
	local DS9_SecurityCardDevice A;
	local DS9_SecurityCardDevice BestA;
	local float bestDist;
	bestDist = 99999;

	ForEach RadiusActors( class'DS9_SecurityCardDevice', A, 100, Level.Player.Location )
	{
		if( Level.Player.CanSeeActor( A ) )
		if( VSize( Level.Player.Location - A.Location ) < BestDist )
		{
			BestDist = VSize( Level.Player.Location - A.Location );
			BestA = A;
		}
	}

	A = BestA;

	if( A == None )
		PlayNoDeviceSound();
	else
	{
		device = A;
		GotoState( 'IdleWaiting' );
	}
}

state IdleWaiting
{
	event BeginEvent()
	{
		if( device != None )
		{
			if( ! ValidCard( device ) )
				device.Failure();
			else if( device.bActivated )
				device.Deactivate();
			else
				device.Activate();
		}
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
		local vector v;
		local rotator r;
		local bool bCrouch;

		if( device != None )
			device.IKPosition( v, r );
		else
			return;

		if( v.Z < Level.Player.Location.Z - 10 )
			bCrouch = true;

		if( Level.Player.SetPlayerActivate( v, r, true, bCrouch, 'ActivateCard', self ) == false )
			GotoState( '' );
	}
}

function bool HandlePickupQuery( inventory Item )
{
	if(item.class == class) 
	{
		if( Level.Player.myHud != None )
			Level.Player.myHud.HudMessage( DS9_FedIsolinearChip( Item ).GetReportText() );
		Item.Destroy();	// already got one
		return true;
	}

	return Super.HandlePickupQuery( Item );
}

function bool ValidCard( DS9_SecurityCardDevice device )
{
	if( device.LevelCode == LevelCode || device.LevelCode == 9999 )
		return true;
	return false;
}

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:
  REVISIONS:    99-12-12 Michel  -started-
*****************************************************************************/
