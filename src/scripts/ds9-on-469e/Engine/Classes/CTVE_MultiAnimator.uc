/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class		CTVE_MultiAnimator
*
*  Author		Gary Priest
*
*  Date			00-02-13
*
*  Portability	Platform dependent (unreal)
*
*  Description	Animates an actor, multiple animations
*
*********************************************************************************/

class CTVE_MultiAnimator expands CTVE_Animator;

// NOTES:
// This animation commander animates actors (can animate multiple actors)
// Set the 'Event' variable to indicate which actors to animate.
// Triggers the next commander when done animating (latent)

//-----------------------------------
// USAGE - EDITOR VARIABLES
//-----------------------------------

var() int NumTimesToPlay;						// The number of times to play this whole sequence before stopping

var() struct MultiAnim
{
	var()	name	Animation;					// Animation sequence to play
	var()	int		LoopsToPlay;				// How many loops to play (0 = infinite, default 1)
	var()	float	SecondsToPlay;				// How many seconds to play (works in combination with LoopsToPlay)
	var()	float	AnimationRate;				// Speed to play the animation (default 1.0) 
	var()	float	TweenRate;					// Rate to tween between animations in seconds (default 0.1)
	var()	bool	bDivideRateBySplineSpeed;	// Divide the animation rate by spline movement speed (ie. slow down as spline speed slows)
	var()	EAnimGroup AnimationGroup;			// Which anim group to play the animation upon
}MultiAnims[10];

var() sound AccompanyingSounds[10];

//-----------------------------------
// PRIVATE, INTERNAL VARIABLES
//-----------------------------------

//Internal
var int AnimIndex;
var int NumTimesPlayed;

// Check to see if we're done animating
//-----------------------------------
function bool CheckForMultiDone()
//-----------------------------------
{
	if ( MultiAnims[AnimIndex].LoopsToPlay > 0 && LoopsPlayed >= MultiAnims[AnimIndex].LoopsToPlay && SecondsPlayed >= MultiAnims[AnimIndex].SecondsToPlay )
	{
		SecondsPlayed = 0.0;
		LoopsPlayed = 0;
		AnimIndex++;
		if ( AnimIndex >= 10 || MultiAnims[AnimIndex].Animation == '' )
		{
			NumTimesPlayed++;
			if ( NumTimesToPlay == 0 || NumTimesPlayed < NumTimesToPlay )
			{
				AnimIndex=0;
				return true;
			}
			UnTrigger( self, None);
		}
		else
			return true;
	}
	return false;
}

//-----------------------------------
function ProxyTick( actor A, float DeltaTime )
//-----------------------------------
{
	if ( A != Controller )
		return;

	// May need to adjust animation playback speed to suit speed of spline
	if ( MultiAnims[AnimIndex].bDivideRateBySplineSpeed && SpeedSpline != None )
		A.AnimRate = SpeedSpline.TimeSpeed / MultiAnims[AnimIndex].AnimationRate;

//	log("Animrate: " $A $"    " $A.AnimSequence $"   " $A.AnimFrame $"   "  $A.AnimRate);

	SecondsPlayed+=DeltaTime;
	if ( CheckForMultiDone() )
		ProxyAnimEnd(A);
}

// Called by animating actor on receiving an AnimEnd event
//-----------------------------------
function ProxyAnimEnd( actor A )
//-----------------------------------
{
	// Return if receiving "tween done" event
	if ( A != Controller || A.AnimFrame < 0.0 )
		return;

	LoopsPlayed++;
	CheckForMultiDone();

	if ( bActive && MultiAnims[AnimIndex].Animation != '' && A.AnimCommander == self )
		StartAnim( A, TweenRate );

//	log("Anim: " $LoopsPlayed $"   " $A);
}

//-----------------------------------
function ProxyC3DAnimEnd( actor A, name AnimGroup )
//-----------------------------------
{
	// Return if not controller
	if ( A != Controller )
		return;

	LoopsPlayed++;
	CheckForDone();

	if ( bActive )
	{
		if ( Animation != '' && A.AnimCommander == self )
			StartAnim( A, TweenRate );
	}
	else
		A.C3DTweenOutAnim( AnimGroup, 0.1 );

//	log("C3DAnim: " $LoopsPlayed $"   " $A);
}

//-----------------------------------
function StartAnim( actor A, float TweenTime )
//-----------------------------------
{
	local float	Rate;

	if ( MultiAnims[AnimIndex].Animation == '' )
		return;

	TweenTime = MultiAnims[AnimIndex].TweenRate;

	// Play animation, may need to adjust by spline speed
	if ( MultiAnims[AnimIndex].bDivideRateBySplineSpeed && SpeedSpline != None )
		Rate = SpeedSpline.TimeSpeed / MultiAnims[AnimIndex].AnimationRate;
	else
		Rate = MultiAnims[AnimIndex].AnimationRate;

	if ( MultiAnims[AnimIndex].AnimationGroup == AGP_FullBody )
	{
		// Force a tween time if we're not currently playing the correct animation
		if ( A.AnimSequence != MultiAnims[AnimIndex].Animation && TweenTime == 0 )
			TweenTime = 0.1;
		A.PlayAnim( MultiAnims[AnimIndex].Animation, Rate, TweenTime );
	}
	else if ( MultiAnims[AnimIndex].AnimationGroup == AGP_UpperTorso )
		A.C3DPlayAnim( 'UpperTorso', MultiAnims[AnimIndex].Animation, true, Rate, TweenTime, 'Bip01_Spine', false, false, false );
	else
		A.C3DPlayAnim( 'LowerTorso', MultiAnims[AnimIndex].Animation, true, Rate, TweenTime, 'Bip01_Spine', false, false, false );

	AnimationGroup = MultiAnims[AnimIndex].AnimationGroup;

	if ( AccompanyingSounds[AnimIndex] != None )
		A.PlaySound( AccompanyingSounds[AnimIndex], , Float(SoundVolume)/128, , Float(SoundRadius)*25 );

//	log("StartMultiAnim: " $MultiAnims[AnimIndex].Animation $"  Loops:" $LoopsPlayed $"  Actor:" $A );
}

//-----------------------
function PreBeginPlay()
//-----------------------
{
	bDivideRateBySplineSpeed = true;
	Animation='baseready';
	Super.PreBeginPlay();
}

//-----------------------------------

defaultproperties
{
      NumTimesToPlay=1
      MultiAnims(0)=(LoopsToPlay=1,SecondsToPlay=0.000000,AnimationRate=1.000000,TweenRate=0.100000,bDivideRateBySplineSpeed=False,AnimationGroup=0)
      MultiAnims(1)=(LoopsToPlay=1,SecondsToPlay=0.000000,AnimationRate=1.000000,TweenRate=0.100000,bDivideRateBySplineSpeed=False,AnimationGroup=0)
      MultiAnims(2)=(LoopsToPlay=1,SecondsToPlay=0.000000,AnimationRate=1.000000,TweenRate=0.100000,bDivideRateBySplineSpeed=False,AnimationGroup=0)
      MultiAnims(3)=(LoopsToPlay=1,SecondsToPlay=0.000000,AnimationRate=1.000000,TweenRate=0.100000,bDivideRateBySplineSpeed=False,AnimationGroup=0)
      MultiAnims(4)=(LoopsToPlay=1,SecondsToPlay=0.000000,AnimationRate=1.000000,TweenRate=0.100000,bDivideRateBySplineSpeed=False,AnimationGroup=0)
      MultiAnims(5)=(LoopsToPlay=1,SecondsToPlay=0.000000,AnimationRate=1.000000,TweenRate=0.100000,bDivideRateBySplineSpeed=False,AnimationGroup=0)
      MultiAnims(6)=(LoopsToPlay=1,SecondsToPlay=0.000000,AnimationRate=1.000000,TweenRate=0.100000,bDivideRateBySplineSpeed=False,AnimationGroup=0)
      MultiAnims(7)=(LoopsToPlay=1,SecondsToPlay=0.000000,AnimationRate=1.000000,TweenRate=0.100000,bDivideRateBySplineSpeed=False,AnimationGroup=0)
      MultiAnims(8)=(LoopsToPlay=1,SecondsToPlay=0.000000,AnimationRate=1.000000,TweenRate=0.100000,bDivideRateBySplineSpeed=False,AnimationGroup=0)
      MultiAnims(9)=(LoopsToPlay=1,SecondsToPlay=0.000000,AnimationRate=1.000000,TweenRate=0.100000,bDivideRateBySplineSpeed=False,AnimationGroup=0)
}
