/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class		CTVE_PlaySound
*
*  Author		Gary Priest
*
*  Date			00-04-30
*
*  Portability	Platform dependent (unreal)
*
*  Description	Make some noise
*
*********************************************************************************/

class CTVE_PlaySound expands CTVE_Commander;

//-----------------------------------
// USAGE - EDITOR VARIABLES
//-----------------------------------

//Editable
var() sound Snd;
var() float	SndRadius;
var() byte	SndVolume;
var() float	SndPitch;

//-----------------------------------
// PRIVATE, INTERNAL VARIABLES
//-----------------------------------

//Internal
var string	PCGamerLines[3];
var float	PCGamerLineTime[3];

// Freeze some actors
//-----------------------------------
event Trigger( Actor Other, Pawn EventInstigator )
//-----------------------------------
{
	local actor A;

	// PC Gamer kludge
	local int Line;

	A = self;

	// If no event is set, but the caller is a commander, use this commanders event
	if ( Event == '' && Other.IsA('CTVE_Commander') )
		Event = Other.Event;

	// See if we're trying to make another actor play this sound
	if( Event != '' )
		foreach AllActors( class 'Actor', A, Event )
			break;

	// PC Gamer Kludge
	if ( Level.Player.Camera.Target != None )
	{
		switch( Right(Snd,8) )
		{
			case "o_ensign":
//				SndVolume = 0;
				Line = 0;
				break;
			case "s.ensign":
//				SndVolume = 0;
				Line = 1;
				break;
			case "nsign_en":
//				SndVolume = 0;
				Line = 2;
				break;
			default:
				Line = -1;
		}
		if ( Line >= 0 )
		{
			Level.Player.myHud.HudText( PCGamerLines[Line], PCGamerLineTime[Line] );
			log("Speak Line: " $PCGamerLines[Line] $" " $PCGamerLineTime[Line] );
		}
	}

	if ( Snd != None )
	{
		if ( A.IsA('CTVE_Playerpawn') ) // E3 Kludge
			A.PlaySound(Snd,,float(SndVolume)/48,true,SndRadius,SndPitch); // E3 KLUDGE - should really be ..../128
		else
			A.PlaySound(Snd,,float(SndVolume)/48,true,SndRadius,SndPitch); // E3 KLUDGE - should really be ..../128
	}

	if ( Next != None )
		Next.Trigger( Self, None );
}

//-----------------------------------
