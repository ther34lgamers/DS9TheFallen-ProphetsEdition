/*****************************************************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         ARD_TortureMachine
*
*  Author        Michel de Messieres
*
*  Date          00-02-25
*
*  Description	 Basic Fan Implementation
*****************************************************************************************************************/

class ARD_TortureMachine expands Decoration;

/******************************************************************************************************************
					
	Note: Torture machine only hurts along it's forward direction - the side the anims play.

*******************************************************************************************************************/

/******************************************************************************************************************
  Mesh Data - This is the default mesh for the fans
******************************************************************************************************************/
#exec MESH C3DIMPORT MESH=ARD_TortureMachine C3DFILE=MODELS\TortureMachine.c3d

/******************************************************************************************************************
  Sound Data
******************************************************************************************************************/
#exec AUDIO IMPORT FILE=Sounds\ARD_TortureMachine_Drill.wav  NAME=ARD_TortureMachine_Drill	
#exec AUDIO IMPORT FILE=Sounds\ARD_TortureMachine_Saw.wav    NAME=ARD_TortureMachine_Saw	
#exec AUDIO IMPORT FILE=Sounds\ARD_TortureMachine_Clamp.wav  NAME=ARD_TortureMachine_Clamp	
#exec AUDIO IMPORT FILE=Sounds\ARD_TortureMachine_Drone.wav  NAME=ARD_TortureMachine_Drone	
	
var sound drillsnd, drone, clamp, saw;

#exec AUDIO IMPORT NAME=Audio_ArdTurretCool1 FILE=sounds\ARD_turret_srvo_rndm1.wav
#exec AUDIO IMPORT NAME=Audio_ArdTurretCool2 FILE=sounds\ARD_turret_srvo_rndm2.wav
#exec AUDIO IMPORT NAME=Audio_ArdTurretCool3 FILE=sounds\ARD_turret_srvo_rndm3.wav
#exec AUDIO IMPORT NAME=Audio_ArdTurretCool4 FILE=sounds\ARD_turret_srvo_rndm4.wav
#exec AUDIO IMPORT NAME=Audio_ArdTurretCool5 FILE=sounds\ARD_turret_srvo_rndm5.wav
#exec AUDIO IMPORT NAME=Audio_ArdTurretCool6 FILE=sounds\ARD_turret_srvo_rndm6.wav

var sound  AudioCoolServoSnippets[6];

/******************************************************************************************************************
  Editable Variables
******************************************************************************************************************/
var( ARD_TortureMachine ) int Damage;	// how much damage we inflict

/******************************************************************************************************************
  Internal Variables
******************************************************************************************************************/
var int HurtWait;
var bool bActive;
var int  LastKind;	// so we don't repeat same
var int  Repeats;	// keep a maximum of 3 repeats

/******************************************************************************************************************
  FUNCTION: On
******************************************************************************************************************/
function On()
{
	bActive = true;
	AmbientSound = Drone;
}

/******************************************************************************************************************
  FUNCTION: Off
******************************************************************************************************************/
function Off()
{
	bActive = false;
	AmbientSound = None;
}

/******************************************************************************************************************
  State Idle
******************************************************************************************************************/
auto state Idle
{
	function PickAction()
	{
		local float ran;
		ran = FRand();

		AmbientSound = Drone;

		Repeats = 0;

		if( ran < 0.33 && LastKind != 1 )
			GotoState( 'DrillUp' );
		else if( ran < 0.66 && LastKind != 2 )
			GotoState( 'ClawUp' );
		else if( LastKind != 3 )
			GotoState( 'BladeUp' );
		else if( LastKind != 1 )
			GotoState( 'DrillUp' );
		else
			GotoState( 'ClawUp' );
			
	}

	begin:
		if( !bActive )
		{
			Sleep( 1.0 );
			Goto( 'begin' );
		}
		else if( VSize( Level.Player.Location - Location ) > 500 )
		{
			AmbientSound = None;
			Sleep( 2.0 );
			Goto( 'begin' );
		}
		else
			PickAction();
}

/******************************************************************************************************************
  State DrillUp
******************************************************************************************************************/
state DrillUp
{
	begin:
		LastKind = 1;
		ServoSound();
		PlayAnim( 'DrillUp' );
		FinishAnim();
		GotoState( 'DrillIdle' );
}

/******************************************************************************************************************
  State DrillIdle
******************************************************************************************************************/
state DrillIdle
{
	function Tick( float deltaTime )
	{
		Global.Tick( deltaTime );
		HurtPlayer( 'Drill' );
	}

	begin:
		++Repeats;
		PlayAnim( 'DrillIdle' );
		Sleep( 0.35 );
		PlayDrillSound();
		FinishAnim();
		if( FRand() < 0.35 || !bActive || Repeats > 2 )
			GotoState( 'DrillDown' );
		else
			Goto( 'begin' );
}

/******************************************************************************************************************
  State DrillDown
******************************************************************************************************************/
state DrillDown
{
	begin:
		ServoSound();
		PlayAnim( 'DrillDown' );
		FinishAnim();
		GotoState( 'Idle' );
}

/******************************************************************************************************************
  State ClawUp
******************************************************************************************************************/
state ClawUp
{
	begin:
		LastKind = 2;
		ServoSound();
		PlayAnim( 'ClawUp' );
		Sleep( 1.0 );
		PlayClawSound();
		FinishAnim();
		GotoState( 'ClawIdle' );
}

/******************************************************************************************************************
  State ClawIdle
******************************************************************************************************************/
state ClawIdle
{
	function Tick( float deltaTime )
	{
		Global.Tick( deltaTime );
		HurtPlayer( 'Claw' );
	}

	begin:
		++Repeats;
		PlayAnim( 'ClawIdle' );
		Sleep( 0.27 );
		PlayClawSound();
		Sleep( 0.42 );
		PlayClawSound();		
		Sleep( 0.31 );
		PlayClawSound();
		Sleep( 0.51 );
		PlayClawSound();
		FinishAnim();
		if( FRand() < 0.35 || !bActive || Repeats > 2 )
			GotoState( 'ClawDown' );
		else
			Goto( 'begin' );
}

/******************************************************************************************************************
  State ClawDown
******************************************************************************************************************/
state ClawDown
{
	begin:
		ServoSound();
		PlayAnim( 'ClawDown' );
		FinishAnim();
		GotoState( 'Idle' );
}

/******************************************************************************************************************
  State BladeUp
******************************************************************************************************************/
state BladeUp
{
	begin:
		LastKind = 3;
		ServoSound();
		PlayAnim( 'BladeUp' );
		FinishAnim();
		GotoState( 'BladeIdle' );
}

/******************************************************************************************************************
  State BladeIdle
******************************************************************************************************************/
state BladeIdle
{
	function Tick( float deltaTime )
	{
		Global.Tick( deltaTime );
		HurtPlayer( 'Blade' );
	}

	begin:
		++Repeats;
		PlaySawSound();
		PlayAnim( 'BladeIdle' );
		FinishAnim();
		if( FRand() < 0.35 || !bActive || Repeats > 2 )
			GotoState( 'BladeDown' );
		else
			Goto( 'begin' );
}

/******************************************************************************************************************
  State BladeDown
******************************************************************************************************************/
state BladeDown
{
	begin:
		ServoSound();
		PlayAnim( 'BladeDown' );
		FinishAnim();
		GotoState( 'Idle' );
}

/******************************************************************************************************************
  FUNCTION: PlayDrillSound
******************************************************************************************************************/
function PlayDrillSound()
{
	PlaySound( drillsnd, Slot_None, 1.0, false,  , 0.5 + FRand() / 10 );
}

/******************************************************************************************************************
  FUNCTION: PlayClawSound
******************************************************************************************************************/
function PlayClawSound()
{
	PlaySound( clamp, Slot_None, 1.0, false,  , 0.97 + FRand() * 0.06 );
}

/******************************************************************************************************************
  FUNCTION: PlaySawSound
******************************************************************************************************************/
function PlaySawSound()
{
	PlaySound( saw, Slot_None, 1.0, false,  , 0.97 + FRand() * 0.06 );
}

/******************************************************************************************************************
  FUNCTION: HurtPlayer
******************************************************************************************************************/
function HurtPlayer( name AttachPointName )
{
	local vector v, diff;
	local rotator r;

	++HurtWait;

	if( HurtWait > 3 )
		HurtWait = 0;
	else
		return;

	C3DGetAttachPtCoords( AttachPointName, v, r );

	v.z -= 60; // bug in animed

	diff = v - Level.Player.Location;

	if( diff.Z <   Level.Player.CollisionHeight )
	if( diff.Z > - Level.Player.CollisionHeight )
	{
		diff.Z = 0;
		if( VSize( diff ) < Level.Player.CollisionRadius )
		{	
			Level.Player.TakeDamage( damage, None, v, Vect(0,0,0), 'bitten' );
		}
	}
}

/******************************************************************************************************************
  FUNCTION: ServoSound
******************************************************************************************************************/
function ServoSound()
{
	PlaySound(AudioCoolServoSnippets[Rand(6)], SLOT_None, 0.6, false, 400 , 1.2 );
}

/******************************************************************************************************************
  FUNCTION: Tick
******************************************************************************************************************/
function Tick( float deltaTime )
{
	if( bActive )
	{
		DesiredRotation = Rotator( Level.Player.Location - Location );
		DesiredRotation.Pitch = 0;
		DesiredRotation.Roll  = 0;

		if( VSize( Level.Player.Location - Location ) < 150 )
			CheckPlayerBump();
	}
	else
		DesiredRotation = Rotation;
}

/******************************************************************************************************************
  FUNCTION: CheckPlayerBump
******************************************************************************************************************/
function CheckPlayerBump()
{
	CheckBump( Location + Vector( Rotation ) * 40  );
	CheckBump( Location + Vector( Rotation ) * 80 );
}

function CheckBump( vector v )
{
	local vector m;
	local float mag;

	v.Z += 68;	// about waist height of player

	if( VSize( v - Level.Player.Location ) < 40 )
	{
		m = Level.Player.Location - Location;
		
		mag = VSize( m );
		if( mag <= 0 )
		{
			m += v; // off 0
			mag = 1;
		}

		m /= mag;

		Level.Player.TakeDamage( 1, self, v, m * 1000, 'torturemachine' ); 
	}
}

