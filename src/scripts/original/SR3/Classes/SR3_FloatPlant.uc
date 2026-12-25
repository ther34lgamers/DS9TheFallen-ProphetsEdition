/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         SR3_FloatPlant
*
*  Author        Michel de Messieres
*
*  Date          99-12-22
*
*  Portability   Platform dependent (unreal)
*
*  Description	
*********************************************************************************/
class SR3_FloatPlant expands DS9_Decoration_SR3;

#exec MESH C3DIMPORT MESH=SR3_FloatPlant C3DFILE=MODELS\SR3_FloatPlant.c3d

function PostBeginPlay()
{
    Super.PostBeginPlay();
    LoopAnim('SR3_FloatPlant', 1.0 - FRand() * 0.2);
}

