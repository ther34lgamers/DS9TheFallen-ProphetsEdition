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

// Full screen or a window (DS9-on-469e: Windows; DS9Fullscreen.h remembers it)
var UWindowCheckbox FullscreenCheck;
var localized string FullscreenText;
var localized string FullscreenHelp;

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

// Shadow darkness (DS9-on-469e: new; the switch and the darkness live in Engine.DS9Settings)
var DS9_Slider ShadowIntensitySlider;
var localized string ShadowIntensityText;
var localized string ShadowIntensityHelp;

// Menu size and HUD size (DS9-on-469e: Engine.DS9Settings.MenuScale / HUDScale). Sliders: a mouse or a touch drags or
// clicks them, the keyboard's and the gamepad's left/right step the focused one.
var DS9_Slider MenuSizeSlider;
var localized string MenuSizeText;
var localized string MenuSizeHelp;
var localized string AutoText;
var DS9_Slider HudSizeSlider;
var localized string HudSizeText;
var localized string HudSizeHelp;
var localized string ClassicText;

// Mesh lighting (DS9-on-469e: Engine.DS9Settings.bSoftMeshLight / MeshLightSoftness / MeshLightFill; applied at once)
var UWindowCheckbox MeshLightCheck;
var localized string MeshLightText;
var localized string MeshLightHelp;
var DS9_Slider MeshSoftnessSlider;
var localized string MeshSoftnessText;
var localized string MeshSoftnessHelp;
var DS9_Slider MeshFillSlider;
var localized string MeshFillText;
var localized string MeshFillHelp;

// Soft shadows, materials, and the render device's own options (DS9-on-469e: new). The device options are shown when the
// device in use has the property (DeviceHas): XOpenGL (Windows, Linux) and NabGpuDrv (Android) have most of them.
var UWindowCheckbox SoftShadowCheck;
var localized string SoftShadowText;
var localized string SoftShadowHelp;
var UWindowCheckbox MaterialsCheck;
var localized string MaterialsText;
var localized string MaterialsHelp;
var UWindowCheckbox LargerCheck;                     // DS9-on-469e: the larger textures (Engine.DS9Settings.bLargerTextures)
var localized string LargerText;
var localized string LargerHelp;
var UWindowCheckbox BlinkCheck;                      // DS9-on-469e: blinks and nods at the 30 or 60 fps rate (Engine.DS9Settings.bBlinkAt30)
var localized string BlinkText;
var localized string BlinkHelp;
var DS9_Slider ReliefSlider;
var localized string ReliefText;
var localized string ReliefHelp;
var DS9_Slider ReflectSlider;
var localized string ReflectText;
var localized string ReflectHelp;
var UWindowComboControl ModelCombo;
var localized string ModelText;
var localized string ModelHelp;
var localized string ModelNames[3];
var UWindowComboControl AACombo;
var localized string AAText;
var localized string AAHelp;
var UWindowComboControl AnisoCombo;
var localized string AnisoText;
var localized string AnisoHelp;
var UWindowComboControl VSyncCombo;
var localized string VSyncText;
var localized string VSyncHelp;
var localized string VSyncNames[3];
var localized string OffText;

// Pixel lighting (DS9-on-469e): the options of the GPU renderers' forks, XOpenGLDrvEX (desktop) and AXOpenGLDrv (Android),
// which light characters and objects per pixel (docs/XOPENGLDRVEX.md, docs/AXOPENGLDRV.md). They are the device's own config
// settings, which it reads every frame; another device has none and the rows are left out. Sliders count steps of PixelSteps.
var UWindowCheckbox PixelCheck;
var DS9_Slider PixelSliders[5];
var UWindowSmallButton PixelDefaultsButton;
var localized string PixelText, PixelShortText, PixelHelp, PixelDefaultsText, PixelDefaultsHelp;
var localized string PixelNames[5], PixelHelps[5];
var string PixelProps[5];
var float PixelSteps[5], PixelDefaults[5];
var int PixelMaxs[5];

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
	ControlLeft = int(WinWidth/2 - ControlWidth)/2;	// DS9-on-469e: written out as the original compiler built it (469e's UCC picks the other operator)
	ControlRight = WinWidth/2 + ControlLeft;

	CenterWidth = int(WinWidth/4)*3;	// DS9-on-469e: written out as the original compiler built it (469e's UCC picks the other operator)
	CenterPos = int(WinWidth - CenterWidth)/2;	// DS9-on-469e: written out as the original compiler built it (469e's UCC picks the other operator)
	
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
	// DS9-on-469e: no driver change from here. The button ran RELAUNCH -changevideo (the Windows driver dialog): 469e on Linux
	// restarts with the same device and on Android the relaunched engine would leave the app. The renderer is chosen on the
	// app's setup screen (Android) or in DS9.ini (GameRenderDevice); the label keeps showing the current one.
	DriverButton.HideWindow();

	ControlOffset += 25;


	// Resolution
	ResolutionCombo = UWindowComboControl(CreateControl(class'UWindowComboControl', CenterPos, ControlOffset, CenterWidth, 1));
	ResolutionCombo.SetText(Caps(ResolutionText));
	ResolutionCombo.SetHelpText(Caps(ResolutionHelp));
	ResolutionCombo.SetFont(F_Normal);
	ResolutionCombo.SetEditable(False);
	ControlOffset += 25;

	// DS9-on-469e: full screen or a window (Windows)
	if( InStr(Caps(GetPlayerOwner().ConsoleCommand("get ini:Engine.Engine.ViewportManager Class")), "WINDRV.") >= 0 )
		FullscreenCheck = AddCheck(FullscreenText, FullscreenHelp, ControlLeft, ControlWidth);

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

	// Shadow darkness (DS9-on-469e): 0 to 3 in tenths, 1 = the original's
	ShadowIntensitySlider = DS9_Slider(CreateControl(class'DS9_Slider', CenterPos, ControlOffset, CenterWidth, 1));
	ShadowIntensitySlider.bNoSlidingNotify = True;
	ShadowIntensitySlider.SetRange(0, 30, 1);
	ShadowIntensitySlider.SetText(Caps(ShadowIntensityText));
	ShadowIntensitySlider.SetHelpText(Caps(ShadowIntensityHelp));
	ShadowIntensitySlider.SetFont(F_Normal);
	ControlOffset += 25;

	// Menu size (DS9-on-469e): 0 = automatic, 1..12 = 1.0, 1.25 .. 3.75
	MenuSizeSlider = DS9_Slider(CreateControl(class'DS9_Slider', CenterPos, ControlOffset, CenterWidth, 1));
	MenuSizeSlider.bNoSlidingNotify = True;
	MenuSizeSlider.SetRange(0, 12, 1);
	MenuSizeSlider.SetHelpText(Caps(MenuSizeHelp));
	MenuSizeSlider.SetFont(F_Normal);
	ControlOffset += 25;

	// HUD size (DS9-on-469e): 0..10 = 0.75, 0.875 .. 2.0
	HudSizeSlider = DS9_Slider(CreateControl(class'DS9_Slider', CenterPos, ControlOffset, CenterWidth, 1));
	HudSizeSlider.bNoSlidingNotify = True;
	HudSizeSlider.SetRange(0, 10, 1);
	HudSizeSlider.SetHelpText(Caps(HudSizeHelp));
	HudSizeSlider.SetFont(F_Normal);
	ControlOffset += 25;

	// Mesh lighting (DS9-on-469e): soft or the engine's own; softness 0..20 = 0 .. 1.0, fill 0..30 = 0 .. 0.30
	MeshLightCheck = UWindowCheckbox(CreateControl(class'UWindowCheckbox', ControlLeft, ControlOffset, ControlWidth, 1));
	MeshLightCheck.SetText(MeshLightText);
	MeshLightCheck.SetHelpText(MeshLightHelp);
	MeshLightCheck.SetFont(F_Normal);
	MeshLightCheck.Align = TA_Left;
	ControlOffset += 25;

	MeshSoftnessSlider = DS9_Slider(CreateControl(class'DS9_Slider', CenterPos, ControlOffset, CenterWidth, 1));
	MeshSoftnessSlider.bNoSlidingNotify = True;
	MeshSoftnessSlider.SetRange(0, 20, 1);
	MeshSoftnessSlider.SetHelpText(Caps(MeshSoftnessHelp));
	MeshSoftnessSlider.SetFont(F_Normal);
	ControlOffset += 25;

	MeshFillSlider = DS9_Slider(CreateControl(class'DS9_Slider', CenterPos, ControlOffset, CenterWidth, 1));
	MeshFillSlider.bNoSlidingNotify = True;
	MeshFillSlider.SetRange(0, 30, 1);
	MeshFillSlider.SetHelpText(Caps(MeshFillHelp));
	MeshFillSlider.SetFont(F_Normal);
	ControlOffset += 25;

	// Model detail, soft shadows, materials (DS9-on-469e)
	ModelCombo = AddCombo(ModelText, ModelHelp, CenterPos, CenterWidth);
	ModelCombo.AddItem(ModelNames[0], "0");
	ModelCombo.AddItem(ModelNames[1], "1");
	ModelCombo.AddItem(ModelNames[2], "2");
	SoftShadowCheck = AddCheck(SoftShadowText, SoftShadowHelp, ControlLeft, ControlWidth);
	MaterialsCheck = AddCheck(MaterialsText, MaterialsHelp, ControlLeft, ControlWidth);
	LargerCheck = AddCheck(LargerText, LargerHelp, ControlLeft, ControlWidth);
	BlinkCheck = AddCheck(BlinkText, BlinkHelp, ControlLeft, ControlWidth);

	// The render device's own options (DS9-on-469e); relief and reflections 0..30 = 0 .. 3.0 in tenths
	if( DeviceHas("BumpIntensity") )
	{
		ReliefSlider = AddSlider(0, 30, ReliefHelp, CenterPos, CenterWidth);
		ReflectSlider = AddSlider(0, 30, ReflectHelp, CenterPos, CenterWidth);
	}
	if( DeviceHas("NumAASamples") )
	{
		AACombo = AddCombo(AAText, AAHelp, CenterPos, CenterWidth);
		AACombo.AddItem(OffText, "0");
		AACombo.AddItem("2x", "2");
		AACombo.AddItem("4x", "4");
		AACombo.AddItem("8x", "8");
	}
	if( DeviceHas("MaxAnisotropy") )
	{
		AnisoCombo = AddCombo(AnisoText, AnisoHelp, CenterPos, CenterWidth);
		AnisoCombo.AddItem(OffText, "0");
		AnisoCombo.AddItem("2x", "2");
		AnisoCombo.AddItem("4x", "4");
		AnisoCombo.AddItem("8x", "8");
		AnisoCombo.AddItem("16x", "16");
	}
	if( InStr(DeviceGet("UseVSync"), "VS_") >= 0 || DeviceGet("UseVSync") ~= "Off" || DeviceGet("UseVSync") ~= "On" || DeviceGet("UseVSync") ~= "Adaptive" )
	{
		VSyncCombo = AddCombo(VSyncText, VSyncHelp, CenterPos, CenterWidth);
		VSyncCombo.AddItem(VSyncNames[0], "Off");
		VSyncCombo.AddItem(VSyncNames[1], "On");
		VSyncCombo.AddItem(VSyncNames[2], "Adaptive");
	}
	if( DeviceHas("PixelWrap") )
	{
		PixelCheck = AddCheck(PixelText, PixelHelp, ControlLeft, ControlWidth);
		for( i=0; i<5; i++ )
			PixelSliders[i] = AddSlider(0, PixelMaxs[i], PixelHelps[i], CenterPos, CenterWidth);
		PixelDefaultsButton = UWindowSmallButton(CreateControl(class'UWindowSmallButton', CenterPos, ControlOffset, 64, 16));
		PixelDefaultsButton.SetText(Caps(PixelDefaultsText));
		PixelDefaultsButton.SetFont(F_Normal);
		PixelDefaultsButton.SetHelpText(Caps(PixelDefaultsHelp));
		ControlOffset += 25;
	}

	LoadAvailableSettings();
}

// DS9-on-469e: a property of the render device in use ("" or an error text when it has none)
function string DeviceGet( string Prop )
{
	return GetPlayerOwner().ConsoleCommand("get ini:Engine.Engine.GameRenderDevice "$Prop);
}

// whether it has a number of that name (the answer begins with a digit)
function bool DeviceHas( string Prop )
{
	local string S;

	S = Left(DeviceGet(Prop), 1);
	return S != "" && InStr("0123456789", S) >= 0;
}

function DeviceSet( string Prop, string Value )
{
	GetPlayerOwner().ConsoleCommand("set ini:Engine.Engine.GameRenderDevice "$Prop$" "$Value);
}

function UWindowCheckbox AddCheck( string T, string H, int L, int W )
{
	local UWindowCheckbox C;

	C = UWindowCheckbox(CreateControl(class'UWindowCheckbox', L, ControlOffset, W, 1));
	C.SetText(T);
	C.SetHelpText(H);
	C.SetFont(F_Normal);
	C.Align = TA_Left;
	ControlOffset += 25;
	return C;
}

function DS9_Slider AddSlider( int Lo, int Hi, string H, int L, int W )
{
	local DS9_Slider S;

	S = DS9_Slider(CreateControl(class'DS9_Slider', L, ControlOffset, W, 1));
	S.bNoSlidingNotify = True;
	S.SetRange(Lo, Hi, 1);
	S.SetHelpText(Caps(H));
	S.SetFont(F_Normal);
	ControlOffset += 25;
	return S;
}

function UWindowComboControl AddCombo( string T, string H, int L, int W )
{
	local UWindowComboControl C;

	C = UWindowComboControl(CreateControl(class'UWindowComboControl', L, ControlOffset, W, 1));
	C.SetText(Caps(T));
	C.SetHelpText(Caps(H));
	C.SetFont(F_Normal);
	C.SetEditable(False);
	ControlOffset += 25;
	return C;
}

function LoadDeviceSettings()
{
	local string S;
	local int i;

	SoftShadowCheck.bChecked = class'Engine.DS9Settings'.default.bSoftShadows;
	MaterialsCheck.bChecked = class'Engine.DS9Settings'.default.bMaterials;
	LargerCheck.bChecked = class'Engine.DS9Settings'.default.bLargerTextures;
	BlinkCheck.bChecked = class'Engine.DS9Settings'.default.bBlinkAt30;
	ModelCombo.SetSelectedIndex(Clamp(class'Engine.DS9Settings'.default.ModelDetail, 0, 2));
	if( ReliefSlider != None )
	{
		ReliefSlider.SetValue(int(float(DeviceGet("BumpIntensity")) * 10 + 0.5));
		ReflectSlider.SetValue(int(float(DeviceGet("SpecularIntensity")) * 10 + 0.5));
	}
	if( AACombo != None )
	{
		S = string(int(DeviceGet("NumAASamples")));
		if( !bool(DeviceGet("UseAA")) || AACombo.FindItemIndex2(S) < 0 )
			S = "0";
		AACombo.SetSelectedIndex(Max(AACombo.FindItemIndex2(S), 0));
	}
	if( AnisoCombo != None )
		AnisoCombo.SetSelectedIndex(Max(AnisoCombo.FindItemIndex2(string(int(float(DeviceGet("MaxAnisotropy"))))), 0));
	if( VSyncCombo != None )
	{
		S = DeviceGet("UseVSync");
		if( Left(S, 3) ~= "VS_" )
			S = Mid(S, 3);
		VSyncCombo.SetSelectedIndex(Max(VSyncCombo.FindItemIndex2(S, True), 0));
	}
	if( PixelCheck != None )
	{
		PixelCheck.bChecked = bool(DeviceGet("PixelLighting"));
		for( i=0; i<5; i++ )
			PixelSliders[i].SetValue(int(float(DeviceGet(PixelProps[i])) / PixelSteps[i] + 0.5));
		MeshLightLabels();
	}
	DeviceLabels();
}

// "RELIEF  150%", "LIGHT WRAP  100%"
function DeviceLabels()
{
	local string Off;
	local int i;

	if( !MaterialsCheck.bChecked )
		Off = "  (" $ Caps(OffText) $ ")";
	if( ReliefSlider != None )
	{
		ReliefSlider.SetText( Caps( ReliefText ) $ "  " $ int( ReliefSlider.Value * 10 ) $ "%" $ Off );
		ReflectSlider.SetText( Caps( ReflectText ) $ "  " $ int( ReflectSlider.Value * 10 ) $ "%" $ Off );
	}
	if( PixelCheck != None )
	{
		Off = "";
		if( !PixelCheck.bChecked )
			Off = "  (" $ Caps(OffText) $ ")";
		for( i=0; i<5; i++ )
			PixelSliders[i].SetText( Caps( PixelNames[i] ) $ "  " $ int( PixelSliders[i].Value * PixelSteps[i] * 100 + 0.5 ) $ "%" $ Off );
	}
}

// one of the pixel lighting sliders: its index, else -1
function int PixelSliderIndex( UWindowDialogControl C )
{
	local int i;

	if( C != None && PixelCheck != None )
		for( i=0; i<5; i++ )
			if( C == PixelSliders[i] )
				return i;
	return -1;
}

// the Defaults button: the forks' own defaults (docs/XOPENGLDRVEX.md), the switch on
function PixelSetDefaults()
{
	local int i;

	if( PixelCheck == None )
		return;
	DeviceSet("PixelLighting", "True");
	for( i=0; i<5; i++ )
		DeviceSet(PixelProps[i], string(PixelDefaults[i]));
	LoadDeviceSettings();
}

function DeviceChanged( UWindowDialogControl C )
{
	if( !bInitialized )
		return;
	if( C == BlinkCheck )
	{
		class'Engine.DS9Settings'.default.bBlinkAt30 = BlinkCheck.bChecked;
		class'Engine.DS9Settings'.static.StaticSaveConfig();
	}
	else if( C == SoftShadowCheck || C == MaterialsCheck || C == LargerCheck || C == ModelCombo )
	{
		class'Engine.DS9Settings'.default.bLargerTextures = LargerCheck.bChecked;
		class'Engine.DS9Settings'.default.ModelDetail = int(ModelCombo.GetValue2());
		class'Engine.DS9Settings'.default.bSoftShadows = SoftShadowCheck.bChecked;
		class'Engine.DS9Settings'.default.bMaterials = MaterialsCheck.bChecked;
		class'Engine.DS9Settings'.static.StaticSaveConfig();
	}
	else if( C == ReliefSlider )
		DeviceSet("BumpIntensity", string(ReliefSlider.Value / 10));
	else if( C == ReflectSlider )
		DeviceSet("SpecularIntensity", string(ReflectSlider.Value / 10));
	else if( C == AnisoCombo )
	{
		DeviceSet("MaxAnisotropy", AnisoCombo.GetValue2());
		GetPlayerOwner().ConsoleCommand("FLUSH");
	}
	else if( C == AACombo )
	{
		if( AACombo.GetValue2() == "0" )
			DeviceSet("UseAA", "False");
		else
		{
			DeviceSet("NumAASamples", AACombo.GetValue2());
			DeviceSet("UseAA", "True");
		}
	}
	else if( C == VSyncCombo )
		DeviceSet("UseVSync", VSyncCombo.GetValue2());
	else if( C == PixelCheck )
	{
		DeviceSet("PixelLighting", string(PixelCheck.bChecked));
		MeshLightLabels();
	}
	else if( PixelSliderIndex(C) >= 0 )
		DeviceSet(PixelProps[PixelSliderIndex(C)], string(PixelSliders[PixelSliderIndex(C)].Value * PixelSteps[PixelSliderIndex(C)]));
	DeviceLabels();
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
	if( FullscreenCheck != None )
		FullscreenCheck.bChecked = bool(GetPlayerOwner().ConsoleCommand("get ini:Engine.Engine.ViewportManager StartupFullscreen"));

	// DS9-on-469e: Engine.DS9Settings instead of ViewportManager.ProjectedShadows (469e's clients have no such property)
	ShadowCheck.bChecked = class'Engine.DS9Settings'.default.bProjectedShadows;
	ShadowIntensitySlider.SetValue(int(class'Engine.DS9Settings'.default.ShadowIntensity * 10 + 0.5));
	if( class'Engine.DS9Settings'.default.MenuScale <= 0 )
		MenuSizeSlider.SetValue(0);
	else
		MenuSizeSlider.SetValue(int((class'Engine.DS9Settings'.default.MenuScale - 1.0) * 4 + 1.5));
	HudSizeSlider.SetValue(int((class'Engine.DS9Settings'.static.HudFactor() - 0.75) * 8 + 0.5));
	SizeLabels();
	MeshLightCheck.bChecked = class'Engine.DS9Settings'.default.bSoftMeshLight;
	MeshSoftnessSlider.SetValue(int(class'Engine.DS9Settings'.default.MeshLightSoftness * 20 + 0.5));
	MeshFillSlider.SetValue(int(class'Engine.DS9Settings'.default.MeshLightFill * 100 + 0.5));
	MeshLightLabels();
	LoadDeviceSettings();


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
	local int i;

	Super.BeforePaint(C, X, Y);
	SizeLabels();		// DS9-on-469e: the automatic menu size in effect changes with the screen

	// old version
//	ControlWidth = WinWidth/2.5;
//	ControlLeft = (WinWidth/2 - ControlWidth)/2;
//	ControlRight = WinWidth/2 + ControlLeft;

//	CenterWidth = (WinWidth/4)*3;
//	CenterPos = (WinWidth - CenterWidth)/2;

	// new version
	ControlWidth = WinWidth/2;
	ControlLeft = int(WinWidth/2 - ControlWidth)/2;	// DS9-on-469e: written out as the original compiler built it (469e's UCC picks the other operator)
	ControlRight = WinWidth/2 + ControlLeft;

	CenterWidth = int(WinWidth/4)*3;	// DS9-on-469e: written out as the original compiler built it (469e's UCC picks the other operator)
	CenterPos = int(WinWidth - CenterWidth)/2;	// DS9-on-469e: written out as the original compiler built it (469e's UCC picks the other operator)

	DriverLabel.SetSize(CenterWidth-100, 1);
	DriverLabel.WinLeft = CenterPos;

	DriverDesc.SetSize(200, 1);
	DriverDesc.WinLeft = CenterPos + CenterWidth - 92;

	DriverButton.AutoWidth(C);
	DriverButton.WinLeft = CenterPos + CenterWidth - 92;

	ResolutionCombo.SetSize(CenterWidth, 1);
	ResolutionCombo.WinLeft = CenterPos;
	ResolutionCombo.EditBoxWidth = 92;

	if( FullscreenCheck != None )
	{
		FullscreenCheck.SetSize(ControlWidth, 1);
		FullscreenCheck.WinLeft = CenterPos;
		// (Alt+Enter with the page open: the native code sets it)
		FullscreenCheck.bChecked = bool(GetPlayerOwner().ConsoleCommand("get ini:Engine.Engine.ViewportManager StartupFullscreen"));
	}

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

	ShadowIntensitySlider.SetSize(CenterWidth, 1);
	ShadowIntensitySlider.SliderWidth = 92;
	ShadowIntensitySlider.WinLeft = CenterPos;

	MenuSizeSlider.SetSize(CenterWidth, 1);
	MenuSizeSlider.SliderWidth = 92;
	MenuSizeSlider.WinLeft = CenterPos;

	HudSizeSlider.SetSize(CenterWidth, 1);
	HudSizeSlider.SliderWidth = 92;
	HudSizeSlider.WinLeft = CenterPos;

	MeshLightCheck.SetSize(ControlWidth, 1);
	MeshLightCheck.WinLeft = CenterPos;

	MeshSoftnessSlider.SetSize(CenterWidth, 1);
	MeshSoftnessSlider.SliderWidth = 92;
	MeshSoftnessSlider.WinLeft = CenterPos;

	MeshFillSlider.SetSize(CenterWidth, 1);
	MeshFillSlider.SliderWidth = 92;
	MeshFillSlider.WinLeft = CenterPos;

	SoftShadowCheck.SetSize(ControlWidth, 1);
	SoftShadowCheck.WinLeft = CenterPos;
	MaterialsCheck.SetSize(ControlWidth, 1);
	MaterialsCheck.WinLeft = CenterPos;
	LargerCheck.SetSize(ControlWidth, 1);
	LargerCheck.WinLeft = CenterPos;
	BlinkCheck.SetSize(ControlWidth, 1);
	BlinkCheck.WinLeft = CenterPos;
	if( ReliefSlider != None )
	{
		ReliefSlider.SetSize(CenterWidth, 1);
		ReliefSlider.SliderWidth = 92;
		ReliefSlider.WinLeft = CenterPos;
		ReflectSlider.SetSize(CenterWidth, 1);
		ReflectSlider.SliderWidth = 92;
		ReflectSlider.WinLeft = CenterPos;
	}
	PlaceCombo(ModelCombo, CenterPos, CenterWidth);
	PlaceCombo(AACombo, CenterPos, CenterWidth);
	PlaceCombo(AnisoCombo, CenterPos, CenterWidth);
	PlaceCombo(VSyncCombo, CenterPos, CenterWidth);
	if( PixelCheck != None )
	{
		PixelCheck.SetSize(ControlWidth, 1);
		PixelCheck.WinLeft = CenterPos;
		for( i=0; i<5; i++ )
		{
			PixelSliders[i].SetSize(CenterWidth, 1);
			PixelSliders[i].SliderWidth = 92;
			PixelSliders[i].WinLeft = CenterPos;
		}
		PixelDefaultsButton.AutoWidth(C);
		PixelDefaultsButton.WinLeft = CenterPos + CenterWidth - PixelDefaultsButton.WinWidth;
	}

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

function PlaceCombo( UWindowComboControl C, int L, int W )
{
	if( C == None )
		return;
	C.SetSize(W, 1);
	C.WinLeft = L;
	C.EditBoxWidth = 92;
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
		default:
			if( C != None && C == PixelDefaultsButton )
				PixelSetDefaults();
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
		case ShadowIntensitySlider:
			ShadowIntensityChanged();
			break;
		case MenuSizeSlider:
			MenuSizeChanged();
			break;
		case HudSizeSlider:
			HudSizeChanged();
			break;
		case MeshLightCheck:
		case MeshSoftnessSlider:
		case MeshFillSlider:
			MeshLightChanged();
			break;
		case DecalCheck:
			DecalCheckChanged();
			break;
		default:
			if( C != None && (C == SoftShadowCheck || C == MaterialsCheck || C == LargerCheck || C == BlinkCheck || C == ReliefSlider || C == ReflectSlider
				|| C == ModelCombo || C == AACombo || C == AnisoCombo || C == VSyncCombo || C == PixelCheck || PixelSliderIndex(C) >= 0) )
				DeviceChanged(C);
			else if( C != None && C == FullscreenCheck )
				FullscreenChanged();
			break;
		}
		break;
	}
}

/*
 * Message Crackers
 */

// DS9-on-469e: kept in Engine.DS9Settings (the game's ini), which the native shadow code reads
function ShadowCheckChanged()
{
	class'Engine.DS9Settings'.default.bProjectedShadows = ShadowCheck.bChecked;
	class'Engine.DS9Settings'.static.StaticSaveConfig();
}

// DS9-on-469e: the sizes, applied at once (the menu on its next frame) and kept in Engine.DS9Settings
function MenuSizeChanged()
{
	if(bInitialized)
	{
		if( MenuSizeSlider.Value <= 0 )
			class'Engine.DS9Settings'.default.MenuScale = 0;
		else
			class'Engine.DS9Settings'.default.MenuScale = 1.0 + (MenuSizeSlider.Value - 1) / 4.0;
		class'Engine.DS9Settings'.static.StaticSaveConfig();
		SizeLabels();
	}
}

function HudSizeChanged()
{
	if(bInitialized)
	{
		class'Engine.DS9Settings'.default.HUDScale = 0.75 + HudSizeSlider.Value / 8.0;
		class'Engine.DS9Settings'.static.StaticSaveConfig();
		SizeLabels();
	}
}

// The sliders' labels with their values ("MENU SIZE  AUTO (2.0X)", "HUD SIZE  1.25X")
function string SizeString( float F )
{
	local string S;

	S = string( int( F * 100 + 0.5 ) / 100.0 );
	while( Right( S, 1 ) == "0" && InStr( S, "." ) >= 0 )
		S = Left( S, Len( S ) - 1 );
	if( Right( S, 1 ) == "." )
		S = S $ "0";
	return S $ "X";
}

function SizeLabels()
{
	local float Effective;

	Effective = 1.0;
	if( Root.Console != None && Root.Console.MenuScale > 0 )
		Effective = Root.Console.MenuScale;
	if( class'Engine.DS9Settings'.default.MenuScale <= 0 )
		MenuSizeSlider.SetText( Caps( MenuSizeText ) $ "  " $ Caps( AutoText ) $ " (" $ SizeString( Effective ) $ ")" );
	else if( class'Engine.DS9Settings'.default.MenuScale > Effective + 0.01 )		// capped: the screen is too small for it
		MenuSizeSlider.SetText( Caps( MenuSizeText ) $ "  " $ SizeString( class'Engine.DS9Settings'.default.MenuScale ) $ " (" $ SizeString( Effective ) $ ")" );
	else
		MenuSizeSlider.SetText( Caps( MenuSizeText ) $ "  " $ SizeString( class'Engine.DS9Settings'.default.MenuScale ) );
	HudSizeSlider.SetText( Caps( HudSizeText ) $ "  " $ SizeString( class'Engine.DS9Settings'.static.HudFactor() ) );
}

// DS9-on-469e: the mesh lighting curve, applied at once (the native code reads Engine.DS9Settings' defaults)
function MeshLightChanged()
{
	if(bInitialized)
	{
		class'Engine.DS9Settings'.default.bSoftMeshLight = MeshLightCheck.bChecked;
		class'Engine.DS9Settings'.default.MeshLightSoftness = MeshSoftnessSlider.Value / 20.0;
		class'Engine.DS9Settings'.default.MeshLightFill = MeshFillSlider.Value / 100.0;
		class'Engine.DS9Settings'.static.StaticSaveConfig();
		MeshLightLabels();
	}
}

// "MESH SOFTNESS  60%", "SHADOW FILL  8%"; the sliders do nothing with the classic lighting, nor with pixel lighting
function MeshLightLabels()
{
	local string Off;

	if( !MeshLightCheck.bChecked )
		Off = "  (" $ Caps(ClassicText) $ ")";
	else if( PixelCheck != None && PixelCheck.bChecked )
		Off = "  (" $ Caps(PixelShortText) $ ")";
	MeshSoftnessSlider.SetText( Caps( MeshSoftnessText ) $ "  " $ int( MeshSoftnessSlider.Value * 5 ) $ "%" $ Off );
	MeshFillSlider.SetText( Caps( MeshFillText ) $ "  " $ int( MeshFillSlider.Value ) $ "%" $ Off );
}

function ShadowIntensityChanged()
{
	if(bInitialized)
	{
		class'Engine.DS9Settings'.default.ShadowIntensity = ShadowIntensitySlider.Value / 10;
		class'Engine.DS9Settings'.static.StaticSaveConfig();
	}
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

// DS9-on-469e: the window's own switch (as Alt+Enter); the setting first, the page reads it again when the size changes
function FullscreenChanged()
{
	if(bInitialized)
	{
		GetPlayerOwner().ConsoleCommand("set ini:Engine.Engine.ViewportManager StartupFullscreen "$FullscreenCheck.bChecked);
		GetPlayerOwner().ConsoleCommand("TOGGLEFULLSCREEN");
		LoadAvailableSettings();
	}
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

defaultproperties
{
      FullscreenText="# Full Screen"
      FullscreenHelp="Full screen or a window. Alt+Enter switches too."
      ShadowIntensityText="# Shadow Darkness"
      ShadowIntensityHelp="How dark the characters' shadows are."
      MenuSizeText="Menu Size"
      MenuSizeHelp="The size of these option windows. Auto suits the screen's height."
      AutoText="Auto"
      HudSizeText="HUD Size"
      HudSizeHelp="The size of the HUD and the subtitles in play (not of the LCARS menus)."
      ClassicText="Classic"
      MeshLightText="Soft Mesh Lighting"
      MeshLightHelp="Characters and objects shaded softly, without black sides in dim rooms. Off: the original lighting."
      MeshSoftnessText="Mesh Softness"
      MeshSoftnessHelp="How far the light reaches round characters and objects."
      MeshFillText="Shadow Fill"
      MeshFillHelp="How much light the side of a character facing away from the lights still gets."
      SoftShadowText="Soft Shadows"
      SoftShadowHelp="Characters' shadows with soft edges, from all the lights around them, on steps and walls too. Off: the original shadows."
      MaterialsText="Materials"
      MaterialsHelp="Relief and reflections on walls, floors, characters and objects."
      LargerText="Larger Textures"
      LargerHelp="Sharper, more detailed textures made from the game's own. Off: the original textures."
      BlinkText="Blinking at 30 FPS"
      BlinkHelp="Blinks, brow furrows and head nods as often as the original's at 30 fps, at any frame rate. Off: as at 60 fps, twice as often."
      ReliefText="Relief"
      ReliefHelp="How deep the materials' relief looks."
      ReflectText="Reflections"
      ReflectHelp="How bright the materials' highlights are."
      ModelText="Model Detail"
      ModelHelp="Original: models thin out with distance. Full: whole at any distance. Smooth: full, with rounder characters."
      ModelNames(0)="Original"
      ModelNames(1)="Full"
      ModelNames(2)="Smooth"
      AAText="Anti-aliasing"
      AAHelp="Smooth edges. Takes effect at the next start of the game."
      AnisoText="Texture Sharpness"
      AnisoHelp="Anisotropic filtering: sharper floors and walls seen at an angle."
      VSyncText="Vertical Sync"
      VSyncHelp="Whether pictures wait for the screen. Takes effect at the next start of the game."
      VSyncNames(0)="Off"
      VSyncNames(1)="On"
      VSyncNames(2)="Adaptive"
      OffText="Off"
      PixelText="Pixel Lighting"
      PixelShortText="Pixel"
      PixelHelp="Characters and objects lit per pixel by this renderer, instead of the Soft Mesh Lighting above. Turning it off brings that back at the next start of the game."
      PixelNames(0)="Light Wrap"
      PixelNames(1)="Light Fill"
      PixelNames(2)="Hemisphere"
      PixelNames(3)="Highlight"
      PixelNames(4)="Indirect Light"
      PixelHelps(0)="How far a light reaches round a form. 0 is the engine's own curve, with a hard edge to the unlit side."
      PixelHelps(1)="The share of each light that every side of a character or object gets. Higher values lift the shadows."
      PixelHelps(2)="How much more ambient light comes from above than from below."
      PixelHelps(3)="The engine's highlight on characters and objects: a sheen on faces. 0 (the default) leaves it out; 100% is the engine's own."
      PixelHelps(4)="Light bounced off the surroundings: the darkest a character or object gets. Brighter areas are not changed."
      PixelDefaultsText="Pixel Lighting Defaults"
      PixelDefaultsHelp="Sets pixel lighting and its sliders back to their defaults."
      PixelProps(0)="PixelWrap"
      PixelProps(1)="PixelFill"
      PixelProps(2)="PixelHemisphere"
      PixelProps(3)="PixelHighlight"
      PixelProps(4)="PixelIndirect"
      PixelSteps(0)=0.050000
      PixelSteps(1)=0.010000
      PixelSteps(2)=0.025000
      PixelSteps(3)=0.100000
      PixelSteps(4)=0.050000
      PixelMaxs(0)=20
      PixelMaxs(1)=50
      PixelMaxs(2)=20
      PixelMaxs(3)=20
      PixelMaxs(4)=10
      PixelDefaults(0)=1.000000
      PixelDefaults(1)=0.150000
      PixelDefaults(2)=0.175000
      PixelDefaults(3)=0.000000
      PixelDefaults(4)=0.300000
}
