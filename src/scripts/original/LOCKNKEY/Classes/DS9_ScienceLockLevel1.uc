/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_ScienceLockLevel1
*
*  Author        Michel de Messieres
*
*  Date          00-03-31
*********************************************************************************/

class DS9_ScienceLockLevel1 expands DS9_CardassianLock;

#exec MESH C3DIMPORT MESH=DS9_ScienceLockLevel1 C3DFILE=MODELS\DS9_CardassianCardReader.c3d

#exec TEXTURE IMPORT NAME=DS9_ScienceLockLevel1 FILE=Textures\CardReaderBoxSLabel01.pcx

function postbeginplay()  // Paul Im
{
	Super.postbeginplay();
   MultiSkins[1]=texture'DS9_CardassianLock';
   MultiSkins[2]=texture'DS9_ScienceLockLevel1';
}

