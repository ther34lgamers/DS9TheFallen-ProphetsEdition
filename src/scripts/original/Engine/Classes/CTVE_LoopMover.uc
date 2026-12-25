/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTVE_LoopMover
*
*  Author        Michel de Messieres
*
*  Date          00-03-12
*
*********************************************************************************/
class CTVE_LoopMover expands Mover;

var( CTVE_LoopMover ) bool		bReversePath;		// if true, go back and forth, not in a circle
var( CTVE_LoopMover ) bool		bFlipOrder;			// cycle the opposite way ( no effect if bReversePath = true )
var( CTVE_LoopMover ) sound     KeyFrameSound[8];   // sound when we get to this key frame

state Looping
{
	begin:
		AmbientSound = MoveAmbientSound;

		if( KeyFrameSound[ KeyNum ] != None )
			PlaySound( KeyFrameSound[ KeyNum ], SLOT_None );


		if( bFlipOrder )
			InterpolateTo( NumKeys - 1, MoveTime );	// trigger the looping backwards
		else
			InterpolateTo( 1, MoveTime );	// trigger the looping\
}

state LoopingDormant
{
	function InterpolateEnd( actor Other )
	{
		// do nothing here	
	}

	begin:
		AmbientSound = None;
		InterpolateTo( 0, 0 );				// initiate the looping
}
	
function Trigger( actor Other, pawn EventInstigator )
{
	// turn it on
	GotoState( 'Looping' );
}

function UnTrigger( actor Other, pawn EventInstigator )
{
	// turn it off
	GotoState( 'LoopingDormant' );
}

// overrides the base mover to allow looping
function InterpolateEnd( actor Other )
{
	local byte OldKeyNum;

	OldKeyNum  = PrevKeyNum;
	PrevKeyNum = KeyNum;
	PhysAlpha  = 0;
	ClientUpdate--;

	if( KeyFrameSound[ KeyNum ] != None )
		PlaySound( KeyFrameSound[ KeyNum ], SLOT_None );

	if( bFlipOrder )	// are we going down
	{
		if( keyNum <= 0 ) // we are at bottom of loop
		{
			if( bReversePath )
			{
				bFlipOrder = false;
				InterpolateTo( KeyNum+1, MoveTime );	// return forward
			}
			else
				InterpolateTo( NumKeys-1, MoveTime );	// link back to end
		}
		else
			InterpolateTo( KeyNum-1, MoveTime );		// continue going down
	}
	else 
	{
		if( keyNum >= NumKeys - 1 ) // we are at top of loop
		{
			if( bReversePath )
			{
				bFlipOrder = true;
				InterpolateTo( KeyNum-1, MoveTime );	// return backward
			}
			else
				InterpolateTo( 0, MoveTime );	// link back to beginning
		}
		else
			InterpolateTo( KeyNum+1, MoveTime );		// continue going up
	}
}

