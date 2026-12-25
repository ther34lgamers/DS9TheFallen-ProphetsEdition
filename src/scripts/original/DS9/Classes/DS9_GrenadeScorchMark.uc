/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_GrenadeScorchMark
*
*  Author        Michel de Messieres
*
*  Date          99-08-18
*
*  Portability   Platform dependent (unreal)
*
*  Description
*
*********************************************************************************/
class DS9_GrenadeScorchMark expands CTV_Quad;

#exec TEXTURE IMPORT NAME=DS9_GrenadeScorchMark FILE=Textures\GrenadeScorchMark01.PCX

/*****************************************************************************
  STATE:        Tick
*****************************************************************************/
function Tick( float DeltaTime )
{
   DrawScale = LifeSpan / Default.LifeSpan;
}

//*******************
auto state Alive
//*******************
{
	function Tick( float deltaTime )
	{
		Global.Tick( deltaTime );
	}
}

//*******************
state Die
//*******************
{
}


