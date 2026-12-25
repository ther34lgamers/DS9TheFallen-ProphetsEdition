/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Batleth
*
*  Author        Gary Priest
*
*  Date          00-05-06
*
*********************************************************************************/
class DS9_Batleth expands CTV_Weapon;

#exec MESH C3DIMPORT MESH=DS9_Batleth C3DFILE=MODELS\Batleth.c3d
#exec TEXTURE IMPORT NAME=BatlethHudTexture	FILE=Textures\W_Batleth.flc GROUP="DS9_Icons" FLAGS=2 MIPS=OFF

var float LastCreated;

function Tick(float DeltaTime)
{
	local CTVE_MultiMesh MM;
	local bool bBlurActive;

	bBlurActive = Level.Player.Weapon == self && MotionBlur > 0.0 &&
				  CTV_Player(Owner).MeleeProjectile != None && CTV_Player(Owner).MeleeProjectile.ProjectileDamage == 50 &&
				  CTV_Player(Owner).MeleeProjectile.LifeSpan < 0.4 && CTV_Player(Owner).MeleeProjectile.LifeSpan > 0.25;

	if ( bBlurActive )
	{
		Style = STY_Blended;
		// Create a new MultiMesh
		MM = NewMultiMesh();
		MM.LifeSpan = 0.6; //0.2; //MotionBlur;
		MM.Texture = None;
	}

	if ( MultiMesh != None )
	{
		// Iterate through all pre-existing MM's
		MM = MultiMesh.GetFirst();
		if ( MM == None )
		{
			Style = STY_Normal;
		}
		else
		{
			while( MM != None )
			{
				MM.LifeSpan -= (DeltaTime*4);
				if ( MM.LifeSpan <= 0.0 )
					MM.Delete();
				else
					MM.ScaleGlow = MM.LifeSpan;
				MM = MultiMesh.GetNext();
			}
		}
	}
}

function Fire(float Value){}
function AltFire(float Value){}

function int AmmoCount()
{
	return 0;
}

