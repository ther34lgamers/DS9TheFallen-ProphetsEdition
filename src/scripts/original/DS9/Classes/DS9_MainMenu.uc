/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_MainMenu
*
*  Author        Michel de Messieres
*
*  Date          99-09-1
*
*  Portability   Platform dependent (unreal)
*
*  Description	 Main Menu for DS9
*********************************************************************************/

class DS9_MainMenu expands DS9_Menu;

//////////////////////////////////////////////////////////////////////////////////////////
//
//	Resources
//
//////////////////////////////////////////////////////////////////////////////////////////

// Border Pieces
#exec TEXTURE IMPORT NAME=BrdrTabRt  FILE=Textures\DS9_UIMainFrameR.pcx	GROUP="DS9_Icons" FLAGS=2 MIPS=OFF
#exec TEXTURE IMPORT NAME=BrdrTabLt  FILE=Textures\DS9_UIMainFrameL.pcx GROUP="DS9_Icons" FLAGS=2 MIPS=OFF
#exec TEXTURE IMPORT NAME=BrdrTabMid FILE=Textures\DS9_UIMainFrame01.pcx GROUP="DS9_Icons" FLAGS=2 MIPS=OFF

#exec TEXTURE IMPORT NAME=Bullet	 FILE=Textures\DS9_UIBullet.pcx	GROUP="DS9_Icons" FLAGS=2 MIPS=OFF

//////////////////////////////////////////////////////////////////////////////////////////
//
//	Global Variables ( Within this Class )
//
//////////////////////////////////////////////////////////////////////////////////////////
var float	TopBorderYPercent;		// percentage top border is from top of screen
var float	BottomBorderYPercent;	// percentage bottom border is from top of screen
var int		AnimationSteps;			// how many frames to close/open
var int		AnimationPhase;			// 0 -> frame open, -steps -> closing, +steps -> opening				

//////////////////////////////////////////////////////////////////////////////////////////
//
//	Functions
//
//////////////////////////////////////////////////////////////////////////////////////////
function BeginPlay()
{
	Super.BeginPlay();

	PlayEnterSound();
}
  
function bool ProcessSelection()
{
	local Menu ChildMenu;

	ChildMenu = None;

	switch( selection )
	{
		case 1:		// New Game
			Level.ServerTravel( "M04_L3.dsm", false );
			Level.ServerTravel( "m4_l3import16.dsm", false );
			Level.ServerTravel( "?Restart", false );
			break;
		case 2:		// Load Game
			// ChildMenu = spawn( class'DS9_LoadGameMenu', owner );
			break;
		case 3:		// Multi-Player
			// ChildMenu = spawn( class'DS9_MultiPlayerMenu', owner );
			break;
		case 4:		// Set Up
			ChildMenu = spawn( class'DS9_OptionsMenu', owner );
			break;
		case 5:		// Credits
			// ChildMenu = spawn( class'DS9_CreditsMenu', owner );
			break;
		case 6:		// Quit
			ChildMenu = spawn( class'DS9_QuitMenu', owner );
			break;
	}

	if ( ChildMenu != None )
	{
		HUD(Owner).MainMenu = ChildMenu;
		ChildMenu.ParentMenu = self;
		ChildMenu.PlayerOwner = PlayerOwner;
	}

	return true;
}

function DrawMenu( canvas Canvas )
{
	local float TextJustifyLine, BulletsJustifyLine, StartY, Spacing, MinY, MaxY;
	local float Scale;

	if ( Canvas == None )
		return;

	Scale = DetermineScaleFactor( Canvas );

  	DrawMenuFrames(Canvas);

	Canvas.DrawColor.r	= 255;
	Canvas.DrawColor.g	= 255;
	Canvas.DrawColor.b	= 255;
	Canvas.bNoSmooth	= True; 
	Canvas.Style		= 2;
//	Canvas.Font			= Canvas.DS9LargeFont;

	MinY = Canvas.ClipY * TopBorderYPercent;
	MaxY = Canvas.ClipY * BottomBorderYPercent;

	Spacing	= ( MaxY - MinY ) / ( MenuLength + 3 ); // +3 to add space at top and bottom
	StartY = MinY + Spacing * 2;
	TextJustifyLine	= ( Canvas.ClipX / 2 ) - ( 100 * Scale );
	BulletsJustifyLine = ( Canvas.ClipX / 2 ) - ( 90 * Scale );

	if ( AnimationPhase == 0 ) // if not 0, it is opening or closing
	{
		DrawBullets( Canvas, BulletsJustifyLine, StartY, Spacing, 0, MenuLength );

		exDrawList( Canvas, 1, StartY, Spacing, TextJustifyLine, 0, MenuLength, 1 );
	}	

	DrawStationImage( Canvas );
}

function DrawStationImage( canvas Canvas )
{
	local float LocX, LocY;

	LocX = Canvas.ClipX / 2;
	LocY = Canvas.ClipY / 4;

	Canvas.SetPos( LocX, LocY );
	// Canvas.DrawIcon( Texture'TempStation', DetermineScaleFactor(Canvas) / 10 );
}

function DrawBullets( canvas Canvas, float StartX, float StartY, float Spacing, int min, int max )
{
	local int i; 

	Canvas.Style = 3;  // STY_Masked

	for (i=min; i< (max); i++ )
	{
		Canvas.SetPos( StartX, StartY+Spacing*i);
		Canvas.DrawIcon( Texture'Bullet', DetermineScaleFactor(Canvas));
	}		
}

function DrawMenuFrames( canvas Canvas )
{
	local float TopY, BottomY, MinY, MaxY, CenterY, PhasePercent;

	if( AnimationPhase != 0 )
		--AnimationPhase;

	CenterY = Canvas.ClipY / 2;
	MinY	= Canvas.ClipY * TopBorderYPercent;
	MaxY	= Canvas.ClipY * BottomBorderYPercent;

	PhasePercent = Abs( AnimationPhase ) / AnimationSteps;

	TopY	= MinY + ( ( CenterY - MinY ) * PhasePercent );
	BottomY = MaxY - ( ( MaxY - CenterY ) * PhasePercent );

	DrawTopMenuFrame( Canvas, TopY);
	DrawBottomMenuFrame( Canvas, BottomY);
}

simulated function DrawTopMenuFrame( canvas Canvas, float offset )
{
	Canvas.Style = 3; // STY_Translucent

	Canvas.SetPos((0.8/5.0)*Canvas.ClipX, offset);
	Canvas.DrawIcon(Texture'BrdrTabLt', DetermineScaleFactor(Canvas));

	Canvas.SetPos((4.0/5.0)*Canvas.ClipX, offset);
	Canvas.DrawIcon(Texture'BrdrTabRt', DetermineScaleFactor(Canvas));
	
	Canvas.SetPos((1.0/5.0)*Canvas.ClipX, offset);
	Canvas.DrawIcon2(Texture'BrdrTabMid', 5.2, 0.95, DetermineScaleFactor(Canvas));

	Canvas.Font = Canvas.DS9BigFont;
	Canvas.SetPos((2.1/5.0)*Canvas.ClipX, offset-3);
	Canvas.DrawText("DS9 - MASTER SYSTEMS CONTROL", False);
}

simulated function DrawBottomMenuFrame( canvas Canvas, float offset )
{
	Canvas.Style = 3; // STY_Translucent

	Canvas.SetPos((0.8/5.0)*Canvas.ClipX, offset);
	Canvas.DrawIcon(Texture'BrdrTabLt', DetermineScaleFactor(Canvas));

	Canvas.SetPos((4.0/5.0)*Canvas.ClipX, offset);
	Canvas.DrawIcon(Texture'BrdrTabRt', DetermineScaleFactor(Canvas));

	Canvas.SetPos((1.0/5.0)*Canvas.ClipX, offset);
	Canvas.DrawIcon2(Texture'BrdrTabMid', 14.86, 0.95, DetermineScaleFactor(Canvas));
}

