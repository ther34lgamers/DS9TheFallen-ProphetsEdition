class UMenuConsoleWindow extends UWindowConsoleWindow;

function Created() 
{
	Super.Created();

	UWindowConsoleClientWindow(ClientArea).TextArea.Font = F_Bold; // used bold tag to get console font
}

function Close(optional bool bByParent)
{
	Super.Close(bByParent);

	if(Root.bQuickKeyEnable)
		Root.Console.CloseUWindow();
} 
