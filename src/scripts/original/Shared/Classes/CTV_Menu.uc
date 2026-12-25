
/////////////////////////////////////////////////////////////////////////////////////////
//
//	Collective Common Menu Controls
//
//		All code within this class is shared between Aeon Flux and DS9
//      All code needs to be generic and commonly used functions that
//		are required by both games need to be placed here
//
/////////////////////////////////////////////////////////////////////////////////////////

class CTV_Menu expands Menu;


/////////////////////////////////////////////////////////////////////////////////////////
//
//	Resources
//
/////////////////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////////////////
//
//	Global Variables ( Global to this class ) 
//
/////////////////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////////////////
//
//	Function Definitions
//
/////////////////////////////////////////////////////////////////////////////////////////
//	Function handles text output of lists, specifically MenuList[]
//		allows for text to be 1) Right Justified, 2) Centered, 3) Left Justified   (JustifyType = 1..3)
//		allows for a range within menu list to be output						   (RangeMin >= 0, RangeMax < Menulength)
//		
simulated function exDrawList( 
	canvas Canvas, 
	int JustifyType, 
	float StartY, 
	float Spacing, 
	float JustifyLine, 
	int RangeMin, 
	int RangeMax,
	int Highlight )
{
	local int i;
	local float lenX, lenY;

	local float Scale;
	Scale = DetermineScaleFactor( Canvas );

	if( Scale < 1 )
		Scale = 1;

	if ( JustifyType > 3 || JustifyType < 1 )
	{
		log("ERROR: exDrawList(CTV_Menu.uc) - Illegal Justify Type ");
		return;
	}


	for ( i=(RangeMin); i<=(RangeMax); i++)
	{
		if ( HighLight == 1 )
			SetFontBrightness(Canvas, (i==Selection-1));
		else
			SetFontBrightness(Canvas, false);

		Canvas.Style = 1; //STY_Normal
		lenX = 0;
		lenY = 0;
		Canvas.StrLen(MenuList[i+1], lenX, lenY);

		lenX *= Scale;
		
		switch( JustifyType )
		{
			// Right Justify Text
			case 1:
				Canvas.SetPos(JustifyLine-lenX, StartY+Spacing*i);
				break;
			// Centered Text
			case 2:
				lenX /= 2;
				Canvas.SetPos(JustifyLine-lenX, StartY+Spacing*i);
				break;
			// Left Justified Text
			case 3:
				Canvas.SetPos(JustifyLine, StartY+Spacing*i);
				break;
		}
		Canvas.DrawScaledText(MenuList[i+1], Scale );
	}

	Canvas.DrawColor = Canvas.Default.DrawColor;
}

simulated function float DetermineScaleFactor( canvas Canvas )
{
	if ( Canvas.ClipX == 800.0 && Canvas.ClipY == 600.0 )
		return( 1.0 );
	else 
		return( Canvas.ClipX / 800.0 );
}

simulated function float DetermineSpacingScaleFactor( canvas Canvas )
{
	if ( Canvas.ClipX == 640.0 && Canvas.ClipY == 480.0 )
		return( 1.0 );
	else
		return ( Canvas.ClipX / 640.0 );
}

function DrawList(canvas Canvas, bool bLargeFont, int Spacing, int StartX, int StartY)
{
	local int i;

//	if ( bLargeFont )
//	{
//		if ( Spacing < 30 )
//		{
//			StartX += 0.5 * ( 0.5 * Canvas.ClipX - StartX);
//			Canvas.Font = Canvas.BigFont;
//		}
//		else
//			Canvas.Font = Canvas.LargeFont;
//	}
//	else
//		Canvas.Font = Canvas.MedFont;

	for (i=0; i< (MenuLength); i++ )
	{
		SetFontBrightness(Canvas, (i == Selection - 1) );
		Canvas.SetPos(StartX, StartY + Spacing * i);
		Canvas.DrawText(MenuList[i + 1], false);
	}
	Canvas.DrawColor = Canvas.Default.DrawColor;
}
 
function DrawHelpPanel(canvas Canvas, int StartY, int XClip)
{
	local int StartX;

	if ( Canvas.ClipY < 92 + StartY )
		return;
	else
	{
		StartX = 0.5 * Canvas.ClipX - 128;
		StartY = Canvas.ClipY - 92;
	}

	Canvas.bCenter = false;
	Canvas.Font = Canvas.MedFont;
	Canvas.SetOrigin(StartX + 18, StartY);
	Canvas.SetClip(XClip,128);
	Canvas.SetPos(0,0);
	Canvas.Style = 1;
	SetFontBrightness(Canvas, true);	
	if ( Selection < 20 )
		Canvas.DrawText(HelpMessage[Selection], False);	
	SetFontBrightness(Canvas, false);
}


