/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         Baj_PalmTree
*
*  Author        Paul Im
*********************************************************************************/
class Baj_PalmTree expands Ds9_Decoration_Bajor;

//
// import the graphic resources we'll need
//
#exec MESH C3DIMPORT MESH=Baj_PalmTree C3DFILE=MODELS\Baj_PalmTree.c3d

function PostBeginPlay()
{
    Super.PostBeginPlay();
    LoopAnim('sway', 1.0);
}


//
// presets
//
