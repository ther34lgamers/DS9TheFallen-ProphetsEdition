//=============================================================================
// CTVE_EXP_Smoke
//
// Native to load the textures in the physic states
//
//=============================================================================
class CTVE_EXP_Smoke extends CTVE_Sprite
	native;

var Texture Tex[5];
var Texture FadeTex[14];
var Texture TranslucentTex[5];

#exec TEXTURE IMPORT NAME=CTVE_EXP_Smoke_01 FILE=Textures\NewSPN01.pcx
#exec TEXTURE IMPORT NAME=CTVE_EXP_Smoke_02 FILE=Textures\NewSPN02.pcx
#exec TEXTURE IMPORT NAME=CTVE_EXP_Smoke_03 FILE=Textures\NewSPN03.pcx
#exec TEXTURE IMPORT NAME=CTVE_EXP_Smoke_04 FILE=Textures\NewSPN04.pcx
#exec TEXTURE IMPORT NAME=CTVE_EXP_Smoke_05 FILE=Textures\NewSPN05.pcx

#exec TEXTURE IMPORT NAME=CTVE_EXP_Smoke_T_01 FILE=Textures\NewST01.pcx
#exec TEXTURE IMPORT NAME=CTVE_EXP_Smoke_T_02 FILE=Textures\NewST02.pcx
#exec TEXTURE IMPORT NAME=CTVE_EXP_Smoke_T_03 FILE=Textures\NewST03.pcx
#exec TEXTURE IMPORT NAME=CTVE_EXP_Smoke_T_04 FILE=Textures\NewST04.pcx
#exec TEXTURE IMPORT NAME=CTVE_EXP_Smoke_T_05 FILE=Textures\NewST05.pcx

#exec TEXTURE IMPORT NAME=CTVE_EXP_Fade_01 FILE=Textures\NewSPF01.pcx
#exec TEXTURE IMPORT NAME=CTVE_EXP_Fade_02 FILE=Textures\NewSPF02.pcx
#exec TEXTURE IMPORT NAME=CTVE_EXP_Fade_03 FILE=Textures\NewSPF03.pcx
#exec TEXTURE IMPORT NAME=CTVE_EXP_Fade_04 FILE=Textures\NewSPF04.pcx
#exec TEXTURE IMPORT NAME=CTVE_EXP_Fade_05 FILE=Textures\NewSPF05.pcx
#exec TEXTURE IMPORT NAME=CTVE_EXP_Fade_06 FILE=Textures\NewSPF06.pcx
#exec TEXTURE IMPORT NAME=CTVE_EXP_Fade_07 FILE=Textures\NewSPF07.pcx
#exec TEXTURE IMPORT NAME=CTVE_EXP_Fade_08 FILE=Textures\NewSPF08.pcx
#exec TEXTURE IMPORT NAME=CTVE_EXP_Fade_09 FILE=Textures\NewSPF09.pcx
#exec TEXTURE IMPORT NAME=CTVE_EXP_Fade_10 FILE=Textures\NewSPF10.pcx
#exec TEXTURE IMPORT NAME=CTVE_EXP_Fade_11 FILE=Textures\NewSPF11.pcx
#exec TEXTURE IMPORT NAME=CTVE_EXP_Fade_12 FILE=Textures\NewSPF12.pcx
#exec TEXTURE IMPORT NAME=CTVE_EXP_Fade_13 FILE=Textures\NewSPF13.pcx
#exec TEXTURE IMPORT NAME=CTVE_EXP_Fade_14 FILE=Textures\NewSPF14.pcx

defaultproperties
{
      Tex=Texture'Engine.CTVE_EXP_Smoke_01'
      Tex(1)=Texture'Engine.CTVE_EXP_Smoke_02'
      Tex(2)=Texture'Engine.CTVE_EXP_Smoke_03'
      Tex(3)=Texture'Engine.CTVE_EXP_Smoke_04'
      Tex(4)=Texture'Engine.CTVE_EXP_Smoke_05'
      FadeTex=Texture'Engine.CTVE_EXP_Fade_01'
      FadeTex(1)=Texture'Engine.CTVE_EXP_Fade_02'
      FadeTex(2)=Texture'Engine.CTVE_EXP_Fade_03'
      FadeTex(3)=Texture'Engine.CTVE_EXP_Fade_04'
      FadeTex(4)=Texture'Engine.CTVE_EXP_Fade_05'
      FadeTex(5)=Texture'Engine.CTVE_EXP_Fade_06'
      FadeTex(6)=Texture'Engine.CTVE_EXP_Fade_07'
      FadeTex(7)=Texture'Engine.CTVE_EXP_Fade_08'
      FadeTex(8)=Texture'Engine.CTVE_EXP_Fade_09'
      FadeTex(9)=Texture'Engine.CTVE_EXP_Fade_10'
      FadeTex(10)=Texture'Engine.CTVE_EXP_Fade_11'
      FadeTex(11)=Texture'Engine.CTVE_EXP_Fade_12'
      FadeTex(12)=Texture'Engine.CTVE_EXP_Fade_13'
      FadeTex(13)=Texture'Engine.CTVE_EXP_Fade_14'
      TranslucentTex=Texture'Engine.CTVE_EXP_Smoke_T_01'
      TranslucentTex(1)=Texture'Engine.CTVE_EXP_Smoke_T_02'
      TranslucentTex(2)=Texture'Engine.CTVE_EXP_Smoke_T_03'
      TranslucentTex(3)=Texture'Engine.CTVE_EXP_Smoke_T_04'
      TranslucentTex(4)=Texture'Engine.CTVE_EXP_Smoke_T_05'
      Style=4
      Texture=Texture'Engine.CTVE_EXP_Smoke_01'
      AmbientGlow=255
}
