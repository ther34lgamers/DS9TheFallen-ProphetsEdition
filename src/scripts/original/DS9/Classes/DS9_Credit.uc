//=============================================================================
// DS9_Credit
//
// Michel de Messieres
//
//=============================================================================
class DS9_Credit expands CTVE_Engine;

var float xp;
var float yp;
var string theName;
var float FadeTime;
var int Type;
var float Lived;
var float scrollRate;

var float opacity;
var bool bRunning;
var float ShowTime;
var int justify;
var texture logo;

function Tick( float deltaTime )
{
	if( Owner == None )
	{
		Destroy();
		return;
	}

	if( FadeTime > 0 )
	{
		if( Lived < FadeTime )
		{
			Lived += deltaTime;
			opacity = Lived / FadeTime;
		}
		else if( Lived < ShowTime + FadeTime )
		{
			Lived += deltaTime;
			opacity = 1.0;
		}
		else if( bRunning )
		{
			opacity -= deltaTime / FadeTime;
			if( opacity <= 0 )
				Destroy();
		}
	}
	else
		Opacity = 1.0;

	if( DS9_Credits( Owner ).bFinalCredits == false )
		yp -= scrollRate * deltaTime;
}



