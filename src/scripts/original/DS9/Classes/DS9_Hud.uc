/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class        DS9_Hud
*
*  Author        Michel de Messieres
*
*  Date          99-09-29
*
*  Portability   Platform dependent (unreal)
*
*  Description	 Basic Hud for DS9
*********************************************************************************/
class DS9_Hud expands CTV_HUD;

/*************************************************************************************
			
						Info Pad & Menu System

***************************************************************************************/



// map text


#exec HUDTEXTURE NAME=OM_PSD_Dot01			FILE=Textures\OM_PSD_Dot01.pcx			Justify=1
#exec HUDTEXTURE NAME=OM_PSD_Bracket01		FILE=Textures\OM_PSD_Bracket01.pcx		Justify=1
#exec HUDTEXTURE NAME=OM_PSD_Arrow02		FILE=Textures\OM_PSD_Arrow02.pcx		Justify=1
#exec HUDTEXTURE NAME=OM_PSD_Arrow01		FILE=Textures\OM_PSD_Arrow01.pcx		Justify=1
#exec HUDTEXTURE NAME=OM_PSB_Dot01			FILE=Textures\OM_PSB_Dot01.pcx			Justify=1
#exec HUDTEXTURE NAME=OM_PLD_Dot01			FILE=Textures\OM_PLD_Dot01.pcx			Justify=1
#exec HUDTEXTURE NAME=OM_PLD_Bracket01		FILE=Textures\OM_PLD_Bracket01.pcx		Justify=1
#exec HUDTEXTURE NAME=OM_PLD_Arrow01		FILE=Textures\OM_PLD_Arrow01.pcx		Justify=1
#exec HUDTEXTURE NAME=OM_PLB_Dot01			FILE=Textures\OM_PLB_Dot01.pcx			Justify=1
#exec HUDTEXTURE NAME=OM_OSD_Dot01			FILE=Textures\OM_OSD_Dot01.pcx			Justify=1
#exec HUDTEXTURE NAME=OM_OSD_Bracket01		FILE=Textures\OM_OSD_Bracket01.pcx		Justify=1
#exec HUDTEXTURE NAME=OM_OSB_Dot01			FILE=Textures\OM_OSB_Dot01.pcx			Justify=1
#exec HUDTEXTURE NAME=OM_OLD_Dot01			FILE=Textures\OM_OLD_Dot01.pcx			Justify=1
#exec HUDTEXTURE NAME=OM_OLD_Bracket		FILE=Textures\OM_OLD_Bracket.pcx		Justify=1
#exec HUDTEXTURE NAME=OM_OLB_Dot01			FILE=Textures\OM_OLB_Dot01.pcx			Justify=1




#exec OBJ LOAD FILE=..\sounds\DS9_Defiant.uax
#exec OBJ LOAD FILE=..\sounds\Music.uax

var int OriginalMasterVolume;
var float FadingVolume;

var float Map_Arrow1_YP;
var float Map_Arrow2_YP;
var float Map_Arrow3_YP;
var float Map_Arrow4_YP;

var float Map_Arrow1_Dest_YP;
var float Map_Arrow2_Dest_YP;
var float Map_Arrow3_Dest_YP;
var float Map_Arrow4_Dest_YP;

const Map_Arrow_Min_YP = 0.145;
const Map_Arrow_Max_YP = 0.23;
const Map_Arrow_XP1 = 0.19875;
const Map_Arrow_XP2 = 0.79125;

var float MenuBracketPhase;
var string FocusString;

var float WaitListChange;

// map coords for the various key spots
const X_HasTerral = 251;
const Y_HasTerral = 110;

const X_Bajor = 285;
const Y_Bajor = 233;

const X_Jerrado = 304;
const Y_Jerrado = 214;

const X_ShipYard = 197;
const Y_ShipYard = 237;

const X_SR3 = 184;
const Y_SR3 = 292;

const X_DS9 = 325;
const Y_DS9 = 274;

const X_ScienceVessel = 313;
const Y_ScienceVessel = 303;

const X_Arduria = 214;
const Y_Arduria = 244;

const X_Cardassia = 217;
const Y_Cardassia = 204;

const X_Wormhole = 341;
const Y_Wormhole = 275;

const X_Badlands = 284;
const Y_Badlands = 90;

const X_DenoriosBelt = 377;
const Y_DenoriosBelt = 246;

// confirmation screen / message screen

#exec HUDTEXTURE NAME=TB_BM01		FILE=Textures\TB_BM01.pcx		Justify=1
#exec HUDTEXTURE NAME=TB_BM02		FILE=Textures\TB_BM02.pcx		Justify=1
#exec HUDTEXTURE NAME=TB_BM03		FILE=Textures\TB_BM03.pcx		Justify=1
#exec HUDTEXTURE NAME=TB_Button01	FILE=Textures\TB_Button01.pcx	Justify=1
#exec HUDTEXTURE NAME=TB_Button02	FILE=Textures\TB_Button02.pcx	Justify=1
#exec HUDTEXTURE NAME=TB_BR01		FILE=Textures\TB_BR01.pcx		Justify=1
#exec HUDTEXTURE NAME=TB_BL01		FILE=Textures\TB_BL01.pcx		Justify=1

var string DesiredURL;

// confirmation data
var string ConfirmationString;
var bool bShowConfirmation;
var bool bSelectYes;	// is yes selected
var localized string ConfirmQuitString;
var localized string ConfirmDeleteString;
var localized string ConfirmNewGameString;
var localized string ConfirmLoadGameString;
var localized string ConfirmYesString;
var localized string ConfirmNoString;

var localized string NoQuickSaveGame;

var localized string ChoosePlayGameString;
var localized string ChooseTrainingString;

var bool bConfirmationPaused;

var localized string AllObjectivesCompletedString;
var localized string ObjectivesTitleString;

var string SelectedLoadFileName;		// save it so we can confirm it

const Confirm_BorderHeight = 95.0;
const Confirm_BarHeight = 11.0; 

var float delayHudSound;
var string delayedHudString;

var bool bCanScrollLogDown, bCanScrollLogUp;

var bool bGotKeyEvent;

var float BlockEventsTime;

var bool bSoftwareMode;

var float ShowIntroMenuTime;

var vector LastBeamDownSpot;

var enum EConfirmCode
{
	CC_Quit,
	CC_NewGame,
	CC_LoadGame,
	CC_Delete,
	CC_QuickLoad
} ConfirmCode;

// pop up objectives
#exec HUDTEXTURE NAME=H_OBJ_Light01		FILE=Textures\H_OBJ_Light01.pcx		Justify=1
#exec HUDTEXTURE NAME=H_OBJ_Dark01		FILE=Textures\H_OBJ_Dark01.pcx		Justify=1


// map
#exec HUDTEXTURE NAME=OM_Back01		FILE=Textures\OM_Back01.pcx		Justify=1
#exec HUDTEXTURE NAME=OM_Back02		FILE=Textures\OM_Back02.pcx		Justify=1
#exec HUDTEXTURE NAME=OM_Back03		FILE=Textures\OM_Back03.pcx		Justify=1
#exec HUDTEXTURE NAME=OM_Back04		FILE=Textures\OM_Back04.pcx		Justify=1
#exec HUDTEXTURE NAME=OM_Back05		FILE=Textures\OM_Back05.pcx		Justify=1
#exec HUDTEXTURE NAME=OM_Back06		FILE=Textures\OM_Back06.pcx		Justify=1
#exec HUDTEXTURE NAME=OM_Back07		FILE=Textures\OM_Back07.pcx		Justify=1
#exec HUDTEXTURE NAME=OM_Back08		FILE=Textures\OM_Back08.pcx		Justify=1
#exec HUDTEXTURE NAME=OM_Back09		FILE=Textures\OM_Back09.pcx		Justify=1
#exec HUDTEXTURE NAME=OM_Back10		FILE=Textures\OM_Back10.pcx		Justify=1

#exec HUDTEXTURE NAME=OM_BackS01	FILE=Textures\OM_BackS01.pcx	Justify=1
#exec HUDTEXTURE NAME=OM_BackS02	FILE=Textures\OM_BackS02.pcx	Justify=1
#exec HUDTEXTURE NAME=OM_BackS03	FILE=Textures\OM_BackS03.pcx	Justify=1
#exec HUDTEXTURE NAME=OM_BackS04	FILE=Textures\OM_BackS04.pcx	Justify=1
#exec HUDTEXTURE NAME=OM_BackS05	FILE=Textures\OM_BackS05.pcx	Justify=1
#exec HUDTEXTURE NAME=OM_BackS06	FILE=Textures\OM_BackS06.pcx	Justify=1

#exec HUDTEXTURE NAME=OM_SideBar01	FILE=Textures\OM_SideBar01.pcx	XP=0.18		YP=0.103333	Style=3	Justify=1
#exec HUDTEXTURE NAME=OM_SideBar02	FILE=Textures\OM_SideBar02.pcx	XP=0.7975	YP=0.103333	Style=3	Justify=1

const Map_XP1 = 0.2025;
const Map_YP1 = 0.1;
const Map_XP2 = 0.796625;
const Map_YP2 = 0.2683333;

var float Map_XP_Position, Map_YP_Position;
var float Map_XP_Desired, Map_YP_Desired;

const Map_Scroll_Speed = 300;

#exec HUDTEXTURE NAME=OM_V01		FILE=Textures\OM_V01.pcx		XP=-0.025	YP=-0.0283333	Style=4		Justify=1
#exec HUDTEXTURE NAME=OM_V02		FILE=Textures\OM_V02.pcx		XP=0.295	YP=-0.0283333	Style=4		Justify=1

#exec HUDTEXTURE NAME=P_BarA		FILE=Textures\P_BarA01.pcx		XP=0.8225	YP=0.10333333	Style=3		Justify=1
#exec HUDTEXTURE NAME=P_BorderA		FILE=Textures\P_BorderA01.pcx	XP=0.4475	YP=0.10333333	Style=3		Justify=1
#exec HUDTEXTURE NAME=P_BorderB		FILE=Textures\P_BorderB01.pcx	XP=0.5		YP=0.10333333	Style=3		Justify=1

#exec HUDTEXTURE NAME=O_Map01		FILE=Textures\O_Map01.pcx		XP=0.18		YP=0.0933333	Style=3		Justify=1
#exec HUDTEXTURE NAME=O_Map02		FILE=Textures\O_Map02.pcx		XP=0.5		YP=0.0933333	Style=3		Justify=1

#exec HUDTEXTURE NAME=O_Border_V01	FILE=Textures\O_BorderV01.pcx	XP=0.18		YP=0.0733333	Style=4		Justify=1
#exec HUDTEXTURE NAME=O_Border_V02	FILE=Textures\O_BorderV02.pcx	XP=0.5		YP=0.0733333	Style=4		Justify=1
#exec HUDTEXTURE NAME=O_Border_V03	FILE=Textures\O_BorderV03.pcx	XP=0.18		YP=0.5			Style=4		Justify=1
#exec HUDTEXTURE NAME=O_Border_V04	FILE=Textures\O_BorderV04.pcx	XP=0.5		YP=0.5			Style=4		Justify=1
#exec HUDTEXTURE NAME=O_Border_V05	FILE=Textures\O_BorderV05.pcx	XP=0.10875	YP=0.0716666	Style=4		Justify=1
#exec HUDTEXTURE NAME=O_Border_V06	FILE=Textures\O_BorderV06.pcx	XP=0.10875	YP=0.495		Style=4		Justify=1
#exec HUDTEXTURE NAME=O_Border_V07	FILE=Textures\O_BorderV07.pcx	XP=0.818333	YP=0.0716666	Style=4		Justify=1
#exec HUDTEXTURE NAME=O_Border_V08	FILE=Textures\O_BorderV08.pcx	XP=0.818333	YP=0.495		Style=4		Justify=1

#exec HUDTEXTURE NAME=O_Border_A01x	FILE=Textures\O_BorderA01.pcx	XP=0.18		YP=0.0733333	Style=3		Justify=1
#exec HUDTEXTURE NAME=O_Border_B01	FILE=Textures\O_BorderB01.pcx	XP=0.5		YP=0.0733333	Style=3		Justify=1
#exec HUDTEXTURE NAME=O_Border_C01	FILE=Textures\O_BorderC01.pcx	XP=0.18		YP=0.275		Style=3		Justify=1
#exec HUDTEXTURE NAME=O_Border_D01	FILE=Textures\O_BorderD01.pcx	XP=0.5		YP=0.275		Style=3		Justify=1
#exec HUDTEXTURE NAME=O_Border_E01	FILE=Textures\O_BorderE01.pcx	XP=0.18		YP=0.9			Style=3		Justify=1
#exec HUDTEXTURE NAME=O_Border_F01	FILE=Textures\O_BorderF01.pcx	XP=0.5		YP=0.9			Style=3		Justify=1
#exec HUDTEXTURE NAME=O_Border_G01	FILE=Textures\O_BorderG01.pcx	XP=0.10875	YP=0.0716666	Style=3		Justify=1
#exec HUDTEXTURE NAME=O_Border_H01	FILE=Textures\O_BorderH01.pcx	XP=0.10875	YP=0.495		Style=3		Justify=1
#exec HUDTEXTURE NAME=O_Border_I01	FILE=Textures\O_BorderI01.pcx	XP=0.820833	YP=0.0716666	Style=3		Justify=1
#exec HUDTEXTURE NAME=O_Border_J01	FILE=Textures\O_BorderJ01.pcx	XP=0.820833	YP=0.495		Style=3		Justify=1

#exec HUDTEXTURE NAME=O_Sep_A01x	FILE=Textures\O_Sep_A01.pcx		XP=0.4475	YP=0.31			Style=3		Justify=1
#exec HUDTEXTURE NAME=O_Sep_B01		FILE=Textures\O_Sep_B01.pcx	 	XP=0.4475	YP=0.7366666	Style=3		Justify=1
#exec HUDTEXTURE NAME=O_Sep_C01		FILE=Textures\O_Sep_C01.pcx	  	XP=0.4475	YP=0.8433333	Style=3		Justify=1
#exec HUDTEXTURE NAME=O_Sep_D01		FILE=Textures\O_Sep_D01.pcx		XP=0.5		YP=0.8766666	Style=3		Justify=1

#exec HUDTEXTURE NAME=O_LArrow_A01x	FILE=Textures\O_LArrow_A01.pcx	XP=0.4175	YP=0.31			Style=3		Justify=1
#exec HUDTEXTURE NAME=O_LArrow_B01	FILE=Textures\O_LArrow_B01.pcx	XP=0.4275	YP=0.30833333	Style=3		Justify=1
#exec HUDTEXTURE NAME=O_LArrow_B02	FILE=Textures\O_LArrow_B02.pcx	XP=0.4275	YP=0.30833333	Style=3		Justify=1

#exec HUDTEXTURE NAME=O_Bar_B01	FILE=Textures\O_Bar_B01.pcx			XP=0.8225	YP=0.31			Style=3		Justify=1
#exec HUDTEXTURE NAME=O_Bar_B02	FILE=Textures\O_Bar_B02.pcx			XP=0.8225	YP=0.52333		Style=3		Justify=1
#exec HUDTEXTURE NAME=O_Bar_C01	FILE=Textures\O_Bar_C01.pcx			XP=0.8225	YP=0.7266666	Style=3		Justify=1
#exec HUDTEXTURE NAME=O_Bar_C02	FILE=Textures\O_Bar_C02.pcx			XP=0.8225	YP=0.7266666	Style=3		Justify=1
#exec HUDTEXTURE NAME=O_Bar_D01	FILE=Textures\O_Bar_D01.pcx			XP=0.8225	YP=0.7816666	Style=3		Justify=1
#exec HUDTEXTURE NAME=O_Bar_D02	FILE=Textures\O_Bar_D02.pcx			XP=0.8225	YP=0.7816666	Style=3		Justify=1

#exec HUDTEXTURE NAME=P_Bar_C01	FILE=Textures\O_Bar_C01.pcx			XP=0.8225	YP=0.1633333	Style=3		Justify=1
#exec HUDTEXTURE NAME=P_Bar_C02	FILE=Textures\O_Bar_C02.pcx			XP=0.8225	YP=0.1633333	Style=3		Justify=1
#exec HUDTEXTURE NAME=P_Bar_D01	FILE=Textures\O_Bar_D01.pcx			XP=0.8225	YP=0.22			Style=3		Justify=1
#exec HUDTEXTURE NAME=P_Bar_D02	FILE=Textures\O_Bar_D02.pcx			XP=0.8225	YP=0.22			Style=3		Justify=1

#exec HUDTEXTURE NAME=O_SelectL_A01x	FILE=Textures\O_SelectL_A01.pcx	
#exec HUDTEXTURE NAME=O_SelectL_A02		FILE=Textures\O_SelectL_A02.pcx	
#exec HUDTEXTURE NAME=O_SelectL_B01		FILE=Textures\O_SelectL_B01.pcx	
#exec HUDTEXTURE NAME=O_SelectL_C01		FILE=Textures\O_SelectL_C01.pcx	
#exec HUDTEXTURE NAME=O_SelectL_B02		FILE=Textures\O_SelectL_B02.pcx	
#exec HUDTEXTURE NAME=O_SelectL_C02		FILE=Textures\O_SelectL_C02.pcx	

#exec HUDTEXTURE NAME=O_SelectS_A01x	FILE=Textures\O_SelectS_A01.pcx	
#exec HUDTEXTURE NAME=O_SelectS_A02		FILE=Textures\O_SelectS_A02.pcx	
#exec HUDTEXTURE NAME=O_SelectS_B01		FILE=Textures\O_SelectS_B01.pcx	
#exec HUDTEXTURE NAME=O_SelectS_C01		FILE=Textures\O_SelectS_C01.pcx	
#exec HUDTEXTURE NAME=O_SelectS_B02		FILE=Textures\O_SelectS_B02.pcx	
#exec HUDTEXTURE NAME=O_SelectS_C02		FILE=Textures\O_SelectS_C02.pcx

#exec HUDTEXTURE NAME=O_Button_A01x	FILE=Textures\O_Button_A01.pcx	
#exec HUDTEXTURE NAME=O_Button_A02	FILE=Textures\O_Button_A02.pcx	

#exec HUDTEXTURE NAME=P_ButtonA1	FILE=Textures\P_ButtonA01.pcx	
#exec HUDTEXTURE NAME=P_ButtonA2	FILE=Textures\P_ButtonA02.pcx	
#exec HUDTEXTURE NAME=P_ButtonB1	FILE=Textures\P_ButtonB01.pcx	
#exec HUDTEXTURE NAME=P_ButtonB2	FILE=Textures\P_ButtonB02.pcx

#exec HUDTEXTURE NAME=SubtitleLeft		FILE=Textures\SV_Left01.pcx
#exec HUDTEXTURE NAME=SubtitleRight		FILE=Textures\SV_Right01.pcx
#exec HUDTEXTURE NAME=SubtitleMiddle	FILE=Textures\SV_Middle01.pcx


var bool bShowInfoPad;

var bool bSubtitleMode;

// keep this matching the code in Texture
const	NoJustify	= 0;
const	Center		= 1;
const	LowerLeft	= 2;
const	LowerRight	= 3;
const	UpperLeft	= 4;
const	UpperRight	= 5;
const	Top			= 6;
const	Bottom		= 7;

const	CO_Sisko = 1;
const	CO_Kira	 = 2;
const	CO_Worf  = 3;

var int  CharacterOption;

const	TO_Train = 1;
const	TO_Play	= 2;

var int  TrainOption;

const	MO_NewGame  = 1;
const	MO_LoadGame = 2;
const	MO_SaveGame = 3;
const	MO_Options	= 4;
const	MO_Quit		= 5;

var int MenuOption;

const	IO_Exit				= 1;
const	IO_Objectives		= 2;
const	IO_Tactical			= 3;
const	IO_Communications	= 4;
const	IO_Retrieved		= 5;
const   IO_Options			= 6;

var int InfoOption;

enum EInfoMode
{
	IM_SelectOption,
	IM_SelectList,
	IM_SelectText
};

var EInfoMode InfoMode;

var float TextCountList;
var float TextCountMenu;
var float TextCountText;

enum EMenuMode
{
	MM_SelectOption,
	MM_SelectList
};

enum EMapString
{
	MS_Orange_Big,
	MS_Orange_Small,
	MS_Purple_Big,
	MS_Purple_Small,
	MS_Marker
};

var EMenuMode MenuMode;

const UpArrow    = 0x26;
const DownArrow  = 0x28;
const RightArrow = 0x27;
const LeftArrow  = 0x25;
const EnterKey	 = 0x0D;

//var float WaitMenuKeys;

var bool bSaveOption;	// is there a save option

var bool bScrollingMap;

var float MapTextCount;

var actor StrikeFighterPTR;

var float BlockCommunicationForTime;

var() localized string StaticLogLine;

var() localized string NewGameString;
var() localized string LoadGameString;
var() localized string SaveGameString;
var() localized string OptionsString;
var() localized string QuitString;

var() localized string PadOptionsString;
var() localized string PadMissionString;
var() localized string PadCommunicationsString;
var() localized string PadRetrievedString;
var() localized string PadTacticalString;
var() localized string PadExitString;

var() localized string SiskoString;
var() localized string KiraString;
var() localized string WorfString;

var() localized string EmptyLogString;
var() localized string NoTacticalString;
var() localized string NoInfoPadsString;

var() localized string NoBreather;
var() localized string NoFlashLight;
var() localized string NoCommunicator;
var() localized string NoTricorder;

var() localized string GenericCorpseName;
var() localized string GenericLifeFormName;

var() localized string NoCommunicate;

var() localized string NoPhaserString;
var() localized string NoRifleString;
var() localized string NoMinesString;
var() localized string NoGrenadeLauncherString;
var() localized string NoCardassianDisruptorString;
var() localized string NoM4RifleString;
var() localized string NoShockBladeString;
var() localized string NoPlasmaThrowerString;
var() localized string NoEMPulseRifleString;
var() localized string NoBatlethString;

var() localized string HudPoisonString;
var() localized string HudWeaponString;
var() localized string HudTricorderString;
var() localized string HudCommunicatorString;
var() localized string HudSupplyString;
var() localized string HudMedString;
var() localized string HudInventoryString;
var() localized string HudShieldString;
var() localized string HudTransporterString;

var() localized string HasTerralString;
var() localized string BajorString;
var() localized string JerradoString;
var() localized string DominionShipYardString;
var() localized string SR3String;
var() localized string DeepSpaceNineString;
var() localized string BajoranScienceVesselString;
var() localized string ArduriaString;
var() localized string CardassiaString;
var() localized string BajoranWormHoleString;
var() localized string BadlandsString;
var() localized string DenoriosBeltString; 

var() localized string NoCommunicateInWater;

var() localized string OutOfAmmoString;

var() localized string LoadingString;
var() localized string AutoModString;

var int CommunicationDialogLine;

var bool bSelectingCommunication;

const MaxInfoTextLines = 20;

var CTV_DataBank theDataBank;
var DS9_InfoPad SelectedInfoPad;

var CTVE_Document document;	// the document manager
var int DocumentShift;		// as we scroll down, how much are we shifted off

const H_InfoPad_Left		= 0.18;
const H_InfoPad_Right		= 0.81;
const H_InfoPad_Top			= 0.32;
const H_InfoPad_Bottom		= 0.89;

var float InfoPad_Left;
var float InfoPad_Right;
var float InfoPad_Top;
var float InfoPad_Bottom;

var float InfoPadCurrentY;		// what Y we are on

const InfoPadYSpace = 0.005;

var float InfoPadScreenHeight;

var float InfoBorder_Op;
var float Text_Op;

var int AutoChange;

var int selectedObjective;

var int SelectedLoadFile;
var int FirstDisplayedLoadFile;
var int TotalLoadFiles;
var int CountFiles;

var bool bShowLoadScreen;

var float saveABaseX;

var float ScanRadius;

var float HoldPhaserMod;

/**************************************************************************************
			
						Game System

***************************************************************************************/

#exec HUDTEXTURE NAME=H_MEDP_B01			    FILE=Textures\H_MEDP_B01.pcx	XP=0.01		YP=0.82333333			Style=3		Justify=2
#exec HUDTEXTURE NAME=H_MEDP_V01			    FILE=Textures\H_MEDP_V01.pcx	XP=0.01		YP=0.82333333			Style=4		Justify=2
#exec HUDTEXTURE NAME=H_MEDP_Box01			    FILE=Textures\H_MEDP_Box01.flc	XP=0.0525	YP=0.8333		Style=3		Justify=2

const PoisonText_XP1 = 0.05875;
const PoisonText_XP2 = 0.1625;
const PoisonText_YP1 = 0.84333333;
const PoisonText_YP2 = 0.86333333;

#exec HUDTEXTURE NAME=H_Com_Select			    FILE=Textures\H_COM_Select01.pcx	

#exec HUDTEXTURE NAME=H_Com_Open_B01			FILE=Textures\H_Com_Open_B01.flc		XP=0.00875	YP=0.0116666	Style=3		Justify=4
#exec HUDTEXTURE NAME=H_Com_Open_B02			FILE=Textures\H_Com_Open_B02.flc		XP=0.2125	YP=0.0133333	Style=3		Justify=4
#exec HUDTEXTURE NAME=H_Com_Open_B03			FILE=Textures\H_Com_Open_B03.flc		XP=0.5325	YP=0.0133333	Style=3		Justify=4

#exec HUDTEXTURE NAME=H_Com_Close_B01			FILE=Textures\H_Com_Close_B01.flc		XP=0.00875	YP=0.0116666	Style=3		Justify=4
#exec HUDTEXTURE NAME=H_Com_Close_B02			FILE=Textures\H_Com_Close_B02.flc		XP=0.2125	YP=0.0133333	Style=3		Justify=4
#exec HUDTEXTURE NAME=H_Com_Close_B03			FILE=Textures\H_Com_Close_B03.flc		XP=0.5325	YP=0.0133333	Style=3		Justify=4

#exec HUDTEXTURE NAME=H_Com_Open_V01			FILE=Textures\H_Com_Open_V01.flc		XP=0.00875	YP=0.0116666	Style=4		Justify=4
#exec HUDTEXTURE NAME=H_Com_Open_V02			FILE=Textures\H_Com_Open_V02.flc		XP=0.2125	YP=0.0133333	Style=4		Justify=4
#exec HUDTEXTURE NAME=H_Com_Open_V03			FILE=Textures\H_Com_Open_V03.flc		XP=0.5325	YP=0.0133333	Style=4		Justify=4

#exec HUDTEXTURE NAME=H_Com_Close_V01			FILE=Textures\H_Com_Close_V01.flc		XP=0.010087	YP=0.0116666	Style=4		Justify=4
#exec HUDTEXTURE NAME=H_Com_Close_V02			FILE=Textures\H_Com_Close_V02.flc		XP=0.2125	YP=0.0133333	Style=4		Justify=4
#exec HUDTEXTURE NAME=H_Com_Close_V03			FILE=Textures\H_Com_Close_V03.flc		XP=0.5325	YP=0.0133333	Style=4		Justify=4

#exec HUDTEXTURE NAME=H_Rep_B_Open	FILE=Textures\H_Rep_Open_B01.flc	XP=0.34			YP=0.775		Style=3		Justify=6
#exec HUDTEXTURE NAME=H_Rep_B_Close FILE=Textures\H_Rep_Close_B01.flc	XP=0.34			YP=0.775		Style=3		Justify=6
#exec HUDTEXTURE NAME=H_Rep_V		FILE=Textures\H_Rep_V01.pcx			XP=0.34			YP=0.775		Style=4		Justify=6

#exec HUDTEXTURE NAME=H_Inv_B_Open	FILE=Textures\H_Inv_Open_B01.flc	XP=0.34			YP=0.966666		Style=3		Justify=7
#exec HUDTEXTURE NAME=H_Inv_B_Close FILE=Textures\H_Inv_Close_B01.flc	XP=0.34			YP=0.966666		Style=3		Justify=7
#exec HUDTEXTURE NAME=H_Inv_V		FILE=Textures\H_Inv_V01.pcx			XP=0.34			YP=0.88			Style=4		Justify=7

#exec HUDTEXTURE NAME=H_Med_B		FILE=Textures\H_Med_B01.pcx			XP=0.00875		YP=0.8816666	Style=3		Justify=2
#exec HUDTEXTURE NAME=H_Med1_V		FILE=Textures\H_Med_V01.pcx			XP=0.00875		YP=0.8816666	Style=4		Justify=2
#exec HUDTEXTURE NAME=H_Med2_V		FILE=Textures\H_Med_V02.pcx			XP=0.00875		YP=0.8816666	Style=4		Justify=2

#exec HUDTEXTURE NAME=H_Shi_B		FILE=Textures\H_Shi_B01.pcx			XP=0.11125		YP=0.966666		Style=3		Justify=2
#exec HUDTEXTURE NAME=H_Shi_V		FILE=Textures\H_Shi_V01.pcx			XP=0.1075		YP=0.88			Style=4		Justify=2

#exec HUDTEXTURE NAME=H_Inv_Bracket FILE=Textures\H_Inv_Bracket01.pcx	XP=0.47125		YP=0.89166666	Style=3		Justify=7

#exec HUDTEXTURE NAME=H_Sup1_B		FILE=Textures\H_Sup1_B01.pcx		XP=0.765937		YP=0.965		Style=3		Justify=3
#exec HUDTEXTURE NAME=H_Sup1_V		FILE=Textures\H_Sup1_V01.pcx		XP=0.765937		YP=0.878333		Style=4		Justify=3
#exec HUDTEXTURE NAME=H_Sup1_V_Left FILE=Textures\H_Sup1_V02.pcx		XP=0.765937		YP=0.878333		Style=4		Justify=3

#exec HUDTEXTURE NAME=H_Sup2_B		FILE=Textures\H_Sup2_B01.pcx		XP=0.687		YP=0.965		Style=3		Justify=3
#exec HUDTEXTURE NAME=H_Sup2_V		FILE=Textures\H_Sup2_V01.pcx		XP=0.687		YP=0.878333		Style=4		Justify=3

#exec HUDTEXTURE NAME=H_Wep_B			FILE=Textures\H_Wep_B01.pcx		XP=0.83			YP=0.88			Style=3		Justify=3
#exec HUDTEXTURE NAME=H_Wep_V_Single	FILE=Textures\H_Wep_V01.pcx		XP=0.83			YP=0.88			Style=4		Justify=3
#exec HUDTEXTURE NAME=H_Wep_V_Left		FILE=Textures\H_Wep_V02.pcx		XP=0.83			YP=0.88			Style=4		Justify=3
#exec HUDTEXTURE NAME=H_Wep_V_Up		FILE=Textures\H_Wep_V03.pcx		XP=0.83			YP=0.88			Style=4		Justify=3
#exec HUDTEXTURE NAME=H_Wep_V_Left_Up	FILE=Textures\H_Wep_V04.pcx		XP=0.83			YP=0.88			Style=4		Justify=3

#exec HUDTEXTURE NAME=H_Mod_B			FILE=Textures\H_Mod_B01.pcx		XP=0.82875		YP=0.8251666	Style=3		Justify=3
#exec HUDTEXTURE NAME=H_Mod_V			FILE=Textures\H_Mod_V01.pcx		XP=0.82875		YP=0.8251666	Style=4		Justify=3

#exec HUDTEXTURE NAME=H_Mod_Bracket	FILE=Textures\H_Mod_Bracket01.pcx

#exec HUDTEXTURE NAME=H_Tri_B_Open	FILE=Textures\H_Tri_Open_B01.flc	XP=0.67			YP=0.01205		Style=3		Justify=5
#exec HUDTEXTURE NAME=H_Tri_B_Close FILE=Textures\H_Tri_Close_B01.flc	XP=0.67			YP=0.01205		Style=3		Justify=5
#exec HUDTEXTURE NAME=H_Tri_V_Open	FILE=Textures\H_Tri_Open_V01.flc	XP=0.67			YP=0.01205		Style=4		Justify=5
#exec HUDTEXTURE NAME=H_Tri_V_Close FILE=Textures\H_Tri_Close_V01.flc	XP=0.67			YP=0.01205		Style=4		Justify=5
#exec HUDTEXTURE NAME=H_Tri_V		FILE=Textures\H_Tri_V01.pcx			XP=0.67			YP=0.01205		Style=4		Justify=5

#exec HUDTEXTURE NAME=H_Tri_Lock	FILE=Textures\H_Tri_Lock01.pcx		XP=0.77			YP=0.0433333	Style=3		Justify=5

#exec HUDTEXTURE NAME=H_Tri_Grid	FILE=Textures\H_Tri_3DGrid01.pcx 	XP=0.67			YP=0.0133		Style=3		Justify=5

#exec HUDTEXTURE NAME=H_Tri_Cloud	FILE=Textures\H_Tri_Cloud01.pcx

#exec HUDTEXTURE NAME=H_Tri_Blue_Dot FILE=Textures\H_Tri_BlueDot01.pcx
#exec HUDTEXTURE NAME=H_Tri_Green_Dot FILE=Textures\H_Tri_GreenDot01.pcx
#exec HUDTEXTURE NAME=H_Tri_Red_Dot FILE=Textures\H_Tri_RedDot01.pcx

#exec HUDTEXTURE NAME=H_Tri_Bracket FILE=Textures\H_Tri_Bracket01.pcx

#exec HUDTEXTURE NAME=H_Ars_B FILE=Textures\H_Ars_B01.pcx				XP=0.82875		YP=0.66385	Style=3		Justify=3
#exec HUDTEXTURE NAME=H_Ars_V FILE=Textures\H_Ars_V01.pcx				XP=0.82875		YP=0.66385	Style=4		Justify=3

#exec HUDTEXTURE NAME=H_Ars_Bracket FILE=Textures\H_Ars_Bracket01.pcx	XP=0.8375		YP=0.71833333	Style=3		Justify=3

#exec HUDTEXTURE NAME=H_Hand FILE=Textures\W_Hand.flc

#exec HUDTEXTURE NAME=H_Shi_Meter	FILE=Textures\H_Shi_Meter01.flc
#exec HUDTEXTURE NAME=H_Med_Meter	FILE=Textures\H_Med_Meter01.flc
#exec HUDTEXTURE NAME=H_Sup1_Meter	FILE=Textures\H_Sup1_Meter01.pcx

#exec TEXTURE IMPORT NAME=H_Analyze_Texture			FILE=Textures\ScanSkin03.flc
#exec TEXTURE IMPORT NAME=ForceField_Emitter_Dot	FILE=Textures\H_TRI_3DEnergyDot01.flc

#exec HUDTEXTURE NAME=H_ForceField_EnergyWave FILE=Textures\H_TRI_EnergyWave01.flc 		XP=-0.005		YP=0.085	Style=3		Justify=5

const H_Com_Name_XP = 0.14125;
const H_Com_Name_YP = 0.045491167;
const H_Com_Name_Spacing = 0.035;

const H_Sup1_Icon_XP = 0.775;
const H_Sup1_Icon_YP = 0.9;

const H_Sup2_Icon_XP = 0.71;
const H_Sup2_Icon_YP = 0.9;

const H_Med_Meter_XP = 0.0875;
const H_Med_Meter_YP = 0.9533333;

const H_Shi_Meter_XP = 0.15;
const H_Shi_Meter_YP = 0.9533333;

const H_Sup1_Meter_XP = 0.8175;
const H_Sup1_Meter_YP = 0.9533333;

const H_Sup2_Meter_XP = 0.7525;
const H_Sup2_Meter_YP = 0.9533333;

const H_Rep_Icon_XP = 0.3575;
const H_Rep_Icon_YP = 0.79;
const H_Rep_Text_XP = 0.4125;
const H_Rep_Text_YP = 0.81;
const H_Dialog_Text_YP = 0.92;

const H_Inv_Icon_XP = 0.36;
const H_Inv_Icon_YP = 0.9;
const H_Inv_Icon_Spacing = 0.06;
const H_Inv_Num_Icons = 5;

const H_Wep_Icon_XP = 0.81;
const H_Wep_Icon_YP = 0.88;
const H_Wep_Icon_Style = 3;

const H_Ars_Menu_XP = 0.81;
const H_Ars_Menu_YP = 0.6633333;
const H_Ars_Menu_Spacing = 0.065;

const H_Meter_Spacing = 0.0066666;
const H_Meter_Num = 10;

const H_Meter_Style	= 1;
const H_Icon_Style = 3;

const H_Mod_Bar_Min_XP = 0.83125;
const H_Mod_Bar_Max_XP = 0.95125;
const H_Mod_Bar_YP = 0.835208333;
const H_Mod_Bar_Style = 3;

const H_Med_Num_Text_XP  = 0.0879;
const H_Med_Num_Text_YP  = 0.933333;
const H_Shi_Num_Text_XP  = 0.15025;
const H_Shi_Num_Text_YP  = 0.933333;
const H_Wep_Num_Text_XP  = 0.889375;
const H_Wep_Num_Text_YP  = 0.933333;
const H_Ars_Num_Text_XP  = 0.9775;
const H_Ars_Num_Text_YP  = 0.74;
const H_Inv_Num_Text_XP  = 0.499375;
const H_Inv_Num_Text_YP  = 0.95166666;

const H_Mod_Text_XP = 0.885;
const H_Mod_Text_YP = 0.85166666;
const H_Mod_Num_Text_XP = 0.92125;
const H_Mod_Decimal_Text_XP = 0.93625;
const H_Mod_Fraction_Text_XP = 0.94125;

const H_Med_Max  = 100.0;
const H_Shi_Max  = 100.0;
const H_Sup1_Max = 100.0;
const H_Sup2_Max = 100.0;

const H_Default_Half_Screen_Width = 400.0;				// all elements scaled to an 800x600 screen
const H_Default_Half_Screen_Height = 300.0;				// all elements scaled to an 800x600 screen
const H_Default_Screen_Width = 800.0;				// all elements scaled to an 800x600 screen
const H_Default_Screen_Height = 600.0;				// all elements scaled to an 800x600 screen

const H_Font_Number_Width = 0.00875;				// width of a number in the font pcx
const H_Font_Number_Tiny_Width = 0.00675;				// width of a number in the font pcx

const H_Font_Number_Extra_Width = 0.00375;			// each number has some extra space which must be accounted for in centering

const H_Modulation_Scrolling_Factor = 10000.0;		// higher means slower scrolling of phaser modulation

const H_SOS_Beacon_Fade_Time = 1.0;					// how many seconds it takes to fade in / out bracket effect
const H_Bracket_Fade_Time = 0.25;					// how many seconds it takes to fade in / out bracket effect
const H_Blip_Fade_Time = 2.00;						// how many seconds it takes to fade in / out bracket effect
const H_Tri_Bracket_Fade_Time = 1.00;				// how many seconds it takes to fade in / out bracket effect

const H_Fade_Menu_Item = 0.65;						// percent to fade menu items not currently selected, weapon or inventory

const H_Weapon_Flick_Rate = 0.6;					// how fast to play flick of weapon when it is selected in menu

const H_Analyze_Text_XP = 0.01;			
const H_Analyze_Text_YP = 0.04;
const H_Analyze_Text_Spacing = 0.02;

const H_Tricorder_Top_Left_XP = 0.67625;			// determines viewing area of tricorder
const H_Tricorder_Top_Left_YP = 0.035;
const H_Tricorder_Bottom_Right_XP = 0.9475;
const H_Tricorder_Bottom_Right_YP = 0.325;

const H_Tri_Blip_Style = 3;
const H_Tri_Cloud_Style = 3;

const H_Max_Beam_Zone_Radius = 500;					// tricorder must scan beyond radius to catch edge of large objects

const H_Blip_Offset_XP = 0.01;
const H_Blip_Offset_YP = 0.0133333;

const H_Report_Left   = 0.35;
const H_Report_Top    = 0.02833333;
const H_Report_Right  = 0.64875;
const H_Report_Bottom = 0.10833333;

const H_Quick_Report_Time = 1.5;			// how long to spend on reports when there are many waiting

enum	EHudFont
{
	Large_Dark,		// it's actually light blue - I just swapped in a new font
	Big_Light,
	Big_Dark,
	Small_Light,
	Small_Dark,
	Tiny_Light,
	Tiny_Dark,
	Numbers,
	Numbers_Tiny,
	Tiny_Orange1,
	Tiny_Orange2,
	Tiny_Gold1,
	Tiny_Gold2,
	Tiny_Purple1,
	Tiny_Purple2,
	Small_Orange1,
	Small_Orange2,
	Small_Gold1,
	Small_Gold2,
	Small_Purple1,
	Small_Purple2,
	Med_Orange1,
	Med_Orange2,
	Med_Gold1,
	Med_Gold2,
	Med_Purple1,
	Med_Purple2,
	Big_Orange1,
	Big_Orange2,
	Big_Gold1,
	Big_Gold2,
	Big_Purple1,
	Big_Purple2,
	Tiny_Modulated,
	Small_Modulated,
	Med_Modulated
};

enum	ENumJustify
{
	Justify_Left,
	Justify_Right,
	Justify_Center
};

enum	EPlayMode	// these should match those in FliTexture.uc
{
	PLAY_Stop,
	PLAY_Once,
	PLAY_Loop,
	Play_Stop_Immediate
};

var int HandMenuSlot;				// is the hand a slot in the menu

var Inventory ReportItem;			// the item we are displaying a report for
var float ReportTime;				// time left to display report
var float ReportDisplayTime;

var Inventory LastSelectedItem;		
var float InventoryTime;			// time left to display report
var float InventoryDisplayTime;

var float PhaserModOpacity;

var bool bTelexSound;				// used to test if we changed a text length

var bool bShowingModulation;
var bool bShowingWeaponMenu;
var bool bShowingSupply1;
var bool bShowingSupply2;
var bool bShowingShield;

var bool bShowTricorder;
var bool bShowCommunication;

var bool bUpdateSupply1;
var bool bUpdateSupply2;

var bool bDrewInventory;
var bool bDrewReport;

var bool bDrewTricorderFlick;

var bool bScanning;

var CTV_Weapon WeaponMenuSelected, WeaponMenuPrev, WeaponMenuNext;

var float WeaponMenuBracketPhase;
var float InventoryBracketPhase;
var float TricorderBracketPhase;

var int LastHealth, lastShield;

var int SelectedName;				// which name is selected in the communications
var int NumCommunicationNames;		// how many names in the list, Obrien, etc

var Inventory Supply1Item, Supply2Item;

var bool bShowTriLock;
var bool bFlashTriLock; // alternate to make it flash

var int WeaponMenuScroll;
var int InventoryMenuScroll;

var DS9_TricorderAbstract theTricorder; // ptr to our tricorder

var Actor LastAnalyzedActor;
var Actor LastScannedActor;

var bool bShowHud;

var float TextCountDialog;
var float TextCountReport;
var float TextCountAnalyze;
var float TextCountCommunication;
var float TextCountTricorder;

var int NumBeacons;
const MaxBeacons = 8;
var Actor BeaconPtr[8];
var vector BeaconColor[8];

var int NumInfos;
const MaxInfos = 8;
var CTVE_TricorderInfo InfoPtr[8];

var float BeaconPulsePhase;

var CTVE_Inventory ArmorBeltPtr;

var float OldFOV;
var int OldScreenWidth;
var int OldScreenHeight;

const ReportQueueSize = 5;
var string ReportMessage[5];
var int ReportID;				// which report we are on

var float ReportMessageTime;
var bool bShowItemReport;

var string DialogMessage, SubtitleText;	// what string we display
var float  DialogTime;		// time left on current
var float  SubtitleTime;	// time left on current
var int testSpawn;

var int saveClipX, saveClipY, saveOrgX, saveOrgY;

var bool bHudWasDrawn;

var actor grid;
var actor gridLimit;
var actor beacon;
var actor beaconSOS;
var actor cloud;
var DS9_Hud_Tool theFOV;
var actor theRedDot;
var DS9_Hud_Tool marker;
var actor theDot;

// var bool bGotEnterKeyUp;	// demo kludge

var DS9_Hud_Mesh_Actor meshActor;	// used to draw meshes on the hud in custom viewports
var float Com_Name_YP;	// yp of com name as it slides up
var string Com_Name;	// the name of the currently talking character

var float HoldModButtonTime, lastModButtonTime;
var bool bExecuteModChange;

var bool bSpecialCommunicationBlock;

var CTV_Weapon LastWeaponSelected; // used to toggle holster

var string currentSpeakerString;
var bool bFirstCommunicationLine;

var bool bAutoModulating;

/********************************************
Hud Sounds
*********************************************/
#exec AUDIO IMPORT FILE=Sounds\alert_blip_1.wav			NAME=H_AlertBlip1		GROUP="HudSounds"		HEARNOISE=False
#exec AUDIO IMPORT FILE=Sounds\alert_blip_2.wav			NAME=H_AlertBlip2		GROUP="HudSounds"		HEARNOISE=False
#exec AUDIO IMPORT FILE=Sounds\confirm_weapon.wav		NAME=H_ConfirmWeapon	GROUP="HudSounds"		HEARNOISE=False
#exec AUDIO IMPORT FILE=Sounds\cycle_weapons.wav		NAME=H_CycleWeapons		GROUP="HudSounds"		HEARNOISE=False
#exec AUDIO IMPORT FILE=Sounds\select_blip_1.wav		NAME=H_SelectBlip1		GROUP="HudSounds"		HEARNOISE=False
#exec AUDIO IMPORT FILE=Sounds\select_blip_2.wav		NAME=H_SelectBlip2		GROUP="HudSounds"		HEARNOISE=False
#exec AUDIO IMPORT FILE=Sounds\telex2.wav				NAME=H_Telex			GROUP="HudSounds"		HEARNOISE=False
#exec AUDIO IMPORT FILE=Sounds\tricorder_analysis_2.wav	NAME=H_Analyze1			GROUP="HudSounds"		HEARNOISE=False
#exec AUDIO IMPORT FILE=Sounds\tricorder_cls.wav		NAME=H_TricorderClose	GROUP="HudSounds"		HEARNOISE=False
#exec AUDIO IMPORT FILE=Sounds\tricorder_opn.wav		NAME=H_TricorderOpen	GROUP="HudSounds"		HEARNOISE=False
#exec AUDIO IMPORT FILE=Sounds\tricorder_target.wav		NAME=H_TricorderTarget	GROUP="HudSounds"		HEARNOISE=False

var sound AlertBlip1, AlertBlip2, ConfirmWeapon,
		  CycleWeapons, SelectBlip1, SelectBlip2, Telex,
		  Analyze1, TricorderClose, TricorderOpen,
		  TricorderTarget;

// special display message
var bool bDrawSpecialText;	// search for 

var DS9_Credits credits;

var float subtitleXP;

var bool bChooseTraining;

function pawn HudMeshActor() 
{ 
	return meshActor; 
}

function bool UpdateInSoftWareMode()
{
	bSoftwareMode = InSoftwareMode();
}

/**************************************************************************************
			
						Dialog Functions

***************************************************************************************/

function ClearHudDialog()
{
	// stop old sounds but don't play any new one
	delayHudSound = 0;
}

function HudDialog( string LineID, optional float delay )
{
	if( delay > 0 )	// some hud menu sounds need a brief delay - if a new one comes along first we will never call it- fixes rapid scrolling causing brief sound bytes.
	{
		delayHudSound = delay;
		delayedHudString = LineID;
	}
	else
	{
		delayHudSound = 0;	// clear any old
		PlayDialog( "HUD", , , , LineID );	
	}
}

function TickHudDialog( float deltaTime )
{
	if( delayHudSound > 0 )
	{
		delayHudSound -= deltaTime;

		if( delayHudSound <= 0 )
		{
			delayHudSound = 0;
			HudDialog( delayedHudString, 0 );
		}
	}	
}

/**************************************************************************************
			
						Beam Down Functions

***************************************************************************************/

function BeamDownAmmo() 
{
	local inventory inv;
	local bool bHadMines;

	inv = Level.Player.Inventory;

	while( inv != None )
	{
		if( inv.IsA( 'DS9_FederationPhaserMines' ) )
			bHadMines = true;
		inv = inv.inventory;
	}

	inv = Level.Player.Inventory;

	while( inv != None )
	{
		if( Weapon( Inv ) != None )
		{
			if( Inv.IsA( 'DS9_Phaser' ) == false )
			if( Inv.IsA( 'DS9_Tricorder' ) == false )
			if( Weapon( Inv ).AmmoType != None )
			if( Weapon( Inv ).AmmoType.AmmoAmount <= CTVE_Weapon( Inv ).LastCheckForMinimum ) // note - this needs to coorrespond to the dialog request - it is temporary
			if( Level.Player.ItemLyingAround( Weapon( Inv ).AmmoType.Tag ) == false )
			{
				if( Inv.IsA( 'DS9_FederationPhaserMines' ) )
				{
					if( Level.Player.bStartsWithMines && Weapon( Inv ).AmmoType.AmmoAmount <= 0 )
						Level.Player.BeamDownItem( LastBeamDownSpot, Weapon( Inv ).AmmoName );	// beam down the ammo
				}	
				else if( Weapon( Inv ).AmmoName != None )
					Level.Player.BeamDownItem( LastBeamDownSpot, Weapon( Inv ).AmmoName );	// beam down the ammo
			}
		}
		inv = inv.Inventory;
	}

	if( !bHadMines && Level.Player.bStartsWithMines && Level.Player.ItemLyingAround( 'DS9_FederationPhaserMines' ) == false )
		Level.Player.BeamDownItem( LastBeamDownSpot, , "DS9.DS9_FederationPhaserMines" );	// beam down the ammo
}

function BeamDownHealth() 
{
	if( Level.Player.ItemLyingAround( 'DS9_HypoSprayRed' ) == false )
		Level.Player.BeamDownItem( LastBeamDownSpot, , "DS9.DS9_HypoSprayRed" );

	if( Level.Player.bPoisoned )
	if( Level.Player.ItemLyingAround( 'DS9_HypoSprayYellow' ) == false )
		Level.Player.BeamDownItem( LastBeamDownSpot, , "DS9.DS9_HypoSprayYellow" );
}
	
function BeamDownShield() 
{
	if( ArmorBeltPtr != None )
	if( ArmorBeltPtr.Charge <= ArmorBeltPtr.LastCheckForMinimum )
	if( Level.Player.ItemLyingAround( 'DS9_ArmorBeltEnergyCell' ) == false )
		Level.Player.BeamDownItem(  LastBeamDownSpot, , "DS9.DS9_ArmorBeltEnergyCell" );
}

function BeamDownMedKit() 
{
	Level.Player.BeamDownItem(  Level.Player.Location, , "DS9.DS9_MedKit" );
}
	 
//-----------------------------------------


/**************************************************************************************
			
						Confirmation System

***************************************************************************************/

/*****************************************************************************
  FUNCTION:     ConfirmQuickLoad
*****************************************************************************/
function ConfirmQuickLoad()
{
	Confirm( CC_QuickLoad );
}

/*****************************************************************************
  FUNCTION:     Confirm
*****************************************************************************/
function Confirm( EConfirmCode theCode )
{
	ConfirmCode = theCode;

	switch( theCode )
	{
		case CC_Quit:
			ConfirmationString = ConfirmQuitString;
			break;
		case CC_NewGame:
			ConfirmationString = ConfirmNewGameString;
			break;
		case CC_LoadGame:
			ConfirmationString = ConfirmLoadGameString;
			break;
		case CC_Delete:
			ConfirmationString = ConfirmDeleteString $ " " $ SelectedLoadFileName $"?";
			break;
		case CC_QuickLoad:
			ConfirmationString = ConfirmLoadGameString;
			break;
	}

	bShowConfirmation = true;
	bSelectYes = false;		// default to no

//	HudDialog( "220" ); - removing this because it causes all sorts of problems with the normal dialog
}

/*****************************************************************************
  FUNCTION:     DrawConfirmation
*****************************************************************************/
function DrawConfirmation()
{
	local float Width, Height, LocX, dy;
	local EHudFont theFont;

	if( Level.Pauser == "" )
		bConfirmationPaused = false;

	if( ! bShowConfirmation )
		return;

	if( ConfirmationString == "" )
		return;

	if( Level.Pauser == "" )
	{
		bConfirmationPaused = true;
		Level.Player.Pause();	// might not be paused
	}

	ConfirmationString = Caps( ConfirmationString );

	theFont = ScaleFont( Big_Orange1, theCanvas.ClipX );
	SetFont( theFont );
	theCanvas.TextSize( ConfirmationString, Width, Height );

	if( theCanvas.ClipX > H_Default_Screen_Width )
		Width *= Scale();	
	Width /= theCanvas.ClipX;

	// we center the text in the report window
	locX = ( 1.0 - Width ) * 0.5;

	DrawSubtitleBackGround( locx - 0.07, 0.4216666, locx + Width + 0.07, 0.5, Center, 1.6 );
		
	theCanvas.Style = 3;	// translucent

	DrawText( ConfirmationString, locX, 0.45, theFont, 255, true, false, Center );

	// draw the yes and no options
	if( bSelectYes )
	{
		DrawText( ConfirmYesString, 0.42875, 0.5275, Big_Orange2, 255, false, true, Center );
		DrawText( ConfirmNoString, 0.575, 0.5275, Big_Orange1, 255, false, true, Center );
		Texture'TB_Button01'.SetHudData( 0.37875, 0.50666666, 3, Center );
		Texture'TB_Button02'.SetHudData( 0.525, 0.50666666, 3, Center );
	}
	else
	{
		DrawText( ConfirmYesString, 0.42875, 0.5275, Big_Orange1, 255, false, true, Center );
		DrawText( ConfirmNoString, 0.575, 0.5275, Big_Orange2, 255, false, true, Center );
		Texture'TB_Button02'.SetHudData( 0.37875, 0.50666666, 3, Center );
		Texture'TB_Button01'.SetHudData( 0.525, 0.50666666, 3, Center );
	}

	Texture'TB_Button01'.DrawOpaque( theCanvas, 1.0 );
	Texture'TB_Button02'.DrawOpaque( theCanvas, 0.25 );

	Texture'TB_BL01'.SetHudData( locx - 0.07, 0.42, 3, Center );
	Texture'TB_BR01'.SetHudData( locx + width + 0.00125, 0.42, 3, Center );

	Texture'TB_BL01'.Draw( theCanvas );
	Texture'TB_BR01'.Draw( theCanvas );

	dy = Confirm_BorderHeight / H_Default_Screen_Height;

	SmoothOff();

	DrawPurpleStrip( locx, 0.4216666, locx + width, false, 1.0 );
	DrawPurpleStrip( locx, 0.4216666 + dy, locx + width, true, 1.0 );

	SmoothOn();
}

/*****************************************************************************
  FUNCTION:     ShowLoadScreen
*****************************************************************************/
function ShowLoadScreen()
{
	bShowLoadScreen = true;
}

/*****************************************************************************
  FUNCTION:     HideLoadScreen
*****************************************************************************/
function HideLoadScreen()
{
	bShowLoadScreen = false;
}

/*****************************************************************************
  FUNCTION:     RenderFadingLoad
*****************************************************************************/
function RenderFadingLoad()
{
	if( bShowLoadScreen )
		DrawLevelAction( LoadingString );
}

/*****************************************************************************
  FUNCTION:     DrawLevelAction
*****************************************************************************/
function DrawLevelAction( String theMessage )
{
	local float Width, Height, LocX, dy;
	local EHudFont theFont;

	if( theCanvas == None )
		return;

	if( Level.Player.bShowMenu == false && bShowConfirmation )
		return; // no pause message on top of the quick load confirmation

	theMessage = Caps( theMessage );

	theFont = ScaleFont( Big_Orange1, theCanvas.ClipX );
	SetFont( theFont );
	theCanvas.TextSize( theMessage, Width, Height );

	if( theCanvas.ClipX > H_Default_Screen_Width )
		Width *= Scale();	
	Width /= theCanvas.ClipX;

	// we center the text in the report window
	locX = ( 1.0 - Width ) * 0.5;

	DrawSubtitleBackGround( locx - 0.07625, 0.42166666, locx + Width + 0.07, 0.5, Center, 1.6 );
		
	theCanvas.Style = 3;	// translucent

	DrawText( theMessage, locX, 0.5, theFont, 255, true, true, Center );


	Texture'TB_BL01'.SetHudData( locx - 0.07625, 0.42, 3, Center );
	Texture'TB_BR01'.SetHudData( locx + width + 0.00125, 0.42, 3, Center );

	Texture'TB_BL01'.Draw( theCanvas );
	Texture'TB_BR01'.Draw( theCanvas );

	dy = Confirm_BorderHeight / H_Default_Screen_Height;

	SmoothOff();

	DrawPurpleStrip( locx - 0.005, 0.4216666, locx + width, false, 1.0 );
	DrawPurpleStrip( locx - 0.005, 0.4216666 + dy, locx + width, true, 1.0 );

	SmoothOn();
}

/*****************************************************************************
  FUNCTION:     DrawPurpleStrip
*****************************************************************************/
function DrawPurpleStrip( float xp1, float yp, float xp2, bool bBottomStrip, float scale )
{
	local float xp;
	local float stepXP;
	local int numFit;
	local float totalWidth;
	local float loss;

	if( scale == 0 )
		scale = 1.0;

	stepXP = Texture'TB_BM02'.USize / H_Default_Screen_Width;
	stepXP *= scale;

	// reduce the width to accomodate an exact number of tex tiled
	totalWidth = ( xp2 - xp1 );
	numFit = totalWidth / stepXP;
	
	loss = numFit * stepXP - totalWidth;
	loss /= 2;

	xp1 -= loss;
	xp2 += loss;

	if( bBottomStrip )
		yp -= Confirm_BarHeight / H_Default_Screen_Height;

	theCanvas.Style = 3;

	Texture'TB_BM01'.SetHudData( xp1, yp, 3, 1 );
	Texture'TB_BM01'.DrawLinearScaled( theCanvas, scale, 1.0, 1.0, 1.0 );

	while( --numFit > 1 )
	{
		xp1 += stepXP;
		Texture'TB_BM02'.SetHudData( xp1, yp, 3, 1 );
		Texture'TB_BM02'.DrawLinearScaled( theCanvas, scale, 1.0, 1.0, 1.0 );
	}

	xp1 += stepXP;
	Texture'TB_BM03'.SetHudData( xp1, yp, 3, 1 );
	Texture'TB_BM03'.DrawLinearScaled( theCanvas, scale, 1.0, 1.0, 1.0 );
}

/*****************************************************************************
  FUNCTION:     ExecuteConfirmation
*****************************************************************************/
function ExecuteConfirmation()
{
	switch( ConfirmCode )
	{
		case CC_Quit:
			ExecuteQuit();
			break;
		case CC_NewGame:
			ExecuteTrainingOption();
			break;
		case CC_LoadGame:
			ExecuteLoadGame();
			break;
		case CC_Delete:
			ExecuteDeleteGame();
			break;
		case CC_QuickLoad:
			Level.Player.ClientTravel( "?load=QuickSave.dsa", TRAVEL_Absolute, false);
			break;
		default:
			log( "Error - ExecuteConfirmation(): Bad Confirmation Code in Hud" );
			break;
	}

	MouseClickSound();
	bShowConfirmation = false; // all done
}

/**************************************************************************************
			
						Menu System

***************************************************************************************/

/*****************************************************************************
  FUNCTION:     DrawMapBlock
*****************************************************************************/
function DrawMapBlock( Texture theBlock, int i, int j )
{
	local float x, y;
	
	x = i * 128 - Map_XP_Position;
	y = j * 64 - Map_YP_Position;

	MapDrawTex( theBlock, x, y );
}

/*****************************************************************************
  FUNCTION:     DrawMapBlocks
*****************************************************************************/
function DrawMapBlocks()
{
	DrawMapBlock( Texture'OM_BackS01',-1, 0 );
	DrawMapBlock( Texture'OM_Back01',  0, 0 );
	DrawMapBlock( Texture'OM_Back02',  1, 0 );
	DrawMapBlock( Texture'OM_Back03',  2, 0 );
	DrawMapBlock( Texture'OM_BackS04', 3, 0 );
	DrawMapBlock( Texture'OM_BackS04', 4, 0 );
	DrawMapBlock( Texture'OM_BackS04',-1, 1 );
	DrawMapBlock( Texture'OM_Back04',  0, 1 );
	DrawMapBlock( Texture'OM_Back05',  1, 1 );
	DrawMapBlock( Texture'OM_Back06',  2, 1 );
	DrawMapBlock( Texture'OM_BackS03', 3, 1 );
	DrawMapBlock( Texture'OM_BackS03', 4, 1 );
	DrawMapBlock( Texture'OM_BackS01',-1, 2 );
	DrawMapBlock( Texture'OM_BackS01', 0, 2 );
	DrawMapBlock( Texture'OM_Back07',  1, 2 );
	DrawMapBlock( Texture'OM_Back08',  2, 2 );
	DrawMapBlock( Texture'OM_BackS06', 3, 2 );
	DrawMapBlock( Texture'OM_BackS06', 4, 2 );
	DrawMapBlock( Texture'OM_BackS02',-1, 3 );
	DrawMapBlock( Texture'OM_BackS02', 0, 3 );
	DrawMapBlock( Texture'OM_BackS03', 1, 3 );
	DrawMapBlock( Texture'OM_Back09',  2, 3 );
	DrawMapBlock( Texture'OM_BackS05', 3, 3 );
	DrawMapBlock( Texture'OM_BackS05', 4, 3 );
	DrawMapBlock( Texture'OM_BackS04',-1, 4 );
	DrawMapBlock( Texture'OM_BackS04', 0, 4 );
	DrawMapBlock( Texture'OM_BackS05', 1, 4 );
	DrawMapBlock( Texture'OM_Back10',  2, 4 );
	DrawMapBlock( Texture'OM_BackS02', 3, 4 );
	DrawMapBlock( Texture'OM_BackS02', 4, 4 );
	DrawMapBlock( Texture'OM_BackS03', 0, 5 );
	DrawMapBlock( Texture'OM_BackS03',-1, 5 );
	DrawMapBlock( Texture'OM_BackS06', 1, 5 );
	DrawMapBlock( Texture'OM_BackS01', 2, 5 );
	DrawMapBlock( Texture'OM_BackS03', 3, 5 );	
	DrawMapBlock( Texture'OM_BackS03', 4, 5 );
}

/*****************************************************************************
  FUNCTION:     DrawMapVeil
*****************************************************************************/
function DrawMapVeil()
{
	Texture'OM_V01'.Draw( theCanvas );
	Texture'OM_V02'.Draw( theCanvas );
}

/*****************************************************************************
  FUNCTION:     DrawMapArrow
*****************************************************************************/
function DrawMapArrow( texture arrowTex, float xp, float yp )
{
	arrowTex.SetHudData( xp, yp, 3, Center );
	arrowTex.Draw( theCanvas );
}

/*****************************************************************************
  FUNCTION:     RandomizeMapArrows
*****************************************************************************/
function RandomizeMapArrows()
{
	Map_Arrow1_Dest_YP = Map_Arrow_Min_YP + ( Map_Arrow_Max_YP - Map_Arrow_Min_YP ) * FRand();
	Map_Arrow2_Dest_YP = Map_Arrow_Min_YP + ( Map_Arrow_Max_YP - Map_Arrow_Min_YP ) * FRand();
	Map_Arrow3_Dest_YP = Map_Arrow_Min_YP + ( Map_Arrow_Max_YP - Map_Arrow_Min_YP ) * FRand();
	Map_Arrow4_Dest_YP = Map_Arrow_Min_YP + ( Map_Arrow_Max_YP - Map_Arrow_Min_YP ) * FRand();
}

/*****************************************************************************
  FUNCTION:     DrawMapOverlay
*****************************************************************************/
function DrawMapOverlay()
{
	Texture'OM_SideBar01'.Draw( theCanvas );
	Texture'OM_SideBar02'.Draw( theCanvas );
	DrawMapArrow( Texture'OM_PSD_Arrow01', Map_Arrow_XP1, Map_Arrow1_YP );
	DrawMapArrow( Texture'OM_PSD_Arrow02', Map_Arrow_XP2, Map_Arrow2_YP );
	DrawMapArrow( Texture'OM_PSD_Arrow01', Map_Arrow_XP1, Map_Arrow3_YP );
	DrawMapArrow( Texture'OM_PSD_Arrow02', Map_Arrow_XP2, Map_Arrow4_YP );
}

/*****************************************************************************
  FUNCTION:     MapViewPort
*****************************************************************************/
function MapViewPort()
{
	local float l, r, t, b;
	GetScreenPosition( Map_XP1, Map_YP1,   l, t, 1 );	// 1 = center
	GetScreenPosition( Map_XP2, Map_YP2,   r, b, 1 );	// 1 = center
	theCanvas.SetRenderFrame( l, t, r-l, b-t, Level.Player.OldCameraLocation, Level.Player.OldCameraRotation, Level.Player.default.DesiredFOV, true );
}

/*****************************************************************************
  FUNCTION:     DrawMapStrings
*****************************************************************************/
function DrawMapStrings()
{
	if( bScrollingMap )
	{
		MapTextCount = 0;
		return;
	}

	DrawMapText( HasTerralString,				MS_Orange_Big,		X_HasTerral,		Y_HasTerral );
	DrawMapText( BajorString,					MS_Orange_Big,		X_Bajor,			Y_Bajor );
	DrawMapText( JerradoString,					MS_Orange_Small,	X_Jerrado,			Y_Jerrado );	
	DrawMapText( DominionShipyardString,		MS_Orange_Small,	X_Shipyard,			Y_Shipyard,			true );
	DrawMapText( SR3String,						MS_Orange_Big,		X_SR3,				Y_SR3 );	
	DrawMapText( DeepSpaceNineString,			MS_Orange_Small,	X_DS9,				Y_DS9,				true );
	DrawMapText( BajoranScienceVesselString,	MS_Orange_Small,	X_ScienceVessel,	Y_ScienceVessel );
	DrawMapText( ArduriaString,					MS_Orange_Big,		X_Arduria,			Y_Arduria );
	DrawMapText( CardassiaString,				MS_Purple_Big,		X_Cardassia,		Y_Cardassia,		true );
	DrawMapText( BajoranWormHoleString,			MS_Purple_Small,	X_Wormhole,			Y_Wormhole );
	DrawMapText( BadlandsString,				MS_Marker,			X_Badlands,			Y_Badlands );
	DrawMapText( DenoriosBeltString,			MS_Marker,			X_DenoriosBelt,		Y_DenoriosBelt );
}

/*****************************************************************************
  FUNCTION:     DrawMapText
*****************************************************************************/
function DrawMapText( String theText, EMapString type, float x, float y, optional bool bLeft )
{
	local int dx, dy, bdx, bdy, dtextx;
	local texture theTex, bracketTex;
	local EHudFont theFont;
	local bool bSelect;

	bSelect = ( theText == FocusString );

	switch( type )
	{
		case MS_Orange_Small:
			if( bSelect )
			{
				theFont = Tiny_Orange2;
				theTex = Texture'OM_OSB_Dot01';	
			}
			else
			{
				theFont = Tiny_Orange1;
				theTex = Texture'OM_OSD_Dot01';

			}
			bracketTex = Texture'OM_OSD_Bracket01';
			break;
		case MS_Orange_Big:
			if( bSelect )
			{
				theFont = Med_Orange2;
				theTex = Texture'OM_OLB_Dot01';		
			}
			else
			{
				theFont = Med_Orange1;
				theTex = Texture'OM_OLD_Dot01';			
			}
			bracketTex = Texture'OM_OLD_Bracket';
			break;
		case MS_Purple_Small:
			if( bSelect )
			{
				theFont = Tiny_Purple2;
				theTex = Texture'OM_PSB_Dot01';
			}
			else
			{
				theFont = Tiny_Purple1;			
				theTex = Texture'OM_PSD_Dot01';
			}
			bracketTex = Texture'OM_PSD_Bracket01';
			break;
		case MS_Purple_Big:		
			if( bSelect )
			{
				theFont = Med_Purple2;				
				theTex = Texture'OM_PLB_Dot01';
			}
			else
			{
				theFont = Med_Purple1;	
				theTex = Texture'OM_PLD_Dot01';
			}
			bracketTex = Texture'OM_PLD_Bracket01';
			break;
		case MS_Marker:
			theFont = Med_Purple1;
			theTex = Texture'OM_PLD_Arrow01';
			break;
	}

	// set the text positions
	switch( type )
	{
		case MS_Orange_Small:
		case MS_Purple_Small:
			dtextx = 10;
			dx = 3;
			dy = 3;
			bdx = 7;
			bdy = 7;
			break;
		case MS_Orange_Big:
		case MS_Purple_Big:	
			dtextx = 15;
			dx = 3;
			dy = 5;
			bdx = 8;
			bdy = 9;
			break;
		case MS_Marker:
			dtextx = 15;
			dx = 4;

			if( saveClipX >= 800 )
				dy = 7;
			else if( saveClipX >= 640 )
				dy = 5;
			else
				dy = 6;
			break;
	}

	x -= Map_XP_Position;
	y -= Map_YP_Position;

	MapDrawTex( theTex, x - dx, y - dy );

	if( bracketTex != None )
	{
		if( bSelect )
			MapDrawTex( bracketTex, x - bdx, y - bdy, true );
		else
			MapDrawTex( bracketTex, x - bdx, y - bdy );
	}

	if( bLeft )
		MapDrawText( theText, x - dtextx, y, MapTextCount, theFont, bLeft );
	else
		MapDrawText( theText, x + dtextx, y, MapTextCount, theFont, bLeft );
}

/*****************************************************************************
  FUNCTION:     MapDrawTex
*****************************************************************************/
function MapDrawTex( texture theTex, int x, int y, optional bool bBracketFade )
{
	local float theScale, opacity;
	theScale = saveClipX / H_Default_Screen_Width;

	x *= theScale;
	y *= theScale;

	theCanvas.Style = 3;
	theCanvas.SetPos( x, y ); 

	if( bBracketFade )
	{
		opacity = PhaseToOpacity( MenuBracketPhase ) * 255.0;
		theCanvas.SetColor( opacity, opacity, opacity );
	}

	theCanvas.DrawIcon( theTex, theScale );

	theCanvas.SetColor( 255, 255, 255 );
}

/*****************************************************************************
  FUNCTION:     FloatApproach
*****************************************************************************/
function float FloatApproach( float curr, float dest, float delta )
{
	if( curr < dest )				
	{
		curr += delta;
		if( curr > dest )
			curr = dest;
	}
	else if( curr > dest )
	{
		curr -= delta;
		if( curr < dest )
			curr = dest;
	}

	return curr;
}

/*****************************************************************************
  FUNCTION:     TickMap
*****************************************************************************/
function TickMap( float deltaTime )
{
	local bool bOldScrollingMap;

	// handle arrows
	Map_Arrow1_YP = FloatApproach( Map_Arrow1_YP, Map_Arrow1_Dest_YP, 0.1 * deltaTime );
	Map_Arrow2_YP = FloatApproach( Map_Arrow2_YP, Map_Arrow2_Dest_YP, 0.1 * deltaTime );
	Map_Arrow3_YP = FloatApproach( Map_Arrow3_YP, Map_Arrow3_Dest_YP, 0.1 * deltaTime );
	Map_Arrow4_YP = FloatApproach( Map_Arrow4_YP, Map_Arrow4_Dest_YP, 0.1 * deltaTime );

	MapTextCount += 150 * deltaTime;
	if( MapTextCount > 255 )
		MapTextCount = 255;

	bOldScrollingMap = bScrollingMap;

	bScrollingMap = true;

	if( Map_XP_Position < Map_XP_Desired )						// scroll x
	{
		Map_XP_Position += Map_Scroll_Speed * deltaTime;
		if( Map_XP_Position > Map_XP_Desired )
			Map_XP_Position = Map_XP_Desired;
	}
	else if( Map_XP_Position > Map_XP_Desired )
	{
		Map_XP_Position -= Map_Scroll_Speed * deltaTime;
		if( Map_XP_Position < Map_XP_Desired )
			Map_XP_Position = Map_XP_Desired;
	}
	else if( Map_XP_Position == Map_XP_Desired )				// scroll y
	{
		if( Map_YP_Position < Map_YP_Desired )
		{
			Map_YP_Position += Map_Scroll_Speed * deltaTime;
			if( Map_YP_Position > Map_YP_Desired )
				Map_YP_Position = Map_YP_Desired;
		}
		else if( Map_YP_Position > Map_YP_Desired )
		{
			Map_YP_Position -= Map_Scroll_Speed * deltaTime;
			if( Map_YP_Position < Map_YP_Desired )
				Map_YP_Position = Map_YP_Desired;
		}
		else
		{
			// if( bOldScrollingMap )
			//	PlaySound( sound'DS9_Audio_PhaserRiflePowerDown', Slot_None, 0.033 );
			bScrollingMap = false;
		}
	}

//	if( bScrollingMap )
//		AmbientSound = sound'DS9_Audio_PhaserRifleHum';
//	else
		AmbientSound = None;
}

/*****************************************************************************
  FUNCTION:     DrawMap
*****************************************************************************/
function DrawMap()
{
	// Putting map into intro - helps you see where you are going on fresh start game
	// Uncomment to block map for intro - lets you see more of intro cinematic
	//	if( Level.bIntroLevel )
	//	 	return;	// too messy to have all this stuff up - and we can't see our nice intro

	SaveDrawingArea();
	MapViewPort();
	DrawMapBlocks();
	DrawMapStrings();
	DrawMapVeil();
	ResetCanvas();
	DrawMapOverlay();
	HandleMapTelexSound();
}

function ExecuteTrainingOption()
{
	switch( TrainOption )
	{
		case TO_Play:	
			ExecuteNewGame();
			break;
		case TO_Train:	
			switch( CharacterOption )
			{
				case CO_Sisko:	
					LoadURL( "Trainingroom/Train_Sisko01" );
					break;
				case CO_Kira:	
					LoadURL( "Trainingroom/Train_Kira01" );
					break;
				case CO_Worf:
					LoadURL( "Trainingroom/Train_Worf01" );	
					break;
			}
			break;
	}		

}

/*****************************************************************************
  FUNCTION:     ExecuteNewGame
*****************************************************************************/
function ExecuteNewGame()
{
	ClearHudData();

	Level.Player.bPoisoned = False;		// COVERMOUNT KLUDGE

	switch( CharacterOption )
	{
		case CO_Sisko:	
			LoadURL( "CM01a_SW/CM01_A_Sisko01" );
			break;
		case CO_Kira:	
			LoadURL( "CM_GlobalSpace/CM01_A_Kira01" );
			break;
		case CO_Worf:
			LoadURL( "CM01a_SW/CM01_A_Worf01" );	
			break;
	}
}

state FadingOut
{
	function bool HudEvent( int code )
	{
		return false;
	}

	function Tick( float deltaTime )
	{
		HandleFading( deltaTime );	
		FadingVolume -= OriginalMasterVolume * deltaTime;
		Level.Player.ConsoleCommand("SetMasterVolume "$FadingVolume );
	}

	event BeginState()
	{
		Level.Player.Camera.Target = self;
		Level.Pauser = ""; // unpause

		Level.Player.GotoState( 'Frozen' );
		Level.Player.bAnimLoop = false; // freeze player
		OriginalMasterVolume = int(Level.Player.ConsoleCommand("get ini:Engine.Engine.AudioDevice MasterVolume"));
		FadingVolume = OriginalMasterVolume;
		ShowLoadScreen();
	}

	begin:
		FadeOut( 1.0 );
		Sleep( 1.0 );
		HideLoadScreen();
		Level.Player.ConsoleCommand( "KillSound" ); // so it doesn't pop
		Level.Player.ConsoleCommand("set ini:Engine.Engine.AudioDevice MasterVolume " $OriginalMasterVolume );
		Level.Player.ClientTravel( DesiredURL, TRAVEL_Relative, false );
}	

/*****************************************************************************
  FUNCTION:     LoadURL
*****************************************************************************/
function LoadURL( String URL )
{
	DesiredURL = URL;
	Level.Player.bShowMenu = false;
	GotoState( 'FadingOut' );
}

/*****************************************************************************
  FUNCTION:     ClearHudData
*****************************************************************************/
function ClearHudData()
{
	bSelectingCommunication = false;
	bShowCommunication = false;
}

/*****************************************************************************
  FUNCTION:     ExecuteLoadGame
*****************************************************************************/
function ExecuteLoadGame()
{
	ClearHudData();
	if( TotalLoadFiles > 0 )
	{
		Level.Player.ResetStats();
		Level.Player.bShowMenu = false;
		BlockEventsTime = 0.5;
//		HudDialog( "090" ); // load
		LoadByFileID( SelectedLoadFile );
	}
}

/*****************************************************************************
  FUNCTION:     DeleteFile
*****************************************************************************/
exec function DeleteFile()
{
	if( Level.Player.bShowMenu == false || bShowInfoPad || MenuMode == MM_SelectOption )
		return;
	
	// if we are currently showing the file list delete the current one	
	switch( MenuOption )
	{
		case MO_LoadGame:
		case MO_SaveGame:
			Confirm( CC_Delete );
			break;
	}
}

/*****************************************************************************
  FUNCTION:     ExecuteDeleteGame
*****************************************************************************/
function ExecuteDeleteGame()
{
	DeleteByFileID( SelectedLoadFile );
}

/*****************************************************************************
  FUNCTION:     ExecuteSaveGame
*****************************************************************************/
function ExecuteSaveGame()
{
	local bool bPaused;

	if( Level.Pauser != "" )
		bPaused = true;

	Level.Player.bFire = 0;
	Level.Player.bAltFire = 0;

	if( Level.Player.Health <= 0 )
	{
		BadSound();
		return;
	}

	Level.Player.bShowMenu = false;

	if( ! bPaused )
		Level.Player.Pause();

	Level.Player.ConsoleCommand( "SaveGame" );
	
	SelectedLoadFile = 1;	// select our new game we saved

	if( ! bPaused )
		Level.Player.Pause();

	Level.Player.bShowMenu = true;
}

/*****************************************************************************
  FUNCTION:     CycleInfoMode
*****************************************************************************/
function CycleInfoMode( bool bPlus, int numInList )
{
	switch( InfoMode )
	{
		case IM_SelectText:
			GoodSound();
			if( bPlus || numInList < 2 )
				InfoMode = IM_SelectOption;
			else
				InfoMode = IM_SelectList;
			break;
		case IM_SelectList:
			GoodSound();
			if( bPlus && document.Scrolls( InfoPadScreenHeight ) )
				InfoMode = IM_SelectText;
			else
				InfoMode = IM_SelectOption;
			break;
		case IM_SelectOption:
			if( bPlus )
			{
				if( numInList > 1 )
				{
					GoodSound();
					InfoMode = IM_SelectList;
				}
				else if( document.Scrolls( InfoPadScreenHeight ) )
				{
					GoodSound();
					InfoMode = IM_SelectText;
				}
				else
				{
					HudDialog( "060", 0.25 );
					BadSound();
				}
			}
			else
			{
				if( document.Scrolls( InfoPadScreenHeight ) )
				{
					GoodSound();
					InfoMode = IM_SelectText;
				}
				else if( numInList > 1 )
				{
					GoodSound();
					InfoMode = IM_SelectList;
				}
				else
				{
					HudDialog( "060", 0.25 );
					BadSound();
				}
			}
			break;
	}
}

/*****************************************************************************
  FUNCTION:     MouseClickSound
*****************************************************************************/
function MouseClickSound()
{
	PlaySound( ConfirmWeapon, SLOT_None, 0.6, , , , true );
}

/*****************************************************************************
  FUNCTION:     SelectSelectedOption
*****************************************************************************/
function bool SelectSelectedOption( bool bPlus )
{
//	if( ! bGotEnterKeyUp )	// kludgy kludge for the kludgy key buffer
//		return;

	local EInfoMode oldInfoMode;

	ShowIntroMenuTime = 0.0;

	if( Level.Player == None )
		return false;

	if( ClearCredits() )
		return true;

	if( WaitListChange > 0 )
		return true;

	WaitListChange = 0.05;

	oldInfoMode = InfoMode;

	if( ! Level.Player.bShowMenu && ! bShowConfirmation )
	{
		if( Level.Player.bShowObjectives > 0 )
		{
			ActivateShowObjectives();
			return true;
		}

		if( bShowCommunication && bSelectingCommunication )
		{
			ActivateCommunication();
			return true;
		}
	}

	if( bShowConfirmation )
	{
		if( bPlus )
		{
			PlaySound( SelectBlip2, Slot_None, 0.6, , , , true );
			bSelectYes = ! bSelectYes;
		}
		else if( bSelectYes ) // do it
			ExecuteConfirmation();
		else
		{
			PlaySound( SelectBlip2, Slot_None, 0.6, , , , true );
			bShowConfirmation = false; // user cancelled so we can just go back to our business

			if( ! Level.Player.bShowMenu && Level.Pauser != "" && bConfirmationPaused )
				Level.Player.Pause(); // unpause again
		}

		return true;
	}

	if( ! Level.Player.bShowMenu )
		return false;

	if( bShowInfoPad )
	{
		switch( InfoOption )
		{
			case IO_Options:
				MouseClickSound();
				bShowInfoPad = false;
				break;
			case IO_Objectives:
				CycleInfoMode( bPlus, NumObjectives() );
				if( oldInfoMode != InfoMode )
				{
					if( InfoMode == IM_SelectList )		HudDialog( "120", 0.25 );
					if( InfoMode == IM_SelectOption )	HudDialog( "130", 0.25 );
					if( InfoMode == IM_SelectText )		HudDialog( "050", 0.25 );
				}
				break;
			case IO_Communications:
				if( InfoMode == IM_SelectText )
				{
					GoodSound();
					InfoMode = IM_SelectOption;
					HudDialog( "170", 0.25 );
				}
				else if( MaxInfoTextLines < theDataBank.NumLines ) 
				{
					InfoMode = IM_SelectText;
					HudDialog( "160", 0.25 );
					GoodSound();
				}
				else
				{
					HudDialog( "060", 0.25 );
					BadSound();
				}
				break;
			case IO_Retrieved:
				CycleInfoMode( bPlus, NumRetrieved() );
				if( oldInfoMode != InfoMode )
				{
					if( InfoMode == IM_SelectList )		HudDialog( "200", 0.25 );
					if( InfoMode == IM_SelectOption )	HudDialog( "210", 0.25 );
					if( InfoMode == IM_SelectText )		HudDialog( "050", 0.25 );
				}
				break;
			case IO_Tactical:
				CycleInfoMode( bPlus, NumTactical() );
				if( oldInfoMode != InfoMode )
				{
					if( InfoMode == IM_SelectList )		HudDialog( "140", 0.25 );
					if( InfoMode == IM_SelectOption )	HudDialog( "150", 0.25 );
					if( InfoMode == IM_SelectText )		HudDialog( "050", 0.25 );
				}
				break;
			case IO_Exit:
				MouseClickSound();
				Level.Player.ShowMenu();	// turn it off
				break;
		}
	}
	else
	{
		switch( MenuOption )
		{
			case MO_NewGame:
				PlaySound( ConfirmWeapon, SLOT_None, 0.6, , , , true );
				if( bPlus || MenuMode == MM_SelectOption )
				{
					if( MenuMode == MM_SelectOption )
					{
						HudDialog( "220", 0.25 );
						ResetLoadGameMap();
						MenuMode = MM_SelectList;
					}
					else
					{
						bChooseTraining = false;
						ResetMapCoords();
						MenuMode = MM_SelectOption;
					}
				}

				// KLUDGE TEMP BUILD
//				else if( Level.bIntroLevel )	// uncomment to have training only an option when you start up
//				{
//					TrainOption = TO_Play;
//					ExecuteNewGame();
//				}
//				else if( true )
//				{
//					TrainOption = TO_Play;
//					Confirm( CC_NewGame );
//				}
				// END KLUDGE TEMP BUILD

				else if( bChooseTraining == false ) // && Level.bIntroLevel )
				{
					TrainOption = TO_Play;
					bChooseTraining = true; // display two options to select
				}
				else if( Level.bIntroLevel )	// uncomment to have training only an option when you start up
					ExecuteTrainingOption();
				else
					Confirm( CC_NewGame );
				break;
			case MO_LoadGame:
				if( TotalLoadFiles <= 0 )
					BadSound();
				else if( MenuMode == MM_SelectOption )
				{
					MenuMode = MM_SelectList;
				}
				else
				{
					PlaySound( ConfirmWeapon, SLOT_None, 0.6, , , , true );

					if( bPlus )
					{
						if( MenuMode == MM_SelectList )
							MenuMode = MM_SelectOption;
						else if( TotalLoadFiles > 0 )
							MenuMode = MM_SelectList;
						else if( Level.bIntroLevel )
							ExecuteLoadGame();
						else
							Confirm( CC_LoadGame );
					}
					else if( Level.bIntroLevel )
						ExecuteLoadGame();
					else
						Confirm( CC_LoadGame );
				}
				break;
			case MO_SaveGame:
				PlaySound( ConfirmWeapon, SLOT_None, 0.6, , , , true );
				ExecuteSaveGame();
				break;
			case MO_Options:
				HudDialog( "050" );
				PlaySound( ConfirmWeapon, SLOT_None, 0.6, , , , true );
				Level.Player.Player.Console.GotoState( 'Menuing' );
				break;
			case MO_Quit:
				PlaySound( ConfirmWeapon, SLOT_None, 0.6, , , , true );
				Confirm( CC_Quit );
				break;
		}
	}

	return false;
}

/*****************************************************************************
  FUNCTION:     NumRetrieved
*****************************************************************************/
function ExecuteQuit()
{
	Level.Player.ConsoleCommand( "Exit" );
}

/*****************************************************************************
  FUNCTION:     NumRetrieved
*****************************************************************************/
function int NumRetrieved()
{
	local Inventory Inv;
	local int count;

	Inv = Level.Player.Inventory;

	while( Inv != None )
	{
		if( DS9_InfoPad( Inv ) != None )
			++count;
		Inv = Inv.Inventory;
	}	

	return count;
}

/*****************************************************************************
  FUNCTION:     NumObjectives
*****************************************************************************/
function int NumObjectives()
{
	local int count, slot;

	for( slot = 1; slot < Level.MaxObjectives; ++slot )
	{
		if( Level.Objective_Title[slot] != "" )
		if( Level.Objective_State[slot] == 0 )
			++count;
	}

	return count;
}

/*****************************************************************************
  FUNCTION:     NumTactical
*****************************************************************************/
function int NumTactical()
{
	return document.NumDocuments;
}

/*****************************************************************************
  FUNCTION:     ShowObjective
*****************************************************************************/
function ShowObjective( int theObjective )
{
	if( Level.Player.bShowMenu )
		return;

	Level.Player.ShowMenu();

	if( ! Level.Player.bShowMenu )
		return;

	bShowInfoPad = true;
	SelectedObjective = theObjective;
	MenuOption = IO_Objectives;
	MenuMode = MM_SelectOption;
}

/*****************************************************************************
  FUNCTION:     ChangeSelectedOption
*****************************************************************************/
function ChangeSelectedOption( int delta )
{
	RandomizeMapArrows();

	PlaySound( SelectBlip2, Slot_None, 0.6, , , , true );

	if( MenuOption == MO_NewGame )
		ResetMapCoords(); // back to our source when we leave new game

	// note - nice to have load games move to the proper map - we have to extract location from the title

	MenuOption += delta;

	if( ( ! bSaveOption || Level.Player.Health <= 0 ) && MenuOption == MO_SaveGame )
		MenuOption += delta;	// skip it since it's not there

	while( MenuOption > 5 )
		MenuOption -= 5;
	while( MenuOption < 1 )
		MenuOption += 5;
}

/*****************************************************************************
  FUNCTION:     ChangeSelectedInfoOption
*****************************************************************************/
function ChangeSelectedInfoOption( int delta )
{
	ClearText();

	PlaySound( SelectBlip2, Slot_None, 0.6, , , , true );

	InfoOption += delta;

	while( InfoOption > 6 )
		InfoOption -= 6;
	while( InfoOption < 1 )
		InfoOption += 6;
			
	TextCountList = 0;

	switch( InfoOption )
	{
		case IO_Objectives:
			HudDialog( "130", 0.25 ); // accessing hud
		//	document.GetObjectives();	// level.owner gets the level name
			break;
		case IO_Tactical:
			HudDialog( "150", 0.25 ); // accessing hud
			document.UpdateSelected();
			break;
		case IO_Retrieved:
			HudDialog( "210", 0.25 );
			if( SelectedInfoPad != None )
				document.GetDocument( SelectedInfoPad.DocumentInfo );
			else
				document.NoDocument();
			break;
		case IO_Communications:
			HudDialog( "170", 0.25 );
			break;
		case IO_Options:
			ClearHudDialog();
			// HudDialog( "190", 0.25 );
			break;
	}
}

/*****************************************************************************
  FUNCTION:     ChangedSelectedCommunicationLine
*****************************************************************************/
function ChangedSelectedCommunicationLine( int delta )
{
	local int oldLine;

	if( theDataBank == None )
		return;

	oldLine = CommunicationDialogLine;

	if( delta < 0 || bCanScrollLogDown )
		CommunicationDialogLine += delta;

//	if( CommunicationDialogLine > theDataBank.NumLines - MaxInfoTextLines )
//		CommunicationDialogLine = theDataBank.NumLines - MaxInfoTextLines;
	if( CommunicationDialogLine < 0 )
		CommunicationDialogLine = 0;

//	WaitMenuKeys = 0;		// scroll as fast as possible

	if( oldLine != CommunicationDialogLine )
		GoodSound();
//	else
//		BadSound();
}

/*****************************************************************************
  FUNCTION:     ChangedSelectedRetrieved
*****************************************************************************/
function ChangedSelectedRetrieved( int delta )
{
	local inventory inv;
	local int count;
	local int currentID;

	inv = Level.Player.Inventory;

	while( inv != None )
	{
		if( DS9_InfoPad( inv ) != None )
		{
			if( count == 0 && selectedInfoPad == None )
				selectedInfoPad = DS9_InfoPad( inv );
			
			if( selectedInfoPad == DS9_InfoPad( Inv ) )
				currentID = count;

			++count;
		}
		inv = inv.Inventory;
	}

	currentID += delta;
	if( currentID < 0 )
		currentID = count - 1;
	if( currentID >= count )
		currentID = 0;

	inv = Level.Player.Inventory;
	count = 0;
	while( inv != None )
	{
		if( DS9_InfoPad( inv ) != None )
		{
			if( count == currentID )
				selectedInfoPad = DS9_InfoPad( inv );
			++count;
		}
		inv = inv.Inventory;
	}

	PlaySound( SelectBlip2, Slot_None, 0.6, , , , true );

	if( SelectedInfoPad != None )
	{
		document.NoScroll();
		document.GetDocument( SelectedInfoPad.DocumentInfo );
	}
	else
		document.NoDocument();
}	


/*****************************************************************************
  FUNCTION:     ChangeSelectedObjective
*****************************************************************************/
function ChangeSelectedObjective( int delta )
{
	local int count;
	local int cycles;

	count = NumObjectives();

	if( count <= 1 )
	{
		BadSound();
		return;
	}

	if( delta == 1 )
	{
		++SelectedObjective;
		if( SelectedObjective >= Level.MaxObjectives )
			SelectedObjective = 1;
		while(		Level.Objective_Title[SelectedObjective] == "" 
				||	Level.Objective_State[SelectedObjective] != 0 )
		{
			if( cycles > Level.MaxObjectives )
			{
				log( "Error: ChangeSelectedObjective() - Bad Loop" );
				break; // error
			}

			++SelectedObjective;
			if( SelectedObjective >= Level.MaxObjectives )
				SelectedObjective = 1;

			++cycles;
		}
	}
	else if( delta == -1 )
	{
		--SelectedObjective;
		if( SelectedObjective < 1 )
			SelectedObjective = Level.MaxObjectives - 1;
		while(		Level.Objective_Title[SelectedObjective] == "" 
				||	Level.Objective_State[SelectedObjective] != 0 )
		{
			if( cycles > Level.MaxObjectives )
			{
				log( "Error: ChangeSelectedObjective() - Bad Loop" );
				break; // error
			}

			--SelectedObjective;
			if( SelectedObjective < 1 )
				SelectedObjective = Level.MaxObjectives - 1;

			++cycles;
		}
	}
	else
	{
		log( "Error in ChangeSelectedObjective() in Hud" );
		return;
	}

	GoodSound();
}	

/*****************************************************************************
  FUNCTION:     ChangeSelectedCharacter
*****************************************************************************/
function ChangeSelectedCharacter( int delta )
{
	characterOption += delta;

	while( characterOption > 3 )
		characterOption -= 3;
	while( characterOption < 1 )
		characterOption += 3;

	GoodSound();

	ResetLoadGameMap();
}

/*****************************************************************************
  FUNCTION:     ChangeSelectedTrainingOption
*****************************************************************************/
function ChangeSelectedTrainingOption( int delta )
{
	trainOption += delta;

	while( trainOption > 2 )
		trainOption -= 2;
	while( trainOption < 1 )
		trainOption += 2;

	GoodSound();
}

/*****************************************************************************
  FUNCTION:     ResetLoadGameMap
*****************************************************************************/
function ResetLoadGameMap()
{
	switch( characterOption )
	{
		case 1:
			NewMapCoords( X_ScienceVessel, Y_ScienceVessel, BajoranScienceVesselString );
			break;
		case 2:
			NewMapCoords( X_Bajor, Y_Bajor, BajorString );
			break;
		case 3:
			NewMapCoords( X_ScienceVessel, Y_ScienceVessel, BajoranScienceVesselString );
			break;
	}	
}

/*****************************************************************************
  FUNCTION:     NewMapCoords
*****************************************************************************/
function NewMapCoords( int x, int y, string theNewFocusString, optional bool bBlockSound )
{
	local float w, h;
	local float oldx, oldy;

	FocusString = theNewFocusString;

	w = Map_XP2 - Map_XP1;
	h = Map_YP2 - Map_YP1;

	w *= 800.0;
	h *= 600.0;

	oldx = Map_XP_Desired;
	oldy = Map_YP_Desired;

	Map_XP_Desired = x - w / 2.0;
	Map_YP_Desired = y - h / 2.0;

//	if( ! bBlockSound && ( oldx != Map_XP_Desired || oldY != Map_YP_Desired ) )
//		PlaySound( sound'DS9_Audio_PhaserRiflePowerUp', Slot_None, 0.03 );
}

/*****************************************************************************
  FUNCTION:     ChangeSelectedListItem
*****************************************************************************/
function ChangeSelectedListItem( int delta )
{
	switch( MenuOption )
	{
		case MO_NewGame:
			if( bChooseTraining )
				ChangeSelectedTrainingOption( delta );
			else
				ChangeSelectedCharacter( delta );
			break;
		case MO_LoadGame:
			ChangeSelectedLoadFile( delta );
			break;
	}
}

/*****************************************************************************
  FUNCTION:     ExecuteListChange
*****************************************************************************/
function bool ExecuteListChange( int delta )
{
	ShowIntroMenuTime = 0.0;

	if( bGotKeyEvent )
		return true; // already did one this tick

	bGotKeyEvent = true;

	if( ClearCredits() )
		return true;

	if( WaitListChange > 0 )
		return true;

	WaitListChange = 0.05;

	if( ! Level.Player.bShowMenu )
	{
		if( Level.Player.bShowObjectives > 0 )
		{
			ChangeSelectedObjective( delta ); // down one slot
			return true;
		}

		if( ( bShowCommunication && bSelectingCommunication ) )
		{
			ShiftSelectedName( delta ); // down one slot
			return true;
		}

		return false;
	}

	RandomizeMapArrows();

	if( bShowConfirmation )
	{
		return false;
	}
	else if( bShowInfoPad )
	{
		switch( InfoMode )
		{
			case IM_SelectOption:
				document.NoScroll();
				ChangeSelectedInfoOption( delta );
				break;
			case IM_SelectList:
				switch( InfoOption )
				{
					case IO_Retrieved:
						ChangedSelectedRetrieved( delta );
						break;
					case IO_Communications:
						break;
					case IO_Tactical:
						PlaySound( SelectBlip2, Slot_None, 0.6, , , , true );
						document.ScrollSelectedDocument( delta );
						break;
					case IO_Objectives:
						ChangeSelectedObjective( delta );
						break;
				}
				break;
			case IM_SelectText:
				switch( InfoOption )
				{
					case IO_Retrieved:
						delta *= -1;			// key scrolling is inverted on text
						if( document.ScrollDocument( delta, InfoPadScreenHeight ) )
							GoodSound();
					//	WaitMenuKeys = 0;		// scroll as fast as possible
						break;
					case IO_Communications:
						ChangedSelectedCommunicationLine( delta );
						break;
					case IO_Tactical:
						delta *= -1;			// key scrolling is inverted on text
					//	WaitMenuKeys = 0;		// scroll as fast as possible
						if( document.ScrollDocument( delta, InfoPadScreenHeight ) )
							GoodSound();
						break;
					case IO_Objectives:
						delta *= -1;			// key scrolling is inverted on text
					//	WaitMenuKeys = 0;		// scroll as fast as possible
						if( document.ScrollDocument( delta, InfoPadScreenHeight ) )
							GoodSound();
						break;
				}
				break;
		}
	}
	else
	{
		switch( MenuMode )
		{
			case MM_SelectOption:
				ChangeSelectedOption( delta );
				break;
			case MM_SelectList:
				ChangeSelectedListItem( delta );
				break;
		}
	}

	return false;
}

/************************************************************
  FUNCTION: GetCommunicateActor
************************************************************/
function actor GetCommunicateActor( name Speaker, optional bool bForceUseHudMeshActor )
{
	if( meshActor != None )
	{
		meshActor.SetMugShotByTag( Speaker, bForceUseHudMeshActor );
		return meshActor.SpeakerActor();	// this class manages the communicate actors
	}
		
	return None; // not initialized yet
}

/*****************************************************************************
  FUNCTION:     GoodSound
*****************************************************************************/
function GoodSound()
{
	PlaySound( SelectBlip2, Slot_None, 0.6, , , , true );
}

/*****************************************************************************
  FUNCTION:     ActivateSound
*****************************************************************************/
function PlayActivateSound()
{
	PlaySound( sound'DS9_SecurityCardDevice_Activate', Slot_None, 0.25 );
}

/*****************************************************************************
  FUNCTION:     FailureSound
*****************************************************************************/
function PlayFailureSound()
{
	PlaySound( sound'DS9_Telemetry.telem_failure_0', Slot_None, 0.25 );
}

/*****************************************************************************
  FUNCTION:     BadSound
*****************************************************************************/
function BadSound()
{	
	PlaySound( AlertBlip1, Slot_None, 0.6, , , , true );
}

/*****************************************************************************
  FUNCTION:     NoAmmoSound
*****************************************************************************/
function NoAmmoSound()
{
	PlaySound( AlertBlip1, Slot_None, 0.6, , , , true );
}

/*****************************************************************************
  FUNCTION:     ExecuteModeChange
*****************************************************************************/
function bool ExecuteModeChange( int delta )
{
	local EInfoMode oldInfoMode;

	ShowIntroMenuTime = 0.0;

	if( Level.Player == None )
		return false;

	if( ClearCredits() )
		return true;

	if( WaitListChange > 0 )
		return true;

	WaitListChange = 0.05;

	if( bShowConfirmation )
	{
		bSelectYes = !bSelectYes;
		PlaySound( SelectBlip2, Slot_None, 0.6, , , , true );
		return true;
	}

	if( ! Level.Player.bShowMenu )
		return false;

	oldInfoMode = InfoMode;

	if( bShowInfoPad )
	{
		switch( InfoOption )
		{
			case IO_Objectives:
				CycleInfoMode( delta==1, NumObjectives() );
				if( InfoMode != oldInfoMode )
				{
					if( InfoMode == IM_SelectList )		HudDialog( "120", 0.25 );
					if( InfoMode == IM_SelectOption )	HudDialog( "130", 0.25 );
					if( InfoMode == IM_SelectText )		HudDialog( "050", 0.25 );
				}
				break;
			case IO_Communications:
				if( InfoMode == IM_SelectText )
				{
					GoodSound();
					InfoMode = IM_SelectOption;
					HudDialog( "170", 0.25 );
				}
				else if( bCanScrollLogUp || bCanScrollLogDown ) 
				{
					GoodSound();
					InfoMode = IM_SelectText;
					HudDialog( "160", 0.25 );
				}
				else
				{
					HudDialog( "060", 0.25 );
					BadSound();
				}
				break;
			case IO_Retrieved:
				CycleInfoMode( delta==1, NumRetrieved() );
				if( InfoMode != oldInfoMode )
				{
					if( InfoMode == IM_SelectList )		HudDialog( "200", 0.25 );
					if( InfoMode == IM_SelectOption )	HudDialog( "210", 0.25 );
					if( InfoMode == IM_SelectText )		HudDialog( "050", 0.25 );
				}
				break;
			case IO_Tactical:
				CycleInfoMode( delta==1, NumTactical() );
				if( InfoMode != oldInfoMode )
				{
					if( InfoMode == IM_SelectList )		HudDialog( "140", 0.25 );
					if( InfoMode == IM_SelectOption )	HudDialog( "150", 0.25 );
					if( InfoMode == IM_SelectText )		HudDialog( "050", 0.25 );
				}
				break;
		}
	}
	else
	{
		switch( MenuOption )
		{
			case MO_LoadGame:
			case MO_NewGame:
				if( MenuMode == MM_SelectList )
				{
					MenuMode = MM_SelectOption;
					ResetMapCoords();
					bChooseTraining = false;
				}
				else
				{
					MenuMode = MM_SelectList;
					if( MenuOption == MO_NewGame )
					{
						HudDialog( "220", 0.25 );
						ResetLoadGameMap();
					}
					else
						HudDialog( "230", 0.25 );
				}
				GoodSound();
				break;
			default:	// no cycling for the other options
				BadSound();
				HudDialog( "060", 0.25 );
				break;
		}
	}

	return false; // we want to allow other events to go through
}

/*****************************************************************************
  FUNCTION:     KeyDown
*****************************************************************************/
function bool KeyDown(int Key )
{
//	WaitMenuKeys = 0.1;

	if( Level.Player == None )
		return false;

	if( Level.Player.bShowMenu == false && bShowConfirmation == false )
		return false; // key commands can't affect the list while moving

	if( Level.Player.bShowMenu == false && Level.Player.bForceFirstPerson && ! bShowConfirmation )
		return false; // key commands can't affect the pop ups while in sniper mode

	switch(Key)
	{
		case UpArrow:	
			return ExecuteListChange( -1 );
			break;
		case DownArrow:
			return ExecuteListChange( 1 );
			break;
		case LeftArrow:
			return ExecuteModeChange( -1 );
			break;
		case RightArrow:
			return ExecuteModeChange( 1 );
			break;
		case EnterKey:
			return SelectSelectedOption( false );
			break;
		default:
			break;
	}		

	return false;
}

/*****************************************************************************
  FUNCTION      GetKeyEvent
*****************************************************************************/
function bool GetKeyEvent( byte Key )
{
	switch( Key )
	{
		case EInputKey.IK_Enter:
			return KeyDown( EnterKey );
			break;
		case EInputKey.IK_Up:
			return KeyDown( UpArrow );
			break;
		case EInputKey.IK_Down:
			return KeyDown( DownArrow );
			break;
		case EInputKey.IK_Left:
			return KeyDown( LeftArrow );
			break;
		case EInputKey.IK_Right:
			return KeyDown( RightArrow );
			break;
	}

	return false;	// allow the events to continue in case we aren't really on top here
}

/*****************************************************************************
  FUNCTION      HandleMenuKeys
*****************************************************************************/
function HandleMenuKeys( float deltaTime )
{
	// FIXME - this needs to get events from queue so I won't miss arrow down events

//	bGotEnterKeyUp = true;

//	WaitMenuKeys -= deltaTime;

//	if( WaitMenuKeys > 0 )
//		return;
return;

	if( IsKeyDown( UpArrow ) )
		KeyDown( UpArrow );
	
	if( IsKeyDown( DownArrow ) )
		KeyDown( DownArrow );

	if( IsKeyDown( RightArrow ) )
		KeyDown( RightArrow );
	if( IsKeyDown( LeftArrow ) )
		KeyDown( LeftArrow );

	if( IsKeyDown( EnterKey ) )
		KeyDown( EnterKey );
//	else
//		bGotEnterKeyUp = true;	// demo kludge
}

function SpawnFinalCredits()
{
	local DS9_Credits thecredits;

	if( credits != None )
		return;

	thecredits = Spawn( class'DS9_Credits', self );
	thecredits.bFinalCredits = true;
	credits = thecredits;
	ShowIntroMenuTime = 0.0;
}

/*****************************************************************************
  FUNCTION      TickMenu
*****************************************************************************/
function TickMenu( float deltaTime )
{
	local float inc;
	inc = 150 * deltaTime;

	if( Level.bIntroLevel )
	{
		if( credits == none )
		{
			ShowIntroMenuTime += deltaTime;
			if( ShowIntroMenuTime > 30.0 )
				SpawnFinalCredits();
		}

		Level.Pauser = ""; // don't allow pause
	}

	TickHudDialog( deltaTime );

	TextCountList += inc;
	TextCountMenu += inc;
	TextCountText += inc;

	MenuBracketPhase = UpdatePhase( MenuBracketPhase, H_Bracket_Fade_Time, deltaTime, true );

	if( TextCountList > 255 )	TextCountList = 255;
	if( TextCountMenu > 255 )	TextCountMenu = 255;

	HandleTelexSound();

	if( bShowInfoPad )
		TickInfoPad( deltaTime );
	else
		TickMap( deltaTime );

	HandleMenuKeys( deltaTime );

	HandleMenuMouse( deltaTime );
}

/*****************************************************************************
  FUNCTION:     TickInfoPad
*****************************************************************************/
function TickInfoPad( float deltaTime )
{
	AmbientSound = None;
	InfoBorder_Op = EditDynamicOpacity( InfoBorder_Op, deltaTime );
	Text_Op = EditDynamicOpacity( Text_Op, deltaTime );
	if( Text_Op < 0 )
		ClearText();
}

/*****************************************************************************
  FUNCTION:     ClearText
*****************************************************************************/
function ClearText()
{
	Text_Op = -1;	// instant fade when removing text
}

/*****************************************************************************
  FUNCTION:     EditDynamicOpacity
*****************************************************************************/
function float EditDynamicOpacity( float current, float deltaTime )
{
	if( current < 0 && current > -1 )
	{
		current -= deltaTime * 2;
		if( current < -1 )
			current = -1;
	}
	
	if( current > 0 && current < 1 )
	{
		current += deltaTime * 2;
		if( current > 1 )
			current = 1;
	}

	return current;
}

/*****************************************************************************
  FUNCTION:     EditDynamicOpacity
*****************************************************************************/
function float SetDynamicOpacity( float current, bool bOn )
{
	if( current == 0.0 )
		current = 0.0001; // init fading

	if( bOn )
	{
		if( current > 0 )
			return current;
		else
			return( 1 + current + 0.0001 );
	}
	else 
	{
		if( current < 0 )
			return current;
		else
			return( current - 1 - 0.0001 );
	}
}	

/*****************************************************************************
  FUNCTION:     GetDynamicOpacity
*****************************************************************************/
function float GetDynamicOpacity( float current )
{
	if( current < 0 )
		return( 1 + current );
	else
		return( current );
}

/*****************************************************************************
  FUNCTION:     HandleMenuMouse
*****************************************************************************/
function HandleMenuMouse( float deltaTime)
{
	return;
//	if( WaitMenuKeys > 0 )
//		return;
	if( Level.Player.SmoothMouseY < 0 )
		KeyDown( UpArrow );
	if( Level.Player.SmoothMouseY > 0 )
		KeyDown( DownArrow );
}

/*****************************************************************************
  FUNCTION:     DrawMenu
*****************************************************************************/
function DrawMenu()
{
	if ( !Level.Player.bShowMenu || bShowInfoPad || Credits != None )
		return;

	DrawGeneralBorder();
	DrawMenuBorder();
	DrawOptions();
	DrawList();
	DrawMap();
}

/*****************************************************************************
  FUNCTION:     DrawInfoPad
*****************************************************************************/
function DrawInfoPad()
{
	if ( ! Level.Player.bShowMenu || ! bShowInfoPad )
		return;

	GetDataBank();

	DrawGeneralBorder();
	DrawInfoPadBorder();
	DrawInfoOptions();

	switch( InfoOption )
	{
		case IO_Options:
			InfoBorderOff();
			TextOff();
			break;
		case IO_Objectives:
			InfoBorderOn();
			TextOn();
			DrawObjectives();
			break;
		case IO_Communications:
			TextOn();
			InfoBorderOff();
			DrawCommunicationLog();
			break;
		case IO_Retrieved:
			InfoBorderOn();
			DrawInventoryInfoPads();	// the list to the side
			break;
		case IO_Tactical:
			InfoBorderOn();
			DrawTacticalList();			// draws a list of all available documents
			DrawDocument();				// draws the currently selected document
			break;
		case IO_Exit:
			TextOff();
			InfoBorderOff();
			break;
	}
}


/*****************************************************************************
  FUNCTION:     DrawPopUpObjectives
*****************************************************************************/
function DrawPopUpObjectives()
{
	local int count, slot;

	if( Level.Player.bShowObjectives == 0 || Level.Player.bShowMenu || bLetterBox )
		return;

	for( count = 1; count < Level.MaxObjectives; ++count )
	{
		if( Level.Objective_Title[count] != "" )
		if( Level.Objective_State[count] == 0 )
		{
			DrawPopUpListOption( Level.Objective_Title[count], slot, count == selectedObjective );
			++slot;
		}
	}

	if( slot == 0 ) // found none?
		DrawPopUpListOption( AllObjectivesCompletedString, 0, false );
	else // draw a title
		DrawPopUpListOption( ObjectivesTitleString, -1, false );
}

function InfoBorderOff()
{
		InfoBorder_Op = SetDynamicOpacity( InfoBorder_Op, false );
}

function InfoBorderOn()
{
		InfoBorder_Op = SetDynamicOpacity( InfoBorder_Op, true );
}

function TextOff()
{
		Text_Op = SetDynamicOpacity( Text_Op, false );
}

function TextOn()
{
		Text_Op = SetDynamicOpacity( Text_Op, true );
}

/*****************************************************************************
  FUNCTION      DrawTacticalList
*****************************************************************************/
function DrawTacticalList()
{
	local string theText;
	local bool bSelected;
	local int count;

	bSelected = document.FirstInList( theText );

	if( theText != "" )
	{
		count = 1;
		DrawListOption( theText, count, bSelected );

		while( count < 5 )
		{
			++count;
			bSelected = document.NextInList( theText );
			DrawListOption( theText, count, bSelected );
		}
	}
	else
	{
		TextOff();
		DrawListOption( NoTacticalString, 1, false );
		return;
	}

	TextOn();

	if( InfoMode == IM_SelectList )
		DrawMiniScrollBar( true, true ); // you can always cycle both ways through the tactics list if more than 1 item

	DrawLeftArrow( InfoMode == IM_SelectOption );
	DrawRightArrow( InfoMode == IM_SelectList && document.Scrolls( InfoPadScreenHeight ) );
}

/*****************************************************************************
  FUNCTION      GetDataBank
*****************************************************************************/
function GetDataBank()
{
	local Inventory Inv;

	if( theDataBank != None )
		return;		// this might cause some concern when we do level loading and so forth, hmmmmm

	Inv = Level.Player.Inventory;
	while( Inv != None )
	{
		if( CTV_DataBank( Inv ) != None )
		{
			theDataBank = CTV_DataBank( Inv );
			break;
		}

		Inv = Inv.Inventory;
	}
}

/*****************************************************************************
  FUNCTION      ActivateInfoPad
*****************************************************************************/
function ActivateInfoPad( DS9_InfoPad thePad )
{
	if( ! Level.Player.bShowMenu )
		Level.Player.ShowMenu();

	InfoOption = IO_Retrieved;	

	SelectedInfoPad = thePad;

	if( SelectedInfoPad != None )
		document.GetDocument( SelectedInfoPad.DocumentInfo );
	else
		document.NoDocument();
}

/*****************************************************************************
  FUNCTION      DrawDocument
*****************************************************************************/
function DrawDocument()
{
	InfoPadViewPort();
	
	document.Draw();

	document.UpdateHeight( theCanvas.Cury );

	RestoreDrawingArea();

	ResetCanvas();

	if( InfoMode == IM_SelectText && document.DocumentMaxY > InfoPadScreenHeight )
		DrawScrollBar( document.CanScrollUp( InfoPadScreenHeight ), document.CanScrollDown( InfoPadScreenHeight )  );
}

/*****************************************************************************
  FUNCTION      DrawCommunicationLog
*****************************************************************************/
function DrawCommunicationLog()
{
	local int i;
	local float count;
	local int lines;
	local string prevSpeaker;

	if( theDataBank == None )
		return;

	i = CommunicationDialogLine;

	if( theDataBank.NumLines == 0 )
	{
		DrawCommunicationLogLine( EmptyLogString, 0, true );
	}
	else
	{
		SaveDrawingArea();
	
		theCanvas.ClipX *= 0.8; 

		while( count < MaxInfoTextLines && i < theDataBank.NumLines )
		{
			if( theDataBank.FirstLineInGroup( i ) ) // first in group?
				count += 0.5; // shift it down 1 slot

			if( count < MaxInfoTextLines && i < theDataBank.NumLines )
			{} else break;

			// we only draw the name if it's the first in a group - ie - 5 lines a row by obanak only makes 1 obanak for the first line
			if( prevSpeaker != theDataBank.Speaker[i] || theDataBank.FirstLineInGroup( i ) )
				DrawCommunicationLogLine( theDataBank.Speaker[ i ], count, true );
			prevSpeaker = theDataBank.Speaker[ i ];
			lines = DrawCommunicationLogLine( theDataBank.DataLog[ i ], count, false );

			++i;
			count += lines;
		}

		theCanvas.ClipX = saveClipX;
		theCanvas.ClipY = saveClipY;

		// draw the scroll bar
		if( CommunicationDialogLine > 0 )
			bCanScrollLogUp = true;
		else
			bCanScrollLogUp = false;
		if( i < theDataBank.NumLines )
			bCanScrollLogDown = true;
		else
			bCanScrollLogDown = false;

		if( ( bCanScrollLogUp || bCanScrollLogDown ) && InfoMode == IM_SelectText )
			DrawScrollBar( bCanScrollLogUp, bCanScrollLogDown );
	}

	DrawRightArrow( InfoMode == IM_SelectOption && ( bCanScrollLogUp || bCanScrollLogDown ) );
}

function ConfirmSelectedObjective()
{
	if( Level.Objective_State[selectedObjective] == 0 )
		return;

	while( Level.Objective_State[selectedObjective] != 0 && selectedObjective < Level.MaxObjectives )
		++selectedObjective;
}

/*****************************************************************************
  FUNCTION      DrawObjectives
*****************************************************************************/
function DrawObjectives()
{
	local int count, slot;

	local int base, numObj;
	local int reverse, temp;
	local int below, above;

	ConfirmSelectedObjective();

	base = selectedObjective;

	while( base > 1 && reverse < 1 )
	{
		--base;

		while( base > 1 && ( Level.Objective_Title[base] == "" || Level.Objective_State[base] != 0 ) )
			--base;

		++reverse;		
	}

	// count below and above
	for( temp = 1; temp < Level.MaxObjectives; ++temp )
	{
		if( Level.Objective_Title[temp] != "" && Level.Objective_State[temp] == 0 )
		{
			if( temp > base )
				++below;
			if( temp < base )
				++above;
		}	
	}

	while( above > 0 && below < 4 && base > 1 )
	{
		--base;

		while( base > 1 && ( Level.Objective_Title[base] == "" || Level.Objective_State[base] != 0 ) )
			--base;

		--above;
		++below;
	}
	
	for( count = base; count < Level.MaxObjectives; ++count )
	{
		if( Level.Objective_Title[count] != "" )
		if( Level.Objective_State[count] == 0 )
		{
	    	++slot;
			DrawListOption( Level.Objective_Title[count], slot, count == selectedObjective, Level.Objective_State[count] > 0 );

			if( slot > 4 )
				break;
		}
	}

	if( slot == 0 ) // found none?
	{
		DrawListOption( AllObjectivesCompletedString, 1, false );
		return;
	}

	if( selectedObjective < 1 || selectedObjective >= Level.MaxObjectives )
		return;

	document.GetObjectives( selectedObjective );

	DrawDocument();

	DrawLeftArrow( InfoMode == IM_SelectOption && slot > 1 );

	DrawRightArrow( ( slot < 2 || InfoMode == IM_SelectList ) && InfoMode != IM_SelectText && document.Scrolls( InfoPadScreenHeight )  );
		
	if( numObj > 1 && InfoMode == IM_SelectList )
		DrawMiniScrollBar( true, true ); 
}

/*****************************************************************************
  FUNCTION      DrawInventoryInfoPads
*****************************************************************************/
function DrawInventoryInfoPads()
{
	// FIXME - if there will ever be more than 5 pads per level this system needs scrolling added

	local Inventory Inv;
	local int count;

	Inv = Level.Player.Inventory;

	while( Inv != None )
	{
		if( DS9_InfoPad( Inv ) != None )
		{
			if( selectedInfoPad == None )
				selectedInfoPad = DS9_InfoPad( Inv );

			++count;

			document.GetDocData( DS9_InfoPad( Inv ).DocumentInfo, DS9_InfoPad( Inv ).FileName );

			if( count <= 5 )
			{
				if( document.Title == "" )
					DrawListOption( "Untitled Document", count, DS9_InfoPad( Inv ) == SelectedInfoPad );
				else
					DrawListOption( document.Title, count, DS9_InfoPad( Inv ) == SelectedInfoPad );
			}
		}

		Inv = Inv.Inventory;
	}

	if( count == 0 )
	{
		DrawListOption( NoInfoPadsString, 1, false );
		selectedInfoPad = None;
		TextOff();
		DrawRightArrow( false );
	}
	else
	{
		TextOn();

		DrawRightArrow( (InfoMode == IM_SelectList || count < 2 ) && document.Scrolls( InfoPadScreenHeight )  );

		if( count > 5 && InfoMode == IM_SelectList )
			DrawMiniScrollBar( true, true ); // FIX ME - if we have more than five we need to know if up and down scrolling works
	}
	
	DrawLeftArrow( InfoMode == IM_SelectOption && count > 1 );

	if( SelectedInfoPad != None )
	{
		document.GetDocData( SelectedInfoPad.DocumentInfo, SelectedInfoPad.FileName );
		DrawDocument();
	}
}

/*****************************************************************************
  FUNCTION      DrawPopUpListOption
*****************************************************************************/
function DrawPopUpListOption( String theText, int slot, bool bSelected )
{
	local float XP, YP, GraphicYP;
	local Texture theTex;
	local float locy;

	ConfirmSelectedObjective();

	locy = slot - 1;

	if( slot == -1 )
		locy = -2.2; // hack to get title slightly off

	GraphicYP = 0.3 + 0.03 * locy;

	XP = 0.1;
	YP = 0.3 + 0.01333333 + 0.03 * locy;

	if( theCanvas.ClipX == 512 )
		GraphicYP -= 0.00166;

	if( ! bSelected )
		theTex = Texture'H_OBJ_Dark01';		
	else
		theTex = Texture'H_OBJ_Light01';		

	theTex.SetHudData( XP - 0.02, GraphicYP, 3, Center );
	theTex.DrawOpaque( theCanvas, GetDynamicOpacity( 1.0 ) );

	theCanvas.Style = 3; // translucent

	if( bSelected )
		DrawText( theText, XP, YP, Big_Light, 255, false, true, Center );
	else
		DrawText( theText, XP, YP, Big_Dark, 255, false, true, Center );
}

/*****************************************************************************
  FUNCTION      DrawListOption
*****************************************************************************/
function DrawListOption( String theText, int slot, bool bSelected, optional bool bFaded )
{
	local float XP, YP, GraphicYP;
	local Texture theTex;

	GraphicYP = 0.1333333 + 0.0266666 * ( slot - 1 );

	XP = 0.5;
	YP = 0.145833333 + 0.02666666 * ( slot - 1 );

	if( ! bSelected )
		theTex = Texture'P_ButtonB1';		
	else
		theTex = Texture'P_ButtonB2';		



	theTex.SetHudData( 0.485, GraphicYP, 3, Center );

	if( bFaded )
		theTex.DrawOpaque( theCanvas, GetDynamicOpacity( InfoBorder_Op * 0.5 ) );
	else
		theTex.DrawOpaque( theCanvas, GetDynamicOpacity( InfoBorder_Op ) );

	// shift if we will be using the micro font
	if( theCanvas.ClipX <= 400 )
		YP += ( 1.0 / 400.0 );

	if( theCanvas.ClipX < 400 )
		XP += ( 1.0 / 400.0 );	// shift to right for small fonts to get off of buttons

	if( bFaded )
		theCanvas.SetColor( 128, 128, 128 );

	if( bSelected )
		DrawText( theText, XP, YP, Med_Orange2, TextCountList, false, true, Center );
	else
		DrawText( theText, XP, YP, Med_Orange1, TextCountList, false, true, Center );

	if( bFaded )
		theCanvas.SetColor( 255, 255, 255 );

}

/*****************************************************************************
  FUNCTION      DrawCommunicationLogLine
*****************************************************************************/
function int DrawCommunicationLogLine( String theText, float Line, bool bSpeakerName )
{
	local float XP, YP, GraphicYP;
	local Texture theTex;
	local int lines;
	local float width, height;

//	if( bSpeakerName )
//		XP = 0.18;
//	else
		XP = 0.265;

	YP = 0.3266666 + 0.02666666 * Line;
	theCanvas.SetOpacity( Text_Op );

	lines = 1;

	if( bSpeakerName )
	{
		theCanvas.TextSize( theText, width, height );
		width += 10;
		width  /= saveClipX;
		XP -= width;
	}

	if( bSpeakerName )
		LogDrawText( theText, XP, YP, Med_Purple2  );
	else if( theText == StaticLogLine )
		lines = LogDrawText( theText, XP, YP, Med_Orange1 );
	else
		lines = LogDrawText( theText, XP, YP, Med_Orange2 );

	theCanvas.SetOpacity( Text_Op );

	return lines;
}

/*****************************************************************************
  FUNCTION      DrawInfoOptions
*****************************************************************************/
function DrawInfoOptions()
{
	DrawInfoOption( PadExitString,						1,		InfoOption == IO_Exit			);
	DrawInfoOption( PadMissionString,					2,		InfoOption == IO_Objectives		);
	DrawInfoOption( PadTacticalString,					3,		InfoOption == IO_Tactical		);
	DrawInfoOption( PadCommunicationsString,			4,		InfoOption == IO_Communications	);
	DrawInfoOption( PadRetrievedString,					5,		InfoOption == IO_Retrieved		);
	DrawInfoOption( PadOptionsString,					6,		InfoOption == IO_Options		);
}

/*****************************************************************************
  FUNCTION      DrawLeftArrow 
*****************************************************************************/
function DrawLeftArrow( bool bSelected )
{
	DrawArrow( bSelected, 0.41875, 0.24166666 );	// the arrow on the left
}

/*****************************************************************************
  FUNCTION      DrawRightArrow
*****************************************************************************/
function DrawRightArrow( bool bSelected )
{
	DrawArrow( bSelected, 0.79375, 0.24166666 );	// the arrow on the right
}

/*****************************************************************************
  FUNCTION      DrawOptions
*****************************************************************************/
function DrawOptions()
{
	DrawMenuOption( NewGameString,		1,		1,		MenuOption == MO_NewGame	&& MenuMode == MM_SelectOption	);
	DrawMenuOption( LoadGameString,		1,		2,		MenuOption == MO_LoadGame	&& MenuMode == MM_SelectOption	);
	
	if( bSaveOption )
	{
		DrawMenuOption( SaveGameString,	1,		3,		MenuOption == MO_SaveGame	);
		DrawMenuOption( OptionsString,	2,		4,		MenuOption == MO_Options	);
		DrawMenuOption( QuitString,		3,		5,		MenuOption == MO_Quit		);
	}
	else
	{
		DrawMenuOption( OptionsString,	2,		3,		MenuOption == MO_Options	);
		DrawMenuOption( QuitString,		3,		4,		MenuOption == MO_Quit		);
	}
}

/*****************************************************************************
  FUNCTION      DrawInfoOption
*****************************************************************************/
function DrawInfoOption( String theText, int slot, bool bSelected )
{
	local float XP, YP, GraphicYP;
	local Texture theTex;

	XP = 0.18;
	YP = 0.119166666 + 0.02666666 * ( slot - 1 );

	GraphicYP = 0.1066666 + 0.0266666 * (slot-1);

	if( ! bSelected )
	{
		if( slot != 6 ) // purple exit
			theTex = Texture'O_Button_A02';
		else
			theTex = Texture'P_ButtonA1';		
	}
	else
	{
		if( slot != 6 ) // purple exit
			theTex = Texture'O_Button_A01x';
		else
			theTex = Texture'P_ButtonA2';		
	}

	theTex.SetHudData( 0.165, GraphicYP, 3, Center );
	theTex.Draw( theCanvas );

	// if screen size is 400 or less we will be using the micro font and need to adjust positioning
	if( theCanvas.ClipX <= 400 )
		YP += ( 1.0 / 400.0 );

	if( theCanvas.ClipX < 400 )
		XP += ( 1.0 / 400.0 );	// shift to right for small fonts to get off of buttons

	if( slot == 6 ) // this is the exit option which appears purple instead of orange
	{
		if( bSelected )
			DrawText( theText, XP, YP, Med_Purple2, TextCountMenu, false, true, Center );
		else
			DrawText( theText, XP, YP, Med_Purple1, TextCountMenu, false, true, Center );
	}
	else
	{
		if( bSelected )
			DrawText( theText, XP, YP, Med_Gold2, TextCountMenu, false, true, Center );
		else
			DrawText( theText, XP, YP, Med_Gold1, TextCountMenu, false, true, Center );
	}
}

/*****************************************************************************
  FUNCTION      DrawMenuOption
*****************************************************************************/
function DrawMenuOption( String theText, int colorCode, int slot, bool bSelected )
{
	local float XP, YP, GraphicYP;
	local Texture theTex, theBox;
	local EHudFont theFont;
	local float opacity;

	opacity = 1.0;

	XP = 0.18;
//	YP = 0.502833333 + 0.0486666666 * ( slot - 1 );
	YP = 0.5024166666 + 0.0486666666 * ( slot - 1 );

	// can never get everything to line up perfectly so here goes our kludge list
	if( theCanvas.ClipX == 800 && slot == 3 )
		YP += 0.000833333;						// the infamous 3 slot is off by 1 pixel in my favorite res
	

	GraphicYP = 0.48166666 + 0.0486666666 * (slot-1);

	switch( colorCode )
	{
		case 1:
			if( ! bSelected )
			{
				theTex = Texture'O_SelectL_B01';
				theBox = Texture'O_SelectS_B01';
				theFont = Big_Orange1;
			}
			else
			{
				theTex = Texture'O_SelectL_B02';
				theBox = Texture'O_SelectS_B02';	
				theFont = Big_Orange2;	
			}
			break;
		case 2:
			if( ! bSelected )
			{
				theTex = Texture'O_SelectL_A02';
				theBox = Texture'O_SelectS_A02';	
				theFont = Big_Gold1;		
			}
			else
			{
				theTex = Texture'O_SelectL_A01x';
				theBox = Texture'O_SelectS_A01x';
				theFont = Big_Gold2;			
			}
			break;
		case 3:
			if( ! bSelected )
			{
				theTex = Texture'O_SelectL_C01';
				theBox = Texture'O_SelectS_C01';
				theFont = Big_Purple1;			
			}
			else
			{
				theTex = Texture'O_SelectL_C02';
				theBox = Texture'O_SelectS_C02';
				theFont = Big_Purple2;			
			}
			break;
	}

	if( theText == SaveGameString && Level.Player.Health <= 0 )
		opacity = 0.3;

	SmoothOff();

	theTex.SetHudData( XP, GraphicYP, 3, Center );
	theTex.DrawOpaque( theCanvas, opacity );

	theBox.SetHudData( 0.26, GraphicYP, 3, Center );
	theBox.DrawOpaque( theCanvas, opacity );

	SmoothOn();

	if( theText == SaveGameString && Level.Player.Health <= 0 )
		theCanvas.SetColor( 64, 64, 64 );

	if( bSelected )
		DrawText( theText, 0.275, YP, theFont, TextCountMenu, false, true, Center );
	else
		DrawText( theText, 0.275, YP, theFont, TextCountMenu, false, true, Center );

	theCanvas.SetColor( 255, 255, 255 );
}

/*****************************************************************************
  FUNCTION      DrawMenuBorder
*****************************************************************************/
function DrawMenuBorder()
{
	SmoothOff();

	Texture'O_Sep_A01x'.Draw( theCanvas );
	Texture'O_Sep_B01'.Draw( theCanvas );
	Texture'O_Sep_C01'.Draw( theCanvas );
	Texture'O_Sep_D01'.Draw( theCanvas );

	SmoothOn();
}

/*****************************************************************************
  FUNCTION      DrawScrollBar
*****************************************************************************/
function DrawScrollBar( bool bUpBright, bool bDownBright )
{
	Texture'O_Bar_B01'.Draw( theCanvas );
	Texture'O_Bar_B02'.Draw( theCanvas );

	if( bUpBright )
		Texture'O_Bar_C02'.Draw( theCanvas );
	else
		Texture'O_Bar_C01'.Draw( theCanvas );

	if( bDownBright )
		Texture'O_Bar_D02'.Draw( theCanvas );
	else
		Texture'O_Bar_D01'.Draw( theCanvas );
}

/*****************************************************************************
  FUNCTION      DrawMiniScrollBar
*****************************************************************************/
function DrawMiniScrollBar( bool bUpBright, bool bDownBright )
{
	Texture'P_BarA'.Draw( theCanvas );

	if( bUpBright )
		Texture'P_Bar_C02'.Draw( theCanvas );
	else
		Texture'P_Bar_C01'.Draw( theCanvas );

	if( bDownBright )
		Texture'P_Bar_D02'.Draw( theCanvas );
	else
		Texture'P_Bar_D01'.Draw( theCanvas );
}

/*****************************************************************************
  FUNCTION      DrawGeneralBorder
*****************************************************************************/
function DrawGeneralBorder()
{
	SmoothOff();

	Texture'O_Border_V01'.Draw( theCanvas );
	Texture'O_Border_V02'.Draw( theCanvas );
	Texture'O_Border_V03'.Draw( theCanvas );
	Texture'O_Border_V04'.Draw( theCanvas );

	Texture'O_Border_V05'.Draw( theCanvas );
	Texture'O_Border_V06'.Draw( theCanvas );
	Texture'O_Border_V07'.Draw( theCanvas );
	Texture'O_Border_V08'.Draw( theCanvas );

	Texture'O_Border_C01'.Draw( theCanvas );
	Texture'O_Border_D01'.Draw( theCanvas );
	Texture'O_Border_E01'.Draw( theCanvas );
	Texture'O_Border_F01'.Draw( theCanvas );

	Texture'O_Border_A01x'.Draw( theCanvas );
	Texture'O_Border_B01'.Draw( theCanvas );

	SmoothOn();

SmoothOff();

	Texture'O_Border_G01'.Draw( theCanvas );
	Texture'O_Border_H01'.Draw( theCanvas );
	Texture'O_Border_I01'.Draw( theCanvas );
	Texture'O_Border_J01'.Draw( theCanvas );

SmoothOn();
}

/*****************************************************************************
  FUNCTION      DrawInfoPadBorder
*****************************************************************************/
function DrawInfoPadBorder()
{
	SmoothOff();

	Texture'P_BorderA'.DrawOpaque( theCanvas, GetDynamicOpacity( InfoBorder_Op ) );
	Texture'P_BorderB'.DrawOpaque( theCanvas, GetDynamicOpacity( InfoBorder_Op ) );

	SmoothOn();
}

/*****************************************************************************
  FUNCTION      DrawArrow
*****************************************************************************/
function DrawArrow( bool bSelected, float XP, float YP )
{
	Texture'O_LArrow_A01x'.SetHudData( XP, YP, 3, Center );


	YP -= 0.00166666;
	XP += 0.01;

	SmoothOff();

	if( bSelected )
	{
		Texture'O_LArrow_A01x'.DrawOPaque( theCanvas, 1.0 );
		Texture'O_LArrow_B01'.SetHudData( XP, YP, 3, Center );
		Texture'O_LArrow_B01'.Draw( theCanvas );
	}
	else
	{
		Texture'O_LArrow_A01x'.DrawOPaque( theCanvas, 0.2 );
		Texture'O_LArrow_B02'.SetHudData( XP, YP, 3, Center );
		Texture'O_LArrow_B02'.DrawOpaque( theCanvas, 0.2 );
	}

	SmoothOn();
}

/*****************************************************************************
  FUNCTION      DrawPose
*****************************************************************************/
function DrawPose()
{
	if( meshActor == none )
		return;

	switch( CharacterOption )
	{
		case CO_Sisko:
			meshActor.DisplayCharacterInMenu( theCanvas, 1 );
			meshActor.Draw( theCanvas );
			break;
		case CO_Kira:	
			meshActor.DisplayCharacterInMenu( theCanvas, 2 );
			meshActor.Draw( theCanvas );
			break;
		case CO_Worf:
			meshActor.DisplayCharacterInMenu( theCanvas, 3 );
			meshActor.Draw( theCanvas );
			break;
	}

	ResetCanvas();
}

/*****************************************************************************
  FUNCTION      DrawCharacterList
*****************************************************************************/
function DrawCharacterList()
{
	if( bChooseTraining )
	{
		DrawListItem( ChoosePlayGameString,	TrainOption == TO_Play && MenuMode == MM_SelectList,	1 );
		DrawListItem( ChooseTrainingString,	TrainOption == TO_Train  && MenuMode == MM_SelectList,	2 );
	}
	else
	{
		DrawListItem( SiskoString,	CharacterOption == CO_Sisko && MenuMode == MM_SelectList,	1 );
		DrawListItem( KiraString,	CharacterOption == CO_Kira && MenuMode == MM_SelectList,	2 );
		DrawListItem( WorfString,	CharacterOption == CO_Worf && MenuMode == MM_SelectList,	3 );
	}

	if( MenuMode != MM_SelectOption )
		DrawScrollBar( true, true );
}

/*****************************************************************************
  FUNCTION      CheckSelectedLoadFile
*****************************************************************************/
function CheckSelectedLoadFile()
{
	if( SelectedLoadFile > TotalLoadFiles )
		SelectedLoadFile = TotalLoadFiles;
	if( SelectedLoadFile < 1 )
		SelectedLoadFile = 1;

	FirstDisplayedLoadFile = SelectedLoadFile - 7;

	if( FirstDisplayedLoadFile + MaxInfoTextLines - 1 > TotalLoadFiles + 1 )
		FirstDisplayedLoadFile = TotalLoadFiles + 1 - MaxInfoTextLines + 1;
	if( FirstDisplayedLoadFile < 1 )
		FirstDisplayedLoadFile = 1;
}

/*****************************************************************************
  FUNCTION      HudLoadFile
*****************************************************************************/
event HudLoadFile( String fileName )
{
//	bGotEnterKeyUp = false;
	Level.Player.ClientTravel( "?LOAD=" $ fileName, TRAVEL_Absolute, false);
}

/*****************************************************************************
  FUNCTION      DrawLoadGameFile
*****************************************************************************/
event DrawLoadGameFile( int id, String theName, String theTime )
{
	CountFiles = id;

	if( id < FirstDisplayedLoadFile )
		return;

	if( id >= FirstDisplayedLoadFile + MaxInfoTextLines - 1 )
		return;

	if( TotalLoadFiles > 0 )
	{
		DrawListItem( theName,	SelectedLoadFile == id && MenuMode == MM_SelectList,	id - FirstDisplayedLoadFile + 1, false );
		DrawListItem( theTime,	SelectedLoadFile == id && MenuMode == MM_SelectList,	id - FirstDisplayedLoadFile + 1, true );
	}

	if( id == SelectedLoadFile )
	{
		if( theName == "QuickSave" )
			SelectedLoadFileName = "  '" $ theName $ "'";
		else
			SelectedLoadFileName = "  '" $ theName $ " " $ theTime $ "'";	// save it in case of delete
	}
}

/*****************************************************************************
  FUNCTION      DrawGameList
*****************************************************************************/
function DrawGameList()
{
	// native hud function
	CountFiles = 0;
	DrawLoadGameList();	// hud passes back DrawLoadGameFile events
	TotalLoadFiles = CountFiles;

	if( TotalLoadFiles > 0 )
		DrawArrow( MenuMode == MM_SelectOption, 0.4175, 0.31 );

	if( TotalLoadFiles <= 0 && MenuMode == MM_SelectList )
		MenuMode = MM_SelectOption;

	CheckSelectedLoadFile();

	if( MenuMode != MM_SelectOption )
		DrawScrollBar( true, true );
}

/*****************************************************************************
  FUNCTION      ChangeSelectedLoadFile
*****************************************************************************/
function ChangeSelectedLoadFile( int delta )
{
	local int old;
	old = SelectedLoadFile;
	SelectedLoadFile += delta;
	if( SelectedLoadFile > TotalLoadFiles )
		SelectedLoadFile = 1;
	if( SelectedLoadFile < 1 )
		SelectedLoadFile = TotalLoadFiles;
	CheckSelectedLoadFile();

	if( old != SelectedLoadFile )
		GoodSound();
	else
		BadSound();
}

/*****************************************************************************
  FUNCTION      DrawList
*****************************************************************************/
function DrawList()
{
	switch( MenuOption )
	{
		case MO_NewGame:
			DrawCharacterList();
			DrawPose();
			DrawArrow( MenuMode == MM_SelectOption, 0.4175, 0.31 );
			break;
		case MO_LoadGame:
			DrawGameList();
			break;
	}
}

/*****************************************************************************
  FUNCTION      DrawListItem
*****************************************************************************/
function DrawListItem( string theText, bool bSelected, int slot, optional bool bSub )
{
	local float XP, YP, TXP, YPGraphic;

	YP = 0.295416666 + 0.02666666 * slot;

	XP = 0.4759;

	TXP = 0.497;

	if( bSub )
		TXP += 0.22;

	YPGraphic = 0.31 + 0.02666666 * (slot-1);

	if( !bSub )
	{
		SmoothOff();

		if( bSelected )
		{
			Texture'O_Button_A01x'.SetHudData( XP, YPGraphic, 3, Center );
			Texture'O_Button_A01x'.DrawOpaque( theCanvas, 1.0 );
		}
		else
		{
			Texture'O_Button_A02'.SetHudData( XP, YPGraphic, 3, Center );
			Texture'O_Button_A02'.DrawOpaque( theCanvas, 1.0 );	
		}

		SmoothOn();
	}

	if( theCanvas.ClipX <= 400 )
		YP += ( 1.0 / 400.0 );		// adjust for the micro font 1 pixel down

	if( bSelected )
		DrawText( theText, TXP, YP, Med_Gold2, TextCountList, false, true, Center );
	else
		DrawText( theText, TXP, YP, Med_Gold1, TextCountList, false, true, Center );
}

/**************************************************************************************
			
						Game System

***************************************************************************************/

/*****************************************************************************
  FUNCTION:     PostBeginPlay
*****************************************************************************/
function PostBeginPlay()
{
	local int i;

	UpdateInSoftWareMode();

	Super.PostBeginPlay();
	ScanForSOSBeacons();
	ScanForInfos();
	GetArmorBeltPtr();

	lastHealth = Level.Player.Health;
	SetFlick( Texture'H_Com_Close_B01', Play_Stop_Immediate );
	SetFlick( Texture'H_Com_Close_B02', Play_Stop_Immediate );
	SetFlick( Texture'H_Com_Close_B03', Play_Stop_Immediate );

	SetFlick( Texture'H_Com_Close_V01', Play_Stop_Immediate );
	SetFlick( Texture'H_Com_Close_V02', Play_Stop_Immediate );
	SetFlick( Texture'H_Com_Close_V03', Play_Stop_Immediate );

	SetFlick( Texture'H_Tri_B_Close', Play_Stop_Immediate );
	SetFlick( Texture'H_Tri_V_Close', Play_Stop_Immediate );
	SetFlick( Texture'H_Rep_B_Close', Play_Stop_Immediate );
	SetFlick( Texture'H_Inv_B_Close', Play_Stop_Immediate );
	SetFlick( Texture'H_Med_Meter',	  Play_Stop_Immediate );
	SetFlick( Texture'H_Shi_Meter',	  Play_Stop_Immediate );

	SetFlickSpeed( Texture'H_ForceField_EnergyWave', 0.5 );

	if( Level.bIntroLevel )
		Level.Player.bShowMenu = True;

	if( Level.bIntroLevel )
		bSaveOption = false;
	else
		bSaveOption = true;

	document = Spawn( class'CTVE_Document', self );

	meshActor = Spawn( class'DS9_Hud_Mesh_Actor', self );
	meshActor.SetMugShot( Level.Player );	// temp test

	CountCommunicationNames();

	Map_Arrow1_YP = Map_Arrow_Min_YP;
	Map_Arrow2_YP = Map_Arrow_Min_YP;
	Map_Arrow3_YP = Map_Arrow_Max_YP;
	Map_Arrow4_YP = Map_Arrow_Max_YP;
	Map_Arrow1_Dest_YP = Map_Arrow_Max_YP;
	Map_Arrow2_Dest_YP = Map_Arrow_Max_YP;
	Map_Arrow3_Dest_YP = Map_Arrow_Min_YP;
	Map_Arrow4_Dest_YP = Map_Arrow_Min_YP;

	InitMapCoords();

	FindStrikeFighter();
}


/*****************************************************************************
  FUNCTION:     FindStrikeFighter
*****************************************************************************/
function FindStrikeFighter()
{
	local actor A;
	foreach AllActors( class'Actor', A ) 
	{
		if( A.IsA( 'Baj_StrikeFighter' ) )
			StrikeFighterPTR = A;
	}
}

/*****************************************************************************
  FUNCTION:     InitMapCoords
*****************************************************************************/
function InitMapCoords()
{
	NewMapCoords( X_DS9, Y_DS9, DeepSpaceNineString, true );
	Map_XP_Position = Map_XP_Desired;		// do not scroll
	Map_YP_Position = Map_YP_Desired;
}

/*****************************************************************************
  FUNCTION:     ResetMapCoords
*****************************************************************************/
function ResetMapCoords()
{
	local String mapName;
	local String subName;
	local String Ltest;
	local String mission;

	// now set our scrolling destination based on the map we are
	mapName = GetMapTitle();

	mapName = Caps( MapName );

	subName = Left( mapName, 9 );

	Ltest = Right( subName, 1 );

	mission = Left( mapName, 3 );

	if( lTest == "L" )
		subName = Left( subName, 8 );

	// ok, now we have subName = Mxx_Name
	if( mission == "M01" )
	{
		if( subName == "M01_SISKO" || subName == "M01_WORF" )
			NewMapCoords( X_ScienceVessel, Y_ScienceVessel, BajoranScienceVesselString );
		else if( subName == "M01_KIRA" )
			NewMapCoords( X_Bajor, Y_Bajor, BajorString );
	}
	else  if( mission == "M03" )
		NewMapCoords( X_Jerrado, Y_Jerrado, JerradoString );
	else if( mission == "M04" )
		NewMapCoords( X_DS9, Y_DS9, DeepSpaceNineString );
	else if( mission == "M05" || mission == "M06" )
		NewMapCoords( X_SR3, Y_SR3, SR3String );
	else if( mission == "M07" )
	{
		if( mapName == "M07_SISKOL2" )
			NewMapCoords( X_Shipyard, Y_Shipyard, DominionShipYardString );
		else
			NewMapCoords( X_Arduria, Y_Arduria, ArduriaString );
	}
	else if( mission == "M10" )
		NewMapCoords( X_HasTerral, Y_HasTerral, HasTerralString );
	else if( mission == "M11" )
		NewMapCoords( X_DS9, Y_DS9, DeepSpaceNineString );
}

/*****************************************************************************
  FUNCTION:     CountCommunicationNames
*****************************************************************************/
function CountCommunicationNames()
{
	NumCommunicationNames = 0;

	if( Level.bSisko )	++NumCommunicationNames;
	if( Level.bWorf )	++NumCommunicationNames;
	if( Level.bKira )	++NumCommunicationNames;
	if( Level.bObrien ) ++NumCommunicationNames;
	if( Level.bDax )	++NumCommunicationNames;
	if( Level.bBashir ) ++NumCommunicationNames;
	if( Level.bOdo )	++NumCommunicationNames;
	if( Level.bGarak )	++NumCommunicationNames;
	if( Level.bObanak ) ++NumCommunicationNames;
}

/*****************************************************************************
  FUNCTION:     DrawWeaponStats
*****************************************************************************/
function DrawWeaponStats()
{
	local Texture WeaponTexture;
	local FliTexture theFlick;
	local int Ammo;
	local CTV_Weapon displayWeapon;
	local bool bFade;

	SmoothOff();

	if( ( bShowingModulation || bShowingWeaponMenu ) && bShowingSupply1 )
		Texture'H_Wep_V_Left_Up'.Draw( theCanvas );
	else if( bShowingWeaponMenu || bShowingModulation )
		Texture'H_Wep_V_Up'.Draw( theCanvas );
	else if( bShowingSupply1 )
		Texture'H_Wep_V_Left'.Draw( theCanvas );	
	else
		Texture'H_Wep_V_Single'.Draw( theCanvas );	

	SmoothOn();

	Texture'H_Wep_B'.Draw( theCanvas );
	
	DrawHudString( HudWeaponString, 0.87, 0.97604166, LowerRight );

	displayWeapon = CTV_Weapon ( Level.Player.Weapon );

	if( displayWeapon == None )
	{
		Texture'H_Hand'.SetHudData( H_Wep_Icon_XP, H_Wep_Icon_YP, H_Wep_Icon_Style, LowerRight );
		Texture'H_Hand'.Draw( theCanvas );
		if( ! bShowingWeaponMenu ) // need to make sure flick is off
			SetFlick( Texture'H_Hand', Play_Stop );
		return;
	}

/* add this back in to have prev weapon displayed faded when you have tricorder selected
	bFade = false;
	if( displayWeapon.bNormalWeapon == False )
	{
		bFade = True;
		displayWeapon = displayWeapon.LastWeaponSelected;
	}

	if( displayWeapon == None )
	{
		Texture'H_Hand'.SetHudData( H_Wep_Icon_XP, H_Wep_Icon_YP, H_Wep_Icon_Style, LowerRight );
		Texture'H_Hand'.Draw( theCanvas );
		return;
	}
*/

	WeaponTexture = displayWeapon.HudTexture;

	if( WeaponTexture != None )
	{
		WeaponTexture.SetHudData( H_Wep_Icon_XP, H_Wep_Icon_YP, H_Wep_Icon_Style, LowerRight );
		
		if( bFade )
			WeaponTexture.DrawOpaque( theCanvas, 0.5 );
		else
			WeaponTexture.Draw( theCanvas );		
	}
		
	Ammo = displayWeapon.AmmoCount();

	if( Level.Player.Weapon != None )
	if( CTV_Weapon ( Level.Player.Weapon ).bNormalWeapon == True )
	if( Level.Player.Weapon.Tag != 'DS9_Batleth' )	// no ammo numbers for batleth
	if( !bFade )
	{
		if( theCanvas.ClipX < 800 ) // super small
			DrawNumber( Ammo, H_Wep_Num_Text_XP, H_Wep_Num_Text_YP - 0.007, Justify_Center, Numbers, LowerRight );
		else
			DrawNumber( Ammo, H_Wep_Num_Text_XP, H_Wep_Num_Text_YP, Justify_Center, Numbers, LowerRight );
	}

	if( ! bShowingWeaponMenu ) // need to make sure flick is off
		SetFlick( WeaponTexture, Play_Stop );
}

/*****************************************************************************
  FUNCTION:     ActivateWeaponMenu
*****************************************************************************/
function ActivateWeaponMenu()
{
	local Inventory Inv;

	WeaponMenuSelected = None; // init as none and see if we can set it
	WeaponMenuPrev = None;
	WeaponMenuNext = None;

	if( Level.Player.Weapon == None )
		HandMenuSlot = 1;

	if( HandMenuSlot == 1 ) // currently we have the null wpn selected
		WeaponMenuSelected = None;
	else if( CTV_Weapon (Level.Player.Weapon) != None )
		WeaponMenuSelected = CTV_Weapon (Level.Player.Weapon);
	else
	{
		// we need to find a weapon in the menu list to use as the seed selection
		Inv = Level.Player.Inventory;

		while( Inv != None )
		{
			if( CTV_Weapon ( Inv ) != None )
				break;
			Inv = Inv.Inventory;
		}

		if( CTV_Weapon ( Inv ) != None )
			WeaponMenuSelected = CTV_Weapon ( Inv );
	}

	if( WeaponMenuSelected != None || HandMenuSlot == 1 )
		bShowingWeaponMenu = True;

	DetermineWeaponMenu();
}

/*****************************************************************************
  FUNCTION:     DrawWeaponMenuTextSlot
  DESCRIPTION:  Debugging function
  REVISIONS:    99-09-07 Michel
*****************************************************************************/
function DrawWeaponMenuTextSlot( int slot )
{
	local CTV_Weapon weapon;
	local float xp, yp;

	xp = 0.1;
	yp = 0.2 + slot * 0.1;

	if( HandMenuSlot == slot )
		DrawText( "Hand", XP, YP, Big_Light, 255 );
	else
	{
		switch( slot )
		{
			case 0:
				weapon = WeaponMenuPrev;
				break;
			case 1:
				weapon = WeaponMenuSelected;
				break;			
			case 2:
				weapon = WeaponMenuNext;
				break;
		}

		if( weapon == None )
			DrawText( "None", XP, YP, Big_Light, 255 );
		else
			DrawText( weapon.ItemName, XP, YP, Big_Light, 255 );
	}
}

/*****************************************************************************
  FUNCTION:     DrawWeaponMenuText
  DESCRIPTION:  Debugging function
  REVISIONS:    99-09-07 Michel
*****************************************************************************/
function DrawWeaponMenuText()
{
	DrawWeaponMenuTextSlot( 0 );
	DrawWeaponMenuTextSlot( 1 );
	DrawWeaponMenuTextSlot( 2 );

	DrawText( "HandMenuSlot " $HandMenuSlot, 0.1, 0.5, Big_Light, 255 );
}

/*****************************************************************************
  FUNCTION:     NextMenuWeapon
  DESCRIPTION:
  REVISIONS:    99-09-07 Michel
*****************************************************************************/
function NextMenuWeapon()
{
	if( HandMenuSlot == 2 )
		WeaponMenuSelected = None;
	else if( WeaponMenuNext != None )
		WeaponMenuSelected = WeaponMenuNext;
	else if( HandMenuSlot == 0 )
		WeaponMenuSelected = None;
	else if( WeaponMenuNext != None )
		WeaponMenuSelected = WeaponMenuPrev;

	WeaponMenuBracketPhase = InitPhase( WeaponMenuBracketPhase );
}

/*****************************************************************************
  FUNCTION:     PrevMenuWeapon
  DESCRIPTION:
  REVISIONS:    99-09-07 Michel
*****************************************************************************/
function PrevMenuWeapon()
{
	if( HandMenuSlot == 0 )
		WeaponMenuSelected = None;
	else if( WeaponMenuPrev != None )
		WeaponMenuSelected = WeaponMenuPrev;
	else if( HandMenuSlot == 2 )
		WeaponMenuSelected = None;
	else if( WeaponMenuNext != None )
		WeaponMenuSelected = WeaponMenuNext;
		
	WeaponMenuBracketPhase = InitPhase( WeaponMenuBracketPhase );
}

/*****************************************************************************
  FUNCTION:     StartCommunication
  DESCRIPTION:
  REVISIONS:    00-05-20 Michel
*****************************************************************************/
function StartCommunication()
{
	local CTVE_Communication dialog;
	local CTVE_CommunicationBlocker block;

	local vector v;

	if( BlockCommunicationForTime > 0 )
		return;

	if( Level.Player.HeadRegion.Zone.bWaterZone )
	{
		HudMessage( NoCommunicateInWater );
		return;
	}

/* Dialog Engine should handle this now
	// if we are blocked - prevent it
	foreach AllActors( class'CTVE_CommunicationBlocker', block )
	{
		if( block.BlockingPlayer() )
		{
			// we can't communicate in this spot
			BadSound();
			HudMessage( NoCommunicate ); // temp
			return;
		}
	}
*/

	bFirstCommunicationLine = true;

	if( ! bLetterBox )
	{
		bSubtitleMode = false;

		PlaySound( sound'comm_chirp1', SLOT_None, 1.0, , , , true );
	}

	if( CommunicationSpecialBlocked() )
	{
		bSpecialCommunicationBlock = true;
	}
	else
	{
		bSpecialCommunicationBlock = false;
	}

	BlockCommunicationForTime = 1.0;

	foreach AllActors( class'CTVE_Communication', dialog )
	{
		if( dialog.bValidIfPlayerInSameZone )
		{
			if( dialog.Region.Zone == Level.Player.Region.Zone )
			{
				dialog.Execute( GetCommunicationMenuName() );
				return;
			}
		}
		else
		{
			v = Level.Player.Location - dialog.Location;
	
			if( v.Z < dialog.CollisionHeight + Level.Player.CollisionHeight && v.Z > -dialog.CollisionHeight - Level.Player.CollisionHeight )
			{
				v.Z = 0;
				if( VSize( v ) < dialog.CollisionRadius + Level.Player.CollisionRadius )
				{
					dialog.Execute( GetCommunicationMenuName() );
					return;
				}
			}
		}
	}

	// will call generic in a sec

	SetTimer( 0.4, false );
}

function Timer()
{
	// we didn't find a communication so we send the command for a default
	Level.Player.PlayDialog( "HAL", '',	GetCommunicationMenuName() );
}

/*****************************************************************************
  FUNCTION:     CommunicationSpecialBlocked
*****************************************************************************/
function bool CommunicationSpecialBlocked()
{
	local name s;

	s = GetCommunicationMenuName();

	if( Level.bBlockSisko	&& s == 'SKO' )	return true;
	if( Level.bBlockWorf	&& s == 'WRF' )	return true;
	if( Level.bBlockKira	&& s == 'KRA' )	return true;
	if( Level.bBlockObrien  && s == 'OBN' ) return true;
	if( Level.bBlockDax		&& s == 'DAX' )	return true;
	if( Level.bBlockBashir  && s == 'BSR' ) return true;
	if( Level.bBlockOdo		&& s == 'ODO' )	return true;
	if( Level.bBlockGarak	&& s == 'GRK' )	return true;
	if( Level.bBlockObanak  && s == 'OBK' ) return true;

	return false;
}

/*****************************************************************************
  FUNCTION:     SpecialCommunicationBlock
*****************************************************************************/
function bool SpecialCommunicationBlock()
{
	return bSpecialCommunicationBlock;
}

/*****************************************************************************
  FUNCTION:     GetCommunicationMenuName
*****************************************************************************/
function Name GetCommunicationMenuName()
{
	local int count;
	if( Level.bSisko )	{ if( count == selectedName ) return 'SKO'; ++count; }
	if( Level.bWorf )	{ if( count == selectedName ) return 'WRF'; ++count; }
	if( Level.bKira )	{ if( count == selectedName ) return 'KRA'; ++count; }
	if( Level.bObrien ) { if( count == selectedName ) return 'OBN'; ++count; }
	if( Level.bDax )	{ if( count == selectedName ) return 'DAX'; ++count; }
	if( Level.bBashir ) { if( count == selectedName ) return 'BSR'; ++count; }
	if( Level.bOdo )	{ if( count == selectedName ) return 'ODO'; ++count; }
	if( Level.bGarak )	{ if( count == selectedName ) return 'GRK'; ++count; }
	if( Level.bObanak ) { if( count == selectedName ) return 'OBK'; ++count; }
	return '';
}

/*****************************************************************************
  FUNCTION:     UpdateCommunicationMenuSelection
*****************************************************************************/
function UpdateCommunicationMenuSelection( Name SpeakerTag )
{
	local int count;
	if( Level.bSisko )	{ if( SpeakerTag == 'SKO' ) selectedName = count; ++count; }
	if( Level.bWorf )	{ if( SpeakerTag == 'WRF' ) selectedName = count; ++count; }
	if( Level.bKira )	{ if( SpeakerTag == 'KRA' ) selectedName = count; ++count; }
	if( Level.bObrien ) { if( SpeakerTag == 'OBN' ) selectedName = count; ++count; }
	if( Level.bDax )	{ if( SpeakerTag == 'DAX' ) selectedName = count; ++count; }
	if( Level.bBashir ) { if( SpeakerTag == 'BSR' ) selectedName = count; ++count; }
	if( Level.bOdo )	{ if( SpeakerTag == 'ODO' ) selectedName = count; ++count; }
	if( Level.bGarak )	{ if( SpeakerTag == 'GRK' ) selectedName = count; ++count; }
	if( Level.bObanak ) { if( SpeakerTag == 'OBK' ) selectedName = count; ++count; }
}

/*****************************************************************************
  FUNCTION:     SelectMenuWeapon
*****************************************************************************/
function SelectMenuWeapon()
{
	WeaponMenuBracketPhase = InitPhase( WeaponMenuBracketPhase );

	if( HandMenuSlot == 1 )
	{
		// we are putting down weapon
		Level.Player.DoHolsterWeapon();
		WeaponMenuSelected = None;
		bShowingWeaponMenu = false;
		return;
	}
	else
		SwitchWeapon( WeaponMenuSelected );
}

/*****************************************************************************
  FUNCTION:     InvalidSwitchWeapon
*****************************************************************************/
function bool InvalidSwitchWeapon( Weapon newWeapon )
{
	if( newWeapon != None )
	if( newWeapon.AmmoType != None )
	if( newWeapon.AmmoType.AmmoAmount <= 0 )
	if( newWeapon.IsA( 'DS9_FederationPhaserRifle' ) == false ) // allow player to select this weapon for zooming purposes
	if( newWeapon.IsA( 'DS9_Jem_Lance' ) == false ) // allow player to select this weapon for slashing
	if( newWeapon.Tag != 'DS9_Batleth' )
	if( CTV_Weapon( newWeapon ) != None )
		return true;

	if( CTV_Weapon( newWeapon ).bNormalWeapon == false )
		return true;

	return false;
}

/*****************************************************************************
  FUNCTION:     SwitchWeapon
*****************************************************************************/
function SwitchWeapon( Weapon newWeapon )
{
	if( ! Level.Player.CanHoldWeapon() )
	{
		BadSound();
		return;
	}

	if( InvalidSwitchWeapon( newWeapon ) )
	{
		// play an appropiate error snd here for empty weapon
		if( CTV_Weapon( newWeapon ).NoAmmoSound != None )
			PlaySound( CTV_Weapon( newWeapon ).NoAmmoSound );
		else
			BadSound();
		HudMessage( OutOfAmmoString );
		return;
	}


	Level.Player.bFire = 0;
	Level.Player.bAltFire = 0;

	if( Level.Player.Weapon != newWeapon )
	{
		Level.Player.PendingWeapon = newWeapon;

		if ( Level.Player.Weapon == None )
			Level.Player.ChangedWeapon();
		else if ( Level.Player.Weapon != Level.Player.PendingWeapon )
			Level.Player.Weapon.PutDown();
	}

	PlaySound( ConfirmWeapon, SLOT_None, 0.6, , , , true );

	bShowingWeaponMenu = false;

	LastWeaponSelected = CTV_Weapon( newWeapon );
}

/*****************************************************************************
  FUNCTION:     SwitchWeapon
*****************************************************************************/
function SwitchWeaponByInventoryGroup( Byte F )
{
	local Inventory Inv;
	Inv = Level.Player.Inventory;

	if( PlayerFrozen() )
	{
		BadSound();
		return;
	}

	while( Inv != None )
	{
		if( Weapon( Inv ) != None )
		if( Weapon( Inv ).InventoryGroup == F )
		{
			SwitchWeapon( Weapon( Inv ) );
			return;
		}

		Inv = Inv.Inventory;
	}

	// we failed to find weapon
	BadSound();

	switch( F )
	{
		case 1:
			if( Level.Player.Speaker_Tag == 'WRF' )
				HudMessage( NoBatlethString );
			else
				HudMessage( NoPhaserString );
			break;
		case 2:
			HudMessage( NoRifleString );
			break;
		case 3:
			HudMessage( NoMinesString );
			break;
		case 4:
			HudMessage( NoGrenadeLauncherString );
			break;
		case 5:
			HudMessage( NoCardassianDisruptorString );
			break;
		case 6:
			HudMessage( NoM4RifleString );
			break;
		case 7:
			HudMessage( NoShockbladeString );
			break;
		case 8:
			HudMessage( NoPlasmaThrowerString );
			break;
		case 9:
			HudMessage( NoEMPulseRifleString );
			break;
	}
}

/*****************************************************************************
  FUNCTION:     NoWeapons
*****************************************************************************/
function bool NoWeapons()
{
	local Inventory inv;

	inv = Level.Player.Inventory;

	while( inv != None )
	{
		if( CTV_Weapon( inv ) != None )
		if( CTV_Weapon( inv ).bNormalWeapon )
			return false;

		inv = inv.Inventory;
	}

	return true;
}

/*****************************************************************************
  FUNCTION:     HandlePrevWeaponEvent
  DESCRIPTION:
  REVISIONS:    99-09-07 Michel
*****************************************************************************/
function bool HandlePrevWeaponEvent()
{
	if( WaitListChange > 0 )
		return true;

	if( Level.Player.bShowMenu )
	{
		ExecuteListChange( 1 );	
		return true;
	}

	WaitListChange = 0.05;

	if( Level.Pauser != "" )
		return true;

	if( PlayerFrozen() )
		return true;

	if( bLetterBox )
		return true;

	if( Level.Player.Health <= 0 )
		return true;

	if( Level.Player.bForceFirstPerson )
		return true;

	if( Level.Player.bShowObjectives > 0 )
	{
		ChangeSelectedObjective( 1 ); // down one slot
		return true;
	}

	if( bShowCommunication && bSelectingCommunication )
	{
		ShiftSelectedName( 1 ); // down one slot
		return true;
	}

//	if( bShowTricorder )
//	{
//		AdjustTricorderDist( -1 );
//		return true;
//	}

	if( Level.Player.bAltFire == 0 && Level.Player.bModulationUp == 0 && Level.Player.bModulationDown == 0 && AutoChange == 0 )
	{
		HoldPhaserMod = 0;
		PhaserModOpacity = 0;
		bShowingModulation = false;
	}
	else
	{
		BadSound();
		return true;
	}

	if( NoWeapons() )
	{
		BadSound();
		return true;
	}

	if( ! bShowingWeaponMenu && ! Level.Player.CanHoldWeapon() )
	{
		BadSound();
		return true;
	}

	WeaponMenuScroll = -1;

	if( ! bShowingWeaponMenu )
		ActivateWeaponMenu();

	NextMenuWeapon();
		
	PlaySound( SelectBlip2, Slot_None, 0.6, , , , true );
	return true;
}

/************************************************************
  FUNCTION: ChooseAnyWeapon
************************************************************/
function ChooseAnyWeapon() 
{
	local Inventory Inv;

	Inv = Level.Player.Inventory;

	while( Inv != None )
	{
		if( MenuWeapon( Inv ) && InvalidSwitchWeapon( CTV_Weapon( Inv ) ) == false )
		{
			SwitchWeapon( CTV_Weapon( Inv ) );
			return;
		}

		Inv = Inv.Inventory;
	}

	BadSound();
}

/************************************************************
  FUNCTION: ChooseLastWeapon
************************************************************/
function ChooseLastWeapon() 
{
	local Inventory Inv;
	local CTV_Weapon wpn;

	Inv = Level.Player.Inventory;

	while( Inv != None )
	{
		if( MenuWeapon( Inv ) && InvalidSwitchWeapon( CTV_Weapon( Inv ) ) == false )
			wpn = CTV_Weapon( Inv );	// keep going though, we want the last

		Inv = Inv.Inventory;
	}

	if( wpn != None )
		SwitchWeapon( wpn );
	else
		BadSound();
}

/************************************************************
  FUNCTION: ChooseNextWeaponEvent
************************************************************/
function ChooseNextWeaponEvent() 
{
	local Inventory Inv;
	local bool bGotCurrent;

	if( ! Level.Player.CanHoldWeapon() )
	{
		BadSound();
		return;
	}

	if( Level.Player.Weapon == None )
	{
		ChooseAnyWeapon();
		return;
	}

	Inv = Level.Player.Weapon;

	while( Inv != None )
	{
		Inv = Inv.Inventory;

		if( Inv == None )
		{
			// swap these two lines for the one below if cycling should skip hand weapon
			Level.Player.HolsterWeapon();
			break;
			// Inv = Level.Player.Inventory;
		}

		if( Inv == Level.Player.Weapon ) // back where we started
		{
			BadSound();
			return;
		}

		if( MenuWeapon( Inv ) && InvalidSwitchWeapon( CTV_Weapon( Inv ) ) == false )
		{
			SwitchWeapon( CTV_Weapon( Inv ) );
			return;
		}
	}
}

/************************************************************
  FUNCTION: ChoosePrevWeaponEvent
************************************************************/
function ChoosePrevWeaponEvent() 
{
	local Inventory Inv;
	local CTV_Weapon PossibleWeapon, firstWeapon;

	if( ! Level.Player.CanHoldWeapon() )
	{
		BadSound();
		return;
	}

	if( Level.Player.Weapon == None )
	{
		// choose the last weapon in the list
		ChooseLastWeapon();
		return;
	}

	// if we are the first weapon in the list, cycle backwards to the hand
	Inv = Level.Player.Inventory;
	while( Inv != None )
	{		
		if( MenuWeapon( Inv ) && InvalidSwitchWeapon( CTV_Weapon( Inv ) ) == false )
		{
			firstWeapon = CTV_Weapon( Inv );
			break;
		}
		Inv = Inv.Inventory;
	}

	if( firstWeapon == Level.Player.Weapon )
	{
		Level.Player.HolsterWeapon();
		return;
	}


	Inv = Level.Player.Weapon;
	while( Inv != None )
	{
		Inv = Inv.Inventory;

		if( Inv == None )
			Inv = Level.Player.Inventory;

		if( Inv == Level.Player.Weapon ) // back where we started
		{
			if( PossibleWeapon != None && PossibleWeapon != Level.Player.Weapon )
				SwitchWeapon( PossibleWeapon );		
			else
				BadSound();

			return;
		}

		if( MenuWeapon( Inv ) && InvalidSwitchWeapon( CTV_Weapon( Inv ) ) == false )
			PossibleWeapon = CTV_Weapon( Inv );
	}

	BadSound();
	return;
}


/*****************************************************************************
  FUNCTION:     HandleNextWeaponEvent
  DESCRIPTION:
  REVISIONS:    99-09-07 Michel
*****************************************************************************/
function bool HandleNextWeaponEvent()
{
	if( WaitListChange > 0 )
		return true;

	if( Level.Player.bShowMenu )
	{
		ExecuteListChange( -1 );	
		return true;
	}

	WaitListChange = 0.05;

	if( Level.Pauser != "" )
		return true;

	if( PlayerFrozen() )
		return true;

	if( bLetterBox )
		return true;

	if( Level.Player.Health <= 0 )
		return true;

	if( Level.Player.bForceFirstPerson )
		return true;

	if( Level.Player.bShowObjectives > 0 )
	{
		ChangeSelectedObjective( -1 ); // down one slot
		return true;
	}

	if( bShowCommunication && bSelectingCommunication )
	{
		ShiftSelectedName( -1 ); // down one slot
		return true;
	}

/// This code allows player to adjust zoom on tricorder with wheel
//	if( bShowTricorder )
//	{
//		AdjustTricorderDist( 1 );
//		return true;
//	}

	if( NoWeapons() )
	{
		BadSound();
		return true;
	}

	if( Level.Player.bAltFire == 0 && Level.Player.bModulationUp == 0 && Level.Player.bModulationDown == 0 && AutoChange == 0 )
	{
		HoldPhaserMod = 0;
		PhaserModOpacity = 0;
		bShowingModulation = false;
	}
	else
	{
		BadSound();
		return true;
	}
	
	if( ! bShowingWeaponMenu && ! Level.Player.CanHoldWeapon() )
	{
		BadSound();
		return true;
	}

	WeaponMenuScroll = 1;

	if( ! bShowingWeaponMenu )
		ActivateWeaponMenu();

	PrevMenuWeapon();

	PlaySound( SelectBlip2, Slot_None, 0.6, , , , true );
	return true;
}

/*****************************************************************************
  FUNCTION:		AdjustTricorderDist
*****************************************************************************/
function AdjustTricorderDist( int delta )
{
	if( theTricorder == None )
		return;

	theTricorder.ScanRadius += delta * 200;

	if( theTricorder.ScanRadius < theTricorder.MinScanRadius )
			theTricorder.ScanRadius = theTricorder.MinScanRadius;

	if( theTricorder.ScanRadius > theTricorder.MaxScanRadius )
			theTricorder.ScanRadius = theTricorder.MaxScanRadius;
}

/*****************************************************************************
  FUNCTION:		HandleFireEvent
*****************************************************************************/
function bool HandleFireEvent( bool bOnlyMenu )
{
	if( Level.Player.bShowMenu || bShowConfirmation )
	{
		SelectSelectedOption( false );	
		return true;
	}

	if( Level.bNoActionLevel )
		return true;

	if( bLetterBox )
		return false;

	if( Level.Player.bForceFirstPerson )
		return false;

	if( bOnlyMenu )
	{
		BadSound();
		return true;
	}

	if( Level.Pauser != "" )
		return true;

	if( ! bShowHud || bLetterBox )
		return true;
	if( Level.Player.Health <= 0 || Level.Player.IsInState( 'Frozen' ) )
		return true;

	if( bShowCommunication && bSelectingCommunication )
	{
		ActivateCommunication();
		return true;
	}

	if( Level.Player.bShowObjectives > 0 && ! Level.Player.bShowMenu )
	{
		ActivateShowObjectives();
		return true;
	}

	if( bShowingWeaponMenu && ! Level.Player.CanHoldWeapon() )
	{
		BadSound();
		return true;
	}

	if( bShowingWeaponMenu )
	{
		SelectMenuWeapon();
		return true;
	}

	return false;
}

function ActivateCommunication()
{
	bSelectingCommunication = false;
	StartCommunication(); // handle dialog
}

function ActivateShowObjectives()
{
	Level.Player.ShowMenu();
	bShowInfoPad = true;
	InfoOption = IO_Objectives;
	InfoMode = IM_SelectList;
}

/*****************************************************************************
  FUNCTION:     HandleAltFireEvent
*****************************************************************************/
function bool HandleAltFireEvent( bool bOnlyMenu )
{
	if( Level.Player.bShowMenu || bShowConfirmation )
	{
		SelectSelectedOption( true );	
		return true;
	}

	if( Level.bNoActionLevel )
		return true;

	if( bLetterBox )
		return false;

	if( Level.Player.bForceFirstPerson )
		return false;

	if( bOnlyMenu )
	{
		BadSound();
		return true;
	}

	if( Level.Pauser != "" )
		return true;

	if( ! bShowHud || bLetterBox )
		return true;

	if( Level.Player.Health <= 0 || Level.Player.IsInState( 'Frozen' ) )
		return true;

	if( Level.Player.bShowObjectives > 0 )
	{
		ChangeSelectedObjective( 1 ); // down one slot
		return true;
	}

	if( ( bShowCommunication && bSelectingCommunication ) )
	{
		ShiftSelectedName( 1 ); // down one slot
		return true;
	}

	if( Level.Player.Weapon != None && Level.Player.Weapon.IsA( 'DS9_TricorderAbstract' ) )
		return false;	// we don't want to lose tricorder even if weapon menu is open

	if( bShowingWeaponMenu && ! Level.Player.CanHoldWeapon() )
	{
		BadSound();
		return true;
	}

	if( bShowingWeaponMenu )
	{
		SelectMenuWeapon();
		return true;
	}

	return false;
}

/*****************************************************************************
  FUNCTION:     PhaseToOpacity
*****************************************************************************/
function float PhaseToOpacity( float phase )
{
	local float opacity;

	if( phase < 0.001 ) // looped set to 0.000001 to start - 0 stops it
		return 1.0;

	opacity = Abs( 0.5 - phase / H_Bracket_Fade_Time );
	opacity *= 2;

	return( opacity );
}

/*****************************************************************************
  FUNCTION:     PhaseToOpacityMaxed
*****************************************************************************/
function float PhaseToOpacityMaxed( float phase, float max )
{
	local float opacity;

	if( phase == 0.0 )
		return 1.0;

	opacity = Abs( 0.5 - phase / max );
	opacity *= 2;

	return( opacity );
}

/*****************************************************************************
  FUNCTION:     MenuWeapon
*****************************************************************************/
function bool MenuWeapon( Inventory Inv )
{
	if( CTV_Weapon( Inv ) != None && CTV_Weapon ( Inv ).bNormalWeapon )
		return true;
	return false;
}

/*****************************************************************************
  FUNCTION:     DetermineWeaponMenu
*****************************************************************************/
function DetermineWeaponMenu()
{
	local Inventory Inv;
	local bool bDefineHand;
	local int countLoops;

	bDefineHand = true;

	WeaponMenuNext = None;
	WeaponMenuPrev = None;

	if( Level.Player.Inventory == None )
	{
		WeaponMenuScroll = 0;
		return;								// inventory is empty
	}

	if( WeaponMenuSelected == None )		// are we selecting the hand
	{
		WeaponMenuSelected = None;			// we will quit when we hit none again
		bDefineHand = false;
		HandMenuSlot = 1;					// hand is currently selected
		Inv = Level.Player.Inventory;	
	}
	else
	{
		Inv = WeaponMenuSelected;			// start using the last selection
		HandMenuSlot = -1;					// not determined yet

		while( True )
		{
			// if this is a good weapon to start on break
			if( MenuWeapon( Inv ) )
			{
				WeaponMenuSelected = CTV_Weapon( Inv );
				Inv = Inv.Inventory;	// set to next slot
				break;
			}

			if( Inv == None ) // we are at the end of the list
			{
				if( bDefineHand )
					HandMenuSlot = 1;	// hand option
				bDefineHand = false;
				Inv = Level.Player.Inventory; // start back at beginning of list
				break;
			}
		
			Inv = Inv.Inventory;
			if( Inv == WeaponMenuSelected )
			{
				WeaponMenuScroll = 0;
				return;	// there are no valid weapons
			}

			++countLoops; if( countLoops > 1000 ){ log( "A Loop Bombs" ); break; }

		}
	}

	// now scan through inventory to find next weapon available
	while( True )
	{
		if( Inv == None )
		{
			if( bDefineHand )
				HandMenuSlot = 2;	// hand option
			else if( HandMenuSlot == 1 )
			{
				WeaponMenuScroll = 0;
				return;	// there are no valid weapons
			}			// we are at the end of the list
			bDefineHand = false;
			Inv = Level.Player.Inventory; // start back at beginning of list
			break;
		}

		if( Inv == WeaponMenuSelected )
		{
			WeaponMenuScroll = 0;
			return;	// there are no valid weapons
		}

		if( MenuWeapon( Inv ) )
		{
			WeaponMenuNext = CTV_Weapon( Inv );
			Inv = Inv.Inventory;
			break;
		}

		Inv = Inv.Inventory;
		++countLoops; if( countLoops > 1000 ){ log( "B Loop Bombs" ); break; }
	}

	// scan to find the previous weapon
	while( True )
	{
		if( Inv == None ) // temp set prev to the hand weapon
		{
			if( bDefineHand )
				HandMenuSlot = 0;	// hand option
			else if( HandMenuSlot == 1 )
			{
				WeaponMenuScroll = 0;
				return;	// there are no valid weapons
			}

			bDefineHand = false;

			Inv = Level.Player.Inventory; // start back at beginning of list
		}

		if( Inv == WeaponMenuSelected )
			break;	// we have scanned through list - break since PrevWeapon might have been set valid
		
		if( MenuWeapon( Inv ) )
		{
			WeaponMenuPrev = CTV_Weapon( Inv ); // don't break since this may not be previous, have to find the last one
			if( HandMenuSlot == 0 )
				HandMenuSlot = -1; // cancel - we replace hand with this weapon
		}

		Inv = Inv.Inventory;
		++countLoops; if( countLoops > 1000 ){ log( "C Loop Bombs - WeaponMenuSelected" $WeaponMenuSelected ); break; }
	}		

	if( WeaponMenuNext == None && WeaponMenuPrev == None )
		WeaponMenuScroll = 0;
}

/*****************************************************************************
  FUNCTION:     DrawWeaponMenu
*****************************************************************************/
function DrawWeaponMenu()
{
	local int Ammo, shiftx, shifty;
	
	if( !bShowingWeaponMenu )
		return;

	DetermineWeaponMenu();

	bShowingWeaponMenu = false;	// we reset this to true if we pass all conditions

	if( bShowingModulation )
		return;
	
	if( Level.Player.Inventory == None )
		return;						// inventory is empty

	if( WeaponMenuSelected == None && HandMenuSlot == -1 )
		return;

	bShowingWeaponMenu = true;	// set it back true since we know it's ok now

	if( theCanvas.ClipX == 640 )
		shifty = 1;
	if( theCanvas.ClipX == 512 )
		shifty = 1;

	// draw the basic hud elements
	SmoothOff();
	Texture'H_Ars_V'.Draw( theCanvas, shiftx, shifty );
	Texture'H_Ars_B'.Draw( theCanvas, shiftx, shifty );

	// draw the bracket
	Texture'H_Ars_Bracket'.DrawOpaque( theCanvas, PhaseToOpacity( WeaponMenuBracketPhase ) );

	SmoothOn();

	// if menu is not full cancel scrolling since it looks strange
	if( WeaponMenuPrev == None || WeaponMenuNext == None )
		WeaponMenuScroll = 0;

	// now draw the currently selected weapon in the menu

	if( WeaponMenuSelected != None && WeaponMenuSelected.bNormalWeapon == True )
	if( WeaponMenuSelected.Tag != 'DS9_Batleth' )
	{
		Ammo = WeaponMenuSelected.AmmoCount();
		DrawNumber( Ammo, H_Ars_Num_Text_XP, H_Ars_Num_Text_YP, Justify_Right, Numbers, LowerRight );
	}

	DrawWeaponMenuItem( WeaponMenuSelected, 1 );

	// draw the next weapon in the menu
	DrawWeaponMenuItem( WeaponMenuNext, 2 );

	// draw the previous weapon in the menu
	DrawWeaponMenuItem( WeaponMenuPrev, 0 );

	// update the scroll
	WeaponMenuScroll = 0;
}

/*****************************************************************************
  FUNCTION:     DrawMedical
*****************************************************************************/
function DrawMedical()
{
	local float health, width, height;
	local EHudFont theFont;

	health = Level.Player.Health;

	if( health > 0 && (lastHealth > health || Level.Player.bPoisoned || Level.Player.Health < 10) )
	{
		if( Level.Player.bPoisoned )
			SetFlickSpeed( Texture'H_Med_Meter', 1.5 ); // if poisoned, play flick fast
		else
			SetFlickSpeed( Texture'H_Med_Meter', 0.5 ); // if we are just close to death, play flick slowly

		SetFlick( Texture'H_Med_Meter', Play_Once );
	}

	lasthealth = health;

	if( health < 0 )
		health = 0;

//	SmoothOff();

	if( bShowingShield )
		Texture'H_Med1_V'.Draw( theCanvas );
	else
		Texture'H_Med2_V'.Draw( theCanvas );

	Texture'H_Med_B'.Draw( theCanvas );

	DrawHudString( HudMedString, 0.06375, 0.97666666, LowerLeft );

//	SmoothOn();

	DrawBars( Texture'H_Med_Meter', H_Med_Meter_XP, H_Med_Meter_YP, Level.Player.Health, H_Med_Max, LowerLeft );

	if( theCanvas.ClipX <= 320 ) // very very small
		DrawNumber( health, H_Med_Num_Text_XP, H_Med_Num_Text_YP - 0.012, Justify_Right, Numbers, LowerLeft );
	else if( theCanvas.ClipX <= 640 ) // super small
		DrawNumber( health, H_Med_Num_Text_XP, H_Med_Num_Text_YP - 0.007, Justify_Right, Numbers, LowerLeft );
	else
		DrawNumber( health, H_Med_Num_Text_XP, H_Med_Num_Text_YP, Justify_Right, Numbers, LowerLeft );

	// draw poison	
	if( Level.Player.bPoisoned )
	{
		SetFlick( Texture'H_MEDP_Box01', Play_Loop );

		Texture'H_MEDP_V01'.Draw( theCanvas );		// veil
		Texture'H_MEDP_B01'.Draw( theCanvas );		// border
		Texture'H_MEDP_Box01'.Draw( theCanvas );	// box

		// poison text
		theFont = ScaleFont( Med_Gold1, theCanvas.ClipX );
		SetFont( theFont );
		theCanvas.TextSize( HudPoisonString, width, height );
		height -= FontExtraY( theFont );
		width  /= theCanvas.ClipX;
		height /= theCanvas.ClipY;

		width  = PoisonText_XP1 + ( PoisonText_XP2 - PoisonText_XP1 - Width  ) / 2.0;
		height = PoisonText_YP1 + ( PoisonText_YP2 - PoisonText_YP1 - Height ) / 2.0;
		DrawText( HudPoisonString, width, height, Med_Gold1, 255 );
	}
}

/*****************************************************************************
  FUNCTION:     DrawShield
*****************************************************************************/
function DrawShield()
{
	local float shield;

	bShowingShield = False;

	if( ArmorBeltPtr == None || ArmorBeltPtr.Charge < 1 )
		return;

	shield = ArmorBeltPtr.Charge;

	if( lastShield > shield )
		SetFlick( Texture'H_Shi_Meter', Play_Once );
	else
		SetFlick( Texture'H_Shi_Meter', Play_Stop );

	if( shield < 0 )
		shield = 0;

	lastShield = shield;

	bShowingShield = True;

	SmoothOff();
	Texture'H_Shi_V'.Draw( theCanvas );
	Texture'H_Shi_B'.Draw( theCanvas );
	SmoothOn();

	DrawHudString( HudShieldString, 0.12375, 0.97666666, LowerLeft );

	DrawBars( Texture'H_Shi_Meter', H_Shi_Meter_XP, H_Shi_Meter_YP, shield, H_Shi_Max, LowerLeft );

	if( theCanvas.ClipX <= 320 ) // very very small
		DrawNumber( shield, H_Shi_Num_Text_XP, H_Shi_Num_Text_YP - 0.012, Justify_Right, Numbers, LowerLeft );
	else if( theCanvas.ClipX <= 640 ) // super small
		DrawNumber( shield, H_Shi_Num_Text_XP, H_Shi_Num_Text_YP - 0.007, Justify_Right, Numbers, LowerLeft );
	else
		DrawNumber( shield, H_Shi_Num_Text_XP, H_Shi_Num_Text_YP, Justify_Right, Numbers, LowerLeft );
}

/*****************************************************************************
  FUNCTION:     DrawInventoryItem
*****************************************************************************/
function DrawInventoryItem( Inventory item, int slot )
{
	local float XP;
	local Texture SelectedItemTexture;

	if( item == None )
		return;

	XP = H_Inv_Icon_XP + slot * H_Inv_Icon_Spacing;

	if( InventoryMenuScroll == -1 )
		XP += H_Inv_Icon_Spacing / 2.0;
	else if( InventoryMenuScroll == 1 )
		XP -= H_Inv_Icon_Spacing / 2.0;

	SelectedItemTexture = item.Icon;

	if( SelectedItemTexture == None )
		return;

	SelectedItemTexture.SetHudData( XP, H_Inv_Icon_YP, H_Icon_Style, Bottom );

	if( slot == 2 )
		SelectedItemTexture.Draw( theCanvas );
	else
		SelectedItemTexture.DrawOpaque( theCanvas, H_Fade_Menu_Item );

	// update flicks
	if( slot == 2 )
		SetFlick( SelectedItemTexture, Play_Loop );
	else
		SetFlick( SelectedItemTexture, Play_Stop );
}

/*****************************************************************************
  FUNCTION:     DrawWeaponMenuItem
*****************************************************************************/
function DrawWeaponMenuItem( CTV_Weapon theWeapon, int slot )
{
	local float YP;
	local Texture SelectedItemTexture;


	if( HandMenuSlot == slot )
		SelectedItemTexture = Texture'H_Hand';
	else if( theWeapon == None )
		return;
	else
		SelectedItemTexture = theWeapon.HudTexture;

	if( SelectedItemTexture == None )
		return;

	if( WeaponMenuScroll == -1 && slot == 2 )
		return;

	if( WeaponMenuScroll == 1 && slot == 0 )
		return;

	YP = H_Ars_Menu_YP + H_Ars_Menu_Spacing * slot;

	YP -= H_Ars_Menu_Spacing * WeaponMenuScroll * 0.5;

	SelectedItemTexture.SetHudData( H_Ars_Menu_XP, YP, H_Wep_Icon_Style, LowerRight );

	if( slot == 1 )
		SelectedItemTexture.Draw( theCanvas );
	else
		SelectedItemTexture.DrawOpaque( theCanvas, H_Fade_Menu_Item );

	// update the flick animation
	if( slot == 1 )
		SetFlick( SelectedItemTexture, Play_Loop );
	else
		SetFlick( SelectedItemTexture, Play_Stop );
}

function SaveDrawingArea()
{
	saveOrgX  = theCanvas.OrgX;
	saveOrgY  = theCanvas.OrgY;
	saveClipX = theCanvas.ClipX;
	saveClipY = theCanvas.ClipY;
}

function SetDrawingArea( float orgx, float orgy, float clipx, float clipy )
{
	local float theScale;

	theScale = Scale();
	SaveDrawingArea();

	theCanvas.OrgX  = orgX  * H_Default_Screen_Width  * theScale;
	theCanvas.OrgY  = orgY  * H_Default_Screen_Height * theScale;
	
	theCanvas.ClipX = clipX * H_Default_Screen_Width  * theScale;
	theCanvas.ClipY = clipY * H_Default_Screen_Height * theScale;	
}

function SetClip( float clipx, float clipy )
{
	SaveDrawingArea();
	
	theCanvas.ClipX = clipx;
	theCanvas.ClipY = clipy;	
}

function RestoreDrawingArea()
{
	theCanvas.OrgX  = saveOrgX;
	theCanvas.OrgY  = saveOrgY;
	theCanvas.ClipX = saveClipX;
	theCanvas.ClipY = saveClipY;
}

/*****************************************************************************
  FUNCTION:     SmoothOn
*****************************************************************************/
function SmoothOn()
{
	if( H_Default_Screen_Width == theCanvas.ClipX )
		theCanvas.bNoSmooth = True;	// don't need it
	else
		theCanvas.bNoSmooth = False;
}

/*****************************************************************************
  FUNCTION:     SmoothOff
*****************************************************************************/
function SmoothOff()
{
	theCanvas.bNoSmooth = True;
}

/*****************************************************************************
  FUNCTION:     DrawSubtitleBackground
*****************************************************************************/
function DrawSubtitleBackground( float xp1, float yp1, float xp2, float yp2, byte just, optional float scale, optional int lines )
{
	local float verticalScale;
	local float w, hscale;

	SmoothOff();

	verticalScale = 1.0;

	if( lines == 3 )
		verticalScale = 1.2;
	if( lines > 3 )
	{
		verticalScale = 1.2 + 0.3 * ( lines - 3 );
	}

	if( scale == 0 )
		scale = 1.0;

	w = Texture'SubtitleRight'.USize / H_Default_Screen_Width * scale;

	hscale = ( xp2 - xp1 - w * 2 ) / w;

	Texture'SubtitleLeft'.SetHudData( xp1, yp1, 4, just );
	Texture'SubtitleLeft'.DrawLinearScaled( theCanvas, scale, 1.0, 1.0, verticalScale );

	Texture'SubtitleRight'.SetHudData( xp2 - w, yp1, 4, just );
	Texture'SubtitleRight'.DrawLinearScaled( theCanvas, scale, 1.0, 1.0, verticalScale );

	Texture'SubtitleMiddle'.SetHudData( xp1 + w, yp1, 4, just );
	Texture'SubtitleMiddle'.DrawLinearScaled( theCanvas, scale, 1.0 , hscale, verticalScale );

	theCanvas.Style = 3;

	SmoothOn();
}

/*****************************************************************************
  FUNCTION:     DrawSpecialText
*****************************************************************************/
function DrawSpecialText()
{
	local DS9_TriggerSpecialText A;

	if( ! bDrawSpecialText )
		return;
	
	bDrawSpecialText = false; // unless we find one, stop checking

	foreach AllActors( class'DS9_TriggerSpecialText', A )
	{
		DrawCinemaText( A.Message, A.ScreenXPercent, A.ScreenyPercent, A.Opacity, Large_Dark, 3 );
		bDrawSpecialText = true;
	}
}


/*****************************************************************************
  FUNCTION:     DrawCinemaText
*****************************************************************************/
function DrawCinemaText( string theText, float xp, float yp, float opacity, EHudFont theFont, int justify, optional texture logo, optional float VerticalOffset )
{
	local float width, height;
	local string renderText;
	local float tx, ty, w, h;

	renderText = Caps( theText ); 

	tx = xp * theCanvas.ClipX;
	ty = int( yp * theCanvas.ClipY );

	ty += ( theCanvas.ClipY * verticalOffset );

	if( theCanvas.ClipX < H_Default_Screen_Width )
	{
		SetFont( ResizeFont( theFont ) );
		theCanvas.TextSize( renderText, w, h );
	}
	else
	{
		SetFont( theFont );
		theCanvas.TextSize( renderText, w, h );
		w *= Scale();
	}

	if( justify == 1 )	// center
		tx -= w / 2;
	if( justify == 2 )  // right
		tx -= w;

	theCanvas.SetPos( tx, ty + VerticalOffset );
	theCanvas.Style = 3;

	if( opacity < 0.0 )
		opacity = 0.0;
	if( opacity > 1.0 )
		opacity = 1.0;
	opacity *= 255.0;

	theCanvas.SetColor( opacity, opacity, opacity );

	if( theCanvas.ClipX < H_Default_Screen_Width )
		theCanvas.DrawScaledText( renderText, 1.0 );
	else
		theCanvas.DrawScaledText( renderText, Scale() );

	if( logo != None )
	{
		theCanvas.SetPos( theCanvas.CurX + 10, ty );
		theCanvas.DrawIcon( logo, Scale() );
	}

	theCanvas.SetColor( 255, 255, 255 );
}

/*****************************************************************************
  FUNCTION:     DrawSubtitle
*****************************************************************************/
function DrawSubtitle()
{
	local float leftXP;

//	if( Hailing() )
//		leftXP = 0.14;
//	else
//		leftXP = 0.08;

	leftXP = 0.14; // display all as hail - we always see face in subtitle

	if( bLetterBox && SubtitleText != "" )
	{
		DrawSubtitleText( leftXP, H_Dialog_Text_YP, 1.0 - 0.08 );	// region in the letter box
	}
}

/*****************************************************************************
  FUNCTION:     DrawCommunicationMessageText
*****************************************************************************/
function DrawCommunicationMessageText( float xp1, float yp1, float xp2 )
{
	local float width, height, locX, oldClipX;
	local float scale;
	local string renderText;
	local bool  bLowRes;
	local int textLines;
	local float tx, ty;

	if( DialogTime <= 0 || DialogMessage == "" )
		return;	

	if( theCanvas.ClipX < 800 )
		bLowRes = true;

	if( DialogMessage == StaticLogLine )
		return; // no response

	renderText = Caps( DialogMessage );

	if( theCanvas.ClipX < H_Default_Screen_Width )
	{
		SetFont( ResizeFont( Big_Light ) );
		theCanvas.TextSize( renderText, Width, Height );
		Width /= theCanvas.ClipX;	// xp value	
	}
	else
	{
		SetFont( Big_Light );
		theCanvas.TextSize( renderText, Width, Height );
		Width /= H_Default_Screen_Width;	// xp value
	}

	oldClipX = theCanvas.ClipX;

	scale = ( theCanvas.ClipX / H_Default_Screen_Width );

	locx = xp1;
	textLines = Width / ( xp2 - xp1 ) + 1;

	DrawSubtitleBackGround( xp1 - 0.01, yp1 - 0.03, xp2 + 0.01, yp1 + 0.05 * textLines, UpperLeft, 1.0, textLines );

	GetScreenPosition( locX, yp1, tx, ty, UpperLeft );
	theCanvas.SetPos( tx, ty );

	theCanvas.ClipX *= xp2;  
	
	// this is probably most efficient anyways
	renderText = Left( renderText, TextCountDialog );

	theCanvas.Style = 3;

	if( bLowRes )
		theCanvas.DrawScaledText( renderText, 1.0 );
	else
		theCanvas.DrawScaledText( renderText, scale );


	theCanvas.ClipX = oldClipX;
}

/*****************************************************************************
  FUNCTION:      
*****************************************************************************/
function DrawSubtitleText( float xp1, float yp1, float xp2 )
{
	local float width, height, locX, oldClipX;
	local float scale;
	local string renderText;
	local float xpos, ypos;
	local float nameWidth, nameHeight;
	local bool  bLowRes;
	local int textLines;
	local EHudFont lightFont, darkFont;
	local string nameString;
	local string bodyString;
	local float x2;

	if( SubtitleTime <= 0 )
	{
		DrawMugShot( true ); // draws the badge if relevant
		return;	
	}

	if( theCanvas.ClipX < 800 )
		bLowRes = true;

	if( currentSpeakerString != "" )
		nameString = Caps(currentSpeakerString);

//	nameString = "TESTSPEAKER:";	// test

	bodyString = Caps( SubtitleText );

	renderText = nameString $ " " $ bodyString;

	theCanvas.SetColor( 255, 255, 255 );

	if( theCanvas.ClipX < H_Default_Screen_Width )
	{
		lightFont = ResizeFont( Big_Light );
		darkFont = ResizeFont( Big_Dark );
		SetFont( darkFont );
		theCanvas.TextSize( renderText, Width, Height );
		Width /= theCanvas.ClipX;	// xp value	
		theCanvas.TextSize( nameString, nameWidth, nameHeight );
		nameWidth /= theCanvas.ClipX;
	}
	else
	{
		lightFont = Big_Light;
		darkFont =  Big_Dark;
		SetFont( darkFont );
		theCanvas.TextSize( renderText, Width, Height );
		Width /= H_Default_Screen_Width;	// xp value
		theCanvas.TextSize( nameString, nameWidth, nameHeight );
		nameWidth /= H_Default_Screen_Width;
	}

	oldClipX = theCanvas.ClipX;

	scale = ( theCanvas.ClipX / H_Default_Screen_Width );

	if( Width > xp2 - xp1 )
	{
		locx = xp1;
		textLines = Width / ( xp2 - xp1 ) + 1;
	}
	else
	{
		textLines = 1;
		locX = xp1 + ( xp2 - xp1 - Width ) * 0.5;	// center it
	}

	GetScreenPosition( xp1, yp1, xpos, ypos, lowerleft );

	locX = xp1; // ok, we just do left sided alignment to keep viewport in one place

	if( !bLetterBox )
	{
		if( textLines > 1 )
			DrawSubtitleBackGround( xp1 - 0.01, yp1 - 0.03, xp2 + 0.01, yp1 + 0.1, lowerleft );
		else
			DrawSubtitleBackGround( locX - 0.01, yp1 - 0.03, locX + 0.01 + Width, yp1 + 0.1, lowerleft );
	}

//	ypos = yp1 * theCanvas.ClipY;

	subtitleXP = locX;

	// draw the box
	if( nameString != "" && meshActor != None && meshActor.bUseBadge == false ) // don't draw box if we don't have a name to draw
	{
		Texture'H_Com_Select'.SetHudData( locx + nameWidth + 0.001, yp1 + NameBoxAdjust(), 3, lowerleft );
		Texture'H_Com_Select'.Draw( theCanvas );	
	}


	theCanvas.SetPos( locX * theCanvas.ClipX, ypos );

	if( bLowRes )
		x2 = ( locx + nameWidth ) * theCanvas.ClipX + 14;
	else
		x2 = ( locx + nameWidth ) * theCanvas.ClipX + 14 * scale;

	theCanvas.ClipX *= xp2;  
	
	// this is probably most efficient anyways
	renderText = Left( bodyString, TextCountDialog );

	theCanvas.Style = 3;

	if( bLowRes )
	{
		SetFont( darkFont ); 
		if( meshActor != None && meshActor.bUseBadge == false )
			theCanvas.DrawScaledText( nameString , 1.0 );
		SetFont( lightFont );
		theCanvas.SetPos( x2, ypos );
		theCanvas.DrawScaledText( renderText, 1.0 );
	}
	else
	{
		SetFont( darkFont );
		if( meshActor != None && meshActor.bUseBadge == false )
			theCanvas.DrawScaledText( nameString , scale );
		SetFont( lightFont );
		theCanvas.SetPos( x2, ypos );
		theCanvas.DrawScaledText( renderText, scale );
	}

	theCanvas.ClipX = oldClipX;

	DrawMugShot( false ); // draws the badge if relevant
}

/*****************************************************************************
  FUNCTION:     DrawReport
  DESCRIPTION:
  REVISIONS:    99-09-07 Michel
*****************************************************************************/
function DrawReport()
{
	local float Width, Height, locX;
	local EHudFont theFont;
	local int n;
	local string ReportText;

	if( ReportTime < InventoryTime )
		ReportTime = InventoryTime;	// always show report if inv active

	if( ReportTime < ReportMessageTime )
		ReportTime = ReportMessageTime;	// always show report if there is a message in the queue

	if( ReportItem != Level.Player.SelectedItem )
	{
//		ReportTime = ReportDisplayTime;
		ReportItem = Level.Player.SelectedItem; // temp
//		TextCountReport = 0;
	}

	if( ( ReportItem == None && ReportMessage[ ReportID ] == "" ) || ReportTime <= 0 )
	{
//		if( bDrewReport )
//			SetFlick( Texture'H_Rep_B_Close', Play_Once );
//		SmoothOff();
//		if( FlickPlaying( Texture'H_Rep_B_Close' ) )
//			Texture'H_Rep_B_Close'.Draw( theCanvas );

		bDrewReport = False;
//		SmoothOn();
		return;
	}

	if( !bDrewReport )
		SetFlick( Texture'H_Rep_B_Open', Play_Once );

//	SmoothOff();
//	Texture'H_Rep_V'.Draw( theCanvas );
//	Texture'H_Rep_B_Open'.Draw( theCanvas );
//	SmoothOn();


	bDrewReport = True;

	ReportText = ReportMessage[ReportID];

	if( ReportText == "" )
	{
		if( ReportItem != None && ReportItem.Icon != None )
			ReportText = ReportItem.GetReportText();
		else
			return;
	}

	if( ReportText != "" )
	{
		ReportText = Caps( ReportText );

		// we might be displaying a long text message and need to adjust clipping
		theFont = ScaleFont( Big_Light, theCanvas.ClipX );
		SetFont( theFont );
		theCanvas.TextSize( ReportText, Width, Height );

		if( theCanvas.ClipX > H_Default_Screen_Width )
			Width *= Scale();	

		Width /= theCanvas.ClipX;


		// we center the text in the report window
		locX = H_Report_Left + ( ( H_Report_Right - H_Report_Left ) - Width ) * 0.5;

		DrawSubtitleBackGround( locx - 0.01, 0.797, locx + Width + 0.01, 0.865, bottom, 0.5 );
		
		theCanvas.Style = 3;	// we're in modulated right now

		if( theCanvas.ClipX == 640 )
			DrawText( ReportText, locX, H_Rep_Text_YP + 0.006, Big_Light, TextCountReport, false, false, Bottom );
		else
			DrawText( ReportText, locX, H_Rep_Text_YP, Big_Light, TextCountReport, false, false, Bottom );
	}
/*		OLD STYLE - I think I will delete all this
	else
	{
		if( ReportItem.Icon == None )
			return;

		if( ReportTime > InventoryTime )
			ReportTime = InventoryTime;

		ReportItem.Icon.SetHudData( H_Rep_Icon_XP, H_Rep_Icon_YP, H_Icon_Style, Bottom );
		ReportItem.Icon.Draw( theCanvas );

		DrawSubtitleBackGround( 0.34, 0.7666666, 0.65875, 0.865, bottom );

		theCanvas.Style = 3;	// we're in modulated right now

		DrawText( ReportItem.GetReportText(), H_Rep_Text_XP, H_Rep_Text_YP, Big_Light, TextCountReport, false, false, Bottom );
	}
*/
}

function EHudFont ScaleFont( EHudFont theFont, float theScaler )
{
	if( theScaler < H_Default_Screen_Width )
	{
		theFont = ResizeFont( theFont );
		if( theScaler < 480 )
			theFont = ResizeFont( theFont );	
	}
	return theFont;
}

function EHudFont ScaleFont2( EHudFont theFont, float theScaler )
{
	if( theScaler < 512 )
	{
		theFont = ResizeFont( theFont );
		if( theScaler < 480 )
			theFont = ResizeFont( theFont );	
	}
	return theFont;
}

/*****************************************************************************
  FUNCTION:     CheckForInventoryItem
  DESCRIPTION:  set skip 1 to skip first and return second ( supply 1 or 2 )
*****************************************************************************/
function Inventory CheckForActivatedInventoryItem( int skip )
{
	local Inventory Inv;

	Inv = Level.Player.Inventory;

	while( Inv != None )
	{
		if( CTVE_Inventory( Inv ) != None )
		if( CTVE_Inventory( Inv ).bDisplaySupplyInHud )
		if( Inv.IsInState( 'Activated' ) )
		{
			if( skip == 0 )
				return Inv;
			else
				--skip;
		}

		Inv = Inv.Inventory;
	}
}

/*****************************************************************************
  FUNCTION:     DrawSupply1
  DESCRIPTION:
  REVISIONS:    99-09-07 Michel
*****************************************************************************/
function DrawSupply1()
{
	local float MaxCharge;


	if( !bUpdateSupply1 )
	{
		if( Supply1Item == None )
			return;
	}

	if( bUpdateSupply1 )
		Supply1Item = None;

	bUpdateSupply1 = False;

	bShowingSupply1 = false;

	Supply1Item = CheckForActivatedInventoryItem( 0 );

	if( Supply1Item == None )
		return;

	MaxCharge = Supply1Item.Default.Charge;

	// draw the basic elements
	SmoothOff();



	if( bShowingSupply2 )
		Texture'H_Sup1_V_Left'.Draw( theCanvas );
	else
		Texture'H_Sup1_V'.Draw( theCanvas );

	Texture'H_Sup1_B'.Draw( theCanvas );
	SmoothOn();

	DrawHudString( HudSupplyString, 0.77875, 0.97604166, UpperLeft );

	// draw the icon
	Supply1Item.Icon.SetHudData( H_Sup1_Icon_XP, H_Sup1_Icon_YP, H_Icon_Style, LowerRight );
	Supply1Item.Icon.Draw( theCanvas );

	// draw the supply bar status
	DrawBars( Texture'H_Sup1_Meter', H_Sup1_Meter_XP, H_Sup1_Meter_YP, Supply1Item.Charge, MaxCharge, LowerRight );

	bShowingSupply1 = true;
}

/*****************************************************************************
  FUNCTION:     DrawSupply2
*****************************************************************************/
function DrawSupply2()
{
	local float MaxCharge;
	local int shiftx, shifty;

	if( !bUpdateSupply2 )
	{
		if( Supply2Item == None )
			return;
	}

	if( bUpdateSupply2 )
		Supply2Item = None;
		
	bShowingSupply2 = false;

	if( Supply1Item == None )
		return;	// don't bother if supply 1 is empty

	Supply2Item = CheckForActivatedInventoryItem( 1 );

	if( Supply2Item == None )
		return;

	MaxCharge = Supply2Item.Default.Charge;

	if( theCanvas.ClipX == 800 )
		shiftX = 1;

	// draw the basic elements
	SmoothOff();
	Texture'H_Sup2_V'.Draw( theCanvas, shiftx, shifty );
	Texture'H_Sup2_B'.Draw( theCanvas );
	SmoothOn();

	DrawHudString( HudSupplyString, 0.71375, 0.97604166, UpperLeft );

	// draw the icon
	Supply2Item.Icon.SetHudData( H_Sup2_Icon_XP, H_Sup2_Icon_YP, H_Icon_Style, LowerRight );
	Supply2Item.Icon.Draw( theCanvas );

	// draw the supply bar status
	DrawBars( Texture'H_Sup1_Meter', H_Sup2_Meter_XP, H_Sup2_Meter_YP, Supply2Item.Charge, MaxCharge, LowerRight );

	bShowingSupply2 = true;
}

function DrawMugShot( bool bFading )
{
	// draw the mug shot of the character
	if( meshActor != None )
	{
		meshActor.DisplayMugShot( theCanvas, subtitleXP );
		meshActor.Draw( theCanvas, bFading );
		ResetCanvas();	// we have to reset our viewport 
		meshActor.DrawStatic( theCanvas );
	}
}

/*****************************************************************************
  FUNCTION:     DrawCommunicationHelp
*****************************************************************************/
function DrawCommunicationHelp()
{
	if( ! Level.Player.bHailHelp )
		return;

	if( Level.bWantSisko	|| 
		Level.bWantKira		|| 
		Level.bWantWorf		|| 
		Level.bWantObanak	|| 
		Level.bWantBashir	||
		Level.bWantObrien	|| 
		Level.bWantDax		|| 
		Level.bWantOdo		|| 
		Level.bWantGarak	)
	{
		Texture'H_COM_Icon'.Draw( theCanvas );
	}
}

/*****************************************************************************
  FUNCTION:     DrawCommunication
*****************************************************************************/
function DrawCommunication()
{
	local int i;

	SmoothOn();

	if( bLetterBox || bSubtitleMode )
	{
		bSelectingCommunication = false;
		bSpecialCommunicationBlock = false;

		if( ! bLetterBox )
			DrawCommunicationHelp();

		return;
	}

	if( Level.Player.Health <= 0 && Hailing() ) // can't talk if your dead!
		bShowCommunication = false;	// shut it down if dead and receiving hail

	if( !bShowCommunication && BlockCommunicationForTime <= 0 )
	{
		if( FlickPlaying( Texture'H_Com_Close_B01' ) )  // have to hide for initial phase of closing
		{
			Texture'H_Com_Close_V01'.Draw( theCanvas );
			Texture'H_Com_Close_B01'.Draw( theCanvas );

			DrawMugShot( true );

//			Texture'H_Com_Close_B02'.Draw( theCanvas );
//			Texture'H_Com_Close_B03'.Draw( theCanvas );

//			Texture'H_Com_Close_V02'.Draw( theCanvas );
//			Texture'H_Com_Close_V03'.Draw( theCanvas );
		}
		else
			DrawCommunicationHelp();

		TextCountCommunication = 0;
		theCanvas.Style = 3;
		return;
	}

	// draw base elements
	Texture'H_Com_Open_V01'.Draw( theCanvas );
	Texture'H_Com_Open_B01'.Draw( theCanvas );

	// draw the text
	DrawCommunicationMessageText( 0.23, H_Com_Name_YP, 0.64625);	// region above letter box ( obselete now )		


	DrawHudString( HudCommunicatorString, 0.09375, 0.02566666, UpperLeft );

	if( DialogTime > 0 )
	{
		SmoothOff();

		Texture'H_Com_Open_V02'.Draw( theCanvas );
		Texture'H_Com_Open_V03'.Draw( theCanvas );
		Texture'H_Com_Open_B02'.Draw( theCanvas );
		Texture'H_Com_Open_B03'.Draw( theCanvas );

		SmoothOn();
	}

	// draw the menu options for the various characters
	if( bSelectingCommunication )
	{
		theCanvas.Style = 3;	// translucent for text
		if( Level.bSisko )	{ DrawCommunicationName( "SISKO",	i, false, Level.bWantSisko );	++i; }		
		if( Level.bWorf )	{ DrawCommunicationName( "WORF",	i, false, Level.bWantWorf );	++i; }
		if( Level.bKira )	{ DrawCommunicationName( "KIRA",	i, false, Level.bWantKira );	++i; }
		if( Level.bObrien )	{ DrawCommunicationName( "O'BRIEN",	i, false, Level.bWantObrien );	++i; }
		if( Level.bDax )	{ DrawCommunicationName( "DAX",		i, false, Level.bWantDax );	++i; }
		if( Level.bBashir )	{ DrawCommunicationName( "BASHIR",	i, false, Level.bWantBashir );	++i; }
		if( Level.bOdo )	{ DrawCommunicationName( "ODO",		i, false, Level.bWantOdo );	++i; }
		if( Level.bGarak )	{ DrawCommunicationName( "GARAK",	i, false, Level.bWantGarak );	++i; }
		if( Level.bObanak )	{ DrawCommunicationName( "OBANAK",	i, false, Level.bWantObanak );	++i; }

		if( meshActor != None )
			meshActor.UseBadge( true );
	}
	else if( meshActor != None && DialogMessage != StaticLogLine && Hailing() && meshActor.bUseBadge == false )
		DrawCommunicationName( meshActor.GetSpeakerDisplayString(),	0, true, false );

	DrawMugShot( false ); // draws the badge if relevant

	theCanvas.Style = 3;
}

/*****************************************************************************
  FUNCTION:     IsCommunicationActive
*****************************************************************************/
function bool IsCommunicationActive()
{
	return bShowCommunication;
}

/*****************************************************************************
  FUNCTION:     UpdateCommunicationFlicks
*****************************************************************************/
function UpdateCommunicationFlicks()
{
	if( bShowCommunication )
	{
		SetFlick( Texture'H_Com_Open_B01', Play_Once );
		SetFlick( Texture'H_Com_Open_B02', Play_Once );
		SetFlick( Texture'H_Com_Open_B03', Play_Once );

		SetFlick( Texture'H_Com_Open_V01', Play_Once );
		SetFlick( Texture'H_Com_Open_V02', Play_Once );
		SetFlick( Texture'H_Com_Open_V03', Play_Once );

	}
	else
	{
		SetFlick( Texture'H_Com_Close_B01', Play_Once );
		SetFlick( Texture'H_Com_Close_B02', Play_Once );
		SetFlick( Texture'H_Com_Close_B03', Play_Once );

		SetFlick( Texture'H_Com_Close_V01', Play_Once );
		SetFlick( Texture'H_Com_Close_V02', Play_Once );
		SetFlick( Texture'H_Com_Close_V03', Play_Once );
	}
}

/*****************************************************************************
  FUNCTION:     PlaySpeechPlaying
*****************************************************************************/
function bool PlaySpeechPlaying()
{
	local CTVE_PlaySpeech A;

	foreach AllActors( class'CTVE_PlaySpeech', A )
	{
		if( A.PlayingThread != 0 )
		{
//			BroadCastMessage( "Tag: " $ A.Tag );
//			BroadCastMessage( "Type: " $ A.Type );
//			BroadCastMessage( "Thread: " $A.PlayingThread );
			return true;
		}
	}

	return false;
}

/*****************************************************************************
  FUNCTION:     ToggleCommunication
*****************************************************************************/
function ToggleCommunication()
{
	CountCommunicationNames();

	if( Level.Pauser != "" )
		return;

	if( bLetterBox || Level.bNoActionLevel )
		return;

	if( BlockCommunicationForTime > 0 || Level.Player.Health <= 0 || PlayerFrozen() || Level.Player.bForceFirstPerson )
	{
		BadSound();
		return;
	}

	if( bShowCommunication && !bSelectingCommunication && ( PlaySpeechPlaying() || Hailing() ) )
	{
		BadSound();
		return;
	}

	if( ! bShowCommunication )
		bSelectingCommunication = false;

	if( bSelectingCommunication )
	{
		bSelectingCommunication = false;
		bShowCommunication = false;
		UpdateCommunicationFlicks();
		return;								// we toggle it off
	}
	else if( DoNotHaveCommunicator() )
	{
		BadSound();
		HudMessage( NoCommunicator );
		return;
	}
	else if( Hailing() )
	{
		BadSound();	// no, not if hailing - must wait
		return;
	}
	else	// we activate regardless off current state
	{
		bSubtitleMode = false;
		bSelectingCommunication = true;
		bShowCommunication = true;
	}

	if( meshActor != None )
	{
		meshActor.ClearFade();			// this tells the picture to fade from 0
		meshActor.UseBadge( true );		// display the badge until we stop communicating
	}

	UpdateCommunicationFlicks();
}

/*****************************************************************************
  FUNCTION:     DoNotHaveCommunicator
*****************************************************************************/
function bool DoNotHaveCommunicator()
{
	if( Level.bSisko )	return false;
	if( Level.bWorf )	return false;
	if( Level.bKira )	return false;
	if( Level.bObrien ) return false;
	if( Level.bDax )	return false;
	if( Level.bBashir ) return false;
	if( Level.bOdo )	return false;
	if( Level.bGarak )	return false;
	if( Level.bObanak ) return false;
	if( Level.bSisko )	return false;

	return true;
}

/*****************************************************************************
  FUNCTION:     DrawHudString
*****************************************************************************/
function DrawHudString( string theString, float xp, float yp, byte just, optional int scaleDown )
{
	local EHudFont theFont;

	if( theCanvas.ClipX < 512 )
		return;	// not enough room at low res for this hud data

	// lil hack to fix some res issues
	if( yp > 0.5 && theCanvas.ClipX >= 800 ) // if on bottom
		yp -= 0.00166666;	// such is life in the multi res world - we need to up it one pixel

	theCanvas.SetColor( 128, 128, 128 );

	theCanvas.Style = 3;

	theFont = Small_Purple2; // Small_Dark;

	if( theCanvas.ClipX < 800 )
		theFont = ResizeFont( theFont );

	if( theCanvas.ClipX < 640 )
		theFont = ResizeFont( theFont );

	while( scaleDown > 0 )
	{
		--scaleDown;
		if( theFont == Tiny_Modulated )
			return;
		theFont = ResizeFont( theFont );
	}

	DrawText( theString, xp, yp, theFont, 255, true, true, just );
}

/*****************************************************************************
  FUNCTION:     DrawModString
*****************************************************************************/
function DrawModString( string theString, float xp, float yp, byte just )
{
	local EHudFont theFont;
	local float opacity;

	opacity = PhaseToOpacityMaxed( BeaconPulsePhase, H_SOS_Beacon_Fade_Time );
	opacity *= 255.0;

	theCanvas.SetColor( opacity, opacity, opacity );
	theFont = Med_Orange1;
	theCanvas.Style = 3;

	if( theCanvas.ClipX < 800 )
		theFont = ResizeFont( theFont );

	DrawText( theString, xp, yp, theFont, 255, true, true, just );
	theCanvas.SetColor( 255, 255, 255 );
}

function float NameBoxAdjust()
{
	local float adjust;

		if( theCanvas.ClipX < 400 )
			adjust = -0.00;
		else if( theCanvas.ClipX == 400 )
			adjust = -0.0025;
		else if( theCanvas.ClipX == 480 )
			adjust = 0.0005;
		else if( theCanvas.ClipX == 512 )
			adjust = -0.002;
		else if( theCanvas.ClipX == 640 )
			adjust = -0.003;
		else
			adjust = -0.00025;

	return adjust;
}

/*****************************************************************************
  FUNCTION:     DrawCommunicationName
*****************************************************************************/
function DrawCommunicationName( string theName, int slot, bool bSingleName, bool bWantComm )
{
	local EHudFont theFont;
	local float width, height;
	local float xp, yp, adjust;
	local float opacity;

	if( bWantComm && Level.Player.bHailHelp )
	{
		// resusing the beacon phase values
		opacity = PhaseToOpacityMaxed( BeaconPulsePhase, H_SOS_Beacon_Fade_Time );
	}
	else
		opacity = 1.0;

	opacity *= 255.0;

	if( Level.Player.Health <= 0 )
		bSelectingCommunication = false;

	if( slot == SelectedName && ! bSingleName )
		theFont = Big_Light;
	else
		theFont = Big_Dark;

	theFont = ScaleFont( theFont, theCanvas.ClipX );

	xp = H_Com_Name_XP;
	yp = H_Com_Name_YP + slot * H_Com_Name_Spacing;

	if( selectedName == slot || bSingleName )
	{
		SetFont( theFont );
		theCanvas.TextSize( theName, Width, Height );

		Width /= theCanvas.ClipX;

		if( theCanvas.ClipX > H_Default_Screen_Width )
			Width *= Scale();
		
		// shift up slightly to avoid rounding erros
		adjust = NameBoxAdjust();

		if( bSingleName )
		{
			Texture'H_Com_Select'.SetHudData( 0.2, yp + adjust, 3, UpperLeft );
			xp = 0.2 - Width - 0.002;
		}
		else
			Texture'H_Com_Select'.SetHudData( xp + Width + 0.002, yp + adjust, 3, UpperLeft );
		
		Texture'H_Com_Select'.Draw( theCanvas );
	}
	
	if( theCanvas.ClipX <= 480 )
		yp += ( 1.0 / 480.0 );

	theCanvas.SetColor( opacity, opacity, opacity );

	DrawText( theName, xp, yp, theFont, TextCountCommunication, true, false, UpperLeft );

	theCanvas.SetColor( 255, 255, 255 );
}

/*****************************************************************************
  FUNCTION:     ShiftSelectedName
*****************************************************************************/
function ShiftSelectedName( int shift )
{
	CountCommunicationNames();

	if( NumCommunicationNames < 1 )
		return; // no list

	if( ! bSelectingCommunication && Level.Player.bShowObjectives <= 0 )
		return;	// can't edit right now

	SelectedName += shift;

	while( SelectedName < 0 )
		SelectedName += NumCommunicationNames;

	while( SelectedName >= NumCommunicationNames )
		SelectedName -= NumCommunicationNames;

	PlaySound( SelectBlip2, Slot_None, 0.6, , , , true );

//	UpdateMugShot();	- this is only needed if we show faces whilst we cycle
}

/*****************************************************************************
  FUNCTION:     UpdateMugShot
*****************************************************************************/
function UpdateMugShot()
{
	if( meshActor != None )
		meshActor.SetMugShotByTag( GetCommunicationMenuName() );
}

/*****************************************************************************
  FUNCTION:     ToggleItemClass
*****************************************************************************/
function bool ToggleItemClass( name theItemClass )
{
	local Inventory Inv;

	Inv = Level.Player.Inventory;

	while( Inv != None )
	{
		if( Inv.IsA( theItemClass ) )
		{
			Inv.Activate();
			return true;
		}
		Inv = Inv.Inventory;
	}
	return false;
}

/*****************************************************************************
  FUNCTION:     ToggleTricorder
*****************************************************************************/
function ToggleTricorder()
{
	if( Level.Pauser != "" )
		return;

	if( bLetterBox || Level.bNoActionLevel )
		return;

	if( ! bShowTricorder && ! Level.Player.CanHoldWeapon() )
	{
		BadSound();
		return;
	}

	if( Level.Player.Health <= 0 || PlayerFrozen() || Level.Player.bForceFirstPerson )
	{
		BadSound();
		return;
	}

	if( ToggleItemClass( 'DS9_TricorderAbstract' ) == false )
	{
		BadSound();
		HudMessage( NoTricorder );
	}
	else
	{
		UpdateInSoftWareMode();
		bShowingWeaponMenu = false; // weapon menu should not be open now
	}
}

/*****************************************************************************
  FUNCTION:     ActivateTricorder
*****************************************************************************/
function ActivateTricorder()
{	
	if( ! bShowTricorder )
	{
		SetFlick( Texture'H_Tri_B_Open', Play_Once );
		SetFlick( Texture'H_Tri_V_Open', Play_Once );
	}

	PlaySound( TricorderOpen, SLOT_None, 0.6, , , , true );

	bShowTricorder = true;
}

/*****************************************************************************
  FUNCTION:     DeactivateTricorder
*****************************************************************************/
function DeactivateTricorder()
{	
	if( bShowTricorder )
	{
		SetFlick( Texture'H_Tri_B_Close', Play_Once );
		SetFlick( Texture'H_Tri_V_Close', Play_Once );
	}

	PlaySound( TricorderClose, SLOT_None, 0.6, , , , true );

	bShowTricorder = false;

	AmbientSound = None;
}

/*****************************************************************************
  FUNCTION:     DrawTricorder
*****************************************************************************/
function DrawTricorder()
{
	local bool oldBScanning;

	if( Level.Player.Health <= 0 )
		bShowTricorder = False;

	SmoothOn();

	oldBScanning = bScanning; // we want pulse to start as soon as something is selected

	if( ! bShowTricorder )
	{
		if( FlickPlaying( Texture'H_Tri_B_Close' )  )
		{
			Texture'H_Tri_V_Close'.Draw( theCanvas );
			Texture'H_Tri_B_Close'.Draw( theCanvas );

			bDrewTricorderFlick = False;
		}
		else if( ! bDrewTricorderFlick )
		{
			PlaySound( SelectBlip2, Slot_None, 0.5, , , , true );
			bDrewTricorderFlick = True;
		}
		return;
	}

	if( theTricorder == None )
		return;

	Texture'H_Tri_V_Open'.Draw( theCanvas );
	Texture'H_Tri_B_Open'.Draw( theCanvas );

	DrawHudString( HudTricorderString, 0.8025, 0.02566666, UpperRight );
	DrawHudString( HudTransporterString, 0.68375, 0.04833333, UpperRight, 1 );

	if( FlickPlaying( Texture'H_Tri_B_Open' ) )
	{
		bDrewTricorderFlick = False;
		return;
	}
	else if( ! bDrewTricorderFlick )
		PlaySound( SelectBlip2, Slot_None, 0.5, , , , true );

	bDrewTricorderFlick = True;

	bFlashTriLock = !bFlashTriLock;
	if( bShowTriLock && bFlashTriLock )
		Texture'H_Tri_Lock'.Draw( theCanvas );
	bShowTriLock = False; // it gets updated now if still in range

	InitTricorderView();

	AmbientSound = None;

	bScanning = False;

	if( !DrawAnalyzeData() )
	{
		DrawTricorderGrid();
		DrawBeaconGrid();
		DrawSOSBeacons();
		DrawInfos();
		DrawTricorderScanData();
	}

	if( bScanning && !oldBScanning )
		TricorderBracketPhase = H_Tri_Bracket_Fade_Time; // so it will beep moment something is scanned

	ResetCanvas();
}

/*****************************************************************************
  FUNCTION:     DrawTricorderView
*****************************************************************************/
function InitTricorderView()
{
	local float top, left, bottom, right;
	local float theScale;

	theScale = Scale();

	top		= H_Tricorder_Top_Left_YP		* H_Default_Screen_Height;
	left	= H_Tricorder_Top_Left_XP		* H_Default_Screen_Width;
	bottom	= H_Tricorder_Bottom_Right_YP	* H_Default_Screen_Height;
	right	= H_Tricorder_Bottom_Right_XP	* H_Default_Screen_Width;

	top		*= theScale;
	left	*= theScale;
	bottom	*= theScale;
	right	*= theScale;

	if( theTricorder != None )
		theTricorder.SetUpViewport( theCanvas, left, top, right - left, bottom - top, 1.62 * theTricorder.ScanRadius, theTricorder.bMapMode3D );	

	if( theTricorder.TargetActor == None || theTricorder.TargetActor == Level )
	{
		TextCountAnalyze = 0;
		TextCountTricorder = 0;
	}
}

/*****************************************************************************
  FUNCTION:     InfoPadViewPort
*****************************************************************************/
function InfoPadViewPort()
{
	local float theScale;
	local float top, left, bottom, right;

	GetScreenPosition( H_InfoPad_Left,	H_InfoPad_Top,		left,	top,		Center );
	GetScreenPosition( H_InfoPad_Right, H_InfoPad_Bottom,	right,	bottom,		Center );

/*
	theScale = Scale();

	top		= H_InfoPad_Top		* H_Default_Screen_Height;
	left	= H_InfoPad_Left	* H_Default_Screen_Width;
	bottom	= H_InfoPad_Bottom	* H_Default_Screen_Height;
	right	= H_InfoPad_Right	* H_Default_Screen_Width;

	top		*= theScale;
	left	*= theScale;
	bottom	*= theScale;
	right	*= theScale;
*/

	InfoPadScreenHeight = bottom - top;

//	InfoPad_Left = H_InfoPad_Left;
//	InfoPad_Top  = H_InfoPad_Top;

	SaveDrawingArea();
//	SetDrawingArea( H_InfoPad_Left, H_InfoPad_Top, H_InfoPad_Right, H_InfoPad_Bottom );
	SetDrawingArea( 0, 0, H_InfoPad_Right - H_InfoPad_Left, H_InfoPad_Bottom - H_InfoPad_Top );

	theCanvas.SetRenderFrame( left, top, right-left, bottom-top, Level.Player.OldCameraLocation, Level.Player.OldCameraRotation, Level.Player.default.DesiredFOV, true );

	InfoPadCurrentY = document.Scroll;
}

/*****************************************************************************
  FUNCTION:     HudDrawString
*****************************************************************************/
simulated function HudDrawString( String theText, int currentColor, int currentSize, int currentJust )
{
	theCanvas.SetOpacity( Text_Op );

	switch( currentColor )
	{
	case 1:
		InfoPadDrawText( theText, Med_Orange1, currentSize );
		break;
	case 2:
		InfoPadDrawText( theText, Med_Purple1, currentSize );
		break;
	case 3:
		InfoPadDrawText( theText, Med_Gold1, currentSize );
		break;
	case 4:
		InfoPadDrawText( theText, Big_Dark, currentSize );
		break;
	case 5:
		InfoPadDrawText( theText, Med_Orange2, currentSize );
		break;
	case 6:
		InfoPadDrawText( theText, Med_Purple2, currentSize );
		break;
	case 7:
		InfoPadDrawText( theText, Med_Gold2, currentSize );
		break;
	case 8:
		InfoPadDrawText( theText, Big_Dark, currentSize );
		break;
	}

	theCanvas.SetOpacity( 1 );
}

/*****************************************************************************
  FUNCTION      InfoPadDrawText
*****************************************************************************/
function InfoPadDrawText( string theText, EHudFont theFont, int currentSize )
{
	local string renderText;
	local float theScale;
	local float xp, yp;
	local string hText;

	theScale = saveClipX / H_Default_Screen_Width;
	
	renderText = Caps( theText );

	theFont = ScaleFont( theFont, saveClipX );

	while( currentSize < 0 )
	{
		++currentSize;
		theFont = ResizeFont( theFont );
	}	
	while( currentSize > 0 )
	{
		--currentSize;
		theFont = UpsizeFont( theFont );
	}	

	SetFont( theFont );

	theCanvas.SetPos( 0, InfoPadCurrentY );

	if( saveClipX < H_Default_Screen_Width )
		theCanvas.DrawScaledText( renderText, 1.0 );
	else
		theCanvas.DrawScaledText( renderText, theScale );

	if( renderText == "" )
		hText = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
	theCanvas.TextSize( hText, xp, yp );
	yp -= FontExtraY( theFont );
	if( theCanvas.ClipX > H_Default_Screen_Width )
		yp *= theScale;
	yp /= H_Default_Screen_Height;

	if( renderText == "" )
		InfoPadCurrentY = theCanvas.CurY + ( yp ) * saveClipY;
	else
		InfoPadCurrentY = theCanvas.CurY; // + ( InfoPadYSpace ) * saveClipY; 
}

/*****************************************************************************
  FUNCTION:     HudDrawPicture
*****************************************************************************/
simulated function HudDrawPicture( Texture theTex, byte just, byte style )
{
	local float theScale;
	local int x;

	if( theTex == None )
		return;

	theScale = saveClipX / H_Default_Screen_Width;

	// just = 1 -> Left
	// just = 2 -> Right
	// just = 3 -> Center

	if( just == 2 )		// right
		x = theCanvas.ClipX - theTex.USize;
	else if( just == 3 ) // center
		x = ( theCanvas.ClipX - theTex.USize ) / 2;

	theCanvas.SetPos( x, InfoPadCurrentY );
	theCanvas.SetOpacity( Text_Op );
	theCanvas.DrawIcon( theTex, theScale );
	theCanvas.SetOpacity( 1 );
	InfoPadCurrentY += InfoPadYSpace * saveClipY; 
	InfoPadCurrentY += theTex.VSize;	// the size of the actual texture 
}

/*****************************************************************************
  FUNCTION:     TricorderScaleGlow
*****************************************************************************/
function float TricorderScaleGlow( vector loc )
{
	local float d;

	d = VSize( loc - Level.Player.Location );

	if( d < theTricorder.ScanRadius - 500 )
		return 1.0;
	else 
	{
		d = theTricorder.ScanRadius - d;	// gives us 0-500 with 0 being furtheset away
		d /= 500.0;
		if( d < 0 )
			d = 0;
		return d;
	}
}

/*****************************************************************************
  FUNCTION:     DrawTricorderScanData
*****************************************************************************/
function DrawTricorderScanData()
{
	local Actor A;
	local float theRange, theActorFov;

	theTricorder.ClearActorList();

	ForEach TricorderActors( A, theTricorder.ScanRadius + H_Max_Beam_Zone_Radius, Level.Player.Location )
	{	
		if( DS9_BeamZone( A ) != None )
			HandleBeamZone( DS9_BeamZone( A ) );
		else if( GetTriText( A,1 ) != "" )	
		{	
			if( Inventory(A)==None || Inventory(A).bCarriedItem == False )
			if( VSize( A.Location - Location ) < theTricorder.ScanRadius + 10 ) // we had to increase before to grab all beams which have big radius
			if( CTVE_TricorderInfo( A ) == None || CTVE_TricorderInfo( A ).bTricorderTarget )
			if( CTVE_Pawn( A ) == None || CTVE_Pawn( A ).bWasDisintigrated == false )
			{
				A.GetTricorderFOVData( theActorFov, theRange );

				if( theActorFov > 0 || VSize( A.Location - Level.Player.Location ) < theTricorder.CutOffItems )
				{
					theTricorder.CheckActor( A );
					DrawScannedTricorderActor( A );
				}
			}
		}
	}

	if( StrikeFighterPTR != None )
	{
		theTricorder.CheckActor( StrikeFighterPTR );
		DrawScannedTricorderActor( StrikeFighterPTR );
	}

	DrawScannedTricorderActorOverlay();	// the bracket and the name pops up when you move over something

}

function ReceiveTricorderActor( Actor A )
{



}

/*****************************************************************************
  FUNCTION:     DrawTricorderGrid
*****************************************************************************/
function DrawTricorderGrid()
{
	local vector Loc;

	if( bSoftwareMode )
		return; // no grid in software

	if( grid == None )
		grid = SpawnUsingString( "DS9.DS9_Hud_Tricorder_Grid", Self,, Level.Player.Location, Rotator( Vect( 0,0,1 ) ) );

	if( gridLimit == None )
		gridLimit = SpawnUsingString( "DS9.DS9_Hud_Tricorder_Grid_Limit", Self,, Level.Player.Location, Rotator( Vect( 0,0,1 ) ) );


	grid.bHidden = false;
	gridLimit.bHidden = false;

	Loc = Level.Player.Location;
	Loc.Z -= Level.Player.CollisionHeight;

	grid.SetLocation( Loc );
	gridLimit.SetLocation( Loc );

	grid.SetRotation( Rotator( Vect( 0, 1, 0 ) ) );
	gridLimit.SetRotation( Rotator( Vect( 0, 1, 0 ) ) );

	if( bSoftwareMode )
	{
		grid.DrawScale		= ScanRadius / 200.0;
		gridLimit.DrawScale = ScanRadius / 260.0;
	}
	else
	{
		grid.DrawScale		= ScanRadius / 100.0;
		gridLimit.DrawScale = ScanRadius / 130.0;
	}

	C3DUpdateAnimationState( grid );
	C3DUpdateAnimationState( gridLimit );

	theCanvas.DrawActor( grid, false, true );
	theCanvas.DrawActor( gridLimit, false, true );

	grid.bHidden = true;
	gridLimit.bHidden = true;

	gridLimit.DrawScale = 0;	// so won't appear in show info
	grid.DrawScale = 0;			// so won't appear in show info
}

/*****************************************************************************
  FUNCTION:     DrawBeaconGrid
*****************************************************************************/
function DrawBeaconGrid()
{
	local vector Loc;

	if( theTricorder == None )
		return;

	if( theTricorder.bBeacon == false )
		return;

	if( beacon == None )
		beacon = SpawnUsingString( "DS9.DS9_Hud_Tricorder_Beacon", Self,, Level.Player.Location, Rotator( Vect( 0,0,1 ) ) );

	beacon.bHidden = False;

	Loc = Level.Player.Location;
	Loc.Z -= Level.Player.CollisionHeight;

	beacon.SetLocation( Loc );
	beacon.SetRotation( Rotator(theTricorder.BeaconVector-Level.Player.Location) );

	beacon.DrawScale = ScanRadius / 250.0;

	theCanvas.DrawActor( beacon, false, true );

	beacon.bHidden = True;
	beacon.DrawScale = 0;	// so won't appear in show info
}

/*****************************************************************************
  FUNCTION:     ScanForSOSBeacons
*****************************************************************************/
function ScanForSOSBeacons()
{
	local Decoration A;
	numBeacons = 0;
	ForEach AllActors( class'Decoration', A )
	{
		if( A.IsA( 'DS9_Beacon' ) )
		if( A.ShowBeacon() )
		{
			BeaconPtr[numBeacons] = A;
			BeaconColor[numBeacons] = A.GetBeaconColor();
			++numBeacons;

			if( numBeacons >= MaxBeacons )
				break;
		}
	}
}

/*****************************************************************************
  FUNCTION:     ScanForInfos
*****************************************************************************/
function ScanForInfos()
{
	local CTVE_TricorderInfo A;
	numInfos = 0;
	ForEach AllActors( class'CTVE_TricorderInfo', A )
	{
		if( A.bTricorderTarget )
		if( A.bHasBeacon )
		{
			InfoPtr[numInfos] = A;
			++numInfos;

			if( numInfos >= MaxInfos )
				break;
		}
	}
}

/*****************************************************************************
  FUNCTION:     DrawSOSBeacons
*****************************************************************************/
function DrawSOSBeacons()
{
	local int i;
	for( i = 0; i < numBeacons; ++i )
		DrawSosBeacon( BeaconPtr[i], BeaconColor[i] );
}

/*****************************************************************************
  FUNCTION:     DrawInfos
*****************************************************************************/
function DrawInfos()
{
	local int i;
	for( i = 0; i < numInfos; ++i )
		DrawInfoBeacon( InfoPtr[i] );
}

/*****************************************************************************
  FUNCTION:     DrawInfoBeacon
*****************************************************************************/
function DrawInfoBeacon( CTVE_TricorderInfo theInfo )
{
	local vector Loc;
	local float opacity, dist, cutOpacity;

	if( theInfo == None )
		return;

	dist = VSize( theInfo.Location - Level.Player.Location );

	if( dist > 2000 )
		return;

	if( beaconSOS == None )
		beaconSOS = SpawnUsingString( "DS9.DS9_Hud_Tricorder_SOS_Beacon", Self,, Level.Player.Location, Rotator( Vect( 0,0,1 ) ) );

	beaconSOS.ColorFilter = theInfo.ColorFilter;

	beaconSOS.bHidden = False;

	opacity = PhaseToOpacityMaxed( BeaconPulsePhase, H_SOS_Beacon_Fade_Time );

	opacity /= 2;
	opacity += 0.5;

	if( dist > 1000 )
		opacity = 1 - ( dist - 1000 ) / 1000;

	Loc = Level.Player.Location;
	Loc.Z -= Level.Player.CollisionHeight;

	beaconSOS.SetLocation( Loc );
	beaconSOS.SetRotation( Rotator( theInfo.Location - Level.Player.Location ) );

	beaconSOS.DrawScale = ScanRadius / 200.0;
	beaconSOS.ScaleGlow = Opacity;
	beaconSOS.AmbientGlow = Opacity * 255.0;
	theCanvas.DrawActor( beaconSOS, false, true );

	beaconSOS.bHidden = True;
	beaconSOS.DrawScale = 0;
}

/*****************************************************************************
  FUNCTION:     DrawSOSBeacon
  DESCRIPTION:
  REVISIONS:    99-09-07 Michel
*****************************************************************************/
function DrawSOSBeacon( Actor theBeacon, vector theColor )
{
	local vector Loc;
	local float opacity;
	local float  dist;

	if( theBeacon == None )
		return;

	dist = VSize( theBeacon.Location - Level.Player.Location );

	if( dist > 2000 )
		return;

	if( beaconSOS == None )
		beaconSOS = SpawnUsingString( "DS9.DS9_Hud_Tricorder_SOS_Beacon", Self,, Level.Player.Location, Rotator( Vect( 0,0,1 ) ) );

	beaconSOS.ColorFilter = theColor;

	beaconSOS.bHidden = False;

	opacity = PhaseToOpacityMaxed( BeaconPulsePhase, H_SOS_Beacon_Fade_Time );


	opacity /= 2;
	opacity += 1;

	if( dist > 1000 )
		opacity = 1 - ( dist - 1000 ) / 1000;

	Loc = Level.Player.Location;
	Loc.Z -= Level.Player.CollisionHeight;

	beaconSOS.SetLocation( Loc );
	beaconSOS.SetRotation( Rotator( theBeacon.Location - Level.Player.Location ) );

	beaconSOS.DrawScale = ScanRadius / 200.0;
	beaconSOS.ScaleGlow = Opacity;
	beaconSOS.AmbientGlow = Opacity * 255.0;
	theCanvas.DrawActor( beaconSOS, false, true );

	beaconSOS.bHidden = True;
	beaconSOS.DrawScale = 0;	// don't want to see it in info
}

/*****************************************************************************
  FUNCTION:     DrawBeamCloud
  DESCRIPTION:
  REVISIONS:    99-09-07 Michel
*****************************************************************************/
function DrawBeamCloud( DS9_BeamZone theZone, float signalStrength )
{
	local Vector loc;

	loc = theZone.Location;
	loc.Z = Level.Player.Location.Z;

	if( cloud == None )
		cloud = Spawn( class'DS9_Hud_Cloud_Quad', Self,, loc, Rotator( Vect( 0,0,1 ) ) );

	cloud.SetLocation( loc );

	cloud.bHidden = False;

	cloud.ScaleGlow = signalStrength * 1.0;

	cloud.DrawScale = 20.0;

	theCanvas.DrawActor( cloud, false );

	cloud.bHidden = True;
	cloud.DrawScale = 0;	// don't want to see it in info
}

/*****************************************************************************
  FUNCTION:     HandleBeamZone
  DESCRIPTION:
  REVISIONS:    99-09-07 Michel
*****************************************************************************/
function HandleBeamZone( DS9_BeamZone z )
{
	local Texture cloud;
	local float zDepth;
	local float signalStrength;
	local vector v;
	local float dist;

	if( z.bEnabled == false )
		return;

	if( PlayerInBeamZone( z ) )
		bShowTriLock = true;

	DrawBeamCloud( z, GetBeamZoneSignalStrength( z ) );	
}

function float GetBeamZoneSignalStrength( DS9_BeamZone z )
{
	local float zDepth;
	local float signalStrength;

	zDepth = z.Location.Z - Level.Player.Location.Z;

	if( zDepth < 0 )
		zDepth = 0;

	if( zDepth > z.CollisionHeight )
		return 0;

	if( z.bSoftSignal )
		signalStrength = 1.0 - ( zDepth / z.CollisionHeight );
	else
		signalStrength = 1.0;

	return signalStrength;
}

function bool PlayerInBeamZone( DS9_BeamZone z )
{
	local vector v;
	local float dist;

	if( z.bEnabled == false )
		return false;

	if( z.Location.Z - Level.Player.Location.Z > z.CollisionHeight )
		return false;

	v = Level.Player.Location - z.Location;
	v.Z = 0;
	dist = VSize( v );
	if( dist < z.CollisionRadius * GetBeamZoneSignalStrength( z ) )
	{
		LastBeamDownSpot = Level.Player.Location;
		return true;
	}

	return false;
}

function bool InBeamZone()
{
	local DS9_BeamZone z;

	foreach AllActors( class'DS9_BeamZone', z )
	{
		if( PlayerInBeamZone( z ) )
			return true;
	}

	return false;
}

/*****************************************************************************
  FUNCTION:     DrawClippedTricorderTexture
  DESCRIPTION:
  REVISIONS:    99-09-07 Michel
*****************************************************************************/
function DrawClippedTricorderTexture( Texture Tex, float XP, float YP, byte style, float Opacity )
{
	local float XLoc, YLoc, Top, Left, theScale, CutTop, CutLeft;
	local float x;

	if ( Tex == None )
		return;

	XP *= theCanvas.SizeX;
	YP *= theCanvas.SizeY;

	theScale = Scale();

	x = Opacity * 255.0;
	theCanvas.SetColor( x, x, x );

	Left = H_Tricorder_Top_Left_XP * theCanvas.SizeX;
	Top = H_Tricorder_Top_Left_YP * theCanvas.SizeY;

	XLoc = XP;
	YLoc = YP;

	if( XLoc < Left )
	{
		CutLeft = Left - XLoc;
		XP += CutLeft;
	}
	if( YLoc < Top )
	{
		CutTop = Top - YLoc;
		YP += CutTop;
	}

	theCanvas.Style = style; // style
	theCanvas.SetPos( XP, YP );
	
	theCanvas.ClipX = theCanvas.SizeX * H_Tricorder_Bottom_Right_XP;
	theCanvas.ClipY = theCanvas.SizeY * H_Tricorder_Bottom_Right_YP;	

	theCanvas.Style = 3; // style
	theCanvas.DrawTileClipped( Tex, (Tex.USize-CutLeft)*theScale, (Tex.VSize-CutTop)*theScale, CutLeft, CutTop, Tex.USize-CutLeft, Tex.VSize-CutTop );
//	theCanvas.DrawIcon( Tex, 1.0 );

	theCanvas.ClipX = theCanvas.SizeX;
	theCanvas.ClipY = theCanvas.SizeY;	

	theCanvas.SetColor( 255, 255, 255 );
}

/*****************************************************************************
  FUNCTION:     ItemWasActivated
  DESCRIPTION:
  REVISIONS:    99-09-07 Michel
*****************************************************************************/
function ItemWasActivated()
{
	UpdateSupplies();
}

/*****************************************************************************
  FUNCTION:     UpdateSupplies
*****************************************************************************/
function UpdateSupplies()
{
	bUpdateSupply1 = True;
	bUpdateSupply2 = True;
}

/*****************************************************************************
  FUNCTION:     DrawAnalyzeData
*****************************************************************************/
function bool DrawAnalyzeData()
{
	local Actor A;
	local int i;
	local float XP, YP;
	local bool bSaveHidden;
	local bool bSaveUnlit;
	local float saveAmbient;

	local bool oldbMultiTextureOn;
	local texture oldMultiTextureTwo;
	local ERenderStyle oldMultiTextureOneStyle;
	local ERenderStyle oldMultiTextureTwoStyle;
	local float oldMultiTextureOneScaleGlow;
	local float oldMultiTextureTwoScaleGlow;
	local byte oldMultiTextureTwoFatness;
	local bool oldbMultiTextureEnvMap;

	A = theTricorder.TargetActor;

	if( LastAnalyzedActor != A )
		TextCountAnalyze = 0;

	if( theTricorder.Analyzing() == false )
	{
		LastAnalyzedActor = None;
		return false;
	}

	if( Pawn( A ) != None )
		A.DisableShutdownForSomeTime( 1.0 ); // keep this pawns alive

	if( CTVE_Pawn( A ) != None )
		CTVE_Pawn( A ).ScannedWithTricorder();

	AmbientSound = Sound'H_Analyze1';

	if( A.IsA( 'DS9_ForceField_Emitter' ) || A.bHidden )
	{
		SetFlick( Texture'H_ForceField_EnergyWave',	Play_Loop );
		Texture'H_ForceField_EnergyWave'.DrawOpaque( theCanvas, 1.0 );
	}
	else if( A.IsA( 'DS9_Sovak' ) && A.bMultiTextureOn ) // hack em - no fx or we lose the goo
	{
		SoundVolume = 130;
		theCanvas.SetColor( 255, 255, 255 );
		bSaveUnlit = A.bUnlit;
		A.bUnlit = True;
		bSaveHidden = A.bHidden;
		saveAmbient = A.AmbientGlow;
		A.AmbientGlow = 255;
		C3DUpdateAnimationState( A );
		theCanvas.DrawActor( A, false );
		A.AmbientGlow = saveAmbient;
		A.bUnlit = bSaveUnlit;
		A.bHidden = bSaveHidden;
	}
	else
	{
		SoundVolume = 130;

		oldbMultiTextureOn=A.bMultiTextureOn;
		oldMultiTextureTwo=A.MultiTextureTwo;
		oldMultiTextureOneScaleGlow=A.MultiTextureOneScaleGlow;
		oldMultiTextureTwoScaleGlow=A.MultiTextureTwoScaleGlow;
		oldMultiTextureOneStyle=A.MultiTextureOneStyle;
		oldMultiTextureTwoStyle=A.MultiTextureTwoStyle;
		oldMultiTextureTwoFatness=A.MultiTextureTwoFatness;
		oldbMultiTextureEnvMap=A.bMultiTextureEnvMap;

		A.bMultiTextureOn = True;
		A.MultiTextureTwo = Texture'H_Analyze_Texture';
		A.MultiTextureOneScaleGlow = 0.0;
		A.MultiTextureTwoScaleGlow = 0.5;
		A.MultiTextureOneStyle = STY_Translucent;
		A.MultiTextureTwoStyle = STY_Translucent;
		A.MultiTextureTwoFatness = 128;
		A.bMultiTextureEnvMap = False;

		theCanvas.SetColor( 255, 255, 255 );

		bSaveUnlit = A.bUnlit;
		A.bUnlit = True;
		bSaveHidden = A.bHidden;
		saveAmbient = A.AmbientGlow;
		A.AmbientGlow = 255;

		C3DUpdateAnimationState( A );

		theCanvas.DrawActor( A, false );

		A.AmbientGlow = saveAmbient;
		A.bUnlit = bSaveUnlit;

		A.bMultiTextureOn=oldbMultiTextureOn;
		A.MultiTextureTwo=oldMultiTextureTwo;
		A.MultiTextureOneScaleGlow=oldMultiTextureOneScaleGlow;
		A.MultiTextureTwoScaleGlow=oldMultiTextureTwoScaleGlow;
		A.MultiTextureOneStyle=oldMultiTextureOneStyle;
		A.MultiTextureTwoStyle=oldMultiTextureTwoStyle;
		A.MultiTextureTwoFatness=oldMultiTextureTwoFatness;
		A.bMultiTextureEnvMap=oldbMultiTextureEnvMap;
		A.bHidden = bSaveHidden;
	}

	XP = H_Analyze_Text_XP;
	YP = H_Analyze_Text_YP;

	LastAnalyzedActor = A;

	theCanvas.Style = 3;

	DrawText( GetTriText(A,1), XP, YP, Big_Light, TextCountAnalyze, false, false, UpperRight );

	YP += H_Analyze_Text_Spacing * 2;

	if( A.IsA( 'DS9_Grigari' ) )
		DrawText( GetTriText(A,2), XP, YP, Big_Light, TextCountAnalyze, false, false, UpperRight );
	else
		DrawText( GetTriText(A,2), XP, YP, Big_Dark, TextCountAnalyze, false, false, UpperRight );

	YP += H_Analyze_Text_Spacing * 1.6;

	if( A.IsA( 'DS9_ForceField_Emitter' ) )	// hacked this in so force field frequency would be brighter
		DrawText( GetTriText(A,3), XP, YP, Big_Light, TextCountAnalyze, false, false, UpperRight );
	else
		DrawText( GetTriText(A,3), XP, YP, Big_Dark, TextCountAnalyze, false, false, UpperRight );

	if( theCanvas.ClipX < 480 )
		return true;

	YP += H_Analyze_Text_Spacing * 2;
	
	DrawText( GetTriText(A,4), XP, YP, Small_Dark, TextCountAnalyze, false, false, UpperRight );

	YP += H_Analyze_Text_Spacing;

	if( theCanvas.ClipX <= 512 ) YP += H_Analyze_Text_Spacing * 0.5;

	DrawText( GetTriText(A,5), XP, YP, Small_Dark, TextCountAnalyze, false, false, UpperRight );

	YP += H_Analyze_Text_Spacing;

	if( theCanvas.ClipX <= 512 ) YP += H_Analyze_Text_Spacing * 0.5;

	DrawText( GetTriText(A, 6), XP, YP, Small_Dark, TextCountAnalyze, false, false, UpperRight );

	return true;
}

/*****************************************************************************
  FUNCTION:     GetTriText
*****************************************************************************/
function String GetTriText( Actor A, int i )
{
	local string result;

	if( Decoration( A ) != None )
		result = Decoration( A ).GetTricorderText( i );
	else if( Inventory( A ) != None )
		result = Inventory( A ).GetTricorderText( i );
	else if( CTVE_TricorderInfo( A ) != None )
		result = CTVE_TricorderInfo( A ).GetTricorderText( i );
	else if( Pawn( A ) != None )
		result = Pawn( A ).GetTricorderText( i );

	if( result == GenericLifeFormName )
	if( Pawn( A ) != None && Pawn( A ).Health <= 0 )
		result = GenericCorpseName;

	return result;
}

/*****************************************************************************
  FUNCTION:     GetTriScanText
*****************************************************************************/
function String GetTriScanText( Actor A )
{
	local string result;

	if( Decoration( A ) != None )
		result = Decoration( A ).GetScanText();
	else if( Inventory( A ) != None )
		result = Inventory( A ).GetScanText();
	else if( CTVE_TricorderInfo( A ) != None )
		result = CTVE_TricorderInfo( A ).GetScanText();
	else if( Pawn( A ) != None )
		result = Pawn( A ).GetScanText();

	if( result == GenericLifeFormName )
	if( Pawn( A ) != None && Pawn( A ).Health <= 0 )
		result = GenericCorpseName;

	return result;
}

/*****************************************************************************
  FUNCTION:     DrawPawnFOV
*****************************************************************************/
function DrawPawnFOV( Actor A, float theFieldOfView, float theRange )
{	
	local float scale;
	local actor temp;
	if( theFOV == None )
	{
		temp = SpawnUsingString( "DS9.DS9_Hud_3D_FOV", Self,, A.Location,  );
		theFov = DS9_Hud_Tool( temp );
		if( theFov == None && temp != None )
		{
			temp.Destroy();
			return;
		}
	}

	theFOV.SetLocation( A.Location );

	theFOV.bHidden = False;

	theFOV.SetRotation( A.Rotation );

	theFOV.DrawScale = theRange / 10;

	theFOV.ScaleGlow = TricorderScaleGlow( theFOV.Location );

	theFOV.AnimFrame = theFieldOfView / 180.0;

	if( theFOV.AnimFrame > 1.0 )
		theFOV.AnimFrame = 1.0;

	if( A.IsA( 'Has_SecurityCameraLens' ) )
		theFov.UseBlue();
	else if( A.IsA( 'Ard_SecurityCameraLens' ) )
		theFov.UseBlue();
	else if( A.IsA( 'DS9_TurretGun' ) )
		theFov.UseRed();
	else
		theFov.UseYellow();

	C3DUpdateAnimationState( theFOV );

	if( theTricorder.TargetActor != A && theTricorder.HighLightActor != A )
		theFOV.ScaleGlow = 0.2;
	else
		theFOV.ScaleGlow = 1.0;

	theCanvas.DrawActor( theFOV, false );

	theFOV.bHidden = True;
	theFOV.DrawScale = 0;	// don't want to see it in info

	DrawRedDot( A );		// draw the center dot
}

/*****************************************************************************
  FUNCTION:     DrawRedDot
*****************************************************************************/
function DrawRedDot( Actor A )
{	
	local float scale;

	if( theRedDot == None )
		theRedDot = SpawnUsingString( "DS9.DS9_Hud_Tricorder_FOV", Self,, A.Location,  );

	theRedDot.SetLocation( A.Location );

	theRedDot.bHidden = False;

	theRedDot.SetRotation( A.Rotation );

	theRedDot.DrawScale = ScanRadius / 200.0;

	theRedDot.ScaleGlow = TricorderScaleGlow( theRedDot.Location );

	theCanvas.DrawActor( theRedDot, false );

	theRedDot.bHidden = True;
	theRedDot.DrawScale = 0;	// don't want to see it in info
}

/*****************************************************************************
  FUNCTION:     DrawObjective
*****************************************************************************/
function DrawObjective( Actor A, optional bool bMiniScale )
{	
	local float scale;

	local actor temp;
	if( A == None )
		return;

	if( marker == None )
	{
		temp = SpawnUsingString( "DS9.DS9_Hud_Tricorder_Marker", Self,, A.Location,  );
		marker = DS9_Hud_Tool( temp );
		if( marker == None && temp != None )
		{
			temp.Destroy();
			return;
		}
	}

	marker.SetLocation( A.Location );

	marker.bHidden = False;

	marker.SetRotation( A.Rotation );

	marker.ScaleGlow = TricorderScaleGlow( marker.Location );

	marker.DrawScale = ScanRadius / 100.0;

	if( bMiniScale )
		marker.DrawScale *= 0.1;

	theCanvas.DrawActor( marker, false );

	marker.bHidden = True;
	marker.DrawScale = 0;
}

/*****************************************************************************
  FUNCTION:     DrawDot
*****************************************************************************/
function DrawDot( Actor A )
{	
	if( theDot == None )
		theDot = SpawnUsingString( "DS9.DS9_Hud_Tricorder_Dot", Self,, A.Location,  );

	theDot.SetLocation( A.Location );

	theDot.bHidden = False;

	theDot.SetRotation( A.Rotation );

	theDot.DrawScale = ScanRadius / 100.0;

	theDot.ScaleGlow = TricorderScaleGlow( theDot.Location );

	if( A.IsA( 'DS9_ForceField_Emitter' ) )
		theDot.Skin = Texture'ForceField_Emitter_Dot';

	theCanvas.DrawActor( theDot, false );

	theDot.bHidden = True;
	theDot.DrawScale = 0;
}

/*****************************************************************************
  FUNCTION:     DrawScannedTricorderActor
*****************************************************************************/
function DrawScannedTricorderActor( Actor A )
{
	local float Opacity, XP, YP, ZInv;
	local int ScreenX, ScreenY;
	local float TextX, TextY, TXP, TYP;
	local float BlipOpacity;
	local float dist;
	local texture Blip;
	local vector groundMapVector;

	local mesh saveMesh;
	local EDrawType saveDrawType;

	local float theActorFov, theRange;

	if( A == None )
		return;

	if( A == Level.Player )
		return;

	if( A.bDeleteMe )
		return;

	if( GetTriText(A,1) == "" )
		return;

	if( Pawn( A ) != None )
		A.DisableShutdownForSomeTime( 1.0 ); // keep these pawns alive

	groundMapVector = A.Location;
	groundMapVector.Z = Level.Player.Location.Z - Level.Player.CollisionHeight;;

	if( ARD_SubSpaceMine_Abstract( A ) != None )
	{
		if( ARD_SubSpaceMine_Abstract( A ).bVisible )
			DrawDot( A );
		else
			DrawObjective( A, true );
		return;
	}

	if( A.IsA( 'DS9_Beacon' ) || DS9_PutBombHere( A ) != None || CTVE_TricorderInfo( A ) != None )
	{
		DrawObjective( A );
		return;
	}

	A.GetTricorderFOVData( theActorFov, theRange );

	if( theActorFov > 0 )
		DrawPawnFOV( A, theActorFov, theRange );
	else if( Pawn( A ) != None )
		DrawRedDot( A );
	else
		DrawDot( A );
}


/*****************************************************************************
  FUNCTION:     DrawScannedTricorderActorOverlay
*****************************************************************************/
function DrawScannedTricorderActorOverlay()
{	
	local actor A;
	local float Opacity, XP, YP, ZInv;
	local int ScreenX, ScreenY;
	local float TextX, TextY, TXP, TYP;
	local float BlipOpacity;
	local float dist;
	local texture Blip;
	local vector groundMapVector;
	local string scanT;

	if( theTricorder == None )
		return;

	A = theTricorder.TargetActor;

	if( A == None || A == Level )
		return;

	scanT = GetTriScanText( A );

	if( scanT == "" )
		return;

	if( theTricorder.bValidTarget == False )
		return;

	if( Ard_SubSpaceMine_Abstract( A ) != None )
		Ard_SubSpaceMine_Abstract( A ).Materialize();

	groundMapVector = A.Location;
	groundMapVector.Z = Level.Player.Location.Z - Level.Player.CollisionHeight;;

	theCanvas.GetScreenCoords( A.Location, ScreenX, ScreenY, ZInv );

	XP = float( ScreenX ) / theCanvas.ClipX;
	YP = float( ScreenY ) / theCanvas.ClipY;

	bScanning = True;

	if( LastScannedActor != A )
		TextCountTricorder = 0;
	LastScannedActor = A;

	Texture'H_Tri_Bracket'.SetHudData( XP - H_Blip_Offset_XP, YP- H_Blip_Offset_YP, H_Tri_Blip_Style, UpperRight );
	Texture'H_Tri_Bracket'.DrawOpaque( theCanvas, PhaseToOpacityMaxed( TricorderBracketPhase, H_Tri_Bracket_Fade_Time ) );	

	if( PhaseToOpacity( TricorderBracketPhase ) == 1.0 )
		PlaySound( TricorderTarget, SLOT_None, 0.7, , , , true );

	SetFont( ScaleFont( Small_Dark, theCanvas.ClipX ) );

	theCanvas.TextSize( scanT, TextX, TextY );
	TextX /= H_Default_Screen_Width;
	TextY /= H_Default_Screen_Height;

	TXP = XP - TextX / 2.0 - H_Blip_Offset_XP;
	TYP = YP - TextY - H_Blip_Offset_YP - 0.001;

	if( TYP < 0 )
		TYP = YP + TextY + H_Blip_Offset_YP + 0.001;
	if( TXP < 0.01 )
		TXP = 0.01;

	DrawText( scanT, TXP, TYP, Small_Dark, TextCountTricorder );
}

/*****************************************************************************
  FUNCTION:     DrawModulation
*****************************************************************************/
function DrawModulation()
{
	// we only draw this if weapon = phaser & Alt Fire button is down
	local DS9_Weapon phaser;
	local float percent;
	local float XP;
	local int num, decimal;
	local float deltaMod;
	local int shiftx, shifty;

	bShowingModulation = False;	// will set to true if no returns

	phaser = DS9_Weapon ( Level.Player.Weapon );

	if( phaser == None )
		return;

	if( phaser.IsA( 'DS9_Phaser' ) == false )
		return;

	if( bShowingWeaponMenu )
		return;

	if( HoldPhaserMod <= 0 && 
		PhaserModOpacity <= 0 && 
		Level.Player.bAltFire == 0 && 
		Level.Player.bModulationUp == 0 && 
		Level.Player.bModulationDown == 0 && 
		AutoChange == 0 )
	{
		PhaserModOpacity = 0;
		return;
	}

	if( PhaserModOpacity > 1 )
		PhaserModOpacity = 1;
	if( PhaserModOpacity < 0 )
		PhaserModOpacity = 0;

	if( theCanvas.ClipX == 640 )
		shifty = -1;

	SmoothOff();

	Texture'H_Mod_V'.Draw( theCanvas, shiftx, shifty );
	Texture'H_Mod_B'.DrawOpaque( theCanvas, PhaserModOpacity );

	SmoothOn();

	// draw the little bracket
	percent = ( phaser.ModulationFrequency - phaser.MinModulationFrequency ) /
		( phaser.MaxModulationFrequency - phaser.MinModulationFrequency );

	XP = H_Mod_Bar_Min_XP + ( H_Mod_Bar_Max_XP - H_Mod_Bar_Min_XP ) * percent;

	Texture'H_Mod_Bracket'.SetHudData( XP, H_Mod_Bar_YP, H_Mod_Bar_Style, LowerRight );
	Texture'H_Mod_Bracket'.DrawOpaque( theCanvas, PhaserModOpacity );

	// allow editing of modulation based on mouse or keyboard
	if( Level.Player.bAltFire != 0 )
	{
		deltaMod = Level.Player.SmoothMouseX / H_Modulation_Scrolling_Factor;
	}

	if( deltaMod > 0.5 )
		deltaMod *= 5;	// quadratic to improve
	if( deltaMod < -0.5 )
		deltaMod *= 5;	// quadratic to improve

	if( deltaMod > 0 && deltaMod < 0.05 )
		deltaMod = 0.05;
	if( deltaMod > -0.05 && deltaMod < 0 )
		deltaMod = -0.05;

	if( bExecuteModChange || holdModButtonTime > 0.5 )
	{
		if( Level.Player.bModulationUp > 0 || Level.Player.bModulationDown > 0 || saveABaseX != 0 || AutoChange != 0 )
			deltaMod = 0;

		if( Level.Player.bModulationUp > 0 || saveABaseX > 0 || AutoChange > 0 )
		{
			deltaMod += 1;
		}
		if( Level.Player.bModulationDown > 0 || saveABaseX < 0 || AutoChange < 0 )
		{
			deltaMod -= 1;
		}

		if( holdModButtonTime > 0.5 && ! bAutoModulating )
			deltaMod *= 4;

		if( bAutoModulating )
			deltaMod *= 2;

		bExecuteModChange = false;
	}

	if( bAutoModulating && theTricorder != None )
		phaser.ChangeModulationFrequency( deltaMod, theTricorder.DesiredModulation );
	else
		phaser.ChangeModulationFrequency( deltaMod );

	// draw the modulation text - reduce decimal to a single digit
	num = phaser.ModulationFrequency / 10;
	decimal = phaser.ModulationFrequency - num * 10;

	if( theCanvas.ClipX > 400 )
	DrawText( "MOD:", H_Mod_Text_XP, H_Mod_Text_YP, Big_Light, 255, false, false, LowerRight );

	if( num >= 10 )
		DrawNumber( num, H_Mod_Num_Text_XP, H_Mod_Text_YP, Justify_Left, Big_Light, LowerRight );
	else
		DrawNumber( num, H_Mod_Num_Text_XP + H_Font_Number_Width, H_Mod_Text_YP, Justify_Left, Big_Light, LowerRight );

	if( theCanvas.ClipX > 400 )	
		DrawText( ".", H_Mod_Decimal_Text_XP, H_Mod_Text_YP, Big_Light, 255, false, false, LowerRight );

	DrawNumber( decimal, H_Mod_Fraction_Text_XP, H_Mod_Text_YP, Justify_Left, Big_Light, LowerRight );

	bShowingModulation = True;

	if( bAutoModulating || HoldPhaserMod > 0 )
		DrawModString( AutoModString, 0.85, 0.8, LowerRight );
	else
		HoldPhaserMod = 0; // cut it off right away if stopped for any reason
}

/*****************************************************************************
  FUNCTION:     DrawInventory
*****************************************************************************/
function DrawInventory()
{
	local Inventory Inv[5], Scan, I;	// we need to scan and find the 2 previous items to selected
	local int count, slot;
	local bool bDraw;

	bDraw = true;

	if( Level.Player.Health <= 0 ||
		Level.Player.SelectedItem == None ||
		Level.Player.Inventory == None
	)
	{
		LastSelectedItem = None;
		bDraw = false;						// inventory is closed	
	}

	if( InventoryTime <= 0 )
	{
		// Level.Player.SelectedItem = None;
		bDraw = false;						// inventory is closed
	}

	if( !bDraw )
	{
		InventoryTime = 0;

		if( bDrewInventory )
			SetFlick( Texture'H_Inv_B_Close', Play_Once );
//		SmoothOff();
		if( FlickPlaying( Texture'H_Inv_B_Close' ) )
			Texture'H_Inv_B_Close'.Draw( theCanvas );
//		SmoothOn();
		bDrewInventory = False;

		
		// draw the single item which is always there
		// NOTE - This feature removed since inventory is not always selectable
		/*
		I = Level.Player.SelectedItem;
		if( I != None )
		{
			DrawInventoryItem( I, 2 );

			// draw number for current selected item
			if( PickUp( I ) != None && PickUp( I ).bCanHaveMultipleCopies )
				DrawNumber( PickUp( I ).NumCopies + 1, H_Inv_Num_Text_XP, H_Inv_Num_Text_YP, Justify_Center, Numbers );
		}
		*/

		return;
	}

	if( LastSelectedItem != Level.Player.SelectedItem )
	{
		PlaySound( SelectBlip1, Slot_None, 0.6, , , , true );

		InventoryTime = InventoryDisplayTime;
		if( Level.Player.SelectedItem.Inventory == LastSelectedItem )
			InventoryMenuScroll = 1;
		else
			InventoryMenuScroll = -1;
	}

	if( !bDrewInventory )
		SetFlick( Texture'H_Inv_B_Open', Play_Once );

	// draw the hud base elements
//	SmoothOff();
	Texture'H_Inv_V'.Draw( theCanvas );
	Texture'H_Inv_B_Open'.Draw( theCanvas );
//	SmoothOn();

	DrawHudString( HudInventoryString, 0.36375, 0.97833333, LowerLeft );


	// draw the bracket
	Texture'H_Inv_Bracket'.DrawOpaque( theCanvas, PhaseToOpacity( InventoryBracketPhase ) );

	// scan through the list starting at Level.Player.SelectedItem which occupies the 2 slot
	// reject/skip items which are not inventory selectable
	// stop when we find ourself back at Level.Player.Inventory
	// loop back to Level.Player.Inventory when necessary

	Scan = Level.Player.SelectedItem;
	slot = 2;
	Inv[slot] = Scan;

	while( count < 1000 )	// this is a check to make sure we don't have an error = infinite loop
	{
		Scan = Scan.Inventory;

		if( Scan == None )	// we are at the end of the list
			Scan = Level.Player.Inventory;

		if( Scan == Level.Player.SelectedItem )
			break;			// we have concluded search through list

		if( Scan.bDisplayableInv )
		{
			++slot;

			if( slot > 4 )
				slot = 0;

			if( slot == 0 || slot == 1 ) // handle these special since we don't know where list ends yet
			{
				if( Inv[ 1 ] != None )
					Inv[0] = Inv[1];
				Inv[1] = Scan;
				--slot; // keep it here as we continue scanning
			}
			else
				Inv[slot] = Scan;	// set this item
		}

		++ count;
	}

	// now we want the list centered about slot 2
	if( Inv[1] == None && Inv[4] != None )
	{
		Inv[1] = Inv[4];
		Inv[4] = None;
	}

	if( Inv[1] == None )
		InventoryMenuScroll = 0; // if list is too short for clean scrolling cancel it

	for( slot = 0; slot < H_Inv_Num_Icons; ++slot )
	{
		// if scrolling don't draw pieces sticking out ends
		if( InventoryMenuScroll == 1 )
		{
			if( (slot == 1 && Inv[0] == None) || slot == 0 )
			{}
			else
				DrawInventoryItem( Inv[ slot ], slot );
		}
		else if( InventoryMenuScroll == -1 )
		{
			if( (slot == 3 && Inv[4] == None) || slot == 4 )
			{}
			else
				DrawInventoryItem( Inv[ slot ], slot );
		}
		else
			DrawInventoryItem( Inv[ slot ], slot );
	}

	if( LastSelectedItem != Level.Player.SelectedItem )
	{
		InventoryBracketPhase = InitPhase( InventoryBracketPhase );
		LastSelectedItem = Level.Player.SelectedItem;
	}

	// draw number for current selected item
	if( PickUp( Inv[2] ) != None )
	if( PickUp( Inv[2] ).bCanHaveMultipleCopies )
		DrawNumber( PickUp( Inv[2] ).NumCopies+1, H_Inv_Num_Text_XP, H_Inv_Num_Text_YP, Justify_Center, Numbers );

	// update the scroll
	InventoryMenuScroll = 0;

	bDrewInventory = True;
}


/*****************************************************************************
  FUNCTION:     WeaponCoversHud
*****************************************************************************/
function bool WeaponCoversHud()
{
	local CTV_Weapon wep;

	wep = CTV_Weapon( Level.Player.Weapon );
	if( wep != None && wep.bCoversHud )
		return true;

	return false;
}

/*****************************************************************************
  FUNCTION:     DrawCredits
*****************************************************************************/
function DrawCredits()
{
	local DS9_Credit credit;
	local float yp;

	if( credits == None )
		return;

	if( credits.bFinalCredits )
		yp = credits.topYp; // keep it capped so that we avoid the jiggles
	else
		yp = 0;

	foreach AllActors( class'DS9_Credit', credit )
	{
		if( credits.bFinalCredits )
		{
			switch( credit.type )
			{
				case 1: // title
					DrawCinemaText( credit.theName, credit.xp, yp, credit.opacity, Big_Light, credit.justify, , credit.yp );
					break;
				case 2: // name
					DrawCinemaText( credit.theName, credit.xp, yp, credit.opacity, Big_Light, credit.justify, credit.logo, credit.yp );
					break;
				case 3: // heading
					DrawCinemaText( credit.theName, credit.xp, yp, credit.opacity, Large_Dark, credit.justify, , credit.yp );
					break;
				case 4: // thanks
					DrawCinemaText( credit.theName, credit.xp, yp, credit.opacity, Big_Light, credit.justify,,  credit.yp );
					break;
			}
		}
		else
		{
			switch( credit.type )
			{
				case 1: // title
					DrawCinemaText( credit.theName, credit.xp, credit.yp + yp, credit.opacity, Big_Light, credit.justify );
					break;
				case 2: // name
					DrawCinemaText( credit.theName, credit.xp, credit.yp + yp, credit.opacity, Big_Gold1, credit.justify );
					break;
				case 3: // heading
					DrawCinemaText( credit.theName, credit.xp, credit.yp + yp, credit.opacity, Large_Dark, credit.justify );
					break;
				case 4: // thanks
					DrawCinemaText( credit.theName, credit.xp, credit.yp + yp, credit.opacity, Med_Gold1, credit.justify );
					break;
			}
		}
	}
}

/*****************************************************************************
  FUNCTION:     DrawHud
*****************************************************************************/
function DrawHud()
{
	RenderLetterBox();

	if( bShowHud && !bLetterBox && ! Level.Player.bShowMenu && Level.Player.Camera.Target == None )
	{
		if( Level.bNoActionLevel == false )
		{
			if( ! bHudWasDrawn )
				UpdateSupplies();

			HandleTelexSound();
			GetTricorderPtr();
			DrawWeaponStats();
			DrawWeaponMenu();
			DrawMedical();
			DrawShield();
			DrawSupply1();
			DrawSupply2();
		}

		if( ! WeaponCoversHud() )
		{
			DrawInventory();
			DrawReport();
			DrawCommunication();

			if( Level.bNoActionLevel == false )
			{
				DrawModulation();
				DrawTricorder();
			}
		}
		else
			ClearAllHudFlicks(); // set the flicks to play stop so they won't start up again when the rifle closes up

		bHudWasDrawn = True;
	}

	DrawSubtitle();	
	DrawSpecialText();
	DrawCredits();
	RenderFadingLoad();
}

/*****************************************************************************
  FUNCTION:     ClearAllHudFlicks
*****************************************************************************/
function ClearAllHudFlicks()
{
	// only have to clear the ones that are used to measure time
	SetFlick( Texture'H_Inv_B_Close',	Play_Stop_Immediate );
	SetFlick( Texture'H_Com_Close_B01', Play_Stop_Immediate );
	SetFlick( Texture'H_Tri_B_Close',	Play_Stop_Immediate );
}

/*****************************************************************************
  FUNCTION:     HandleTelexSound
*****************************************************************************/
function HandleTelexSound()
{
	if( Level.Pauser != "" )
		return;

	if( bTelexSound )
		PlaySound( Telex, Slot_None, 0.3, , , , true );

	bTelexSound = False;
}

/*****************************************************************************
  FUNCTION:     HandleMapTelexSound
*****************************************************************************/
function HandleMapTelexSound()
{
	if( bTelexSound )
		PlaySound( Telex, Slot_None, 0.2, , , , true );

	bTelexSound = False;
}

/*****************************************************************************
  FUNCTION:     SaveCanvas
*****************************************************************************/
function SaveCanvas()
{
	OldFOV = Level.Player.FOVAngle;
	OldScreenWidth = theCanvas.ClipX;
	OldScreenHeight = theCanvas.ClipY;
}

/*****************************************************************************
  FUNCTION:     ResetCanvas
*****************************************************************************/
function ResetCanvas()
{
	// this is a temp hack to test for resetting the canvas properly
	theCanvas.Reset();
	theCanvas.SetRenderFrame( 0, 0, OldScreenWidth, OldScreenHeight, Location, Rotation, OldFOV, true );
}

/*****************************************************************************
  FUNCTION:     PostRender
*****************************************************************************/
simulated function PostRender( canvas Canvas )
{
	if( Level.LevelAction != LEVACT_None )
		return;

	UpdateLocation();

	HudSetUp( Canvas );			// save canvas ptr and set up basics
	
	SaveCanvas();
	

	DrawHud();					// draw all hud elements
	DrawPopUpObjectives();		// if holding pop up key
	DrawMenu();					// if we are showing the menu, draw it
	DrawInfoPad();				// if we are showing the info pad, draw it
	DrawConfirmation();			// if relevent	
	ResetCanvas();

	if( ! Level.Player.bShowMenu )
		RenderWeaponOverlay();		// draw sniper rifle, etc

	Super.PostRender( Canvas );	// draws things like debugger info
}

/*****************************************************************************
  FUNCTION:     DrawBars
*****************************************************************************/
function DrawBars( Texture barTex, float XP, float YP, float level, float max, byte just )
{
	local int bar;

	level /= max;

	if( level < 0 )
		return;
	if( level > 1.0 )
		level = 1.0;

	while( level > 0 )
	{
		level -= H_Meter_Num / 100.0;
		barTex.SetHudData( XP, YP - bar * H_Meter_Spacing, H_Meter_Style, just );
		barTex.Draw( theCanvas );
		++bar;
	}
}

/*****************************************************************************
  FUNCTION:     CycleHud2
*****************************************************************************/
function ToggleHud()
{
	bShowHud = !bShowHud;
}

/*****************************************************************************
  FUNCTION:     HUDSetUp
*****************************************************************************/
simulated function HUDSetup( canvas Canvas )
{
	theCanvas = Canvas;

	Canvas.Reset();
	Canvas.SpaceX = 0;
	SmoothOn(); 
	Canvas.SetColor( 255, 255, 255 );
}

/*****************************************************************************
  FUNCTION      GetScreenPosition
*****************************************************************************/
function GetScreenPosition( float XP, float YP, out float theX, out float theY, byte just )
{
	local float dx, dy;
	local float theScale;

	switch( just )
	{
		case Center:
			theScale = Scale();
			dx = ( H_Default_Half_Screen_Width  - XP * H_Default_Screen_Width  ) * -1;
			dy = ( H_Default_Half_Screen_Height - YP * H_Default_Screen_Height ) * -1;
			theX = dx * theScale + theCanvas.ClipX / 2;
			theY = dy * theScale + theCanvas.ClipY / 2;
			break;
		case LowerLeft:
			theScale = Scale();
			dx = XP * H_Default_Screen_Width;
			dy = H_Default_Screen_Height - YP * H_Default_Screen_Height;
			theX = dx * theScale;
			theY = theCanvas.ClipY - dy * theScale;
			break;
		case LowerRight:
			theScale = Scale();
			dx = H_Default_Screen_Width  - XP * H_Default_Screen_Width;
			dy = H_Default_Screen_Height - YP * H_Default_Screen_Height;
			theX = theCanvas.ClipX - dx * theScale;
			theY = theCanvas.ClipY - dy * theScale;
			break;
		case UpperLeft:	// same as default - included here for completeness
			theScale = Scale();
			dx = XP * H_Default_Screen_Width;
			dy = YP * H_Default_Screen_Height;
			theX = dx * theScale;
			theY = dy * theScale;
			break;
		case UpperRight:
			theScale = Scale();
			dx = H_Default_Screen_Width  - XP * H_Default_Screen_Width;
			dy = YP * H_Default_Screen_Height;
			theX = theCanvas.ClipX - dx * theScale;
			theY = dy * theScale;
			break;
		case Top:
			theScale = Scale();
			dx = ( H_Default_Half_Screen_Width  - XP * H_Default_Screen_Width  ) * -1;
			dy = YP * H_Default_Screen_Height;
			theX = dx * theScale + theCanvas.ClipX / 2;
			theY = dy * theScale;
			break;
		case Bottom:
			theScale = Scale();
			dx = ( H_Default_Half_Screen_Width  - XP * H_Default_Screen_Width  ) * -1;
			dy = H_Default_Screen_Height - YP * H_Default_Screen_Height;
			theX = dx * theScale + theCanvas.ClipX / 2;
			theY = theCanvas.ClipY - dy * theScale;
			break;
		default:
			theX = theCanvas.ClipX * XP;
			theY = theCanvas.ClipY * YP;
			break;
	}
}

/*****************************************************************************
  FUNCTION      DrawText
*****************************************************************************/
function DrawText( string theText, float XP, float YP, EHudFont theFont, int count, optional bool bNoScale, optional bool bCenterHorizontal, optional byte just  )
{
	local int i;
	local string renderText;
	local string text;
	local float TextX, TextY;
	local float theX, theY;	
	
	text = Caps( theText );

	if( !bNoScale )
		theFont = ScaleFont( theFont, theCanvas.ClipX );

	SetFont( theFont );

	// we test if we render the entire string, any string less than count in length must cause telex snd
	if( Len( text ) > count )
		bTelexSound = True;	// blip for each character drawn

	renderText = Left( text, count );

	GetScreenPosition( XP, YP, theX, theY, just );

	if( bCenterHorizontal )
	{
		theCanvas.TextSize( renderText, TextX, TextY );
		TextY -= FontExtraY( theFont );
		if( theCanvas.ClipX > H_Default_Screen_Width )
			TextY *= Scale();
		theY -= TextY / 2.0;
	}

	theCanvas.SetPos( theX, theY );

	if( theCanvas.ClipX < H_Default_Screen_Width )
		theCanvas.DrawScaledText( renderText, 1.0 );
	else
		theCanvas.DrawScaledText( renderText, Scale() );
}

/*****************************************************************************
  FUNCTION      LogDrawText
*****************************************************************************/
function int LogDrawText( string theText, float XP, float YP, EHudFont theFont  )
{
	local int i;
	local string renderText;
	local float TextX, TextY;
	local float theX, theY, dx, dy;	
	local float theScale;
	local int lines;
	
	renderText = Caps( theText );
	
	theFont = ScaleFont( theFont, saveClipX );

	theScale = saveClipX / H_Default_Screen_Width;

	dx = ( H_Default_Half_Screen_Width  - XP * H_Default_Screen_Width  ) * -1;
	dy = ( H_Default_Half_Screen_Height - YP * H_Default_Screen_Height ) * -1;
	theX = dx * theScale + saveClipX / 2;
	theY = dy * theScale + saveClipY / 2;

	SetFont( theFont );

	theCanvas.TextSize( renderText, TextX, TextY );
	if( theCanvas.ClipX > H_Default_Screen_Width )
		TextX *= theScale;

	theCanvas.SetPos( theX, theY );

	// estimate the number of lines
	if( TextX  > theCanvas.ClipX  - theX )
		lines = TextX / ( theCanvas.ClipX - theX ) + 1;
	else
		lines = 1;

	if( saveClipX < H_Default_Screen_Width )
		theCanvas.DrawScaledText( renderText, 1.0 );
	else
		theCanvas.DrawScaledText( renderText, theScale );

	return lines;
}

/*****************************************************************************
  FUNCTION      MapDrawText
*****************************************************************************/
function MapDrawText( string theText, float XP, float YP, int count, EHudFont theFont, optional bool bLeftSide )
{
	local string renderText;
	local string text;
	local float TextX, TextY;
	local float theX, theY, dx, dy, theScale;	

	text = Caps( theText );
	theFont = ScaleFont( theFont, saveClipX );
	SetFont( theFont );

	theScale = saveClipX / H_Default_Screen_Width;

	// we test if we render the entire string, any string less than count in length must cause telex snd
	if( Len( text ) > count )
		bTelexSound = True;	// blip for each character drawn

	renderText = Left( text, count );

	theCanvas.TextSize( renderText, TextX, TextY );
	TextY -= FontExtraY( theFont );
	if( theCanvas.ClipX > H_Default_Screen_Width )
	{
		TextX *= theScale;
		TextY *= theScale;
	}

	XP *= theScale;
	YP *= theScale;

	YP -= TextY / 2.0;

	if( bLeftSide )
		XP -= TextX;

	theCanvas.SetPos( XP, YP );

	if( saveClipX < H_Default_Screen_Width )
		theCanvas.DrawScaledText( renderText, 1.0 );
	else
		theCanvas.DrawScaledText( renderText, theScale );
}

/*****************************************************************************
  FUNCTION      DrawNumber
*****************************************************************************/
function DrawNumber( int theNumber, float XP, float YP, ENumJustify justify, EHudFont theFont, optional byte just )
{
	local float n;
	local float offset;
	local float Width, Height;
	local String theNumberText;
	local float theX, theY;	

	if( theFont != Numbers )
		theFont = ScaleFont( theFont, theCanvas.ClipX );
	else if( theCanvas.ClipX < 640 )
	{
		theFont = ResizeFont( theFont );
		if( theCanvas.ClipX < 400 )
			theFont = ResizeFont( theFont );	
	}

	SetFont( theFont );	

	theNumberText = "" $ theNumber;

	theCanvas.TextSize( theNumberText, Width, Height );

	if( theCanvas.ClipX < H_Default_Screen_Width )
		offset = Width;
	else
		offset = Width * Scale();

	if( justify == Justify_Center )
	{
		offset -= H_Font_Number_Extra_Width; // trim it down for precision centering
		offset /= 2.0;
	}

	if( justify == Justify_Left )
		offset = 0;

	GetScreenPosition( XP, YP, theX, theY, just );

	theCanvas.SetPos( theX - offset, theY );

	theCanvas.Style = 3; // style

	if( theCanvas.ClipX < H_Default_Screen_Width )
		theCanvas.DrawScaledText( theNumberText, 1.0 );
	else
		theCanvas.DrawScaledText( theNumberText, Scale() );
}

/*****************************************************************************
  FUNCTION      SetFont
*****************************************************************************/
function SetFont( EHudFont theFont )
{
	switch( theFont )
	{
		case Large_Dark:
			theCanvas.Font = theCanvas.Hud_Font_Large_Dark_Blue;
			break;	
		case Tiny_Modulated:
			theCanvas.Font = theCanvas.Hud_Font_Tiny_Modulated;
			break;
		case Small_Modulated:
			theCanvas.Font = theCanvas.Hud_Font_Small_Modulated;
			break;
		case Med_Modulated:
			theCanvas.Font = theCanvas.Hud_Font_Med_Modulated;
			break;
		case Big_Light:
			theCanvas.Font = theCanvas.Hud_Font_Med_Light_Blue;
			break;
		case Big_Dark:
			theCanvas.Font = theCanvas.Hud_Font_Med_Dark_Blue;
			break;
		case Small_Light:
			theCanvas.Font = theCanvas.Hud_Font_Small_Light_Blue;
			break;
		case Small_Dark:
			theCanvas.Font = theCanvas.Hud_Font_Small_Dark_Blue;
			break;
		case Tiny_Light:
			theCanvas.Font = theCanvas.Hud_Font_Tiny_Light_Blue;
			break;
		case Tiny_Dark:
			theCanvas.Font = theCanvas.Hud_Font_Tiny_Dark_Blue;
			break;
		case Numbers:
			theCanvas.Font = theCanvas.Hud_Font_Numbers;
			break;
		case Numbers_Tiny:
			theCanvas.Font = theCanvas.Hud_Font_Numbers_Tiny;
			break;
		case Tiny_Orange1:
			theCanvas.Font = theCanvas.Hud_Font_Tiny_Orange1;
			break;
		case Tiny_Orange2:
			theCanvas.Font = theCanvas.Hud_Font_Tiny_Orange2;
			break;
		case Tiny_Gold1:
			theCanvas.Font = theCanvas.Hud_Font_Tiny_Gold1;
			break;
		case Tiny_Gold2:
			theCanvas.Font = theCanvas.Hud_Font_Tiny_Gold2;
			break;
		case Tiny_Purple1:
			theCanvas.Font = theCanvas.Hud_Font_Tiny_Purple1;
			break;
		case Tiny_Purple2:
			theCanvas.Font = theCanvas.Hud_Font_Tiny_Purple2;
			break;
		case Small_Orange1:
			theCanvas.Font = theCanvas.Hud_Font_Small_Orange1;
			break;
		case Small_Orange2:
			theCanvas.Font = theCanvas.Hud_Font_Small_Orange2;
			break;
		case Small_Gold1:
			theCanvas.Font = theCanvas.Hud_Font_Small_Gold1;
			break;
		case Small_Gold2:
			theCanvas.Font = theCanvas.Hud_Font_Small_Gold2;
			break;
		case Small_Purple1:
			theCanvas.Font = theCanvas.Hud_Font_Small_Purple1;
			break;
		case Small_Purple2:
			theCanvas.Font = theCanvas.Hud_Font_Small_Purple2;
			break;
		case Med_Orange1:
			theCanvas.Font = theCanvas.Hud_Font_Med_Orange1;
			break;
		case Med_Orange2:
			theCanvas.Font = theCanvas.Hud_Font_Med_Orange2;
			break;
		case Med_Gold1:
			theCanvas.Font = theCanvas.Hud_Font_Med_Gold1;
			break;
		case Med_Gold2:
			theCanvas.Font = theCanvas.Hud_Font_Med_Gold2;
			break;
		case Med_Purple1:
			theCanvas.Font = theCanvas.Hud_Font_Med_Purple1;
			break;
		case Med_Purple2:
			theCanvas.Font = theCanvas.Hud_Font_Med_Purple2;
			break;
		case Big_Orange1:
			theCanvas.Font = theCanvas.Hud_Font_Large_Orange1;
			break;
		case Big_Orange2:
			theCanvas.Font = theCanvas.Hud_Font_Large_Orange2;
			break;
		case Big_Gold1:
			theCanvas.Font = theCanvas.Hud_Font_Large_Gold1;
			break;
		case Big_Gold2:
			theCanvas.Font = theCanvas.Hud_Font_Large_Gold2;
			break;
		case Big_Purple1:
			theCanvas.Font = theCanvas.Hud_Font_Large_Purple1;
			break;
		case Big_Purple2:
			theCanvas.Font = theCanvas.Hud_Font_Large_Purple2;
			break;
	}
}

/*****************************************************************************
  FUNCTION      UpsizeFont
*****************************************************************************/
function EHudFont UpsizeFont( EHudFont theFont )
{
	switch( theFont )
	{
		case Large_Dark:		// this is actually a light font now - just swapped the pcx without changing any variable names
			return Large_Dark;
			break;
		case Tiny_Modulated:
			return Tiny_Modulated;
			break;
		case Small_Modulated:
			return Med_Modulated;
			break;
		case Med_Modulated:
			return Med_Modulated;
			break;
		case Big_Light:
			return Big_Light;
			break;
		case Big_Dark:
			return Big_Dark;
			break;
		case Small_Light:
			return Big_Light;
			break;
		case Small_Dark: 
			return Big_Dark;
			break;
		case Tiny_Light:
			return Small_Light;
			break;
		case Tiny_Dark:
			return Small_Dark;
			break;
		case Numbers:
			return Numbers;
			break;
		case Numbers_Tiny:
			return Numbers;
			break;
		case Tiny_Orange1:
			return Small_Orange1;
			break;
		case Tiny_Orange2:
			return Small_Orange2;
			break;
		case Tiny_Gold1:
			return Small_Gold1;
			break;
		case Tiny_Gold2:
			return Small_Gold2;
			break;
		case Tiny_Purple1:
			return Small_Purple1;
			break;
		case Tiny_Purple2:
			return Small_Purple2;
			break;
		case Small_Orange1:
			return Tiny_Orange1;
			break;
		case Small_Orange2:
			return Med_Orange2;
			break;
		case Small_Gold1:
			return Med_Gold1;
			break;
		case Small_Gold2:
			return Med_Gold2;
			break;
		case Small_Purple1:
			return Med_Purple1;
			break;
		case Small_Purple2:
			return Med_Purple2;
			break;
		case Med_Orange1:
			return Big_Orange1;
			break;
		case Med_Orange2:
			return Big_Orange2;
			break;
		case Med_Gold1:
			return Big_Gold1;
			break;
		case Med_Gold2:
			return Big_Gold2;
			break;
		case Med_Purple1:
			return Big_Purple1;
			break;
		case Med_Purple2:
			return Big_Purple2;
			break;
		case Big_Orange1:
			return Big_Orange1;
			break;
		case Big_Orange2:
			return Big_Orange2;
			break;
		case Big_Gold1:
			return Big_Gold1;
			break;
		case Big_Gold2:
			return Big_Gold2;
			break;
		case Big_Purple1:
			return Big_Purple1;
			break;
		case Big_Purple2:
			return Big_Purple2;
			break;
	}

	return theFont;
}

/*****************************************************************************
  FUNCTION      ResizeFont
*****************************************************************************/
function EHudFont ResizeFont( EHudFont theFont )
{
	switch( theFont )
	{
		case Large_Dark:		// this is actually a light font now - just swapped the pcx without changing any variable names
			return Big_Light;
			break;
		case Tiny_Modulated:
			return Tiny_Modulated;
			break;
		case Small_Modulated:
			return Tiny_Modulated;
			break;
		case Med_Modulated:
			return Small_Modulated;
			break;
		case Big_Light:
			return Small_Light;
			break;
		case Big_Dark:
			return Small_Dark;
			break;
		case Small_Light:
			return Tiny_Light;
			break;
		case Small_Dark: 
			return Tiny_Dark;
			break;
		case Tiny_Light:
			return Tiny_Light;
			break;
		case Tiny_Dark:
			return Tiny_Dark;
			break;
		case Numbers:
			return Numbers_Tiny;
			break;
		case Numbers_Tiny:
			return Numbers_Tiny;
			break;
		case Tiny_Orange1:
			return Tiny_Orange1;
			break;
		case Tiny_Orange2:
			return Tiny_Orange2;
			break;
		case Tiny_Gold1:
			return Tiny_Gold1;
			break;
		case Tiny_Gold2:
			return Tiny_Gold2;
			break;
		case Tiny_Purple1:
			return Tiny_Purple1;
			break;
		case Tiny_Purple2:
			return Tiny_Purple2;
			break;
		case Small_Orange1:
			return Tiny_Orange1;
			break;
		case Small_Orange2:
			return Tiny_Orange2;
			break;
		case Small_Gold1:
			return Tiny_Gold1;
			break;
		case Small_Gold2:
			return Tiny_Gold2;
			break;
		case Small_Purple1:
			return Tiny_Purple1;
			break;
		case Small_Purple2:
			return Tiny_Purple2;
			break;
		case Med_Orange1:
			return Small_Orange1;
			break;
		case Med_Orange2:
			return Small_Orange2;
			break;
		case Med_Gold1:
			return Small_Gold1;
			break;
		case Med_Gold2:
			return Small_Gold2;
			break;
		case Med_Purple1:
			return Small_Purple1;
			break;
		case Med_Purple2:
			return Small_Purple2;
			break;
		case Big_Orange1:
			return Med_Orange1;
			break;
		case Big_Orange2:
			return Med_Orange2;
			break;
		case Big_Gold1:
			return Med_Gold1;
			break;
		case Big_Gold2:
			return Med_Gold2;
			break;
		case Big_Purple1:
			return Med_Purple1;
			break;
		case Big_Purple2:
			return Med_Purple2;
			break;
	}

	return theFont;
}


/*****************************************************************************
  FUNCTION      FontExtraY
*****************************************************************************/
function int FontExtraY( EHudFont theFont )
{
	switch( theFont )
	{
		case Big_Light:
			return 0;
			break;
		case Big_Dark:
			return 0;
			break;
		case Small_Light:
			return 0;
			break;
		case Small_Dark:
			return 0;
			break;
		case Tiny_Light:
			return 0;
			break;
		case Tiny_Dark:
			return 0;
			break;
		case Numbers:
			return 0;
			break;
		case Numbers_Tiny:
			return 0;
			break;
		case Tiny_Orange1:
			return 2;
			break;
		case Tiny_Orange2:
			return 2;
			break;
		case Tiny_Gold1:
			return 2;
			break;
		case Tiny_Gold2:
			return 2;
			break;
		case Tiny_Purple1:
			return 2;
			break;
		case Tiny_Purple2:
			return 2;
			break;
		case Small_Orange1:
			return 2;
			break;
		case Small_Orange2:
			return 2;
			break;
		case Small_Gold1:
			return 2;
			break;
		case Small_Gold2:
			return 2;
			break;
		case Small_Purple1:
			return 2;
			break;
		case Small_Purple2:
			return 2;
			break;
		case Med_Orange1:
			return 2;
			break;
		case Med_Orange2:
			return 2;
			break;
		case Med_Gold1:
			return 2;
			break;
		case Med_Gold2:
			return 2;
			break;
		case Med_Purple1:
			return 2;
			break;
		case Med_Purple2:
			return 2;
			break;
		case Big_Orange1:
			return 3;
			break;
		case Big_Orange2:
			return 3;
			break;
		case Big_Gold1:
			return 3;
			break;
		case Big_Gold2:
			return 3;
			break;
		case Big_Purple1:
			return 3;
			break;
		case Big_Purple2:
			return 3;
			break;
	}
}

/*****************************************************************************
  FUNCTION      Scale
  DESCRIPTION:
  REVISIONS:    99-09-13 Michel  -started-
*****************************************************************************/
function float Scale()
{
	return ( theCanvas.ClipX / H_Default_Screen_Width );
}

/*****************************************************************************
  FUNCTION      UpdatePhase
*****************************************************************************/
function float UpdatePhase( float current, float max, float deltaTime, bool loop )
{
	if( current == 0.0 )
	{
		if( loop )
			return 0.00001;
		return current;
	}

	current += deltaTime;

	if( current > max )
	{
		if( loop )
			return 0.000001;
		else
			return 0.0;
	}

	return current;
}

/*****************************************************************************
  FUNCTION      InitPhase
*****************************************************************************/
function float InitPhase( float current )
{
	if( current != 0.0 )
		return current;

	return 0.00001; // just above 0 so it begins cycling
}

/*****************************************************************************
  FUNCTION      GetTricorderPtr
*****************************************************************************/
function GetTricorderPtr()
{
	local Inventory Inv;
	
	if( theTricorder != None )
		return;
	
	Inv = Level.Player.Inventory;

	while( Inv != None )
	{
		if( Inv.IsA( 'DS9_TricorderAbstract' ) )
		{
			theTricorder = DS9_TricorderAbstract( Inv );
			ScanRadius = theTricorder.ScanRadius;	// copy it
			break;
		}
		Inv = Inv.Inventory;
	}
}

/*****************************************************************************
  FUNCTION      GetArmorBeltPtr
*****************************************************************************/
function GetArmorBeltPtr()
{
	local Inventory Inv;
	
	Inv = Level.Player.Inventory;

	while( Inv != None )
	{
		if( Inv.IsA( 'DS9_ArmorBelt' ) )
		{
			ArmorBeltPtr = CTVE_Inventory( Inv );
			break;
		}
		Inv = Inv.Inventory;
	}

	if( ArmorBeltPtr != None )
		lastShield = ArmorBeltPtr.Charge;
}

/*****************************************************************************
  FUNCTION      HudText
*****************************************************************************/
function HudText( string message, optional float time, optional name Speaker, optional Actor speakerPtr )
{
	local string SpeakerString;

	local bool bCinematic;

	if( bLetterBox ) // letter box might not get set until after this is queued
		bCinematic = true;

	if( Level.Player.bShowMenu || bShowConfirmation )
		return;

	if( bCinematic && ! bDisplaySubtitles )
		return;
	if( ! bCinematic && ! bDisplayDialog )
		return;

	if( level.CurrentLineType == 'EVT' )
		return; // block it

	if( ! bCinematic )
	{
		bSubtitleMode = false;

		if( time == 0.0 )
			DialogTime = 15;	// infinite but just in case some bugs - make it go away eventually
		else
			DialogTime = time + 0.5; // dialog engine passes exact times so we need a buffer to prevent a between conversation flicker
	}
	else
	{
		bSubtitleMode = true;

		if( time == 0.0 )
			SubtitleTime = 15;	// infinite but just in case some bugs - make it go away eventually
		else
			SubtitleTime = time + 0.5; // dialog engine passes exact times so we need a buffer to prevent a between conversation flicker
	}

	if( message == "" )
		return;

	if( meshActor == None )
		return;

	meshActor.NotifyWillDraw();

	if( message == "STATIC" ) // code word to display static
	{
		message = StaticLogLine;
		meshActor.StaticOn();
	}
	else
		meshActor.StaticOff();

	if( speakerPtr == None && Speaker == '' )
	{
	}
	else if( ! bSelectingCommunication )
	{
			if( Speaker == 'CPU' )
				meshActor.UseBadge( true );
			else
				meshActor.UseBadge( false );	// now we display heads

			if( speakerPtr != None )
				meshActor.SetMugShot( speakerPtr );
			else 
			{
				speakerPtr = GetSpeakerActor( Speaker );	
				meshActor.SetMugShot( speakerPtr );
			}

			if( ! bShowCommunication )
			{
				meshActor.ClearFade();			// this tells the picture to fade from 0
				bShowCommunication = true;		// set this first so flicks know what to do
				UpdateCommunicationFlicks();
			}

			bShowCommunication = true;

			bSelectingCommunication = false;  // no longer have control



			UpdateCommunicationMenuSelection( Speaker ); // if it's someone in the list it has to be here - we couldn't receive an actor ptr to someone who doesn't exist
	}

	speakerString = meshActor.GetSpeakerDisplayString();

	currentSpeakerString = speakerString; // need to save it if it's a cinematic

	if( speakerString != "" && ( Hailing() || Level.Player.OpsPhase != 0 ) )
	{
		if( message == StaticLogLine )
			CTV_Player( Level.Player ).RecordLine( StaticLogLine, "", 1 ); // set code 1 so we don't skip a line - it's not a new group
		else
		{
			if( bFirstCommunicationLine )
				CTV_Player( Level.Player ).RecordLine( message, speakerString $ ":", 0 );
			else
				CTV_Player( Level.Player ).RecordLine( message, speakerString $ ":", 1 );	
		}
	}

	bFirstCommunicationLine = false;

	if( bCinematic )
		SubtitleText = message;
	else
		DialogMessage = message;
	
	TextCountDialog = 0;
}

function bool IsBajoranSpeaking()
{
	if( meshActor == None )
		return false;

	if( meshActor.mugShotActor == None )
		return false;

	if( meshActor.mugShotActor.Speaker_Tag == 'BMI' )
		return true;

	return false;
}

/*****************************************************************************
  FUNCTION      Hailing
*****************************************************************************/
function bool Hailing()
{
	local name type;
	
	type = level.CurrentLineType;

	if( type == 'CIN' || type == 'HAL' || type == 'HOP' || type == 'HBO' || type == 'HCL' )
		return true;
	return false;
}

/*****************************************************************************
  FUNCTION      HudMessage
*****************************************************************************/
function HudMessage( string message )
{
	local int i;
	local int count;

	if( message == "" )
		return;

	// ignore duplicate messages
	for( i = 0; i < ReportQueueSize; ++i )
	{
		if( ReportMessage[i] == message )
			return;

		if( ReportMessage[i] != "" )
			++ count;		// store total already in queue
	}

	// find an empty slot
	for( i = 0; i < ReportQueueSize; ++i )
	{
		if( ReportMessage[i] == "" )
		{
			ReportMessage[i] = message;

			if( count == 0 )
			{
				TextCountReport = 0;				// reset the telex 
				ReportMessageTime = 5.0;			// we have time to chill here a bit
				ReportID = i;						// do it now
			}
			else 
			{
				if( ReportTime > 1.0 )
					ReportTime = 1.0;
				ReportMessageTime = H_Quick_Report_Time;			// move along the previous message as quickly as possible
			}

			return;
		}
	}

	// didn't find an empty slot so bump the oldest
}

/*****************************************************************************
  FUNCTION      HandleQueue
*****************************************************************************/
function HandleQueue()
{
	local int n;
	local int count;

		if( ReportMessageTime < 0 )
		{
			ReportMessage[ReportID] = "";

			for( n = 0; n < ReportQueueSize; ++n )
			{
				if(	ReportMessage[n] != "" )
					++count;
			}

			n = ReportID;

			while( True )
			{
				++n;

				if( n >= ReportQueueSize )
					n = 0;

				if( n == ReportID )
				{
					ReportTime = 0;	// report must close now
					break;
				}

				if( ReportMessage[n] != "" )
				{
					ReportID = n;

					if( count <= 1 )
						ReportMessageTime = 5.0;	// make sure we keep the report open for at least 5 more seconds
					else
						ReportMessageTime = H_Quick_Report_Time;	// keep it moving, we have more

					TextCountReport = 0;				// reset the telex 

					break;	// we have another message to show in the queue
				}
			}
		}
}

/*****************************************************************************
  FUNCTION      UpdateLocation
*****************************************************************************/
function UpdateLocation()
{
	if( Level.Player.Camera != None )
		SetLocation( Level.Player.Camera.Location ); // has to be at player so ambient sounds are played proper
	else
		SetLocation( Level.Player.Location ); // has to be at player so ambient sounds are played proper
}

/*****************************************************************************
  FUNCTION      Tick
*****************************************************************************/
function Tick( float deltaTime )
{
	bGotKeyEvent = false;

	if( meshActor != None )
		meshActor.ScriptTick( deltaTime );

	HandleFading( deltaTime );	

	WaitListChange -= deltaTime;

	if( Level.Player.bShowMenu )
	{
		TickMenu( deltaTime );
		return;
	}
	else if( AmbientSound == sound'DS9_Audio_PhaserRifleHum' )
		AmbientSound = none;

	BlockEventsTime -= deltaTime;

	if( Level.Pauser == "" )
	{
		BlockCommunicationForTime -= deltaTime;

		bAutoModulating = false;
		// handle auto modulation
		AutoChange = 0;
		if( Level.Player.Weapon != None && Level.Player.Weapon.IsA( 'DS9_Phaser' ) )
		if( theTricorder != None && Level.Player.bAutoModulate && Left( Level.LevelName, 12 ) != "TrainingRoom" )
		if( theTricorder.DesiredModulation != 0 )
		{
			if( DS9_Weapon(Level.Player.Weapon).ModulationFrequency != theTricorder.DesiredModulation )
			{
				HoldPhaserMod = 3.0;
				bAutoModulating = true;
				if( DS9_Weapon(Level.Player.Weapon).ModulationFrequency < theTricorder.DesiredModulation )
					AutoChange = 1;
				else
					AutoChange = -1;
			}
		}

		lastModButtonTime -= deltaTime;
		if( Level.Player.Weapon == None || Level.Player.Weapon.IsA( 'DS9_Phaser' ) == false )
			holdModButtonTime = 0;
		else if( Level.Player.bModulationUp == 0 && Level.Player.bModulationDown == 0 && saveABaseX == 0.0 && AutoChange == 0 )
			holdModButtonTime = 0;
		else
		{
			if( holdModButtonTime == 0 )
			{
				if( Level.Player.Weapon.IsA( 'DS9_Phaser' ) == false )
					BadSound();
				else
				{
					bExecuteModChange = true;
				}
			}
			holdModButtonTime += deltaTime;
			lastModButtonTime = 1.0; // takes 1 second to fade in so we keep 1 second after last click
		}

		DialogTime -= deltaTime;
		SubtitleTime -= deltaTime;
		ReportTime -= deltaTime;
		InventoryTime -= deltaTime;

		if( !bShowItemReport )
			ReportMessageTime -= deltaTime;

		HandleQueue();

		HoldPhaserMod -= deltaTime;

		if( bShowingModulation && ( Level.Player.bAltFire != 0 || lastModButtonTime > 0 ) )
			PhaserModOpacity += deltaTime;
		else if( HoldPhaserMod <= 0 )
			PhaserModOpacity -= deltaTime;

		InventoryBracketPhase = UpdatePhase( InventoryBracketPhase, H_Bracket_Fade_Time, deltaTime, false );
		WeaponMenuBracketPhase = UpdatePhase( WeaponMenuBracketPhase, H_Bracket_Fade_Time, deltaTime, false );
		TricorderBracketPhase = UpdatePhase( TricorderBracketPhase, H_Tri_Bracket_Fade_Time, deltaTime, true );
		BeaconPulsePhase = UpdatePhase( BeaconPulsePhase, H_SOS_Beacon_Fade_Time, deltaTime, true );

		TextCountDialog += deltaTime * 150;
		if( TextCountDialog > 255 )
			TextCountDialog = 255;

		TextCountReport += deltaTime * 150;
		if( TextCountReport > 255 )
			TextCountReport = 255;

		TextCountAnalyze += deltaTime * 150;
		if( TextCountAnalyze > 255 )
			TextCountAnalyze = 255;

		TextCountCommunication += deltaTime * 150;
		if( TextCountCommunication > 255 )
			TextCountCommunication = 255;

		TextCountTricorder += deltaTime * 150;
		if( TextCountTricorder > 255 )
			TextCountTricorder = 255;
	}

	if( DialogTime <= 0 && bSelectingCommunication == false && BlockCommunicationForTime < 0 )
	{
		if( bShowCommunication )
		{
			bShowCommunication = false;
			UpdateCommunicationFlicks();
		}
	}

	UpdateLocation();
}

/*****************************************************************************
  FUNCTION      FlickPlaying
*****************************************************************************/
function bool FlickPlaying( Texture theTex )
{
	local FliTexture theFlick;

	theFlick = FliTexture( theTex );
	if( theFlick == None )
		return false;
	if( theFlick.Mode == Play_Stop )
		return false;
	return true;
}

/*****************************************************************************
  FUNCTION      SetFlickSpeed
*****************************************************************************/
function SetFlickSpeed( Texture theTex, float newRate )
{
	local FliTexture theFlick;

	theFlick = FliTexture( theTex );
	if( theFlick == None )
		return;

	theFlick.Rate = newRate;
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

/*****************************************************************************
  FUNCTION      PlayerFrozen
*****************************************************************************/
function bool PlayerFrozen()
{
	if( Level.Player.IsInState( 'Frozen' ) )
		return true;
	return false;
}

/*****************************************************************************
  FUNCTION      HudEvent
*****************************************************************************/
function bool HudEvent( int code )
{
	switch( code )
	{
		case 0:
			return HandleFireEvent( false );
			break;		
		case 1:
			return HandleAltFireEvent( false );
			break;
		case 2:
			return HandleFireEvent( true );
			break;		
		case 3:
			return HandleAltFireEvent( true );
			break;
		case 10: // do we prevent camera movement because we are scrolling modulation
			saveABaseX = Level.player.aBaseX; // player will clear before letting us play - 
			if( bShowingModulation && ! bLetterBox && Level.Player.bAltFire != 0 )
			{
				if( theTricorder != None )
					theTricorder.DesiredModulation = 0; // alt firing so clear it
				return true;
			}
			break;
		case 20: // item was activated
			if( Level.Player.Health > 0 && !bLetterBox && ! Level.Player.bShowMenu && ! WeaponCoversHud() )
				ItemWasActivated();
			return true;
			break;
		case 30: // drop beacon
			if( ! PlayerFrozen() && Level.Pauser == "" && Level.Player.Health > 0 && !bLetterBox && ! Level.Player.bShowMenu)
				DropBeacon();
			return true;
			break;
		case 40: // next or prev item key selection
			if( Level.bNoActionLevel == false )
			if( ! PlayerFrozen() && Level.Pauser == "" && Level.Player.Health > 0 && !bLetterBox && ! Level.Player.bShowMenu && ! WeaponCoversHud() )
			{
//				if( DS9_Binoculars_Abstract( Level.Player.Weapon ) != None )
//					DS9_Binoculars_Abstract( Level.Player.Weapon ).TurnOff( true ); // can't see the inventory

				ClearReportQueue();
				TextCountReport = 0;	// queue new telex snds	

				if( InventoryTime <= 0 && Level.Player.SelectedItem != None )	
				{
					InventoryTime = 3.0;	// show inv but we stay on same item
					return false;			// block the change of item since we are making inventory visible
				}
				else
					InventoryTime = 3.0;	
			}
			return true;
			break;
		case 50:	// make sure inventory shows
		//	if( Level.Player.Health > 0 && !bLetterBox && ! Level.Player.bShowMenu )
		//	{
		//		InventoryTime = 5.0;	// show inv even if we stay on same item
		//		TextCountReport = 0;	// queue new telex snds	
		//	}
			break;	
		case 60:	// redetermine the beacons and CTVE_TricorderInfo markers
			ScanForInfos();
			ScanForSOSBeacons();
			break;		
		case 100:	// do we allow activate events  be attempted
			if( Level.Player.bShowMenu )
			{
			//	KeyDown( EnterKey ); // the menu receives this event automatically now
				return false;
			}

			if( PlayerFrozen() )
				return false;

			if( Level.Pauser != "" )
				return false;

			if( bLetterBox || Level.Player.Health <= 0 )
				return false;

			if( WeaponCoversHud() )
				return false;

		// we don't want this
		//	if( InventoryTime <= 0 )
		//		return false;		// inventory is not visible

			return true;
			break;
		case 110:	// menu was toggled
			UpdateInSoftWareMode();
			ResetMapCoords();
			bShowConfirmation = false;
			TextCountList = 0;
			TextCountMenu = 0;
			MenuMode = MM_SelectOption;
			MenuOption = MO_NewGame;
			bShowInfoPad = True;
			InfoMode = IM_SelectOption;
			ClearText();
			break;
		case 120:	// is it ok to gasp? We don't gasp if we've been using the breather
			if( Supply1Item != None && Supply1Item.IsA( 'DS9_FederationBreather' ) )
				return false;
			if( Supply2Item != None && Supply2Item.IsA( 'DS9_FederationBreather' ) )
				return false;
			return true;
			break;
		case 130:	// is it ok to toggle the hud?			
			if( Level.bIntroLevel || bLetterBox )
				return false;

			if( !Level.Player.bShowMenu )	// are we about to turn on menu
			{
				if( Level.Player.Weapon != None && CTV_Weapon(Level.Player.Weapon).ProjectedCrosshair != None )
					CTV_Weapon(Level.Player.Weapon).ProjectedCrosshair.bHidden = True; // looks funny if it show
			}
			return true;
			break;
		case 140:	// player died
			InventoryTime	= 0;
			ReportTime		= 0;
			PlaySound( sound'Music.Recurring_cues.crescndo_stab', Slot_None, 1.0 );
			break;
		case 600:	// is inventory open?
			if( InventoryTime > 0 )
				return true;
			else
				return false;
			break;
		case 1000:	// allow holster weapon?
			if( Level.Player.Health <= 0 )
				return false;
			else if( bLetterBox )
			{
				BadSound();
				return false;
			}
			else if( bShowingWeaponMenu )
			{
				GoodSound();
				bShowingWeaponMenu = false; // close the weapon menu without changing the weapon
				return false;	// don't allow holster
			}
			else if( Level.Player.Weapon == None && LastWeaponSelected != None )
			{
				SwitchWeapon( LastWeaponSelected );
				return false;
			}
			else
				return true;
			break;
		case 1010:
			HudMessage( NoQuickSaveGame );
			if( Level.Player.bShowMenu == false && bConfirmationPaused )
				Level.Pauser = ""; // must unpause
			bConfirmationPaused = false;
			break;
		case 1020:	// communication started
			bSpecialCommunicationBlock = false;
			if( ! bLetterBox && Level.Player.OpsPhase == 0 )
				PlaySound( sound'comm_chirp1', SLOT_None, 1.0, , , , true );
			bFirstCommunicationLine = true;
			bSelectingCommunication = false;
			break;
		case 2000:
			return ClearCredits();
			break;
		case 3000: // do we handle skip level
			if( credits != None )
			{
				ClearCredits();
				return true;
			}
			if( Level.Player.bShowMenu == true )
				return true;
			return false;
			break;
		case 6000:
			CountCommunicationNames();
			break;
		case 7000:
			BeamToNearestTrainingPoint();
			break;
	}

	return false;
}

function BeamToNearestTrainingPoint()
{
	local float bestDist, d;
	local CTV_TeleportDestination A, bestDest;

	bestDist = 999999;

	foreach AllActors( class'CTV_TeleportDestination', A )
	{
		d = VSize( A.Location - Level.Player.Location );
		if( A.bUsed && d < bestDist )
		{
			bestDist = d;
			bestDest = A;
		}
	}

	if( bestDest != None )
		bestDest.Trigger( Level.Player, Level.Player );
}

/*****************************************************************************
  FUNCTION      ClearCredits
*****************************************************************************/
function bool ClearCredits()
{
	if( credits != None )
	{
		credits.CreditsOff();
		credits = None;
		return true;
	}
	return false;
}

/*****************************************************************************
  FUNCTION      ClearReportQueue
*****************************************************************************/
function ClearReportQueue()
{
	local int i;
	for( i = 0; i < ReportQueueSize; ++i )
		ReportMessage[i] = "";	
	ReportMessageTime = 0;	
}

/*****************************************************************************
  FUNCTION      DropBeacon
*****************************************************************************/
function DropBeacon()
{
	if( theTricorder == None )
		GetTricorderPtr();

	if( theTricorder != None )
		theTricorder.DropBeacon();
}

/*****************************************************************************
  FUNCTION      RenderWeaponOverlay
*****************************************************************************/
function RenderWeaponOverlay()
{
    if( Level.Player.Weapon != None )
	if( Level.LevelAction == LEVACT_None )
    	Level.Player.Weapon.PostRender( theCanvas );
}

/*****************************************************************************
  FUNCTION      ToggleBreather
*****************************************************************************/
function ToggleBreather()
{
	if( Level.Pauser != "" )
		return;

	if( bLetterBox || Level.bNoActionLevel )
		return;

	if( Level.Player.Health <= 0 || PlayerFrozen() )
	{
		BadSound();
		return;
	}

	if( ToggleItemClass( 'DS9_FederationBreather' ) == false )
	{
		BadSound();
		HudMessage( NoBreather );
	}
}

/*****************************************************************************
  FUNCTION      ToggleFlashlight
*****************************************************************************/
function bool BlockEvents()
{
	return ( BlockEventsTime > 0 );
}

/*****************************************************************************
  FUNCTION      ToggleFlashlight
*****************************************************************************/
function ToggleFlashlight()
{
	if( Level.Pauser != "" )
		return;

	if( bLetterBox || Level.bNoActionLevel )
		return;

	if( Level.Player.Health <= 0 || PlayerFrozen() )
	{
		BadSound();
		return;
	}

	if( ToggleItemClass( 'DS9_Flashlight' ) == false )
	{
		BadSound();
		HudMessage( NoFlashLight );
	}
}

/************************************************************
  FUNCTION: PlaySoundWhenVolumeChanged
************************************************************/
function PlaySoundWhenVolumeChanged()
{
	PlaySound( SelectBlip2, Slot_None, 1.0, , , , true );
}

function mesh GameTricorderMesh() 
{
//	return mesh'DS9_Tricorder';
}

function sound GameTricorderSound() 
{
	return sound'H_TricorderScan';
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
