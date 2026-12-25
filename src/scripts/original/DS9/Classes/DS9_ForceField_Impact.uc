/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_ForceField_Impact
*
*  Author        Michel de Messieres
*
*  Date          00-03-02
*
*********************************************************************************/

class DS9_ForceField_Impact expands Effects;

#exec MESH C3DIMPORT MESH=DS9_ForceField_Impact C3DFILE=MODELS\ForceFieldImpact.c3d

#exec OBJ LOAD FILE=Textures\DS9_ForceField_Impact.utx PACKAGE=DS9

#exec MESHMAP NEW MESHMAP=DS9_ForceField_Impact MESH=DS9_ForceField_Impact
#exec MESHMAP SETTEXTURE MESHMAP=DS9_ForceField_Impact NUM=0 TEXTURE=DS9.ForceField.ArdFFImpact01

var float scalingFactor;

function Tick( float deltaTime )
{
	DrawScale += 20 * deltaTime * scalingFactor;
	ScaleGlow -= deltaTime * 1.5;
	AmbientGlow = ScaleGlow * 255;
	if( ScaleGlow <= 0 )
		Destroy();
}

