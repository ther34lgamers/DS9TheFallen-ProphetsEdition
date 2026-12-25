/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_SecurityMover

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

		Each security mover should have 2 brushes.

		KeyNum 0 - Visible 
		KeyNum 1 - Hidden

		Please see DS9_SecurityCardDevice for complete instructions.

*************************************************************************************/

class DS9_SecurityMover expands Mover;

enum EMoverType
{
	Kind_AlarmOn,
	Kind_AlarmOff
};

var( DS9_SecurityMover ) EMoverType Kind;

/*************************************************************************************************************
  FUNCTION:     IsOn
*************************************************************************************************************/
function bool IsOn() 
{
	if( KeyNum == 0 )
		return true;
	return false;
}

/*************************************************************************************************************
  FUNCTION:     Off
*************************************************************************************************************/
function Off() 
{
	if( KeyNum != 1 )
		InterpolateTo( 1 ,0 );
}

/*************************************************************************************************************
  FUNCTION:     On
*************************************************************************************************************/
function On() 
{
	if( KeyNum != 0 )
		InterpolateTo( 0 ,0 );
}

auto state Wait
{
}

function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation, 
						Vector momentum, name damageType)
{
}

function FindTriggerActor()
{
}

function Bump( actor Other )
{
}

function Bump2( actor Other, Vector HitLocation, Vector HitNormal )
{
}

function bool EncroachingOn( actor Other )
{
	return true;	 // always continue
}

simulated function Timer()
{
}

