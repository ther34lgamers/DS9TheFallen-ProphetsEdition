/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         ARD_SubspaceMine
*
*  Author        Simon Hallam - Michel
*
*  Date          00-03-08
*********************************************************************************/
class ARD_SubspaceMine expands ARD_SubspaceMine_Abstract;

#exec MESH C3DIMPORT MESH=ARD_SubspaceMineMesh C3DFILE=MODELS\ARD_SubspaceMine.c3d

#exec OBJ LOAD FILE=textures\DS9JemCloakFX.utx PACKAGE=ARD.JemCLoakFx04

var( ARD_SubspaceMine ) float ExplodeDamage;
var( ARD_SubspaceMine ) float DamageRadius;
var( ARD_SubspaceMine ) bool bTrainingMine;

var float	Health;
var float	fMultiTextureTwoFatness;
var CTV_TouchZone touchZone;
var bool    bTriggered;

#exec AUDIO IMPORT NAME=Audio_SubspaceMineAppear FILE=sounds\submine_appear1.wav
#exec AUDIO IMPORT NAME=Audio_SubspaceMineActive FILE=sounds\submine_drone1.wav
var   sound ARD_MineAppear, ARD_MineActive;

/*****************************************************************************
  FUNCTION:        PostBeginPlay
*****************************************************************************/
function PostBeginPlay()
{
	SearchForObjectsToAlert();
	touchZone = Spawn( class'CTV_TouchZone', self, , Location );
	touchZone.SetCollisionSize( 64, 64 );
}

/*****************************************************************************
  FUNCTION:        TakeDamage
*****************************************************************************/
function TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation, Vector momentum, name damageType )
{
	Health -= NDamage;
	if(Health <= 0)
		Explode();
}

/*****************************************************************************
  FUNCTION:        Explode
*****************************************************************************/
function Explode()
{
    Spawn( class'SubSpaceMine_Explosion', self,, Location, Rotator( Vect(0,0,1) ) );
	Instigator = Level.Player;

	if( bTrainingMine )
		HurtRadius( 0, DamageRadius, 'Exploded', 2000, Location );
	else
		HurtRadius( ExplodeDamage, DamageRadius, 'Exploded', 2000, Location );
    Destroy();
}

/*****************************************************************************
  FUNCTION:        Materialize
*****************************************************************************/
function Materialize()	// this function may be called by the hud
{
	Spawn( class'ARD_SubSpaceMineHalo', self );
	bAutoTarget = true;
	bProjTarget = true;
	GotoState( 'PhaseIn' );
}

/*****************************************************************************
  STATE:        Dormant
*****************************************************************************/
auto state Dormant
{
	function TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation, Vector momentum, name damageType )
	{
	}

	event Touch( Actor Other )
	{
		if( Other == Level.Player )
		{
			bTriggered = True;
			Materialize();
		}
	}
}

/*****************************************************************************
  STATE:        PhaseIn
*****************************************************************************/
state PhaseIn
{
	function Materialize()	// this function may be called by the hud
	{
	}

	function Tick(float DeltaTime)
	{
        DrawScale += DeltaTime * 0.2;
        if(DrawScale > 0.05)
            DrawScale = 0.05;

        fMultiTextureTwoFatness += DeltaTime * 200.0;
        if(fMultiTextureTwoFatness > 220.0)
            fMultiTextureTwoFatness = 220.0;
        MultiTextureTwoFatness = fMultiTextureTwoFatness;

        MultiTextureOneScaleGlow += DeltaTime * 1.5;
        if(MultiTextureOneScaleGlow > 1.0)
		{
			MultiTextureOneScaleGlow = 1.0;
			GotoState('Active');
		}
        MultiTextureTwoScaleGlow -= DeltaTime * 1.2;
        if(MultiTextureTwoScaleGlow < 0.0)
           MultiTextureTwoScaleGlow = 0.0;
	}

    function BeginState()
    {
        DrawScale = 0.001;
        bMultiTextureOn = TRUE;
        bMultiTextureOneUnlit = FALSE;
        bMultiTextureTwoUnlit = TRUE;

        MultiTextureOneScaleGlow = 0.25;
        MultiTextureTwoScaleGlow = 0.6;
        MultiTextureOneStyle = STY_Blended;
        MultiTextureTwoStyle = STY_Translucent;
        fMultiTextureTwoFatness = 128.0;
        MultiTextureTwoFatness = 128;
        MultiTextureTwo = Texture'JemCLoakFx04';
        bHidden = FALSE;
        PlaySound( ARD_MineAppear, SLOT_None, 1.0, , 3000 );
		bVisible = True;
		bProjTarget = True;
		SetCollision( true, true, true );
    }
}

/*****************************************************************************
  STATE:        Active
*****************************************************************************/
state Active
{
	function Materialize()	// this function may be called by the hud
	{
	}

	event Touch( Actor Other )
	{
		Explode();
	}

    function Tick( float deltaTime )
    {
        local float TargetRange;

        TargetRange = VSize(Location - Level.Player.Location);

        SoundPitch = 128 + (1.0 - (TargetRange / 96.0 )) * 96.0;

        if(SoundPitch > 224)
            SoundPitch = 224;

        if(SoundPitch < 128)
            SoundPitch = 128;
    }

    function BeginState()
    {
 //       MultiTextureOneScaleGlow = 1.0;
 //       MultiTextureTwoScaleGlow = 0.0;		

		DrawScale = 0.05;

		if( bTriggered )
			Explode();
		else
		{
			AmbientSound=ARD_MineActive;
			touchZone.UpdateTouching();
		}
	}
}

function Destroyed()
{
	SearchForObjectsToNotify();
}

