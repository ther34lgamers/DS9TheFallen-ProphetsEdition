/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         SR3_UWBush
*
*  Author        Michel de Messieres
*
*  Date          99-12-22
*
*  Portability   Platform dependent (unreal)
*
*  Description	
*********************************************************************************/
class SR3_UWBush expands DS9_Decoration_SR3;

#exec MESH C3DIMPORT MESH=SR3_UWBush C3DFILE=MODELS\SR3_UWBush.c3d

function PostBeginPlay()
{
    Super.PostBeginPlay();
    LoopAnim('SR3_UWBush', 1.0 - FRand() * 0.2);
}

