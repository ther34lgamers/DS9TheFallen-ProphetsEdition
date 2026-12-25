class DS9_VideoClientWindow extends UMenuPageWindow;

// Driver
var bool bInitialized;
var UWindowLabelControl DriverLabel;
var UWindowLabelControl DriverDesc;
var UWindowSmallButton DriverButton;
var localized string DriverText;
var localized string DriverHelp;
var localized string DriverButtonText;
var localized string DriverButtonHelp;
var localized string ConfirmDriverTitle;
var localized string ConfirmDriverText;

// Resolution
var UWindowComboControl ResolutionCombo;
var localized string ResolutionText;
var localized string ResolutionHelp;

var string OldSettings;

// Color Depth
var UWindowComboControl ColorDepthCombo;
var localized string ColorDepthText;
var localized string ColorDepthHelp;
var localized string BitsText;

// Texture Detail
var UWindowComboControl TextureDetailCombo;
var localized string TextureDetailText;
var localized string TextureDetailHelp;
var localized string Details[3];

// Skin Detail
var UWindowComboControl SkinDetailCombo;
var localized string SkinDetailText;
var localized string SkinDetailHelp;

// Detail Textures
var UWindowCheckbox DetailTexturesCheck;
var localized string DetailTexturesText;
var localized string DetailTexturesHelp;

// LOD Enable
var UWindowCheckbox EnableMLODCheck;
var localized string EnableMLODText;
var localized string EnableMLODHelp;

// LOD Strength
var DS9_Slider MLODStrengthSlider;
var localized string MLODStrengthText;
var localized string MLODStrengthHelp;

// Brightness
var DS9_Slider BrightnessSlider;
var localized string BrightnessText;
var localized string BrightnessHelp;

// Decals
var UWindowCheckbox DecalCheck;
var localized string DecalText;
var localized string DecalHelp;

// Shadow
var UWindowCheckbox ShadowCheck;
var localized string ShadowText;
var localized string ShadowHelp;

// GUI Scale
// var UWindowComboControl ScaleCombo;
// var localized string ScaleText;
// var localized string ScaleHelp;

// var localized string ScaleSizes[2];

// GUI Skin
// var UWindowComboControl GuiSkinCombo;
// var localized string GuiSkinText;
// var localized string GuiSkinHelp;

var float ControlOffset;

var UWindowMessageBox ConfirmSettings, ConfirmDriver;
var localized string ConfirmSettingsTitle;
var localized string ConfirmSettingsText;
var localized string ConfirmSettingsCancelTitle;
var localized string ConfirmSettingsCancelText;

function Created()
{
	local bool bLowSoundQuality;
	local int MusicVolume, SoundVolume;
	local int ControlWidth, ControlLeft, ControlRight;
	local int CenterWidth, CenterPos;
	local int i;
	local int SliderWidth;
	local string NextLook, NextDesc;
	local string VideoDriverClassName, ClassLeft, ClassRight, VideoDriverDesc;

	Super.Created();
	
	SliderWidth = 92;

	ControlWidth = WinWidth/2.5;
	ControlLeft = (WinWidth/2 - ControlWidth)/2;
	ControlRight = WinWidth/2 + ControlLeft;

	CenterWidth = (WinWidth/4)*3;
	CenterPos = (WinWidth - CenterWidth)/2;
	
	VideoDriverClassName = GetPlayerOwner().ConsoleCommand("get ini:Engine.Engine.GameRenderDevice Class");

	i = InStr(VideoDriverClassName, "'");
	// Get class name from class'...'
	if(i != -1)
	{ 
		VideoDriverClassName = Mid(VideoDriverClassName, i+1);
		i = InStr(VideoDriverClassName, "'");
		VideoDriverClassName = Left(VideoDriverClassName, i);
		ClassLeft = Left(VideoDriverClassName, InStr(VideoDriverClassName, "."));
		ClassRight = Mid(VideoDriverClassName, InStr(VideoDriverClassName, ".") + 1);
		VideoDriverDesc = Localize(ClassRight, "ClassCaption", ClassLeft);
	}
	else
		VideoDriverDesc = "VideoDriverClassName";

	// Driver
	DriverLabel = UWindowLabelControl(CreateControl(class'UWindowLabelControl', ControlLeft, ControlOffset, ControlWidth, 1));
	DriverLabel.SetText(DriverText);
	DriverLabel.SetHelpText(DriverHelp);
	DriverLabel.SetFont(F_Normal);

	DriverDesc = UWindowLabelControl(CreateControl(class'UWindowLabelControl', ControlRight, ControlOffset, ControlWidth, 1));
	DriverDesc.SetText(Caps(VideoDriverDesc));
	DriverDesc.SetHelpText(DriverHelp);
	DriverDesc.SetFont(F_Normal);
	ControlOffset += 17;

	DriverButton = UWindowSmallButton(CreateControl(class'UWindowSmallButton', ControlRight, ControlOffset, 48, 16));
	DriverButton.SetText(Caps(DriverButtonText));
	DriverButton.SetFont(F_Normal);
	DriverButton.SetHelpText(Caps(DriverButtonHelp));

	ControlOffset += 25;


	// Resolution
	ResolutionCombo = UWindowComboControl(CreateControl(class'UWindowComboControl', CenterPos, ControlOffset, CenterWidth, 1));
	ResolutionCombo.SetText(Caps(ResolutionText));
	ResolutionCombo.SetHelpText(Caps(ResolutionHelp));
	ResolutionCombo.SetFont(F_Normal);
	ResolutionCombo.SetEditable(False);
	ControlOffset += 25;

	ColorDepthCombo = UWindowComboControl(CreateControl(class'UWindowComboControl', CenterPos, ControlOffset, CenterWidth, 1));
	ColorDepthCombo.SetText(Caps(ColorDepthText));
	ColorDepthCombo.SetHelpText(Caps(ColorDepthHelp));
	ColorDepthCombo.SetFont(F_Normal);
	ColorDepthCombo.SetEditable(False);
	ControlOffset += 25;

	// Texture Detail
	TextureDetailCombo = UWindowComboControl(CreateControl(class'UWindowComboControl', CenterPos, ControlOffset, CenterWidth, 1));
	TextureDetailCombo.SetText(Caps(TextureDetailText));
	TextureDetailCombo.SetHelpText(Caps(TextureDetailHelp));
	TextureDetailCombo.SetFont(F_Normal);
	TextureDetailCombo.SetEditable(False);
	ControlOffset += 25;

	// The display names are localized.  These strings match the enums in UnCamMgr.cpp.
	TextureDetailCombo.AddItem(Details[0], "HIGH");
	TextureDetailCombo.AddItem(Details[1], "MEDIUM");
	TextureDetailCombo.AddItem(Details[2], "LOW");

	// Skin Detail
	SkinDetailCombo = UWindowComboControl(CreateControl(class'UWindowComboControl', CenterPos, ControlOffset, CenterWidth, 1));
	SkinDetailCombo.SetText(Caps(SkinDetailText));
	SkinDetailCombo.SetHelpText(Caps(SkinDetailHelp));
	SkinDetailCombo.SetFont(F_Normal);
	SkinDetailCombo.SetEditable(False);
	SkinDetailCombo.AddItem(Details[0], "HIGH");
	SkinDetailCombo.AddItem(Details[1], "MEDIUM");
	SkinDetailCombo.AddItem(Details[2], "LOW");
	ControlOffset += 25;

	// Brightness
	BrightnessSlider = DS9_Slider(CreateControl(class'DS9_Slider', CenterPos, ControlOffset, CenterWidth, 1));
	BrightnessSlider.bNoSlidingNotify = True;
	BrightnessSlider.SetRange(1, 10, 1);
	BrightnessSlider.SetText(Caps(BrightnessText));
	BrightnessSlider.SetHelpText(Caps(BrightnessHelp));
	BrightnessSlider.SetFont(F_Normal);
	ControlOffset += 25;

	// Decals
	DecalCheck = UWindowCheckbox(CreateControl(class'UWindowCheckbox', ControlLeft, ControlOffset, ControlWidth, 1));
	DecalCheck.SetText(DecalText);
	DecalCheck.SetHelpText(DecalHelp);
	DecalCheck.SetFont(F_Normal);
	DecalCheck.Align = TA_Left;
	ControlOffset += 25;

	// Subtitle
	ShadowCheck = UWindowCheckbox(CreateControl(class'UWindowCheckbox', ControlLeft, ControlOffset, ControlWidth, 1));
	ShadowCheck.SetText(ShadowText);
	ShadowCheck.SetHelpText(ShadowHelp);
	ShadowCheck.SetFont(F_Normal);
	ShadowCheck.Align = TA_Left;
	ControlOffset += 25;

	LoadAvailableSettings();
}

function GotActivated()
{
	LoadAvailableSettings();
}

function AfterCreate()
{
	Super.AfterCreate();

	DesiredWidth = 220;
	DesiredHeight = ControlOffset;
}

function LoadAvailableSettings()
{
	local float Brightness;
	local int P;
	local string CurrentDepth;
	local string ParseString;
	local string TextureDetailString, SkinDetailString;

	bInitialized = False;

	DecalCheck.bChecked = bool(GetPlayerOwner().ConsoleCommand("get ini:Engine.Engine.ViewportManager Decals"));

	ShadowCheck.bChecked = bool(GetPlayerOwner().ConsoleCommand("get ini:Engine.Engine.ViewportManager ProjectedShadows"));


	// Load available video drivers and current video driver here.

	ResolutionCombo.Clear();
	ParseString = GetPlayerOwner().ConsoleCommand("GetRes");
	P = InStr(ParseString, " ");
	while (P != -1) 
	{
		ResolutionCombo.AddItem(Left(ParseString, P));
		ParseString = Mid(ParseString, P+1);
		P = InStr(ParseString, " ");
	}
	ResolutionCombo.AddItem(ParseString);
	ResolutionCombo.SetValue(GetPlayerOwner().ConsoleCommand("GetCurrentRes"));

	ColorDepthCombo.Clear();
	ParseString = GetPlayerOwner().ConsoleCommand("GetColorDepths");
	P = InStr(ParseString, " ");
	while (P != -1) 
	{
		ColorDepthCombo.AddItem(Left(ParseString, P)@BitsText, Left(ParseString, P));
		ParseString = Mid(ParseString, P+1);
		P = InStr(ParseString, " ");
	}
	ColorDepthCombo.AddItem(ParseString@BitsText, ParseString);
	CurrentDepth = GetPlayerOwner().ConsoleCommand("GetCurrentColorDepth");

	ColorDepthCombo.SetValue(CurrentDepth@BitsText, CurrentDepth);

//	GuiSkinCombo.SetSelectedIndex(Max(GuiSkinCombo.FindItemIndex2(Root.LookAndFeelClass, True), 0));


	TextureDetailString = Caps(GetPlayerOwner().ConsoleCommand("get ini:Engine.Engine.ViewportManager TextureDetail"));
	TextureDetailCombo.SetValue( TextureDetailString );

//	TextureDetailCombo.SetSelectedIndex(Max(0, TextureDetailCombo.FindItemIndex2(GetPlayerOwner().ConsoleCommand("get ini:Engine.Engine.ViewportManager TextureDetail"))));

	SkinDetailString = Caps(GetPlayerOwner().ConsoleCommand("get ini:Engine.Engine.ViewportManager SkinDetail"));
	SkinDetailCombo.SetValue( SkinDetailString );
	
//	SkinDetailCombo.SetSelectedIndex(Max(0, SkinDetailCombo.FindItemIndex2(GetPlayerOwner().ConsoleCommand("get ini:Engine.Engine.ViewportManager SkinDetail"))));

	Brightness = int(float(GetPlayerOwner().ConsoleCommand("get ini:Engine.Engine.ViewportManager Brightness")) * 10);

	Brightness += 1;	// 

	if( Brightness < 1 )
		Brightness = 1;
	if( Brightness > 10 )
		Brightness = 10;

	BrightnessSlider.SetValue(Brightness);
//	ScaleCombo.SetSelectedIndex(Max(ScaleCombo.FindItemIndex2(string(int(Root.GUIScale*10))), 0));

//	DetailTexturesCheck.bChecked = bool( GetPlayerOwner().ConsoleCommand("GetDetailTextures") );

	/*
	MLODStrengthSlider.SetValue(int(GetPlayerOwner().ConsoleCommand("MLOD")) * 10);
	EnableMLODCheck.bChecked = int(GetPlayerOwner().ConsoleCommand("MLMODE")) == 1;
	*/


	bInitialized = True;
}

function ResolutionChanged(float W, float H)
{
	Super.ResolutionChanged(H, H);
	if(GetPlayerOwner().ConsoleCommand("GetCurrentRes") != ResolutionCombo.GetValue())
		LoadAvailableSettings();
}

function BeforePaint(Canvas C, float X, float Y)
{
	local int ControlWidth, ControlLeft, ControlRight;
	local int CenterWidth, CenterPos;

	Super.BeforePaint(C, X, Y);

	// old version
//	ControlWidth = WinWidth/2.5;
//	ControlLeft = (WinWidth/2 - ControlWidth)/2;
//	ControlRight = WinWidth/2 + ControlLeft;

//	CenterWidth = (WinWidth/4)*3;
//	CenterPos = (WinWidth - CenterWidth)/2;

	// new version
	ControlWidth = WinWidth/2;
	ControlLeft = (WinWidth/2 - ControlWidth)/2;
	ControlRight = WinWidth/2 + ControlLeft;

	CenterWidth = (WinWidth/4)*3;
	CenterPos = (WinWidth - CenterWidth)/2;

	DriverLabel.SetSize(CenterWidth-100, 1);
	DriverLabel.WinLeft = CenterPos;

	DriverDesc.SetSize(200, 1);
	DriverDesc.WinLeft = CenterPos + CenterWidth - 92;

	DriverButton.AutoWidth(C);
	DriverButton.WinLeft = CenterPos + CenterWidth - 92;

	ResolutionCombo.SetSize(CenterWidth, 1);
	ResolutionCombo.WinLeft = CenterPos;
	ResolutionCombo.EditBoxWidth = 92;

	ColorDepthCombo.SetSize(CenterWidth, 1);
	ColorDepthCombo.WinLeft = CenterPos;
	ColorDepthCombo.EditBoxWidth = 92;

	TextureDetailCombo.SetSize(CenterWidth, 1);
	TextureDetailCombo.WinLeft = CenterPos;
	TextureDetailCombo.EditBoxWidth = 92;

	SkinDetailCombo.SetSize(CenterWidth, 1);
	SkinDetailCombo.WinLeft = CenterPos;
	SkinDetailCombo.EditBoxWidth = 92;

	BrightnessSlider.SetSize(CenterWidth, 1);
	BrightnessSlider.SliderWidth = 92;
	BrightnessSlider.WinLeft = CenterPos;

	DecalCheck.SetSize(ControlWidth, 1);
	DecalCheck.WinLeft = CenterPos;

	ShadowCheck.SetSize(ControlWidth, 1);
	ShadowCheck.WinLeft = CenterPos;

//	DetailTexturesCheck.SetSize(CenterWidth-100+16, 1);
//	DetailTexturesCheck.WinLeft = CenterPos;

/*
	MLODStrengthSlider.SetSize(CenterWidth, 1);
	MLODStrengthSlider.SliderWidth = 100;
	MLODStrengthSlider.WinLeft = CenterPos;

	EnableMLODCheck.SetSize(CenterWidth-100+16, 1);
	EnableMLODCheck.WinLeft = CenterPos;
*/

/*
	ScaleCombo.SetSize(CenterWidth, 1);
	ScaleCombo.WinLeft = CenterPos;
	ScaleCombo.EditBoxWidth = 100;
*/



/*
	GuiSkinCombo.SetSize(CenterWidth, 1);
	GuiSkinCombo.WinLeft = CenterPos;
	GuiSkinCombo.EditBoxWidth = 100;
*/
}

function Notify(UWindowDialogControl C, byte E)
{
	Super.Notify(C, E);

	switch(E)
	{
	case DE_Click:
		switch(C)
		{
		case DriverButton:
			DriverChange();
			break;
		}
		break;
	case DE_Change:
		switch(C)
		{
		case ResolutionCombo:
		case ColorDepthCombo:
			SettingsChanged();
			break;
		case TextureDetailCombo:
			TextureDetailChanged();
			break;	
		case SkinDetailCombo:
			SkinDetailChanged();
			break;
		case BrightnessSlider:
			BrightnessChanged();
			break;
//		case DetailTexturesCheck:
//			DetailTexturesChanged();
//			break;
		case MLODStrengthSlider:
			MLODStrengthChanged();
			break;
		case EnableMLODCheck:
			EnableMLODChanged();
			break;
		case ShadowCheck:
			ShadowCheckChanged();
			break;
		case DecalCheck:
			DecalCheckChanged();
			break;
		}
		break;
	}
}

/*
 * Message Crackers
 */

function ShadowCheckChanged()
{
	if( ShadowCheck.bChecked )
		GetPlayerOwner().ConsoleCommand("set ini:Engine.Engine.ViewportManager ProjectedShadows 1");
	else
		GetPlayerOwner().ConsoleCommand("set ini:Engine.Engine.ViewportManager ProjectedShadows 0");
}

function DecalCheckChanged()
{
	if( DecalCheck.bChecked )
		GetPlayerOwner().ConsoleCommand("set ini:Engine.Engine.ViewportManager Decals 1");
	else
		GetPlayerOwner().ConsoleCommand("set ini:Engine.Engine.ViewportManager Decals 0");
}

function DetailTexturesChanged()
{
	GetPlayerOwner().ConsoleCommand("ToggleDetailTextures");
	DetailTexturesCheck.bChecked = bool( GetPlayerOwner().ConsoleCommand("GetDetailTextures") );
}

function DriverChange()
{
	ConfirmDriver = MessageBox(ConfirmDriverTitle, ConfirmDriverText, MB_YesNo, MR_No);
}

function SettingsChanged()
{
	local string NewSettings;

	if(bInitialized)
	{
		OldSettings = GetPlayerOwner().ConsoleCommand("GetCurrentRes")$"x"$GetPlayerOwner().ConsoleCommand("GetCurrentColorDepth");
		NewSettings = ResolutionCombo.GetValue()$"x"$ColorDepthCombo.GetValue2();

		if(NewSettings != OldSettings)
		{
			GetPlayerOwner().ConsoleCommand("SetRes "$NewSettings);
			LoadAvailableSettings();
			ConfirmSettings = MessageBox(ConfirmSettingsTitle, ConfirmSettingsText, MB_YesNo, MR_No, MR_None, 10);
		}
	}
}

function MessageBoxDone(UWindowMessageBox W, MessageBoxResult Result)
{
	if(W == ConfirmSettings)
	{
		ConfirmSettings = None;
		if(Result != MR_Yes)
		{
			GetPlayerOwner().ConsoleCommand("SetRes "$OldSettings);
			LoadAvailableSettings();			
			MessageBox(ConfirmSettingsCancelTitle, ConfirmSettingsCancelText, MB_OK, MR_OK, MR_OK);
		}
	}
	else
	if(W == ConfirmDriver)
	{
		ConfirmDriver = None;
		if(Result == MR_Yes)
		{
			GetParent(class'UWindowFramedWindow').Close();
			Root.Console.CloseUWindow();
			GetPlayerOwner().ConsoleCommand("RELAUNCH -changevideo");
		}
	}
}

function TextureDetailChanged()
{
	if(bInitialized)
	{
		GetPlayerOwner().ConsoleCommand("set ini:Engine.Engine.ViewportManager TextureDetail "$TextureDetailCombo.GetValue2());
	}
}

function SkinDetailChanged()
{
	if(bInitialized)
	{
		GetPlayerOwner().ConsoleCommand("set ini:Engine.Engine.ViewportManager SkinDetail "$SkinDetailCombo.GetValue2());
	}
}

function BrightnessChanged()
{
	if(bInitialized)
	{
		GetPlayerOwner().ConsoleCommand("set ini:Engine.Engine.ViewportManager Brightness "$( (BrightnessSlider.Value-1) / 10));
		GetPlayerOwner().ConsoleCommand("FLUSH");
	}
}

function MLODStrengthChanged()
{
	if(bInitialized)
	{
		GetPlayerOwner().ConsoleCommand("MLOD "$(MLODStrengthSlider.Value / 10));
	}
}

function EnableMLODChanged()
{
	if(bInitialized)
	{
		if(EnableMLODCheck.bChecked)
			GetPlayerOwner().ConsoleCommand("MLMODE 1");
		else
			GetPlayerOwner().ConsoleCommand("MLMODE 0");
	}
}

function SaveConfigs()
{
	GetPlayerOwner().SaveConfig();
	Root.Console.SaveConfig();
	Super.SaveConfigs();
//	if(GuiSkinCombo.GetValue2() != Root.LookAndFeelClass)
//		Root.ChangeLookAndFeel(GuiSkinCombo.GetValue2());
}

