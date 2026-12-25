/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         Baj_Palm
*
*  Author        Paul Im
*********************************************************************************/
class Baj_Palm expands Ds9_Decoration_Bajor;

//
// import the graphic resources we'll need
//
#exec MESH C3DIMPORT MESH=Baj_Palm C3DFILE=MODELS\Baj_Palm.c3d

function PostBeginPlay()
{
    Super.PostBeginPlay();
    LoopAnim('sway', 1.0);
}


//
// presets
//
