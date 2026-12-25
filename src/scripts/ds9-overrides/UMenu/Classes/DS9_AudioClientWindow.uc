// Michel de Messieres

class DS9_AudioClientWindow extends UMenuPageWindow;

// Sound Devices
var UWindowComboControl ProvidersCombo;
var localized string ProvidersText;
var localized string ProvidersHelp;


// Master Volume
var DS9_Slider MasterVolumeSlider;
var localized string MasterVolumeText;
var localized string MasterVolumeHelp;

// SFX Volume
var DS9_Slider SFXVolumeSlider;
var localized string SFXVolumeText;
var localized string SFXVolumeHelp;

// Music Volume
var DS9_Slider MusicVolumeSlider;
var localized string MusicVolumeText;
var localized string MusicVolumeHelp;

// Speech Volume
var DS9_Slider SpeechVolumeSlider;
var localized string SpeechVolumeText;
var localized string SpeechVolumeHelp;

// Use Reverb
var UWindowCheckbox UseReverbCheck;
var localized string UseReverbText;
var localized string UseReverbHelp;

// Use Stereo
var UWindowCheckbox UseStereoCheck;
var localized string UseStereoText;
var localized string UseStereoHelp;

// Reverse Stereo
var UWindowCheckbox ReverseStereoCheck;
var localized string ReverseStereoText;
var localized string ReverseStereoHelp;

// Menu music (DS9-on-469e: Engine.DS9Settings.TitleMusic): the main menu's track, the game's own or a music file of ..\mp3
// or ..\CustomMusic (any other path: `set Engine.DS9Settings TitleMusic <path>` in the console; shown here as it is)
var UWindowComboControl TitleMusicCombo;
var localized string TitleMusicText;
var localized string TitleMusicHelp;
var localized string TitleMusicOriginal;
var localized string TitleMusicCustom;

var float ControlOffset;
var bool bBlockEvents;	// prevent infinite loops

var UWindowMessageBox ChangeProviderFailed;
var localized string ChangeProviderFailedTextA;
var localized string ChangeProviderFailedTextB;

var localized string WarningAboutSoundText;

var bool bWarned;

function Created()
{
	local bool bLowSoundQuality;
	local int MasterVolume, MusicVolume, SFXVolume, SpeechVolume;
	local int ControlWidth, ControlLeft, ControlRight;
	local int CenterWidth, CenterPos;

	Super.Created();

	ControlWidth = WinWidth/2.5;
	ControlLeft = int(WinWidth/2 - ControlWidth)/2;	// DS9-on-469e: written out as the original compiler built it (469e's UCC picks the other operator)
	ControlRight = WinWidth/2 + ControlLeft;

	CenterWidth = int(WinWidth/4)*3;	// DS9-on-469e: written out as the original compiler built it (469e's UCC picks the other operator)
	CenterPos = int(WinWidth - CenterWidth)/2;	// DS9-on-469e: written out as the original compiler built it (469e's UCC picks the other operator)

	bBlockEvents = true;

	ExtraMessageOptions();

	// Master Volume
	MasterVolumeSlider = DS9_Slider(CreateControl(class'DS9_Slider', CenterPos, ControlOffset, CenterWidth, 1));
	MasterVolumeSlider.SetRange(0, 255, 32);
	MasterVolume = int(GetPlayerOwner().ConsoleCommand("get ini:Engine.Engine.AudioDevice MasterVolume"));
	MasterVolumeSlider.SetValue(MasterVolume);
	MasterVolumeSlider.SetText(MasterVolumeText);
	MasterVolumeSlider.SetHelpText(MasterVolumeHelp);
	MasterVolumeSlider.SetFont(F_Normal);
	ControlOffset += 25;

	// SFX Volume
	SFXVolumeSlider = DS9_Slider(CreateControl(class'DS9_Slider', CenterPos, ControlOffset, CenterWidth, 1));
	SFXVolumeSlider.SetRange(0, 255, 32);
	SFXVolume = int(GetPlayerOwner().ConsoleCommand("get ini:Engine.Engine.AudioDevice SFXVolume"));
	SFXVolumeSlider.SetValue(SFXVolume);
	SFXVolumeSlider.SetText(SFXVolumeText);
	SFXVolumeSlider.SetHelpText(SFXVolumeHelp);
	SFXVolumeSlider.SetFont(F_Normal);
	ControlOffset += 25;

	// Music Volume
	MusicVolumeSlider = DS9_Slider(CreateControl(class'DS9_Slider', CenterPos, ControlOffset, CenterWidth, 1));
	MusicVolumeSlider.SetRange(0, 255, 32);
	MusicVolume = int(GetPlayerOwner().ConsoleCommand("get ini:Engine.Engine.AudioDevice MusicVolume"));
	MusicVolumeSlider.SetValue(MusicVolume);
	MusicVolumeSlider.SetText(MusicVolumeText);
	MusicVolumeSlider.SetHelpText(MusicVolumeHelp);
	MusicVolumeSlider.SetFont(F_Normal);
	ControlOffset += 25;

	// Speech Volume
	SpeechVolumeSlider = DS9_Slider(CreateControl(class'DS9_Slider', CenterPos, ControlOffset, CenterWidth, 1));
	SpeechVolumeSlider.SetRange(0, 255, 32);
	SpeechVolume = int(GetPlayerOwner().ConsoleCommand("get ini:Engine.Engine.AudioDevice SpeechVolume"));
	SpeechVolumeSlider.SetValue(SpeechVolume);
	SpeechVolumeSlider.SetText(SpeechVolumeText);
	SpeechVolumeSlider.SetHelpText(SpeechVolumeHelp);
	SpeechVolumeSlider.SetFont(F_Normal);
	ControlOffset += 25;

	// Providers
	ProvidersCombo = UWindowComboControl(CreateControl(class'UWindowComboControl', CenterPos, ControlOffset, CenterWidth, 1));
	ProvidersCombo.SetText(ProvidersText);
	ProvidersCombo.SetHelpText(ProvidersHelp);
	ProvidersCombo.SetFont(F_Normal);
	ProvidersCombo.SetEditable(False);
	ControlOffset += 25;

	// Use Reverb
	UseReverbCheck = UWindowCheckbox(CreateControl(class'UWindowCheckbox', ControlLeft, ControlOffset, ControlWidth, 1));
	UseReverbCheck.bChecked = bool(GetPlayerOwner().ConsoleCommand("get ini:Engine.Engine.AudioDevice UseReverb"));	
	UseReverbCheck.SetText(UseReverbText);
	UseReverbCheck.SetHelpText(UseReverbHelp);
	UseReverbCheck.SetFont(F_Normal);
	UseReverbCheck.Align = TA_Left;
	ControlOffset += 25;

	// Use Stereo
	UseStereoCheck = UWindowCheckbox(CreateControl(class'UWindowCheckbox', ControlLeft, ControlOffset, ControlWidth, 1));
	UseStereoCheck.bChecked = bool(GetPlayerOwner().ConsoleCommand("get ini:Engine.Engine.AudioDevice UseStereo"));	
	UseStereoCheck.SetText(UseStereoText);
	UseStereoCheck.SetHelpText(UseStereoHelp);
	UseStereoCheck.SetFont(F_Normal);
	UseStereoCheck.Align = TA_Left;
	ControlOffset += 25;

	// Use ReverseStereo
	ReverseStereoCheck = UWindowCheckbox(CreateControl(class'UWindowCheckbox', ControlLeft, ControlOffset, ControlWidth, 1));
	ReverseStereoCheck.bChecked = bool(GetPlayerOwner().ConsoleCommand("get ini:Engine.Engine.AudioDevice ReverseStereo"));	
	ReverseStereoCheck.SetText(ReverseStereoText);
	ReverseStereoCheck.SetHelpText(ReverseStereoHelp);
	ReverseStereoCheck.SetFont(F_Normal);
	ReverseStereoCheck.Align = TA_Left;
	ControlOffset += 25;

	// Title music (DS9-on-469e)
	TitleMusicCombo = UWindowComboControl(CreateControl(class'UWindowComboControl', CenterPos, ControlOffset, CenterWidth, 1));
	TitleMusicCombo.SetText(TitleMusicText);
	TitleMusicCombo.SetHelpText(Caps(TitleMusicHelp));
	TitleMusicCombo.SetFont(F_Normal);
	TitleMusicCombo.SetEditable(False);
	ControlOffset += 25;
	LoadTitleMusic();

	LoadAvailableSettings(); // try doing this first

	bBlockEvents = false;
}

function LoadAvailableSettings()
{
	local int P;
	local string ParseString;


	// Load available video drivers and current video driver here.

	ProvidersCombo.Clear();
	ParseString = GetPlayerOwner().ConsoleCommand("GetSoundProviders") $ " ";

	P = InStr(ParseString, " ");
	while (P != -1) 
	{
		ProvidersCombo.AddItem(Left(ParseString, P));
		ParseString = Mid(ParseString, P+1);
		P = InStr(ParseString, " ");
	}

	if( ParseString != "" )
		ProvidersCombo.AddItem( ParseString );

	ProvidersCombo.SetValue(GetPlayerOwner().ConsoleCommand("GetCurrentSoundProvider"));
}

function AfterCreate()
{
	Super.AfterCreate();

	DesiredWidth = 220;
	DesiredHeight = ControlOffset;
}

function ExtraMessageOptions()
{
}

function BeforePaint(Canvas C, float X, float Y)
{
	local int ControlWidth, ControlLeft, ControlRight;
	local int CenterWidth, CenterPos;

	Super.BeforePaint(C, X, Y);

//	ControlWidth = WinWidth/2.5;
//	ControlLeft = (WinWidth/2 - ControlWidth)/2;
//	ControlRight = WinWidth/2 + ControlLeft;

//	CenterWidth = (WinWidth/4)*3;
//	CenterPos = (WinWidth - CenterWidth)/2;


	ControlWidth = WinWidth/2;
	ControlLeft = int(WinWidth/2 - ControlWidth)/2;	// DS9-on-469e: written out as the original compiler built it (469e's UCC picks the other operator)
	ControlRight = WinWidth/2 + ControlLeft;

	CenterWidth = int(WinWidth/4)*3;	// DS9-on-469e: written out as the original compiler built it (469e's UCC picks the other operator)
	CenterPos = int(WinWidth - CenterWidth)/2;	// DS9-on-469e: written out as the original compiler built it (469e's UCC picks the other operator)


	MasterVolumeSlider.SetSize(CenterWidth, 1);
	MasterVolumeSlider.SliderWidth = 92;
	MasterVolumeSlider.WinLeft = CenterPos;

	SFXVolumeSlider.SetSize(CenterWidth, 1);
	SFXVolumeSlider.SliderWidth = 92;
	SFXVolumeSlider.WinLeft = CenterPos;

	MusicVolumeSlider.SetSize(CenterWidth, 1);
	MusicVolumeSlider.SliderWidth = 92;
	MusicVolumeSlider.WinLeft = CenterPos;

	SpeechVolumeSlider.SetSize(CenterWidth, 1);
	SpeechVolumeSlider.SliderWidth = 92;
	SpeechVolumeSlider.WinLeft = CenterPos;

	ProvidersCombo.SetSize(CenterWidth, 1);
	ProvidersCombo.WinLeft = CenterPos;
	ProvidersCombo.EditBoxWidth = 90;

	UseReverbCheck.SetSize(ControlWidth, 1);
	UseReverbCheck.WinLeft = CenterPos;

	UseStereoCheck.SetSize(ControlWidth, 1);
	UseStereoCheck.WinLeft = CenterPos;

	ReverseStereoCheck.SetSize(ControlWidth, 1);
	ReverseStereoCheck.WinLeft = CenterPos;

	TitleMusicCombo.SetSize(CenterWidth, 1);
	TitleMusicCombo.WinLeft = CenterPos;
	TitleMusicCombo.EditBoxWidth = 120;
}

function Notify(UWindowDialogControl C, byte E)
{
	if( bBlockEvents )
		return;

	Super.Notify(C, E);

	switch(E)
	{
	case DE_Change:
		switch(C)
		{
		case MusicVolumeSlider:
			MusicVolumeChanged();
			break;
		case SpeechVolumeSlider:
			SpeechVolumeChanged();
			break;
		case SFXVolumeSlider:
			SFXVolumeChanged();
			break;
		case MasterVolumeSlider:
			MasterVolumeChanged();
			break;
		case UseReverbCheck:
			UseReverbChanged();
			break;
		case UseStereoCheck:
			UseStereoChanged();
			break;
		case ReverseStereoCheck:
			ReverseStereoChanged();
			break;
		case ProvidersCombo:
			SoundProviderChanged();
			break;
		case TitleMusicCombo:
			TitleMusicChanged();
			break;
		}
	}
}

function SoundProviderChanged()
{
	local string oldProvider, tryProvider, newProvider;

	oldProvider = GetPlayerOwner().ConsoleCommand("GetCurrentSoundProvider");

	tryProvider = ProvidersCombo.GetValue();

	GetPlayerOwner().ConsoleCommand("SetSoundProvider " $tryProvider );

	bBlockEvents = true;
	newProvider = GetPlayerOwner().ConsoleCommand("GetCurrentSoundProvider");
	ProvidersCombo.SetValue( newProvider );
	bBlockEvents = false;

	if( newProvider != tryProvider ) // did we fail?
		MessageBox( "", ChangeProviderFailedTextA $ " " $ tryProvider $ " " $ ChangeProviderFailedTextB, MB_OK, MR_Ok );
	else
	{
		if( ! bWarned )
			MessageBox( "", WarningAboutSoundText, MB_OK, MR_Ok );
		bWarned = true;
	}
}

function UseReverbChanged()
{
	GetPlayerOwner().ConsoleCommand("set ini:Engine.Engine.AudioDevice UseReverb "$UseReverbCheck.bChecked);
}

function UseStereoChanged()
{
	GetPlayerOwner().ConsoleCommand("set ini:Engine.Engine.AudioDevice UseStereo "$UseStereoCheck.bChecked);
}

function ReverseStereoChanged()
{
	GetPlayerOwner().ConsoleCommand("set ini:Engine.Engine.AudioDevice ReverseStereo "$ReverseStereoCheck.bChecked);
}

/*
 * Message Crackers
 */

function MasterVolumeChanged()
{
	GetPlayerOwner().ConsoleCommand("set ini:Engine.Engine.AudioDevice MasterVolume "$MasterVolumeSlider.Value );
	GetPlayerOwner().ConsoleCommand("SetMasterVolume "$MasterVolumeSlider.Value );
	GetPlayerOwner().ConsoleCommand("PlaySoundWhenVolumeChanged");
}

function MusicVolumeChanged()
{
	GetPlayerOwner().ConsoleCommand("set ini:Engine.Engine.AudioDevice MusicVolume "$MusicVolumeSlider.Value);
}

function SpeechVolumeChanged()
{
	GetPlayerOwner().ConsoleCommand("set ini:Engine.Engine.AudioDevice SpeechVolume "$SpeechVolumeSlider.Value);
}

function SFXVolumeChanged()
{
	GetPlayerOwner().ConsoleCommand("set ini:Engine.Engine.AudioDevice SFXVolume "$SFXVolumeSlider.Value);
	GetPlayerOwner().ConsoleCommand("PlaySoundWhenVolumeChanged");
}

function SaveConfigs()
{
	GetPlayerOwner().SaveConfig();
	GetPlayerOwner().myHUD.SaveConfig();
	Super.SaveConfigs();
}

// ---- menu music (DS9-on-469e) ----

// "federation_thme" for "../mp3/federation_thme.mp3", "My Song" for "../CustomMusic/My Song.ogg"
function string MusicName( string Path )
{
	local int i;

	i = InStr(Path, "/");
	while( i >= 0 )
	{
		Path = Mid(Path, i + 1);
		i = InStr(Path, "/");
	}
	if( Right(Caps(Path), 4) == ".MP3" || Right(Caps(Path), 4) == ".OGG" || Right(Caps(Path), 4) == ".OGA" || Right(Caps(Path), 4) == ".WAV" )
		Path = Left(Path, Len(Path) - 4);
	else if( Right(Caps(Path), 5) == ".FLAC" )
		Path = Left(Path, Len(Path) - 5);
	return Path;
}

function LoadTitleMusic()
{
	local int i, k;
	local string F, Current;

	// called from Created inside its bBlockEvents section: leaving it to Created matters (clearing it here let
	// LoadAvailableSettings' ProvidersCombo.SetValue reach SoundProviderChanged, whose modal message box took every click)
	TitleMusicCombo.Clear();
	TitleMusicCombo.AddItem(Caps(TitleMusicOriginal), "");
	for( i = 0; i < 500; i++ )
	{
		F = class'Engine.DS9Settings'.static.MusicFile(i);
		if( F == "" )
			break;
		if( InStr(F, "CustomMusic") >= 0 )
			TitleMusicCombo.AddItem(Caps(MusicName(F)) @ Caps(TitleMusicCustom), F);
		else
			TitleMusicCombo.AddItem(Caps(MusicName(F)), F);
	}
	Current = class'Engine.DS9Settings'.default.TitleMusic;
	k = TitleMusicCombo.FindItemIndex2(Current, True);
	if( k >= 0 )
		TitleMusicCombo.SetSelectedIndex(k);
	else
	{
		TitleMusicCombo.AddItem(Caps(MusicName(Current)), Current);     // a path set by hand
		TitleMusicCombo.SetSelectedIndex(TitleMusicCombo.FindItemIndex2(Current, True));
	}
}

function TitleMusicChanged()
{
	local string V;

	V = TitleMusicCombo.GetValue2();
	class'Engine.DS9Settings'.default.TitleMusic = V;
	class'Engine.DS9Settings'.static.StaticSaveConfig();
}

defaultproperties
{
      TitleMusicText="# MENU MUSIC"
      TitleMusicHelp="The music of the main menu: the game's own or a music file (MP3, Ogg, FLAC, WAV) of the game's mp3 folder or of the CustomMusic folder (put your own files there; on Android the setup screen can pick one). Heard the next time the main menu starts."
      TitleMusicOriginal="The game's own"
      TitleMusicCustom="(custom)"
}
