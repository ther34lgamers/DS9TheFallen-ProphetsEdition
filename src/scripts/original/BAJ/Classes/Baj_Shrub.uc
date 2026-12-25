/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         Baj_Shrub
*
*  Author        Paul Im
*********************************************************************************/
class Baj_Shrub expands Ds9_Decoration_Bajor;

//
// import the graphic resources we'll need
//
#exec MESH C3DIMPORT MESH=Baj_Shrub C3DFILE=MODELS\Baj_Shrub.c3d

function PostBeginPlay()
{
    Super.PostBeginPlay();
    LoopAnim('sway', 1.0);
}


//
// presets
//
