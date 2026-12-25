/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_PlasmaDisintigrationFX
*
*  Author        Michel de Messieres
*
*  Date          00-04-12  
*
*********************************************************************************/

class DS9_PlasmaDisintigrationFX expands CTVE_Generator;

/***********************************************************************************************************
  Editable Variables
***********************************************************************************************************/

var private float DisintigrateTime;	// seconds to disintigrate

/***********************************************************************************************************
  Import Textures
***********************************************************************************************************/

// #exec OBJ LOAD FILE=..\textures\ds9_Desintegrate1.utx

/***********************************************************************************************************
  Import Sounds
***********************************************************************************************************/

#exec OBJ LOAD FILE=..\sounds\electricsfx.uax

var sound DisintigrateSound;

/***********************************************************************************************************
  Internal Variables
***********************************************************************************************************/

var Texture FX;
var bool bGrowing;
var float rotSpeed;
var float screamWait;
var float fxTime;
var float fatUp;
var vector thePath;

/*****************************************************************************
  FUNCTION:     SetDisintigrateTime
*****************************************************************************/
function SetDisintigrateTime( float time )
{
	DisintigrateTime = time;
}

/*****************************************************************************
  STATE:		Generating   
*****************************************************************************/
state Generating
{
	function Tick( float deltaTime )
	{
		local float pitchShift;
		local float rateDie;

		rateDie = DeltaTime * 1.0 / DisintigrateTime;

		if( Owner == None )
		{
			Destroy();
			return;
		}

		Owner.bMultiTextureOn = true;
		Owner.MultiTextureOneStyle = STY_Blended;
		Owner.MultiTextureTwoStyle = STY_Translucent;
		//Owner.AmbientGlow = 255;		
		Owner.MultiTextureTwo = FX;

		fxTime += deltaTime;

		Rate += 0.04 * rateDie;

		fatUp += 5 * DeltaTime;
		if( fatUp > 10 )
			fatUp = 10;
		Owner.MultiTextureTwoFatness = 128 + fatUp;

		SetLocation( Owner.Location );

		if( fxTime > DisintigrateTime / 2.0 )
			Rate = 10.0;

		Owner.MultiTextureOneScaleGlow -= rateDie;

		if( Owner.MultiTextureOneScaleGlow <= 0.1 )
		{
			bGrowing = false;
			Owner.MultiTextureOneScaleGlow = 0.1; //  something is flashing it up to full view when scaleglow hits 0 - dunno
		}

		Owner.MultiTextureTwoScaleGlow = Owner.MultiTextureOneScaleGlow;
			
		ShadowOpacity( Owner.MultiTextureOneScaleGlow );

		if( fxTime > DisintigrateTime || Owner.MultiTextureOneScaleGlow <= 0 )
		{
			if( Owner != Level.Player )
			{
				if( Owner.IsA( 'CTV_AiPawn' ) )
					Pawn(Owner).Died( self, 'Disintigrated', Owner.Location );

				Owner.Destroy();
			}
			else
				Level.Player.bHidden = true; // something is resetting fx when restarting - don't want player to be visible until load completes - michel

			Destroy();
		}

		// block particles for now
	//	Super.Tick( deltaTime );
	}

	function BeginState()
	{
		PlaySound( DisintigrateSound, Slot_None, 1.0 );
	
		Owner.bMultiTextureOn = true;
		Owner.MultiTextureOneStyle = STY_Blended;
		Owner.MultiTextureTwoStyle = STY_Translucent;
		Owner.MultiTextureOneScaleGlow = 1.0;
		Owner.MultiTextureTwoScaleGlow = 1.0;
		Owner.MultiTextureTwoFatness = 128;
		Owner.bMultiTextureTwoUnlit = True;
		//Owner.AmbientGlow = 255;		
		Owner.MultiTextureTwo = FX;

		Super.BeginState();
	}
}

/*****************************************************************************
  FUNCTION:     ShadowOpacity
*****************************************************************************/
function ShadowOpacity( float Opacity )
{
	if( Owner == None )
		return;

	Owner.ShadowBrightness = Opacity;

	if( Pawn( Owner ).FloorShadow == None )
		return;

	//if( Pawn(Owner).FloorShadow != None )
		//Pawn(Owner).FloorShadow.AmbientGlow = Opacity * 255;

/* GARY - Don't need to do this
	if( Opacity == 0 )
		Pawn(Owner).FloorShadow.bHidden = True;
	else
		Pawn(Owner).FloorShadow.bHidden = False;
*/
}

/*****************************************************************************
  FUNCTION:     PostBeginPlay
*****************************************************************************/
function PostBeginPlay()
{
	if( Owner == None || DS9_Hud_Mesh_Actor( Owner ) != None || Owner.IsA( 'DS9_ObanakWraith' ) )
	{
		Destroy();
		return;
	}

	Super.PostBeginPlay();

	if( CTVE_Pawn( Owner ) != None )
		CTVE_Pawn( Owner ).Disintigrate();

	Owner.bProjectsShadows = false;
	thePath = Vector( Rotation );

	if( Owner == Level.Player )
	{
		Level.Player.TakeDamage( 1000, self, Level.Player.Location, Vect(0,0,0), 'Disintigrated' );

		Level.Player.Health = 0;
		Level.Player.GotoState( 'Dying' ); // can't afford to have player skip damage for any reason
	}
}

/*****************************************************************************
  FUNCTION:     TargetPosition
  DESCRIPTION:  Try to predict a place on the actual mesh.
*****************************************************************************/
function Vector TargetPosition()
{
	local vector p;

	p.x = Owner.CollisionRadius * ( FRand() - 0.5 );
	p.y = Owner.CollisionRadius * ( FRand() - 0.5 );
	p.z = Owner.CollisionHeight * ( FRand() - 0.5 );

	p += Owner.Location;

	return p;
}

/*****************************************************************************
  FUNCTION:     SetUpMultiMesh
*****************************************************************************/
function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{
	MM.Location = TargetPosition();
	MM.Acceleration = VRand() * Speed * 2;
	MM.Velocity = thePath * Speed + VRand() * 400;
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
