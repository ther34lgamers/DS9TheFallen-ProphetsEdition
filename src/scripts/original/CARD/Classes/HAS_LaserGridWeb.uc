/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         HAS_LaserGridWeb
*
*  Author        Paul Im
*
*  Date          00-3-5
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/

class HAS_LaserGridWeb extends Effects;

#exec MESH C3DIMPORT MESH=HAS_LaserGridWeb C3DFILE=MODELS\Has_LaserGridWeb.c3d
#exec OBJ LOAD FILE=..\textures\ds9Genfx.utx

//#exec MESHMAP NEW MESHMAP=HAS_LaserGridWeb MESH=HAS_LaserGridWeb
#exec TEXTURE IMPORT NAME=HAS_LaserGridWebFlc FILE=Textures\Has_LaserGridWeb_01.flc

//#exec MESHMAP SETTEXTURE MESHMAP=HAS_LaserGridWeb NUM=0 TEXTURE=ds9genfx.laser.HasLaser

function PostBeginPlay()
{
	//FliTexture'laser.HaasLaser'.Rate = 0.5;+
	multiskins[0]=texture 'HAS_LaserGridWebFlc';
}







//#exec TEXTURE IMPORT NAME=HAS_LaserGridWeb FILE=Textures\H_Tri_3DObjectiveDot01.flc

//#exec MESH C3DIMPORT MESH=PaulMesh C3DFILE=MODELS\DS9_FederationPhaserRifleBeamFX03.c3d
//#exec MESHMAP NEW MESHMAP=PaulMesh MESH=PaulMesh
//#exec OBJ LOAD FILE=..\textures\ds9Genfx.utx
//#exec MESHMAP SETTEXTURE MESHMAP=PaulMesh NUM=0 TEXTURE=HaasLaser


