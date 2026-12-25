/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class		CTVE_Spline
*
*  Author		Gary Priest
*
*  Date			00-02-13
*
*  Portability	Platform dependent (unreal)
*
*  Description	Spline Segment
*
*********************************************************************************/

class CTVE_Spline expands actor
	native;

#exec TEXTURE IMPORT NAME=CTVE_HeadSplineIcon FILE=Textures\CTVE_SplineNodeStart.pcx mips=off flags=2
#exec TEXTURE IMPORT NAME=CTVE_TailSplineIcon FILE=Textures\CTVE_SplineNode.pcx mips=off flags=2

//-----------------------------------
// USAGE - EDITOR VARIABLES
//-----------------------------------

//Editable
var() float  Pause;				// Time (seconds) to pause when reaching this segment (default = 0 seconds).
var() float  Speed;				// Units MOVED per second along this segment (default = 50 units, 0 = Instant).
var() float  ExtraDuration;		// EXTRA time to take transitioning between this segment and next (default = 0). Used primarily when rotating only (distance is zero between directors)
var() bool   bManualTangent;	// Manually adjust the spline tangent in the editor? (off by default)
var() bool   bSmoothRotate;		// Smooth out rotation changes (off by default, only use if you have to)
var() bool   bSmoothSpeed;		// Smooth out speed changes from this segment to next (on by default)
var() bool   bSmoothMove;		// Smooth out location changes (off by default)
var() float	 RollDegrees;		// How much to ROLL the rotation at this spline segment, in degrees (only yaw and pitch are handled by focus variables)
var() bool	 bIsUnTriggered;	// Whether this spline is STOPPED by an UnTrigger event (default = false)
var() bool	 bShowPaths;		// Whether to draw paths in the editor
var() byte	 SmoothRotateSpeed; // How fast to smooth rotate (lower values = greater latency)
var() byte	 SmoothMoveSpeed;	// How fast to smooth move (lower values = greater latency)
var() rotator LocalRotation;	// Rotation to apply to object being moved to line up facing forwards down spline
var() bool	 bIgnoreDialogueEngine; // Don't let the dialogue engine take over control

var() enum EInterpolation		// Type of interpolation between Spline segments
{
	INT_Spline,					// Move in a smooth curve between segments (default)
	INT_Linear					// Move in a direct line between segments
} Interpolation;

var() enum EFocus				// How to orientate the camera
{
	FOC_Spline,					// Focus down spline (default)
	FOC_Direction,				// Focus down segment actor rotation (set using directional arrow of director actors)
	FOC_Actor,					// Focus on an actor (used in conjunction with FocusOffset)
	FOC_World,					// Focus on a world coordinate (used in conjunction with FocusOffset)
	FOC_Orient,					// Focus along a set world orientation (used in conjunction with FocusOffset)
	FOC_ActorFollow,			// Actually move with the actor (don't move with time down spline, time still ticks though)
} Focus;

var(CTVE_Spline_Focus) vector	FocusOffset;	// Vector offset for camera focal point (world coord, offset from actor location or world orientation)
var(CTVE_Spline_Focus) name		FocusActorTag;	// Name of actor to focus on (Tag)
var(CTVE_Spline_Focus) vector	FocusFollowOffset;	// Offset to maintain from actor when using FOC_ActorFollow
var(CTVE_Spline_Focus) bool		bFocusFollowLocal;	// Whether offset is world space or local space relative to follow actor ( when using FOC_ActorFollow )

var(CTVE_Spline_Move) name		MoveActorTag;		// The actor you wish to attach to the spline and let the spline move
var(CTVE_Spline_Move) bool		bLockToFloor;		// The move actor trys to lock to the floor surface
var(CTVE_Spline_Move) bool		bPutBackWhenDone;	// The move actor gets put back to where he was originally when done
var(CTVE_Spline_Move) bool		bCollideWithOthers;	// The move actor bumps into actors

//-----------------------------------
// PRIVATE, INTERNAL VARIABLES
//-----------------------------------

var(debug)	bool			bHeadOfChain;	// Whether this is the first in the chain
var(debug)  CTVE_Spline		Prev;			// Previous spline actor in sequence
var(debug)  CTVE_Spline		Next;			// Next spline actor in sequence
var(debug)  vector			Tangent;		// Spline tangent
var(debug)  actor			TangentActor;	// Tangent actor used in editor
var(debug)  float			Length;			// Length of spline to next segment
var(debug)	float			Duration;		// Exact duration of this spline segment
var(debug)	float			AveSpeed;		// Average speed of travel along this spline segment
var(debug)	float			TimeLine;		// Actual time at this segment
var(debug)	float			MaxTime;		// Time at the very end of entire spline (valid only in head)
var(debug)  CTVE_Commander	Commander;		// First commander attached to this segment
var(debug)  actor			FocalActor;		// Actor to focus on
var(debug)	actor			MoveActor;		// Actor to move
var(debug)  Texture			HeadTexture;	// Texture used to signify the head of a chain
var(debug)  Texture			TailTexture;	// Texture used to signify tail segments of chain
var(debug)	float			TailScale;		// Draw scale of tail texture

var(debug)  float			Time;			// Current time position along spline (Used in head of chain director)
var(debug)	Vector			TimePos;		// Current position on the spline relative to splines Time
var(debug)	Rotator			TimeRot;		// Current rotation on the spline relative to splines Time
var(debug)	float			TimeAlpha;		// Current Alpha time between current spline and next
var(debug)	float			TimeSpeed;		// Current Speed at this particular point on spline
var(debug)	CTVE_Spline		TimeSpline;		// Current spline actor along spline

var(Debug)	vector			OriginalMovePos;// Original position of moved actor
var(Debug)	rotator			OriginalMoveRot;// Original rotation of moved actor
var(Debug)	bool			bOldCollideWorld;
var(Debug)	bool			bOldCollideActors;
var(Debug)	bool			bOldBlockActors;
var(Debug)	bool			bOldBlockPlayers;

var			float			OriginalPrePivotZ;	// Smooth stepping 
var			float			PivotOffset;		// Smooth stepping 
var			int				TriggerID;

//-----------------------------------

native(833) final function GetSplineData( float NewTime, out float TimeAlpha, out CTVE_Spline TimeSpline, out vector TimePos, out rotator TimeRot );

//-----------------------
function PostBeginPlay()
//-----------------------
{
	// Find actor to move or focus on, before game even starts (save speed later on, but actors may not exist yet)
	MoveActor = None;
	FocalActor = None;
	FindActorToMove();

	// Adjust texture depending on position in chain
	if ( bHeadOfChain )
	{
		Texture=HeadTexture;
		DrawScale=TailScale*1.4;
	}
	else
	{
		Texture=TailTexture;
		DrawScale=TailScale;
	}
}

//-----------------------
function bool FindActorToMove()
//-----------------------
{
	// Find the move actor
	if ( MoveActor == None && MoveActorTag != '' )
		foreach AllActors(class 'Actor', MoveActor, MoveActorTag )
		{
			MoveActor.bMovable = true;
			return true;
		}

	return false;
}

//-----------------------
function FreezeMoveActor()
//-----------------------
{
	local actor OldMoveCommander;

	if ( MoveActor.bStatic )
		broadcastmessage("SPLINE ERROR: 'MoveActor' has 'bStatic' set to true, it cannot be moved! - " $MoveActor ); 

	OldMoveCommander = MoveActor.MoveCommander;
	if ( (Level.UnHideFlag&256)!=0 )
		log(self $" - FREEZING MOVEACTOR - " $MoveActor );
	MoveActor.GotoState('Frozen');
	MoveActor.MoveCommander = self;

	if ( OldMoveCommander != None )
		OldMoveCommander.UnTrigger( self, None );

	if ( !bCollideWithOthers )
	{
		if ( (Level.UnHideFlag&256)!=0 )
			log(self $" - SET COLLISION OFF - " $MoveActor );
		bOldCollideWorld = MoveActor.bCollideWorld;
		bOldCollideActors = MoveActor.bCollideActors;
		bOldBlockActors = MoveActor.bBlockActors;
		bOldBlockPlayers = MoveActor.bBlockPlayers;
		MoveActor.SetPhysics(PHYS_None);
		MoveActor.SetCollision( false, false, false );
		MoveActor.bCollideWorld = false;
	}

	if ( bPutBackWhenDone )
	{
		OriginalMovePos = MoveActor.Location;
		OriginalMoveRot = MoveActor.Rotation;
	}

	OriginalPrePivotZ = MoveActor.PrePivot.Z;
}

//-----------------------
function UnFreezeMoveActor()
//-----------------------
{
	if ( !bCollideWithOthers )
	{
		if ( (Level.UnHideFlag&256)!=0 )
			log(self $" - SET COLLISION ON - " $MoveActor );
		MoveActor.SetCollision( bOldCollideActors, bOldBlockActors, bOldBlockPlayers );
		MoveActor.bCollideWorld = bOldCollideWorld;
	}

	if ( MoveActor.MoveCommander == self )
		MoveActor.MoveCommander = None;
	if ( MoveActor.MoveCommander == None && MoveActor.AnimCommander == None )
	{
		if( MoveActor.PreferredExitFrozenState != '' )
			MoveActor.GotoState(MoveActor.PreferredExitFrozenState);
		else
			MoveActor.GotoState('Auto');

		if ( (Level.UnHideFlag&256)!=0 )
			log(self $" - UNFREEZING MOVEACTOR - " $MoveActor );
	}

	if ( bPutBackWhenDone )
	{
		MoveActor.SetLocation( OriginalMovePos );
		MoveActor.SetRotation( OriginalMoveRot );
	}

	MoveActor.PrePivot.Z = OriginalPrePivotZ;
	MoveActor.Velocity = vect(0,0,0);
}

//-----------------------
auto State() Idle
//-----------------------
{
	ignores Tick;

	function Trigger( actor Other, pawn EventInstigator )
	{
		local CTVE_Spline Head;

		// Find the head of the chain (in case tail actors were tagged with the trigger event)
		Head = self;
		while( !Head.bHeadOfChain )
			Head=Head.Prev;
		// If the head is not idling, abort.
		if ( !Head.IsInState('Idle') )
			return;

		// Find actor to move (if it was not found before)
		Head.FindActorToMove();

		Head.GotoState('Active');
	}

	function EndState()
	{
		Time=0.0;
	}
}

//-----------------------
State() Active
//-----------------------
{
	function BeginState()
	{
		if ( (Level.UnHideFlag&256)!=0 )
			log(self $" - SPLINE BEGINNING");

		// If we're moving an actor, freeze him
		if ( MoveActor != None )
			FreezeMoveActor();
		// Refresh spline position and location
		GetSplineData( Time, TimeAlpha, TimeSpline, TimePos, TimeRot );
	}

	function CheckFirst( CTVE_Commander C, bool bTrigger, out CTVE_Commander First, out float FirstTime, out int bStopOrStart )
	{
		if ( C.TriggerID == TriggerID || C.TriggerID == (TriggerID-1) )
			return;
		if ( bTrigger )
		{
			if ( C.StartTime >= FirstTime )
				return;
			FirstTime = C.StartTime;
			bStopOrStart = 1;
		}
		else
		{
			if ( C.StopTime >= FirstTime )
				return;
			FirstTime = C.StopTime;
			bStopOrStart = 0;
		}
		First = C;
	}

	function Tick( float DeltaTime )
	{
		local actor A;
		local CTVE_Commander C, First;
		local bool bLooped;
		local int  bStopOrStart;
		local float NewTime, FirstTime;
		local vector NewPos, OldPos, HitLocation, HitNormal, Offset;
		local rotator NewRot, OldRot;

		// Don't tick if no time has elapsed, or the level has not begun yet
		if ( DeltaTime == 0 || !Level.bBegunPlay )
			return;

		// Freeze if dialogue engine's running a cut-scene
		if ( Level.Talker != None && !bIgnoreDialogueEngine && Level.CurrentLineType == 'CIN' )
			return;

		// TODO: Must be removed for RELEASE
		if ( Level.Player.bCheatConsole && self.IsA('CTVE_Director') && IsKeyDown(EInputKey.IK_Ctrl) && IsKeyDown(EInputKey.IK_Alt) )
		{
			DeltaTime = 0.0;
			NewTime = FClamp( Time + Level.Player.SmoothMouseX * 0.0001, 0.0, MaxTime );
//			BroadCastMessage("Time: " $NewTime );
		}
		else
			NewTime = Time + DeltaTime;

		// Check for overrun, loop if necessary
		if ( NewTime >= MaxTime )
		{
			if ( Prev != None )
			{
				bLooped = true;
				NewTime -= MaxTime;
			}
			else
				NewTime = MaxTime;
		}

		// Send commander events
		TriggerID++;
//		log(self $" - TriggerID: " $TriggerID );
		while( true )
		{
			C = Commander;
			FirstTime = 9999999;
			First = None;
			while( C != None )
			{
//				log("Checking commanders: " $C $"  T: " $Time $" NT: " $NewTime $" MT: " $MaxTime $" CS: " $C.StartTime $"  ID: " $C.TriggerID );
				if ( bLooped )
				{
					if ( (C.StartTime >= Time && C.StartTime <= MaxTime) || (C.StartTime >= 0.0 && C.StartTime < NewTime) )
						CheckFirst( C, true, First, FirstTime, bStopOrStart );
					if ( C.StopTime > 0.0 && !C.bOnlyStopWhenSplineEnds &&(C.StopTime >= Time && C.StopTime <= MaxTime) || (C.StopTime >= 0.0 && C.StopTime < NewTime) )
						CheckFirst( C, false, First, FirstTime, bStopOrStart );
				}
				else
				{
					if ( C.StartTime >= Time && ((C.StartTime < NewTime)||(NewTime == MaxTime)/*||(NewTime==0&&C.StartTime==0)*/) )
						CheckFirst( C, true, First, FirstTime, bStopOrStart );
					if ( C.StopTime > 0.0 && !C.bOnlyStopWhenSplineEnds && C.StopTime >= Time && ((C.StopTime < NewTime)||(NewTime == MaxTime)) )
						CheckFirst( C, false, First, FirstTime, bStopOrStart );
				}
				C = C.Commander;
			}
//			log("First: " $First );
			if ( First == None )
				break;
			First.TriggerID = TriggerID;
			if ( bStopOrStart == 1 )
			{
				if ( (Level.UnHideFlag&256)!=0 )
					log(self $" - SPLINE TRIGGER - OldTime:" $Time $"  NewTime:" $NewTime $"   MaxTime:" $MaxTime $"   Commander:" $First $"   StartTime:" $First.StartTime );
				First.Trigger( Self, None );
			}
			else
			{
				if ( (Level.UnHideFlag&256)!=0 )
					log(self $" - SPLINE UNTRIGGER - OldTime:" $Time $"  NewTime:" $NewTime $"   MaxTime:" $MaxTime $"   Commander:" $First $"   StopTime:" $First.StopTime );
				First.UnTrigger( Self, None );
			}
			if ( !IsInState('Active') )
				return;
		}

		// Get new location and rotation
		OldPos = TimePos;
		OldRot = TimeRot;
		GetSplineData( NewTime, TimeAlpha, TimeSpline, TimePos, TimeRot );

		// Calculate speed per sec
		TimeSpeed = VSize(OldPos-TimePos)/DeltaTime;

		// If we have a move actor set, move it
		if ( MoveActor != None )
		{
			// Set position & rotation (with smoothing if required)
			if ( TimeSpline.bSmoothMove )
				TimePos = OldPos + ((TimePos-OldPos)*FClamp( DeltaTime * SmoothMoveSpeed, 0.0, 1.0 ));

			NewPos = TimePos;
			// Try to find floor?
			if ( TimeSpline.bLockToFloor )
			{
				A = Trace( HitLocation, HitNormal, NewPos + vect(0,0,-200), NewPos, false, vect(5,5,1) );
				if ( A != None )
				{
					MoveActor.SetBase(A);
					NewPos = HitLocation;
					NewPos.Z += MoveActor.CollisionHeight+1.0;
					// Smooth steps
					if ( MoveActor.IsA('CTVE_PlayerPawn') )
					{
						CTVE_PlayerPawn(MoveActor).PivotOffset.Z += (MoveActor.Location.Z-NewPos.Z);
						CTVE_PlayerPawn(MoveActor).LocationOffset.Z += (MoveActor.Location.Z-NewPos.Z);
					}
					PivotOffset += (MoveActor.Location.Z-NewPos.Z);
				}
			}

			// Smooth steps
			if ( PivotOffset != 0.0 )
			{
				PivotOffset -= (PivotOffset * fmin(1.0,DeltaTime*10.0));
//				if ( !MoveActor.IsA('CTVE_PlayerPawn') )
					MoveActor.PrePivot.Z = OriginalPrePivotZ + PivotOffset;
				// Adjust camera rotation if looking at actor
				if ( (Focus == FOC_ActorFollow || Focus == FOC_Actor) && FocalActor != None )
				{
					Offset = FocusOffset >> FocalActor.Rotation;
					TimeRot = rotator((FocalActor.Location+Offset+FocalActor.PrePivot)-TimePos);
				}
			}

			// Move with collision or force move
			if ( bCollideWithOthers || MoveActor.StandingCount > 0 )
				MoveActor.Move( NewPos-MoveActor.Location );
			else
				MoveActor.SetLocation( NewPos );

			// Set rotation. Zero pitch if locking to floor
			if ( TimeSpline.bSmoothRotate )
				TimeRot = InterpolateRotation( OldRot, TimeRot, FClamp( DeltaTime * SmoothRotateSpeed, 0.0, 1.0 ) );
			NewRot = TimeRot;
			if ( TimeSpline.bLockToFloor )
				NewRot.Pitch = 0;
			MoveActor.SetRotation( NewRot );

//			log("T: " $NewTime $"   Pos:" $NewPos $"   Loc:" $MoveActor.Location $"   Hit:" $HitLocation $"   Name:" $MoveActor );
		}

		// Stop if reached the end
		if ( NewTime >= MaxTime && DeltaTime != 0.0 && !bIsUnTriggered && TriggerID > 2 )
			GotoState('Idle');
		else
			Time = fmin( NewTime, MaxTime );

//		log("Spline Ticking: " $self $"   T: " $Time $"  DT: " $DeltaTime);
	}

	function UnTrigger( actor Other, pawn EventInstigator )
	{
		if ( bIsUnTriggered || (Other != None && (Other.IsA('CTVE_Spline') || Other.IsA('CTVE_Commander'))) )
			GotoState('Idle');
	}

	function EndState()
	{
		local CTVE_Commander C, N;

		if ( (Level.UnHideFlag&256)!=0 )
			log(self $" - SPLINE ENDING");

		if ( MoveActor != None )
			UnFreezeMoveActor();

		// Send "UnTrigger" event to any attached commander who wants it
		C = Commander;
		while ( C != None )
		{
			N = Commander.Next;
			while( N != None )
			{
				if ( N.bOnlyStopWhenSplineEnds )
					N.UnTrigger( self, None );
				N = N.Next;
			}
			if ( C.bOnlyStopWhenSplineEnds )
				C.UnTrigger( self, None );
			C = C.Commander;
		}
	}
}

//-----------------------

defaultproperties
{
      Speed=50.000000
      bSmoothRotate=True
      bSmoothSpeed=True
      bShowPaths=True
      SmoothRotateSpeed=6
      SmoothMoveSpeed=6
      bIgnoreDialogueEngine=True
      Focus=1
      bHeadOfChain=True
      HeadTexture=Texture'Engine.CTVE_HeadSplineIcon'
      TailTexture=Texture'Engine.CTVE_TailSplineIcon'
      TailScale=1.000000
      TriggerID=1
      bHidden=True
      bDirectional=True
      Style=2
      Texture=Texture'Engine.CTVE_HeadSplineIcon'
      bMustNotShutDown=True
}
