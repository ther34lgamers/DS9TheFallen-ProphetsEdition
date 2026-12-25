/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         BAJ_Card
*
*  Author        Michel de Messieres
*
*  Date          99-12-12 
*
*********************************************************************************/

class BAJ_Card expands DS9_FedIsolinearChip
	abstract;

var localized string IncorrectChip;
var localized string AlreadyActivated;

function String ChipName()
{
	return ItemName;
}

function bool HandlePickupQuery( inventory Item )
{
	if(item.class == class) 
	{
		if( Level.Player.myHud != None )
			Level.Player.myHud.HudMessage( DS9_FedIsolinearChip( Item ).ChipName() );
		Item.Destroy();	// already got one
		return true;
	}

	return Super.HandlePickupQuery( Item );
}

function Activate()
{
	local DS9_FedIsolinearChipDevice A;
	local DS9_FedIsolinearChipDevice BestA;
	local float bestDist;

	bestDist = 99999;

	ForEach RadiusActors( class'DS9_FedIsolinearChipDevice', A, 100, Level.Player.Location )
	{
		if( VSize( Level.Player.Location - A.Location ) < BestDist )
		{
			BestA = A;
			BestDist = VSize( Level.Player.Location - A.Location );
		}
	}

	A = BestA;

	if( A == None )
		return;

	device = A;

	GotoState( 'IdleWaiting' );
}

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

