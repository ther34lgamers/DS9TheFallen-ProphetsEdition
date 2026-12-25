/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_MilitaryCardLevel1
*
*  Author        Michel de Messieres
*
*  Date          00-03-31
*********************************************************************************/

class DS9_MilitaryCardLevel1 expands DS9_CardassianCard;

#exec MESH C3DIMPORT MESH=DS9_MilitaryCardLevel1 C3DFILE=MODELS\DS9_CardassianCard.c3d
#exec TEXTURE IMPORT NAME=DS9_MilitaryCardLevel1 FILE=Textures\IDMcard01.pcx
#exec TEXTURE IMPORT NAME=DS9_MilitaryCardLevel1_Icon FILE=Textures\I_OOCardM1.flc Mips=Off Mask=Off Flags=2

