/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         Baj_ShaggyBush
*
*  Author        Paul Im
*********************************************************************************/
class Baj_ShaggyBush expands Ds9_Decoration_Bajor;

//
// import the graphic resources we'll need
//
#exec MESH C3DIMPORT MESH=Baj_ShaggyBush C3DFILE=MODELS\Baj_ShaggyBush.c3d

function PostBeginPlay()
{
    Super.PostBeginPlay();
    LoopAnim('sway', 1.0);
}


//
// presets
//
