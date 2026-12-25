//=============================================================================
// DS9_SR3MediumTree.
//=============================================================================
class DS9_SR3MediumTree expands DS9_Decoration_SR3;

#exec MESH C3DIMPORT MESH=ArtMediumTree C3DFILE=MODELS\SR3_MediumTree.c3d

function PostBeginPlay()
{
    Super.PostBeginPlay();
    LoopAnim('sway', 1.0);
}

