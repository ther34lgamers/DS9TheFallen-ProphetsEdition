//=============================================================================
// DS9_SR3PalmTree.
//=============================================================================
class DS9_SR3PalmTree expands DS9_Decoration_SR3;

#exec MESH C3DIMPORT MESH=ArtPalmTree C3DFILE=MODELS\SR3_PalmTree.c3d

function PostBeginPlay()
{
    Super.PostBeginPlay();
    LoopAnim('SR3_PalmTree', 1.0 - FRand() * 0.2);
}

