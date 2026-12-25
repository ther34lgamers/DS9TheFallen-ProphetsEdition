/**************************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         DS9_ForceField_Mover
*
*  Author        Michel de Messieres
*
*  Date          00-03-01
****************************************************************************************/

/**************************************************************************************

					********** Creating Force Fields ********** 

	Step 1:	The Movers

		A force field needs 2 movers.

			- DS9_ForceField_Mover	- Kind = Master - dim texture
			- DS9_ForceField_Mover	- Kind = Slave	- brighter texture

		Both brushes should have 2 key frames.
			- #0 - Brush is in the visible position ( note: both brushes are visible in key frame 0, not alternated )
			- #1 - Brush is in the hidden position

		Both brushes should be identical in size / shape and position.

		The brushes need to be very thin brushes to work with phaser penetration.

	Step 2: Add Trigger Events

		Master automatically finds Slave and handles it. 
			- It should not be linked to anything.
	
		Events should be linked to Master only.

		TriggerState = TS_On_Off
			Trigger   - Turns field on/off

		TriggerState = TS_On_Malfunctioning
			Trigger   - Turns field on/malfunctioning

	Step 3: Optional Emitter

		The force field does not require an emitter.

		If you create DS9_ForceField_Emitter ( A Decoration )
			- either tag Master to the emitter, or the other way, both work
			- Master finds the emitter if it exists at load time, but no events will be called.

		Destroying the emitter will deactivate the force field.
			- you can set the emitter so it can't be destroyed.
			- the emitter will be scannable as an option, so player can get frequency to shoot through field.


				   	 ********** Variables ********** 

	Kind
		Kind = Master
			or
		Kind = Slave

	FieldState
		What the field is doing. Default at FF_PowerUp.
							

	bReflect ( Not implemented )
		Default true. Field can deflect certain phaser type weapons.

	Frequency ( Not implemented )
		This is the modulation frequency the shield is at.
		It should be set between 12.5 and 25.5 according to specs.
		If you don't want the phaser to penetrate this shield, set Frequency = 0;
		Set bRandomFrequency = True if you want the shield to pick a random frequency ( 12.5 - 25.5 )

	PowerUpTime
	PowerDownTime
		The seconds the shield is in the transitions between FF_Off and FF_On.

	MaxDamage
	MinDamage
		when the shield detects a bump, it will deliver a random hit between MinDamage and MaxDamage.

	FF_Malfunctioning

		bRandomMalfunction
			Default True: While malfunctioning, field randomly goes between on and off state.

			Set to false to have a pattern. Then set the following:

				TimeOff - time force field is off
				TimeFlicker - timer force field flickers


				********** Internal Handling of Brushes ********** 

	When the level loads, DS9_ForceField_Mover will find it's slave to control it.
		- linking events to the slave is unnecessary
	DS9_ForceField_Mover will handle positioning itself and the slave.
	When the slave is visible it will overlap the mostly translucent DS9_ForceField_Mover.
		- so both brushes will be KeyNum 0.
	When the force field is off, both brushes will be moved to KeyNum 1. 



****************************************************************************************/


class DS9_ForceField_Mover extends Mover;

enum EFieldKind
{
	Master,				// the controlling fx - normal dim texture
	Slave				// shows brighter texture
};

enum EFieldState
{
	FF_On,
	FF_Off,
	FF_PowerUp,
	FF_PowerDown,
	FF_Malfunctioning,
	FF_None				// not valid for State, valid for TransitionState
};

enum ETechnology
{
	FT_Starfleet,
	FT_Cardassian,
	FT_Bajoran,
	FT_Dominion,
	FT_Obsidian,
	FT_Custom
};

enum ETriggerState
{
	TS_On_Off,
	TS_On_Malfunctioning,
	TS_On_Off_Timed
};

const MinFrequency = 125;
const MaxFrequency = 255;

/*****************************************************************************************
  Editable Variables
******************************************************************************************/

var( Force_Field )		EFieldKind Kind;					// master or slave

var( Force_Field )		ETriggerState	TriggerState;

var( Force_Field )		EFieldState FieldState;				// on / off / malfunctioning
var( Force_Field )		bool  bReflect;						// does force field reflect phaser weapons
var( Force_Field )		int Frequency;						// modulation frequency - set to 0 for never penetrate and not scannable
var( Force_Field )		bool  bRandomFrequency;				// choose a random frequency		
var( Force_Field )		ETechnology  Technology;			// how to visually display the force field
var( Force_Field )		name	OnOffEvent;					// general event tied to on/off

var( Force_Field_More ) float PowerUpTime;					// how long in power up state
var( Force_Field_More ) float PowerDownTime;				// how long in power down state
var( Force_Field_More )	float MaxDamage;					// max damage to deliver
var( Force_Field_More )	float MinDamage;					// min damage to deliver
var( Force_Field_More ) float HitMomentum;					// how hard field hits player

var( Force_Field_More )	bool  bRandomMalfunction;			// do we randomly jump between on and off state
var( Force_Field_More )	float TimeFlicker;	
var( Force_Field_More )	float TimeOff;	

var( Force_Field_More ) float	ImpactScalingFactor;		// scale the impact
var( Force_Field_More ) vector	ImpactColorCustom;			// use a special color
var( Force_Field_More ) vector	ImpactColorCardassian;
var( Force_Field_More ) vector	ImpactColorBajoran;
var( Force_Field_More ) vector	ImpactColorStarfleet;
var( Force_Field_More ) vector	ImpactColorDominion;
var( Force_Field_More ) vector	ImpactColorObsidian;
var( Force_Field_More ) name	TriggerLightTag;			// toggle trigger lights when field flashes

var( Force_Field_More )	name	NeverMatchFrequencyOf;
var( Force_Field_More )	float	StayOffTime;
	
/*****************************************************************************************
  Internal Variables
******************************************************************************************/

var float StateTime;						// time we have been in current state - for transitioning
var float TransitionTime;					// time we will transition to new state
var EFieldState TransitionState;			// state we will transition to
var float FieldPower;						// 0-1, the current power of the field - ie, malfunction will cycle - so this we use to determine if passable
var float FlickerTime;						// how long field continues to flicker in brighter state
var bool  bHum1;							// force field has 2 hum types
var bool  bEmitterDestroyed;				// did field get emitter destroyed event
var bool  bInit;							// bool did we do initial init
var DS9_ForceField_Mover slave;				// points to slave
var DS9_ForceField_Mover master;			// points back to master
var float ImpactDelayTime;					// not too many impacts in a row
var float TrackTimeFlicker, TrackTimeOff;
var bool bMalfunctionFlicker;
var bool bInitialized;
var bool bTimedOff;
var bool bDoEvents;
var bool bBurnedPlayer;
var bool bGlowPlayer;
var float BumpTimer;
var actor BumpActor;	// special bumping for malfunctioning fields

/*****************************************************************************************
  Sound Data
******************************************************************************************/

#exec OBJ LOAD FILE=..\sounds\electricsfx.uax
#exec OBJ LOAD FILE=..\sounds\DS9_Defiant.uax

var( Force_Field_Sound ) sound Hum1, Hum2, Hit1, Hit2, ShieldUp, ShieldDown;
var( Force_Field_Sound ) sound Malfunction[4];

/*************************************************************************************************************
  STATE:        NotifyAI
*************************************************************************************************************/
function NotifyAI()
{
	local pawn Next;

	if( Kind == Slave )
		return;

	Next = Level.PawnList;

	While ( Next != None )
	{
		if ( Next.IsA('CTV_AiPawn') )
		{
			if ( VSize(Next.Location - Location) < 200 )	// are they in range to hear my pleas
			{
				CTV_AiPawn(Next).ForceFieldDown( self );

				if( slave != None )
					CTV_AiPawn(Next).ForceFieldDown( slave );
			}
		}
		Next = Next.NextPawn;
	}
}

/*************************************************************************************************************
  STATE:        InitState
*************************************************************************************************************/
auto state() InitState
{
	begin:

	if( Kind == Master )
		GotoState( 'ForceFieldState' );
	else
		GotoState( 'SlaveState' );
}

/*************************************************************************************************************
  STATE:        TriggerOpenTimed
*************************************************************************************************************/
state() TriggerOpenTimed
{
	event BeginState()
	{
		GotoState( 'InitState' );
	}
}

/*************************************************************************************************************
  STATE:        SlaveState
*************************************************************************************************************/
state() SlaveState
{
	begin:
}

/*************************************************************************************************************
  STATE:        PostBeginPlay
*************************************************************************************************************/
function PostBeginPlay()
{
	local DS9_ForceField_Mover A;

	if( bRandomFrequency )
		Frequency = MinFrequency + ( MaxFrequency - MinFrequency ) * FRand();

	if( NeverMatchFrequencyOf != '' && bRandomFrequency )
	{
		foreach AllActors( class'DS9_ForceField_Mover', A )
		{
			if( A.Kind == Master && A.bRandomFrequency )
			{
				A.bRandomFrequency = false;
				bRandomFrequency = false;

				// set them both here
				A.Frequency = MinFrequency + ( MaxFrequency - MinFrequency ) * FRand();

				while( Frequency == A.Frequency )
					Frequency = MinFrequency + ( MaxFrequency - MinFrequency ) * FRand();
			}
		}
	}

	bInitialized = true;
}

function UpdateGlow()
{
	if( bBurnedPlayer )
		bBurnedPlayer = false;
	else if( bGlowPlayer )
		GlowFXOff();
}

function UpdateBump( float deltaTime )
{
	if( BumpTimer < 0 )
		ExecuteBump();
	else
		BumpTimer += deltaTime;
}

/*************************************************************************************************************
  STATE:        ForceFieldState
*************************************************************************************************************/
state() ForceFieldState
{
	function Tick( float DeltaTime )
	{
		UpdatePower(   DeltaTime );
		UpdateFlicker( DeltaTime );
		UpdateState(   DeltaTime );
		UpdateGlow();
		ProcessState(  DeltaTime );
		UpdateBump( DeltaTime );
	}

	function Timer()
	{
		bTimedOff = false;
		ChangeState( FF_PowerUp );
	}

	begin:
		GetSlave();

		if( FRand() < 0.5 )
			bHum1 = True;
		else
			bHum1 = False;

		if( FieldState == FF_None )
			FieldState = FF_Off;

		bDoEvents = false;

		ChangeState( FieldState ); // make sure brush position is correct

		bDoEvents = true;
} 

/*************************************************************************************************************
  FUNCTION:     GetMover
*************************************************************************************************************/
function GetSlave() 
{
	local DS9_ForceField_Mover A;

	if( Kind == Slave )
		BroadCastMessage( "Incorrect State for Slave" );

	ForEach RadiusActors( class 'DS9_ForceField_Mover', A, 50 )
	{
		if( A.Kind == Slave )
		{
			slave = A;
			A.Master = self;	
			break;
		}
	}

	if( slave == None )
	{
		// ok to have slave none - we just allow it
	}
}

/*************************************************************************************************************
  FUNCTION:     Off
  DESCRIPTION:  Move mover to key frame 1 = off state = out of world
*************************************************************************************************************/
function Off() 
{
	if( KeyNum != 1 )
		InterpolateTo( 1 ,0 );

	if( slave != None )
		slave.Off();

	LightOff();
}

/*************************************************************************************************************
  FUNCTION:     On
  DESCRIPTION:  Move mover to key frame 0 = on state = in world
*************************************************************************************************************/
function On() 
{
	if( KeyNum != 0 )
		InterpolateTo( 0 ,0 );

	if( slave != None )
		slave.Off();

	LightOn();
}

function LightOn()
{
	local TriggerLight A;

	if( TriggerLightTag == '' )
		return;

	ForEach AllActors( class'TriggerLight', A, TriggerLightTag )
	{
		if( A.bInitiallyOn == False )
			A.Trigger( Level.Player, Level.Player );
	}
}

function LightOff()
{
	local TriggerLight A;

	if( TriggerLightTag == '' )
		return;

	ForEach AllActors( class'TriggerLight', A, TriggerLightTag )
	{
		if( A.bInitiallyOn == True )
			A.Trigger( Level.Player, Level.Player );
	}
}

function EventOn()
{
	local Actor A;

	if( OnOffEvent == '' || ! bDoEvents )
		return;

	ForEach AllActors( class'Actor', A, OnOffEvent )	
		A.Trigger( Level.Player, Level.Player );
}

function EventOff()
{
	local Actor A;

	if( OnOffEvent == '' || ! bDoEvents )
		return;

	ForEach AllActors( class'Actor', A, OnOffEvent )
		A.Trigger( Level.Player, Level.Player );
}

/*************************************************************************************************************
  FUNCTION:     OnBright
  DESCRIPTION:  Move mover to key frame 1 = in world but brighter flicker
*************************************************************************************************************/
function OnBright() 
{
	if( KeyNum != 0 )
		InterpolateTo( 0 ,0 );

	if( slave != None )
		slave.On();
}

/*************************************************************************************************************
  FUNCTION:     ModulationFrequency
  DESCRIPTION:  returns modulation frequency of field, or 0 if not penetratable
*************************************************************************************************************/
function int ModulationFrequency()
{
	if( master != None )
		return master.Frequency;

	return Frequency;
}

function SetModulationFrequency( int newFreq )
{
	Frequency = newFreq;
}

/*************************************************************************************************************
  FUNCTION:     Trigger
*************************************************************************************************************/
function Trigger( actor Other, pawn EventInstigator )
{
	if( Kind == Slave )
	{
		BroadCastMessage( "Slave got trigger: Link trigger to Master." );
		return;				// only master
	}

	if( bTimedOff )
		return; // ignore triggers until we get a clear timer

	switch( TriggerState )
	{
		case TS_On_Off:
		case TS_On_Off_Timed:
			switch( FieldState )
			{
				case FF_PowerUp:
				case FF_On:
					ChangeState( FF_PowerDown );
					break;
				case FF_Malfunctioning:
					break;
				case FF_Off:
				case FF_PowerDown:
					if( ! bEmitterDestroyed )
						ChangeState( FF_PowerUp );
					break;
				default:
					BroadCastMessage( "Trigger Failed Switch" );
					break;
			}
			break;
		case TS_On_Malfunctioning:
			switch( FieldState )
			{
				case FF_PowerUp:
				case FF_On:
					ChangeState( FF_Malfunctioning );
					break;
				case FF_Malfunctioning:
				case FF_Off:
				case FF_PowerDown:
					if( ! bEmitterDestroyed )
						ChangeState( FF_PowerUp );
					break;
				default:
					BroadCastMessage( "Trigger Failed Switch" );
					break;
			}
			break;
	}
}

/*************************************************************************************************************
  FUNCTION:     UpdateMalfunction
*************************************************************************************************************/
function UpdateMalfunction( float DeltaTime )
{
	if( bRandomMalfunction )
	{
		if( FRand() < 0.1 )
		{
			HumSound();
			MalfunctionSound();
			On();
		}
		else if( FRand() < 0.1 )
		{
			MalfunctionSound();
			Off();	
		}
	}
	else
	{
		if( bMalfunctionFlicker )
		{
			TrackTimeFlicker -= deltaTime;

			if( TrackTimeFlicker < 0 )
			{
				TrackTimeFlicker = TimeFlicker;
				bMalfunctionFlicker = false;

				HumSound();
				MalfunctionSound();
				Off();
			}
			else
			{
				if( FRand() < 0.1 )
				{
					HumSound();
					MalfunctionSound();
					On();
				}
				else if( FRand() < 0.1 )
				{
					MalfunctionSound();
					Off();	
				}
			}
		}
		else
		{
			TrackTimeOff -= deltaTime;

			if( TrackTimeOff < 0 )
			{
				TrackTimeOff = TimeOff;
				bMalfunctionFlicker = true;
			}
		}
	}
}

/*************************************************************************************************************
  FUNCTION:     EmitterDestroyed
  DESCRIPTION:  Called if an emitter controlling this field was destroyed.
*************************************************************************************************************/
function EmitterDestroyed()
{
	bEmitterDestroyed = True;

	TriggerState = TS_On_Off;

	switch( FieldState )
	{
		case FF_PowerUp:
		case FF_On:
			ChangeState( FF_PowerDown );
			break;
		default:
			ChangeState( FF_Off );
			break;
	}
}

/*************************************************************************************************************
  FUNCTION:     HumSound
*************************************************************************************************************/
function HumSound()
{
	if( AmbientSound != None )
		return;

	if( bHum1 && Hum1 != None )
		AmbientSound = Hum1;
	else if( Hum2 != None )
		AmbientSound = Hum2;
}

/*************************************************************************************************************
  FUNCTION:     MalfunctionSound
*************************************************************************************************************/
function MalfunctionSound()
{
	PlaySound( Malfunction[ Rand( ArrayCount(Malfunction) ) ], Slot_None, 1.0, false, , 0.7 + FRand() * 0.6 );
}

/*************************************************************************************************************
  FUNCTION:     ChangeState
  DESCRIPTION:  Set a new state
*************************************************************************************************************/
function ChangeState( EFieldState newState )
{
	if( FieldState == NewState && !bInit )
		return;
	bInit = False;
	
	FieldState = NewState;
	StateTime = 0;
	TransitionState = FF_None;

	switch( FieldState )
	{
		case FF_Malfunctioning:
			TransitionTime = -1;
			break;		
		case FF_On:
			HumSound();
			On();
			EventOn();
			TransitionTime = -1;
			break;
		case FF_Off:
			TransitionTime = -1;
			AmbientSound = None;
			FlickerTime = 0;
			Off();
			EventOff();
			NotifyAI();
			
			if( TriggerState == TS_On_Off_Timed )
			{
				bTimedOff = true;
				SetTimer( StayOffTime, false );
			}
			break;			
		case FF_PowerDown:
			FlickerTime = 0;
			TransitionState = FF_Off;
			TransitionTime = PowerDownTime;
			PlaySound( ShieldDown, Slot_None, transientSoundVolume );
			break;
		case FF_PowerUp:
			HumSound();
			On();						// turn on right away
			TransitionState = FF_On;
			TransitionTime = PowerUpTime;
			PlaySound( ShieldUp, Slot_None, transientSoundVolume );
			break;
	}
}

/*************************************************************************************************************
  FUNCTION:     Flicker
  DESCRIPTION:  make force field flicker
*************************************************************************************************************/
function Flicker()
{
	MalfunctionSound();
	FlickerTime = 1.0;
}

/*************************************************************************************************************
  FUNCTION:     UpdateFlicker
*************************************************************************************************************/
function UpdateFlicker( float DeltaTime )
{
	if( FlickerTime <= 0 )
		return;

	FlickerTime -= DeltaTime;

	if( FRand() < 0.5 )
		On();
	else
		OnBright();

	if( FlickerTime <= 0 )
	{
		On();	// turn off flicker
		ChangeState( FieldState );	// reactivate current state
	}
}

/*************************************************************************************************************
  FUNCTION:     UpdatePower
*************************************************************************************************************/
function UpdatePower( float DeltaTime )
{
	if( FieldState == FF_PowerUp )
		FieldPower = StateTime / TransitionTime;		// cycles up to 1
	else if( FieldState == FF_PowerDown )
		FieldPower = 1 - StateTime / TransitionTime;	// cycles down to 0 
	else if( FieldState == FF_Malfunctioning )
		UpdateMalfunction( DeltaTime );
}

/*************************************************************************************************************
  FUNCTION:     UpdateState
*************************************************************************************************************/
function UpdateState( float DeltaTime )
{
	if( TransitionTime < 0 )
		return;

	StateTime += DeltaTime;

	if( TransitionState != FF_None && StateTime > TransitionTime )
		ChangeState( TransitionState );
}

/*************************************************************************************************************
  FUNCTION:     InterpolateEnd
*************************************************************************************************************/
function InterpolateEnd( actor Other )
{
	local byte OldKeyNum;

	OldKeyNum  = PrevKeyNum;
	PrevKeyNum = KeyNum;
	PhysAlpha  = 0;
	ClientUpdate--;

	// If more than two keyframes, chain them.
	if( KeyNum>0 && KeyNum<OldKeyNum )
	{
		// Chain to previous.
		// InterpolateTo(KeyNum-1,MoveTime);
	}
	else if( KeyNum<NumKeys-1 && KeyNum>OldKeyNum )
	{
		// Chain to next.
		// InterpolateTo(KeyNum+1,MoveTime);
	}
	else
	{
		// Finished interpolating.
		// AmbientSound = None;
		if ( (ClientUpdate == 0) && (Level.NetMode != NM_Client) )
		{
			RealPosition = Location;
			RealRotation = Rotation;
		}
	}
}

/*************************************************************************************************************
  FUNCTION:     ProcessState
*************************************************************************************************************/
function ProcessState( float DeltaTime )
{
	if( FieldState == FF_PowerDown || FieldState == FF_PowerUp )
	{
		HumSound();

		if( FieldState == FF_PowerDown )
			SoundPitch = 64 - 50 * StateTime / TransitionTime;
		else 
			SoundPitch = 14 + 50 * StateTime / TransitionTime;

		if( FRand() < 0.5 )
			On();
		else
			OnBright();
	}

	ImpactDelayTime -= DeltaTime;
}

/*************************************************************************************************************
  FUNCTION:     PushActor
  DESCRIPTION:  give them a knock
*************************************************************************************************************/
function PushActor( actor Other, Vector HitNormal )
{
	Other.Velocity = HitNormal * -250;
}

function ExecuteBump()
{
	local vector hitLocation, hitNormal, v, x, y, z;
	local float r;
	local actor a;

	BumpTimer = 0;

	if( BumpActor == None )
		return;

	BroadCastMessage( "Doing FF Bump" );

	r = BumpActor.CollisionRadius;

	// we have a malfunctioning field but we need valid points
	GetAxes( BumpActor.Rotation, x, y, z );
	v = BumpActor.Location;
	a = Trace( hitLocation, hitNormal, v - x * r, v + x * r, false );
	if( a != self )
	{
		a = Trace( hitLocation, hitNormal, v - y * r, v + y * r, false );
		if( a != self )
		{
			a = Trace( hitLocation, hitNormal, v - x * r - y * r, v + x * r + y * r, false );
			if( a != self )
			{
				BroadCastMessage( "FF Can't find self" );
				return;	// hell if we know what ta do
			}
		}
	}

	Bump2( BumpActor, hitLocation, hitNormal );
}

/*************************************************************************************************************
  FUNCTION:     Bump2
  DESCRIPTION:  Handle delivering damage to actor
*************************************************************************************************************/
function Bump2( actor Other, Vector HitLocation, Vector HitNormal )
{
	local actor a;
	local vector x, y, z, v;

	if( Master != None )
	{
		Master.Bump2( Other, HitLocation, HitNormal );
		return;
	}

	if( Abs( HitNormal.Z ) > 0.5 )
	{
		Other.Velocity += VRand() * 50;
	//	BumpTimer = -0.1;
	//	BumpActor = Other;
		return;
	}

	DamageActor( Other, HitNormal );

	// tell CTVE_Pawns they hit a wall
	if( CTVE_Pawn( other ) != None )
		Other.HitWall( HitNormal * -1, self );

	Flicker();				// activate a brief flicker sequence

	// hack an adjustment since hit point is not coming in right
	ImpactFX( HitLocation + HitNormal * Other.CollisionRadius, HitNormal, Other.IsA( 'DS9_BeamWeaponFX' ) || Other.IsA( 'Projectile' ) );
}

/*************************************************************************************************************
  FUNCTION:     Bump
  DESCRIPTION:  This needs to detect the surface of the brush.
*************************************************************************************************************/
function ImpactFX( Vector HitLocation, Vector HitNormal, optional bool bSmaller )
{
	local DS9_ForceField_Impact impact;

	if( ImpactDelayTime > 0 )
		return;

	if( Keynum == 1 )
		return;	// we aren't visible

	ImpactDelayTime = 0.5;

	impact = Spawn( class'DS9_ForceField_Impact', self, , HitLocation, Rotator( HitNormal ) );

	if( impact == none )
		return;
	impact.scalingFactor = ImpactScalingFactor;
	impact.DrawScale *= ImpactScalingFactor;

	if( bSmaller )
	{
		impact.DrawScale *= 0.5;
		impact.ScalingFactor *= 0.5;
	}

	impact.ColorFilter = GetFieldColor();

	if( FRand() < 0.5 )
		impact.PlaySound( Hit1, Slot_None, 1.0, false, , 0.8 + FRand() * 0.4 );
	else
		impact.PlaySound( Hit2, Slot_None, 1.0, false, , 0.8 + FRand() * 0.4 );
}

function Vector GetFieldColor()
{
	local vector v;

	if( Technology == FT_Starfleet )
		v = ImpactColorStarfleet;
	else if( Technology == FT_Cardassian )
		v = ImpactColorCardassian;
	else if( Technology == FT_Bajoran )
		v = ImpactColorBajoran;
	else if( Technology == FT_Dominion )
		v = ImpactColorDominion;
	else if( Technology == FT_Custom )
		v = ImpactColorCustom;
	else if( Technology == FT_Obsidian )
		v = ImpactColorObsidian;

	return v;
}

/*************************************************************************************************************
  FUNCTION:     DamageActor
  DESCRIPTION:  Handle delivering damage to actor
*************************************************************************************************************/
function DamageActor( actor Other, vector HitNormal )
{
	local float damage;
	local vector mom;
	local float dotP;
	damage = MinDamage + ( MaxDamage - MinDamage ) * FRand();

	if( Other != None )
	{
		// kill the velocity perpindicular to the field so pawn is thrown back
		dotP = Other.Velocity dot hitNormal;

		if( dotP > 0 ) // hit normal goes into the field
			Other.Velocity -= hitNormal * dotP;

		mom = HitNormal * -HitMomentum + Vect( 0,0, 400 );

		if( Abs( HitNormal.Z ) > 0.5 )
			mom = Vect(0,0,0);	// getting hit by fore field mover moving into place 

		Other.TakeDamage( damage, self, Other.Location, mom, 'forceField' );
	}
}

/*****************************************************************************
  FUNCTION:     GlowFX
  DECRIPTION:   Turn the electricity effect on on the target JoltActor
*****************************************************************************/
function GlowFX()
{
	local actor JoltActor;

	JoltActor = Level.Player;

	if( JoltActor == None )
		return;

	bGlowPlayer = true;

	JoltActor.bMultiTextureOn = True;
	JoltActor.MultiTextureTwo = Texture'JemLanceForceF_a';
	JoltActor.MultiTextureOneScaleGlow = 1.0;
	JoltActor.MultiTextureTwoScaleGlow = FRand();
	JoltActor.MultiTextureOneStyle = STY_Normal;
	JoltActor.MultiTextureTwoStyle = STY_Translucent;
	JoltActor.MultiTextureTwoFatness = 150;
	JoltActor.bMultiTextureOneUnlit = true;	
	JoltActor.bMultiTextureTwoUnlit = true;	
}

/*****************************************************************************
  FUNCTION:     GlowFXOff
  DECRIPTION:   Turn the electricity effect off on the target JoltActor
*****************************************************************************/
function GlowFXOff()
{
	local actor JoltActor;

	JoltActor = Level.Player;

	if( JoltActor == None )
		return;

	bGlowPlayer = false;

	JoltActor.bMultiTextureOn = False;
	JoltActor.bMultiTextureOneUnlit = false;	
	JoltActor.bMultiTextureTwoUnlit = false;
}


/*************************************************************************************************************
  FUNCTION:     Override mover functions
*************************************************************************************************************/
function bool EncroachingOn( actor Other )
{
	// burn the victim
	local float damage;

	Bump2( Other, Other.Location, Vect(0,0,1) );	// pass it as a bad normal so we can find real hit

	return false; // for now

	if( Other != Level.Player )
		return false; // just continue - don't burn anyone but player

	damage = MinDamage + ( MaxDamage - MinDamage ) * FRand();
	Other.TakeDamage( damage, self, Other.Location, Vect(0,0,0), 'forceField' );

	BurnSpark( Other );

	return false;	 // always continue
}

/*************************************************************************************************************
  FUNCTION:     Override mover functions
*************************************************************************************************************/
function BurnSpark( Actor Other )
{
	local vector finish;
	local DS9_Spark spark;

	spark = Spawn( class'DS9_Spark', self );

	spark.bFade = True;
	spark.FadeSpeed = 0.5 + 2.0 * FRand();

	spark.StartLoc  = Other.Location;

	spark.FinishLoc = Other.Location + VRand() * 50;
	spark.FinishLoc.Z = Other.Location.Z - Other.CollisionHeight;

	spark.Amplitude = VSize( spark.StartLoc - spark.FinishLoc );

	spark.SparkColor = GetFieldColor();

	spark.StartPath = spark.FinishLoc - spark.StartLoc;
	spark.StartPath.Z += Other.CollisionHeight;
	spark.StartPath *= 5 / VSize( spark.StartPath );

	spark.FinishPath = Vect(0,0,5);

	GlowFX();
	bBurnedPlayer = true;
}

simulated function Timer()
{
}

function FindTriggerActor()
{
}

function bool HandleTriggerDoor(pawn Other)
{
}

/*************************************************************************************************************
  FUNCTION:     defaultproperties
*************************************************************************************************************/

