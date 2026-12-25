// Michel de Messieres

class DS9_Console extends WindowConsole;
 
var bool bOpenedPrefs;

// DS9-on-469e: the gamepad in the menus (Engine.DS9Gamepad): the LCARS menu with the D-pad or the left stick, A to choose,
// B or Start to close; in the options window a cursor on the left stick, A to click, B to close; in a cutscene Start
// fast-forwards it as Escape does and A skips the line being spoken. During play CTVE_PlayerPawn.PlayerInput hands the pad
// to the game instead (where A also skips a line while the player is held in a scene).
var float PadRepeatTime;
var int PadLastDir;
var bool bPadClickDown;
var float PadX, PadY, PadClock, PadLastMove;

function CloseUWindow()
{
//	if(!bQuickKeyEnable)
//		Viewport.Actor.SetPause( False );

	bNoDrawWorld = False;
	bQuickKeyEnable = False;
	bUWindowActive = False;
	Viewport.bShowWindowsMouse = False;

	if(Root != None)
		Root.bWindowVisible = False;
	GotoState('');
	Viewport.bSuspendPrecaching = False;
}

state Menuing
{
	function BeginState()
	{
		bQuickKeyEnable = False;
		LaunchUWindow();
		Super.BeginState();
	}
}

function PrefsWereClosed()
{
	bOpenedPrefs = false;

	if( Root != None ) 
		Root.CloseActiveWindow();
}

function OpenPrefs()
{
	local DS9_OptionsWindow theOW;

	if(Root != None)
	{
		theOW = DS9_OptionsWindow(Root.CreateWindow(Class'DS9_OptionsWindow', 100, 100, 200, 200, Root, True));
		theOW.parentConsole = self;
	}
	bOpenedPrefs = true;
	bNoDrawWorld = false;
}

function RenderUWindow( canvas Canvas )
{
	Super.RenderUWindow( Canvas );

	if( !bOpenedPrefs )
		OpenPrefs();
}

event bool KeyEvent( EInputKey Key, EInputAction Action, FLOAT Delta )
{
	local byte k;
	k = Key;

	switch(Action)
	{
	case IST_Press:
		switch(k)
		{
//		case EInputKey.IK_Escape:
//			if (bLocked)
//				return true;
//
	//		bQuickKeyEnable = False;
	//		LaunchUWindow();
	//		return true;
		case ConsoleKey:
			if (bLocked)
				return true;

			bQuickKeyEnable = True;
			LaunchUWindow();
			if(!bShowConsole)
				ShowConsole();
			return true;
		case EInputKey.IK_LeftMouse:		// DS9-on-469e: a touch (the Android app) or a click in the HUD's menus picks the item under it
			if( !bTyping && !bUWindowActive && CTVE_Hud( Viewport.Actor.myHUD ) != None
				&& CTVE_Hud( Viewport.Actor.myHUD ).TouchMenu( Viewport.WindowsMouseX, Viewport.WindowsMouseY ) )
				return true;
			break;
		case EInputKey.IK_Up:
		case EInputKey.IK_Down:
		case EInputKey.IK_Right:
		case EInputKey.IK_Left:
		case EInputKey.IK_Enter:
				if( !bTyping )
				if( Viewport.Actor.myHUD !=None )
					return( Viewport.Actor.myHUD.GetKeyEvent( k ) );
		}
		break;
	}
}
   
function DrawLevelAction( canvas C )
{
	local string BigMessage;
	local float XL, YL, theX, theY;
	local float scale;

	C.Style = 3; // only translucent scaled right
	C.Font = C.Hud_Font_Med_Gold1;

	if ( Viewport.Actor.bShowMenu )
		BigMessage = "";
	else if ( Viewport.Actor.Level.LevelAction == LEVACT_Loading )
		BigMessage = LoadingMessage;
	else if ( Viewport.Actor.Level.LevelAction == LEVACT_Saving )
		BigMessage = SavingMessage;
	else if ( Viewport.Actor.Level.LevelAction == LEVACT_Connecting )
		BigMessage = ConnectingMessage;
	else if ( Viewport.Actor.Level.LevelAction == LEVACT_Precaching )
		BigMessage = PrecachingMessage;
	else if ( Viewport.Actor.Level.Pauser != "" )
		BigMessage = PausedMessage; // Add pauser name?
	
	if ( BigMessage != "" )
	{
		if( Viewport.Actor.Level.Player != None )
		if( Viewport.Actor.Level.Player.myHud != None )
			Viewport.Actor.Level.Player.myHud.DrawLevelAction( BigMessage );
	}
	C.Style = 1;
}

// Add localization to hardcoded strings!!
// Called after rendering the world view.
event PostRender( canvas C )
{
	local int YStart, YEnd, Y, I, J, Line, iLine;

	if(bNoDrawWorld)
	{
		C.SetPos(0,0);
		C.DrawPattern( Texture'Border', C.ClipX, C.ClipY, 1.0 );
	}

	// call overridable "level action" rendering code to draw the "big message"
	DrawLevelAction( C );

	// Draw console text.
	C.SetOrigin(0.0, 0.0);
	if ( ConsoleLines > 0 )
		DrawConsoleView( C );
	else
		DrawSingleView( C );
}


simulated function DrawConsoleView( Canvas C )
{
	local int Y, I, Line;
	local float XL, YL;

	// black background

	// Console is visible; display console view.
	Y = ConsoleLines - 1;
	MsgText[(TopLine + 1 + MaxLines) % MaxLines] = Caps( "(>"@TypedStr );
	for ( I = Scrollback; I < (NumLines + 1); I++ )
	{
		// Display all text in the buffer.
		Line = (TopLine + MaxLines*2 - (I-1)) % MaxLines;
		
		C.Font = C.Hud_Font_Med_Gold1;

		if (( MsgType[Line] == 'Say' ) || ( MsgType[Line] == 'TeamSay' ))
			C.StrLen( MsgPlayer[Line].PlayerName$":"@MsgText[Line], XL, YL );				
		else
			C.StrLen( MsgText[Line], XL, YL );
		
		// Half-space blank lines.
		if ( YL == 0 )
			YL = 5;
			
		Y -= YL;
		if ( (Y + YL) < 0 )
			break;
		C.SetPos(4, Y);
		C.Font = C.MedFont;
		C.Style = 3;	// translucent

		if (( MsgType[Line] == 'Say' ) || ( MsgType[Line] == 'TeamSay' ))
			C.DrawText( Caps( MsgPlayer[Line].PlayerName$":"@MsgText[Line] ), false );
		else
			C.DrawText( Caps( MsgText[Line] ), false );
	}				
}

simulated function DrawSingleView( Canvas C )
{
	local string TypingPrompt;
	local int I, J;
	local float XL, YL;
	local string ShortMessages[4];
	local int ExtraSpace;
	local float scale;
	local float w, h;

	// Console is hidden; display single-line view.

	C.SetOrigin(0.0, 0.0);

	// Ask the HUD to deal with messages.
	if ( Viewport.Actor.myHUD != None )
		if ( Viewport.Actor.myHUD.DisplayMessages(C) )
			return;

	// If the HUD doesn't deal with messages, use the default behavior
//	if (!Viewport.Actor.bShowMenu)
//	{
		if ( bTyping )
		{
			scale = C.ClipX / 800.0;

			if( scale < 1 )
				scale = 1;

			TypingPrompt = Caps( "(>"@TypedStr$"_" );
			C.Font = C.MedFont;
			C.StrLen( TypingPrompt, XL, YL );
			YL += 3;
			YL *= Scale;
	
			// draw a black background first
			C.Style = 1;
			C.SetPos(0, FrameY - ConsoleLines - YL - 2 - 4 * Scale );
			C.DrawPattern( Texture'Border', C.ClipX, C.ClipY, 1.0 );
		
			C.SetPos( 2, FrameY - ConsoleLines - YL - 1 );
			C.Style = 3;
			C.DrawScaledText( TypingPrompt, scale );
			C.Style = 1;
		}
//	}
		
	if ( TextLines > 0 && (!Viewport.Actor.bShowMenu || Viewport.Actor.bShowScores) )
	{
		J = TopLine;
		I = 0;
		while ((I < 4) && (J >= 0))
		{
			if ((MsgText[J] != "") && (MsgTick[J] > 0.0))
			{
				if (MsgType[J] == 'Say') 
					ShortMessages[I] = MsgPlayer[J]$":"@MsgText[J];
				else
					ShortMessages[I] = MsgText[J];
				I++;
			}
			J--;
		}

		J = 0;
		C.Font = C.MedFont;
		for ( I = 0; I < 4; I++ )
		{
			if (ShortMessages[3 - I] != "")
			{
				C.StrLen( ShortMessages[3 - I], XL, YL );

				C.TextSize( ShortMessages[3-I], w, h );

				h -= 2;

				C.Style = 1;
	//			C.SetPos(4, 2 + (10 * J) + (10 * ExtraSpace));
	//			C.DrawPattern( Texture'Border', C.curX + w, C.curY + h, 1.0 );
				C.SetPos(4, 2 + (10 * J) + (10 * ExtraSpace));
				C.DrawText( Caps( ShortMessages[3 - I] ), false );
				if ( YL == 18.0 )
					ExtraSpace++;
				J++;
			}
		}		
	}
}

// DS9-on-469e: the gamepad in the menus (see the variables). The UWindow state's Tick calls this global one.
event Tick( float Delta )
{
	Super.Tick( Delta );
	PadTick( Delta );
}

function PadTick( float Delta )
{
	local CTVE_PlayerPawn P;
	local DS9Gamepad Pad;
	local int Pressed;
	local bool bWin, bMenu, bLetter;

	if( Viewport == None )
		return;
	P = CTVE_PlayerPawn( Viewport.Actor );
	if( P == None || bTyping )
		return;
	bWin = bUWindowActive && Root != None;
	bMenu = P.bShowMenu;
	bLetter = CTVE_Hud( P.myHUD ) != None && CTVE_Hud( P.myHUD ).IsLetterBoxOn();
	if( !bWin && !bMenu && !bLetter )
		return;                                     // play: PlayerInput has the pad
	Pad = P.GetGamepad();
	Pressed = Pad.PollUI( P );
	if( Pad.bDebug && Pressed != 0 )
		Log( "DS9Gamepad menus: pressed "$Pressed$" window "$bWin$" menu "$bMenu$" letterbox "$bLetter );
	if( bWin )
		PadCursor( Pad, Pressed, Delta );
	else if( bMenu )
		PadMenu( P, Pad, Pressed, Delta );
	else if( (Pressed & (1 << 6)) != 0 )
		P.ShowMenu();                               // a cutscene: Start fast-forwards it, as Escape (and the touch MENU button)
	else if( (Pressed & (1 << 0)) != 0 )
		P.ConsoleCommand( "DS9SkipLine" );          // A: the line being spoken ends, the next one starts
}

// the LCARS menu: D-pad or left stick (repeating while held), A = Enter, B or Start = close
function PadMenu( CTVE_PlayerPawn P, DS9Gamepad Pad, int Pressed, float Delta )
{
	local int Dir;

	if( P.myHUD == None )
		return;
	if( (Pressed & (1 << 0)) != 0 ) { P.myHUD.GetKeyEvent( EInputKey.IK_Enter ); return; }
	if( (Pressed & ((1 << 1) | (1 << 6))) != 0 ) { P.ShowMenu(); return; }
	Dir = 0;
	if( (Pad.UIMask & (1 << 11)) != 0 || Pad.UILY > 0.6 ) Dir = 1;
	else if( (Pad.UIMask & (1 << 12)) != 0 || Pad.UILY < -0.6 ) Dir = 2;
	else if( (Pad.UIMask & (1 << 13)) != 0 || Pad.UILX < -0.6 ) Dir = 3;
	else if( (Pad.UIMask & (1 << 14)) != 0 || Pad.UILX > 0.6 ) Dir = 4;
	if( Dir == 0 ) { PadLastDir = 0; return; }
	if( Dir == PadLastDir )
	{
		PadRepeatTime -= Delta;
		if( PadRepeatTime > 0 )
			return;
		PadRepeatTime = 0.12;
	}
	else
		PadRepeatTime = 0.35;
	PadLastDir = Dir;
	switch( Dir )
	{
		case 1: P.myHUD.GetKeyEvent( EInputKey.IK_Up ); break;
		case 2: P.myHUD.GetKeyEvent( EInputKey.IK_Down ); break;
		case 3: P.myHUD.GetKeyEvent( EInputKey.IK_Left ); break;
		case 4: P.myHUD.GetKeyEvent( EInputKey.IK_Right ); break;
	}
}

// the options window: a cursor on the left stick, A = left mouse button, B = Escape, the D-pad = arrow keys
function PadCursor( DS9Gamepad Pad, int Pressed, float Delta )
{
	local float M, X, Y, Speed;

	X = Pad.UILX; Y = Pad.UILY; M = Sqrt( X * X + Y * Y );
	PadClock += Delta;
	if( PadClock - PadLastMove > 0.5 )
	{
		PadX = MouseX; PadY = MouseY;                   // the system mouse leads again
	}
	if( M > 0.2 )
	{
		// WindowConsole takes MouseX/Y from the system mouse every frame (a warp shows there a frame later), so while the
		// stick moves the pad's own position leads and the system mouse is warped after it
		Speed = Pad.CursorSpeed * Square( FMin( 1.0, (M - 0.2) / 0.75 ) ) / M;
		PadX = FClamp( PadX + X * Speed * Delta, 0, Root.WinWidth - 1 );
		PadY = FClamp( PadY - Y * Speed * Delta, 0, Root.WinHeight - 1 );
		class'DS9Gamepad'.static.WarpMouse( PadX * Root.GUIScale * FMax( MenuScale, 1 ), PadY * Root.GUIScale * FMax( MenuScale, 1 ) );   // the menu size: screen pixels
		PadLastMove = PadClock;
	}
	if( PadClock - PadLastMove <= 0.5 )
	{
		MouseX = PadX; MouseY = PadY;
	}
	if( (Pad.UIMask & (1 << 0)) != 0 && !bPadClickDown )
	{
		bPadClickDown = true;
		if( Pad.bDebug )
			Log( "DS9Gamepad menus: click at "$MouseX$","$MouseY$" root "$Root.WinWidth$"x"$Root.WinHeight$" scale "$Root.GUIScale );
		Root.WindowEvent( WM_LMouseDown, None, MouseX, MouseY, EInputKey.IK_LeftMouse );
	}
	else if( (Pad.UIMask & (1 << 0)) == 0 && bPadClickDown )
	{
		bPadClickDown = false;
		Root.WindowEvent( WM_LMouseUp, None, MouseX, MouseY, EInputKey.IK_LeftMouse );
	}
	if( (Pressed & (1 << 1)) != 0 ) Root.CloseActiveWindow();
	if( (Pressed & (1 << 11)) != 0 ) Root.WindowEvent( WM_KeyDown, None, MouseX, MouseY, EInputKey.IK_Up );
	if( (Pressed & (1 << 12)) != 0 ) Root.WindowEvent( WM_KeyDown, None, MouseX, MouseY, EInputKey.IK_Down );
	if( (Pressed & (1 << 13)) != 0 ) Root.WindowEvent( WM_KeyDown, None, MouseX, MouseY, EInputKey.IK_Left );
	if( (Pressed & (1 << 14)) != 0 ) Root.WindowEvent( WM_KeyDown, None, MouseX, MouseY, EInputKey.IK_Right );
}
