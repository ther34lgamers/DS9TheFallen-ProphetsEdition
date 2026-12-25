// Michel de Messieres

class DS9_GameOptionsClientWindow extends UMenuPageWindow;

// AutomateActivate
var UWindowCheckbox AutomateCheck;
var localized string AutomateText;
var localized string AutomateHelp;

// Auto Aim
// var UWindowCheckbox AutoAimCheck;
var DS9_Slider AutoAimSlider;
var localized string AutoAimText;
var localized string AutoAimHelp;

// Auto Hail 
var UWindowCheckbox HailCheck;
var localized string HailText;
var localized string HailHelp;

// Auto Modulate
var UWindowCheckbox AutoModCheck;
var localized string AutoModText;
var localized string AutoModHelp;

// Subtitles
var UWindowCheckbox SubtitleCheck;
var localized string SubtitleText;
var localized string SubtitleHelp;

// Messages
var UWindowCheckbox MessageCheck;
var localized string MessageText;
var localized string MessageHelp;

// Game Detail
var UWindowComboControl GameDetailCombo;
var localized string GameDetailText;
var localized string GameDetailHelp;
var localized string GameDetails[2];

// var UWindowCheckbox CrosshairSlider;
var DS9_Slider CrosshairSlider;
var localized string CrosshairText;
var localized string CrosshairHelp;

// DS9-on-469e: the Android app's setup screen (the data folder, the renderer, the menu music file): the game quits and the
// app opens it (DS9Audio.h: the console commands DS9HasSetupScreen, DS9SetupScreen). Shown only in the app.
var UWindowSmallButton SetupButton;
var UWindowMessageBox SetupConfirmBox;
var localized string SetupText;
var localized string SetupHelp;
var localized string SetupTitle;
var localized string SetupConfirm;

var float ControlOffset;

var bool bInitialized;

function Created()
{
	local bool bJoystick;
	local int ControlWidth, ControlLeft, ControlRight;
	local int CenterWidth, CenterPos, i;
	local string Sens;
	local int AutoAimValue;

	Super.Created();

	ControlWidth = WinWidth/2.5;
	ControlLeft = int(WinWidth/2 - ControlWidth)/2;	// DS9-on-469e: written out as the original compiler built it (469e's UCC picks the other operator)
	ControlRight = WinWidth/2 + ControlLeft;

	CenterWidth = int(WinWidth/4)*3;	// DS9-on-469e: written out as the original compiler built it (469e's UCC picks the other operator)
	CenterPos = int(WinWidth - CenterWidth)/2;	// DS9-on-469e: written out as the original compiler built it (469e's UCC picks the other operator)

	// Game Detail
	GameDetailCombo = UWindowComboControl(CreateControl(class'UWindowComboControl', CenterPos, ControlOffset, CenterWidth, 1));
	GameDetailCombo.SetText(Caps(GameDetailText));
	GameDetailCombo.SetHelpText(Caps(GameDetailHelp));
	GameDetailCombo.SetFont(F_Normal);
	GameDetailCombo.SetEditable(False);
	GameDetailCombo.AddItem(GameDetails[0], "BEST DETAIL");
	GameDetailCombo.AddItem(GameDetails[1], "BEST PERFORMANCE");
	ControlOffset += 25;

	// Auto Aim - Slider
	AutoAimSlider = DS9_Slider(CreateControl(class'DS9_Slider', ControlLeft, ControlOffset, CenterWidth, 1));
	AutoAimSlider.SetRange(0, 10, 1);
	AutoAimValue = GetPlayerOwner().MyAutoAim;
	AutoAimSlider.SetValue(AutoAimValue);
	AutoAimSlider.SetText(Caps(AutoAimText));
	AutoAimSlider.SetHelpText(Caps(AutoAimHelp));
	AutoAimSlider.SetFont(F_Normal);
	ControlOffset += 25;

	// Crosshair Slider
	CrosshairSlider = DS9_Slider(CreateControl(class'DS9_Slider', ControlLeft, ControlOffset, CenterWidth, 1));
	CrosshairSlider.SetRange(0, 6, 1 );
	CrosshairSlider.SetValue(GetPlayerOwner().myHUD.Crosshair);
	CrosshairSlider.SetText(Caps(CrosshairText));
	CrosshairSlider.SetHelpText(Caps(CrosshairHelp));
	CrosshairSlider.SetFont(F_Normal);
	ControlOffset += 25;

	// automate
	AutomateCheck = UWindowCheckbox(CreateControl(class'UWindowCheckbox', ControlLeft, ControlOffset, ControlWidth, 1));
	AutomateCheck.bChecked = GetPlayerOwner().bAutomaticActivate;
	AutomateCheck.SetText(Caps(AutomateText));
	AutomateCheck.SetHelpText(Caps(AutomateHelp));
	AutomateCheck.SetFont(F_Normal);
	AutomateCheck.Align = TA_Left;
	ControlOffset += 25;

	// Hail
	HailCheck = UWindowCheckbox(CreateControl(class'UWindowCheckbox', ControlLeft, ControlOffset, ControlWidth, 1));
	HailCheck.bChecked = GetPlayerOwner().bHailHelp;
	HailCheck.SetText(Caps(HailText));
	HailCheck.SetHelpText(Caps(HailHelp));
	HailCheck.SetFont(F_Normal);

	HailCheck.Align = TA_Left;
	ControlOffset += 25;

	// Auto Mod
	AutoModCheck = UWindowCheckbox(CreateControl(class'UWindowCheckbox', ControlLeft, ControlOffset, ControlWidth, 1));
	AutoModCheck.bChecked = GetPlayerOwner().bAutoModulate;
	AutoModCheck.SetText(Caps(AutoModText));
	AutoModCheck.SetHelpText(Caps(AutoModHelp));
	AutoModCheck.SetFont(F_Normal);
	AutoModCheck.Align = TA_Left;
	ControlOffset += 25;

	// Messages
	MessageCheck = UWindowCheckbox(CreateControl(class'UWindowCheckbox', ControlLeft, ControlOffset, ControlWidth, 1));
	MessageCheck.bChecked = GetPlayerOwner().myHUD.bDisplayDialog;
	MessageCheck.SetText(MessageText);
	MessageCheck.SetHelpText(MessageHelp);
	MessageCheck.SetFont(F_Normal);
	MessageCheck.Align = TA_Left;
	ControlOffset += 25;

	// Subtitle
	SubtitleCheck = UWindowCheckbox(CreateControl(class'UWindowCheckbox', ControlLeft, ControlOffset, ControlWidth, 1));
	SubtitleCheck.bChecked = GetPlayerOwner().myHUD.bDisplaySubtitles;
	SubtitleCheck.SetText(SubtitleText);
	SubtitleCheck.SetHelpText(SubtitleHelp);
	SubtitleCheck.SetFont(F_Normal);
	SubtitleCheck.Align = TA_Left;
	ControlOffset += 25;

	// DS9-on-469e: the Android app's setup screen
	if( GetPlayerOwner().ConsoleCommand("DS9HasSetupScreen") == "1" )
	{
		ControlOffset += 5;
		SetupButton = UWindowSmallButton(CreateControl(class'UWindowSmallButton', CenterPos, ControlOffset, CenterWidth, 16));
		SetupButton.SetText(Caps(SetupText));
		SetupButton.SetHelpText(Caps(SetupHelp));
		SetupButton.SetFont(F_Normal);
		ControlOffset += 25;
	}

	LoadAvailableSettings();
}


function LoadAvailableSettings()
{
	local bool bGameDetailOn;

	bInitialized = False;

	bGameDetailOn = bool(GetPlayerOwner().ConsoleCommand("get ini:Engine.Engine.ViewportManager GameDetail"));

	if( bGameDetailOn )
		GameDetailCombo.SetValue( "BEST DETAIL" );
	else
		GameDetailCombo.SetValue( "BEST PERFORMANCE" );

	bInitialized = True;
}

function AfterCreate()
{
	DesiredWidth = 220;
	DesiredHeight = ControlOffset;
}

function BeforePaint(Canvas C, float X, float Y)
{
	local int ControlWidth, ControlLeft, ControlRight;
	local int CenterWidth, CenterPos;

	ControlWidth = WinWidth/2;
	ControlLeft = int(WinWidth/2 - ControlWidth)/2;	// DS9-on-469e: written out as the original compiler built it (469e's UCC picks the other operator)
	ControlRight = WinWidth/2 + ControlLeft;

	CenterWidth = int(WinWidth/4)*3;	// DS9-on-469e: written out as the original compiler built it (469e's UCC picks the other operator)
	CenterPos = int(WinWidth - CenterWidth)/2;	// DS9-on-469e: written out as the original compiler built it (469e's UCC picks the other operator)

	GameDetailCombo.SetSize(CenterWidth, 1);
	GameDetailCombo.WinLeft = CenterPos;
	GameDetailCombo.EditBoxWidth = 92;

	AutoAimSlider.SetSize(CenterWidth, 1);
	AutoAimSlider.SliderWidth = 92;
	AutoAimSlider.WinLeft = CenterPos;

	CrosshairSlider.SetSize(CenterWidth, 1);
	CrosshairSlider.SliderWidth = 92;
	CrosshairSlider.WinLeft = CenterPos;

	AutomateCheck.SetSize(ControlWidth, 1);
	AutomateCheck.WinLeft = CenterPos;

	HailCheck.SetSize(ControlWidth, 1);
	HailCheck.WinLeft = CenterPos;

	AutoModCheck.SetSize(ControlWidth, 1);
	AutoModCheck.WinLeft = CenterPos;

	SubtitleCheck.SetSize(ControlWidth, 1);
	SubtitleCheck.WinLeft = CenterPos;

	MessageCheck.SetSize(ControlWidth, 1);
	MessageCheck.WinLeft = CenterPos;

	if( SetupButton != None )
	{
		SetupButton.SetSize(CenterWidth, 16);
		SetupButton.WinLeft = CenterPos;
	}
}

function Paint(Canvas C, float X, float Y)
{
	local int ControlWidth, ControlLeft, ControlRight;
	local int CenterWidth, CenterPos, CrosshairX;
	local texture crossTex;

	ControlWidth = WinWidth/2.5;
	ControlLeft = int(WinWidth/2 - ControlWidth)/2;	// DS9-on-469e: written out as the original compiler built it (469e's UCC picks the other operator)
	ControlRight = WinWidth/2 + ControlLeft;

	CenterWidth = int(WinWidth/4)*3;	// DS9-on-469e: written out as the original compiler built it (469e's UCC picks the other operator)
	CenterPos = int(WinWidth - CenterWidth)/2;	// DS9-on-469e: written out as the original compiler built it (469e's UCC picks the other operator)

	Super.Paint(C, X, Y);

	CrosshairX = CenterPos + CenterWidth - 40;
	
	crossTex = GetPlayerOwner().GetCrosshairTexture();

	if( crossTex == None )
		return;
	
	DrawClippedTexture(C, CrosshairX, 100, crossTex);
}

function Notify(UWindowDialogControl C, byte E)
{
	Super.Notify(C, E);
	if( E == DE_Click && C != None && C == SetupButton )		// DS9-on-469e
	{
		SetupConfirmBox = MessageBox(SetupTitle, SetupConfirm, MB_YesNo, MR_No, MR_Yes);
		return;
	}
	switch(E)
	{
	case DE_Change:
		switch(C)
		{
		case AutoAimSlider:
			AutoAimChanged();
			break;
		case CrosshairSlider:
			CrosshairChanged();
			break;
		case AutomateCheck:
			AutomateChecked();
			break;
		case HailCheck:
			HailChecked();
			break;
		case AutoModCheck:
			AutoModChecked();
			break;
		case SubtitleCheck:
			SubtitleCheckChanged();
			break;
		case MessageCheck:
			MessageCheckChanged();
			break;
		case GameDetailCombo:
			GameDetailChanged();
			break;
		}
	}
}

function GameDetailChanged()
{
	local string TextureDetailString, SkinDetailString;

	if( bInitialized == false )
		return;
	
	if( Caps(GameDetailCombo.GetValue()) == "BEST DETAIL" )
	{
		GetPlayerOwner().ConsoleCommand("set ini:Engine.Engine.ViewportManager GameDetail 1" );

		// set decals and shadows to false
		GetPlayerOwner().ConsoleCommand("set ini:Engine.Engine.ViewportManager ProjectedShadows 1");
		GetPlayerOwner().ConsoleCommand("set ini:Engine.Engine.ViewportManager Decals 1");
	
		GetPlayerOwner().ConsoleCommand("set ini:Engine.Engine.ViewportManager TextureDetail HIGH" );
		GetPlayerOwner().ConsoleCommand("set ini:Engine.Engine.ViewportManager SkinDetail HIGH" );
	}
	else
	{
		GetPlayerOwner().ConsoleCommand("set ini:Engine.Engine.ViewportManager GameDetail 0" );

		// set decals and shadows to false
		GetPlayerOwner().ConsoleCommand("set ini:Engine.Engine.ViewportManager ProjectedShadows 0");
		GetPlayerOwner().ConsoleCommand("set ini:Engine.Engine.ViewportManager Decals 0");

		// Check whether forced texture reduction is active
		if ( !bool(GetPlayerOwner().ConsoleCommand("get ini:Engine.Engine.ViewportManager ForceTextureReduce")) )
		{
			// if we have high texture / skin detail, set it medium
			TextureDetailString = Caps(GetPlayerOwner().ConsoleCommand("get ini:Engine.Engine.ViewportManager TextureDetail"));
			SkinDetailString	= Caps(GetPlayerOwner().ConsoleCommand("get ini:Engine.Engine.ViewportManager SkinDetail"));

			if( TextureDetailString == "HIGH" )
				GetPlayerOwner().ConsoleCommand("set ini:Engine.Engine.ViewportManager TextureDetail MEDIUM" );
		
			if( SkinDetailString == "HIGH" )
				GetPlayerOwner().ConsoleCommand("set ini:Engine.Engine.ViewportManager SkinDetail MEDIUM" );
		}
	}
}

function SubtitleCheckChanged()
{
	GetPlayerOwner().myHUD.bDisplaySubtitles = SubtitleCheck.bChecked;
	GetPlayerOwner().ConsoleCommand("set ini:Engine.Hud bDisplaySubtitles "$SubtitleCheck.bChecked);
}

function MessageCheckChanged()
{
	GetPlayerOwner().myHUD.bDisplayDialog = MessageCheck.bChecked;	
	GetPlayerOwner().ConsoleCommand("set ini:Engine.Hud bDisplayDialog "$MessageCheck.bChecked);
}

function AutoAimChanged()
{
	GetPlayerOwner().MyAutoAim = AutoAimSlider.Value;
}

function CrosshairChanged()
{
	GetPlayerOwner().myHud.Crosshair = CrosshairSlider.Value;
}

function AutomateChecked()
{
	GetPlayerOwner().bAutomaticActivate = AutomateCheck.bChecked;
}

function HailChecked()
{
	GetPlayerOwner().bHailHelp = HailCheck.bChecked;
}

function AutoModChecked()
{
	GetPlayerOwner().bAutoModulate = AutoModCheck.bChecked;
}

// DS9-on-469e: the setup screen, once confirmed (the game's progress since the last save is lost)
function MessageBoxDone(UWindowMessageBox W, MessageBoxResult Result)
{
	if( W == SetupConfirmBox && Result == MR_Yes )
	{
		SaveConfigs();
		GetPlayerOwner().ConsoleCommand("DS9SetupScreen");
	}
}

function SaveConfigs()
{
	GetPlayerOwner().SaveConfig();
	Root.Console.SaveConfig();
	Super.SaveConfigs();
}

defaultproperties
{
      SetupText="Setup screen"
      SetupHelp="Quit to the app's setup screen: the game data folder, the renderer and the main menu's music."
      SetupTitle="Setup screen"
      SetupConfirm="Quit the game and open the setup screen? Progress since your last save is lost."
}
