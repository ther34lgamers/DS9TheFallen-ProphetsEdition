// Michel de Messieres

class DS9_CustomizeScrollClient extends UWindowScrollingDialogClient;

function Created()
{
	ClientClass = class'DS9_CustomizeClientWindow';
	FixedAreaClass = None;
	Super.Created();
}
