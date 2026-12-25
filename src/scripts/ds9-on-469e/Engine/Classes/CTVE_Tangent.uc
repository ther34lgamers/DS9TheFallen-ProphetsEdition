//=============================================================================
// CTVE_Tangent.
//=============================================================================
class CTVE_Tangent expands CTVE_Engine
	transient
	native;

#exec TEXTURE IMPORT NAME=CTVE_Tangent FILE=Textures\CTVE_Tangent.pcx mips=off

defaultproperties
{
      bHidden=True
      Style=4
      Texture=Texture'Engine.CTVE_Tangent'
      DrawScale=0.200000
}
