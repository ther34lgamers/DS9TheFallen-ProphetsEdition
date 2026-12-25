//=============================================================================
// CTV_HUD
//=============================================================================
class CTV_HUD expands CTVE_Hud;

#exec TEXTURE IMPORT NAME=whitepen FILE=Textures\WhitePen.pcx MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT NAME=redpen FILE=Textures\RedPen.pcx MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT NAME=greenpen FILE=Textures\GreenPen.pcx MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT NAME=bluepen FILE=Textures\BluePen.pcx MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT NAME=magentapen FILE=Textures\MagentaPen.pcx MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT NAME=cyanpen FILE=Textures\CyanPen.pcx MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT NAME=yellowpen FILE=Textures\YellowPen.pcx MIPS=OFF FLAGS=2

#exec HUDTEXTURE IMPORT NAME=H_LetterBox_Bar FILE=Textures\H_LetterBox.pcx 

// LetterBox and Fading
var float LetterBoxMarginTop;
var float LetterBoxMarginBottom;

var transient Canvas theCanvas;

function NoAmmoSound()
{
	// base class overrides
}

simulated function CycleCrosshair2()
{
	if( CTV_Weapon( Level.Player.Weapon ) != None )
		CTV_Weapon( Level.Player.Weapon ).CycleCrosshair();
}

function bool HandlePrevWeaponEvent()
{
	return false;
}

function bool HandleNextWeaponEvent()
{
	return false;
}

function ToggleCommunication()
{
}

function ToggleTricorder()
{
}

function ToggleHud()
{
}

function ActivateTricorder()
{
}

function DeactivateTricorder()
{
}
	  

/************************************************************
  FUNCTION: HandleFading
************************************************************/
function HandleFading( float deltaTime )
{
	if( Level.Pauser != "" )
		return;

	if( bFading && ScreenOpacity < 1 )
	{
		ScreenOpacity += ScreenFadeSpeed * deltaTime;
		if( ScreenOpacity > 1 )
			ScreenOpacity = 1;
		Level.Player.DesiredFlashScale = -ScreenOpacity;
	}
	else if ( !bFading && ScreenOpacity > 0 )
	{
		ScreenOpacity -= ScreenFadeSpeed * deltaTime;
		if( ScreenOpacity < 0 )
		{
			ScreenOpacity = 0;
			Level.Player.DesiredFlashFog = vect(0,0,0);
		}
		Level.Player.DesiredFlashScale = -ScreenOpacity;
	}

	if( bLetterBox && LetterBoxOpacity < 1 )
	{
		LetterboxOpacity += LetterBoxSpeed * deltaTime;
		if( LetterBoxOpacity > 1 )
			LetterBoxOpacity = 1;
	}
	else if ( !bLetterBox && LetterboxOpacity > 0 )
	{
		LetterboxOpacity -= LetterBoxSpeed * deltaTime;
		if( LetterBoxOpacity < 0 )
			LetterBoxOpacity = 0;
	}
}

/************************************************************
  FUNCTION: SetLetterBoxMargins
************************************************************/
function SetLetterBoxMargins( float top, float bottom )
{
	LetterBoxMarginTop = top;
	LetterBoxMarginBottom = bottom;
}

/************************************************************
  FUNCTION: RenderLetterBox
************************************************************/
function RenderLetterBox()
{
	local float m;

	if( LetterBoxOpacity <= 0 )
		return;

	if( Level.bIntroLevel )
		return;	// we don't want letter boxes on our intro since the menu is up

	m = LetterBoxMarginTop * theCanvas.ClipY;

	theCanvas.SetPos( 0, -m + m * LetterBoxOpacity );
	theCanvas.DrawRect( Texture'H_LetterBox_Bar', theCanvas.ClipX, theCanvas.ClipY * LetterBoxMarginTop );
	m = LetterBoxMarginBottom * theCanvas.ClipY;
	theCanvas.SetPos( 0,theCanvas.ClipY - m * LetterBoxOpacity );
	theCanvas.DrawRect( Texture'H_LetterBox_Bar', theCanvas.ClipX, theCanvas.ClipY * LetterBoxMarginBottom );
}

function DrawTopDownMap( canvas Canvas, float X, float Y, float Width, float Height )
{
	local CTVE_PlayerPawn P;
	local vector CamLocation;
	local Inventory A;

	local int ScreenX, ScreenY;
	local float Scale;

	P = CTVE_PlayerPawn(Owner);

	// Draw a dummy tricorder modulated box
	Canvas.SetOrigin(X,Y);
	Canvas.SetPos(0,0);
	Canvas.Style = ERenderStyle.STY_Modulated;
	Canvas.DrawRect( Texture'Shared.BluePen', Width, Height );

	// Calculate camera position
	CamLocation = P.Location - ( vector(P.OldCameraRotation) * 300.0 );
	CamLocation.Z -= P.CollisionHeight;

	// Set a new frame transform
	Canvas.SetRenderFrame( X, Y, Width, Height, CamLocation, P.OldCameraRotation, 90, true );

	// Draw actors within radius
	ForEach RadiusActors( class'Inventory', A, 500.0, P.Location )
	{
		// If this actors not hidden draw it
		if ( A.bHidden == false )
		{
			Canvas.DrawActor( A, false );
			A.bHidden = false; // KLUDGE: DrawActor hides actor after drawing it, so unhide it.

			// Michel, here's the new code examples. Gary.
//			A.AxisScale.Z = 4.0;
//			if ( Canvas.GetScreenCoords( A.Location, ScreenX, ScreenY, Scale ) )
//				log( "Scanned: " $A $" X:" $ScreenX $" Y:" $ScreenY $" Scl:" $Scale );
		}		
	}
}

function DisplayInfo( canvas Canvas, CTVE_PlayerPawn P )
{
	local CTVE_Question Other;
	local Texture Tex;
	local int i,L,TempX,TempY,Width,Height;
	local string Line, Message;

//	DrawTopDownMap( Canvas, Canvas.ClipX*0.7, Canvas.ClipY*0.01, Canvas.ClipX*0.29, Canvas.ClipY*0.29 );

	foreach P.TouchingActors( class'CTVE_Question', Other )
	{
		Width = 320;
		Height = 240;
		TempX = Canvas.ClipX;
		TempY = Canvas.ClipY;

		Canvas.Reset();
		Canvas.SetOrigin(TempX/2-(Width/2), TempY/2-(Height/2));
		Canvas.SetPos(0,0);
		Canvas.Style = ERenderStyle.STY_Modulated;
		Canvas.DrawRect( Texture'Shared.BluePen', Width, Height );

		Canvas.Reset();
		Canvas.Font = Canvas.SmallFont;
		Canvas.SetOrigin(TempX/2-(Width/2), TempY/2-(Height/2));
		Canvas.SetClip(Width,Height);
		Canvas.Style = ERenderStyle.STY_Normal;
		Canvas.SetColor(255,255,0);
		Canvas.SetPos(0,0);

		Message = Other.Message;
		L = Len( Message );
		while( L > 0 )
		{
			i = InStr( Message, ">" );
			if ( i < 0 )
			{
				Line = Message;
				L = 0;
			}
			else
			{
				Line = Left( Message, i );
				L -= (i+1);
				Message = Right( Message, L );
			}
			Canvas.DrawText( Line, true );
		}

		Canvas.ClipX = TempX;
		Canvas.ClipY = TempY;
	}
}

simulated event PostRender( canvas Canvas )
{
	local Actor A;
	local CTVE_PlayerPawn P;
	local vector CamToActor, X, Y, Z;
	local float sx, sy, W,H;
	local class<actor> Filter;
	local string temp;

	P = CTVE_PlayerPawn(Owner);

	// Please don't comment this out. It is needed to render the contents of question mark actors. GP.
	DisplayInfo( Canvas, P );
 
	if ( (Level.UnHideFlag&24) != 0 )
	{
/*
		foreach VisibleActors( class'Actor', A,,)
		{
			A.C3DDrawHelpObjects( Canvas,	texture'whitepen',
											texture'redpen',
											texture'greenpen',
											texture'bluepen',
											texture'magentapen',
											texture'cyanpen',
											texture'yellowpen' );
		}
*/
		if ( (Level.UnHideFlag & 8) != 0 )
			Filter = Class'Pawn';
		else
			Filter = Class'Actor';

		// Draw Debug Information above certain actors heads
		GetAxes( P.OldCameraRotation, X, Y, Z );
		Canvas.Style = ERenderStyle.STY_Translucent;
		Canvas.Font = Canvas.SmallFont;

		foreach RadiusActors( Filter, A, 1000.0, P.OldCameraLocation )
		{
			// High order filter - Filter out as many actors we don't care about here
			if ( !A.IsA('Light') && !A.IsA('DS9_Hud_Mesh_Actor') )
			{
				// Get vector from camera to actors head
				CamToActor = (A.Location + (A.CollisionHeight * vect(0,0,1)) - P.OldCameraLocation);
				// Don't draw anything behind camera
				if ( (CamToActor Dot X) > 0 )
				{
					// Calculate screen coords
					sx = (Canvas.ClipX / 2) + ((CamToActor Dot Y)) * ((Canvas.ClipX / 2) / tan(P.FOVAngle * Pi / 360)) / (CamToActor Dot X);
					sy = (Canvas.ClipY / 2) + (-(CamToActor Dot Z)) * ((Canvas.ClipX / 2) / tan(P.FOVAngle * Pi / 360)) / (CamToActor Dot X);
					// Don't draw if centered offscreen
					if ( sx >= 0.0 && sx < Canvas.ClipX && sy >= 0.0 && sy < Canvas.ClipY )
					{
						// Draw different text dependent on actor type
						if ( A == P )
						{
							// -------------------------------------------
							// Example: PlayerPawn Class - Draw centered text, multiple lines
							// -------------------------------------------
							// Set Text color to yellow (R,G,B)
							Canvas.SetColor(255,255,0);
							Canvas.DrawCenteredText(P.GetItemName(string(P)),sx,sy);		// Name
							Canvas.DrawCenteredText(P.GetStateName(),sx,sy);				// State
							switch(P.Physics)
							{
								case PHYS_None:
									temp = "PHYS_None";
									break;
								case PHYS_Walking:
									temp = "PHYS_Walking";
									break;
								case PHYS_Falling:
									temp = "PHYS_Falling";
									break;
								case PHYS_Swimming:
									temp = "PHYS_Swimming";
									break;
								default:
									temp = "PHYS_xxxxx";
							}
							Canvas.DrawCenteredText(temp,sx,sy);				// Physics
							Canvas.DrawCenteredText("Avge: " $P.AveScriptCycles $" Tick: " $P.ScriptCycles,sx,sy);
							Canvas.DrawCenteredText("Wrn: " $P.NumWarnings $" Log: " $P.NumLogs,sx,sy);
						
							if( P.Mesh != None )
								Canvas.DrawCenteredText(P.GetAnimGroup(P.AnimSequence),sx,sy);	// Anim Group
						
							Canvas.DrawCenteredText(P.AnimSequence$ " (" $P.C3DGetAnimSourceFromName(P.AnimSequence)$ ")",sx,sy);					// Anim Sequence
							Canvas.DrawCenteredText("AnimRate = " $P.AnimRate,sx,sy);
							Canvas.DrawCenteredText("AnimFrame = " $P.AnimFrame,sx,sy);
							Canvas.DrawCenteredText("Walking = " $P.bIsWalking,sx,sy);
							Canvas.DrawCenteredText("WaterSurface = " $P.bOnWaterSurface,sx,sy);// Water Surface
							Canvas.DrawCenteredText("Duck Stage = " $P.DuckStage,sx,sy);	// Duck Stage
							Canvas.DrawCenteredText("Ducking = " $P.bIsCrouching,sx,sy);	// Ducking
							Canvas.DrawCenteredText("Crawling = " $P.bIsCrawling,sx,sy);	// Crawling
							Canvas.DrawCenteredText("CollR = " $P.CollisionRadius,sx,sy);	// Coll Radius
							Canvas.DrawCenteredText("CollH = " $P.CollisionHeight,sx,sy);	// Coll Height
							Canvas.DrawCenteredText("Velocity: = " $P.Velocity,sx,sy);
							Canvas.DrawCenteredText("Accel: = " $P.Acceleration,sx,sy);

							Canvas.DrawCenteredText("PivotZ: = " $P.PivotZ,sx,sy);
							Canvas.DrawCenteredText("FeetPivotZ: = " $P.FeetPivotZ,sx,sy);
							Canvas.DrawCenteredText("PivotOffsetZ: = " $P.PivotOffset.Z,sx,sy);
						}
						else if ( A.IsA('Pawn') )
						{

							Canvas.SetColor(0,255,0);
							Canvas.DrawCenteredText(A.GetItemName(string(A)),sx,sy);
							Canvas.DrawCenteredText(A.GetStateName(),sx,sy);
							Canvas.DrawCenteredText("Avge: " $A.AveScriptCycles $" Tick: " $A.ScriptCycles,sx,sy);
							Canvas.DrawCenteredText("Wrn: " $A.NumWarnings $" Log: " $A.NumLogs,sx,sy);
							
							if( A.Mesh != None )
								Canvas.DrawCenteredText(A.GetAnimGroup(A.AnimSequence),sx,sy);	// Anim Group
							Canvas.DrawCenteredText(A.AnimSequence$ " (" $A.C3DGetAnimSourceFromName(A.AnimSequence)$ ")",sx,sy);					// Anim Sequence
							Canvas.DrawCenteredText("Expression = "$Pawn(A).FacialExpression,sx,sy);

							Canvas.DrawCenteredText("Health = "$Pawn(A).Health,sx,sy);							
							Canvas.DrawCenteredText("Enemy = "$Pawn(A).Enemy,sx,sy);							
							if ( A.IsA('DS9_PawnAI') )
								Canvas.DrawCenteredText("StimLevel = "$CTVE_Pawn(A).StimLevel,sx,sy);							

							if ( A.IsA('CTVE_Pawn') )
								Canvas.DrawCenteredText("LastSpokeTime = "$(Level.TimeSeconds-CTVE_Pawn(A).DLG_LastSpeakTime),sx,sy);
						}
						else if ( A.IsA('CTVE_Generator') )
						{
							Canvas.SetColor(255,0,0);
							Canvas.DrawCenteredText(A.GetItemName(string(A)),sx,sy);
							Canvas.DrawCenteredText(A.GetStateName(),sx,sy);
							Canvas.DrawCenteredText("Avge: " $A.AveScriptCycles $" Tick: " $A.ScriptCycles,sx,sy);
							Canvas.DrawCenteredText("Wrn: " $A.NumWarnings $" Log: " $A.NumLogs,sx,sy);
							Canvas.DrawCenteredText(A.Lifespan,sx,sy);
						}
						else
						{
							// -------------------------------------------
							// Default: draw name in white, uncentered
							// -------------------------------------------
							Canvas.SetColor(255,255,255);
							Canvas.SetPos( sx, sy );
//							Canvas.DrawtextClipped(A.GetItemName(string(A)));
							Canvas.DrawCenteredText(A.GetItemName(string(A)),sx,sy);
							Canvas.DrawCenteredText("Avge: " $A.AveScriptCycles $" Tick: " $A.ScriptCycles,sx,sy);
							Canvas.DrawCenteredText("Wrn: " $A.NumWarnings $" Log: " $A.NumLogs,sx,sy);
						}
					}
				}
			}
		}
	}
}


//-----------------------------------------------------------------------------
//	PreRender
//	Check if we need to draw a 1st person weapon
//-----------------------------------------------------------------------------

simulated function PreRender( canvas Canvas )
{
	if (PlayerPawn(Owner).Weapon != None)
	{
		PlayerPawn(Owner).Weapon.PreRender(Canvas);
	}
}

