//=============================================================================
// DS9Settings: DS9-on-469e. Settings of the 469e port that have no home in the engine's own classes,
// kept in the game's ini under [Engine.DS9Settings]; read by the native code (DS9Native) from the class
// defaults, set by the options window (UMenu.DS9_VideoClientWindow) or from the console:
//   set Engine.DS9Settings ShadowIntensity 1.5
//=============================================================================
class DS9Settings extends Object
	config;

// Projected character shadows (Actor.bProjectsShadows). The original kept the switch in
// ViewportManager.ProjectedShadows, a property of its own client that 469e's clients do not have.
var config bool bProjectedShadows;
// Soft shadows from all the lights at a character, on steps and walls too (DS9SoftShadow.h), or the original's (DS9Shadow.h).
var config bool bSoftShadows;
// Their darkness: 1 = the original's (soft shadows: the usual); 0 to 3.
var config float ShadowIntensity;
// A music file (MP3, Ogg Vorbis, FLAC, WAV) played instead of the main menu's track ("" = the game's own). Set on the Audio
// page of the options (it lists ..\mp3 and ..\CustomMusic) or by the Android app's setup screen (a file the player picks,
// copied to ..\CustomMusic); any path can be typed. (The name is older than the menu: it once replaced the title intro's.)
var config string TitleMusic;
// The original's Miles volumes (0..255; Options > Audio, the level fades). ALAudio gets each channel times
// MasterVolume / 255: src/native/DS9Native/DS9Audio.h answers the scripts' console commands for them.
var config int MasterVolume, SFXVolume, MusicVolume, SpeechVolume;
// The options windows' size (Options > Video "Menu size"): 0 = automatic (MenuFactor), else a factor 1..4; the windows
// draw on a virtual screen that much smaller (Canvas.NabScaleBegin, at least 320x240: 2.5 at most on a 600-line screen). The HUD's size
// ("HUD size", 0.75..2): its elements grow about their corners and the centre (DS9_Hud.Scale); the LCARS menus keep theirs.
var config float MenuScale;
var config float HUDScale;
// The screen's physical height in inches, written by the Android app at each start (0 = unknown, as on the desktop): the
// automatic menu size uses it, since the app renders 600 lines whatever the screen's size.
var config float ScreenHeightInches;
// Mesh lighting (Options > Video): the engine's own curve (bSoftMeshLight false: lit from the front, black from 77 degrees
// away from each light) or a softer one that reaches further round the mesh (MeshLightSoftness, 0..1) and gives every side
// a share of each light (MeshLightFill, 0..0.5). Read by the native code from the defaults (src/native/common/NabMeshLight.h).
var config bool bSoftMeshLight;
var config float MeshLightSoftness;
var config float MeshLightFill;
// Materials: normal maps and reflections on the level's surfaces and the meshes (src/native/DS9Native/DS9Materials.h; needs the
// maps tools/gen_materials.py makes from the install, and XOpenGL or NabGpuDrv).
var config bool bMaterials;
// Larger textures: the 4x (or 2x) pictures tools/gen_hd.py makes from the install (scripts/hd.sh), given to the textures as they
// load (src/native/DS9Native/DS9HD.h). Off: the game's own textures. Without the pack the setting does nothing.
var config bool bLargerTextures;
// Models (DS9SmoothMesh.h): 0 = the original's detail, less with distance; 1 = whole at any distance; 2 = whole, and the
// characters' surfaces curved between their vertices.
var config int ModelDetail;
// How many sets of render device defaults DS9Materials.h has written (1: relief, reflections, texture sharpness); raise to set anew.
var config int VideoDefaults;
// How many sets of frame rate defaults SetFrameRateDefaults has written (1: a cap of 90 fps where none was set; 2, from a test
// build: the same); raise to set anew.
// The game's characters roll their blinks, brow furrows and head nods once a frame and turn their heads by a share of the way
// a frame (Pawn.UpdateHeadAnimation, ApplyFacialExpression), made for the 30 fps of the day: uncapped, faces twitch and heads
// snap round. The cap is the engine's own (the client's FrameRateLimit; the console's `fps N`, 0 = none), kept in the ini.
var config int FrameRateDefaults;
// The face's dice (Pawn.FrameOdds), whatever the frame rate, as often as the original's at 30 fps (True, the default) or at
// 60 fps (False: twice as often). Options > Video "Blinking at 30 FPS"; the console: `set Engine.DS9Settings bBlinkAt30 False`.
var config bool bBlinkAt30;
// The HUD size in effect while DS9_Hud draws its elements (HudFactor), 1 the rest of the time: DS9_Hud.Scale and
// Texture.DrawOpaqueScaled multiply by it, so the LCARS menus and everything else drawn with them keep their size.
var float HudDrawScale;

// a transient Sound holding an MP3 file (None if it cannot be read); the MP3 files of ..\mp3 and ..\CustomMusic, one by
// one ("" past the end) - src/native/DS9Native/DS9Music.h
native(745) static final function Sound TitleMusicSound( string File );
native(746) static final function string MusicFile( int Index );

// The main menu: CM_SpaceStation entered at its intro portal (the title intro travels to CM_SpaceStation#intro; the
// level is also a mission cutscene, entered elsewhere).
static function bool IsMenuScreen( LevelInfo L )
{
	local string S;

	if( L == None )
		return false;
	S = string( L );
	if( InStr( S, "." ) >= 0 )
		S = Left( S, InStr( S, "." ) );
	return S ~= "CM_SpaceStation" && InStr( Caps( L.GetLocalURL() ), "#INTRO" ) >= 0;
}

// The music to play for a level's opening soundtrack (DS9_Hud.DS9KeepCurrentMusic): on the main menu the chosen menu music,
// if it can be read.
static function Sound TitleMusicFor( LevelInfo L, Sound Original )
{
	local Sound S;

	if( default.TitleMusic == "" || !IsMenuScreen( L ) )
		return Original;
	S = TitleMusicSound( default.TitleMusic );
	if( S == None )
		return Original;
	return S;
}

// The menu size factor to use on a screen this size: the setting, or automatic, in quarter steps: the screen's height / 540
// (1.25 on a 720-line screen... 2 on 1080 lines), and when the screen's physical height is known at least its lines per inch
// / 100 (a 600-line canvas: 2 on a handheld's 3-inch-high screen, 1 on an 11-inch tablet).
static function float MenuFactor( float ClipX, float ClipY )
{
	local float S;

	S = default.MenuScale;
	if( S <= 0 )
	{
		S = int( ClipY / 540.0 * 4.0 + 0.5 ) / 4.0;
		if( default.ScreenHeightInches > 0 )
			S = FMax( S, int( ClipY / ( default.ScreenHeightInches * 100.0 ) * 4.0 + 0.5 ) / 4.0 );
	}
	return FClamp( S, 1.0, 4.0 );
}

// The frame rate defaults, once each: FrameRateLimit 90 where the ini has none (a cap the player set, or none set after this ran,
// is kept).
// Called by PlayerPawn.PostRender (the local player, with its viewport).
static function SetFrameRateDefaults( PlayerPawn P )
{
	if( default.FrameRateDefaults >= 1 || P == None )
		return;
	if( float( P.ConsoleCommand( "get ini:Engine.Engine.ViewportManager FrameRateLimit" ) ) <= 0 )
		P.ConsoleCommand( "fps 90" );
	default.FrameRateDefaults = 1;
	StaticSaveConfig();
}

// The HUD size factor (the setting, kept between 0.75 and 2).
static function float HudFactor()
{
	if( default.HUDScale <= 0 )
		return 1.0;
	return FClamp( default.HUDScale, 0.75, 2.0 );
}

defaultproperties
{
      bProjectedShadows=True
      bSoftShadows=True
      bSoftMeshLight=True
      bMaterials=True
      bLargerTextures=True
      bBlinkAt30=True
      ModelDetail=2
      MeshLightSoftness=0.600000
      MeshLightFill=0.080000
      ShadowIntensity=1.000000
      HUDScale=1.000000
      HudDrawScale=1.000000
      MasterVolume=160
      SFXVolume=190
      MusicVolume=255
      SpeechVolume=255
}
