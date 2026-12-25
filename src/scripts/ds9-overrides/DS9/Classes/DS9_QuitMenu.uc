//=============================================================================
//
//	DS9 Quit Menu
//
//=============================================================================


class DS9_QuitMenu expands DS9_Menu;



//=============================================================================
//
//	Global Variables ( Global to this class )
//
//=============================================================================
var bool bResponse;
var localized string YesSelString;
var localized string NoSelString;


//=============================================================================
//
//	Function Definitions
//
//=============================================================================
function bool ProcessYes()
{
	bResponse = true;
	return true;
}

function bool ProcessNo()
{
	bResponse = false;
	return true;
}

function bool ProcessLeft()
{
	bResponse = !bResponse;
	return true;
}

function bool ProcessRight()
{
	bResponse = !bResponse;
	return true;
}

function bool ProcessSelection()
{
	if( bResponse )
	{
		PlayerOwner.SaveConfig();
		if( Level.Game != None )
			Level.Game.SaveConfig();
		PlayerOwner.ConsoleCommand("Exit");
	}
	else ExitMenu();
}

function DrawMenu( canvas Canvas )
{
	local int StartX, StartY, Spacing, SecSpace;
	
//	DrawBackGround(Canvas, (Canvas.ClipY < 320));
	
	StartX = 0.5 * Canvas.ClipX - 120;
	StartY = 2;
	Spacing = 9;
	Canvas.Font = Canvas.MedFont;
	
	//<NOTE> temp for e3
/*
	Canvas.SetPos(StartX, StartY );
	Canvas.DrawText(MenuList[0], False);	
	Canvas.SetPos(StartX+72, StartY+10 );	
	Canvas.DrawText(MenuList[1], False);	
//	StartX = Max(8, 0.5 * Canvas.ClipX - 116);	
//	Spacing = Clamp(0.04 * Canvas.ClipY, 7, 40);

	Spacing = 9;
	StartX = Canvas.ClipX * ( 1.8/5.0 );
	StartY = 16 + Spacing;
	SecSpace = 2 + Spacing/6;
	Canvas.Font = Canvas.SmallFont;
	
	Canvas.DrawColor.R = 90;
	Canvas.DrawColor.G = 90;
	Canvas.DrawColor.B = 90;
		
	Canvas.SetPos(StartX, StartY);
	Canvas.DrawText(MenuList[2], false);
	Canvas.SetPos(StartX+8, StartY+Spacing);
	Canvas.DrawText(MenuList[3], false);
	Canvas.SetPos(StartX, StartY+Spacing*2+SecSpace);
	Canvas.DrawText(MenuList[4], false);	
	Canvas.SetPos(StartX+8, StartY+Spacing*3+SecSpace);
	Canvas.DrawText(MenuList[5],  false);	
	Canvas.SetPos(StartX+8, StartY+Spacing*4+SecSpace);
	Canvas.DrawText(MenuList[6],  false);		
	Canvas.SetPos(StartX+8, StartY+Spacing*5+SecSpace);
	Canvas.DrawText(MenuList[7],  false);
	
	Canvas.SetPos(StartX, StartY+Spacing*6+SecSpace*2);
	Canvas.DrawText(MenuList[8],  false);
	
	Canvas.SetPos(StartX, StartY+Spacing*7+SecSpace*3);
	Canvas.DrawText(MenuList[9],  false);
	Canvas.SetPos(StartX+8, StartY+Spacing*8+SecSpace*3);
	Canvas.DrawText(MenuList[10],  false);	

	Canvas.SetPos(StartX, StartY+Spacing*9+SecSpace*4);
	Canvas.DrawText(MenuList[11],  false);
	Canvas.SetPos(StartX+8, StartY+Spacing*10+SecSpace*4);
	Canvas.DrawText(MenuList[12],  false);
	Canvas.SetPos(StartX+8, StartY+Spacing*11+SecSpace*4);
	Canvas.DrawText(MenuList[13],  false);		

	Canvas.SetPos(StartX+8, StartY+Spacing*12+SecSpace*5);
	Canvas.DrawText(MenuList[14],  false);	
	Canvas.SetPos(StartX+8, StartY+Spacing*13+SecSpace*5);
	Canvas.DrawText(MenuList[15],  false);
	
	Canvas.SetPos(StartX, StartY+Spacing*14+SecSpace*6);
	Canvas.DrawText(MenuList[16],  false);	

//	Canvas.DrawColor.R = 40;
//	Canvas.DrawColor.G = 60;
//	Canvas.DrawColor.B = 20;
	
	Canvas.SetPos(StartX, StartY+Spacing*15+SecSpace*7);
	Canvas.DrawText(MenuList[17],  false);	
	
	Canvas.SetPos(StartX, StartY+Spacing*16+SecSpace*8);
	Canvas.DrawText(MenuList[18],  false);
*/				
	// draw text
	Canvas.Font = Canvas.MedFont;	
	SetFontBrightness(Canvas, true);
//	StartY = Clamp(StartY+Spacing*17+SecSpace*9, Canvas.ClipY - 66, Canvas.ClipY - 12);

	StartY = Canvas.ClipY * (3.8/5.0);
	StartX = Canvas.ClipX*0.5 - 59;
	Canvas.SetPos(StartX, StartY );
	Canvas.DrawText(MenuTitle, False);
	Canvas.SetPos(StartX + 48, StartY);
	if ( bResponse )
		Canvas.DrawText(YesSelString, False);
	else
		Canvas.DrawText(NoSelString, False);
	Canvas.DrawColor = Canvas.Default.DrawColor;

	// Draw help panel
	DrawHelpPanel(Canvas, float(int(4.7/5.0))*Canvas.ClipY, 228);	// DS9-on-469e: written out as the original compiler built it (469e's UCC picks the other operator)
}

