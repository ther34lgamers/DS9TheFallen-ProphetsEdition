//=============================================================================
// DS9_GamepadClientWindow: DS9-on-469e. The options' Gamepad page: the pad's state, look speed, invert, dead zone, aim
// assist, vibration and what every pad button does (Engine.DS9Gamepad, saved in User.ini at once). Laid out as the
// game's Video page (labels with the LCARS bullet, DS9_Slider, check boxes, combos).
//=============================================================================
class DS9_GamepadClientWindow extends UMenuPageWindow;

const NUM_SLOTS = 17;
const NUM_CMDS = 26;

var DS9Gamepad Pad;
var bool bInitialized;
var float ControlOffset;

var UWindowLabelControl StatusLabel;
var UWindowCheckbox EnableCheck, InvertCheck, RumbleCheck;
var DS9_Slider LookSlider, DeadSlider;
var UWindowComboControl AimCombo;
var UWindowLabelControl BindHeader;
var UWindowComboControl BindCombo[17];
var UWindowSmallButton DefaultsButton;

var localized string StatusText, NoPadText, EnableText, EnableHelp, InvertText, InvertHelp, RumbleText, RumbleHelp;
var localized string LookText, LookHelp, DeadText, DeadHelp, AimText, AimHelp, AimLevel[4], BindHeaderText, BindHelp;
var localized string DefaultsText, DefaultsHelp, NoneText;
var string Cmd[26];
var localized string CmdName[26];

function Created()
{
	local int i;

	Super.Created();
	if( CTVE_PlayerPawn( GetPlayerOwner() ) != None )
		Pad = CTVE_PlayerPawn( GetPlayerOwner() ).GetGamepad();
	ControlOffset = 10;

	StatusLabel = UWindowLabelControl( CreateControl( class'UWindowLabelControl', 10, ControlOffset, 200, 1 ) );
	StatusLabel.SetFont( F_Normal );
	ControlOffset += 22;

	EnableCheck = AddCheck( EnableText, EnableHelp );
	LookSlider = AddSlider( LookText, LookHelp, 6, 40 );
	InvertCheck = AddCheck( InvertText, InvertHelp );
	DeadSlider = AddSlider( DeadText, DeadHelp, 5, 40 );

	AimCombo = AddCombo( AimText, AimHelp );
	for( i = 0; i < 4; i++ )
		AimCombo.AddItem( AimLevel[i], string( i ) );
	RumbleCheck = AddCheck( RumbleText, RumbleHelp );

	ControlOffset += 6;
	BindHeader = UWindowLabelControl( CreateControl( class'UWindowLabelControl', 10, ControlOffset, 200, 1 ) );
	BindHeader.SetText( BindHeaderText );
	BindHeader.SetFont( F_Normal );
	ControlOffset += 20;
	for( i = 0; i < NUM_SLOTS; i++ )
	{
		BindCombo[i] = AddCombo( "# " $ Caps( class'DS9Gamepad'.static.SlotName( i ) ), BindHelp );
		FillCommands( BindCombo[i] );
	}

	ControlOffset += 6;
	DefaultsButton = UWindowSmallButton( CreateControl( class'UWindowSmallButton', 10, ControlOffset, 64, 16 ) );
	DefaultsButton.SetText( Caps( DefaultsText ) );
	DefaultsButton.SetFont( F_Normal );
	DefaultsButton.SetHelpText( Caps( DefaultsHelp ) );
	ControlOffset += 26;

	LoadSettings();
}

function UWindowCheckbox AddCheck( string Text, string Help )
{
	local UWindowCheckbox C;

	C = UWindowCheckbox( CreateControl( class'UWindowCheckbox', 10, ControlOffset, 200, 1 ) );
	C.SetText( Caps( Text ) );
	C.SetHelpText( Caps( Help ) );
	C.SetFont( F_Normal );
	C.Align = TA_Left;
	ControlOffset += 25;
	return C;
}

function DS9_Slider AddSlider( string Text, string Help, int Min, int Max )
{
	local DS9_Slider S;

	S = DS9_Slider( CreateControl( class'DS9_Slider', 10, ControlOffset, 200, 1 ) );
	S.bNoSlidingNotify = True;
	S.SetRange( Min, Max, 1 );
	S.SetText( Caps( Text ) );
	S.SetHelpText( Caps( Help ) );
	S.SetFont( F_Normal );
	ControlOffset += 25;
	return S;
}

function UWindowComboControl AddCombo( string Text, string Help )
{
	local UWindowComboControl C;

	C = UWindowComboControl( CreateControl( class'UWindowComboControl', 10, ControlOffset, 200, 1 ) );
	C.SetText( Caps( Text ) );
	C.SetHelpText( Caps( Help ) );
	C.SetFont( F_Normal );
	C.SetEditable( False );
	ControlOffset += 25;
	return C;
}

function FillCommands( UWindowComboControl C )
{
	local int i;

	C.AddItem( Caps( NoneText ), "" );
	for( i = 0; i < NUM_CMDS; i++ )
		if( Cmd[i] != "" )
			C.AddItem( Caps( CmdName[i] ), Cmd[i] );
}

function AfterCreate()
{
	Super.AfterCreate();
	DesiredWidth = 220;
	DesiredHeight = ControlOffset;
}

function BeforePaint( Canvas C, float X, float Y )
{
	local int CenterWidth, CenterPos, i;

	Super.BeforePaint( C, X, Y );
	CenterWidth = (WinWidth / 4) * 3;
	CenterPos = (WinWidth - CenterWidth) / 2;

	StatusLabel.SetSize( CenterWidth, 1 ); StatusLabel.WinLeft = CenterPos;
	if( Pad != None && Pad.bConnected )
		StatusLabel.SetText( Caps( StatusText $ " " $ Pad.PadName ) );
	else
		StatusLabel.SetText( Caps( NoPadText ) );
	BindHeader.SetSize( CenterWidth, 1 ); BindHeader.WinLeft = CenterPos;

	EnableCheck.SetSize( CenterWidth - 92 + 16, 1 ); EnableCheck.WinLeft = CenterPos;
	InvertCheck.SetSize( CenterWidth - 92 + 16, 1 ); InvertCheck.WinLeft = CenterPos;
	RumbleCheck.SetSize( CenterWidth - 92 + 16, 1 ); RumbleCheck.WinLeft = CenterPos;
	LookSlider.SetSize( CenterWidth, 1 ); LookSlider.SliderWidth = 92; LookSlider.WinLeft = CenterPos;
	DeadSlider.SetSize( CenterWidth, 1 ); DeadSlider.SliderWidth = 92; DeadSlider.WinLeft = CenterPos;
	AimCombo.SetSize( CenterWidth, 1 ); AimCombo.WinLeft = CenterPos; AimCombo.EditBoxWidth = 92;
	for( i = 0; i < NUM_SLOTS; i++ )
	{
		BindCombo[i].SetSize( CenterWidth, 1 ); BindCombo[i].WinLeft = CenterPos; BindCombo[i].EditBoxWidth = 110;
	}
	DefaultsButton.AutoWidth( C );
	DefaultsButton.WinLeft = CenterPos + CenterWidth - DefaultsButton.WinWidth;
}

function LoadSettings()
{
	local int i, k;

	if( Pad == None )
		return;
	bInitialized = False;
	EnableCheck.bChecked = Pad.bEnabled;
	InvertCheck.bChecked = Pad.bInvertY;
	RumbleCheck.bChecked = Pad.bRumble;
	LookSlider.SetValue( Clamp( int( Pad.LookSpeedYaw / 10 + 0.5 ), 6, 40 ) );
	DeadSlider.SetValue( Clamp( int( Pad.RightDeadzone * 100 + 0.5 ), 5, 40 ) );
	AimCombo.SetSelectedIndex( Pad.AimPreset() );
	for( i = 0; i < NUM_SLOTS; i++ )
	{
		k = BindCombo[i].FindItemIndex2( Pad.ButtonBind[i], True );
		if( k < 0 )
		{
			BindCombo[i].AddItem( Pad.ButtonBind[i], Pad.ButtonBind[i] );      // a command typed into User.ini by hand
			k = BindCombo[i].FindItemIndex2( Pad.ButtonBind[i], True );
		}
		BindCombo[i].SetSelectedIndex( Max( k, 0 ) );
	}
	bInitialized = True;
}

function Notify( UWindowDialogControl C, byte E )
{
	local int i;

	Super.Notify( C, E );
	if( !bInitialized || Pad == None )
		return;
	if( E == DE_Click && C == DefaultsButton )
	{
		Pad.ResetToDefaults();
		Pad.SaveConfig();
		LoadSettings();
		return;
	}
	if( E != DE_Change )
		return;
	switch( C )
	{
		case EnableCheck:
			Pad.bEnabled = EnableCheck.bChecked;
			Pad.ReleaseAll( GetPlayerOwner() );
			break;
		case InvertCheck:
			Pad.bInvertY = InvertCheck.bChecked;
			break;
		case RumbleCheck:
			Pad.bRumble = RumbleCheck.bChecked;
			if( Pad.bRumble )
				Pad.Rumble( 0.5, 0.5, 0.25 );
			break;
		case LookSlider:
			Pad.LookSpeedYaw = LookSlider.Value * 10;
			Pad.LookSpeedPitch = LookSlider.Value * 10 * 2 / 3;
			break;
		case DeadSlider:
			Pad.RightDeadzone = DeadSlider.Value / 100;
			Pad.LeftDeadzone = FMax( 0.1, DeadSlider.Value / 100 + 0.05 );
			break;
		case AimCombo:
			Pad.ApplyAimPreset( AimCombo.GetSelectedIndex() );
			break;
		default:
			for( i = 0; i < NUM_SLOTS; i++ )
				if( C == BindCombo[i] )
					Pad.ButtonBind[i] = BindCombo[i].GetValue2();
	}
	Pad.SaveConfig();
}

defaultproperties
{
      StatusText="# Gamepad:"
      NoPadText="# No gamepad connected"
      EnableText="# Use the gamepad"
      EnableHelp="Off: the pad is ignored."
      LookText="# Look speed"
      LookHelp="How fast the right stick turns you at full tilt."
      InvertText="# Invert look"
      InvertHelp="Push the right stick up to look down."
      DeadText="# Stick dead zone"
      DeadHelp="Stick travel ignored around the centre (raise it if the view drifts)."
      AimText="# Aim assist"
      AimHelp="Slows and pulls the aim near enemies when you aim with the right stick."
      AimLevel(0)="Off"
      AimLevel(1)="Low"
      AimLevel(2)="Standard"
      AimLevel(3)="High"
      RumbleText="# Vibration"
      RumbleHelp="The pad rumbles when you fire and when you are hit."
      BindHeaderText="BUTTONS"
      BindHelp="What this pad button does."
      DefaultsText="Defaults"
      DefaultsHelp="Every gamepad setting back to its default."
      NoneText="(nothing)"
      Cmd(0)="Fire"
      CmdName(0)="Fire"
      Cmd(1)="AltFire"
      CmdName(1)="Alt fire"
      Cmd(2)="Jump"
      CmdName(2)="Jump"
      Cmd(3)="Duck"
      CmdName(3)="Crouch"
      Cmd(4)="Sneaking"
      CmdName(4)="Sneak"
      Cmd(5)="LookAround"
      CmdName(5)="Look around"
      Cmd(6)="CenterView"
      CmdName(6)="Center view"
      Cmd(7)="Walking"
      CmdName(7)="Walk"
      Cmd(8)="Strafe"
      CmdName(8)="Strafe"
      Cmd(9)="ShowObjectives"
      CmdName(9)="Objectives"
      Cmd(10)="NextWeapon"
      CmdName(10)="Next weapon"
      Cmd(11)="PrevWeapon"
      CmdName(11)="Previous weapon"
      Cmd(12)="HolsterWeapon"
      CmdName(12)="Holster weapon"
      Cmd(13)="InventoryActivate"
      CmdName(13)="Use item"
      Cmd(14)="InventoryNext"
      CmdName(14)="Next item"
      Cmd(15)="InventoryPrevious"
      CmdName(15)="Previous item"
      Cmd(16)="UseHealthItem"
      CmdName(16)="Health item"
      Cmd(17)="Tricorder"
      CmdName(17)="Tricorder"
      Cmd(18)="Flashlight"
      CmdName(18)="Flashlight"
      Cmd(19)="Breather"
      CmdName(19)="Breather"
      Cmd(20)="Communicator"
      CmdName(20)="Communicator"
      Cmd(21)="IncreasePhaserFrequency"
      CmdName(21)="Phaser frequency up"
      Cmd(22)="DecreasePhaserFrequency"
      CmdName(22)="Phaser frequency down"
      Cmd(23)="ShowMenu"
      CmdName(23)="Menu"
      Cmd(24)="QuickSave"
      CmdName(24)="Quick save"
      Cmd(25)="QuickLoad"
      CmdName(25)="Quick load"
}
