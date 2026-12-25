//////////////////////////////////////////////////////////////////////////////////////////
//
//   DS9 Menu System
//
//
//
// This file contains the basic common controls for all menus
// All DS9 menus are derived from this menu class
// ie-> DS9_MainMenu will expand DS9_Menu
//
// All controls, such as sliders,etc.. should be placed in this file so that the sub menus 
// can use these controls
//
//////////////////////////////////////////////////////////////////////////////////////////

class DS9_Menu expands CTV_Menu;



simulated function MENUSetup(canvas Canvas)
{
	Canvas.SpaceX=0;
	Canvas.bNoSmooth = True;
	Canvas.DrawColor.r = 255;
	Canvas.DrawColor.g = 255;
	Canvas.DrawColor.b = 255;
//	Canvas.Font = Font'LargeFont';
}
  
simulated function PlaySelectSound()
{
}

simulated function PlayModifySound()
{
}

simulated function PlayEnterSound()
{
}

simulated function DrawMenuBackground()
{
}


