/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTVE_Quad
*
*  Author        Michel de Messieres
*
*  Date          99-08-09
*
*  Portability   Platform dependent (unreal)
*
*  Description   Very basic quad object for general use.
*
*********************************************************************************/

class CTVE_Quad expands Effects;

#exec MESH C3DIMPORT MESH=CTVE_Quad C3DFILE=MODELS\QuadMesh.c3d
#exec MESH C3DIMPORT MESH=CTVE_QuadXY C3DFILE=MODELS\QuadMeshXY.c3d

function SetXYMesh()
{
	Mesh=Mesh'CTVE_QuadXY';
}

defaultproperties
{
      DrawType=2
      Style=3
      Mesh=LodMesh'Engine.CTVE_Quad'
}
