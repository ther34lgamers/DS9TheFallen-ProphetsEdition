/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         ARD_KiraCellLight
*
*  Author        Michel de Messieres
*
*  Date          00-01-24
* 
*********************************************************************************/

class ARD_KiraCellLight expands DS9_Decoration_Arduria;

#exec MESH C3DIMPORT MESH=ARD_KiraCellLight_Off C3DFILE=MODELS\CoveredLightBustedOff.c3d
#exec MESH C3DIMPORT MESH=ARD_KiraCellLight_On  C3DFILE=MODELS\CoveredLightBustedOn.c3d
#exec MESH C3DIMPORT MESH=ARD_KiraCellLight_Busted  C3DFILE=MODELS\CoveredLightBustedDestroyed.c3d

#exec TEXTURE IMPORT NAME=FragTex FILE=Textures\CoveredLightBustedOff_02.pcx GROUP=Skins Mips=Off Mask=Off Flags=2
	

var( ARD_KiraCellLight ) int LevelCode;

var bool bBusted;	// did player bust it
var bool bOn;
var ARD_KiraCellLightFX light;

#exec AUDIO IMPORT NAME=ARD_KiraCellLight_Sound FILE=sounds\glass.wav
var sound BreakSound;

function DoTrigger()
{
	local Actor A;
	if( Event != '' )
	{
		foreach AllActors( class 'Actor', A, Event )
		{
			A.Trigger( self, Level.Player );
		}
	}
}

function PostBeginPlay()
{
	SetTimer( FRand(), false );

	light = Spawn( class'ARD_KiraCellLightFX', self, , Location + Vector( Rotation ) * 15, Rotation );
}

function MakeFragments()
{
     skinnedFrag(class'ARD_KiraCellLightFragment', Texture'FragTex', Vect(20000,0,0), 0.2, 25 );
}

simulated function skinnedFrag(class<fragment> FragType, texture FragSkin, vector Momentum, float DSize, int NumFrags) 
{
	local int i;
	local Fragment s;

	for( i=0; i<NumFrags; i++ ) 
	{
		s = Spawn( FragType, Owner);
		s.CalcVelocity(Momentum/100,0);
		s.Skin = FragSkin;
		s.DrawScale = DSize * 0.5 + 0.7 * DSize * FRand();
	}
}

function Timer()
{
	if( bBusted )
		return;

	if( bOn )
	{
		bOn = false;
		LightOff();
		Mesh=Mesh'ARD_KiraCellLight_Off';
		UpdateMultiSkins();

		if( FRand() < 0.8 )
			SetTimer( FRand() * 0.1, false );		
		else
			SetTimer( FRand(), false );
	}
	else
	{
		bOn = true;
		LightOn();
		Mesh=Mesh'ARD_KiraCellLight_On';
		UpdateMultiSkins();
		SetTimer( FRand() * 0.2, false );
	}
}

function TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation, Vector momentum, name damageType)
{
	local DS9_SecurityCardSpecial card;

	if( bBusted )
		return;

	// make small
	SetCollisionSize( 0, 0 );

	// set the mesh properly
	Mesh=Mesh'ARD_KiraCellLight_Busted';

	UpdateMultiSkins();

	// destroy the light
	if( light != None )
		light.Destroy();

	// play glass sound
	PlaySound( BreakSound, Slot_None, 1.0 );

	// spawn the special item
	card = Spawn( class'DS9_SecurityCardSpecial', Level,  , Location + Vector( Rotation ) * 25,  );
	card.LevelCode = LevelCode;

	// make a bunch of glass bits
	MakeFragments();

	// send trigger event
	DoTrigger();

	bBusted = True;
}

function LightOn()
{
	if( light != None )
		light.On();
}

function LightOff()
{
	if( light != None )
		light.Off();
}

