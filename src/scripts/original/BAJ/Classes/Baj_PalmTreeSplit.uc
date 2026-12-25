/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         Baj_PalmTreeSplit
*
*  Author        Paul Im
*********************************************************************************/
class Baj_PalmTreeSplit expands Ds9_Decoration_Bajor;

//
// import the graphic resources we'll need
//
#exec MESH C3DIMPORT MESH=Baj_PalmTreeSplit C3DFILE=MODELS\Baj_PalmTreeSplit.c3d

function PostBeginPlay()
{
    Super.PostBeginPlay();
    LoopAnim('sway', 1.0);
}


//
// presets
//
