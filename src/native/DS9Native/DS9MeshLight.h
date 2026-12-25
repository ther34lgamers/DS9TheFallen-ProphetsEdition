/*=============================================================================
	DS9MeshLight.h: the mesh lighting curve (classic or soft) of src/native/common/NabMeshLight.h on 469e, with the
	game's settings in Engine.DS9Settings (bSoftMeshLight, MeshLightSoftness, MeshLightFill: Options > Video).
	Installed from the DrawActorSprite wrapper (DS9MultiMesh.h), before the first mesh is lit. Linux / Android only.
=============================================================================*/
#define NABML_ENGINE 469
#include "NabMeshLight.h"

static void DS9MeshLightInstall()
{
	NabMeshLightInstall469( TEXT("DS9Settings") );
}
