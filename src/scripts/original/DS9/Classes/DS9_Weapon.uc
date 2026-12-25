/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Weapon
*
*  Author        Simon Hallam
*
*  Date          99-09-07
*
*  Portability   Platform dependent (unreal)
*
*  Description   baseclass for all DS9 weapons - provides basic info about the
*                weapon
*  	             Note: Frequency is stored as an int so 232 = 23.2
*********************************************************************************/
class DS9_Weapon expands CTV_Weapon abstract;

//
// variables
//
var() int   ModulationFrequency;        // this is controlled by the hud
var   int   MinModulationFrequency;
var   int   MaxModulationFrequency;

var   float ScrollRemainder;	        // used for smooth scrolling

var bool bStillFiring;

/*****************************************************************************
  FUNCTION:     PenetrateShield
  DESCRIPTION:  Can this weapon penetrate the shield at this frequency
*****************************************************************************/
function bool PenetrateShield( int frequency )
{
	if( ModulationFrequency == frequency )
		return true;
	return false;	// default for all weapons
}

/*****************************************************************************
  STATE:        SetModulationFrequency
  DESCRIPTION:
  REVISIONS:    00-01-12 Michel  -started-
*****************************************************************************/
function ChangeModulationFrequency( float changeFreq, optional int SnapValue )
{
	local int change;

	changeFreq += ScrollRemainder;

	change = changeFreq;

	ScrollRemainder = changeFreq - change;

	ModulationFrequency += change;

	if( ModulationFrequency < MinModulationFrequency )
		ModulationFrequency = MinModulationFrequency;
	if( ModulationFrequency > MaxModulationFrequency )
		ModulationFrequency = MaxModulationFrequency;

	if( SnapValue != 0 )
	{
		if( ModulationFrequency > SnapValue && changeFreq > 0 )
			ModulationFrequency = SnapValue;
		if( ModulationFrequency < SnapValue && changeFreq < 0 )
			ModulationFrequency = SnapValue;
	}
}


/*****************************************************************************
  FUNCTION:     InformAIOfImenentFire
  DESCRIPTION:  checks to see if the current TargetActor is a DS9_PawnAI, if
                it is we set flags so it knows we're about to shoot at it.
  REVISIONS:    99-09-13 Simon  -started-
				Michel - changed to use CTVE_Pawn so obanak can get these too
*****************************************************************************/
function InformAIOfImenentFire()
{
    local CTVE_Pawn TargetPawnAI;

    if(TargetActor != None)
    {
        TargetPawnAI = CTVE_Pawn(TargetActor);
        if(TargetPawnAI != None)
        {
			TargetPawnAI.ShotAt(Self);
        }
    }
}

//
//
//
