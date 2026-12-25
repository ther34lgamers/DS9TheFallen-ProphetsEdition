/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_DisintigrationFX
*
*  Author        Michel de Messieres & Paul Im
*
*  Date          00-04-12  
*
*********************************************************************************/

/**********************************************************************************************************
										
										Instructions

		Spawn DS9_DisintigrationFX from actor which needs to cloak.

		This class will destroy the owner when it completes.


***********************************************************************************************************/

class DS9_DisintigrationFX expands CTVE_Sprite;

/***********************************************************************************************************
  Editable Variables
***********************************************************************************************************/

var private float DisintigrateTime;	// seconds to disintigrate
var bool		  bSound;			// Sound fx on off
var bool		  bParticleOn;		// turn Particle on and off
var float		  SoundVolume;		// SoundVolume		
var float		  SoundRadius;		// SoundRadius
var float		  TimeDelay;

/***********************************************************************************************************
  Import Textures
***********************************************************************************************************/

#exec OBJ LOAD FILE=textures\ds9_Desintegrate1.utx PACKAGE=DS9.DS9_Desintegrate

#exec OBJ LOAD FILE=textures\ds9genfx.utx 

/***********************************************************************************************************
  Import Sounds
***********************************************************************************************************/

#exec OBJ LOAD FILE=..\sounds\electricsfx.uax

#exec AUDIO IMPORT NAME=DS9_DisintigrationFX_Sound FILE=sounds\disintegrate_A.wav

var sound DisintigrateSound;

/***********************************************************************************************************
  Internal Variables
***********************************************************************************************************/

var Texture FX;
var bool bGrowing;
var float RenderHeat;
var float rotSpeed;
var float screamWait;
var float fxTime;
var float fatUp;
var DS9_DisintigrationSpark SparkMaster;

//Paul's var
var name BoneName[13];



/*****************************************************************************
  FUNCTION:     SetRenderHeat
*****************************************************************************/
function SetRenderHeat( float heat )
{
	if( FireTexture( FX ) != None )
		FireTexture( FX ).RenderHeat = heat;
}
function SparkOut(int numOut,float Glowp)
{
	local CTVE_MultiMesh MM;
	local int i;
	local vector loc;

	if( Owner == None || ( CTVE_Pawn( owner ) == None && Level.Player != Owner ) )
		return;

	if(level.bHighDetailMode && bParticleOn)
	{
		
		for(i=0;i<numOut;i++)
		{	
			MM = MultiMesh.NewUninitialized();
			if(MM != none)
			{					
				MM.Style = 3;		// translucent
				MM.Texture = Texture'Spark03';
				
				loc.x = (Owner.CollisionRadius * (frand() - 0.5 ));
				loc.y = (Owner.CollisionRadius * (frand() - 0.5 ));
				loc.z = (Owner.CollisionHeight * (frand() - 0.5 ));

				MM.Location = Owner.Location + loc;
				MM.LifeSpan = 1.0;
				MM.DrawScale = 0.1;
				MM.ScaleGlow=Glowp;			
				MM.Velocity = Vrand() * (100 + (10 * Frand())) ;
				MM.ColorFilter = vect(1.0,1.0,1.0);
			}
		}
	}
}


function SparkBoneOut(int numOut,float Glowp)
{
	local CTVE_MultiMesh MM;
	local int i;
	local vector loc;
	local rotator r;
	
	if( Owner == None || ( CTVE_Pawn( owner ) == None && Level.Player != Owner ) )
		return;

	if(level.bHighDetailMode && bParticleOn)
	{	
		
		for(i=0;i<numOut;i++)
		{
			
			MM = MultiMesh.NewUninitialized();
			if(MM != none)
			{					
				MM.Style = 3;		// translucent
				MM.Texture = Texture'Spark03';			
				
				Owner.C3DGetJointWorldPos( BoneName[rand(13)], loc, r );
				MM.Location = loc + Vrand()*6;
				MM.LifeSpan = 1.0;
				MM.DrawScale = 0.1;
				MM.ScaleGlow=Glowp;			
				MM.Velocity = Vrand() * (100 + (10 * Frand())) ;
				MM.ColorFilter = ColorFilter;
			}
		}
	}
}

state() TriggerState
{
	event BeginState()
	{
		bHidden = true;
		LifeSpan = 0;
	}

	event EndState()
	{
		bHidden = false;
		if( MultiMesh == None )
			CreateMultiMeshBase();
	}

	function Trigger( actor Other, pawn EventInstigator )
	{
		local actor a;
		if( Event == '' )
		{
			log( "ERROR: Must set event to match tag of target for DisintigrationFX" );
			Destroy();
			return;
		}
		foreach AllActors( class'Actor', a, Event )
		{
			SetOwner( a );
			break;
		}

		if( Owner != None )
			GotoState( 'Generating' );
		else
			Destroy();
	}
}

/*****************************************************************************
  STATE:		Generating   
*****************************************************************************/
auto state Generating
{
	function Tick( float deltaTime )
	{
		local float pitchShift;
		local float rateDie;

		TimeDelay -= deltaTime;
		if( TimeDelay > 0 )
			return;

		if( Owner == None )
		{
			Destroy();
			return;
		}

		if( Owner != None )
		{
			Owner.bMultiTextureOn = true;
			Owner.MultiTextureOneStyle = STY_Blended;
			Owner.MultiTextureTwoStyle = STY_Translucent;
		}

		fxTime += deltaTime;
		
		if( (Level.Player == Owner || Owner.isa('ds9_PawnAi')) && !Owner.isa('DS9_GrigariSentryDrone') )
		{
			SparkBoneOut(4 * (fxTime),Owner.MultiTextureTwoScaleGlow);
			SparkBoneOut(1,0.5);
		}
		else
		{
			SparkOut(2 * (DisintigrateTime - fxTime),Owner.MultiTextureTwoScaleGlow);
		}
		

		fatUp += 5 * DeltaTime;
		if( fatUp > 10 )
			fatUp = 10;
		Owner.MultiTextureTwoFatness = 128 + fatUp;

		SetLocation( Owner.Location );

		if( fxTime > DisintigrateTime / 2.0 );
			

		Owner.MultiTextureOneScaleGlow = 1 - fxTime / DisintigrateTime;

		if( Owner.MultiTextureOneScaleGlow <= 0.1 )
		{
			bGrowing = false;
			Owner.MultiTextureOneScaleGlow = 0.1; //  something is flashing it up to full view when scaleglow hits 0 - dunno
		}

		//Owner.AmbientGlow = Owner.MultiTextureOneScaleGlow * 255.0;

		Owner.MultiTextureTwoScaleGlow = Owner.MultiTextureOneScaleGlow;

		if( bGrowing )
			RenderHeat += DeltaTime * 130.0 / DisintigrateTime;
		else
			RenderHeat -= DeltaTime * 130.0 / DisintigrateTime;

		if( RenderHeat < 50 )
			RenderHeat = 50;

		SetRenderHeat( RenderHeat );
			
		ShadowOpacity( Owner.MultiTextureOneScaleGlow );

		if( Owner.MultiTextureOneScaleGlow <= 0.0 )
			bGrowing = false;

		if( fxTime > DisintigrateTime )
		{
			Owner.MultiTextureOneScaleGlow = 0;
			Owner.MultiTextureTwoScaleGlow = Owner.MultiTextureOneScaleGlow;
			if((Level.Player == Owner || Owner.isa('ds9_PawnAi') )&& !Owner.isa('DS9_GrigariSentryDrone') )
			{				
				SparkBoneOut(2,0.5);
			}

			if( Owner != Level.Player )
			{
				if( Owner.IsA( 'CTV_AiPawn' ) )
					Pawn(Owner).Died( self, 'Disintigrated', Owner.Location );

				Owner.Destroy();			
			}

			gotostate('Waitting');
		}

		Super.Tick( deltaTime );
	}

begin:
	Sleep( TimeDelay );

	if(bSound)				
		PlaySound( DisintigrateSound, Slot_None, SoundVolume, ,SoundRadius);
	
	if( Owner != None )
	{
		Owner.bMultiTextureOn = true;
		Owner.MultiTextureOneStyle = STY_Blended;
		Owner.MultiTextureTwoStyle = STY_Translucent;
		Owner.MultiTextureOneScaleGlow = 1.0;
		Owner.MultiTextureTwoScaleGlow = 1.0;
		Owner.MultiTextureTwoFatness = 128;
		Owner.bMultiTextureTwoUnlit = True;
		//Owner.AmbientGlow = 255;		
		Owner.MultiTextureTwo = FX;
	}
}


state Waitting
{
	event BeginState()
	{
		LifeSpan = 2.0;
	}

	function Tick( float deltaTime )
	{
	}
}

/*****************************************************************************
  FUNCTION:     ShadowOpacity
*****************************************************************************/
function ShadowOpacity( float Opacity )
{
	if( Owner == None )
		return;

	if( Pawn(Owner) == None )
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
	local DS9_DisintigrationFX fx;

	if( IsInState( 'TriggerState' ) )
		return;

	if( Owner == None || DS9_Hud_Mesh_Actor( Owner ) != None || Owner.IsA( 'DS9_ObanakWraith' ) )
	{
		Destroy();
		return;
	}

	// check if any disintigration fx already on this guy
	foreach AllActors( class'DS9_DisintigrationFX', fx )
	{
		if( fx.Owner == Owner && fx != self )
		{
			Destroy();
			return;
		}
	}

	if( Owner != None )
	{
		Owner.bProjectsShadows = false;
		SetRotation( Rotator( Owner.Velocity ) );

		if( CTVE_Pawn( Owner ) != None )
			CTVE_Pawn( Owner ).Disintigrate();	
	}
	else
	{
		Destroy();
		return;
	}

	if( Owner == Level.Player )
	{
		Level.Player.TakeDamage( 1000, self, Level.Player.Location, Vect(0,0,0), 'Disintigrated' );
	}
	
	if(level.bHighDetailMode && bParticleOn)
	{
		CreateMultiMeshBase();		
	}else{
		bhidden = true;
		bParticleOn = false;
	}	
	
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
