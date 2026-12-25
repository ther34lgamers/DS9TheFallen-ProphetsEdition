//=============================================================================
// Texture: An Unreal texture map.
// This is a built-in Unreal class and it shouldn't be modified.
//=============================================================================
class Texture extends Bitmap
	safereplace
	native
	noexport;

// CTV

// keep this matching the code in Hud
const	NoJustify	= 0;
const	Center		= 1;
const	LowerLeft	= 2;
const	LowerRight	= 3;
const	UpperLeft	= 4;
const	UpperRight	= 5;
const	Top			= 6;
const	Bottom		= 7;

// Hud Textures will use the following data for info
// UnEdSrv.cpp handles all the exec loading for this
// XPercent			= Specular
// YPercent			= Friction
// Style			= Alpha
// Justification	= PrimeCount


// Special properties tag for textures - be sure to replicate changes in engine/inc/untex.h


// Subtextures.

// Surface properties.

// Sounds.

// Surface flags. !!out of date

// Texture flags.

//CTV

// Level of detail set.

// Animation.

// Mipmaps.

// OldUnreal bindless texture support
	

// UT v469b texture changes tracker
var(Texture) texture BumpMap;  // Bump map to illuminate this texture with.
var(Texture) texture DetailTexture;  // Detail texture to apply.
var(Texture) texture MacroTexture;  // Macrotexture to apply, not currently used.
var(Texture) float Diffuse;  // Diffuse lighting coefficient.
var(Texture) float Specular;  // Specular lighting coefficient.
var(Texture) float Alpha;  // Alpha.
var(Texture) float DrawScale;  // Scaling relative to parent.
var(Texture) float Friction;  // Surface friction coefficient, 1.0=none, 0.95=some.
var(Texture) float MipMult;  // Mipmap multiplier.
var() sound FootstepSound;  // Footstep sound.
var() sound HitSound;  // Sound when the texture is hit with a projectile.
var bool bInvisible;
var(Surface) editconst bool bMasked;
var(Surface) bool bTransparent;
var bool bNotSolid;
var(Surface) bool bEnvironment;
var bool bSemisolid;
var(Surface) bool bModulate;
var(Surface) bool bFakeBackdrop;
var(Surface) bool bTwoSided;
var(Surface) bool bAutoUPan;
var(Surface) bool bAutoVPan;
var(Surface) bool bNoSmooth;
var(Surface) bool bBigWavy;
var(Surface) bool bSmallWavy;
var(Surface) bool bWaterWavy;
var bool bLowShadowDetail;
var bool bNoMerge;
var(Surface) bool bCloudWavy;
var bool bDirtyShadows;
var bool bHighLedge;
var bool bSpecialLit;
var bool bGouraud;
var(Surface) bool bUnlit;
var bool bHighShadowDetail;
var bool bPortal;
var const bool bMirrored;
var const bool bX2;
var const bool bX3;
var const bool bX4;
var const bool bX5;
var const bool bX6;
var const bool bX7;
var(Quality) private  bool bHighColorQuality;  // High color quality hint.
var(Quality) private  bool bHighTextureQuality;  // High color quality hint.
var private           bool bRealtime;  // Texture changes in realtime.
var private           bool bParametric;  // Texture data need not be stored.
var private transient bool bRealtimeChanged;  // Changed since last render.
var private           bool bHasComp;  // Whether a compressed version exists.
var(Quality) enum ELODSet
{
	LODSET_None,   
	LODSET_World,  
	LODSET_Skin,   
} LODSet;  // No level of detail mipmap tossing.
var(Animation) texture AnimNext;
var transient  texture AnimCurrent;
var(Animation) byte PrimeCount;
var transient  byte PrimeCurrent;
var(Animation) float MinFrameRate;
var(Animation) float MaxFrameRate;
var transient  float Accumulator;
var private native const array<int> Mips;
var private native const array<int> CompMips;
var const ETextureFormat CompFormat;
var private native pointer SourceMip;
var private native pointer TextureHandle;
var transient  int RealtimeChangeCount;
var(SpecialTag) enum ETexInfo
{
	TT_Normal,
	TT_Ladder,
	TT_Lattice,
} TexTag;
var(SpecialTag) ETexMaterial TexMaterial;
var bool bWasRunTimeReduced;  // Whether this texture had mips(0) removed to save memory
var transient		  bool bIsLoaded;  // Whether this texture is loaded

// used by HUD
function Draw( Canvas canvas, optional int shiftX, optional int shiftY )
{
	DrawOpaqueScaled( canvas, 1.0, 1.0, shiftX, shiftY );
}

// used by HUD
function DrawOpaque( Canvas canvas, float opacity )
{
	DrawOpaqueScaled( canvas, opacity, 1.0 );
}

// used by HUD
function DrawOpaqueScaled( Canvas canvas, float opacity, float scale, optional int shiftX, optional int shiftY )
{
	local float XLoc, YLoc;
	local float x;
	local float screenScale;

	x = Opacity * 255.0;

	Canvas.DrawColor.r = x;
	Canvas.DrawColor.g = x;
	Canvas.DrawColor.b = x;

	Canvas.Style = Alpha; // style

	screenScale = Scale * Canvas.SizeX / 800.0 * class'DS9Settings'.default.HudDrawScale;	// DS9-on-469e: the HUD size

	switch( PrimeCount )
	{
		case Center:		// Justify Center - so xp yp measured from center origin and may be negative
			XLoc = Specular * screenScale + Canvas.ClipX / 2.0; 
			YLoc = Friction * screenScale + Canvas.ClipY / 2.0;
			break;
	
		case LowerLeft:
			XLoc = Specular * screenScale;
			YLoc = Canvas.ClipY - Friction * screenScale;
			break;

		case LowerRight:
			XLoc = Canvas.ClipX - Specular * screenScale;
			YLoc = Canvas.ClipY - Friction * screenScale;
			break;

		case UpperLeft:
			XLoc = Specular * screenScale;
			YLoc = Friction * screenScale;
			break;

		case UpperRight:
			XLoc = Canvas.ClipX - Specular * screenScale;
			YLoc = Friction * screenScale;
			break;

		case Top:
			XLoc = Specular * screenScale + Canvas.ClipX / 2.0; 
			YLoc = Friction * screenScale;
			break;

		case Bottom:
			XLoc = Specular * screenScale + Canvas.ClipX / 2.0; 
			YLoc = Canvas.ClipY - Friction * screenScale;
			break;

		default:
			XLoc = Specular * Canvas.ClipX * Scale; 
			YLoc = Friction * Canvas.ClipY * Scale;
			break;
	}

	Canvas.SetPos( XLoc + shiftX, YLoc + shiftY ); 

	Canvas.DrawIcon( self, screenScale );

	Canvas.DrawColor.r = 255;
	Canvas.DrawColor.g = 255;
	Canvas.DrawColor.b = 255;
}

// used by HUD
function DrawLinearScaled( Canvas canvas, float scale, float opacity, float horizontalScale, float verticalScale )
{
	local float XLoc, YLoc;
	local float x;
	local float screenScale, s;

	x = 255.0 * opacity;

	Canvas.DrawColor.r = x;
	Canvas.DrawColor.g = x;
	Canvas.DrawColor.b = x;

	Canvas.Style = Alpha; // style

	screenScale = Canvas.SizeX / 800.0 * class'DS9Settings'.default.HudDrawScale;	// DS9-on-469e: the HUD size

	switch( PrimeCount )
	{
		case Center:		// Justify Center - so xp yp measured from center origin and may be negative
			XLoc = Specular * screenScale + Canvas.ClipX / 2.0; 
			YLoc = Friction * screenScale + Canvas.ClipY / 2.0;
			break;
	
		case LowerLeft:
			XLoc = Specular * screenScale;
			YLoc = Canvas.ClipY - Friction * screenScale;
			break;

		case LowerRight:
			XLoc = Canvas.ClipX - Specular * screenScale;
			YLoc = Canvas.ClipY - Friction * screenScale;
			break;

		case UpperLeft:
			XLoc = Specular * screenScale;
			YLoc = Friction * screenScale;
			break;

		case UpperRight:
			XLoc = Canvas.ClipX - Specular * screenScale;
			YLoc = Friction * screenScale;
			break;

		case Top:
			XLoc = Specular * screenScale + Canvas.ClipX / 2.0; 
			YLoc = Friction * screenScale;
			break;

		case Bottom:
			XLoc = Specular * screenScale + Canvas.ClipX / 2.0; 
			YLoc = Canvas.ClipY - Friction * screenScale;
			break;

		default:
			XLoc = Specular * Canvas.ClipX * Scale; 
			YLoc = Friction * Canvas.ClipY * Scale;
			break;
	}

	Canvas.SetPos( XLoc, YLoc ); 

	s = screenScale * Scale;
	Canvas.DrawTile( self, USize * s * horizontalScale, VSize * s * verticalScale, 0, 0, USize, VSize );

	Canvas.DrawColor.r = 255;
	Canvas.DrawColor.g = 255;
	Canvas.DrawColor.b = 255;
}

// used by HUD
function SetHudData( float XP, float YP, byte Style, optional byte Just )
{
	Alpha = Style;
	PrimeCount = just;

	switch( just )
	{
		case Center:
			Specular = ( 400 - XP * 800 ) * -1;
			Friction = ( 300 - YP * 600 ) * -1;
			break;

		case LowerLeft:
			Specular = XP * 800;
			Friction = 600 - YP * 600;
			break;

		case LowerRight:
			Specular = 800 - XP * 800;
			Friction = 600 - YP * 600;
			break;

		case UpperLeft:
			Specular = XP * 800;
			Friction = YP * 600;
			break;

		case UpperRight:
			Specular = 800 - XP * 800;
			Friction = YP * 600;
			break;

		case Top:
			Specular = ( 400 - XP * 800 ) * -1;
			Friction = YP * 600;
			break;

		case Bottom:
			Specular = ( 400 - XP * 800 ) * -1;
			Friction = 600 - YP * 600;
			break;

		default:
			Specular = XP; 
			Friction = YP;
			break;
	}
}

defaultproperties
{
      BumpMap=None
      DetailTexture=None
      MacroTexture=None
      Diffuse=1.000000
      Specular=1.000000
      Alpha=0.000000
      DrawScale=1.000000
      Friction=1.000000
      MipMult=1.000000
      FootstepSound=None
      HitSound=None
      bInvisible=False
      bMasked=False
      bTransparent=False
      bNotSolid=False
      bEnvironment=False
      bSemisolid=False
      bModulate=False
      bFakeBackdrop=False
      bTwoSided=False
      bAutoUPan=False
      bAutoVPan=False
      bNoSmooth=False
      bBigWavy=False
      bSmallWavy=False
      bWaterWavy=False
      bLowShadowDetail=False
      bNoMerge=False
      bCloudWavy=False
      bDirtyShadows=False
      bHighLedge=False
      bSpecialLit=False
      bGouraud=False
      bUnlit=False
      bHighShadowDetail=False
      bPortal=False
      bMirrored=False
      bX2=False
      bX3=False
      bX4=False
      bX5=False
      bX6=False
      bX7=False
      bHighColorQuality=False
      bHighTextureQuality=False
      bRealtime=False
      bParametric=False
      bHasComp=False
      LODSet=LODSET_World
      AnimNext=None
      PrimeCount=0
      MinFrameRate=0.000000
      MaxFrameRate=0.000000
      CompFormat=TEXF_P8
}
