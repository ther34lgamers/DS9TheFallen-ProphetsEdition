/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Vorta_Psychic_Explosion
*
*  Author        Michel de Messieres AND very minor MODIFICATIONS BY:
*
*                 SSSS  IIII MM     MM  OOOO  NN    NN
*                SS  SS  II  MMM   MMM OO  OO NNN   NN
*                SS      II  MM M M MM OO  OO NN NN NN
*                 SSSS   II  MM MMM MM OO  OO NN  NNNN
*                    SS  II  MM     MM OO  OO NN   NNN
*                SS  SS  II  MM     MM OO  OO NN    NN
*                 SSSS  IIII MM     MM  OOOO  NN    NN
*
*********************************************************************************/
class DS9_Vorta_Psychic_Explosion expands CTV_Quad;

#exec TEXTURE IMPORT NAME=DS9_Vorta_Psychic_Explosion FILE=Textures\vortaimpact.flc GROUP=Skins Mips=Off Mask=Off Flags=2

#exec OBJ LOAD FILE=..\sounds\explodebris.uax

function Quake()
{
	local CTV_Earthquake quake;

	quake = Spawn( class'CTV_Earthquake', self,, Location, );
	quake.Duration = 1.0;
	quake.Radius = 200;
	quake.Magnitude = 1.0;
}

function SetFlickSingle()
{
	local FliTexture theFlick;

	theFlick = FliTexture( Texture );
	if( theFlick != None )
		theFlick.Mode = Play_Once;
}

auto state execute
{
	function Tick( float deltaTime )
	{
		local FliTexture theFlick;
		theFlick = FliTexture( Texture );
		if( theFlick != None )
		if( theFlick.Mode == Play_Stop )
			Destroy();

		Global.Tick( deltaTime );
	}

	function BeginState()
	{
		SetFlickSingle();
	}

	begin:
		LightType = LT_Steady;

		Quake();

		PlaySound( sound'expl_grenade_cl', SLOT_NONE, 500.0, false, 1024 , 0.75 + FRand() * 0.25 );	
}

function Tick( float deltaTime )
{
	local float factor;
	local float bright;

	bright = LifeSpan * 3.14;
	if( bright > 3.13 )
		bright = 3.13;

	factor = Sin( bright );
	if( factor < 0 )
		factor = 0;
	LightRadius = factor * 8;
	LightBrightness = factor * 255;

	if( LifeSpan < 0.25 )
		ScaleGlow = LifeSpan * 4;
}

