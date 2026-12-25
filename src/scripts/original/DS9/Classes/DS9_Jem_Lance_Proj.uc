/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Jem_Lance_Proj
*
*  Author        Michel de Messieres
*
*  Date          00-02-03
*
*  Portability   Platform dependent (unreal)
*
*  Description
*
*********************************************************************************/
class DS9_Jem_Lance_Proj expands Effects;
 
 /*************************************************
   Sounds
**************************************************/
#exec AUDIO IMPORT NAME=DS9_Jem_Lance_Sparks_ElectricBurn FILE=sounds\jem_lance_alt_fnl2.wav

// #exec OBJ LOAD FILE=..\textures\DS9_JemLance.utx

var DS9_Jem_Lance_Sparks sparks;		// class which manages all the sparks for the weapon

var float Range;						// max range
var actor TargetActor;

/*****************************************************************************
  FUNCTION:     GlowFX
  DECRIPTION:   Turn the electricity effect on on the target JoltActor
*****************************************************************************/
function GlowFX()
{
	if( TargetActor != Level.Player )
		return;

	TargetActor.bMultiTextureOn = True;
	TargetActor.MultiTextureTwo = Texture'JemLanceForceF_a';
	TargetActor.MultiTextureOneScaleGlow = 1.0;
	TargetActor.MultiTextureTwoScaleGlow = FRand();
	TargetActor.MultiTextureOneStyle = STY_Normal;
	TargetActor.MultiTextureTwoStyle = STY_Translucent;
	TargetActor.MultiTextureTwoFatness = 150;
	TargetActor.bMultiTextureOneUnlit = true;	
	TargetActor.bMultiTextureTwoUnlit = true;	
}

/*****************************************************************************
  FUNCTION:     GlowFXOff
  DECRIPTION:   Turn the electricity effect off on the target JoltActor
*****************************************************************************/
function GlowFXOff()
{
	if( TargetActor != Level.Player )
		return;

	TargetActor.bMultiTextureOn = False;
	TargetActor.bMultiTextureOneUnlit = false;	
	TargetActor.bMultiTextureTwoUnlit = false;
}

simulated function PostBeginPlay()
{
	local vector HitLocation, HitNormal;

	local vector path;

	// find our target
	path = Vector( Rotation );
	path /= VSize( path );

    TargetActor = Trace( HitLocation, HitNormal, Location + path * Range, Location, True );

	if( TargetActor == None )
	{
		HitLocation = Location + path * range;
		HitNormal = path * -1;
	}

	sparks = Spawn( class'DS9_Jem_Lance_Sparks', self,, Location, Rotation );
	sparks.TargetActor = TargetActor;
	sparks.TargetLocation = HitLocation;
	sparks.TargetNormal = HitNormal;
}

function Tick( float deltaTime )
{
	ApplyDamage();
}

function ApplyDamage()
{
	local vector force;

	if( Pawn( TargetActor ) == None )
		return;

	force = TargetActor.Location - Owner.Location;
	force /= VSize( force );
	force *= TargetActor.Mass;

	if( TargetActor == Level.Player )
	{
		// this is temp until player handles electric jolt
		Level.Player.TakeDamage( 1, Owner, Level.Player.Location, Vect(0,0,0), 'electricity' );	
		GlowFX();
	}
	else
		Pawn( TargetActor ).ElectricJolt( force, 1, Pawn(Owner) );
}

function Destroyed()
{
	if( sparks != None )
		sparks.Destroy();

	GlowFXOff();
}

