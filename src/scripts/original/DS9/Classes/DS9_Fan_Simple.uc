/*****************************************************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Fan_Simple
*
*  Author        Michel de Messieres
*
*  Date          00-02-25
* 
*  Description	 Basic Fan Implementation
*****************************************************************************************************************/
class DS9_Fan_Simple expands Decoration;

#exec MESH C3DIMPORT MESH=DS9_Fan	C3DFILE=MODELS\DS9_Fan.c3d
#exec AUDIO IMPORT FILE=Sounds\fan_huge_1.wav  NAME=DS9_Fan_Sound	

var( DS9_Simple_Fan )	float	Speed;				// revolutions per seconds

function PostBeginPlay()
{
	RotationRate.Roll = Speed * 65535.0;
}

