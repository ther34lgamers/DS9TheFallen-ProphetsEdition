/*=============================================================================
	DS9MeshLight.h: the mesh lighting curve (classic or soft) of src/native/common/NabMeshLight.h on 469e, with the
	game's settings in Engine.DS9Settings (bSoftMeshLight, MeshLightSoftness, MeshLightFill: Options > Video).
	Installed when a level is loaded (DS9Document.h; the entry level comes before the renderer's first frame): XOpenGLDrvEX and
	AXOpenGLDrv put their per-pixel lighting on top of it at that frame, and call it for what they leave per vertex. Installed
	after them it would find their function instead of 469e's and do nothing. The DrawActorSprite wrapper (DS9MultiMesh.h) tries again.
=============================================================================*/
#define NABML_ENGINE 469
#include "NabMeshLight.h"

static void DS9MeshLightInstall()
{
	NabMeshLightInstall469( TEXT("DS9Settings") );
}
