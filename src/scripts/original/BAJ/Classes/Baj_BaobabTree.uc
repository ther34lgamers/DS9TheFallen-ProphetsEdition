/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         Baj_BaobabTree
*
*  Author        Paul Im
*********************************************************************************/
class Baj_BaobabTree expands Ds9_Decoration_Bajor;

//
// import the graphic resources we'll need
//
#exec MESH C3DIMPORT MESH=Baj_BaobabTree C3DFILE=MODELS\Baj_BaobabTree.c3d


function PostBeginPlay()
{
    Super.PostBeginPlay();
    LoopAnim('sway', 1.0);
}

//
// presets
//
