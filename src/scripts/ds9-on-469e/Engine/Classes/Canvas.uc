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
	noexport
	config(System);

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

// Game Fonts (Unreal)

// Game Specific Fonts

// ctv fonts

// Internal.
var font Font;  // Font for DrawText.
var float SpaceX;  // Spacing for after Draw*.
var float SpaceY;
var float OrgX;  // Origin for drawing.
var float OrgY;
var float ClipX;  // Bottom right clipping region.
var float ClipY;
var float CurX;  // Current position for drawing.
var float CurY;
var float Z;  // Z location. 1=no screenflash, 2=yes screenflash.
var byte Style;  // Drawing style STY_None means don't draw.
var float CurYL;  // Largest Y size since DrawText.
var color DrawColor;  // Color for drawing.
var bool bCenter;  // Whether to center the text.
var bool bNoSmooth;  // Don't bilinear filter.
var const int SizeX;  // Zero-based actual dimensions.
var const int SizeY;
var font SmallFont;  // Small system font.
var font MedFont;  // Medium system font.
var font BigFont;  // Big system font.
var font LargeFont;  // Large system font.
var const viewport Viewport;  // Viewport that owns the canvas.
var const pointer FramePtr;  // Scene frame pointer.
var const pointer RenderPtr;  // Render device pointer, only valid during UGameEngine::Draw
var const int UglyFontScaling;  // Scale applied to system font glyphs. For internal use only. Mod authors should use Botpack.FontInfo to get appropriately scaled glyphs instead
var config string DynamicFontUnicodeRange;  // Unicode code points to generate glyphs for when using dynamically created font textures.
var font DS9LargeFont;  // Large system font for DS9
var font DS9BigFont;  // Big System font for DS9
var font AFLargeFont;  // Large System font for AF
var font AFBigFont;  // Big System font for AF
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

// These font families should be available on all of the platforms we support
enum FontFamily
{
	FF_Arial,       // sans-serif font. Windows will use Arial when requested. Linux/Mac use Helvetica.
	FF_Times,		// serif font. Windows uses Times New Roman. Linux/Mac use times
	FF_Courier,		// monospace font. Windows uses Courier New. Linux/Mac use courier
	FF_Tahoma,		// sans-serif font. This is the standard UWindow font. Linux/Mac will use Verdana if requested.
};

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
 

//
// OldUnreal dynamic font creation support
//

// Note, this function may not be able to create the exact font that was 
// requested, but it will usually be able to create a similar-looking font.
native static final function Font CreateFont(FontFamily Font, int Size, bool Bold, bool Italic, bool Underlined, bool DPIScaled, bool AntiAliased);
native static final function int GetDesktopDPI();
// DS9-on-469e: the menu size (Engine.DS9Settings.MenuScale; NAB RePumped's UI scaling, src/native/DS9Native via
// NabUIScale.cpp). Between Begin and End the canvas is a virtual one Scale times smaller (capped so that it keeps at least
// MinWidth x MinHeight) and all 2D drawing is scaled up; returns the scale in effect (1 = none).
native(747) final function float NabScaleBegin(float Scale, optional float MinWidth, optional float MinHeight);
native(748) final function NabScaleEnd();

// UnrealScript functions.
event Reset()
{
	Font            = Default.Font;
	UglyFontScaling = Default.UglyFontScaling;
	SpaceX          = Default.SpaceX;
	SpaceY          = Default.SpaceY;
	OrgX            = Default.OrgX;
	OrgY            = Default.OrgY;
	CurX            = Default.CurX;
	CurY            = Default.CurY;
	Style           = Default.Style;
	DrawColor       = Default.DrawColor;
	CurYL           = Default.CurYL;
	bCenter         = false;
	bNoSmooth       = false;
	Z               = 1.0;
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

defaultproperties
{
      Font=None
      SpaceX=0.000000
      SpaceY=0.000000
      OrgX=0.000000
      OrgY=0.000000
      ClipX=0.000000
      ClipY=0.000000
      CurX=0.000000
      CurY=0.000000
      Z=1.000000
      Style=1
      CurYL=0.000000
      DrawColor=(R=127,G=127,B=127,A=0)
      bCenter=False
      bNoSmooth=False
      SizeX=0
      SizeY=0
      SmallFont=Font'Engine.SmallFont'
      MedFont=Font'Engine.MedFont'
      BigFont=Font'Engine.BigFont'
      LargeFont=Font'Engine.LargeFont'
      Viewport=None
      FramePtr=
      RenderPtr=
      UglyFontScaling=1
      DynamicFontUnicodeRange="0000-007f,0080-00ff,0100-017f,0180-024f,0370-03ff,0400-04ff,0500-052f,2de0-2dff,a640-a69f,1c80-1c8f"
      Hud_Font_Med_Orange1=Font'Engine.Hud_Font_Med_Orange1_Import'
      Hud_Font_Med_Purple1=Font'Engine.Hud_Font_Med_Purple1_Import'
      Hud_Font_Small_Gold2=Font'Engine.Hud_Font_Small_Gold2_Import'
      Hud_Font_Tiny_Light_Blue=Font'Engine.Hud_Font_Tiny_Light_Blue_Import'
      Hud_Font_Large_Purple2=Font'Engine.Hud_Font_Large_Purple2_Import'
      Hud_Font_Small_Dark_Blue=Font'Engine.Hud_Font_Small_Dark_Blue_Import'
      Hud_Font_Small_Modulated=Font'Engine.Hud_Font_Small_Modulated_Import'
      Hud_Font_Small_Light_Blue=Font'Engine.Hud_Font_Small_Light_Blue_Import'
      Hud_Font_Tiny_Purple2=Font'Engine.Hud_Font_Tiny_Purple2_Import'
      Hud_Font_Tiny_Dark_Blue=Font'Engine.Hud_Font_Tiny_Dark_Blue_Import'
      Hud_Font_Large_Dark_Blue=Font'Engine.Hud_Font_Large_Dark_Blue_Import'
      Hud_Font_Tiny_Gold1=Font'Engine.Hud_Font_Tiny_Gold1_Import'
      Hud_Font_Tiny_Orange1=Font'Engine.Hud_Font_Tiny_Orange1_Import'
      Hud_Font_Small_Orange1=Font'Engine.Hud_Font_Small_Orange1_Import'
      Hud_Font_Tiny_Gold2=Font'Engine.Hud_Font_Tiny_Gold2_Import'
      Hud_Font_Med_Purple2=Font'Engine.Hud_Font_Med_Purple2_Import'
      Hud_Font_Small_Purple2=Font'Engine.Hud_Font_Small_Purple2_Import'
      Hud_Font_Small_Orange2=Font'Engine.Hud_Font_Small_Orange2_Import'
      DS9BigFont=Font'Engine.DS9BigFont'
      Hud_Font_Med_Orange2=Font'Engine.Hud_Font_Med_Orange2_Import'
      Hud_Font_Med_Gold1=Font'Engine.Hud_Font_Med_Gold1_Import'
      Hud_Font_Exo_Numbers=Font'Engine.Hud_Font_Exo_Numbers_Import'
      Hud_Font_Small_Gold1=Font'Engine.Hud_Font_Small_Gold1_Import'
      Hud_Font_Small_Purple1=Font'Engine.Hud_Font_Small_Purple1_Import'
      Hud_Font_Tiny_Modulated=Font'Engine.Hud_Font_Tiny_Modulated_Import'
      Hud_Font_Med_Light_Blue=Font'Engine.Hud_Font_Med_Light_Blue_Import'
      Hud_Font_Exo=Font'Engine.Hud_Font_Exo_Import'
      Hud_Font_Tiny_Purple1=Font'Engine.Hud_Font_Tiny_Purple1_Import'
      Hud_Font_Large_Purple1=Font'Engine.Hud_Font_Large_Purple1_Import'
      Hud_Font_Large_Orange1=Font'Engine.Hud_Font_Large_Orange1_Import'
      Hud_Font_Numbers=Font'Engine.Hud_Font_Numbers_Import'
      Hud_Font_Large_Gold2=Font'Engine.Hud_Font_Large_Gold2_Import'
      DS9LargeFont=Font'Engine.DS9LargeFont'
      Hud_Font_Sniper_Blue=Font'Engine.Hud_Font_Sniper_Blue_Import'
      Hud_Font_Med_Modulated=Font'Engine.Hud_Font_Med_Modulated_Import'
      Hud_Font_Tiny_Orange2=Font'Engine.Hud_Font_Tiny_Orange2_Import'
      Hud_Font_Med_Gold2=Font'Engine.Hud_Font_Med_Gold2_Import'
      Hud_Font_Med_Dark_Blue=Font'Engine.Hud_Font_Med_Dark_Blue_Import'
      Hud_Font_Large_Gold1=Font'Engine.Hud_Font_Large_Gold1_Import'
      Hud_Font_Large_Orange2=Font'Engine.Hud_Font_Large_Orange2_Import'
      Hud_Font_Numbers_Tiny=Font'Engine.Hud_Font_Numbers_Tiny_Import'
}
