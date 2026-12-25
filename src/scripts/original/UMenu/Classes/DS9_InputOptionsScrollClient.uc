// Michel de Messieres

class DS9_InputOptionsScrollClient extends UWindowScrollingDialogClient;

function Created()
{
	ClientClass = class'DS9_InputOptionsClientWindow';	
	FixedAreaClass = None;
	Super.Created();
}
