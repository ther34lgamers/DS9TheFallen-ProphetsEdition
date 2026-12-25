/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         GunSpotLight
*
*  Author        Paul Im
*********************************************************************************/
class GunSpotLight expands effects;

//
// import the graphic resources we'll need
//
#exec MESH C3DIMPORT MESH=GunSpotLight C3DFILE=MODELS\GunSpotLight.c3d

function PostBeginPlay()
{
	SetTimer(0.7,false);
}

function timer()
{
	HAS_GunNest(Owner).Attachlight();
}

//
// presets
//
