//=============================================================================
// DS9_GamepadScrollClient: DS9-on-469e. Scrolls the options' Gamepad page (DS9_GamepadClientWindow), as the other pages.
//=============================================================================
class DS9_GamepadScrollClient extends UWindowScrollingDialogClient;

function GotActivated()
{
	if( ClientArea != None )
		ClientArea.GotActivated();
}

function Created()
{
	ClientClass = class'DS9_GamepadClientWindow';
	FixedAreaClass = None;
	Super.Created();
}

// the page is long (17 buttons): it scrolls inside a window of the other pages' height instead of making the window taller
function GetDesiredDimensions( out float W, out float H )
{
	Super.GetDesiredDimensions( W, H );
	H = FMin( H, 270 );
}
