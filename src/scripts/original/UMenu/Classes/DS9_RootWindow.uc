// Michel de Messieres

class DS9_RootWindow extends UMenuRootWindow;
    
function Paint(Canvas C, float MouseX, float MouseY)
{
	if(Console.bNoDrawWorld)
	{
		DrawStretchedTexture(C, 0, 0, WinWidth, WinHeight, Texture'MenuBlack');

		if (Console.bBlackOut)
			return;
	}
}	     

