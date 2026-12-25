/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_DefiantShieldBig
*
*  Author        Paul Im
*
*  Date          00-03-06
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_DefiantShieldBig expands Effects;

//
// import the graphic resources we need
//

#exec MESH C3DIMPORT MESH=DS9_Defiant C3DFILE=MODELS\DS9_Defiant.c3d

var DS9_DefiantShield Ob;

function PostBeginPlay()
{	
	
	ScaleGlow=0.0;	
	ob = Spawn(class'DS9_DefiantShield',self);	
}

function Settings(float Tsize, float Ssize , float ShakeSizeXi, float ShakeSizeYi ,float ShakeSizeZi, float Timei)
{
	ob.Settings(Tsize,Ssize,ShakeSizeXi,ShakeSizeYi,ShakeSizeZi,timei);
}

