/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_PlasmaExplosionSound
*
*  Author        Michel de Messieres
*
*  Date          00-01-24
*
*  Portability   Platform dependent (unreal)
*
*  Description   
* 
*********************************************************************************/

class DS9_PlasmaExplosionSound expands Effects;

#exec OBJ LOAD FILE=..\sounds\explodebris.uax

var sound CloseSound;
var sound FarSound;

var float NearThreshold;

function PlayClose()
{
//	PlaySound( CloseSound, SLOT_NONE, 500.0, false, 20000 , 0.75 + FRand() * 0.25 );
	PlayFar();
}

function PlayFar()
{
	PlaySound( FarSound, SLOT_NONE, 500.0, false, 20000  ,  );
}

function PostBeginPlay()
{
	local float dist;

	dist = VSize( Level.Player.OldCameraLocation - Location );

	if( dist < NearThreshold )
		PlayClose();
	else
		PlayFar();

	SetTimer( 3.4, false );
}

function Timer()
{
	Destroy();
}


