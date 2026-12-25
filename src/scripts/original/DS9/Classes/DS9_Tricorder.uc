/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Tricorder
*
*  Author        Michel de Messieres
*
*  Date          00-11-00
*
*  Portability   Platform dependent (unreal)
*
*  Description	
*
*********************************************************************************/
class DS9_Tricorder extends DS9_TricorderAbstract;

#exec MESH C3DIMPORT MESH=DS9_Tricorder C3DFILE=MODELS\FedTricorder.c3d

#exec TEXTURE IMPORT NAME=DS9_TricorderHudTexture FILE=Textures\W_HandTricorder.flc GROUP="DS9_Icons" FLAGS=2 MIPS=OFF
#exec TEXTURE IMPORT NAME=I_DS9_Tricorder FILE=TEXTURES\i_Tricorder.flc GROUP="Icons" MIPS=OFF


#exec TEXTURE IMPORT NAME=DS9_PhaserRifleZoomCrosshair_TargetAcquired0 FILE=textures\DS9_FederationPhaserRifleZoomOverlay_TargetAcquired00.PCX GROUP="Icons" MIPS=OFF FLAGS=2 LODSET=2
#exec TEXTURE IMPORT NAME=DS9_PhaserRifleZoomCrosshair_TargetAcquired1 FILE=textures\DS9_FederationPhaserRifleZoomOverlay_TargetAcquired01.PCX GROUP="Icons" MIPS=OFF FLAGS=2 LODSET=2
#exec TEXTURE IMPORT NAME=DS9_PhaserRifleZoomCrosshair_TargetAcquired2 FILE=textures\DS9_FederationPhaserRifleZoomOverlay_TargetAcquired02.PCX GROUP="Icons" MIPS=OFF FLAGS=2 LODSET=2
#exec TEXTURE IMPORT NAME=DS9_PhaserRifleZoomCrosshair_TargetAcquired3 FILE=textures\DS9_FederationPhaserRifleZoomOverlay_TargetAcquired03.PCX GROUP="Icons" MIPS=OFF FLAGS=2 LODSET=2
#exec TEXTURE IMPORT NAME=DS9_PhaserRifleZoomCrosshair_TargetAcquired4 FILE=textures\DS9_FederationPhaserRifleZoomOverlay_TargetAcquired04.PCX GROUP="Icons" MIPS=OFF FLAGS=2 LODSET=2

#exec TEXTURE IMPORT NAME=DS9_PhaserRifleZoomOverlayInterlace    FILE=textures\DS9_FederationPhaserRifleZoomOverlay_Interlace.PCX GROUP="Icons" MIPS=OFF FLAGS=2 LODSET=2
#exec TEXTURE IMPORT NAME=DS9_PhaserRifleZoomOverlayRectangle    FILE=textures\DS9_FederationPhaserRifleZoomOverlay_Rectangle.PCX GROUP="Icons" MIPS=OFF FLAGS=2 LODSET=2
#exec TEXTURE IMPORT NAME=DS9_PhaserRifleZoomOverlayCenterFrame  FILE=textures\DS9_FederationPhaserRifleZoomOverlay_CenterFrame.PCX GROUP="Icons" MIPS=OFF FLAGS=2 LODSET=2
#exec TEXTURE IMPORT NAME=DS9_PhaserRifleZoomOverlayCenterCircle FILE=textures\DS9_FederationPhaserRifleZoomOverlay_CenterCircle.PCX GROUP="Icons" MIPS=OFF FLAGS=2 LODSET=2

#exec AUDIO IMPORT FILE=Sounds\tricorder_scan1.wav		NAME=H_TricorderScan	GROUP="HudSounds"

#exec AUDIO IMPORT FILE=Sounds\change_view_blip.wav		NAME=SndChangeView		GROUP="HudSounds"

/*****************************************************************************
  FUNCTION:     Fire
*****************************************************************************/
function Fire( float Value )
{
	Super.Fire( Value );
	PlaySound( ChangeView, Slot_None, 0.16, , , , true );
}


/*****************************************************************************
  STATE:        TurnOn
*****************************************************************************/
function TurnOn( optional bool bFromActivate )
{
	Super.TurnOn( bFromActivate );
	AmbientSound=Sound'H_TricorderScan';
	SoundVolume = 30;
}

/*****************************************************************************
  STATE:        TempScan
  DESCRIPTION:	For ensign
  REVISIONS:    99-09-16 Michel  -started-
*****************************************************************************/
function TempScan( float time )
{
	SetTimer( time, false );
	AmbientSound=Sound'H_TricorderScan';
	SoundVolume = 100;
	KillAmbientInThisTime = time;
}

/*****************************************************************************
  STATE:        defaultproperties
*****************************************************************************/
