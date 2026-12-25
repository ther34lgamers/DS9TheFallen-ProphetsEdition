//=============================================================================
// DS9_SR3Flower2.
//=============================================================================
class DS9_SR3Flower2 expands DS9_Decoration_SR3;

#exec MESH C3DIMPORT MESH=DS9_SR3Flower2 C3DFILE=MODELS\SR3_Flower2.c3d

function PostBeginPlay()
{
    Super.PostBeginPlay();
    LoopAnim('sway', 1.0 - (FRand() * 0.2));
}

