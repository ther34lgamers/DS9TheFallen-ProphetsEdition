class DS9_VideoScrollClient extends UWindowScrollingDialogClient;

function GotActivated()
{
	if( ClientArea != None )
		ClientArea.GotActivated();
}

function Created()
{
	ClientClass = class'DS9_VideoClientWindow';
	FixedAreaClass = None;//class'UMenuScrollWindowOKArea';
	Super.Created();
}
