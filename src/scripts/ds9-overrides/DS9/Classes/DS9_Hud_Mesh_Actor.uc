/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Hud_Mesh_Actor
*
*  Author        Michel de Messieres
*
*  Date          00-08-03
*
*********************************************************************************/
class DS9_Hud_Mesh_Actor expands CTVE_Pawn;

#exec HUDTEXTURE NAME=H_Com_Badge	FILE=Textures\H_COM_Badge01.flc		XP=0.055625		YP=0.055	Style=3		Justify=4

#exec HUDTEXTURE NAME=H_COM_Static	FILE=Textures\H_COM_Static01.flc	XP=0.05625		YP=0.04166	Style=3
#exec HUDTEXTURE NAME=H_COM_Icon	FILE=Textures\H_COM_Icon01.flc		XP=0.017		YP=0.017	Style=3

#exec HUDTEXTURE NAME=H_Com_Border	FILE=Textures\ViewPort_Border.pcx	

#exec HUDTEXTURE NAME=H_Com_IconTwo	FILE=Textures\H_COM_Icon01.flc		XP=0.1		YP=0.91	Style=3

/*
var		name			MouthTag;
var		name			EyesTag;
var		name			EyebrowsTag;
*/
var float X1, X2, Y1, Y2;		// marks the view port
var float CameraFOV;
var float CameraDist;
var bool bFading;
var actor MugShotActor;
var bool bUseBadge;
var DS9_Hud_Mesh_Light theLight;
var mesh oldMesh;	// if we just switched back from menu we need to know what to draw
var bool bInited;
var name lastSpeaker;
var bool bStaticFX;
var float signalStrength;
var float targetSignalStrength;
var actor lastPlayingActor;
var mesh	lastPlayingMesh;
var bool bWillDraw; // will we draw it next tick?
var float LastDrawTime;
var bool bEVASuit;
var bool bValidMugShot; // did we find a match?

function StaticOn()   { bStaticFX = true;  }
function StaticOff()  { bStaticFX = false; }

function DrawStatic( Canvas Canvas )
{
	if( bStaticFX )
	{
		if( FRand() < 0.2 )
			targetSignalStrength = FRand();

		if( FRand() < 0.05 )
			signalStrength = FRand();

		SoundPitch = 50 + signalStrength * 40;
		SoundVolume = 255 * signalStrength;
//		AmbientSound = sound'DS9_Audio_PhaserRifleHum';
		Texture'H_COM_Static'.DrawOpaque( Canvas, ScaleGlow * ( 1 - signalStrength ) );	// signal strength is actually static strength
	}
	else
	{
		targetSignalStrength = 1.0;
		AmbientSound = None;
	}
}

function PostBeginPlay()
{
	FliTexture'H_COM_Static'.Mode = Play_Loop;
	FliTexture'H_COM_Icon'.Mode = Play_Loop;
	FliTexture'H_COM_IconTwo'.Mode = Play_Loop;
	FliTexture'H_COM_Icon'.Rate = 0.5;
	TricorderName = ""; // make sure it doesn't scan

//	theLight = Spawn( class'DS9_Hud_Mesh_Light', self, , Location + Vect( 0,0,100 ) + Vect( 50, 0, 0 ) );
}

function Destroyed()
{
	log("ERROR ERROR ERROR: Someone destroyed the HUD_Mesh_Actor!! " $Enemy );

	if( theLight != None )
		theLight.Destroy();
}

function TempRandomLightLoc()
{
	local vector v;
	if( theLight == None )
		return;

	v = VRand() * 50 + Location;
	v.z = Location.Z + 40;

	theLight.SetLocation(v);
}

function UpdateLocation()
{
	if( Level.Player.Camera != None )
		SetLocation( Level.Player.Camera.Location + (vector(Level.Player.Camera.Rotation)*1.0f) );
	else
		SetLocation( Level.Player.Location );
}

function Tick( float deltaTime )
{
	if( signalStrength < targetSignalStrength )
		signalStrength += deltaTime;
	else
		signalStrength -= deltaTime;

	if( bFading )
		ScaleGlow -= deltaTime;
	else
		ScaleGlow += deltaTime;

	if( ScaleGlow < 0 )
		ScaleGlow = 0;
	if( ScaleGlow > 1.0 )
		ScaleGlow = 1.0;

	AnimRate = AnimRate;

	UpdateLocation();

	if( LastDrawTime < Level.TimeSeconds - 1.0 )
		bWillDraw = false;
	else
		bWillDraw = true;
}

function NotifyWillDraw()
{
	bWillDraw = true;
	LastDrawTime = Level.TimeSeconds;
}

/*****************************************************************************
  FUNCTION:     SetMugShotByTag()
*****************************************************************************/
function SetMugShotByTag( name Speaker, optional bool bForceUseSelf )
{
	local mesh oldMesh;

	UpdateLocation();
	lastSpeaker = Speaker;

	bEVASuit = false;

	if ( !bForceUseSelf )
	if ( Speaker == Level.Player.Speaker_Tag && Level.Player.bShowMenu == false )
	if ( VSize(Level.Player.Location-Level.Player.Camera.Location) < 1000 )
	{
		MugShotActor = Level.Player;
		lastSpeaker = Level.Player.Speaker_Tag;

		if( Level.Player.IsA( 'DS9_SiskoEVA' ) ) bEVASuit = true;
		if( Level.Player.IsA( 'DS9_WorfEVA' ) )  bEVASuit = true;
		if( Level.Player.IsA( 'DS9_KiraEVA' ) )  bEVASuit = true;
		return;
	}

	MugShotActor = self;
	Speaker_Tag = Speaker;

	oldMesh = Mesh;

	bValidMugShot = true;

	switch( Speaker )
	{
		case 'SKO':
			if( Level.Player.bShowMenu )
				Mesh = mesh( DynamicLoadObject( "PLYR.DS9_Sisko",	class'mesh' ) );
			else
			{
				switch( Level.SiskoMesh )
				{
					case SM_Normal:
						Mesh = mesh( DynamicLoadObject( "PLYR.DS9_Sisko",	class'mesh' ) );
						break;
					case SM_EVA:
						bEVASuit = true;
						Mesh = mesh( DynamicLoadObject( "PLYR.DS9_SiskoEVA",	class'mesh' ) );
						break;
					case SM_ES:
						Mesh = mesh( DynamicLoadObject( "PLYR.DS9_Sisko",	class'mesh' ) );			
						break;
				}
			}
			break;
		case 'WRF':
			if( Level.Player.bShowMenu )
				Mesh = mesh( DynamicLoadObject( "PLYR.DS9_Worf",	class'mesh' ) );
			else
			{
				switch( Level.WorfMesh )
				{
					case WM_Normal:
						Mesh = mesh( DynamicLoadObject( "PLYR.DS9_Worf",	class'mesh' ) );
						break;
					case WM_EVA:
						bEVASuit = true;
						Mesh = mesh( DynamicLoadObject( "PLYR.DS9_WorfEVA",	class'mesh' ) );
						break;
					case WM_ES:
						Mesh = mesh( DynamicLoadObject( "PLYR.DS9_Worf",	class'mesh' ) );			
						break;
				}
			}
			break;
		case 'KRA':
			if( Level.Player.bShowMenu )
				Mesh = mesh( DynamicLoadObject( "PLYR.DS9_Kira",	class'mesh' ) );
			else
			{
				switch( Level.KiraMesh )
				{
					case KM_Normal:
						Mesh = mesh( DynamicLoadObject( "PLYR.DS9_Kira",		class'mesh' ) );
						break;	
					case KM_EVA:
						bEVASuit = true;
						Mesh = mesh( DynamicLoadObject( "PLYR.DS9_KiraEVA",		class'mesh' ) );
						break;
					case KM_Cardassian:
						Mesh = mesh( DynamicLoadObject( "PLYR.DS9_KiraCard",	class'mesh' ) );
						break;
				}
			}
			break;
		case 'OBN':
			Mesh = mesh( DynamicLoadObject( "PAWNAI.OBrien",	class'mesh' ) );
			break;
		case 'DAX':
			Mesh = mesh( DynamicLoadObject( "PAWNAI.JadziaDax",		class'mesh' ) );
			break;
		case 'ODO':
			Mesh = mesh( DynamicLoadObject( "PAWNAI.Odo",		class'mesh' ) );
			break;
		case 'BSR':
			Mesh = mesh( DynamicLoadObject( "PAWNAI.Bashir",	class'mesh' ) );
			break;
		case 'GRK':
			Mesh = mesh( DynamicLoadObject( "PAWNAI.Garak",	class'mesh' ) );
			break;
		case 'OBK':
			Mesh = mesh( DynamicLoadObject( "PAWNAI.PrylarObanek",	class'mesh' ) );
			break;
		default:
			bValidMugShot = false;
			break;
	}

	if( oldMesh == Mesh || Mesh == None )
		return;
	else
		bInited = false; // must wait 1 frame to allow proper mesh to settle in

	C3DInitAltMeshes( Mesh );

	UpdateMultiSkins();

	// for the es suits, we have to load it in from plyr textures since it's not a different mesh
	if( Level.Player.bShowMenu == false )
	{
		switch( Speaker )
		{
			case 'SKO':
				switch( Level.SiskoMesh )
				{
					case SM_ES:
						MultiSkins[0] = texture( DynamicLoadObject( "PLYR.DS9_SiskoESBody",	class'texture' ) );				
						MultiSkins[1] = texture( DynamicLoadObject( "PLYR.DS9_SiskoESFace",	class'texture' ) );			
						break;
				}
				break;
			case 'WRF':
				switch( Level.WorfMesh )
				{
					case WM_ES:
						MultiSkins[0] = texture( DynamicLoadObject( "PLYR.DS9_WorfESFace",	class'texture' ) );				
						MultiSkins[1] = texture( DynamicLoadObject( "PLYR.DS9_WorfESBody",	class'texture' ) );			
						break;
				}
				break;
		}
	}

	

	if( Level.Player.bShowMenu  )
	{
		GotoState( 'AnimatingMenu', 'begin' );
	}
	else
	{
		GotoState( 'AnimatingMugShot', 'begin' );
	}

//	C3DUpdateAnimationState( self );

	UpdateFacialTags();

	if( Level.Player.bShowMenu == false )
	{
		lastPlayingActor = MugShotActor;
		lastPlayingMesh = Mesh;
	}
}

function DoAnim( name theAnim, float rate, float tweenTime  )
{
	if( theAnim == '' || Mesh == None )
		return;
	
	PlayAnim( theAnim, rate, tweenTime );
}

state Dormant
{
	
}

function DoFacials()
{
	if( mugShotActor != None )
	if( Pawn( mugShotActor ) != None )
	if( Pawn( mugShotActor ).PhonemeTag != '' )
		Pawn( mugShotActor ).C3DTweenSkinAnimDelay( Pawn( mugShotActor ).PhonemeTag, 'phonemes', FRand() * 0.3, 1.0, 0.1 + FRand() * 0.2 );
}

state AnimatingMugShot
{
	begin:
		Sleep( 0.001 );
		if( ! bInited )
		{
			bInited = true;
			DoAnim('IdleReady1',	0.15,    0.0	);
		}
		else
		{
			if( bStaticFX )
			{
				DoFacials();
				Sleep( 0.1 + FRand() * 0.1 );
			}
			else
				DoAnim('IdleReady1',	0.15,    0.1	);
		}

		FinishAnim();

		if( Mesh == None )
			GotoState( 'Dormant' );

		Goto( 'begin' );

}

auto state AnimatingMenu
{
	begin:
		Sleep( 0.001 );
		if( ! bInited )
		{
			bInited = true;
			DoAnim('IdleReady1',	0.5,    0.0	);
		}
		else
		{
			DoAnim('IdleReady1',	0.5,    0.1	);
		}

		FinishAnim();
		if( FRand() < 0.8 )
			Goto( 'begin' );

		FinishAnim();

		DoAnim('IdleReadyLookR' ,	0.5, 0.1	);
		Sleep( 0.1 );
		FinishAnim();
		DoAnim('IdleReadyLookL',	0.5, 0.1	);
		Sleep( 0.1 );
		FinishAnim();

		if( Mesh == None )
			GotoState( 'Dormant' );

		Goto( 'begin' );
}

/*****************************************************************************
  FUNCTION:     SpeakerActor()
*****************************************************************************/
function actor SpeakerActor()
{
	if( Level.Player.bShowMenu )
		return self;
	else
		return MugShotActor; // self if we manage or an actor actually in the level
}

/*****************************************************************************
  FUNCTION:     GetSpeakerDisplayString()
*****************************************************************************/
function string GetSpeakerDisplayString()
{	 
	if( level.CurrentLineType == 'TRN' )
		return "";

	switch( lastSpeaker )
	{
		case 'SKO':
			return "SISKO";
			break;
		case 'WRF':
			return "WORF";
			break;
		case 'KRA':
			return "KIRA";
			break;
		case 'OBN':
			return "O'BRIEN";
			break;
		case 'DAX':
			return "DAX";
			break;
		case 'ODO':
			return "ODO";
			break;
		case 'BSR':
			return "BASHIR";
			break;
		case 'GRK':
			return "GARAK";
			break;
		case 'OBK':
			return "OBANAK";
			break;
		case 'TRL':
			return "TERREL";
			break;	
	}

	return "";
}

/*****************************************************************************
  FUNCTION:     SetMugShot()
*****************************************************************************/
function SetMugShot( actor newSource )
{
	bEVASuit = false;

	bValidMugShot = true;

	if( newSource.IsA( 'CIN_KiraEVA' ) ) bEVASuit = true;
	if( newSource.IsA( 'CIN_WorfEVA' ) )  bEVASuit = true;
	if( newSource.IsA( 'CIN_SiskoEVA' ) )  bEVASuit = true;

	MugShotActor = newSource;

	if( newSource != None && newSource != self && Pawn( newSource ) != none )
		lastSpeaker = Pawn( newSource ).Speaker_Tag;

	if( newSource != None )
		NewMesh( newSource.Mesh );

	lastPlayingActor = MugShotActor;
	lastPlayingMesh = Mesh;
}

/*****************************************************************************
  FUNCTION:     NewMesh()
*****************************************************************************/
function NewMesh( mesh theMesh )
{
	if( Mesh != theMesh )
	{
		Mesh = theMesh;

		if( Mesh != None )
		{
			C3DInitAltMeshes( Mesh );
			UpdateMultiSkins();
		}

		C3DUpdateAnimationState( self );

		UpdateFacialTags();

//		GotoState( '' );
	}
}

/*****************************************************************************
  FUNCTION:     DisplayCharacterInMenu()
*****************************************************************************/
function DisplayCharacterInMenu( canvas Canvas, int plyrID )
{
	bUseBadge = false;
	bFading = false;
	ScaleGlow = 1.0;

	NotifyWillDraw();

	bValidMugShot = true;

	AmbientGlow = 100; 

	switch( plyrID )
	{
		case 1:
			SetMugShotByTag( 'SKO' );
			break;
		case 2:
			SetMugShotByTag( 'KRA' );
			break;
		case 3:
			SetMugShotByTag( 'WRF' );
			break;
	}

	DefineViewPort( Canvas, 0.30, 0.36, 0.8, 0.86 );
	CameraDist = 900;
}

/*****************************************************************************
  FUNCTION:     ClearFade()
*****************************************************************************/
function ClearFade()
{
	ScaleGlow = 0.0;
}

/*****************************************************************************
  FUNCTION:     DisplayMugShot()
*****************************************************************************/
function DisplayMugShot( canvas Canvas, float subtitleXP )
{
	local DS9_Hud theHud;

	theHud = DS9_Hud( Level.Player.myHud );

	if( theHud == None )
		return;

	if( theHud.bLetterBox )
	{
		CameraDist = 78;

		// DS9-on-469e: the rectangle DS9_Hud.DrawSubtitleText laid out with the text (the HUD size applied to both); the badge too
		if( theHud.bSubPortSet )
		{
			x1 = theHud.SubPortX1;
			y1 = theHud.SubPortY1;
			x2 = theHud.SubPortX2;
			y2 = theHud.SubPortY2;
			theHud.PlaceHudTexture( Texture'H_Com_IconTwo', x1 + 12.0 * theHud.Scale(), y1 - 4.2 * theHud.Scale(), 3 );
			return;
		}
		theHud.GetScreenPosition( subtitleXP - 0.055, 0.917,  x1, y1, 6 );
		theHud.GetScreenPosition( subtitleXP - 0.01, 0.989,  x2, y2, 6 );
	}
	else
	{
		CameraDist = 78;

		if( Canvas.ClipX == 800 )
		{
			theHud.GetScreenPosition( 0.0575125, 0.0500166666,   x1, y1, 4 ); // 4 = upperleft location
			theHud.GetScreenPosition( 0.1347000, 0.1750166666,   x2, y2, 4 );
		}
		else if( Canvas.ClipX == 512 )
		{
			theHud.GetScreenPosition( 0.0587625, 0.0500166666,   x1, y1, 4 ); // 4 = upperleft location
			theHud.GetScreenPosition( 0.1330594, 0.1750166666,   x2, y2, 4 );
		}
		else if( Canvas.ClipX == 640 )
		{
			theHud.GetScreenPosition( 0.0587625, 0.0500166666,   x1, y1, 4 ); // 4 = upperleft location
			theHud.GetScreenPosition( 0.1350125, 0.1750166666,   x2, y2, 4 );
		}
		else if( Canvas.ClipX == 480 )
		{
			theHud.GetScreenPosition( 0.0612625,	0.0500166666,   x1, y1, 4 );  
			theHud.GetScreenPosition( 0.1363249,	0.1750166666,   x2, y2, 4 );
		}
		else if( Canvas.ClipX < 512 )
		{
			theHud.GetScreenPosition( 0.0600125, 0.0500166666,   x1, y1, 4 );  
			theHud.GetScreenPosition( 0.134725,	 0.1750166666,   x2, y2, 4 );
		}
		else if( Canvas.ClipX == 1024 )
		{
			theHud.GetScreenPosition( 0.0587625, 0.0500166666,   x1, y1, 4 ); 
			theHud.GetScreenPosition( 0.1330593, 0.1750166666,   x2, y2, 4 );
		}
		else if( Canvas.ClipX == 1152 )
		{
			theHud.GetScreenPosition( 0.0587625, 0.0500166666,   x1, y1, 4 ); 
			theHud.GetScreenPosition( 0.1367486, 0.1766833333,   x2, y2, 4 );
		}
		else if( Canvas.ClipX == 1280 )
		{
			theHud.GetScreenPosition( 0.0587625, 0.0500166666,   x1, y1, 4 ); 
			theHud.GetScreenPosition( 0.1351861, 0.1766833333,   x2, y2, 4 );
		}
		else	// default - alas
		{
			theHud.GetScreenPosition( 0.0575125, 0.0500166666,   x1, y1, 4 );  
			theHud.GetScreenPosition( 0.1337625, 0.1750166666,   x2, y2, 4 );
		}
	}
}

/*****************************************************************************
  FUNCTION:     DefineViewPort()
*****************************************************************************/
function DefineViewPort( Canvas canvas, float xp1, float yp1, float xp2, float yp2 )
{
	local DS9_Hud theHud;

	theHud = DS9_Hud( Level.Player.myHud );

	if( theHud == None )
		return;

	X1 = canvas.ClipX * xp1;
	X2 = canvas.ClipX * xp2;
	Y1 = canvas.ClipY * yp1;
	Y2 = canvas.ClipY * yp2;
}

function UseBadge( bool byes )
{
	bUseBadge = byes;
}

final function DrawStretchedTextureSegment( Canvas C, float X, float Y, float W, float H, 
									  float tX, float tY, float tW, float tH, texture Tex ) 
{
	C.SetPos( X, Y );
	C.DrawTileClipped( Tex, W, H, tX, tY, tW, tH);
}

//---------------------------------
event C3DPreRender()
//---------------------------------
{
	if( bWillDraw && MugShotActor != None )
	{
		if( MugShotActor.bDeleteMe )
			return;

		if ( MugShotActor == self )
			bBehindView=true;

		C3DUpdateAnimationState( MugShotActor );
	}
	else
		bBehindView=false;

	UpdateLocation();
}

/*****************************************************************************
  FUNCTION:     Draw()
*****************************************************************************/
function Draw( canvas Canvas, optional bool fading )
{
	local float oldScaleGlow;
	local ERenderStyle oldStyle;
	local byte oldAmbientGlow;
	local float op;
	local int w, h;
	local DS9_Hud theHud;

	theHud = DS9_Hud( level.player.myhud );

	bFading = fading;

	if( ScaleGlow <= 0 )
		return;

	if( Level.Player.bShowMenu == false )
	{
		if( level.CurrentLineType == 'TRN' )
			bUseBadge = true;

		if( bUseBadge || Mesh == None )
		{
			if( CTVE_Hud( Level.Player.myHud ).bLetterBox )
				Texture'H_Com_IconTwo'.DrawOpaque( Canvas, ScaleGlow );
			else
				Texture'H_Com_Badge'.DrawOpaque( Canvas, ScaleGlow );
			return;
		}
	}

	if( MugShotActor == None )
		MugShotActor = self;

	if( MugShotActor.bDeleteMe )
		return; // nooooo

	if( Level.Player.bShowMenu == false )
	{
		if( IsInState( 'AnimatingMugShot' ) == false )
			GotoState( 'AnimatingMugShot' );

		if( MugShotActor != lastPlayingActor && lastPlayingActor != self )
			SetMugShot( lastPlayingActor );	// recover since we swapped it during menu schtuff
		else if( lastPlayingMesh != mesh )
		{
			MugShotActor = self;
			NewMesh( lastPlayingMesh );
		}

		lastPlayingActor = MugShotActor; // preserve it
		lastPlayingMesh = mesh;
	}

	SetUpViewport( canvas );	

	if( MugShotActor == self )
	{
//		C3DUpdateAnimationState( self );
		MugShotActor.DrawType = DT_Mesh;
	}
	
	if( theLight != None )
		theLight.bHidden = false;

	oldScaleGlow = MugShotActor.ScaleGlow;
	oldStyle = MugShotActor.Style;
	oldAmbientGlow = MugShotActor.AmbientGlow;

	if( bFading == false )
		ScaleGlow = 1.0; 

	MugShotActor.ScaleGlow = ScaleGlow;

	MugShotActor.Style = STY_Blended;	

	MugShotActor.AmbientGlow = ScaleGlow * 100; // this must fade out too

	if( bStaticFX )
		ScaleGlow *= FRand() * 0.5;

	op = 255.0 * ScaleGlow;

	canvas.SetColor( 255, 255, 255 );

	if( bInited )
		canvas.DrawActor( MugShotActor, false );

	LastDrawTime = Level.TimeSeconds;

	if( Level.Player.bShowMenu == false && Level.Player.myHud != None && CTVE_Hud( Level.Player.myHud ).bLetterBox )
	{
		// frameit
		w = X2 - X1;
		h = Y2 - Y1;

		canvas.Style = 1;
		
		if( theHud != None ) theHud.SmoothOff();

		DrawStretchedTextureSegment( canvas, 0, 0, 7, 3, 0, 0, 7, 3, Texture'H_Com_Border' );		// top left
		DrawStretchedTextureSegment( canvas, 0, 0, 3, 7, 0, 0, 3, 7, Texture'H_Com_Border' );		// top left
		DrawStretchedTextureSegment( canvas, 0, 0, 5, 4, 0, 0, 5, 4, Texture'H_Com_Border' );		// top left
		DrawStretchedTextureSegment( canvas, 0, 0, 4, 5, 0, 0, 4, 5, Texture'H_Com_Border' );		// top left

		DrawStretchedTextureSegment( canvas, 7, 0, w - 10, 3, 8, 0, 1, 3, Texture'H_Com_Border' );	// top
		DrawStretchedTextureSegment( canvas, w - 3, 0, 3, 3, 13, 0, 3, 3, Texture'H_Com_Border' );	// top right
		DrawStretchedTextureSegment( canvas, 0, 7, 3, h - 10, 0, 8, 3, 1, Texture'H_Com_Border' );	// left
		DrawStretchedTextureSegment( canvas, w - 3, 3, 3, h - 6, 13, 3, 3, 1, Texture'H_Com_Border' );	// right
		DrawStretchedTextureSegment( canvas, 3, h - 3, w - 6, 3, 3, 13, 1, 3, Texture'H_Com_Border' );	// bottom
		DrawStretchedTextureSegment( canvas, w - 3, h - 3, 3, 3, 13, 13, 3, 3, Texture'H_Com_Border' );	// bottom right
		DrawStretchedTextureSegment( canvas, 0, h - 3, 3, 3, 0, 13, 3, 3, Texture'H_Com_Border' );	// bottom left

		if( theHud != None ) theHud.SmoothOn();	
	}

	MugShotActor.ScaleGlow = oldScaleGlow;
	MugShotActor.Style = oldStyle;
	MugShotActor.AmbientGlow = oldAmbientGlow;
	
	if( MugShotActor != self )
		MugShotActor.bHidden = false;
//	else
//		MugShotActor.DrawType = DT_None;

	if( theLight != none )
		theLight.bHidden = true;
}

/*****************************************************************************
  FUNCTION:     SetUpViewport
*****************************************************************************/
function SetUpViewport( canvas Canvas )
{
	local vector  CamLocation;
	local rotator CamRotation;
	local vector  BonePos;
	local rotator BoneRot;
	local vector X, Y, Z;
	local vector FaceDir;

	if( MugShotActor == None )
		MugShotActor = self;

	if( Level.Player.bShowMenu || MugShotActor.C3DUsesC3DMesh() == false )
	{
		CamLocation = Location + Vector( Rotation ) * CameraDist;
		CamRotation = Rotator( Vector( Rotation ) * -1 );
	}
	else
	{
		MugShotActor.C3DGetJointWorldPos( 'Bip01_Head', BonePos, BoneRot );
		// DS9-on-469e: the camera stands in front of the face, not of the body. The original used the actor's Rotation,
		// so a speaker whose head is turned, or whose animation turns the body away (Worf at the console in CM01a_SW), was
		// seen from the side or the back. The head bone's -Z axis points out of the face (Biped Bip01_Head); kept level.
		GetAxes( BoneRot, X, Y, Z );
		FaceDir = -Z;
		FaceDir.Z = 0;
		if( VSize( FaceDir ) < 0.3 )
			FaceDir = Vector( MugShotActor.Rotation );
		FaceDir = Normal( FaceDir );
		CamLocation = BonePos + FaceDir * CameraDist + Vect(0,0,5);
		CamRotation = Rotator( FaceDir * -1 );
	}

	Canvas.SetRenderFrame( X1, Y1, X2-X1, Y2-Y1, CamLocation, CamRotation, CameraFOV, true );
}

function TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation, Vector momentum, name damageType)
{
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/

