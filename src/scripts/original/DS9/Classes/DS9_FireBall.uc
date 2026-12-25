/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FireBall
*
*  Author        Lee Cooper
*
*  Date          99-08-10
*
*  Portability   Platform dependent (unreal)
*
*  Description   Configurable fire ball explosion.
*
*********************************************************************************/
 
class DS9_FireBall expands CTV_MeshAnim;

#exec Texture Import File=Textures\DS9_FireBall_01.PCX Name=JDS9_FireBall_00 Mips=Off Mask=Off Flags=2
#exec Texture Import File=Textures\DS9_FireBall_02.PCX Name=JDS9_FireBall_01 Mips=Off Mask=Off Flags=2
#exec Texture Import File=Textures\DS9_FireBall_03.PCX Name=JDS9_FireBall_02 Mips=Off Mask=Off Flags=2
#exec Texture Import File=Textures\DS9_FireBall_04.PCX Name=JDS9_FireBall_03 Mips=Off Mask=Off Flags=2
#exec Texture Import File=Textures\DS9_FireBall_05.PCX Name=JDS9_FireBall_04 Mips=Off Mask=Off Flags=2
#exec Texture Import File=Textures\DS9_FireBall_06.PCX Name=JDS9_FireBall_05 Mips=Off Mask=Off Flags=2
#exec Texture Import File=Textures\DS9_FireBall_07.PCX Name=JDS9_FireBall_06 Mips=Off Mask=Off Flags=2


#exec MESH C3DIMPORT MESH=DS9_FireBall C3DFILE=MODELS\DS9_FireBallm.c3d

var float EffectTime;

var(FireBall) float ScaleA;
var(FireBall) float ScaleB;
var(FireBall) float ScaleC;

var(FireBall) float GlowA;
var(FireBall) float GlowB;
var(FireBall) float GlowC;

var(FireBall) float DestroyTime;

var(FireBall) bool  bExplodeLoop;

function Tick(float DeltaTime)
{

	EffectTime += DeltaTime;

	DrawScale = ScaleA * EffectTime * EffectTime + ScaleB * EffectTime + ScaleC;
	if ( DrawScale < 0.0 ) DrawScale = 0.0;

	ScaleGlow = GlowA * EffectTime * EffectTime + GlowB * EffectTime + GlowC;
	if ( ScaleGlow < 0.0 ) ScaleGlow = 0.0;


	// Destroy ?	
	if ( EffectTime > DestroyTime )
	{
			if ( bExplodeLoop ) EffectTime = 0.0;
			else Destroy();
	}

}


