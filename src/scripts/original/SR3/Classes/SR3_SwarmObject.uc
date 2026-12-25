/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         SR3_SwarmObject
*
*  Author        Lee Cooper
*
*  Date          99-10-19
*
*  Portability   Platform dependent (unreal)
*
*  Description :
*		
*		See relevant SR3_XXXXXXSwarm class for list/explanation of editable parameters.
*
*********************************************************************************/

class SR3_SwarmObject expands CTVE_Sprite
	abstract;

var int	NumObjects;		// Number of objects in swarm.

var SR3_SwarmObjectSound	AttachedSound[2];

var float SwarmMotionUpdateTimeLeft;
var vector SwarmStartPos;

var vector SwarmCurrPos;
var vector SwarmCurrVel;
var vector SwarmDestPos;

var CTVE_MultiMesh updateMM;
var float  UpdateTime, WaitUpdate;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:  Copy swarm parameters from generator owner.
  REVISIONS:    99-10-28 Lee  -started-
*****************************************************************************/
function PostBeginPlay()
{
	Super.PostBeginPlay();

	SwarmStartPos = Location;
	SwarmCurrPos = SwarmStartPos;
	SwarmDestPos = SwarmStartPos;
	SwarmCurrVel = vect( 0.0, 0.0, 0.0 );

	NumObjects = SR3_SwarmGenerator(Owner).MaxGenerated;

	// Swarm curr location
	AttachedSound[0] = Spawn( class'SR3_SwarmObjectSound',self ,,);
	AttachedSound[0].SoundRadius = 15;
	AttachedSound[0].SoundVolume = 12;
	AttachedSound[0].SoundPitch = 64;

	// Swarm fly
	AttachedSound[1] = Spawn( class'SR3_SwarmObjectSound',self ,,);
	AttachedSound[1].SoundRadius = 15;
	AttachedSound[1].SoundVolume = 12;
	AttachedSound[1].SoundPitch = 64;
}

function UpdateObject()
{
	local vector Dest;
	local float SpeedSquared;
	local float AccelSquared;
	local float MaxAccelSquared;
	local float MaxSpeedSquared;

	if( MultiMesh == None )
		return;

	if( updateMM == None )
		updateMM = MultiMesh.GetFirst();

	// Initialise some variables
	MaxAccelSquared = SR3_SwarmGenerator(Owner).MaxAccel;
	MaxAccelSquared *= MaxAccelSquared;
	MaxSpeedSquared = SR3_SwarmGenerator(Owner).MaxSpeed;
	MaxSpeedSquared *= MaxSpeedSquared;

	Dest.X = FRand() - 0.5;
	Dest.Y = FRand() - 0.5;
	Dest.Z = FRand() - 0.5;
	
	Dest *= SR3_SwarmGenerator(Owner).TargetRange;
	Dest += SwarmCurrPos;

	updateMM.Acceleration = (Dest - updateMM.Location) * SR3_SwarmGenerator(Owner).Strength;

	// Clip the acceleration
	AccelSquared = VSizeSquared( updateMM.Acceleration );

	if ( AccelSquared > MaxAccelSquared )
		updateMM.Acceleration = Sqrt( MaxAccelSquared / AccelSquared ) * updateMM.Acceleration;

	// Clip the speed
	SpeedSquared = VSizeSquared( updateMM.Velocity );
	if ( SpeedSquared > MaxSpeedSquared )
		updateMM.Velocity = Sqrt( MaxSpeedSquared / SpeedSquared ) * updateMM.Velocity;

	updateMM = CTVE_MultiMesh( updateMM.Next );
}

/*****************************************************************************
  FUNCTION:     Tick
*****************************************************************************/
event Tick( float DeltaTime )
{
	local float SpeedSquared;
	local float MaxSwarmSpeed;
	local int   NumUpdated;

	// We are only supporting multimesh objects here for now.
	if ( MultiMesh == None )
		return;

	WaitUpdate += deltaTime;

	while( WaitUpdate > 0 )
	{
		UpdateObject();
		WaitUpdate -= UpdateTime;

		++NumUpdated;

		if( NumUpdated >= NumObjects )
			break;	// never update each more than once
	};

	MaxSwarmSpeed = SR3_SwarmGenerator(Owner).MaxSwarmSpeed;

	// Update sound position
	UpdateSoundPosition();

	// Update swarm motion
	SwarmMotionUpdateTimeLeft -= DeltaTime;
	if ( SwarmMotionUpdateTimeLeft < 0.0 )
	{
		UpdateSwarmPosition();
		SwarmMotionUpdateTimeLeft = 1.0;
	}

	// Do movement - not in a physics state because that controls MM's
	SwarmCurrPos += SwarmCurrVel * DeltaTime;

	SwarmCurrVel = ( SwarmDestPos - SwarmCurrPos ) * SR3_SwarmGenerator(Owner).SwarmAttraction;

	SpeedSquared = VSizeSquared( SwarmCurrVel );
	if ( SpeedSquared > MaxSwarmSpeed * MaxSwarmSpeed ) SwarmCurrVel *= Sqrt ( MaxSwarmSpeed * MaxSwarmSpeed / SpeedSquared );

	// See if we can go dormant
	if ( ShouldBeDormant() )
	{
		DeactivateEffects();
		GotoState( 'Dormant', 'Begin' );
	}	
}

function UpdateSoundPosition()
{
	local CTVE_MultiMesh MM;
	MM = MultiMesh.GetFirst();
	AttachedSound[0].SetLocation( SwarmCurrPos );
	AttachedSound[1].SetLocation( MM.Location );
}

function UpdateSwarmPosition()
{
	local float DistSquared;
	local PointRegion TestRegion;
	local vector TestPos;

		// Determine swarm motion
		
		DistSquared = VSizeSquared( Level.Player.Location - SwarmStartPos );

		// By default set destination pos to placement position
		SwarmDestPos = SwarmStartPos;

		if ( DistSquared < SR3_SwarmGenerator(Owner).MaxSwarmRoamDist * SR3_SwarmGenerator(Owner).MaxSwarmRoamDist )
		{
			// The player is within range

			// Test to see if its feet are below water
			TestPos = Level.Player.Location;
			TestPos.Z -= Level.Player.CollisionHeight;

			GetRegion( TestPos, TestRegion );
			if ( TestRegion.Zone.bWaterZone != true )
			{
				// Use main location position
				SwarmDestPos = Level.Player.Location;
			}
			else
			{
				// Test to see if its center is below water.
				TestPos = Level.Player.Location;

				GetRegion( TestPos, TestRegion );
				if ( TestRegion.Zone.bWaterZone != true )
				{
					// Use head position
					SwarmDestPos = Level.Player.Location;
					SwarmDestPos.Z += Level.Player.CollisionHeight;
				}
				else
				{
					// Test to see if its head is below water.
					TestPos = Level.Player.Location;
					TestPos.Z += Level.Player.CollisionHeight;

					GetRegion( TestPos, TestRegion );
					if ( TestRegion.Zone.bWaterZone != true )
					{
						// Use main location position
						SwarmDestPos = Level.Player.Location;
						SwarmDestPos.Z += Level.Player.CollisionHeight * 2.0;
					}
					else SwarmDestPos = SwarmStartPos;
				}
			}					
		}


}

function ActivateEffects()
{
	SetPhysics(PHYS_SwarmObject);
	DrawType = DT_Sprite;

	// Start sounds
	AttachedSound[0].Activate();
	AttachedSound[1].Activate();
}


function DeactivateEffects()
{
	// Stop stuff from moving while we're dormant
	// Main swarm will not move cos this is updated in this tick function.
	// Stop multimesh objects by changing physics state
	SetPhysics(PHYS_None);

	// Stop rendering of multimesh
	DrawType = DT_None;

	// Stop sounds
	AttachedSound[0].Deactivate();
	AttachedSound[1].Deactivate();
}


/*****************************************************************************
  STATE:     Dormant
  DESCRIPTION:
  REVISIONS:    99-11-09 Lee  -started-
*****************************************************************************/
State Dormant
{
	ignores Tick;

	function Timer()
	{

		if ( ShouldBeDormant() ) SetTimer( 2.0, False );
		else
		{
			// Start stuff back up again
			ActivateEffects();
			GotoState( '' );	// Goto none state
		}
	}

Begin:
	
	SetTimer( 2.0, False );

}


function bool ShouldBeDormant()
{
return false;	// temp trial

	if ( SR3_SwarmGenerator(Owner).ActivationDist * SR3_SwarmGenerator(Owner).ActivationDist < VSizeSquared( Level.Player.Location - SwarmCurrPos ) ) return True;

	return False;
}


/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:
  REVISIONS:    99-10-19 Lee  -started-
*****************************************************************************/
