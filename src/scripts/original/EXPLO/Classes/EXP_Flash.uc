/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         EXP_Flash
*
*  Author        Michel de Messieres
*********************************************************************************/

class EXP_Flash expands CTVE_Quad;

#exec TEXTURE IMPORT NAME=EXP_Flash1 FILE=Textures\EXP_Flash_01.pcx
#exec TEXTURE IMPORT NAME=EXP_Flash2 FILE=Textures\EXP_Flash_02.pcx

var texture tex1, tex2;
var vector exploLoc;

function PostBeginPlay()
{
	local EXP_Explosion explo;
	local Actor A;
	local vector v1, v2;

	explo = EXP_Explosion( Owner );

	if( explo == None )
	{
		Destroy();
		return;
	}

	// check for line of sight to explo
	A = Trace( v1, v2, Level.Player.OldCameraLocation, explo.Location, false );

	if( A == Level )
	{
		Destroy();
		return;
	}

	SetTexture( tex1 );

	ColorFilter	= explo.Flash_Color;

	exploLoc = explo.Location;

	DrawScale = 20 * explo.Flash_Size;

	SetTimer( explo.Flash_Life / 2.0, true );
}

function SetTexture( texture newTex )
{
	MultiSkins[0] = newTex;
}


event C3DPreRender()
{
	SetRotation( Rotator( Level.Player.OldCameraLocation - exploLoc ) );
	SetLocation( Level.Player.OldCameraLocation - Vector( Rotation ) * 10 ); // right in front of camera
}

function Timer()
{
	if( Texture == tex1 )
		SetTexture( tex2 );
	else
		Destroy();
}

