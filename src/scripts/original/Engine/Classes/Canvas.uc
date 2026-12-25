//=============================================================================
// Canvas: A drawing canvas.
// This is a built-in Unreal class and it shouldn't be modified.
//
// Notes.
//   To determine size of a drawable object, set Style to STY_None,
//   remember CurX, draw the thing, then inspect CurX and CurYL.
//=============================================================================
class Canvas extends Object
	native
	noexport;

// Objects.
#exec Font Import File=Textures\SmallFont.bmp		Name=SmallFont
#exec Font Import File=Textures\MedFont.pcx			Name=MedFont
#exec Font Import File=Textures\BigFont.pcx			Name=BigFont
#exec Font Import File=Textures\LargeFont.pcx       Name=LargeFont
#exec Font Import File=Textures\DS9LargeFont.pcx	Name=DS9LargeFont
#exec Font Import File=Textures\DS9BigFont.pcx		Name=DS9BigFont
//#exec Font Import File=Textures\AFLargeFont.pcx	Name=AFLargeFont
//#exec Font Import File=Textures\AFBigFont.pcx		Name=AFBigFont

// ctv fonts
#exec Font Import File=Textures\F_MedDarkBlue01.pcx		Name=Hud_Font_Med_Dark_Blue_Import
#exec Font Import File=Textures\F_MedLightBlue01.pcx	Name=Hud_Font_Med_Light_Blue_Import
#exec Font Import File=Textures\F_SmallDarkBlue01.pcx	Name=Hud_Font_Small_Dark_Blue_Import
#exec Font Import File=Textures\F_SmallLightBlue01.pcx	Name=Hud_Font_Small_Light_Blue_Import
#exec Font Import File=Textures\F_TinyDarkBlue01.pcx	Name=Hud_Font_Tiny_Dark_Blue_Import
#exec Font Import File=Textures\F_TinyLightBlue01.pcx	Name=Hud_Font_Tiny_Light_Blue_Import

#exec Font Import File=Textures\F_MedCounters.pcx				Name=Hud_Font_Numbers_Import
#exec Font Import File=Textures\F_SniperBlue01.pcx				Name=Hud_Font_Sniper_Blue_Import
#exec Font Import File=Textures\F_SmallCounters01.pcx			Name=Hud_Font_Numbers_Tiny_Import
#exec Font Import File=Textures\F_ExographicYellow01.pcx		Name=Hud_Font_Exo_Import
#exec Font Import File=Textures\F_ExographicNumbers01.pcx		Name=Hud_Font_Exo_Numbers_Import


#exec Font Import File=Textures\F_OptionsSmall_Orange01.pcx		Name=Hud_Font_Small_Orange1_Import
#exec Font Import File=Textures\F_OptionsSmall_Orange02.pcx		Name=Hud_Font_Small_Orange2_Import
#exec Font Import File=Textures\F_OptionsSmall_Gold01.pcx		Name=Hud_Font_Small_Gold1_Import
#exec Font Import File=Textures\F_OptionsSmall_Gold02.pcx		Name=Hud_Font_Small_Gold2_Import
#exec Font Import File=Textures\F_OptionsSmall_Purple01.pcx		Name=Hud_Font_Small_Purple1_Import
#exec Font Import File=Textures\F_OptionsSmall_Purple02.pcx		Name=Hud_Font_Small_Purple2_Import

#exec Font Import File=Textures\F_OptionsTiny_Orange01.pcx		Name=Hud_Font_Tiny_Orange1_Import
#exec Font Import File=Textures\F_OptionsTiny_Orange02.pcx		Name=Hud_Font_Tiny_Orange2_Import
#exec Font Import File=Textures\F_OptionsTiny_Gold01.pcx		Name=Hud_Font_Tiny_Gold1_Import
#exec Font Import File=Textures\F_OptionsTiny_Gold02.pcx		Name=Hud_Font_Tiny_Gold2_Import
#exec Font Import File=Textures\F_OptionsTiny_Purple01.pcx		Name=Hud_Font_Tiny_Purple1_Import
#exec Font Import File=Textures\F_OptionsTiny_Purple02.pcx		Name=Hud_Font_Tiny_Purple2_Import

#exec Font Import File=Textures\F_OptionsMed_Orange01.pcx		Name=Hud_Font_Med_Orange1_Import
#exec Font Import File=Textures\F_OptionsMed_Orange02.pcx		Name=Hud_Font_Med_Orange2_Import
#exec Font Import File=Textures\F_OptionsMed_Gold01.pcx			Name=Hud_Font_Med_Gold1_Import
#exec Font Import File=Textures\F_OptionsMed_Gold02.pcx			Name=Hud_Font_Med_Gold2_Import
#exec Font Import File=Textures\F_OptionsMed_Purple01.pcx		Name=Hud_Font_Med_Purple1_Import
#exec Font Import File=Textures\F_OptionsMed_Purple02.pcx		Name=Hud_Font_Med_Purple2_Import

#exec Font Import File=Textures\F_OptionsLarge_Orange01.pcx		Name=Hud_Font_Large_Orange1_Import
#exec Font Import File=Textures\F_OptionsLarge_Orange02.pcx		Name=Hud_Font_Large_Orange2_Import
#exec Font Import File=Textures\F_OptionsLarge_Gold01.pcx		Name=Hud_Font_Large_Gold1_Import
#exec Font Import File=Textures\F_OptionsLarge_Gold02.pcx		Name=Hud_Font_Large_Gold2_Import
#exec Font Import File=Textures\F_OptionsLarge_Purple01.pcx		Name=Hud_Font_Large_Purple1_Import
#exec Font Import File=Textures\F_OptionsLarge_Purple02.pcx		Name=Hud_Font_Large_Purple2_Import

#exec Font Import File=Textures\F_ModulatedTiny01.pcx			Name=Hud_Font_Tiny_Modulated_Import
#exec Font Import File=Textures\F_ModulatedSmall01.pcx			Name=Hud_Font_Small_Modulated_Import
#exec Font Import File=Textures\F_ModulatedMed01.pcx			Name=Hud_Font_Med_Modulated_Import

// note - don't feel like rebuilding - just swapped in light font for dark name.
#exec Font Import File=Textures\F_LargeLightBlue01.pcx			Name=Hud_Font_Large_Dark_Blue_Import

// Modifiable properties.
var font    Font;				// Font for DrawText.
var float   SpaceX, SpaceY;		// Spacing for after Draw*.
var float   OrgX, OrgY;			// Origin for drawing.
var float   ClipX, ClipY;		// Bottom right clipping region.
var float   CurX, CurY;			// Current position for drawing.
var float   Z;					// Z location. 1=no screenflash, 2=yes screenflash.
var byte    Style;				// Drawing style STY_None means don't draw.
var float   CurYL;				// Largest Y size since DrawText.
var color   DrawColor;			// Color for drawing.
var bool    bCenter;			// Whether to center the text.
var bool    bNoSmooth;			// Don't bilinear filter.
var const int SizeX, SizeY;		// Zero-based actual dimensions.

// Game Fonts (Unreal)
var font SmallFont;    // Small system font.
var font MedFont;      // Medium system font.
var font BigFont;      // Big system font.
var font LargeFont;    // Large system font.

// Game Specific Fonts
var font DS9LargeFont; // Large system font for DS9
var font DS9BigFont;   // Big System font for DS9
var font AFLargeFont;  // Large System font for AF
var font AFBigFont;	   // Big System font for AF

// ctv fonts
var font Hud_Font_Small_Light_Blue;
var font Hud_Font_Small_Dark_Blue;
var font Hud_Font_Med_Light_Blue;
var font Hud_Font_Med_Dark_Blue;
var font Hud_Font_Numbers;
var font Hud_Font_Sniper_Blue;
var font Hud_Font_Exo;
var font Hud_Font_Exo_Numbers;
var font Hud_Font_Med_Orange1;
var font Hud_Font_Med_Orange2;
var font Hud_Font_Med_Gold1;
var font Hud_Font_Med_Gold2;
var font Hud_Font_Med_Purple1;
var font Hud_Font_Med_Purple2;
var font Hud_Font_Small_Orange1;
var font Hud_Font_Small_Orange2;
var font Hud_Font_Small_Gold1;
var font Hud_Font_Small_Gold2;
var font Hud_Font_Small_Purple1;
var font Hud_Font_Small_Purple2;
var font Hud_Font_Large_Orange1;
var font Hud_Font_Large_Orange2;
var font Hud_Font_Large_Gold1;
var font Hud_Font_Large_Gold2;
var font Hud_Font_Large_Purple1;
var font Hud_Font_Large_Purple2;
var font Hud_Font_Tiny_Orange1;
var font Hud_Font_Tiny_Orange2;
var font Hud_Font_Tiny_Gold1;
var font Hud_Font_Tiny_Gold2;
var font Hud_Font_Tiny_Purple1;
var font Hud_Font_Tiny_Purple2;
var font Hud_Font_Numbers_Tiny;
var font Hud_Font_Tiny_Light_Blue;
var font Hud_Font_Tiny_Dark_Blue;
var font Hud_Font_Tiny_Modulated;
var font Hud_Font_Small_Modulated;
var font Hud_Font_Med_Modulated;
var font Hud_Font_Large_Dark_Blue;

// Internal.
var const viewport Viewport; // Viewport that owns the canvas.
var const int FramePtr;      // Scene frame pointer.
var const int RenderPtr;	 // Render device pointer, only valid during UGameEngine::Draw

// native functions.
native(464) final function StrLen( coerce string String, out float XL, out float YL );
native(465) final function DrawText( coerce string Text, optional bool CR );
native(466) final function DrawTile( texture Tex, float XL, float YL, float U, float V, float UL, float VL );
native(467) final function DrawActor( Actor A, bool WireFrame, optional bool ClearZ );
native(468) final function DrawTileClipped( texture Tex, float XL, float YL, float U, float V, float UL, float VL );
native(469) final function DrawTextClipped( coerce string Text, optional bool bCheckHotKey );
native(470) final function TextSize( coerce string String, out float XL, out float YL );
native(471) final function DrawClippedActor( Actor A, bool WireFrame, int X, int Y, int XB, int YB, optional bool ClearZ );
native(480) final function DrawPortal( int X, int Y, int Width, int Height, actor CamActor, vector CamLocation, rotator CamRotation, optional int FOV, optional bool ClearZ );
native(481) final function DrawScaledText( coerce string Text, float Scale );
native(482) final function SetRenderFrame( int X, int Y, int Width, int Height, vector CamLocation, rotator CamRotation, optional int FOV, optional bool ClearZ );
native(484) final function bool GetScreenCoords( vector Location, out int X, out int Y, out float Scale );
 
// UnrealScript functions.
event Reset()
{
	Font        = Default.Font;
	SpaceX      = Default.SpaceX;
	SpaceY      = Default.SpaceY;
	OrgX        = Default.OrgX;
	OrgY        = Default.OrgY;
	CurX        = Default.CurX;
	CurY        = Default.CurY;
	Style       = Default.Style;
	DrawColor   = Default.DrawColor;
	CurYL       = Default.CurYL;
	bCenter     = false;
	bNoSmooth   = false;
	Z           = 1.0;
}
final function SetPos( float X, float Y )
{
	CurX = X;
	CurY = Y;
}
final function SetOrigin( float X, float Y )
{
	OrgX = X;
	OrgY = Y; 
}
final function SetClip( float X, float Y )
{
	ClipX = X;
	ClipY = Y;
}
final function DrawPattern( texture Tex, float XL, float YL, float Scale )
{
	DrawTile( Tex, XL, YL, (CurX-OrgX)*Scale, (CurY-OrgY)*Scale, XL*Scale, YL*Scale );
}
final function DrawIcon( texture Tex, float Scale )
{
	if ( Tex != None )
		DrawTile( Tex, Tex.USize*Scale, Tex.VSize*Scale, 0, 0, Tex.USize, Tex.VSize );
}

final function DrawIconClipped( texture Tex, float Scale )
{
	if ( Tex != None )
		DrawTileClipped( Tex, Tex.USize*Scale, Tex.VSize*Scale, 0, 0, Tex.USize, Tex.VSize );
}

//<NOTE> Added by MA
final function DrawIcon2( texture Tex, float ScaleX, float ScaleY, float GlobalScale )
{
	DrawTile( Tex, Tex.USize*ScaleX*GlobalScale, Tex.VSize*ScaleY*GlobalScale, 0, 0, Tex.USize, Tex.VSize);
}


final function DrawRect( texture Tex, float RectX, float RectY )
{
	DrawTile( Tex, RectX, RectY, 0, 0, Tex.USize, Tex.VSize );
}

// CTV
final function SetColor( byte R, byte G, byte B )
{
	DrawColor.R = R;
	DrawColor.G = G;
	DrawColor.B = B;
}

// CTV
final function SetOpacity( float x )
{
	DrawColor.R = x * 255;
	DrawColor.G = x * 255;
	DrawColor.B = x * 255;
}

// CTV - Draw text, centered with auto carriage return
final function DrawCenteredText( coerce string Text, out float SX, out float SY )
{
	local float W,H;
	// Calculate string size
	TextSize(Text,W,H);
	// Set position taking width into account
	SetPos( SX - (W/2), SY );
	// Draw Text
	DrawtextClipped(Text);
	// Carriage Return
	SY = SY + H;
}

