/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_TriggerSpecialText
*
*  Author        Michel de Messieres
*
*  Use to prompt display of Episode Text in Cut Scenes
*********************************************************************************/

class DS9_TriggerSpecialText expands Triggers;

var() localized String Message;
var() float FadeUpTime;
var() float FadeDownTime;
var() float DisplayTime;
var() float ScreenXPercent;		// set these as a percentage of the screen if ScreenPosition = Specify 
var() float ScreenYPercent;		// set these as a percentage of the screen if ScreenPosition = Specify 

var float Opacity;

auto state Dormant
{
	function Trigger( actor Other, pawn EventInstigator )
	{
		if( Level.Player.myHud != None )
			DS9_Hud( Level.Player.myHud ).bDrawSpecialText = true;

		GotoState( 'FadeUp' );
	}
}

state FadeUp
{
	event BeginState()
	{
		Opacity = 0;
	}

	function Tick( float deltaTime )
	{
		Opacity += 1.0 / FadeUpTime * deltaTime;
		if( Opacity > 1 )
		{
			Opacity = 1;
			GotoState( 'Display' );
		}
	}
}

state Display
{
	begin:
		Sleep( DisplayTime );
		GotoState( 'FadeDown' );
}

state FadeDown
{
	function Tick( float deltaTime )
	{
		Opacity -= 1.0 / FadeDownTime * deltaTime;
		if( Opacity < 0 )
		{
			Opacity = 0;
			GotoState( 'Dormant' );
		}
	}
}
	
