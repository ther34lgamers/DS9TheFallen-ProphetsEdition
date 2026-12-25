/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_SecurityCardLight
*
*  Author        Michel de Messieres
*
*  Date          00-03-02
*
*  Portability   Platform dependent (unreal)
*
*  Description   
*
*********************************************************************************/

/*********************************************************************************

								Alarm System Insructions

						Please see DS9_SecurityCardDevice for Instructions

*************************************************************************************/

class DS9_SecurityCardLight expands Decoration;

#exec MESH C3DIMPORT MESH=DS9_SecurityCardLight C3DFILE=MODELS\ARD_AlarmLight.c3d
#exec TEXTURE IMPORT NAME=DS9_SecurityCardLight_Flick FILE=Textures\AL_B.FLC
#exec MESHMAP NEW MESHMAP=DS9_SecurityCardLight MESH=DS9_SecurityCardLight
#exec MESHMAP SETTEXTURE MESHMAP=DS9_SecurityCardLight NUM=0 TEXTURE=DS9_SecurityCardLight_Flick

var( DS9_SecurityCardLight ) int   LevelCode;		// 1,2,3 or any

/*************************************************************************************
  Data that really shouldn't be here but we can't access in FliTexture.uc
**************************************************************************************/
enum	EPlayMode	// these should match those in FliTexture.uc
{
	PLAY_Stop,
	PLAY_Once,
	PLAY_Loop,
	Play_Stop_Immediate
};

function PostBeginPlay()
{
	SetFlickSpeed( Texture'DS9_SecurityCardLight_Flick', 0.33 );	
	Off();		// don't play yet
	FlickFirstFrameDefault( Texture'DS9_SecurityCardLight_Flick' );
}

function On()
{
	SetFlick( Texture'DS9_SecurityCardLight_Flick', Play_Loop );
}

function Off()
{
	SetFlick( Texture'DS9_SecurityCardLight_Flick', Play_Stop );
}


/*****************************************************************************
  FUNCTION      SetFlickSpeed
  DESCRIPTION:  
  REVISIONS:    99-09-13 Michel  -started-
*****************************************************************************/
function SetFlickSpeed( Texture theTex, float newRate )
{
	local FliTexture theFlick;

	theFlick = FliTexture( theTex );
	if( theFlick == None )
		return;

	theFlick.Rate = newRate;
}

function FlickFirstFrameDefault( Texture theTex )
{
	local FliTexture theFlick;

	theFlick = FliTexture( theTex );
	if( theFlick == None )
		return;

	theFlick.bFinishAtEnd = 0;
}

/*****************************************************************************
  FUNCTION      SetFlick
  DESCRIPTION:  
  REVISIONS:    99-09-13 Michel  -started-
*****************************************************************************/
function SetFlick( Texture theTex, EPlayMode mode )
{
	local FliTexture theFlick;

	theFlick = FliTexture( theTex );
	if( theFlick == None )
		return;

	switch( mode )
	{
		case Play_Loop:
				theFlick.Mode = Play_Loop;
			break;
		case Play_Once:
				theFlick.Mode = Play_Once;
			break;		
		case Play_Stop:
			if( theFlick.Mode != Play_Stop )
				theFlick.Mode = Play_Once;		// let it finish
			break;
		case Play_Stop_Immediate:
				theFlick.Mode = Play_Stop;	
			break;
	}
}

