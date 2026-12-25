/**************************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         DS9_ForceField_Emitter
*
*  Author        Michel de Messieres
*
*  Date          00-03-01
****************************************************************************************/

/**************************************************************************************************************************************
								
									Instructions

	Please see DS9_ForceField_Mover for additional instructions when using an emitter.

	bBreakable
		Set this false if you don't want weaponry to destroy emitter and shut down force field.

	bScannable
		Set this false if you don't want the player to scan the emitter with the tricorder - revealing the frequency of the shield

*************************************************************************************************************************************/

class DS9_ForceField_Emitter expands Decoration;

/*****************************************************************************
  Mesh Data
*****************************************************************************/

#exec MESH C3DIMPORT MESH=DS9_ForceField_Emitter C3DFILE=MODELS\JemHadarEmitter.c3d

/*****************************************************************************
  Editable Variables
*****************************************************************************/

var( DS9_ForceField_Emitter )	bool  bBreakable;			// can we break the emitter by giving it damage
var( DS9_ForceField_Emitter )	bool  bScannable;			// can we scan the emitter with the tricorder
var( DS9_ForceField_Emitter )	name  DestroyedEvent;		// event we send when destroyed	
	
/*****************************************************************************
  Internal Variables
*****************************************************************************/

var localized String EmitterNoScan;
var int Frequency;

function int GetModulation()
{
	return Frequency;	
}

/*****************************************************************************
  FUNCTION: PostBeginPlay
*****************************************************************************/
function PostBeginPlay()
{
	SetTimer( 0.5, false );	// we need to give force fields a chance to define themselves
}

function Timer()
{
	local DS9_ForceField_Mover A;
	local int Count;

	ForEach AllActors( class 'DS9_ForceField_Mover', A )
	{
		if( A.Kind == Master )
		{
			if( ( A.Tag == Event && Event != '' ) || ( A.Event == Tag && Tag != '' ) )	// look for a link
			{
				if( Count == 0 )
					Frequency = A.ModulationFrequency();
				else
					A.SetModulationFrequency( Frequency );	// all have to be the same
			
				++Count;
			}
		}
	}

	if( Count == 0 )
		log( "WARNING: Emitter could not find any force fields to link to." );
}



function ShutDownFields()
{
	local DS9_ForceField_Mover A;

	ForEach AllActors( class 'DS9_ForceField_Mover', A )
	{
		if( A.Kind == Master )
		{
			if( ( A.Tag == Event && Event != '' ) || ( A.Event == Tag && Tag != '' ) )	// look for a link
			{
				A.EmitterDestroyed();
			}
		}
	}
}

function TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation, Vector momentum, name damageType)
{
	if( bBreakable )
	if( NDamage > 0 )
	{
		ShutDownFields();
		SendMyEvent();
		Destroy();
	}
}

function SendMyEvent()
{
	local Actor A;

	if( DestroyedEvent != '' )
	{
		ForEach AllActors( class 'Actor', A, DestroyedEvent )		// send the event		
			A.Trigger( Self, None );
		ForEach GhostActors( class 'Actor', A, DestroyedEvent )	// send the event		
			A.Trigger( Self, None );
	}	
}

/*****************************************************************************
  FUNCTION:     Destroyed
*****************************************************************************/
function Destroyed()
{
	// add some sparks
	local CTVE_Sparks sparks;

	Spawn( class'Tiny_Explosion', self,, Location, Rotation );

	sparks = Spawn( class'CTVE_Sparks', self, , Location, Rotation );
	sparks.RangeWidth = 5;
	sparks.RangeHeight = 5;
	sparks.LifeSpan = 5.0;
}


/*****************************************************************************
  FUNCTION:     GetTricorderText
*****************************************************************************/
function String GetModulationString()
{
	local int num, dec;
	local string str;

	if( Frequency == 0 )
		return EmitterNoScan;
	else
	{
		num = Frequency / 10;
		dec = Frequency - num * 10;

		str = TricorderBig2 $ num;
		str = str $ ".";
		str = str $ dec;

		return ( str );
	}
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
			return GetModulationString();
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
  FUNCTION:     defaultproperties
*************************************************************************************************************/
