// Michel de Messieres

class DS9_InputOptionsClientWindow extends UMenuPageWindow;

// Joystick
var UWindowCheckbox JoystickCheck;
var localized string JoystickText;
var localized string JoystickHelp;

// Mouse Sensitivity
var DS9_Slider SensitivityEdit;
var localized string SensitivityText;
var localized string SensitivityHelp;

// Invert Mouse
var UWindowCheckbox InvertMouseCheck;
var localized string InvertMouseText;
var localized string InvertMouseHelp;

// Invert Mouse
var UWindowCheckbox InvertJoystickCheck;
var localized string InvertJoystickText;
var localized string InvertJoystickHelp;

// Mouse Speed
var DS9_Slider MouseSlider;
var localized string MouseText;
var localized string MouseHelp;

// Smooth Mouse
var UWindowCheckbox MouseSmoothCheck;
var localized string MouseSmoothText;
var localized string MouseSmoothHelp;

// Dodge
var UWindowCheckbox DodgeCheck;
var localized string DodgeText;
var localized string DodgeHelp;

var float ControlOffset;

var bool bInitialized;

function Created()
{
	local bool bJoystick;
	local int ControlWidth, ControlLeft, ControlRight;
	local int CenterWidth, CenterPos, i;
	local string Sens;

	Super.Created();

	ControlWidth = WinWidth/2.5;
	ControlLeft = int(WinWidth/2 - ControlWidth)/2;	// DS9-on-469e: written out as the original compiler built it (469e's UCC picks the other operator)
	ControlRight = WinWidth/2 + ControlLeft;

	CenterWidth = int(WinWidth/4)*3;	// DS9-on-469e: written out as the original compiler built it (469e's UCC picks the other operator)
	CenterPos = int(WinWidth - CenterWidth)/2;	// DS9-on-469e: written out as the original compiler built it (469e's UCC picks the other operator)

	// Mouse Sensitivity
	SensitivityEdit = DS9_Slider(CreateControl(class'DS9_Slider', ControlLeft, ControlOffset, ControlWidth, 1));
	SensitivityEdit.SetRange(1, 10, 3);
	SensitivityEdit.SetText(Caps(SensitivityText));
	SensitivityEdit.SetHelpText(Caps(SensitivityHelp));
	SensitivityEdit.SetFont(F_Normal);
	SensitivityEdit.Align = TA_Left;
	SensitivityEdit.SetValue( GetPlayerOwner().MouseSensitivity );
	ControlOffset += 25;

	// GUI Mouse speed
	MouseSlider = DS9_Slider(CreateControl(class'DS9_Slider', CenterPos, ControlOffset, CenterWidth, 1));
	MouseSlider.bNoSlidingNotify = True;
	MouseSlider.SetRange(40, 150, 5);
	MouseSlider.SetText(Caps(MouseText));
	MouseSlider.SetHelpText(Caps(MouseHelp));
	MouseSlider.SetFont(F_Normal);
	ControlOffset += 25;

	// Joystick
	JoystickCheck = UWindowCheckbox(CreateControl(class'UWindowCheckbox', ControlLeft, ControlOffset, ControlWidth, 1));
	bJoystick =	bool(GetPlayerOwner().ConsoleCommand("get windrv.windowsclient usejoystick"));
	if (bJoystick)
		JoystickCheck.bChecked = true;
	JoystickCheck.SetText(Caps(JoystickText));
	JoystickCheck.SetHelpText(Caps(JoystickHelp));
	JoystickCheck.SetFont(F_Normal);
	JoystickCheck.Align = TA_Left;
	ControlOffset += 25;

	// Invert Joystick
	InvertJoystickCheck = UWindowCheckbox(CreateControl(class'UWindowCheckbox', ControlLeft, ControlOffset, ControlWidth, 1));
	InvertJoystickCheck.bChecked = bool(GetPlayerOwner().ConsoleCommand("get windrv.windowsclient InvertVertical"));
	InvertJoystickCheck.SetText(Caps(InvertJoystickText));
	InvertJoystickCheck.SetHelpText(Caps(InvertJoystickHelp));
	InvertJoystickCheck.SetFont(F_Normal);
	InvertJoystickCheck.Align = TA_Left;
	ControlOffset += 25;


	// Invert Mouse
	InvertMouseCheck = UWindowCheckbox(CreateControl(class'UWindowCheckbox', ControlLeft, ControlOffset, ControlWidth, 1));
	if (GetPlayerOwner().bInvertMouse)
		InvertMouseCheck.bChecked = true;
	InvertMouseCheck.SetText(Caps(InvertMouseText));
	InvertMouseCheck.SetHelpText(Caps(InvertMouseHelp));
	InvertMouseCheck.SetFont(F_Normal);
	InvertMouseCheck.Align = TA_Left;
	ControlOffset += 25;

	// Mouse Smoothing
	MouseSmoothCheck = UWindowCheckbox(CreateControl(class'UWindowCheckbox', ControlLeft, ControlOffset, ControlWidth, 1));
	MouseSmoothCheck.bChecked = GetPlayerOwner().bMaxMouseSmoothing;
	MouseSmoothCheck.SetText(Caps(MouseSmoothText));
	MouseSmoothCheck.SetHelpText(Caps(MouseSmoothHelp));
	MouseSmoothCheck.SetFont(F_Normal);
	MouseSmoothCheck.Align = TA_Left;
	ControlOffset += 25;

	// Dodging
	DodgeCheck = UWindowCheckbox(CreateControl(class'UWindowCheckbox', ControlLeft, ControlOffset, ControlWidth, 1));
	DodgeCheck.bChecked = (GetPlayerOwner().DodgeClickTime > 0);
	DodgeCheck.SetText(Caps(DodgeText));
	DodgeCheck.SetHelpText(Caps(DodgeHelp));
	DodgeCheck.SetFont(F_Normal);
	DodgeCheck.Align = TA_Left;
	ControlOffset += 25;

	bInitialized = false;
	MouseSlider.SetValue(Root.Console.MouseScale * 100);
	bInitialized = true;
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

	SensitivityEdit.SetSize(CenterWidth, 1);
	SensitivityEdit.SliderWidth = 92;
	SensitivityEdit.WinLeft = CenterPos;

	MouseSlider.SetSize(CenterWidth, 1);
	MouseSlider.SliderWidth = 92;
	MouseSlider.WinLeft = CenterPos;

	JoystickCheck.SetSize(ControlWidth, 1);
	JoystickCheck.WinLeft = CenterPos;

	InvertMouseCheck.SetSize(ControlWidth, 1);
	InvertMouseCheck.WinLeft = CenterPos;

	InvertJoystickCheck.SetSize(ControlWidth, 1);
	InvertJoystickCheck.WinLeft = CenterPos;

	MouseSmoothCheck.SetSize(ControlWidth, 1);
	MouseSmoothCheck.WinLeft = CenterPos;

	DodgeCheck.SetSize(ControlWidth, 1);
	DodgeCheck.WinLeft = CenterPos;

	Super.BeforePaint( C, X, Y );
}

function Notify(UWindowDialogControl C, byte E)
{
	Super.Notify(C, E);
	switch(E)
	{
	case DE_Change:
		switch(C)
		{
		case MouseSlider:
			MouseChanged();
			break;
		case JoystickCheck:
			JoystickChecked();
			break;
		case InvertMouseCheck:
			InvertMouseChecked();
			break;
		case InvertJoystickCheck:
			InvertJoystickChecked();
			break;
		case SensitivityEdit:
			SensitivityChanged();
			break;
		case MouseSmoothCheck:
			MouseSmoothChanged();
			break;
		case DodgeCheck:
			DodgeChecked();
			break;	
		}
	}
}

function MouseChanged()
{
	if(bInitialized)
	{
		Root.Console.MouseScale = (MouseSlider.Value / 100);
		Root.Console.SaveConfig();
	}
}

function JoystickChecked()
{
	if(JoystickCheck.bChecked)
	{
		GetPlayerOwner().ConsoleCommand("set windrv.windowsclient usejoystick 1");
	} else {
		GetPlayerOwner().ConsoleCommand("set windrv.windowsclient usejoystick 0");
	}
}

function DodgeChecked()
{
	if(DodgeCheck.bChecked)
		GetPlayerOwner().ChangeDodgeClickTime(0.25);
	else
		GetPlayerOwner().ChangeDodgeClickTime(-1.0);
}

function InvertMouseChecked()
{
	GetPlayerOwner().bInvertMouse = InvertMouseCheck.bChecked;
}

function InvertJoystickChecked()
{
	if(JoystickCheck.bChecked)
	{
		GetPlayerOwner().ConsoleCommand("set windrv.windowsclient InvertVertical 1");
	} else {
		GetPlayerOwner().ConsoleCommand("set windrv.windowsclient InvertVertical 0");
	}
}

function SensitivityChanged()
{
	GetPlayerOwner().MouseSensitivity = SensitivityEdit.Value;
}

function MouseSmoothChanged()
{
	GetPlayerOwner().bMaxMouseSmoothing = MouseSmoothCheck.bChecked;
}

function SaveConfigs()
{
	GetPlayerOwner().SaveConfig();
	Super.SaveConfigs();
}

