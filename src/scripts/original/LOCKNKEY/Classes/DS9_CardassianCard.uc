/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_CardassianCard
*
*  Author        Michel de Messieres
*
*  Date          00-03-31
*********************************************************************************/

class DS9_CardassianCard expands DS9_SecurityCard
	abstract;

var localized String MilitaryPass;
var localized String SciencePass;

function bool ValidCard( DS9_SecurityCardDevice device )
{
	if( device.LevelCode == 9999 )	// general alarm system - all cards open - id 9999		
		return true;

	if( LevelCode <= 3 ) // military card
	if( device.LevelCode <= LevelCode ) // opens all less than
		return true;

	if( LevelCode >= 4 ) // science card
	if( device.LevelCode >= 4 && device.LevelCode <= LevelCode )	// opens all less than
		return true;
}

/*****************************************************************************
  FUNCTION:     GetLevelString
*****************************************************************************/
function String GetLevelString()
{
	local string str;
	str = TricorderBig1 $ " ";

	if( levelCode >= 4 && levelCode <= 6 ) // science card
		str = str $ ( levelCode - 3 );
	else
		str = str $ levelCode;
	str = str $ " ";

	if( LevelCode <= 3 )
		str = str $ MilitaryPass;		// level 1,2,3
	else		
		str = str $ SciencePass;		// level 4,5,6

	return ( str );
}

