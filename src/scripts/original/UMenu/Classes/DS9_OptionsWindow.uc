// Michel de Messieres

class DS9_OptionsWindow extends UMenuOptionsWindow;

var DS9_Console parentConsole;

function Close(optional bool bByParent)
{
	Super.Close( bByParent );

	// tell the console to turn off menu bar and return to main menu
	if( parentConsole != None )
		parentConsole.PrefsWereClosed();
}

