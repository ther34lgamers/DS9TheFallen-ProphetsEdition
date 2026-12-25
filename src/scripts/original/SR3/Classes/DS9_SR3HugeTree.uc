//=============================================================================
// DS9_SR3HugeTree.
//=============================================================================
class DS9_SR3HugeTree expands DS9_Decoration_SR3;

#exec MESH C3DIMPORT MESH=ArtHugeTree C3DFILE=MODELS\SR3_HugeTree.c3d

function PostBeginPlay()
{
    Super.PostBeginPlay();
    LoopAnim('sway', 1.0);
}

