// Michel de Messieres

class DS9_OptionsClientWindow extends UWindowDialogClientWindow
	config;

var UMenuPageControl Pages;
var UWindowSmallCloseButton CloseButton;

var localized string InputTab, ControlsTab, AudioTab, VideoTab, GameTab;
var localized string GamepadTab;	// DS9-on-469e: the Gamepad page (DS9_GamepadClientWindow)

function Created() 
{
	Pages = UMenuPageControl(CreateWindow(class'UMenuPageControl', 0, 0, WinWidth, WinHeight - 48));
	Pages.SetMultiLine(True);
	Pages.AddPage(GameTab, class'DS9_GameOptionsScrollClient');
	Pages.AddPage(VideoTab, class'DS9_VideoScrollClient');
	Pages.AddPage(AudioTab, class'DS9_AudioScrollClient');
	Pages.AddPage(ControlsTab, class'DS9_CustomizeScrollClient');
	Pages.AddPage(GamepadTab, class'DS9_GamepadScrollClient');	// DS9-on-469e
	Pages.AddPage(InputTab, class'DS9_InputOptionsScrollClient');
	CloseButton = UWindowSmallCloseButton(CreateControl(class'UWindowSmallCloseButton', WinWidth-56, WinHeight-24, 48, 16));
	Super.Created();
}

function Resized()
{
	Pages.WinWidth = WinWidth;
	Pages.WinHeight = WinHeight - 24;	// OK, Cancel area
	CloseButton.WinLeft = WinWidth-52;
	CloseButton.WinTop = WinHeight-20;
}

function Paint(Canvas C, float X, float Y)
{
	local Texture T;

	T = GetLookAndFeelTexture();
	DrawUpBevel( C, 0, LookAndFeel.TabUnselectedM.H, WinWidth, WinHeight-LookAndFeel.TabUnselectedM.H, T);
}

function GetDesiredDimensions(out float W, out float H)
{	
	Super(UWindowWindow).GetDesiredDimensions(W, H);
	H += 30;
	W += 50;
}

defaultproperties
{
      GamepadTab="GAMEPAD"
}
