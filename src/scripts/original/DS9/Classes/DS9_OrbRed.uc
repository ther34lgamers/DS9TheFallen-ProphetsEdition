/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_OrbRed
*
*  Author        Michel de Messieres
* 
*  Date          00-01-25
*********************************************************************************/
class DS9_OrbRed expands DS9_Orb;

#exec OBJ LOAD FILE=textures\DS9_OrbFX.utx PACKAGE=DS9.DS9_OrbRed

#exec MESH C3DIMPORT MESH=DS9_OrbRed C3DFILE=MODELS\RedOrbCrystal01.c3d
#exec MESHMAP NEW MESHMAP=DS9_OrbRed MESH=DS9_OrbRed
#exec MESHMAP SETTEXTURE MESHMAP=DS9_OrbRed NUM=0 TEXTURE=BrighterOrb

#exec TEXTURE IMPORT NAME=I_DS9_OrbRed FILE=TEXTURES\I_RedOrb.flc GROUP="Icons" MIPS=OFF


var DS9_OrbRed_Rays rayA;
var DS9_OrbRed_Halo halo;

var rotator rotA, rotB;



function PostBeginPlay()
{
	rayA = Spawn( class'DS9_OrbRed_Rays', self, , Location, );
	halo = Spawn( class'DS9_OrbRed_Halo', self, , Location, );

	rotA.Yaw	= 5000;
	rotA.Pitch  = 0;
	rotA.Roll	= 0;

	rotB = rotA;

	if( ! Level.bHighDetailMode )
		LightType = LT_None;

	Super.PostBeginPlay();
}

function Destroyed()
{
	RemoveExtras();
}

function RemoveExtras()
{
	if( rayA != None )
		rayA.Destroy();
	if( halo != None )
		halo.Destroy();

	rayA = None;
	halo = None;

	LightType = LT_None;
}

auto state Pickup
{
	function Tick( float deltaTime )
	{
		local float theDot;
		local vector CamPath;
		local vector eyePath;

		camPath = Vector( Level.Player.OldCameraRotation );
		camPath /= VSize( camPath );

		eyePath = Location - Level.Player.OldCameraLocation;
		eyePath /= VSize( eyePath );

		theDot = Abs( camPath DOT eyePath );

		if( rayA != None )
			rayA.SetRotation( rayA.rotation + rotA * deltaTime );

		theDot *= theDot;
		theDot *= theDot;
		theDot *= theDot;
		
		if( rayA != None )
			rayA.ScaleGlow = 1;

		if( halo != None )
		{
			halo.ScaleGlow = 1;
			halo.DrawScale = 0.2 + 0.2 * theDot;
		}

		Global.Tick( deltaTime );
	}

	function EndState()
	{
		RemoveExtras();
		Super.EndState();
	}
}

function Tick( float deltaTime )
{
	Super.Tick( deltaTime );
}
	

