/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_IfEvent
*
*  Author        Michel de Messieres
*
*  Description  execute one of two events if condition is true
*
*********************************************************************************/

/**********************************************************************************

	HasAmmo					- Do we have weapon KeyClass with ammo KeyAmount?

	TimePassed				- Has time KeyAmount passed in this level?

	PlayerTouchingActor		- Is player in collision zone of an actor of class KeyClass

************************************************************************************/

class CTV_IfEvent expands Keypoint;

var( Events ) name FalseEvent;	// the event to pass if we are wrong - passed event if right

var() bool bMultiUse;	

var() class<actor> KeyClass;				
var() Inventory KeyItem;
var() float KeyAmount;
var() Pawn KeyPawn;

var() Name AllDeadList[8];

var float TrackLife;	// tracks the class life for TimePassed

/*****************************************************************************
  STATE:     HasAmmo
*****************************************************************************/
state() TimePassed
{
	function Tick( float deltaTime )
	{
		TrackLife += deltaTime;
	}

	function Trigger( actor Other, pawn EventInstigator )
	{
		if( TrackLife > KeyAmount )
			DoTrue();
		else
			DoFalse();
	}
}

/*****************************************************************************
  STATE:     HasAmmo
*****************************************************************************/
state() HasAmmo
{
	function Trigger( actor Other, pawn EventInstigator )
	{
		local Inventory Inv;
		Inv = KeyPawn.Inventory;
	
		// do we have the KeyClass weapon
		while( Inv != None )
		{
			if( ClassIsChildOf( Inv.Class, KeyClass ) )
			{
				if( CTV_Weapon( Inv ) != None )
				if( CTV_Weapon( Inv ).AmmoCount() >= KeyAmount )
				{
					DoTrue();
					return;
				}

			}
			Inv = Inv.Inventory;
		}		
		DoFalse();
	}
}

/*****************************************************************************
  STATE:     TouchingActor
*****************************************************************************/
state() PlayerTouchingActor
{
	function Trigger( actor Other, pawn EventInstigator )
	{
		local Actor A;
		local vector v;

		ForEach AllActors( KeyClass, A )	
		{	
			v = Level.Player.Location - A.Location;	

			if( v.Z > -A.CollisionHeight && v.Z < A.CollisionHeight )
			{
				v.Z = 0;
				if( VSize( v ) < A.CollisionRadius )
				{
					DoTrue();
					return;
				}
			}
		}
		DoFalse();
	}
}

/*****************************************************************************
  FUNCTION:     AllDead
*****************************************************************************/
state() AllDead
{
	function Timer()
	{
		local Pawn A;
		local int i;
		ForEach AllActors( class'Pawn', A )
		{
			for( i = 0; i < 8; ++i )
			{
				if( AllDeadList[i] != '' ) 
				if( A.IsA( AllDeadList[i] ) && A.Health > 0 )
					return;
			}
		}

		bMultiUse = False;	// can't repeat this one or we would always repeat
		DoTrue();
	}
	
	function Trigger( actor Other, pawn EventInstigator )
	{
		SetTimer( 5.0, True );		// checks once every 5 seconds
	}			
}

/*****************************************************************************
  FUNCTION:     DoTrue
*****************************************************************************/
function DoTrue()
{
	DoEvent( Event );
}

/*****************************************************************************
  FUNCTION:     DoFalse
*****************************************************************************/
function DoFalse()
{
	DoEvent( FalseEvent );
}

/*****************************************************************************
  FUNCTION:     DoEvent
*****************************************************************************/
function DoEvent( name theEvent )
{
	local Actor A;
	if( theEvent == '' )
		return;
	ForEach AllActors( class 'Actor', A, theEvent )	// send the UnTrigger		
		A.Trigger( Self, None );

	if( ! bMultiUse )
		Destroy();
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
