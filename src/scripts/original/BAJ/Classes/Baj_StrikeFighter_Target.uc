/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         Baj_StrikeFighter_Target
*
*  Author        Michel de Messieres
*********************************************************************************/
class Baj_StrikeFighter_Target expands KeyPoint;

var() int NumAttempts;	// how many times to try

// note - fighter will scan list and tell each 
var Baj_StrikeFighter theFighter;
var Actor theTargetActor;


function PostBeginPlay()
{
	local Actor A;

	// find the actor here
	if( Event != '' )
		foreach AllActors( class'Actor', A, Event )
		{
			theTargetActor = A;	
			break;
		}
}

function Trigger( actor Other, pawn EventInstigator )
{
	if( theFighter == None )
		return;		// error

	// tell the strike fighter to attack this point
	if( theTargetActor != None )
	{
		theFighter.AttackActor( theTargetActor, NumAttempts );
	}
	else
	{
		theFighter.AttackPoint( Location );
	}
}

