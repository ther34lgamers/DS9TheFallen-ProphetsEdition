/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTVE_TricorderInfo
*
*  Author        Michel de Messieres
*
*  Description   Actor which reads text from a specified dialog 
*
*********************************************************************************/

/********************************************************************************


 Make an int file - for example, SR3.int

 Add a section like this:

	[PickAKeyName]
	TricorderName=My name
	TricorderBig1=more text
	TricorderBig2=text
	TricorderSub1=text
	TricorderSub2=text
	TricorderSub3=text

	Under Tricorder in editable properties, set:

	FileName   SR3
	TextInfo   PickAKeyName

	bHasBeacon
		do we show a beacon

	bTricorderTarget
		do we point to this one in the tricorder.

	Probably for all groups you will have bTricorderTarget false for all but one.

	When you trigger one in a group, it turns the others off.
	Trigger this class to make it the current active info marker that the tricorder poins to.

*********************************************************************************/

class CTVE_TricorderInfo expands Actor
	native;

#exec TEXTURE IMPORT NAME=CTVE_TricorderInfoIcon FILE=Textures\EI_TricorderInfo.pcx	

var( CTVE_TricorderInfo ) Name   GroupName;	
var( CTVE_TricorderInfo ) bool   bTricorderTarget;	// does the tricorder point to us
var( CTVE_TricorderInfo ) bool   bHasBeacon;		// do we show a beacon
var( CTVE_TricorderInfo ) bool   bDestroyWhenTurnedOff;
// ctv
var localized String TricorderName;
var localized String TricorderBig1;
var localized String TricorderBig2;
var localized String TricorderSub1;
var localized String TricorderSub2;
var localized String TricorderSub3;
var localized String ScanString;


// ctv functions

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
  FUNCTION:     GetReportText
*****************************************************************************/
function String GetReportText()
{
	return TricorderName;
}


/*****************************************************************************
  FUNCTION:        GetScanText
*****************************************************************************/
function String GetScanText()
{
	if( ScanString != "" )
		return ScanString;
	else
		return TricorderName;
}

// end ctv functions

/*****************************************************************************
  EVENT:        Trigger
*****************************************************************************/
function Trigger( actor Other, pawn EventInstigator )
{
	// turn off all info points with matching GroupName
	local CTVE_TricorderInfo A;

	if( GroupName != '' )
	{
		ForEach AllActors( class'CTVE_TricorderInfo', A )
		{
			if( A.GroupName == GroupName )
				A.bTricorderTarget = False;
		}

		bTricorderTarget = true;
	}
	else
		bTricorderTarget = !bTricorderTarget;

	if( !bTricorderTarget && bDestroyWhenTurnedOff )
		Destroy();

	if( Level.Player.myHud != None )
		Level.Player.myHud.HudEvent( 60 );	// redetermine beacons
}

/*****************************************************************************
  FUNCTION:        DefaultProperties
*****************************************************************************/

defaultproperties
{
      bTricorderTarget=True
      bHasBeacon=True
      bStatic=True
      bHidden=True
      bStasis=True
      Texture=Texture'Engine.CTVE_TricorderInfoIcon'
      CollisionRadius=0.000000
      CollisionHeight=0.000000
      ColorFilter=(X=1.000000,Y=0.000000,Z=0.000000)
}
