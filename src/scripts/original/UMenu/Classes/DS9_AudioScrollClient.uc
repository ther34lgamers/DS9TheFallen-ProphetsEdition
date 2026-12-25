// Michel de Messieres

class DS9_AudioScrollClient extends UWindowScrollingDialogClient;

function Created()
{
	ClientClass = class'DS9_AudioClientWindow';	
	FixedAreaClass = None;
	Super.Created();
}
