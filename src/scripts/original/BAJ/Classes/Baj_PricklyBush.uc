/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         Baj_PricklyBush
*
*  Author        Paul Im
*********************************************************************************/
class Baj_PricklyBush expands Ds9_Decoration_Bajor;

//
// import the graphic resources we'll need
//
#exec MESH C3DIMPORT MESH=Baj_PricklyBush C3DFILE=MODELS\Baj_PricklyBush.c3d

function PostBeginPlay()
{
    Super.PostBeginPlay();
    LoopAnim('sway', 1.0);
}


//
// presets
//
