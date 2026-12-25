/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTVE_Question
*
*  Author        Gary Priest
*
*  Date          99-30-12
*
*  Portability   Platform dependent (unreal)
*
*  Description   Question mark actor that holds temporary level information
*
*********************************************************************************/

class CTVE_Question expands Info;

#exec TEXTURE IMPORT NAME=QuestionIcon FILE=Textures\CTVE_qmark.pcx

var() string Message;

event Touch(actor Other)
{
	if ( Other.IsA('CTVE_PlayerPawn') )
		bHidden = True;
}

event UnTouch(actor Other)
{
	if ( Other.IsA('CTVE_PlayerPawn') )
		bHidden = False;
}

defaultproperties
{
      Message="Add your text here"
      bHidden=False
      Style=2
      Texture=Texture'Engine.QuestionIcon'
      bUnlit=True
      CollisionRadius=25.000000
      CollisionHeight=25.000000
      bCollideActors=True
}
