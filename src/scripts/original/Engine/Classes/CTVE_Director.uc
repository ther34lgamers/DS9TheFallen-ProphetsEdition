/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class		CTVE_Director
*
*  Author		Gary Priest
*
*  Date			00-02-13
*
*  Portability	Platform dependent (unreal)
*
*  Description	Cut-scene manager
*
*********************************************************************************/

class CTVE_Director expands CTVE_Spline
	native;

#exec TEXTURE IMPORT NAME=CTVE_HeadDirectorIcon FILE=Textures\CTVE_CameraSplineStart.pcx mips=off flags=2
#exec TEXTURE IMPORT NAME=CTVE_TailDirectorIcon FILE=Textures\CTVE_CameraNode.pcx mips=off flags=2

//-----------------------------------
// USAGE - EDITOR VARIABLES
//-----------------------------------

//Editable
var() float		FOV;				// Camera FOV to use at this segment
var() bool		bFadeInAndOut;		// Whether to fade the screen in and out around this director
var() bool		bLetterBox;			// Whether to show letter box
var() bool		bFlashScreen;		// Flash the screen a certain color
var() vector	FadeOrFlashColor;	// Flash or fade color

var() float		ShakeIntensity;		// How much to shake the camera, world units (earthquake or hand wobble)
var() float		BobIntensity;		// How much to make the camera bob, world units (walking creature POV)
var() float		BobRate;			// How often to bob, bounces per second (footstep rate of walking creature)

var() sound		SoundTrack;			// Sound to start playing at beginning (usually .mp3)
var() byte		SoundVolume;

//-----------------------------------
// PRIVATE, INTERNAL VARIABLES
//-----------------------------------

var	bool	bWaitForFade;
var float	BobPosition;
var float	BobBounce;
var vector	ShakeOffset;
var pawn	LastTalker;
var vector	LastTalkerLocation;
var bool	bActive;

//-----------------------
function CheckFadeAndLetterBox( float DeltaTime )
//-----------------------
{
	local float InTime, OutTime;
	local CTVE_Director D;

	if( Level.Player.myHud == None )
		return;

	// Check if initial fade is done
	if ( bWaitForFade )
		if ( CTVE_Hud(Level.Player.myHud).IsScreenFadingDown() )
			return;
		else
			bWaitForFade = false;

	if ( !bActive )
	{
		bActive = true;
//		Level.Player.Camera.Target = self;
		// Check whether we need to play a sound track
		if ( SoundTrack != None )
			Level.Player.myHud.PlaySound(SoundTrack,,float(SoundVolume)/128,true,1000000);
	}

	// Look for FadeInAndOut directors
	D = CTVE_Director(TimeSpline);
	while( ((Time+2.0) > D.TimeLine) )
	{
		if ( D.bFadeInAndOut && (Time <= (D.TimeLine-1.0)) && ((Time+DeltaTime) > (D.TimeLine-1.0)) )
		{
			Level.Player.DesiredFlashFog = D.FadeOrFlashColor;
			CTVE_Hud(Level.Player.myHud).FadeOut(1.0);
		}

		if ( (D.bFadeInAndOut || D.bFlashScreen) && Time <= D.TimeLine && (Time+DeltaTime) > D.TimeLine )
		{
			Level.Player.DesiredFlashFog = D.FadeOrFlashColor;
			if ( D.bFadeInAndOut )
				CTVE_Hud(Level.Player.myHud).FadeIn(1.0);
			else
				Level.Player.DesiredFlashScale = -1;
		}
		D = CTVE_Director(D.Next);
		if ( D == None || D.bHeadOfChain )
			break;
	}

	// Turn on letter box?
	if ( bLetterBox && !CTVE_Hud(Level.Player.myHud).IsLetterBoxOn() )
	{
//		log(self $" Starting Letterbox");
//		if ( CTVE_Hud(Level.Player.myHud).IsScreenFadedDown() )
//			CTVE_Hud(Level.Player.myHud).LetterBoxOn( 0.0 );
//		else

		if( Level.TimeSeconds < 1.0 ) // are we at opening of a level
			CTVE_Hud(Level.Player.myHud).LetterBoxOn( 0.0 );	// don't want to see letter box scroll up in this scenario
		else
			CTVE_Hud(Level.Player.myHud).LetterBoxOn( 1.0 );
	}

}

//-----------------------
function AddOnCameraEffects( float DeltaTime, out vector NewPos, out rotator NewRot )
//-----------------------
{
	// EarthQuake
	if ( ShakeIntensity > 0.0 )
	{
		ShakeOffset.X += (FRand()-0.5)*ShakeIntensity*2.0;
		ShakeOffset.Y += (FRand()-0.5)*ShakeIntensity*2.0;
		ShakeOffset.Z += (FRand()-0.5)*ShakeIntensity*2.0;
		NewPos += ShakeOffset;
		NewRot.Roll += ShakeOffset.Y*ShakeIntensity*20;
	}

	// Bob
	if ( BobIntensity > 0.0 )
	{
		if ( BobPosition <= 0.0 )
			BobBounce += BobRate*DeltaTime*10.0;
		else
			BobBounce -= BobRate*DeltaTime*2.0;
		BobPosition += BobBounce;
		NewPos.Z += BobPosition*BobIntensity*0.1;
	}
}

//-----------------------
State() Active
//-----------------------
{
	function BeginState()
	{
//		log("STARTING DIRECTOR: " $self );

		Super.BeginState();
		Level.Player.Camera.Target = self;

		// Check whether we want to fade out before starting this cut-scene
		bWaitForFade = bFadeInAndOut;
		if ( bWaitForFade && !CTVE_Hud(Level.Player.myHud).IsScreenFadingDown() && !CTVE_Hud(Level.Player.myHud).IsScreenFadedDown() )
		{
			Level.Player.DesiredFlashFog = FadeOrFlashColor;
			CTVE_Hud(Level.Player.myHud).FadeOut( 1.0 );
		}
		else
			Tick(0);
	}

	function Tick( float DeltaTime )
	{
		local vector	NewPos;
		local rotator	NewRot;
		local float		NewFOV;
		local float		NewDist;
		local bool		bForcedCamera;

//		log(Level.TimeSeconds $" " $self $"  Tick: " $DeltaTime $" " $Level.Player.Camera.Target $" " $bWaitForFade $" Time: " $Time );

		// Check for fading screen and handling letterbox
		CheckFadeAndLetterBox( DeltaTime );

		// Wait for fade?
		if ( bWaitForFade )
			return;

		// If this director is no longer in control (may have been overriden by another) stop ticking
		if ( !bWaitForFade && Level.Player.Camera.Target != self )
		{
			GotoState('Idle');
			return;
		}

//		log("Talker: " $Level.Talker $" - Target: " $Level.Player.Camera.Target );
		// Temporarily position the camera facing a talker
		if ( Level.Talker != None && !bIgnoreDialogueEngine )
		{
			NewFOV = 90;
			if ( !Level.Talker.IsA('DS9_Hud_Mesh_Actor') && Level.Talker.C3DUsesC3DMesh() && Level.CurrentLineType == 'CIN' )
			{
				if ( LastTalker != Level.Talker || LastTalkerLocation != Level.Talker.Location )
				{
					Level.Talker.C3DGetJointWorldPos( 'Bip01_Head', NewPos, NewRot );
					NewPos += vect(0,0,1); // + (vect(-2,0,-3) >> NewRot);
					NewRot = rotator(NewPos-TimePos);
					NewDist = 50.0f;
					NewFOV = 45;
				}
				// Override camera with specific direction from from dialog engine?
				if ( GetDialogueCameraData( NewPos, NewRot, NewFOV, NewDist ) )
					bForcedCamera = true;
				else if ( NewDist != 0.0 )
					NewPos -= vector(NewRot) * NewDist;
				else
					return;
			}
			else
			{
				if ( GetDialogueCameraData( NewPos, NewRot, NewFOV, NewDist ) )
					bForcedCamera = true;
				else
				{
					NewPos = TimePos;
					NewRot = TimeRot;
				}
			}
			Level.Player.DesiredFOV = NewFOV;
			Level.Player.FOVAngle = NewFOV;
			Level.Player.Camera.SetLocation( NewPos );
			Level.Player.Camera.SetRotation( NewRot );
//			log("POS: " $NewPos $" ROT: " $NewRot );
			if ( bForcedCamera || NewDist != 50.0f )
				LastTalker = None;
			else
				LastTalker = Level.Talker;
			LastTalkerLocation = Level.Talker.Location;
			return;
		}
		LastTalker = None;
			
		// Perform spline tick
		Super.Tick( DeltaTime );

		if ( Level.Player.Camera.Target == self )
		{
			// Set FOV
			if ( TimeSpline.Next != None )
				Level.Player.DesiredFOV = CTVE_Director(TimeSpline).FOV+(CTVE_Director(TimeSpline.Next).FOV-CTVE_Director(TimeSpline).FOV)*TimeAlpha;
			else
				Level.Player.DesiredFOV = CTVE_Director(TimeSpline).FOV;
			Level.Player.FOVAngle = Level.Player.DesiredFOV;

			// Set position & rotation
			NewPos = TimePos;
			NewRot = TimeRot;
			CTVE_Director(TimeSpline).AddOnCameraEffects( DeltaTime, NewPos, NewRot );
			Level.Player.Camera.SetLocation( NewPos );
			Level.Player.Camera.SetRotation( NewRot );
//			log("SETPOS: " $Time $" " $MaxTime $" " $TimePos $" " $TimeRot );
		}
	}

	function EndState()
	{
		local CTVE_Spline LastSpline;

		bActive = false;

		Super.EndState();

		// Only the head of chain is processed
		if ( !bHeadOfChain )
			return;

//		log(self $" EndCAM: " $Level.Player.Camera.Target );

		// Only reset camera and screen (fade / letter box) if this director is still in control
		if ( Level.Player.Camera.Target == self )
		{
			Level.Player.Camera.Target = None;
			if ( TimeSpline.Next != None )
				LastSpline = TimeSpline.Next;
			else
				LastSpline = TimeSpline;
//			log ( LastSpline.Focus $" " $LastSpline.Next.FocalActor $" " $Level.Player );
			if ( CTVE_Hud(Level.Player.myHud).IsScreenFadedUp() && LastSpline.Focus == FOC_Actor && LastSpline.FocalActor == Level.Player )
				Level.Player.CameraFlag = 1;
			else
				Level.Player.CameraFlag = 0;

			// Turn off letter box
			if ( bLetterBox && CTVE_Hud(Level.Player.myHud).IsLetterBoxOn() )
			{
//				log(self $" End letter box");
				CTVE_Hud(Level.Player.myHud).LetterBoxOff( 1.0 );
			}

			// Fade up screen
			if ( !CTVE_Hud(Level.Player.myHud).IsScreenFadingUp() && !CTVE_Hud(Level.Player.myHud).IsScreenFadedUp() )
				CTVE_Hud(Level.Player.myHud).FadeIn( 1.0 );
	
			// Reset FOV
			if( Level.Player.OpsPhase == 0 )
			{
				Level.Player.FOVAngle = Level.Player.Default.FOVAngle;
				Level.Player.DesiredFOV = Level.Player.FOVAngle;
			}
			else
			{
				Level.Player.FOVAngle = 60.0;
				Level.Player.DesiredFOV = 60.0;
			}
		}
	}
}

//-----------------------
