/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class		CTVE_SplineAnim
*
*  Author		Gary Priest
*
*  Date			00-09-13
*
*  Portability	Platform dependent (unreal)
*
*  Description	Spline Segment + Animation of move actor
*
*********************************************************************************/

class CTVE_SplineAnim expands CTVE_Spline;

enum EMoveDir
{
	MVD_Stop,
	MVD_Forward,
	MVD_Back,
	MVD_Left,
	MVD_Right,
};

//-----------------------------------
// USAGE - EDITOR VARIABLES
//-----------------------------------

var() struct MoveAnim
{
	var()	name		Animation;					// Animation sequence to play
	var()	EMoveDir	Direction;					// Which anim group to play the animation upon
	var()	float		StartSpeed;					// Lower speed threshold to start playing this animation
	var()	float		CruisingSpeed;				// Speed at which animation plays at normal rate	
	var()	float		Probability;				// The probability of this anim playing (0 = never, 0.5 = 50%, 1 = always)
}MoveAnims[16];

//-----------------------------------
// PRIVATE, INTERNAL VARIABLES
//-----------------------------------

var int		CurrentAnimIndex;
var float	CurrentAnimStopTime;

//-----------------------
State() Active
//-----------------------
{
	function Tick( float DeltaTime )
	{
		local vector	OldPos, RelDir;
		local float		Rate, StartFrame;
		local EMoveDir	NewMoveDir;
		local int		i, NewMoveIndex;

		if ( MoveActor != None )
			OldPos = MoveActor.Location;
		Super.Tick( DeltaTime );

		if ( MoveActor != None && ( MoveActor.AnimCommander == None || MoveActor.AnimCommander.GetAnimationGroup() > 0 ) )
		{
			// Determine the new move direction
			if ( TimeSpeed > 1.0 )
			{
				RelDir = Normal(MoveActor.Location-OldPos) << MoveActor.Rotation;
				if ( RelDir.X > 0.2 )
					NewMoveDir = MVD_Forward;
				else if ( RelDir.X < -0.2 )
					NewMoveDir = MVD_Back;
				else if ( RelDir.Y < 0.0 )
					NewMoveDir = MVD_Left;
				else
					NewMoveDir = MVD_Right;
			}

			// Find a move anim that matches the direction and speed criteria
			for ( i = 0; i < 16; i++ )
			{
				if ( MoveAnims[i].Animation == '' )
					break;
				if ( TimeSpeed >= MoveAnims[i].StartSpeed && MoveAnims[i].Direction == NewMoveDir && FRand() < MoveAnims[i].Probability )
					NewMoveIndex = i;
			}

			// Update the animation rate to suit
			if ( MoveAnims[NewMoveIndex].CruisingSpeed > 0 )
				Rate = fmax( 0.3, fmin( 1.6, TimeSpeed / MoveAnims[NewMoveIndex].CruisingSpeed ) );
			else
				Rate = 1.0;

//			log("CAI: " $CurrentAnimIndex $" NMI: " $NewMoveIndex $" NMD: " $NewMoveDir );

			// Check to see whether we're still playing the correct animation
			if ( CurrentAnimIndex < 0 ||
				 MoveAnims[CurrentAnimIndex].Direction != NewMoveDir ||
				 MoveAnims[CurrentAnimIndex].StartSpeed != MoveAnims[NewMoveIndex].StartSpeed ||
				 ( CurrentAnimIndex != NewMoveIndex && Level.TimeSeconds > CurrentAnimStopTime ) )
			{
				// If we're changin from a walk to a run or vice versa, kludge the animframe to make a better transition
				if ( (MoveActor.GetAnimGroup(MoveActor.AnimSequence) == 'running' && MoveActor.GetAnimGroup(MoveAnims[NewMoveIndex].Animation) == 'walking') ||
					 (MoveActor.GetAnimGroup(MoveActor.AnimSequence) == 'walking' && MoveActor.GetAnimGroup(MoveAnims[NewMoveIndex].Animation) == 'running') )
				{
					StartFrame = MoveActor.AnimFrame + 0.6;
					if ( StartFrame > 1.0 )
						StartFrame -= 1.0;
				}
				MoveActor.LoopAnim( MoveAnims[NewMoveIndex].Animation, Rate, 0.1 );
				if ( StartFrame > 0.0 )
					MoveActor.TweenAnimFrame = StartFrame;
				CurrentAnimIndex = NewMoveIndex;
				CurrentAnimStopTime = Level.TimeSeconds + MoveActor.GetAnimDuration( MoveAnims[NewMoveIndex].Animation );
			}
			else
				MoveActor.AnimRate = Rate;

			// If we continue to play the same animation update the stop time
			if ( Level.TimeSeconds > CurrentAnimStopTime )
				CurrentAnimStopTime = Level.TimeSeconds + MoveActor.GetAnimDuration( MoveActor.AnimSequence );
				
//			log( Level.TimeSeconds $" - CST: " $CurrentAnimStopTime $"  Anim: " $MoveActor.AnimSequence $"  FRM: " $MoveActor.AnimFrame $"  TS: " $TimeSpeed $"  R: " $Rate $" CS: " $MoveAnims[NewMoveIndex].CruisingSpeed );
		}
	}

	function EndState()
	{
		if ( MoveActor != None && ( MoveActor.AnimCommander == None || MoveActor.AnimCommander.GetAnimationGroup() > 0 ) )
			if ( MoveActor.AnimSequence != MoveAnims[0].Animation )
				MoveActor.LoopAnim( MoveAnims[0].Animation, 1.0, 0.1 );
		Super.EndState();
	}
}

//-----------------------

defaultproperties
{
      CurrentAnimIndex=-1
      MoveAnims(0)=(Animation=Idle1,Direction=0,StartSpeed=0.000000,CruisingSpeed=0.000000,Probability=1.000000)
      MoveAnims(1)=(Animation=IdleLookL,Direction=0,StartSpeed=0.000000,CruisingSpeed=0.000000,Probability=0.100000)
      MoveAnims(2)=(Animation=walkf,Direction=1,StartSpeed=4.000000,CruisingSpeed=120.000000,Probability=1.000000)
      MoveAnims(3)=(Animation=walkb,Direction=2,StartSpeed=4.000000,CruisingSpeed=120.000000,Probability=1.000000)
      MoveAnims(4)=(Animation=walkl,Direction=3,StartSpeed=4.000000,CruisingSpeed=50.000000,Probability=1.000000)
      MoveAnims(5)=(Animation=walkr,Direction=4,StartSpeed=4.000000,CruisingSpeed=50.000000,Probability=1.000000)
      MoveAnims(6)=(Animation=runf,Direction=1,StartSpeed=170.000000,CruisingSpeed=340.000000,Probability=1.000000)
      MoveAnims(7)=(Animation=runb,Direction=2,StartSpeed=170.000000,CruisingSpeed=300.000000,Probability=1.000000)
      MoveAnims(8)=(Animation=runl,Direction=3,StartSpeed=170.000000,CruisingSpeed=280.000000,Probability=1.000000)
      MoveAnims(9)=(Animation=runr,Direction=4,StartSpeed=170.000000,CruisingSpeed=280.000000,Probability=1.000000)
}
