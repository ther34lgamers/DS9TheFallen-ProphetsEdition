/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_ScienceLockLevel3
*
*  Author        Michel de Messieres
*
*  Date          00-03-31
*********************************************************************************/

class DS9_ScienceLockLevel3 expands DS9_CardassianLock;

#exec TEXTURE IMPORT NAME=DS9_ScienceLockLevel3 FILE=Textures\CardReaderBoxSLabel03.pcx

function postbeginplay()  // Paul Im
{
	Super.postbeginplay();
   MultiSkins[1]=texture'DS9_CardassianLock';
   MultiSkins[2]=texture'DS9_ScienceLockLevel3';
}

