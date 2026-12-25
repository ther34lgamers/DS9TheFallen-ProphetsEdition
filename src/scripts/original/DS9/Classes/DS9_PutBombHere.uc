/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_PutBombHere 
*
*  Author        Michel de Messieres
*
*  Date          00-01-24
* 
*********************************************************************************/

class DS9_PutBombHere expands CTVE_TricorderInfo;

var localized String AlphaTricorderName;
var localized String BetaTricorderName;
var localized String GammaTricorderName;

var( DS9_PutBombHere ) enum EBombCode
{
	Alpha,
	Beta, 
	Gamma

} BombCode;

function string GetName()
{
	switch( BombCode )
	{
		case Alpha:
			return AlphaTricorderName;
			break;
		case Beta:
			return BetaTricorderName;
			break;
		case Gamma:
			return GammaTricorderName;
			break;
	}
}

function String GetScanText()
{
	return GetName();
}

/*****************************************************************************
  FUNCTION:     GetTricorderText
*****************************************************************************/
function String GetTricorderText( int Line )
{
	switch( Line )
	{
		case 1:
			return GetName();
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

function SendMyEvent()
{
	local Actor A;

	if( Event == '' )
		return;

	ForEach AllActors( class 'Actor', A, Event )	// send the event		
		A.Trigger( Self, None );
}

