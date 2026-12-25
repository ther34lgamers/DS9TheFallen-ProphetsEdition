/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         EXP_BurnFlash
*
*  Author        Michel de Messieres
*********************************************************************************/

class EXP_BurnFlash expands Effects;

var() vector FlashScale;
var() vector FlashFog;
var() float FadeOutTime;
var() float FadeInTime;

var float Opacity;

function PostBeginPlay()
{
	local EXP_Explosion explo;

	explo = EXP_Explosion( Owner );

	if( explo == None )
		return;

	FlashFog   = explo.Flash_BurnColor;
	FadeOutTime= explo.Flash_BurnOutTime;
	FadeOutTime= explo.Flash_BurnInTime;

//	Level.Player.DesiredFlashScale = 0;

	FlashScale = Vect( 1,1,1 );
}

function Tick( float deltaTime )
{
	Level.Player.FlashFog   = FlashFog * Opacity;
//	Level.Player.FlashScale = FlashScale * Opacity;

//	Level.Player.DesiredFlashScale = Opacity;
}

auto state FadeIn
{
	function Tick( float deltaTime )
	{
		Global.Tick( deltaTime );

		Opacity += deltaTime * 1.0 / FadeInTime;

		if( Opacity > 1 )
		{
			Opacity = 1;
			GotoState( 'FadeOut' );
		}
	}
}

state FadeOut
{
	function Tick( float deltaTime )
	{
		Global.Tick( deltaTime );

		Opacity -= deltaTime * 1.0 / FadeOutTime;

		if( Opacity < 0 )
		{
			Opacity = 0;
			Destroy();
		}
	}
}

