// Michel de Messieres

class DS9_GameOptionsScrollClient extends UWindowScrollingDialogClient;

function Created()
{
	ClientClass = class'DS9_GameOptionsClientWindow';	
	FixedAreaClass = None;
	Super.Created();
}
