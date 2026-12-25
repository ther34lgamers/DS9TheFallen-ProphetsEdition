/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_PlasmaStreamFX
*
*  Author        Michel de Messieres
*
*  Date          00-09-19 
*
*********************************************************************************/

class DS9_PlasmaStreamFX expands Effects;

/***********************************************************************************************************
  Import Textures
***********************************************************************************************************/

#exec OBJ LOAD FILE=textures\ds9_Desintegrate1.utx PACKAGE=DS9.DS9_Desintegrate

/*****************************************************************************
  STATE:		Fading   
*****************************************************************************/
auto state Fading
{
	function Tick( float deltaTime )
	{
		if( Owner == None )
		{
			Destroy();
			return;
		}
		
		Owner.MultiTextureTwoScaleGlow -= deltaTime;

		if( Owner.MultiTextureTwoScaleGlow <= 0 )
		{
			Owner.bMultiTextureOn = false;
			Destroy();
		}

	}

	function BeginState()
	{
		if( Owner == None )
			return;

		Owner.bMultiTextureOn = true;
		Owner.MultiTextureOneStyle = STY_Normal;
		Owner.MultiTextureTwoStyle = STY_Translucent;
		Owner.MultiTextureOneScaleGlow = 1.0;
		Owner.MultiTextureTwoScaleGlow = 1.0;
		Owner.MultiTextureTwoFatness = 128;
		Owner.bMultiTextureTwoUnlit = True;
//		Owner.AmbientGlow = 255;		
		Owner.MultiTextureTwo = Texture'cloud_plasma';
	}
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
