/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FederationPhaserRifle
*
*  Author        Simon Hallam
*
*  Date          99-08-05
*
*  Portability   Platform dependent (unreal)
*
*  Description   The PhaserRifle weapon, primary fire button fires a phaser blast,
*                secondary fire button zooms in so shots are more precise.
*********************************************************************************/
class DS9_FederationPhaserRifle expands DS9_Weapon;

//var actor Thingy;

/****************************************************
Hud Overlay Textures
****************************************************/

#exec HUDTEXTURE NAME=S_BorderLT FILE=Textures\S_BorderLT01.flc	XP=0.1925	YP=0.19833333	Style=3 Justify=1
#exec HUDTEXTURE NAME=S_BorderRT FILE=Textures\S_BorderRT01.flc	XP=0.745	YP=0.19833333	Style=3 Justify=1
#exec HUDTEXTURE NAME=S_BorderLB FILE=Textures\S_BorderLB01.flc	XP=0.1925	YP=0.50166666	Style=3 Justify=1
#exec HUDTEXTURE NAME=S_BorderRB FILE=Textures\S_BorderRB01.flc	XP=0.745	YP=0.50166666	Style=3 Justify=1

#exec HUDTEXTURE NAME=S_HolderL FILE=Textures\S_HolderL01.flc	XP=0.2575	YP=0.785		Style=3 Justify=1
#exec HUDTEXTURE NAME=S_HolderR FILE=Textures\S_HolderR01.flc	XP=0.645	YP=0.785		Style=3 Justify=1

#exec HUDTEXTURE NAME=S_Center FILE=Textures\S_Center01.flc		XP=0.45625  YP=0.455		Style=3 Justify=1

#exec HUDTEXTURE NAME=S_BracketL FILE=Textures\S_BracketL01.flc	XP=0.2575   YP=0.445		Style=3 Justify=1
#exec HUDTEXTURE NAME=S_BracketR FILE=Textures\S_BracketR01.flc	XP=0.56		YP=0.445		Style=3 Justify=1

#exec HUDTEXTURE NAME=S_Meter FILE=Textures\S_Meter01.pcx		Style=3

#exec HUDTEXTURE NAME=S_NLight000 FILE=Textures\S_NLight000.pcx		Style=3
#exec HUDTEXTURE NAME=S_NLight010 FILE=Textures\S_NLight010.pcx		Style=3
#exec HUDTEXTURE NAME=S_NLight020 FILE=Textures\S_NLight020.pcx		Style=3
#exec HUDTEXTURE NAME=S_NLight030 FILE=Textures\S_NLight030.pcx		Style=3
#exec HUDTEXTURE NAME=S_NLight040 FILE=Textures\S_NLight040.pcx		Style=3
#exec HUDTEXTURE NAME=S_NLight050 FILE=Textures\S_NLight050.pcx		Style=3
#exec HUDTEXTURE NAME=S_NLight060 FILE=Textures\S_NLight060.pcx		Style=3
#exec HUDTEXTURE NAME=S_NLight070 FILE=Textures\S_NLight070.pcx		Style=3
#exec HUDTEXTURE NAME=S_NLight080 FILE=Textures\S_NLight080.pcx		Style=3
#exec HUDTEXTURE NAME=S_NLight090 FILE=Textures\S_NLight090.pcx		Style=3

#exec HUDTEXTURE NAME=S_NDark000 FILE=Textures\S_NDark000.pcx		Style=3
#exec HUDTEXTURE NAME=S_NDark010 FILE=Textures\S_NDark010.pcx		Style=3
#exec HUDTEXTURE NAME=S_NDark020 FILE=Textures\S_NDark020.pcx		Style=3
#exec HUDTEXTURE NAME=S_NDark030 FILE=Textures\S_NDark030.pcx		Style=3
#exec HUDTEXTURE NAME=S_NDark040 FILE=Textures\S_NDark040.pcx		Style=3
#exec HUDTEXTURE NAME=S_NDark050 FILE=Textures\S_NDark050.pcx		Style=3
#exec HUDTEXTURE NAME=S_NDark060 FILE=Textures\S_NDark060.pcx		Style=3
#exec HUDTEXTURE NAME=S_NDark070 FILE=Textures\S_NDark070.pcx		Style=3
#exec HUDTEXTURE NAME=S_NDark080 FILE=Textures\S_NDark080.pcx		Style=3
#exec HUDTEXTURE NAME=S_NDark090 FILE=Textures\S_NDark090.pcx		Style=3

var Texture DarkNumbers[11];
var Texture LightNumbers[11];

const Left_Meter_XP  = 0.2625;
const Meter_YP  = 0.74;
const Right_Meter_XP = 0.65;

const Meter_Spacing_XP = 0.0225;
const Meter_Spacing_YP = 0.00666666666;

const Left_Number_XP = 0.17125;
const Number_YP = 0.29833;
const Right_Number_XP = 0.81125;
const Right_Number_YP = 0.29833;

const Scan_Line_XP = 0.16;

const Number_Spacing_YP = 0.04;

#exec TEXTURE IMPORT NAME=S_ScanLine	FILE=Textures\S_ScanLine1.PCX		GROUP="Hud" MIPS=OFF FLAGS=2 LODSET=2
#exec TEXTURE IMPORT NAME=S_Static		FILE=Textures\S_Static01.flc		GROUP="Hud" MIPS=OFF FLAGS=2 LODSET=2
#exec TEXTURE IMPORT NAME=S_StaticLine	FILE=Textures\S_StaticLine01.flc	GROUP="Hud" MIPS=OFF FLAGS=2 LODSET=2

var bool bTriggeredHolders;

var int MeterValue[8];
var byte MeterUp[8];

var float LeftNumberIndex;   // 0 - 9
var float RightNumberIndex;  // 0 - 9

var bool bSniping;	// are we in sniper mode

var int TextCount;
var float StaticTime;
var float BlipDelay;

var float ScanLineYP;
var float ScanLineSpeed;	// percent of screen per second it moves

var actor CutSceneTarget;

var int AltFireOffCount;



/******************************* End Sniper Resources ******************************************/

//
// import the graphic resources we need
//
#exec MESH C3DIMPORT MESH=DS9_PhaserRifle C3DFILE=MODELS\DS9_FederationPhaserRifle.c3d

#exec TEXTURE IMPORT NAME=DS9_PhaserRifleZoomCrosshair_TargetAcquired0 FILE=textures\DS9_FederationPhaserRifleZoomOverlay_TargetAcquired00.PCX GROUP="Icons" MIPS=OFF FLAGS=2 LODSET=2
#exec TEXTURE IMPORT NAME=DS9_PhaserRifleZoomCrosshair_TargetAcquired1 FILE=textures\DS9_FederationPhaserRifleZoomOverlay_TargetAcquired01.PCX GROUP="Icons" MIPS=OFF FLAGS=2 LODSET=2
#exec TEXTURE IMPORT NAME=DS9_PhaserRifleZoomCrosshair_TargetAcquired2 FILE=textures\DS9_FederationPhaserRifleZoomOverlay_TargetAcquired02.PCX GROUP="Icons" MIPS=OFF FLAGS=2 LODSET=2
#exec TEXTURE IMPORT NAME=DS9_PhaserRifleZoomCrosshair_TargetAcquired3 FILE=textures\DS9_FederationPhaserRifleZoomOverlay_TargetAcquired03.PCX GROUP="Icons" MIPS=OFF FLAGS=2 LODSET=2
#exec TEXTURE IMPORT NAME=DS9_PhaserRifleZoomCrosshair_TargetAcquired4 FILE=textures\DS9_FederationPhaserRifleZoomOverlay_TargetAcquired04.PCX GROUP="Icons" MIPS=OFF FLAGS=2 LODSET=2

#exec TEXTURE IMPORT NAME=DS9_PhaserRifleZoomOverlayInterlace    FILE=textures\DS9_FederationPhaserRifleZoomOverlay_Interlace.PCX GROUP="Icons" MIPS=OFF FLAGS=2 LODSET=2
#exec TEXTURE IMPORT NAME=DS9_PhaserRifleZoomOverlayRectangle    FILE=textures\DS9_FederationPhaserRifleZoomOverlay_Rectangle.PCX GROUP="Icons" MIPS=OFF FLAGS=2 LODSET=2
#exec TEXTURE IMPORT NAME=DS9_PhaserRifleZoomOverlayCenterFrame  FILE=textures\DS9_FederationPhaserRifleZoomOverlay_CenterFrame.PCX GROUP="Icons" MIPS=OFF FLAGS=2 LODSET=2
#exec TEXTURE IMPORT NAME=DS9_PhaserRifleZoomOverlayCenterCircle FILE=textures\DS9_FederationPhaserRifleZoomOverlay_CenterCircle.PCX GROUP="Icons" MIPS=OFF FLAGS=2 LODSET=2

#exec TEXTURE IMPORT NAME=PhaserRifleHudTexture	FILE=Textures\W_FedRifle.flc GROUP="DS9_Icons" FLAGS=2 MIPS=OFF

//
// import the audio resources we need
//
#exec OBJ LOAD FILE=..\sounds\DS9_Defiant.uax

//#exec AUDIO IMPORT NAME=DS9_Audio_PhaserRifleZoomStart FILE=sounds\fpr_sniper_srvo_strt.wav
//#exec AUDIO IMPORT NAME=DS9_Audio_PhaserRifleZoomLoop  FILE=sounds\fpr_sniper_srvo_run.wav
//#exec AUDIO IMPORT NAME=DS9_Audio_PhaserRifleZoomEnd   FILE=sounds\fpr_sniper_srvo_off.wav

#exec AUDIO IMPORT NAME=DS9_Audio_PhaserRifleBeamFire1 FILE=sounds\DS9_FederationPhaserRifle_Fire_1.wav

#exec AUDIO IMPORT NAME=DS9_Audio_PhaserRifleBeamFireOverlay1 FILE=sounds\fed_phaser_rfl_fire_3.wav

//#exec AUDIO IMPORT NAME=DS9_Audio_PhaserRifleSniperFire1 FILE=sounds\DS9_fpr_alt_fire7.wav
#exec AUDIO IMPORT NAME=DS9_Audio_PhaserRifleSniperFire1 FILE=sounds\phsr_rfl_alt9.wav

#exec AUDIO IMPORT NAME=DS9_Audio_PhaserRifleSniperPowerUp1 FILE=sounds\FPR_sniper_wind.wav

#exec AUDIO IMPORT NAME=DS9_Audio_PhaserRiflePowerDown	FILE=sounds\DS9_fpr_staticend1.wav
#exec AUDIO IMPORT NAME=DS9_Audio_PhaserRiflePowerUp	FILE=sounds\DS9_fpr_staticend2.wav
#exec AUDIO IMPORT NAME=DS9_Audio_PhaserRifleHum		FILE=sounds\DS9_fpr_alt_hum1.wav
#exec AUDIO IMPORT NAME=DS9_Audio_PhaserTargetBlip		FILE=Sounds\select_blip_1.wav	

//
// variables this class sets up & manages itself (we'd make 'em private if we could)
//
var()  float   ReloadTime;
var()  float   TotalFireTimeIncludingPowerBuildup;

var()  float   AltDamage;
var()  float   AltAmmoUse;
var()  float   AltDamageRadius;
var()  float   AltMomentumTransfer;

var()  float   AmmoUseInitial;
var()  float   AmmoUseRate;

var  int     CrosshairIndex;
var  float   RangeToTarget;
var  float   PrevZoomLevel;

var  int	 BogusHudNumbers[3];

var  sound   AudioZoomOn;
var  sound   AudioZoomLoop;
var  sound   AudioZoomOff;
var  sound   AudioFireBeam1;
var  sound   AudioFireSniper1;
var  sound   AudioPowerUpSniper1;
var  sound   AudioPhaserRifleHum;
var  sound   AudioPhaserRiflePowerDown;
var  sound   AudioPhaserRiflePowerUp;
var  sound   AudioPhaserTargetBlip;
var  float   AmmoUsed;
var  float   StopFireTime;

var  bool    bWasEverActive;

var enum CROSSHAIRMODE
{
    CROSSHAIRMODE_NoTarget,
    CROSSHAIRMODE_TargetAcquired,

} CurrentCrosshairMode;                                     // determines the type of crosshair we'll see

enum	EPlayMode	
{
	PLAY_Stop,
	PLAY_Once,
	PLAY_Loop
};

var  texture ZoomTextureList[5];

var DS9_NoCollisionWeaponKludge fighter;	// kludge to hit fighter since it doesn't have collision

function PostBeginPlay()
{
    local DS9_NoCollisionWeaponKludge A;
 	ForEach AllActors(class'DS9_NoCollisionWeaponKludge', A)
		fighter = A;

	Super.PostBeginPlay();

//Thingy = Spawn(class'CTV_ParticleWhite', self);

    SetTimer(0.30, TRUE);
}

function CheckFireOnStrikeFighter()
{
	if( fighter != None )
		fighter.FiredOn( WeaponTipRotation );
}

/*****************************************************************************
  FUNCTION:     TriggerHud
*****************************************************************************/
function TriggerHud()
{
	local int i;

	SetFlick( Texture'S_BorderLT', Play_Once );
	SetFlick( Texture'S_BorderRT', Play_Once );
	SetFlick( Texture'S_BorderLB', Play_Once );
	SetFlick( Texture'S_BorderRB', Play_Once );
	SetFlick( Texture'S_Center',   Play_Once );
	SetFlick( Texture'S_BracketL', Play_Once );
	SetFlick( Texture'S_BracketR', Play_Once );

	SetFlick( Texture'S_HolderL',  Play_Stop );
	SetFlick( Texture'S_HolderR',  Play_Stop );

	bTriggeredHolders = False;

	TextCount = 0;

	ScanLineYP = -1;

	bCoversHud = True;
}

/*****************************************************************************
  FUNCTION:     TriggerHudPhase2
*****************************************************************************/
function TriggerHudPhase2()
{
	local FliTexture A, B;

	if( bTriggeredHolders )
		return;

	A = Texture'S_HolderL';
	B = Texture'S_BorderLT';

	if( B.Mode == Play_Stop )
	{
		SetFlick( Texture'S_HolderL',  Play_Once );
		SetFlick( Texture'S_HolderR',  Play_Once );
		bTriggeredHolders = True;
	}
}


/*****************************************************************************
  FUNCTION      GetScreenPosition
*****************************************************************************/
function GetScreenPosition( Canvas theCanvas, float XP, float YP, out float theX, out float theY )
{
	local float dx, dy;
	local float theScale;

	theScale = theCanvas.ClipX / 800.0;
	dx = ( 400  - XP * 800  ) * -1;
	dy = ( 300 - YP * 600 ) * -1;
	theX = dx * theScale + theCanvas.ClipX / 2;
	theY = dy * theScale + theCanvas.ClipY / 2;
}


/*****************************************************************************
  FUNCTION:     RenderScanLine
*****************************************************************************/
function RenderScanLine(canvas Canvas)
{
	local float XP;

	if( ScanLineYP < 0 )
	{
		AmbientSound = None;
		return;
	}

    AmbientSound = AudioPhaserRifleHum;
  	SoundVolume = 140;

	while( XP < 1 )
	{
		if( ScanLineYP >= 0 )
		{
			Texture'S_StaticLine'.SetHudData( XP, ScanLineYP, 3, 1 );
			Texture'S_StaticLine'.Draw( Canvas );
		}

		XP += Scan_Line_XP;
	}
}

/*****************************************************************************
  FUNCTION:     PostRender
*****************************************************************************/
simulated function PostRender(canvas Canvas)
{
    local int X, Y;

    Super.PostRender(Canvas);

	TriggerHudPhase2();

	++TextCount;

	if( Level.Player.bForceFirstPerson == false )
	{
		bSniping = False;
        bInstantHit = FALSE;
		return;
	}

	if( Pawn( TargetActor ) != None && Pawn( TargetActor ).Health > 0
		&& ( CTV_AiPawn( TargetActor ) == None || CTV_AiPawn( TargetActor ).bIsCloaked == False )
	)
		SetFlick( Texture'S_Center', Play_Loop );
	else
		SetFlick( Texture'S_Center', Play_Stop );

	bSniping = True;
    bInstantHit = TRUE;

	for( Y = 0; Y < Canvas.ClipY; Y += 128 )
	{
		for( X = 0; X < Canvas.ClipX; X += 128 )
		{
		    Canvas.SetPos( X, Y );
			Canvas.Style = ERenderStyle.STY_Translucent;

			if( StaticTime > 0 )
				Canvas.DrawIcon( Texture'S_Static', 1.0 );
			else
				Canvas.DrawIcon( Texture'S_ScanLine', 1.0 );
		}
	}

	Texture'S_BorderLT'.Draw( Canvas );
	Texture'S_BorderRT'.Draw( Canvas );
	Texture'S_BorderLB'.Draw( Canvas );
	Texture'S_BorderRB'.Draw( Canvas );
	Texture'S_Center'.  Draw( Canvas );
	Texture'S_BracketL'.Draw( Canvas );
	Texture'S_BracketR'.Draw( Canvas );

	if( bTriggeredHolders )
	{
		Texture'S_HolderL'. Draw( Canvas );
		Texture'S_HolderR'. Draw( Canvas );
	}

	if( bTriggeredHolders )
		DrawHudText( Canvas );

	if( Pawn( TargetActor ) != None && Pawn( TargetActor ).Health > 0 )
	{
		if( BlipDelay <= 0 )
			PlaySound( AudioPhaserTargetBlip , SLOT_Talk, 1,,,, TRUE );
		DrawHudMeters( Canvas );
	}

	DrawHudNumbers( Canvas );

	RenderScanLine( Canvas );

	DrawBogusHudNumbers( Canvas );
}

/*****************************************************************************
  FUNCTION      SetFlick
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
			if( theFlick.Mode != Play_Loop )
				theFlick.Mode = Play_Loop;
			break;
		case Play_Once:
			if( theFlick.Mode != Play_Once )
				theFlick.Mode = Play_Once;
			break;		
		case Play_Stop:
			if( theFlick.Mode != Play_Stop )
				theFlick.Mode = Play_Once;		// let it finish
			break;
	}
}

/*****************************************************************************
  FUNCTION:     DrawHudText
*****************************************************************************/
function DrawHudText( Canvas theCanvas )
{
	local float theX, theY;

	theCanvas.Font = theCanvas.Hud_Font_Sniper_Blue;

	GetScreenPosition( theCanvas, 0.25875, 0.1983333, theX, theY );
	theCanvas.SetPos( theX, theY );
	theCanvas.DrawScaledText( Left( "TYPE 3-A PHASER", TextCount ), theCanvas.ClipX / 800.0 );

	GetScreenPosition( theCanvas, 0.63875, 0.1983333, theX, theY );
	theCanvas.SetPos( theX, theY );
	theCanvas.DrawScaledText( Left( "MAGNIFICATION MODE", TextCount ), theCanvas.ClipX / 800.0 );
}

/*****************************************************************************
  FUNCTION:     DrawHudNumbers
*****************************************************************************/
function DrawHudNumbers( Canvas theCanvas )
{	
	local rotator r;
	r = Level.Player.OldCameraRotation;

	LeftNumberIndex = r.Yaw / 3276.8;
	RightNumberIndex = r.Pitch / 3276.8;

	while( LeftNumberIndex >= 20.0 )
		LeftNumberIndex -= 20.0;
	while( RightNumberIndex >= 20.0 )
		RightNumberIndex -= 20.0;

	while( LeftNumberIndex < 0 )
		LeftNumberIndex += 20;

	while( RightNumberIndex < 0 )
		RightNumberIndex += 20;

	DrawNumbers( LeftNumberIndex, Left_Number_XP, theCanvas );
	DrawNumbers( RightNumberIndex, Right_Number_XP, theCanvas );
}

/*****************************************************************************
  FUNCTION:     DrawBogusHudNumbers
*****************************************************************************/
function DrawBogusHudNumbers( Canvas theCanvas )
{
	local int i;

//
// <Simon 00-09-25> Debug test code for easily determining head shot accuracy
//
//    local vector HeadLocation;
//    local rotator TempRot;
//    local vector aX, aY, aZ;
//    local float ShotLineHeadDist;
//    local float theX, theY;
//    local int iShotLineHeadDist;
//
//    if(TargetActor != NONE && (DS9_PawnAi(TargetActor) != NONE) && !TargetActor.IsA('DS9_GrigariSentryDrone'))
//    {
//        TargetActor.C3DGetJointWorldPos('Bip01_Head', HeadLocation, TempRot);
//        GetAxes(TempRot, aX, aY, aZ);
//        HeadLocation += aX * -6.0;
//        ShotLineHeadDist = vsize(HeadLocation - WeaponTipLocation - (((HeadLocation - WeaponTipLocation) dot WeaponAxesX) * WeaponAxesX));
//        iShotLineHeadDist = ShotLineHeadDist;
//
//    	theCanvas.Font = theCanvas.Hud_Font_Sniper_Blue;
//	    GetScreenPosition( theCanvas, 0.05, 0.05, theX, theY );
//    	theCanvas.SetPos( theX, theY );
//	    theCanvas.DrawScaledText("ShotLineHeadDist = "$iShotLineHeadDist, theCanvas.ClipX / 800.0);
//    }

	BogusHudNumbers[0] = Level.Player.ZoomLevel * 999.0;
	BogusHudNumbers[1] = Level.Player.ZoomLevel - BogusHudNumbers[0];
	BogusHudNumbers[2] = BogusHudNumbers[1] * 0.5;

	theCanvas.SetPos( 0.60375 * theCanvas.ClipX, 0.4933333 * theCanvas.ClipY );

	theCanvas.Font = theCanvas.Hud_Font_Small_Dark_Blue;

	theCanvas.DrawScaledText(""$BogusHudNumbers[0], theCanvas.ClipX / 800.0 );
	theCanvas.CurY = 0.4933333 * theCanvas.ClipY;
	theCanvas.DrawScaledText("-", theCanvas.ClipX / 800.0 );
	theCanvas.CurY = 0.4933333 * theCanvas.ClipY;
	theCanvas.DrawScaledText(""$BogusHudNumbers[1], theCanvas.ClipX / 800.0 );
	theCanvas.CurY = 0.4933333 * theCanvas.ClipY;
	theCanvas.DrawScaledText("-", theCanvas.ClipX / 800.0 );
	theCanvas.CurY = 0.4933333 * theCanvas.ClipY;
	theCanvas.DrawScaledText(""$BogusHudNumbers[2], theCanvas.ClipX / 800.0 );
}

/*****************************************************************************
  FUNCTION:     DrawNumbers
*****************************************************************************/
function DrawNumbers( float fnum, float XP, Canvas Canvas )
{
	local int i;
	local int n;
	local int num, x;
	local float offsetY;
	local float YP;
	local float opacity;

	num = int( fnum );
	offsetY = fnum - num;
	offsetY *= Number_Spacing_YP;

	for( i = 0; i < 11; ++i )
	{
		if( i > 0 && i < 10 )
		{
			opacity = 1.0;
			YP = offsetY * -1;
		}
		else if( i == 0 )
		{
			opacity = 1 - Abs(offsetY / Number_Spacing_YP);
			YP = 0;
		}
		else if( i == 10 )
		{
			opacity = Abs(offsetY / Number_Spacing_YP);
			YP = Number_Spacing_YP * -1;
		}

		x = num - 5 + i;

		if( x < 0 )
			x += 20;
		if( x > 19 )
			x -= 20;

		if( x < 10 )
			n = x;
		else if( x == 10 )
			n = 0;
		else
			n = 20 - x;

		if( n < 0 || n > 9 )
			BroadCastMessage( "Bad n " $n $ " x: " $x $ " num: " $num );
		else

		if( i > 2 && i < 8 )
		{
			LightNumbers[n].SetHudData( XP, YP + Number_YP + i * Number_Spacing_YP, 3, 1 );
			LightNumbers[n].DrawOpaque( Canvas, Opacity );
		}
		else
		{
			DarkNumbers[n].SetHudData( XP, YP + Number_YP + i * Number_Spacing_YP, 3, 1 );
			DarkNumbers[n].DrawOpaque( Canvas, Opacity );	
		}
	}
}

/*****************************************************************************
  FUNCTION:     DrawHudMeters
*****************************************************************************/
function DrawHudMeters( Canvas theCanvas )
{
	local float XP, YP;
	local int i, slot;

	if( ( CTV_AiPawn( TargetActor ) != None && CTV_AiPawn( TargetActor ).bIsCloaked ) )
		return;

	for( slot = 0; slot < 8; ++slot )
	{
		if( slot < 4 )
			XP = Left_Meter_XP + Meter_Spacing_XP * slot;
		else
			XP = Right_Meter_XP + Meter_Spacing_XP * ( slot - 4 );

		YP = Meter_YP + Meter_Spacing_YP * 7;
	
		for( i = 0; i < MeterValue[ slot ]; ++i )
		{
			Texture'S_Meter'.SetHudData( XP, YP, 3, 1 );
			Texture'S_Meter'.Draw( theCanvas );	
			YP -= Meter_Spacing_YP;
		}

		if( FRand() < 0.9 )
		{
			if( MeterUp[ slot ] == 1 )
			{
				if( MeterValue[slot] > 7 )
					MeterUp[ slot ] = 0;
				else
					++MeterValue[ slot ];
			}
			else
			{
				if( MeterValue[slot] < 1 )
					MeterUp[ slot ] = 1;
				else
					--MeterValue[ slot ];
			}
		}
		else if( FRand() < 0.5 )
			MeterUp[ slot ] = 1;
		else
			MeterUp[ slot ] = 0;
	}
}

/*****************************************************************************
  FUNCTION:     Timer
  DESCRIPTION:
  REVISIONS:    00-20-07 Simon  -started-
*****************************************************************************/
//function Timer()
//{
//    if(Level.Player.Health <= 0)
//	{
//        bHidden = TRUE;
////        Mesh = NONE;
//	}
//    else
//    {
//        bHidden = FALSE;
//    }
////    else
////    {
////        Mesh=Mesh'DS9_PhaserRifle'
////    }
//}

/*****************************************************************************
  FUNCTION:     PlayFireBeamSound
  DESCRIPTION:
  REVISIONS:    99-09-20 Simon  -started-
*****************************************************************************/
function PlayFireBeamSound()
{
    PlaySound(AudioFireBeam1, SLOT_None, 1.0,,,, TRUE);
//    PlaySound(sound'DS9_Audio_PhaserRifleBeamFireOverlay1', SLOT_None, 1.0,,,, TRUE);
    PlaySound(sound'DS9_Audio_PhaserRifleBeamFireOverlay1', SLOT_None, 0.8,,,, TRUE);
}

/*****************************************************************************
  FUNCTION:     ProjectileFire
  DESCRIPTION:  spawns the projectile we'll fire & informs the target we're
                shooting at it
  REVISIONS:    99-08-13 Simon  -started-
*****************************************************************************/
function Projectile ProjectileFire(class<projectile> ProjClass, float ProjSpeed, bool bWarn)
{
    local Projectile Proj;

	Recoil();
    InformAIOfImenentFire();
    Proj = Spawn(ProjClass, self);
    Proj.PlayDummySound(1.0, 2403.0);

	if( Proj.IsA( 'DS9_BeamWeaponFX' ) )
		DS9_BeamWeaponFX(Proj).CutSceneTarget = CutSceneTarget;
    return Proj;
}

/*****************************************************************************
  FUNCTION:     CutSceneFire
  DESCRIPTION:
  REVISIONS:    00-10-29 Simon  -started-
*****************************************************************************/
function CutSceneFire(optional actor TargetActor)
{
	CutSceneTarget = TargetActor;
    StopFireTime = Level.TimeSeconds + 99.99;
    bStillFiring = TRUE;
    ProjectileFire(ProjectileClass, ProjectileSpeed, TRUE);
	GotoState('FireBeam');

//    Fire(0.0);
}

/*****************************************************************************
  FUNCTION:     Fire
  DESCRIPTION:
  REVISIONS:    99-09-16 Simon  -started-
                00-04-29 Simon  No longer references PlyrPwn
*****************************************************************************/
function Fire(float Value)
{
	if( AmmoType.AmmoAmount <= 0 )
	{
		PlayNoAmmoSound();
		return;
	}

	if( TargetActor != None && CTVE_Pawn( TargetActor ) != None && CTVE_Pawn( TargetActor ).bFriend )
		return;

	if(Level.Player.bForceFirstPerson)  // <Simon 00-10-26> Old method for determining whether we're in 1st person mode or not was no longer working in every case, this is the preferred method.
    {
        //
        // sniper mode
        //
        if(AmmoType.AmmoAmount > 0)
        {
            if(AmmoType.AmmoAmount < AltAmmoUse)
                AmmoType.UseAmmo(AmmoType.AmmoAmount);
            else
                AmmoType.UseAmmo(AltAmmoUse);

		    GotoState('FireSniper');
        }
    }
    else
    {
        //
        // beam mode
        //
        if((StopFireTime + ReloadTime) < Level.TimeSeconds && AmmoType.AmmoAmount > 0)
	    {
            StopFireTime = Level.TimeSeconds + 99.99;               // ensures we're not able to get a "double shot" in before the end of the first shot has finished

            if(AmmoType.AmmoAmount < AmmoUseInitial)
                AmmoType.UseAmmo(AmmoType.AmmoAmount);
            else
                AmmoType.UseAmmo(AmmoUseInitial);

            bStillFiring = TRUE;
            ProjectileFire(ProjectileClass, ProjectileSpeed, TRUE);
		    GotoState('FireBeam');
	    }
        else
            Level.Player.bFire = 0;
    }
}

/*****************************************************************************
  FUNCTION:     AltFire
  DESCRIPTION:  called when the player presses the anternate fire button,
                switches our state into AltFiring where we'll handle zooming
                in
  REVISIONS:    99-08-05 Simon  -started-
                00-04-29 Simon  No longer references PlyrPwn
*****************************************************************************/
function AltFire(float Value)
{
	local vector	EyePosition;
	local rotator	SniperRotation;

	if( bChangeWeapon )
		return; // something has just changed weapons so we should just chill

	AltFireOffCount = 0;

    Level.Player.ToggleZoom();                                  // let the baseclass handle toggling which way we're gonna zoom (in or out)
	if(Level.Player.bZooming)                                   // need to know which way we're zooming (in or out)
    {
        //
        // zooming in
        //
		if(Level.Player.bForceFirstPerson == FALSE)
			TriggerHud();

        PlaySound(AudioZoomOn, SLOT_None, 0.35, false, 600, 0.5, TRUE);
		PlaySound(AudioPhaserRiflePowerUp, SLOT_None, 0.1, false, 600, 0.5, TRUE);

        Level.Player.bForceFirstPerson = TRUE;
		// Adjust the players viewrotation to look where the weapon was looking
		if ( CTV_Weapon(Level.Player.Weapon).ProjectedCrossHair != None && !CTV_Weapon(Level.Player.Weapon).ProjectedCrosshair.bHidden )
		{
			EyePosition = Level.Player.Location;
			EyePosition.Z += Level.Player.EyeHeight;
			SniperRotation = rotator(CTV_Weapon(Level.Player.Weapon).TargetLocation-EyePosition);
			Level.Player.ViewRotation = SniperRotation;
			SniperRotation.Pitch = Level.Player.Rotation.Pitch;
			SniperRotation.Roll = Level.Player.Rotation.Roll;
			Level.Player.SetRotation(SniperRotation);
		}
        bOwnsCrossHair = TRUE;
        bHideWeapon = TRUE;
        GoToState('ZoomIn');
    }
    else
    {
        //
        // zooming out
        //
        PlaySound(AudioZoomOn, SLOT_None, 0.35, false, 600, 0.5, TRUE);
		PlaySound( AudioPhaserRiflePowerDown, SLOT_None, 0.1, false, 600, 0.5, TRUE );

		AmbientSound = None;
        Level.Player.bForceFirstPerson = FALSE;
        bOwnsCrossHair = FALSE;
        bHideWeapon = FALSE;
        GoToState('ZoomOut');
    }
}

/*****************************************************************************
  FUNCTION:     Tick
  DESCRIPTION:  displays the projected crosshair when were not in zoom mode
  REVISIONS:    99-08-26 Simon  -started-
*****************************************************************************/
function Tick(float DeltaTime)
{
	if( Level.Player.bAltFire == 0 )
		++AltFireOffCount;
	else
		AltFireOffCount = 0;

    Super.Tick(DeltaTime);

	if( bSniping )
	{
		if( BlipDelay < 0 )
			BlipDelay = 0.5;

		BlipDelay -= DeltaTime;

		StaticTime -= DeltaTime;
		if( ScanLineYP < 0 )
		{
			if( FRand() < 0.001 )
			{
				StaticTime = 0.2 + 0.2 * FRand();
				ScanLineYP = 0;	
			}
			if( FRand() < 0.001 )
				StaticTime = 0.2 + 0.2 * FRand();
		}
		else
		{
			ScanLineYP += ScanLineSpeed * DeltaTime;
			if( ScanLineYP > 1 )
				ScanLineYP = -1;
		}
		bCoversHud = True;
	}
	else
		bCoversHud = False;

	if( Level.Player.Weapon != self )
		AmbientSound = None;

    if(bHeldItem && (Level.Player.Weapon == Self || bWasEverActive))
    {
        bWasEverActive = TRUE;

        if(Level.Player.Weapon != Self && bSniping && Level.Player.Health > 0)
        {
            bSniping = FALSE;
        }
/*
        if(Level.Player.Health <= 0)
	    {
            bHidden = TRUE;
    	}
        else
        {
            if(Level.Player.Weapon == Self)
                bHidden = FALSE;
        }
*/
    }
}

/*****************************************************************************
  FUNCTION:     HolsterWeapon
*****************************************************************************/
function bool HolsterWeapon()
{
    ForceZoomOutOnWeaponSwitch();
	if(Level.Player.bForceFirstPerson)
		return false;
	return true;
}

/*****************************************************************************
  STATE:        PutDown
  DESCRIPTION:
  REVISIONS:    00-04-29 Simon  -started-
*****************************************************************************/
function bool PutDown()
{
    ForceZoomOutOnWeaponSwitch();
	bChangeWeapon = true;
    return TRUE;
}

/*****************************************************************************
  STATE:        ForceZoomOutOnWeaponSwitch
  DESCRIPTION:
  REVISIONS:    00-04-29 Simon  -started-
*****************************************************************************/
function ForceZoomOutOnWeaponSwitch()
{
    if(bSniping)
    {
        Level.Player.ToggleZoom();
	    AmbientSound = None;
        Level.Player.bForceFirstPerson = FALSE;
        bOwnsCrossHair = FALSE;
        PrevZoomLevel = -9999.99;
        bSniping = FALSE;
    }

    GotoState('Idle');
}

/*****************************************************************************
  STATE:        ZoomIn
  DESCRIPTION:  State stays current while the alternate fire button is held
  REVISIONS:    99-08-05 Simon  -started-
*****************************************************************************/
state ZoomIn
{
	function bool HolsterWeapon()
	{
		return false;
	}

	function AltFire(float Value)
	{
		AltFireOffCount = 0;
	}

    /*****************************************************************************
      FUNCTION:     Timer
      DESCRIPTION:
      REVISIONS:    99-08-05 Simon  -started-
                    00-04-29 Simon  No longer references PlyrPwn
    *****************************************************************************/
    function Timer()
    {
//        if(Level.Player.bAltFire == 0 || PrevZoomLevel == Level.Player.ZoomLevel || Level.Player.Health <= 0)
        if(( Level.Player.bAltFire == 0 && AltFireOffCount > 1 ) || PrevZoomLevel == Level.Player.ZoomLevel)
    	{
            //
            // we've stopped zooming
            //
            PlaySound(AudioZoomOff, SLOT_Talk, 0.35,,,, TRUE);
//            AmbientSound = AudioZoomOff;
            Level.Player.bAltFire = 0;
            Level.Player.StopZoom();
    		GoToState('Idle');
    	}
        else
            PrevZoomLevel = Level.Player.ZoomLevel;
    }

    /*****************************************************************************
      FUNCTION:     Fire
      DESCRIPTION:  wanna be able to fire the weapon as we're zooming in
      REVISIONS:    99-08-13 Simon  -started-
                    00-04-29 Simon  No longer references PlyrPwn
    *****************************************************************************/
	function Fire(float F)
	{
	    PlaySound(AudioZoomOff, SLOT_Talk, 0.35,,,, TRUE); // stop zoom sound
//        AmbientSound = AudioZoomOff;
	    Level.Player.bAltFire = 0;
        Level.player.StopZoom();
		Global.Fire(0);
	}

Begin:

    StaticTime = 0.2 + 0.2 * FRand();

    PrevZoomLevel = -9999.99;
    SetTimer(0.10, TRUE);
    Sleep(0.08);
    PlaySound(AudioZoomLoop, SLOT_Talk, 0.8,,,, TRUE);
//    AmbientSound = AudioZoomLoop;
}

/*****************************************************************************
  STATE:        ZoomOut
  DESCRIPTION:
  REVISIONS:    99-08-05 Simon  -started-
*****************************************************************************/
state ZoomOut
{	
  	function AltFire(float Value)
	{
	}

	function bool HolsterWeapon()
	{
		return false;
	}

    /*****************************************************************************
      FUNCTION:     Timer
      DESCRIPTION:
      REVISIONS:    99-08-05 Simon  -started-
                    00-04-29 Simon  No longer references PlyrPwn
    *****************************************************************************/
    function Timer()
    {
	    if(PrevZoomLevel == Level.Player.ZoomLevel)
        {
            PlaySound(AudioZoomOff, SLOT_Talk, 0.35,,,, TRUE);
//            AmbientSound = AudioZoomOff;
            Level.Player.bAltFire = 0;
    		GoToState('Idle');
        }
        else
            PrevZoomLevel = Level.Player.ZoomLevel;
    }

    /*****************************************************************************
      FUNCTION:     Fire
      DESCRIPTION:  wanna be able to fire the weapon as we're zooming in
      REVISIONS:    99-08-13 Simon  -started-
                    00-04-29 Simon  No longer references PlyrPwn
    *****************************************************************************/
	function Fire(float F)
	{
        PlaySound(AudioZoomOff, SLOT_Talk, 0.35,,,, TRUE);
//        AmbientSound = AudioZoomOff;
        Level.Player.bAltFire = 0;
		Global.Fire(0);
	}

Begin:

    PrevZoomLevel = -9999.99;
    SetTimer(0.10, TRUE);
    Sleep(0.08);
    PlaySound(AudioZoomLoop, SLOT_Talk, 500,,,, TRUE);
//    AmbientSound = AudioZoomLoop;
}

/*****************************************************************************
  STATE:        FireBeam
  DESCRIPTION:
  REVISIONS:    99-09-16 Simon  -started-
*****************************************************************************/
state FireBeam
{
    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:  use up the ammo
      REVISIONS:    99-09-19 Simon  -started-
                    00-04-29 Simon  No longer references PlyrPwn
    *****************************************************************************/
//	function Tick(float DeltaTime)
//	{
//        Global.Tick(DeltaTime);
//
//        AmmoUsed += AmmoUseRate * DeltaTime;
//        if(AmmoUsed >= 1.0)
//        {
//            AmmoType.UseAmmo(AmmoUsed);
//            AmmoUsed -= int(AmmoUsed);
//        }
//
//    	if(AmmoType.AmmoAmount <= 0 || Level.Player == None || Level.Player.bFire == 0)
//    	{
//            Level.Player.bFire = 0;
//    		GoToState('Idle');
//    	}
//	}

    /*****************************************************************************
      FUNCTION:     Timer
      DESCRIPTION:  time to stop firing
      REVISIONS:    99-09-19 Simon  -started-
                    00-04-29 Simon  No longer references PlyrPwn
    *****************************************************************************/
    function Timer()
    {
        Level.Player.bFire = 0;
		GoToState('Idle');
    }

    /*****************************************************************************
      FUNCTION:     EndState
      DESCRIPTION:  Ensure the beam effect knows it should stop now
      REVISIONS:    00-01-28 Simon  -started-
    *****************************************************************************/
    event EndState()
    {
        bStillFiring = FALSE;
        StopFireTime = Level.TimeSeconds;
    }

Begin:

	CheckFireOnStrikeFighter();
	RecordFireTime();
    AmmoUsed = 0;
    SetTimer(TotalFireTimeIncludingPowerBuildup, TRUE);
    PlayFireBeamSound();
}

/*****************************************************************************
  FUNCTION:     InstantAltHit
  DESCRIPTION:
  REVISIONS:    ??-??-?? Simon  -started-
*****************************************************************************/
function InstantAltHit()
{
    local CTVE_MultiMesh MM;
    local float HitHeightFactor;
    local float HeadShotThreshold, FootShotThreshold;
    local float RangeToTarget;
    local float rnd;
    local actor BeamParticle;
    local int i;
	local PointRegion ImpactRegion;
    local vector HeadLocation;
    local vector FootLocation;
    local float ShotLineHeadDist;
    local rotator TempRot;

    local vector aX, aY, aZ;

    StaticTime = 0.5 + 0.5 * FRand();

//broadcastmessage("InstantAltHit");
    if(TargetActor != None)
    {
        AltDamage = 35.0;

//broadcastmessage("TargetActor != NONE, DS9_PawnAi(TargetActor) != NONE = "$DS9_PawnAi(TargetActor) != NONE);
//broadcastmessage("TargetActor = "$TargetActor);
	    if((DS9_PawnAi(TargetActor) != NONE) && !TargetActor.IsA('DS9_GrigariSentryDrone'))
        {
            TargetActor.C3DGetJointWorldPos('Bip01_Head', HeadLocation, TempRot);
            GetAxes(TempRot, aX, aY, aZ);
            HeadLocation += aX * -6.0;

            ShotLineHeadDist = vsize(HeadLocation - WeaponTipLocation - (((HeadLocation - WeaponTipLocation) dot vector(WeaponTipRotation)) * vector(WeaponTipRotation)));

//broadcastmessage("ShotLineHeadDist = "$ShotLineHeadDist);
//broadcastmessage("HeadLocation - FootLocation = "$vsize(HeadLocation - FootLocation));
//broadcastmessage("ShotLineHeadFootRatio = "$(ShotLineHeadDist / vsize(HeadLocation - FootLocation)));

            if(ShotLineHeadDist > 8.0)
            {
                TargetActor.C3DGetJointWorldPos('Bip01_L_Foot', FootLocation, TempRot);

                if((ShotLineHeadDist / vsize(HeadLocation - FootLocation)) < 0.5)
                {
                    AltDamage = 20.0;
//broadcastmessage("mid shot");
                }
                else
                {
                    AltDamage = 10.0;
//broadcastmessage("low shot");
                }
            }
            else
            {
//broadcastmessage("head shot");
            }
        }

        TargetActor.TakeDamage(AltDamage, Level.Player, TargetLocation, TargetNormal * AltMomentumTransfer, 'Disintigrated');

        SpawnDecal(TargetLocation,
                   Rotator(TargetNormal),
                   class'DS9_FederationPhaserRifleImpactMark'.default.Skin,
                   class'DS9_FederationPhaserRifleImpactMark'.default.DrawScale);
    }

    Spawn(class'DS9_SniperImpactFX', Level.Player,, TargetLocation + TargetNormal, Rotator(TargetNormal));

	if(TargetActor != None &&
       TargetActor != Level.Player &&
       TargetActor.IsA('pawn') &&
       Pawn(TargetActor).Health <= 0 &&
       !TargetActor.IsA('DS9_TurretController'))
	{
		Spawn(class'DS9_DisintigrationFX', TargetActor);
	}

    Spawn(class'DS9_SniperMuzzleFlash', self,, location, rotation);

    RangeToTarget = vsize(TargetLocation - WeaponTipLocation);

    BeamParticle = Spawn(class'DS9_FederationPhaserRifleFXBeamParticle', self);

    for(i = 0; i < RangeToTarget * 0.01; i++)
    {
        MM = BeamParticle.NewMultiMesh();

        rnd = FRand();
        MM.Location = TargetLocation - WeaponAxesX * RangeToTarget * rnd;
        MM.Location.Z -= rnd * 32.0;
        MM.Location += VRand() * 2.0;
        MM.Velocity = WeaponAxesX * 2000.0;
        MM.Acceleration = vect(0.0, 0.0, 0.0);
        MM.ScaleGlow = (FRand() * 0.40) + 0.50;
        MM.DrawScale = (FRand() * 0.20) + 0.30;
        MM.Lifespan = FRand() * 0.7 + 0.60;
    }
}

/*****************************************************************************
  STATE:        FireSniper
  DESCRIPTION:
  REVISIONS:    99-09-16 Simon  -started-
                00-04-29 Simon  No longer references PlyrPwn
*****************************************************************************/
state FireSniper
{
	function Fire(float Value)
	{
	}
	function AltFire(float Value)
	{
	}

Begin:

	CheckFireOnStrikeFighter();

    //
    // play powering up sound here
    //
    PlaySound(AudioFireSniper1, SLOT_None, 1.0, TRUE, 1000,, TRUE);
    InstantAltHit();
	RecordFireTime();
    Sleep(0.15);
    PlaySound(AudioPowerUpSniper1, SLOT_None, 0.6, TRUE, 1000,, TRUE);
    PlayDummySound(1.0, 1024);
    Sleep(0.25);

    Level.Player.bFire = 0;
    GoToState('Idle');
}

/*****************************************************************************
  STATE:        Idle
  DESCRIPTION:
  REVISIONS:    99-08-09 Simon  -started-
*****************************************************************************/
state Idle
{
	function bool HolsterWeapon()
	{
		return Global.HolsterWeapon();
	}

	function bool PutDown()
	{
		return Global.PutDown();
	}

    /*****************************************************************************
      FUNCTION:     Timer
      DESCRIPTION:
      REVISIONS:    99-08-05 Simon  -started-
                    00-04-29 Simon  No longer references PlyrPwn
    *****************************************************************************/
//    function Timer()
//    {
//        if(Level.Player.Health <= 0)
//    	{
//            Mesh = NONE;
//    	}
//    }
//
//Begin:
//
//    SetTimer(0.30, TRUE);
}

//
//
//
