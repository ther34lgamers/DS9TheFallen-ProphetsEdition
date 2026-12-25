//=============================================================================
// C3DMESHSTATE: the per-actor C3D animation state (Actor.C3DOurMeshState).
// In The Fallen's engine this class exists only in C++ (it has no script source), so it is declared here
// for the merged Engine to compile on 469e. Its objects in maps have their own serialization
// (docs/FORMAT.md); until a native class reads them they cannot be loaded as they are.
//=============================================================================
class C3DMESHSTATE extends Object;
