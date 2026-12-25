 //=============================================================================
// CTVE_PlayerPawn.
// Collective version of PlayerPawn - overrides certain Epic PlayerPawn functionality
//=============================================================================
class CTVE_PlayerPawn expands PlayerPawn
	config(user)
	native;

#exec AUDIO IMPORT NAME=CTVE_PlayerPawn_UnderWater	FILE=sounds\liquid_undr_A.wav
#exec AUDIO IMPORT NAME=CTVE_PlayerPawn_Bubbles1	FILE=sounds\undr_wtr_1.wav
#exec AUDIO IMPORT NAME=CTVE_PlayerPawn_Bubbles2	FILE=sounds\undr_wtr_2.wav
#exec AUDIO IMPORT NAME=CTVE_PlayerPawn_Bubbles3	FILE=sounds\undr_wtr_3.wav
#exec AUDIO IMPORT NAME=CTVE_PlayerPawn_Bubbles4	FILE=sounds\undr_wtr_4.wav
#exec AUDIO IMPORT NAME=CTVE_PlayerPawn_Bubbles5	FILE=sounds\undr_wtr_5.wav

var sound UnderWater;
var sound BubblesSounds[5];

// Input flags
var bool		bOldbSneak;
var bool		bOldWasForward;
var bool		bOldWasBack;
var bool		bOldWasLeft;
var bool		bOldWasRight;
var bool		bChangedDirection;
var bool		bTryingToMove;
var bool		bMouseLock;
var bool		bDuckHeld;
var input byte	bSneak, bLookKey;
var bool		bKneeDeepWater;
var bool		bLookAround;
var bool		bStepped;
var bool		bWobbling;
var bool		bTakingDamage;
var input byte	bShowObjectives, bModulationUp, bModulationDown;

// special
var travel bool bJustLoaded;	// used to heal key buffer bugs
var travel bool bPreserveInventory; // if we are loading up a clean level, wipe the inventory and load from player start
var travel int	OpsPhase;						// to remember what phase of ops we are in 1,2,3,4
var travel bool bPreserveRotation;
var travel rotator PreservedRotation;
var float GamePlayedTime;	// how long playing in the level

// State / Animation flags
var travel bool		bPoisoned;
var float       PoisonDelay;
var(Special) float PoisonPainInterval;
var bool		bIsCrawling;
var float		PushToCrawlTimer;
var float		PushToAutoDuckTimer;
var int			PitchAdjust;
var enum EDuckStageType {
	DST_Standing,
	DST_StandToDuck,
	DST_Ducking,
	DST_DuckToCrawl,
	DST_Crawling,
	DST_CrawlToDuck,
	DST_DuckToStand
}DuckStage;
var(Special) vector		HangingAdjust;
var(Special) vector		LadderAdjust;
var(Special) float		ClamberAdjust;

// Melee combat control vars
var enum EMeleeType
{
	MT_None,
	MT_LeftHand,
	MT_RightHand,
	MT_LeftFoot,
	MT_RightFoot,
	MT_LocalLeftHand,
	MT_LocalRightHand,
	MT_LocalLeftFoot,
	MT_LocalRightFoot
}MeleeType;
var float MeleeTimer;
const MeleeTimeTillRelax = 4.0;
var bool bUsingBatleth;
var bool bUsingJemLance;

// Camera flags
var CTVE_Camera Camera;
//XCAM var CTVE_Camera OldCamInfo;
var bool bForceFirstPerson;
var int CameraFlag;
var vector OldCameraLocation;
var rotator OldCameraRotation;
var vector OriginalPrePivot;	// Original Pre Pivot set by player script
var float  PivotZ;				// Adjustment to OriginalPrePivot, to account for ducking etc.
var float  FeetPivotZ;			// Adjustment to OriginalPrePivot, to account for aligning feet with surface
var vector PivotOffset;			// PrePivot Offset that smooth adjusts with time. Smooths player adjusting.
var float  EyeZ;				
var float  HeightOffset;		// Height offset that adjusts with time (helps determine chest height and eye height). Smooths camera.
var vector LocationOffset;		// Location offset, used after resize with adjust to fit. Smooths camera.
var vector ShakeCamera;
var rotator RollCamera;
var rotator OldViewRotation;
var PointRegion CameraRegion;
var bool bLockCamera;
var rotator LocalViewRotation;
var float	LocalViewReturnRate;

// Debug Print Vars
var(Debug) bool		DBG_bAdjustXYZ;
var(Debug) float	DBG_X;
var(Debug) float	DBG_Y;
var(Debug) float	DBG_Z;
var(Debug) int		DBG_bShowHelpObjs;
var		   int		WorstViewTarget;

// Current Telecheat pointer
var CTVE_TeleCheat CurrentTeleCheat;

// Actor managers, manages decals and particles
var CTVE_AManager DecalManager;
var CTVE_AManager ParticleManager;

// Player control vars
var				int		LedgeItem;
var				float	LedgeHeight;
var				float	LedgeDepth;
var				float	HeadRoom;
var				vector	LedgeNormal;
var				vector	FloorNormal;
var(Collision)	const float DuckCollisionHeight;
var(Collision)	const float CrawlCollisionHeight;
var(Collision)	const float CrawlCollisionRadius;
var(Collision)	const float ArmCollisionHeight;
var(Collision)	const float HandCollisionHeight;
var				float	StandCollisionHeight;
var				float	CollisionHeightOverride;
var				vector	ForceDuckLocation;
var				bool	bOnWaterSurface;
var(Collision)	float	ChestHeight;
var				PointRegion ChestRegion;
var				float	WaterHeight;
var				vector	LadderLocation;
var				int		SpecialMoveStage;
var				vector	ImpactLocation;
var				float	SlideSpeed;
var				actor	ActivateCaller;		// The actor who instigated a "activate" animation
var				name	ActivateAnimation;	// The animation to show the animation
var				vector	ActivateLocation;	// The location to be "IK'd" to
var				rotator	ActivateRotation;	// The rotation when activating
var				Inventory PickupItem;
var				byte	RandomControl;
var				float	FallHeight;			// Height where a fall started

// Climb down ladder consts
const ClamberProne	 = 0.72;
const ClamberDown	 = 0.54;
const ClamberStop	 = 0.1;
const LadderOutDist  = 18;
const LadderDownDist = 60; //70;

// Misc variables
var CTVE_PlayerStart PlayerStart;
var int			MovieFrame;
var bool		bRecordMovie;
var float		IsConspicuous;
var Weapon		HolsteredWeapon;
var travel int	RestoreWeaponSlot;		// used to restore the held weapon when you transition between levels
var bool		bMuffledSounds;			// are we using breather
var sound		CurrentMusic;			// Any music track that's currently playing (not ambient)
var float		LastFireTime;			// last time player fired
var bool		bIsCloaked;				// is the player cloaked
var bool		bStartsWithMines;		// mines are special cased since they disappear from inventory when you use last one

//---------------------
var enum ESurfaceHitType {
//---------------------
	SHT_None,
	SHT_Actor,
	SHT_Mover,
	SHT_Wall,
	SHT_Ladder
}SurfaceHitType;

var(WeaponTri)	bool bWeaponTriActive;

// currently bSpecialCameraControl only turns off the forward backwards motion for player
// it sets rotation from normal player calculations and read SpecialCameraLocation to get
//		the correct position.
var bool bSpecialCameraControl;		// if true, camera location = SpecialCameraLocation
var Vector SpecialCameraLocation; 	

// Cheat Disable Paul Im
//===============Collective Suff  Paul Im
var bool bCheatConsole;
//===========================================================================
// Cheat Disable Paul Im
//===========================================================================
exec function Ping();
exec function ViewPlayerNum(optional int num);
exec function Profile();
exec function Admin( string CommandLine );
exec function AdminLogin( string Password );
exec function AdminLogout();
exec function PlayerList();
exec function ShowSpecialMenu( string ClassName );
exec function Taunt( name Sequence );
exec function FeignDeath();
exec function CallForHelp();
exec function Grab();
exec function Speech( int Type, int Index, int Callsign );
exec function Say( string Msg );
exec function TeamSay( string Msg );
exec function LocalTravel( string URL );
exec function ThrowWeapon();
exec function Kick( string S );
exec function SetMouseSmoothThreshold( float F );
exec function SetMaxMouseSmoothing( bool B );
exec function ActivateTranslator();
exec function ActivateHint();
exec function ChangeHud();
exec function ChangeCrosshair();
exec function FunctionKey( byte Num );
exec function GetWeapon(class<Weapon> NewWeaponClass );
//exec function Suicide();
exec function AlwaysMouseLook( Bool B );
exec function SnapView( bool B );
exec function StairLook( bool B );
exec function SetDodgeClickTime( float F );
exec function SetName( coerce string S );
exec function Name( coerce string S );
exec function SetAutoAim( float F );
exec function SetHand( string S );
exec function ViewPlayer( string S );
exec function CheatView( class<actor> aClass );
exec function NeverSwitchOnPickup( bool B );
exec function InvertMouse( bool B );
exec function SwitchLevel( string URL );
exec function SwitchCoopLevel( string URL );
exec function ShowScores();
exec function ShowLoadMenu();
exec function AddBots(int N);
exec function ClearProgressMessages();
exec function SetProgressMessage( string S, int Index );
exec function SetProgressColor( color C, int Index );
exec function SetProgressTime( float T );
exec function Amphibious();
exec function SetWeaponStay( bool B);
exec function ShowInventory();
exec function Invisible(bool B);
exec function BehindView( Bool B );
exec function SetBob(float F);
exec function SetFriction( float F );
exec function SetSpeed( float F );
exec function TimeDemo( bool bActivate, optional bool bSaveToFile, optional int QuitAfterCycles );
exec function ShowPath();
exec function RememberSpot();
exec function SetViewFlash(bool B);

exec function StartScriptDebug( optional class<actor> aClass )
{
	local actor A, Best;
	local float BestDistance;

	if ( aClass == None )
		aClass = class'actor';

	ForEach AllActors( aClass, A )
		if ( Best == None || VSize(A.Location-Location) < BestDistance )
		{
			BestDistance = VSize(A.Location-Location);
			Best = A;
		}

	if ( Best != None )
		Best.ScriptDebug(true);
}

exec function SkipLevel( name theTag )
{
	local CTVE_EndLevel A;
	local Teleporter T;

	if( Level.TimeSeconds <= 0.5 )
		return; // doesn't work to avoid repeats

	if( myHud != None && myHud.HudEvent( 3000 ) )
		return; // hud handled it

	if( myHud != None && CTVE_Hud( myHud ).bLetterBox )
	{
		ShowMenu(); // skips the cinematic
		return;		
	}

	// TODO - Make sure this is turned off for GOLD_RELEASE
	if( !bCheatConsole )
		return;

	if( Level.Player.OpsPhase != 0 )
	{
		// first check for promenade exits so that we can link out not back to ops
		foreach AllActors( class'CTVE_EndLevel', A )
		{
			// if skipping there should just be one
			if( A.bLeavesDS9 )
			{
				A.bEnabled = true;
				A.FinishTouch();
				return;
			}
		}

		foreach GhostActors( class'CTVE_EndLevel', A, '', true )
		{
			// if skipping there should just be one
			if( A.bLinksLevelParts )
			if( theTag == '' || theTag == A.Tag )
			{
				A.bEnabled = true;
				A.FinishTouch();
				return;
			}
		}

		// now find end levels with no player defined - since there is a cinematic which screws us
		foreach AllActors( class'CTVE_EndLevel', A )
		{
			// if skipping there should just be one
			if( A.bLinksLevelParts )
			{
				A.bEnabled = true;
				A.FinishTouch();
				return;
			}
		}
	}

	foreach GhostActors( class'CTVE_EndLevel', A, '', true )
	{
		// if skipping there should just be one
		if( A.bLeavesDS9 )
		if( theTag == '' || theTag == A.Tag )
		{
			A.bEnabled = true;
			A.FinishTouch();
			return;
		}
	}

	// ok, now any ctve_endLevel will do
	foreach AllActors( class'CTVE_EndLevel', A )
	{
		// if skipping there should just be one
		if( theTag == '' || theTag == A.Tag )
		{
			A.bEnabled = true;
			A.FinishTouch();
			return;
		}
	}

	foreach GhostActors( class'CTVE_EndLevel', A, '', true )
	{
		// if skipping there should just be one
		if( theTag == '' || theTag == A.Tag )
		{
			A.bEnabled = true;
			A.FinishTouch();
			return;
		}
	}
}

exec function SetDesiredFOV(float F)
{
	if(bCheatConsole)
		Super.SetDesiredFOV(F);
}

exec function SetJumpZ( float F )
{	
	if(bCheatConsole)
		Super.SetJumpZ(F);
}
exec function FOV(float F)
{	
	if(bCheatConsole)
		Super.FOV(F);
}
exec function ViewClass( class<actor> aClass, optional bool bQuiet )
{	
	if(bCheatConsole)
		Super.ViewClass( aClass, bQuiet );
}
exec function SloMo( float T )
{	
	if(bCheatConsole)
		Super.SloMo(T);
}
exec function CauseEvent( name N )
{	
	if(bCheatConsole)
		super.CauseEvent(N);
}
exec function PlayersOnly()
{
	if(bCheatConsole)
		super.PlayersOnly();
}
exec function Fly()
{
	if(bCheatConsole)
		super.Fly();
}
exec function Ghost()
{
	if(bCheatConsole)
		super.Ghost();
}
exec function AllAmmo()
{
	if(bCheatConsole)
		super.AllAmmo();
}
exec function God()
{
	if(bCheatConsole)
		super.God();
}
exec function KillAll(class<actor> aClass)
{
	if(bCheatConsole)
		super.KillAll(aClass);
}
exec function KillPawns()
{
	if(bCheatConsole)
		super.KillPawns();
}
exec function Summon( string ClassName )
{
	if(bCheatConsole)
		super.Summon(ClassName);
}
exec function PoisonSelf()
{
	bPoisoned = true; // just for some debug testing - Michel
}

//============================================================================
function bool CheckForWeaponObstruction( optional bool bUseThisFirePos, optional vector FirePos );
function LetGo();
function PlayWobbling( float DeltaTime );
function PlayWaitingX( float TweenTime );
function GetWeaponTipData( float ProjectileSpeed, out vector TipLocation, out rotator TipRotation );
function UpdateWeaponTip( float ProjectileSpeed );
function UpdatePlayerIK();
function SetPlayerLimbIK( int Limb, vector LocalPos, float Duration );
function ResetPlayerLimbIK( int Limb );
function PlayTapSound();
function PlayActivateSound();
function FootStep();
function KillWeaponIK();
function PlayerPlayFoleySound( Actor A, EFoleySoundType Type, float VolumeModifier, float Radius, optional float optionalPitchModifier );
function ProcessMeleeAttack( float DeltaTime );
function bool CanChangeWeapon( bool Up );
function bool PlayMeleeAttack( bool Alt );
function bool TweenToClambering(float tweentime);
function bool PlayClambering();
function TweenToClimbing(float tweentime);
function PlayClimbing( float Z );
function TweenTohanging(float tweentime);
function PlayHanging( float Strafe );
function TweenToTreading(float tweentime);
function PlayTreading();
function InitPlayerStart();
function MeleeFire( optional bool Alt );
function PlayGettingBlown( string Dir );
function PlayGetUp();
function PlayGettingHit( string BodyPart, string Dir );
function PlayZapped();
function PlayZapRecovery();
function EquipInventory();
function SpecialStateEvent();
function PlaySneaking();
function PlayWading();
//============================================================================

//-----------------------------------------
exec function JumpPos( int X, int Y, int Z, optional int Yaw )
//-----------------------------------------
{
	local vector	NewPos;
	local rotator	NewRot;

	NewPos.X = X;
	NewPos.Y = Y;
	NewPos.Z = Z;
	SetLocation( NewPos );
	NewRot.Yaw = Yaw;
	SetRotation( NewRot );
}

//-----------------------------------------
exec function QuickSave()
//-----------------------------------------
{
	local bool bPaused;

	if( Level.Player.Health <= 0 )
		return;

	if( Level.bIntroLevel )
		return; // can't save intro level

	if( myHud != None && CTVE_Hud( myHud ).bLetterBox )
		return;

	if( Level.Pauser == "" )
	{
		bPaused = true;
		Pause();
	}

	if ( Health > 0 && Camera.Target == None && ! bShowMenu )
		ConsoleCommand("SaveGame QuickSave");

	if( bPaused )
		Pause();		// undo what we did to restore game state
}


//============================================================================
exec function RestartLevel()
//============================================================================
{
	if( myHud != None && CTVE_Hud( myHud ).bLetterBox && ! bCheatConsole )
		return; // don't restart cinematics

	if( OpsPhase != 0 && ! bCheatConsole )
		return; // we don't do restarting in ops

	if( bAdmin || Level.Netmode==NM_Standalone )
		ClientTravel( "?RESTART", TRAVEL_Relative, false );
}

//-----------------------------------------
exec function QuickLoad()
//-----------------------------------------
{
	if( myHud != None && CTVE_Hud( myHud ).bLetterBox )
		return;

	if( Level.Player.myHud != None )
		Level.Player.myHud.ConfirmQuickLoad();
	else
		ClientTravel( "?load=QuickSave.dsa", TRAVEL_Absolute, false);
}

//-----------------------------------------
exec function Condition( String theCondition )
//-----------------------------------------
{
	BroadCastMessage( Level.Player.TestCondition( theCondition ) );	// for testing
}

//-----------------------------------------
exec function IncreasePhaserFrequency()
//-----------------------------------------
{
	ChangePhaserFrequency( 1 );
}

//-----------------------------------------
exec function DecreasePhaserFrequency()
//-----------------------------------------
{
	ChangePhaserFrequency( -1 );
}

function ChangePhaserFrequency( int delta )
{}

//-----------------------------------------
exec function PawnCondition( String theCondition )
//-----------------------------------------
{
	local CTVE_Pawn A;
	local CTVE_Pawn BestPawn;
	local float BestDist;

	BestDist = 99999;

	foreach AllActors( class'CTVE_Pawn', A )
	{
		if( A != Level.Player )
		if( VSize( A.Location - Level.Player.Location ) < BestDist )
		{
			BestPawn = A;
			BestDist = VSize( A.Location - Level.Player.Location );
		}
	}

	if( BestPawn == None )
		return;

	BroadCastMessage( BestPawn $ " Enemy " $ BestPawn.Enemy $ " ----- " $ BestPawn.TestCondition( theCondition ) );	// for testing
}

//-----------------------------------------
function ToggleZoom()
//-----------------------------------------
{
	// Michel - Overriding this because using DefaultFOV != DesiredFOV is not wise anymore - LD's can control fov in cinematics causing problems
	if ( bForceFirstPerson )
		EndZoom();
	else
		StartZoom();
}

//-----------------------------------------
exec function PhaserOrBatleth()		{	SwitchWeapon(1);	}
exec function Phaser()				{	SwitchWeapon(1);	}
exec function Rifle()				{	SwitchWeapon(2);	}
exec function Mines()				{	SwitchWeapon(3);	}
exec function GrenadeLauncher()		{	SwitchWeapon(4);	}
exec function CardassianDisruptor()	{	SwitchWeapon(5);	}
exec function M4Rifle()				{	SwitchWeapon(6);	}
exec function ShockBlade()			{	SwitchWeapon(7);	}
exec function PlasmaThrower()		{	SwitchWeapon(8);	}
exec function EMPulseRifle()		{	SwitchWeapon(9);	}
exec function Batleth()				{	SwitchWeapon(1);	}

//-----------------------------------------
exec function PlaySoundWhenVolumeChanged()
//-----------------------------------------
{
	// options sends this call when volume is changed
	if( Level.Player.myHud != None )
		Level.Player.myHud.PlaySoundWhenVolumeChanged();
}

//-----------------------------------------
exec function SwitchWeapon ( byte F )
//-----------------------------------------
{
	if( Level.Player.myHud != None )
		Level.Player.myHud.SwitchWeaponByInventoryGroup( F );
	else
		Super.SwitchWeapon( F );	// let old unreal handle it - this should just be for debugging when no hud
}

//-----------------------------------------
exec function Breather()
//-----------------------------------------
{
	if( Level.Player.myHud != None )
		Level.Player.myHud.ToggleBreather();
}

//-----------------------------------------
exec function Flashlight()
//-----------------------------------------
{
	if( Level.Player.myHud != None )
		Level.Player.myHud.ToggleFlashlight();
}

//-----------------------------------------
exec function UseHealthItem()
//-----------------------------------------
{
	local Inventory Inv;

	if( bShowMenu )
		return;

	if( Level.Pauser != "" )
		return;

	if( Health <= 0 )
		return;

	if( myHud != None && CTVE_Hud( myHud ) != None && CTVE_Hud( myHud ).bLetterBox )
		return;

	if( Level.Player.Health <= Level.Player.Default.Health )
	{
		Inv = Inventory;
		while( Inv != None )
		{
			if( Inv.Tag == 'DS9_CardassianHypoSpray' ||
				Inv.Tag == 'DS9_HypoSprayRed' ||
				Inv.Tag == 'DS9_BajoranHypoSpray' ||
				Inv.Tag == 'DS9_JemHadarHypoSpray' )
				{
					Inv.Activate();
					return;
				}
			Inv = Inv.Inventory;
		}
	}
}

//-----------------------------------------
exec function DumpSpawned()
//-----------------------------------------
{
	local actor A;
	local int	Count;

	if(!bCheatConsole)
		return;

	log("=========== Script Spawned =============");

	ForEach AllActors( class'actor', A )
		if ( A.bScriptSpawned )
		{
			Count++;
			log("SS: " $A );
		}

	log("Number Script Spawned = " $Count);
}

//-----------------------------------------
exec function Freeze()
//-----------------------------------------
{
	if(!bCheatConsole)
		return;

	if ( IsInState('frozen') )
		gotostate('playerwalking');
	else
		gotostate('frozen');
}

// Note added by Lee 9/16. These are to control the
// engine.CTVE_ModelTest class that is used to cycle through
// all the models in the game.
exec function DBG_NextActor()
{
	local CTVE_ModelTest p;
	foreach AllActors( class 'CTVE_ModelTest', p, '' )
		p.DBG_NextActor();
}

exec function DBG_NextPawn()
{
	local CTVE_ModelTest p;
	foreach AllActors( class 'CTVE_ModelTest', p, '' )
		p.DBG_NextPawn();
}

exec function DBG_NextAnim()
{
	local CTVE_ModelTest p;
	foreach AllActors( class 'CTVE_ModelTest', p, '' )
		p.DBG_NextAnim();
}

exec function DBG_NextAnim10()
{
	local CTVE_ModelTest p;
	foreach AllActors( class 'CTVE_ModelTest', p, '' )
		p.DBG_NextAnim10();
}

exec function DBG_BackAnim10()
{
	local CTVE_ModelTest p;
	foreach AllActors( class 'CTVE_ModelTest', p, '' )
		p.DBG_BackAnim10();
}


exec function DBG_ThumbNextBone()
{
	local CTVE_ModelTest p;
	foreach AllActors( class 'CTVE_ModelTest', p, '' )
		p.DBG_Thumb(1);
}

exec function DBG_ThumbTwistF()
{
	local CTVE_ModelTest p;
	foreach AllActors( class 'CTVE_ModelTest', p, '' )
		p.DBG_Thumb(2);
}

exec function DBG_ThumbTwistB()
{
	local CTVE_ModelTest p;
	foreach AllActors( class 'CTVE_ModelTest', p, '' )
		p.DBG_Thumb(3);
}

exec function DBG_ThumbBRelYawF()
{
	local CTVE_ModelTest p;
	foreach AllActors( class 'CTVE_ModelTest', p, '' )
		p.DBG_Thumb(4);
}

exec function DBG_ThumbBRelYawB()
{
	local CTVE_ModelTest p;
	foreach AllActors( class 'CTVE_ModelTest', p, '' )
		p.DBG_Thumb(5);
}

exec function DBG_ThumbBRelPitchF()
{
	local CTVE_ModelTest p;
	foreach AllActors( class 'CTVE_ModelTest', p, '' )
		p.DBG_Thumb(6);
}

exec function DBG_ThumbBRelPitchB()
{
	local CTVE_ModelTest p;
	foreach AllActors( class 'CTVE_ModelTest', p, '' )
		p.DBG_Thumb(7);
}

exec function DBG_ThumbShowInfo()
{
	local CTVE_ModelTest p;
	foreach AllActors( class 'CTVE_ModelTest', p, '' )
		p.DBG_Thumb(8);
}


// END

// Beam Down Functions

//-----------------------------------------
function Inventory BeamDownItem( vector Loc, optional class<Inventory> theClass, optional string classString )
//-----------------------------------------
{
	// ctv_player handles this
}

//-----------------------------------------
function bool ItemLyingAround( name itemName )
//-----------------------------------------
{
	local Actor A;
	local vector v1, v2;

	foreach RadiusActors( class'Actor', A, 500 )
	{
		if( A.bHidden == false )
		if( A.IsA( itemName ) )
		{
			A = Trace( v1, v2, A.Location, Level.Player.Location, false );
			if( A != Level )
				return true;
		}
	}
	return false;
}

//============================================================================
function bool CanHoldWeapon()
//============================================================================
{
	// can the player hold weapon - return false for ladder etc
	return true;
}

//-----------------------------------------
exec function Speak()
//-----------------------------------------
{
	local actor	A, First;
	local bool	bChooseNext;

	if(!bCheatConsole)
		return;

	// See if we're trying to make another actor play this sound
	foreach AllActors( class 'Actor', A, 'LipSync' )
	{
		if ( bChooseNext )
			break;
		if ( First == None )
			First = A;
		if ( FloorShadow == A )
			bChooseNext = true;
	}

	if ( A == None && First != None )
		A = First;

	if ( A != None )
	{
		A.Trigger(self,None);
		FloorShadow = A;
		ViewTarget = self;
	}
}

//-----------------------------------------
exec function DBG_ToggleAdjustXYZ()
//-----------------------------------------
{
	DBG_bAdjustXYZ = !DBG_bAdjustXYZ;
}

//-----------------------------------------
exec function DBG_AdjustX( float X )
//-----------------------------------------
{
	if( DBG_bAdjustXYZ )
		DBG_X += X;
}

//-----------------------------------------
exec function DBG_AdjustY( float Y )
//-----------------------------------------
{
	if( DBG_bAdjustXYZ )
		DBG_Y += Y;
}

//-----------------------------------------
exec function DBG_AdjustZ( float Z )
//-----------------------------------------
{
	if( DBG_bAdjustXYZ )
		DBG_Z += Z;
}

//-----------------------------------------
exec function DBG_ToggleHelpObjs()
//-----------------------------------------
{
	if(!bCheatConsole)
		return;

	if ( Level.UnHideFlag == 0 )
		Level.UnHideFlag = 1;
	else
	{
		if ( Level.UnHideFlag >= 256 )
			Level.UnHideFlag = 0;
		else
			Level.UnHideFlag *= 2;
	}

	switch( Level.UnHideFlag )
	{
		case 0:
			broadcastmessage("Debug 0: Off");
			break;
		case 1:
			broadcastmessage("Debug 1: View Hidden Actors");
			break;
		case 2:
			broadcastmessage("Debug 2: View Paths");
			break;
		case 4:
			broadcastmessage("Debug 3: View Traces");
			break;
		case 8:
			broadcastmessage("Debug 4: View Pawn Stats");
			break;
		case 16:
			broadcastmessage("Debug 5: View Actor Stats");
			break;
		case 32:
			broadcastmessage("Debug 6: View Bounding Boxes (collision and render)");
			break;
		case 64:
			broadcastmessage("Debug 7: View Attachment Points");
			break;
		case 128:
			broadcastmessage("Debug 8: Sound logging (Start and Stop)");
			break;
		case 256:
			broadcastmessage("Debug 9: Spline / COmmander Debugging");
			break;
	}
}

//-----------------------------------------
exec function dmode( int Mode )
//-----------------------------------------
{
	local int Bit;

	if(!bCheatConsole)
		return;

	if ( Mode > 0 )
	{
		Bit = 1;
		while( --Mode > 0)
			Bit*=2;
		Level.UnHideFlag = Level.UnHideFlag ^ Bit;
	}
	else
		Level.UnHideFlag = 0;
}

//============================================================================

// Try to pause the game.
//============================================================================
exec function Pause()
//============================================================================
{
	if ( bShowMenu || Camera.Target != None )
		return;
	if( !SetPause(Level.Pauser=="") )
		ClientMessage(NoPauseMessage);
}

//============================================================================
exec function ViewSelf()
//============================================================================
{
	if(!bCheatConsole)
		return;

	if ( ViewTarget == self )
		Viewtarget = None;
	else
		Viewtarget = self;
}

// The player has pressed the "use" key
//============================================================================
exec function ActivateItem()
//============================================================================
{
	local CTVE_PlayerActivate PA;
	local actor A;
	local CTVE_Pawn P;
	local vector Offset;
	local inventory Item;

	// hud needs to be able to block activate events ( use code 100 )
	if( myHud == None || myHud.HudEvent( 100 ) )	// allow at all?
	{
		if( myHud != None && myHud.HudEvent( 600 ) ) // is inventory open
		{
			Item = SelectedItem;
			// Call the inventory items activate function
			if( SelectedItem != None )
				SelectedItem.Activate();
		}

		// Check touching "InventoryTrigger" actors (legacy)
		if ( Item == None || !Item.IsA('CTVE_Inventory') || !CTVE_Inventory(Item).CheckInventoryTriggers() )
		{
			// Check touching "PlayerActivate" actors
			ForEach TouchingActors( class'CTVE_PlayerActivate', PA )
			{
				ActivateLocation = vect(0,0,0);
				PA.Trigger( Item, None );
				return;
			}
		}
		if ( Item == None && Level.CurrentLineType != 'TTP' )
		{
			// Check for pawns to "talk to"
			foreach RadiusPawns( None, A, 100 )
			{
				if ( A.IsA('CTVE_Pawn') )
				{
					P = CTVE_Pawn(A);
					if ( P.Health > 0 )
					{
						Offset = P.Location-Location;
						if ( (Normal(Offset) dot vector(Rotation)) > 0.7 )
						{
							P.PlayDialog("TTP");
							break;
						}
					}
				}
			}
		}
	}
}

//============================================================================
function bool CanYouPickMeUp( Inventory Item )
//============================================================================
{
	// Pick up items simply by touch?
	return (!Level.bNoActionLevel && ( Item == PickupItem || IsInState('PlayerSwimming') ) );
}

// Call back that happens if the pickup animation succeeded
//============================================================================
function BeginEvent()
//============================================================================
{
//	log("Picking up: " $PickupItem );
	if ( PickupItem != None )
	{
		PickupItem.Touch( self );
		PickupItem = None;
		ActivateLocation = vect(0,0,0);
	}
}

// Call back that happens if the pickup animation failed
//============================================================================
function EndEvent()
//============================================================================
{
//	log("Not picking up: " $PickupItem );
	if ( PickupItem != None )
		PickupItem = None;
}

// Scan for items to pick up. Play a pick up animation if it finds one
//============================================================================
function ScanForItemsToPickup()
//============================================================================
{
	local Inventory Inv, Touching;
	local vector	Offset, HitLocation, HitNormal, TraceAdjust;
	local rotator	Rot;
	local float		Distance2D, HeightOffset, Angle;
	local name		PickupAnimation;
	local bool		bUseCrouch;

	if ( Level.bNoActionLevel )
		return;
	// Can only pick up items if stood still
	if ( bTryingToMove || Physics != PHYS_Walking || VSize(Velocity) > 50.0 || GetAnimGroup(AnimSequence) != 'Waiting' )
		return;

	foreach RadiusActors( class'Inventory', Inv, 75 )
	{
		// Is it not already carried and is not falling
		if ( !Inv.bCarriedItem && Inv.bCollideActors && Inv.Physics != PHYS_Falling && Inv.IsInState('Pickup') && Inv.CanPlayerHaveMe() )
		{
			Offset = Inv.Location - Location;
			HeightOffset = Offset.Z;
//			log("Here1 :" $Inv $" " $HeightOffset );
			// Is it within certain Z constraints
			if ( HeightOffset < (CollisionHeight+10.0) && HeightOffset > -(CollisionHeight+18.0) )
			{
				Distance2D = VSize2D( Offset );
//				log("Here2 :" $Distance2D );
				// Is it within certain XY constraints
				if ( Distance2D < 52 )
				{
					// Is the player pointing towards it (or are we right on top of it)
					Offset.Z = 0;
					Angle = Normal(Offset) dot vector(Rotation);
//					log("Here3 :" $Angle );
					if ( Distance2D < 15 || Angle > 0.4 )
					{
						// Are we touching this item
						foreach TouchingActors( class'Inventory', Touching )
							if ( Touching == Inv )
								break;
						// Can we draw a trace to the item?
						TraceAdjust.Z = Inv.CollisionHeight;
//						log("Here4 :" $Touching $" " $Inv.CollisionHeight );
						if ( Touching == Inv ||
							 Trace( HitLocation, HitNormal, Inv.Location, Inv.Location-Offset, false ) == None ||
							 Trace( HitLocation, HitNormal, Inv.Location+TraceAdjust, (Inv.Location-Offset)+TraceAdjust, false ) == None ||
							 Trace( HitLocation, HitNormal, Inv.Location+TraceAdjust, Location, false ) == None )
						{
							// Depending on height difference use IK or the pickup animation
							if ( !bIsCrouching )
							{
								if ( HeightOffset > 16 && HeightOffset < 32 )
									PickupAnimation = 'ActivateWall';
								if ( HeightOffset < (-CollisionHeight * 0.8) )
									PickupAnimation = 'Pickup';
								else if ( HeightOffset < (-CollisionHeight * 0.2) )
									bUseCrouch = true;
							}
							else
								bUseCrouch = true;
							// If we're facing the item, turn to face. If we're standing on it, move player backwards.
							if ( Angle > 0.7 )
								Rot = rotator(Offset);
							else
								Rot = Rotation;
							// Try to pick it up
							if ( SetPlayerActivate( Inv.Location, Rot, true, bUseCrouch, PickupAnimation, self ) )
								PickupItem = Inv;
//							log("Here's an item: " $Inv $"   " $PickupItem );
						}
					}
				}
			}
		}
	}
}

//============================================================================
function bool SetPlayerActivate( vector Pos, rotator Rot, bool bUseRot, bool bUseCrouch, name ActivateAnim, actor Caller )
//============================================================================
{
	local vector NewLocation, PrevLocation, HitLocation, HitNormal;
	local rotator Dummy;

	// Don't perform activate action if on the move or not walking properly
	if ( !IsInState('PlayerWalking') || bTryingToMove || Physics != PHYS_Walking || VSize(Velocity) > 50.0 || VSize2D(ActivateLocation) != 0.0f )
	{
//		log("Activate: Failed because of movement or physics");
		return false;
	}

	// Determine preferred location and rotation for player
	if ( bUseRot )
		ActivateRotation = Rot;
	else
		ActivateRotation = rotator(Pos-Location);
	ActivateRotation.Roll = 0;
	ActivateRotation.Pitch = 0;
	// Preferred location
	NewLocation = Pos - ( vector(ActivateRotation) * CollisionRadius * 1.8 );
	NewLocation.Z = Location.Z;

	// Try a quick trace to pre-check whether the player can move from his current location to the new location
	if ( Trace( HitLocation, HitNormal, NewLocation, Location, false ) != None )
		return false;

	// Try to fit at this new location
	PrevLocation = Location;
	SetLocation( NewLocation );
	if ( VSize2D( NewLocation-Location ) < (CollisionRadius * 3.0) )
	{
		// Ensure a smooth looking move to new position
		PivotOffset -= (Location-PrevLocation);
		LocationOffset -= (Location-PrevLocation);
		// If we're using IK, rotate a little to help out
		if ( ActivateAnim == '' )
			ActivateRotation.Yaw += 2000;
		// Set variable that the playeractivate state will need
		ActivateAnimation = ActivateAnim;
		ActivateCaller = Caller;
		ActivateLocation = Pos;

		// Handle ducking or standing, or tween to waiting anim
		if ( bUseCrouch && !bIsCrouching )
		{
			DuckStage = DST_StandToDuck;
			PlayDuck();
			DuckStage = DST_Ducking;
		}
		else if ( !bUseCrouch && bIsCrouching )
		{
			DuckStage = DST_DuckToStand;
			PlayDuck();
			DuckStage = DST_Standing;
		}
		else if ( bUseCrouch )
			PlayDuck();
		else
			PlayAnim('TurnL',1.0,0.1);
//			TweenAnim('IdleReady1', 0.1 );

		NextState = 'PlayerActivate';
		GotoState( NextState );
		return true;
	}
	else
	{
//		log("Activate: Failed because couldn't position close enough");
		SetLocation( PrevLocation );
		return false;
	}
}

//============================================================================
exec function TeleCheat()
//============================================================================
{
	local rotator Rot;

	if(!bCheatConsole)
		return;

	if ( CurrentTeleCheat != None )
	{
		if ( CurrentTeleCheat.Next != None )
		{
			CurrentTeleCheat = CurrentTeleCheat.Next;
			if ( SetLocation( CurrentTeleCheat.Location ) )
			{
				CameraFlag = 0;
				Rot = CurrentTelecheat.Rotation;
				ViewRotation = Rot;
				Rot.Pitch = 0;
				SetRotation( Rot );
			}
		}
	}	
}

//============================================================================
exec function ViewWorst( int i )
//============================================================================
{
	if(!bCheatConsole)
		return;

	if ( i == 0 )
		ViewTarget=None;
	else if ( i > 0 && i < 11 )
		WorstViewTarget = i;
}

//============================================================================
exec function SShot()
//============================================================================
{
	local float b;
	local bool bPaused;

	bPaused = ( Level.Pauser != "" );

	if ( bPaused )
		Pause();	// unpause

	b = float(ConsoleCommand("get ini:Engine.Engine.ViewportManager Brightness"));
	ConsoleCommand("set ini:Engine.Engine.ViewportManager Brightness 1");
	ConsoleCommand("flush");
	ConsoleCommand("shot");
	ConsoleCommand("set ini:Engine.Engine.ViewportManager Brightness "$string(B));
	ConsoleCommand("flush");

	if( bPaused )
		Pause(); // repause the game
}

//============================================================================
exec function Movie()
//============================================================================
{
	if(!bCheatConsole)
		return;

	bRecordMovie = !bRecordMovie;
	if ( bRecordMovie )
		SloMo(0.5);
	else
		SloMo(1.0);
}

//============================================================================
exec function ToggleHidden()
//============================================================================
{
	if(!bCheatConsole)
		return;

	DBG_ToggleHelpObjs();
}

//============================================================================
exec function ToggleFirstPerson()
//============================================================================
{
	if(!bCheatConsole)
		return;

	bForceFirstPerson = !bForceFirstPerson;
}

//============================================================================
exec function LockCamera()
//============================================================================
{
	if(!bCheatConsole)
		return;

	bLockCamera = !bLockCamera;
	ViewRotation.Pitch = 0;
}

//============================================================================
exec function GetState( name Temp )
//============================================================================
{
	local Pawn A;

	foreach AllActors( class 'Pawn', A,'Cardassian')
	{
		BroadCastMessage(" Actor ="$A$" state ="$A.GetStateName()); //$" Orders = "$A.Orders);
	}
}

//============================================================================
exec function CycleHud()
//============================================================================
{
	if ( myHud != None )
	{
		myHud.CycleHud2();
		myHUD.SaveConfig();
	}
}

//============================================================================
exec function CycleCrosshair()
//============================================================================
{
	if ( myHud != None )
	{
		myHud.CycleCrosshair2();
		myHUD.SaveConfig();
	}
}

//============================================================================
exec function HolsterWeapon()
//============================================================================
{
	if( Level.Player.myHud == None || Level.Player.myHud.HudEvent( 1000 ) )
	DoHolsterWeapon();
}

// added by Michel
// I need to know when this exec is being key called or when called from other script
// so that I can do the close weapon menu thing if you hit middle button while weapon menu is open.
function DoHolsterWeapon()
{
	if( Weapon != None && (Health <= 0 || Weapon.HolsterWeapon()) )
	{
		StopZoom();
		bForceFirstPerson = False;
		PendingWeapon = None;
		if ( Health > 0 )
		{
			Weapon.PutDown();
		}
		else
		{
/*
			// This code shows the held weapon flying out of hand. Nice, but needs a little work to make weapons look right when they land and we're out of time.
			Weapon.Velocity = Vector(Rotation) * 100 + vect(0,0,140);
			Weapon.bTossedOut = true;
			Weapon.DropFrom(Weapon.Location); 
*/
			Weapon.bHidden = true;
			Weapon = None;
		}
	}
}

//============================================================================
exec function SelectPrevWeapon()
//============================================================================
{
	// overridden by CTV_Player
}

//============================================================================
exec function SelectNextWeapon()
//============================================================================
{
	// overridden by CTV_Player
}

//---------------------------------
exec function NextWeapon()
//---------------------------------
{
	if( CTVE_Hud( myHud ) != None )
	CTVE_Hud( myHud ).ChooseNextWeaponEvent();
}

//---------------------------------
exec function PrevWeapon()
//---------------------------------
{
	if( CTVE_Hud( myHud ) != None )
	CTVE_Hud( myHud ).ChoosePrevWeaponEvent();
}

//============================================================================
exec function Tricorder()
//============================================================================
{
	// overridden by CTV_Player
}

//============================================================================
exec function Communicator()
//============================================================================
{
	// overridden by CTV_Player
}

//============================================================================
exec function ShowMenu()
//============================================================================
{
	// don't toggle menu if invalid hud or in cut scene or in intro map
	if( myHud == None )
		return;

	if( myHud.HudEvent( 2000 ) ) // if credits playing, returns true and turns off credits
		return;

	if ( myHud.HudEvent( 130 ) == False ) // returns false if not ok to toggle menu
	{
		// Fast forward through cut-scene?
		if ( CTVE_Hud(myHud).IsLetterBoxOn() )
			FastForward(true);
		return;					
	}

	bShowMenu = !bShowMenu;

	if( myHud != None )
		myHud.HudEvent( 110 );	// menu was toggled

	if( Level.Netmode == NM_Standalone )
		SetPause( bShowMenu );
}

//============================================================================
exec function Fire( optional float F )
//============================================================================
{
/*
	if ( FloorShadow != None ) // E3 Kludge
	{
		ViewTarget = None;
		FloorShadow = None;
	}
*/
	// NOTE: Added Level.TimeSeconds check which blocks player from punching on first frame of opening level

	if( (myHud != None && myHud.HudEvent( 0 ) == True) || !CanChangeWeapon(true) || Level.TimeSeconds <= 0 || CheckForWeaponObstruction() )
	{
		bFire=0;
		return;
	}

	// hack to block stuck key bug when loading saved game - note need to change this variable name
	if( bJustLoaded )
		return;	

	bJustFired = true;
	if( bShowMenu || (Level.Pauser!="") || (Role < ROLE_Authority) )
	{
		if( (Role < ROLE_Authority) && (Weapon!=None) )
			bJustFired = Weapon.ClientFire(F);
		if ( !bShowMenu && (Level.Pauser == PlayerReplicationInfo.PlayerName)  )
			SetPause(False);
		return;
	}

//	TakeDamage( 1, None, Location, vect(500,500,0), 'Self-Mutilated' );
//	return;

	if( Weapon != None && Weapon.bTargetingFriend )
		return;	// FIXME - play a bloop sound here - can't shoot ol' buddies darn

	if( Weapon != None && !bUsingBatleth )
	{
		CTVE_Weapon(Weapon).GetWeaponTipData( Weapon.ProjectileSpeed, CTVE_Weapon(Weapon).WeaponTipLocation, CTVE_Weapon(Weapon).WeaponTipRotation );
		Weapon.bPointing = true;
//		log("exec Fire - PP 1334");
		PlayFiring();
		Weapon.Fire(F);
	}
	else
	{
//		CTVE_Hud(myHud).ShootSelf(Location,CollisionHeight);
		MeleeFire();
	}
}

//============================================================================
exec function AltFire( optional float F )
//============================================================================
{
	// keep this event 1 or the tricorder alt scan closes up the weapon menu
	// NOTE: Added Level.TimeSeconds check which blocks player from kicking on first frame of opening level
	if( (myHud != None && myHud.HudEvent( 1 ) == True) || Level.TimeSeconds <= 0 || ( !bUsingJemLance && ( !CanChangeWeapon(true) || CheckForWeaponObstruction() ) ) )
	{
		bAltFire=0;
		return;
	}

	bJustAltFired = true;
	if( bShowMenu || (Level.Pauser!="") || (Role < ROLE_Authority) )
	{
		if( (Role < ROLE_Authority) && (Weapon!=None) )
			bJustAltFired = Weapon.ClientAltFire(F);
		if ( !bShowMenu && (Level.Pauser == PlayerReplicationInfo.PlayerName) )
			SetPause(False);
		return;
	}

//	TakeDamage( 1, None, Location, vect(500,500,0), 'Self-Mutilated' );
//	return;
//	Movie();
//	return;

	if( Weapon != None && !bUsingBatleth && !bUsingJemLance )
	{
		CTVE_Weapon(Weapon).GetWeaponTipData( Weapon.AltProjectileSpeed, CTVE_Weapon(Weapon).WeaponTipLocation, CTVE_Weapon(Weapon).WeaponTipRotation );
		Weapon.bPointing = true;
//		log("exec Fire - PP 1348");
		PlayFiring();
		Weapon.AltFire(F);
	}
	else
	{
		MeleeFire(true);
	}
}

//
// Called when player starts a level that is not linked from a previous one.
//
//============================================================================
function ResetStats()
//============================================================================
{
	Health = Default.Health;
	bPoisoned = false;
	bPreserveInventory = false;
}

//
// Called immediately before gameplay begins.
//
//============================================================================
event PreBeginPlay()
//============================================================================
{
	local CTVE_TeleCheat First, Prev, Last, A;
	local CTVE_Camera C;
	local CTVE_Spline S;

	// Link all CTVE_TeleCheat's together - GP
	ForEach AllActors(class 'CTVE_TeleCheat', A)
	{
		Last = A;
		if ( First == None )
			First = A;
		if ( Prev != None )
		{
			A.Prev = Prev;
			Prev.Next = A;
		}
		Prev = A;
	}
	if ( First != None )
	{
		First.Prev = Last;
		Last.Next = First;
		CurrentTeleCheat = First;
	}

	// XCAM Search for a camera, or spawn the default
	ForEach AllActors(class 'CTVE_Camera', C)
	{
		Camera = C;
		break;
	}
	if ( Camera == None )
		Camera = Spawn( class 'CTVE_Camera' );

	// Spawn the Actor managers - GP
	if ( DecalManager == None )
	{
		DecalManager = Spawn( class'CTVE_AManager', self );
		DecalManager.SetNumberOfElements( 40 );
	}
	if ( ParticleManager == None )
	{
		ParticleManager = Spawn( class'CTVE_AManager', self );
		ParticleManager.SetNumberOfElements( 40 );
	}

	// Store the original pre-pivot (used to smooth up stairs when in 3rd person) - GP
	OriginalPrePivot = PrePivot;

	// Spawn a shadow below feet - GP
	SpawnFloorShadow();

	// Set up various variables
	Level.Player = self;
	bIsPlayer = true;
	StandCollisionHeight = Default.CollisionHeight;

	// Let spline actors know about me
	foreach AllActors( class 'CTVE_Spline', S )
	{
		if ( S.MoveActorTag == Tag )
			S.MoveActor = self;
		if ( S.FocusActorTag == Tag )
			S.FocalActor = self;
	}

	Super.PreBeginPlay();
}

//============================================================================
function Possess()
//============================================================================
{
	if ( !Level.Game.bSavedGame )
		Super.Possess();
}

//============================================================================
function ChangedWeapon()
//============================================================================
{
//	log("Here 1 - " $Weapon $" " $Weapon.GetStateNAme() $" " $PendingWeapon $" " $PendingWeapon.GetStateName());
	if ( Weapon != None )
	{
		Weapon.bHidden = true;
//		Weapon.bOnlyOwnerSee = true;
	}
//	log("Here 2 - " $Weapon $" " $Weapon.GetStateNAme() $" " $PendingWeapon $" " $PendingWeapon.GetStateName());

	if ( PendingWeapon != None )
	{
		Weapon = PendingWeapon;
		Weapon.BringUp();
		PendingWeapon = None;
	}
	else
		Weapon = None;
//	log("Here 3 - " $Weapon $" " $Weapon.GetStateNAme() $" " $PendingWeapon $" " $PendingWeapon.GetStateName());
	if ( Weapon != None )
	{
		Weapon.bChangeWeapon = false;
		Weapon.bHidden = false;
		Weapon.Style = STY_Blended;
		Weapon.ScaleGlow = 0;
//		Weapon.bOnlyOwnerSee = false;
	}
}

//============================================================================
function AutoHolster()
//============================================================================
{
	if ( Weapon != None && !Weapon.bChangeWeapon )
	{
		HolsteredWeapon = Weapon;
		DoHolsterWeapon();
		if ( Weapon != None && !Weapon.bChangeWeapon )
			HolsteredWeapon = None;
	}
}

//============================================================================
function AutoUnHolster()
//============================================================================
{
	if ( (Weapon == None || Weapon.bChangeWeapon) && HolsteredWeapon != None && Health > 0 )
	{
		PendingWeapon = HolsteredWeapon;
		ChangedWeapon();
	}
	HolsteredWeapon = None;
}

//============================================================================
function bool PlayJump(){}
//============================================================================

//============================================================================
function BeamOut(){}
//============================================================================

//============================================================================
function DoJump( optional float F )
//============================================================================
{
	if ( CarriedDecoration != None || Level.bNoActionLevel )
		return;
	if ( !bIsCrouching && (Physics == PHYS_Walking) && AnimSequence != 'jump' )
	{
//		if ( !bUpdating )
//			PlayOwnedSound(JumpSound, SLOT_Talk, 1.5, true, 1200, 1.0 );
		if ( (Level.Game != None) && (Level.Game.Difficulty > 0) )
			MakeNoise(0.1 * Level.Game.Difficulty);
//		log("DoJump - PP 1364");
		if ( PlayJump() )
			ApplyJumpVelocity();
		if ( bCountJumps && (Role == ROLE_Authority) && (Inventory != None) )
			Inventory.OwnerJumped();
	}
}

//============================================================================
function ApplyJumpVelocity()
//============================================================================
{
	Velocity.Z = JumpZ;
	if ( Base != Level )
		Velocity.Z += Base.Velocity.Z;

	SetPhysics(PHYS_Falling);
}

//============================================================================
function HandleWalking()
//============================================================================
{
	local PointRegion R;
	local vector Knee;

	// Handle wading
	bKneeDeepWater = false;
	if ( FootRegion.Zone.bWaterZone && Physics == PHYS_Walking )
	{
		Knee = Location;
		Knee.Z -= (CollisionHeight * 0.5);
		GetRegion( Knee, R );
		if ( R.Zone.bWaterZone )
			bKneeDeepWater = true;
	}

	// KLUDGE: Force sneak to run key
//	bSneak = bRun;

	bIsWalking = ( (bRun != 0) || (bSneak != 0) || bKneeDeepWater /*|| Level.bNoActionLevel*/ ); //|| (SlideSpeed<(GroundSpeed*0.3)) ); //|| ((bDuck != 0) && bIsCrouching ) );
}

//============================================================================
event PlayerInput( float DeltaTime )
//============================================================================
{
	local float SmoothTime, FOVScale, MouseScale, AbsSmoothX, AbsSmoothY, MouseTime;

	// Play automatic
	if ( bNoVoices )
	{
		if ( FRand() < 0.001 )
		{
			SkipLevel('');
			return;
		}
	
		if ( FRand() < 0.01 )
			RandomControl = Rand(255);

		if ( (RandomControl & 1) != 0 )
			aBaseX -= 300;
		if ( (RandomControl & 2) != 0 )
			aBaseX += 300;
		if ( (RandomControl & 4) != 0 )
			aBaseY -= 300;
		if ( (RandomControl & 8) != 0 )
			aBaseY += 300;
		if ( (RandomControl & 16) != 0 )
			aStrafe -= 300;
		if ( (RandomControl & 32) != 0 )
			aStrafe += 300;

		if ( FRand() < 0.05 )
			Fire();
		if ( FRand() < 0.05 )
			AltFire();

		if ( FRand() < 0.005 )
			NextWeapon();
	}

	if ( (bShowMenu && (myHud != None)) || CTVE_Hud(myHud).IsLetterBoxOn() )
	{
		if ( myHud != None && myHud.MainMenu != None )
			myHud.MainMenu.MenuTick( DeltaTime );
		// clear inputs
		bEdgeForward = false;
		bEdgeBack = false;
		bEdgeLeft = false;
		bEdgeRight = false;
		bWasForward = false;
		bWasBack = false;
		bWasLeft = false;
		bWasRight = false;
		aStrafe = 0;
		aTurn = 0;
		aForward = 0;
		aLookUp = 0;
		bTryingToMove = false;
		bChangedDirection = false;
		return;
	}
	else if ( bDelayedCommand )
	{
		bDelayedCommand = false;
		ConsoleCommand(DelayedCommand);
	}

	bOldWasForward = bWasForward;
	bOldWasBack = bWasBack;
	bOldWasLeft = bWasLeft;
	bOldWasRight = bWasRight;
	// Check for Dodge move
	// flag transitions

//	log( "Input: " $aBaseY $" - " $aStrafe $" - " $bWasForward $bWasBack $bWasLeft $bWasRight $" - " $bChangedDirection );

	// Smooth and amplify mouse movement
	SmoothTime = FMin(0.2, 3 * DeltaTime * Level.TimeDilation);
	FOVScale = DesiredFOV * 0.01111;
	MouseScale = MouseSensitivity * FOVScale;

	aMouseX *= MouseScale;
	aMouseY *= MouseScale;

//************************************************************************

	//log("X "$aMouseX$" Smooth "$SmoothMouseX$" Borrowed "$BorrowedMouseX$" zero time "$(Level.TimeSeconds - MouseZeroTime)$" vs "$MouseSmoothThreshold);
	AbsSmoothX = SmoothMouseX;
	AbsSmoothY = SmoothMouseY;
	MouseTime = (Level.TimeSeconds - MouseZeroTime)/Level.TimeDilation;
	if ( bMaxMouseSmoothing && (aMouseX == 0) && (MouseTime < MouseSmoothThreshold) )
	{
		SmoothMouseX = 0.5 * (MouseSmoothThreshold - MouseTime) * AbsSmoothX/MouseSmoothThreshold;
		BorrowedMouseX += SmoothMouseX;
	}
	else
	{
		if ( (SmoothMouseX == 0) || (aMouseX == 0)
				|| ((SmoothMouseX > 0) != (aMouseX > 0)) )
		{
			SmoothMouseX = aMouseX;
			BorrowedMouseX = 0;
		}
		else
		{
			SmoothMouseX = 0.5 * (SmoothMouseX + aMouseX - BorrowedMouseX);
			if ( (SmoothMouseX > 0) != (aMouseX > 0) )
			{
				if ( AMouseX > 0 )
					SmoothMouseX = 1;
				else
					SmoothMouseX = -1;
			}
			BorrowedMouseX = SmoothMouseX - aMouseX;
		}
		AbsSmoothX = SmoothMouseX;
	}
	if ( bMaxMouseSmoothing && (aMouseY == 0) && (MouseTime < MouseSmoothThreshold) )
	{
		SmoothMouseY = 0.5 * (MouseSmoothThreshold - MouseTime) * AbsSmoothY/MouseSmoothThreshold;
		BorrowedMouseY += SmoothMouseY;
	}
	else
	{
		if ( (SmoothMouseY == 0) || (aMouseY == 0)
				|| ((SmoothMouseY > 0) != (aMouseY > 0)) )
		{
			SmoothMouseY = aMouseY;
			BorrowedMouseY = 0;
		}
		else
		{
			SmoothMouseY = 0.5 * (SmoothMouseY + aMouseY - BorrowedMouseY);
			if ( (SmoothMouseY > 0) != (aMouseY > 0) )
			{
				if ( AMouseY > 0 )
					SmoothMouseY = 1;
				else
					SmoothMouseY = -1;
			}
			BorrowedMouseY = SmoothMouseY - aMouseY;
		}
		AbsSmoothY = SmoothMouseY;
	}
	if ( (aMouseX != 0) || (aMouseY != 0) )
		MouseZeroTime = Level.TimeSeconds;

	// adjust keyboard and joystick movements
	aLookUp *= FOVScale;
	aTurn   *= FOVScale;

	if( myHud == None || myHud.HudEvent( 10 ) == False )
	{

		// Remap raw x-axis movement.
		if( bStrafe!=0 )
		{
			// Strafe.
			aStrafe += aBaseX + SmoothMouseX;
			aBaseX   = 0;
		}
		else
		{
			// Forward.
			aTurn  += aBaseX * FOVScale + SmoothMouseX;
			aBaseX  = 0;
		}

		// Remap mouse y-axis movement.
		if( (bStrafe == 0) && (bAlwaysMouseLook || (bLook!=0)) )
		{
			// Look up/down.
			if ( bInvertMouse )
				aLookUp -= SmoothMouseY;
			else
				aLookUp += SmoothMouseY;
		}
		else
		{
			// Move forward/backward.
			aForward += SmoothMouseY;
		}

	}

	SmoothMouseX = AbsSmoothX;
	SmoothMouseY = AbsSmoothY;

	if ( bSnapLevel != 0 )
	{
		bCenterView = true;
		bKeyboardLook = false;
	}
	else if (aLookUp != 0)
	{
		bCenterView = false;
		bKeyboardLook = true;
	}
	else if ( bSnapToLevel && !bAlwaysMouseLook )
	{
		bCenterView = true;
		bKeyboardLook = false;
	}

	// Remap other y-axis movement.
	if ( bFreeLook != 0 )
	{
		bKeyboardLook = true;
		aLookUp += 0.5 * aBaseY * FOVScale;
	}
	else
		aForward += aBaseY;

	// Set input flags
	bEdgeForward = (bWasForward ^^ (aBaseY > 1.0));
	bEdgeBack = (bWasBack ^^ (aBaseY < -1.0));
	bEdgeLeft = (bWasLeft ^^ (aStrafe < -1.0));
	bEdgeRight = (bWasRight ^^ (aStrafe > 1.0));
	bWasForward = (aBaseY > 1.0);
	bWasBack = (aBaseY < -1.0);
	bWasLeft = (aStrafe < -1.0);
	bWasRight = (aStrafe > 1.0);

	bTryingToMove = ( bWasForward || bWasBack || bWasLeft || bWasRight );
	bChangedDirection = false;
	if ( bWasForward )
	{
		if ( bWasForward != bOldWasForward )
			bChangedDirection=true;
	}
	else if ( bWasBack )
	{
		if ( bOldWasForward || bWasBack != bOldWasBack )
			bChangedDirection=true;
	}
	else if ( bWasLeft )
	{
		if ( bOldWasForward || bOldWasBack || bWasLeft != bOldWasLeft )
			bChangedDirection=true;
	}
	else if ( bWasRight )
	{
		if ( bOldWasForward || bOldWasBack || bOldWasLeft || bWasRight != bOldWasRight )
			bChangedDirection=true;
	}
	else
		bChangedDirection = ( (bWasForward != bOldWasForward ) || (bWasBack != bOldWasBack ) || (bWasLeft != bOldWasLeft ) || (bWasRight != bOldWasRight ) );

	aBaseY = 0;
	// Handle walking.
	HandleWalking();
}

//============================================================================
event UpdateEyeHeight(float DeltaTime)
//============================================================================
{
	local float smooth, bound;

	// Player has moved already (physics have been processed) update his IK now so weapons have new position
	PrePivot = OriginalPrePivot + PivotOffset;
	PrePivot.Z += PivotZ;
	PrePivot.Z += FeetPivotZ;
	UpdatePlayerIK();

	// Update offsets in order to smooth step ups or downs, and camera focus
	// Scale all the offsets over time
//	if ( !IsInState('Dying') )
//	{
		HeightOffset -= (HeightOffset * FMin(1.0,DeltaTime*4.0));
		LocationOffset -= (LocationOffset * FMin(1.0,DeltaTime*4.0));
		PivotOffset.X -= (PivotOffset.X * FMin(1.0,DeltaTime*4.0));
		PivotOffset.Y -= (PivotOffset.Y * FMin(1.0,DeltaTime*4.0));
		PivotOffset.Z -= (PivotOffset.Z * FMin(1.0,DeltaTime*10.0));
//	}
	EyeHeight = ((CollisionHeight + HeightOffset) * 0.8) + FeetPivotZ;
	// Update PrePivot
	PrePivot = OriginalPrePivot + PivotOffset;
	PrePivot.Z += PivotZ;
	PrePivot.Z += FeetPivotZ;
/*
	log("******************");
	log("STATE: " $GetStateName() );
	log("JL: " $bJustLanded );
	log("Vel: " $Velocity );
	log("Old: " $OldLocation );
	log("New: " $Location );
	log("Physics: " $Physics );
	log("AnimSequence: " $AnimSequence );
	log("OriginalPrePivot: " $OriginalPrePivot );
	log("HeightOffset: " $HeightOffset );
	log("LocationOffset: " $LocationOffset );
	log("PivotOffset: " $PivotOffset );
	log("PivotZ: " $PivotZ );
*/
	bJustLanded = FALSE;

	// teleporters affect your FOV, so adjust it back down
	if ( FOVAngle != DesiredFOV )
	{
		if ( FOVAngle > DesiredFOV )
			FOVAngle = FOVAngle - FMax(7, 0.9 * DeltaTime * (FOVAngle - DesiredFOV));
		else
			FOVAngle = FOVAngle - FMin(-7, 0.9 * DeltaTime * (FOVAngle - DesiredFOV));
		if ( Abs(FOVAngle - DesiredFOV) <= 10 )
			FOVAngle = DesiredFOV;
	}

	// adjust FOV for weapon zooming
	if ( bZooming )
	{
		ZoomLevel += DeltaTime * 1.0;
		if (ZoomLevel > 0.9)
			ZoomLevel = 0.9;
		DesiredFOV = FClamp(90.0 - (ZoomLevel * 88.0), 1, 170);
	}
}

//============================================================================
function AddVelocity( vector NewVelocity)
//============================================================================
{
	local float VelSize;
	
	VelSize = VSize(NewVelocity);
//	log("NewVel: " $NewVelocity $" Size: " $VelSize );
	if ( VelSize > 50 && Physics != PHYS_Swimming )
	{
		SetPhysics(PHYS_Falling);
		Velocity += NewVelocity;
	}
}

//============================================================================
function bool WillPlayerMoveOrTakeDamage( int Damage, Actor instigatedBy, Vector hitlocation, Vector momentum, name damageType )
//============================================================================
{
	if ( CTVE_Hud(myHud).IsLetterBoxOn() )
		return false;

	if (Physics == PHYS_Walking)
		momentum.Z = FMax(momentum.Z, 0.4 * VSize(momentum));
	momentum = momentum/Mass * 50;
	return ( VSize(momentum) > 10.0 || Level.Game.ReduceDamage(Damage, DamageType, self, Pawn(instigatedBy)) > 0 );
}

//============================================================================
function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,	Vector momentum, name damageType)
//============================================================================
{
	local int actualDamage;
	local bool bAlreadyDead;

	if ( CTVE_Hud(myHud).IsLetterBoxOn() )
		return;

//	log("TakeDamage: " $damageType );
	bAlreadyDead = (Health <= 0);

//	log("******* TakeDamage ********");
//	log("   Instigator: " $instigatedBy );
//	log("   Damage: " $Damage );
//	log("	Type: " $damageType );
//	log("	Momentum: " $momentum );

	if (Physics == PHYS_Walking)
		momentum.Z = FMax(momentum.Z, 0.4 * VSize(momentum));
//	if ( instigatedBy == self )
//		momentum *= 0.6;
	momentum = momentum/Mass * 50;
	AddVelocity( momentum );

	actualDamage = Level.Game.ReduceDamage(Damage, DamageType, self, Pawn(instigatedBy));

	if (ReducedDamageType == 'All') //God mode
		actualDamage = 0;
	else if (Inventory != None) //then check if carrying armor
		actualDamage = Inventory.ReduceDamage(actualDamage, DamageType, HitLocation);
	else
		actualDamage = Damage;

	if( actualDamage <= 0 )
		return;

	bTakingDamage = true;

	Health -= actualDamage;

	if( Health <= 0 && InTrainingMap() )
	{
		Health = 1;
		Level.Player.myHud.HudEvent( 7000 ); // beam back to nearest training point
	}

	if (CarriedDecoration != None)
		DropDecoration();
	if ( HitLocation == vect(0,0,0) )
	{
		//FIXEM@ log("Zero hit loc instigated by"@Instigator@"with weapon"@Instigator.weapon); //FIXME remove
		HitLocation = Location;
	}
	if (Health > 0)
	{
		if (instigatedBy != None)
			damageAttitudeTo(Pawn(instigatedBy));
		PlayHit(actualDamage, hitLocation, damageType, Momentum );
	}
	else if ( !bAlreadyDead )
	{
//		log(self$" died");
		NextState = '';
		PlayDeathHit(actualDamage, hitLocation, damageType, Momentum );
		if ( actualDamage > mass )
			Health = -1 * actualDamage;
		Enemy = Pawn(instigatedBy);
		Died(instigatedBy, damageType, HitLocation);
	}
	else
	{
		//Warn(self$" took regular damage while already dead");
//		SpawnGibbedCarcass();
//		HidePlayer();
		Died(instigatedBy, damageType, HitLocation);
//		GotoState('Dying');
	}
	MakeNoise(1.0);

	bTakingDamage = false;
}

//============================================================================
function Died(Actor Killer, name damageType, vector HitLocation)
//============================================================================
{
	local pawn OtherPawn;
	local actor A;

	if ( bCheatconsole )
		log("PLAYER DIED: " $Killer $" - " $damageType );
	Enemy = Pawn(Killer);

	if ( bDeleteMe )
		return; //already destroyed

	if ( Weapon != None )	// E3 Kludge
		DoHolsterWeapon();

	Health = Min(0, Health);
	for ( OtherPawn=Level.PawnList; OtherPawn!=None; OtherPawn=OtherPawn.nextPawn )
		OtherPawn.Killed(Killer, self, damageType);
//	if ( !bCheatConsole && CarriedDecoration != None )
//		DropDecoration();
	level.game.Killed(Killer, self, damageType);
	//log(class$" dying");
	if( Event != '' )
		foreach AllActors( class 'Actor', A, Event )
			A.Trigger( Self, Pawn(Killer) );
//	if ( !bCheatConsole )
//		Level.Game.DiscardInventory(self);
	Velocity.Z *= 1.3;
	PlayDying(DamageType, HitLocation);
	if ( Level.Game.bGameEnded )
		return;
	if ( RemoteRole == ROLE_AutonomousProxy )
		ClientDying(DamageType, HitLocation);
	GotoState('Dying');
	StopZoom();
}

//============================================================================
function EncroachedBy( actor Other )
//============================================================================
{
//	log("WARNING: Player was encroached by " $Other );
}

//============================================================================
function bool Gibbed(name damageType)
//============================================================================
{
	if ( (damageType == 'decapitated') || (damageType == 'shot') )
		return false;
//	if ( (Health < -80) || ((Health < -40) && (FRand() < 0.6)) )
//		return true;
	return false;
}

//============================================================================
function PlayHit( float Damage, vector HitLocation, name damageType, vector Momentum )
//============================================================================
{
	local string Dir, BodyPart;
	local vector Pos;
	local float	 Force;

	if ( damageType == 'electricity' )
	{
		if ( !IsInState('PlayerZapped') )
			GotoState('PlayerZapped');
	}
	else
	{
		// Only play a head thrash if we're performing a certain action
		if ( Physics != PHYS_Falling &&
			(IsInState('PlayerActivate') || IsInState('PlayerClambering') || IsInState('PlayerClimbing') || IsInState('PlayerHanging') || IsInState('PlayerClimbDownLadder')) )
		{
			TalkRotator = RotRand(true);
			ConstrainRotation( 4000, 4000, 4000, TalkRotator );
			TalkTimer = Level.TimeSeconds + 0.1 + FRand() * 0.1;
		}
		else
		{
			// Determine where we're hit
			Pos = HitLocation - Location;
			Pos = Pos << Rotation;
		
			// Determine F,B,L,R
			if ( Pos.x > Abs(Pos.Y) )
				Dir = "F";
			else if ( Abs(Pos.x) > Abs(Pos.Y) )
				Dir = "B";
			else if ( Pos.y > 0.0 )
				Dir = "R";
			else
				Dir = "L";
		
			// Determine body part
			if ( Pos.Z < -CollisionHeight*0.4 )
				BodyPart = "Legs";
			else if ( Pos.Z < CollisionHeight*0.2 )
				BodyPart = "Gut";
			else if ( Pos.Z < CollisionHeight*0.7 )
				BodyPart = "Chest";
			else
				BodyPart = "Head";
		
			// Determine Momentum Transfer (if high, player falls over. Values are 1/2 of initial momentum passed by damage instigator)
			Force = VSize(Momentum);
			if ( Force > 175 && (FRand()<(Force/500)) && !bIsCrouching && (IsInState('PlayerWalking') || IsInState('PlayerBlown')) )
			{
				PlayGettingBlown( Dir );
				GotoState('PlayerBlown');
				SpecialStateEvent();
			}
			else
				PlayGettingHit( BodyPart, Dir );
		}
	}

//	log("HIT: " $Dir $" " $BodyPart $"       " $Force $"        " $Pos $"    " $Physics );
	PlayerTakeHitSound( Damage, damageType );
}

//---------------------------------
function PlayerTakeHitSound(float Damage, name damageType )
//---------------------------------
{
	if( /*bMuffledSounds &&*/ HeadRegion.Zone.bWaterZone )	// if using breather
		PlaySound( BubblesSounds[ Rand( ArrayCount(BubblesSounds) ) ], Slot_None, 1.0 );

	PlayTakeHitSound(Damage, damageType, 1.0 );	
}

//============================================================================
function PlayDodge(eDodgeDir DodgeMove)
//============================================================================
{
//	log("PlayDodge - PP 2262");
	PlayDuck();
}

//============================================================================
function bool AdjustHitLocation(out vector HitLocation, vector TraceDir, optional out vector TrueLocation, optional out float TrueCollisionHeight)
//============================================================================
{
	local float adjZ, maxZ;

	TrueLocation = Location;
	TrueCollisionHeight = CollisionHeight;
/* CTV
	TraceDir = Normal(TraceDir);
	HitLocation = HitLocation + 0.5 * CollisionRadius * TraceDir;
	if ( BaseEyeHeight == Default.BaseEyeHeight )
		return true;

	maxZ = Location.Z + EyeHeight + 0.25 * CollisionHeight;
	if ( HitLocation.Z > maxZ )
	{
		if ( TraceDir.Z >= 0 )
			return false;
		adjZ = (maxZ - HitLocation.Z)/TraceDir.Z;
		HitLocation.Z = maxZ;
		HitLocation.X = HitLocation.X + TraceDir.X * adjZ;
		HitLocation.Y = HitLocation.Y + TraceDir.Y * adjZ;
		if ( VSize(HitLocation - Location) > CollisionRadius )
			return false;
	}
*/
	return true;
}

//============================================================================
function Falling()
//============================================================================
{
	//SetPhysics(PHYS_Falling); //Note - physics changes type to PHYS_Falling by default
	//log(class$" Falling");
//	log("Falling - PP 2352");
	bIsCrouching=false;
	bIsCrawling=false;
	DuckStage=DST_Standing;
	PlayInAir();

	PlayFoleySound( FS_MaleBreath, 0.1 + FRand()*0.2 );
}

//============================================================================
function TakeFallingDamage()
//============================================================================
{
	local float Damage, HeightFell;

	if ( ReducedDamageType == 'All' )
		return;

	HeightFell = FallHeight - Location.Z;
	if ( Physics == PHYS_Swimming && HeightFell < 1500 )
		Damage = 0;
	else if ( Physics != PHYS_Swimming && HeightFell > 800 )
		Damage = 1000;
	else if ( Velocity.Z < -850.0 )
		Damage = Abs(Velocity.Z+850)*0.17;

//	log("TakeFallDamage - Velocity: " $Velocity $"   Distance: " $HeightFell $"  Damage: " $Damage );

	if ( Damage > 0 )
	{
		TakeDamage( Damage, None, Location, vect(0,0,0), 'Fell' );
		ShakeView(0.175 - 0.00007 * Velocity.Z, -0.85 * Velocity.Z, -0.002 * Velocity.Z);
	}
}

//============================================================================
function Landed(vector HitNormal)
//============================================================================
{
	//Note - physics changes type to PHYS_Walking by default for landed pawns
//	log("Landed - PP 2359 - Physics: " $Physics $"  State:" $GetStateName() );
	if ( bUpdating )
		return;
	
	PlayLanded(Velocity.Z);
	LandBob = FMin(50, 0.055 * Velocity.Z);
	TakeFallingDamage();
	bJustLanded = true;
}

//============================================================================
function string GetCameraDescription( ECameraType Cam )
//============================================================================
{
	if ( Cam == CAM_None )
		return "Default 3rd Person Camera";
	if ( Cam == CAM_Point )
		return "Fixed Point Camera";
	if ( Cam == CAM_First )
		return "1st Person Camera";
	if ( Cam == CAM_Third )
		return "Defined 3rd Person Camera";
	if ( Cam == CAM_Rail )
		return "Rail Camera";

	return "Unrecognized Camera";
}

//============================================================================
function CalcBehindView(out vector CameraLocation, out rotator CameraRotation, float Dist)
//============================================================================
{
	local vector View,HitLocation,HitNormal;
	local float ViewDist;

	CameraRotation = ViewRotation;
	View = vect(1,0,0) >> CameraRotation;
	if( Camera.Trace( HitLocation, HitNormal, CameraLocation - (Dist + 30) * vector(CameraRotation), CameraLocation, false ) != None )
		ViewDist = FMin( (CameraLocation - HitLocation) Dot View, Dist );
	else
		ViewDist = Dist;
	CameraLocation -= (ViewDist - 30) * View;
}

//============================================================================
event PlayerCalcView(out actor ViewActor, out vector CameraLocation, out rotator CameraRotation )
//============================================================================
{
	local ECameraType Cam, OldCam;
	local float DistanceToFocus;
	local Pawn PTarget;
	local Inventory Inv;

	if ( ViewTarget != None )
	{
		ViewActor = ViewTarget;
		CameraLocation = ViewTarget.Location + (vect(0,0,1)*(ViewTarget.CollisionHeight*0.8));
		CameraRotation = ViewTarget.Rotation;
		PTarget = Pawn(ViewTarget);
		if ( PTarget != None )
		{
			if ( Level.NetMode == NM_Client )
			{
				if ( PTarget.bIsPlayer )
					PTarget.ViewRotation = TargetViewRotation;
				PTarget.EyeHeight = TargetEyeHeight;
				if ( PTarget.Weapon != None )
					PTarget.Weapon.PlayerViewOffset = TargetWeaponViewOffset;
			}
			if ( PTarget.bIsPlayer )
				CameraRotation = PTarget.ViewRotation;
			if ( !bBehindView )
				CameraLocation.Z += PTarget.EyeHeight;
		}
	
		DistanceToFocus = 140; // E3 Kludge
		if ( ViewTarget == self && FloorShadow != None )
			DistanceToFocus = 80;

		if ( bBehindView )
			CalcBehindView(CameraLocation, CameraRotation, DistanceToFocus);
	}
	else
	{
		// Toggle "look around" mode
		bLookAround = false;
		if ( bLookKey != 0 && IsInState('PlayerWalking') && Physics == PHYS_Walking && (bLookAround || !bForceFirstPerson) &&
			(GetAnimGroup(AnimSequence) == 'Waiting' || GetAnimGroup(AnimSequence) == 'Turning' || GetAnimGroup(AnimSequence) == 'Wobbling') )
			bLookAround = true;
		else
			bLookAround = false;

		ViewActor = Self;
		DistanceToFocus = Camera.CameraAI( self, CameraLocation, CameraRotation, false/*(OldCamInfo!=CamInfo)*/ );
		DistanceToFocus *= (Default.CollisionRadius/CollisionRadius);
	
		// Depending upon the distance to focus, we switch to translucent or first person
		if ( bLookAround && DistanceToFocus < 5 )
		{
			// First Person
			bBehindView = FALSE;
		}
		else
		{
			// Third Person?
			if ( !bForceFirstPerson )
				bBehindView = TRUE;
			else
				bBehindView = FALSE;
	
			if ( bBehindView && DistanceToFocus < 40.0 )
			{
				Style = STY_Blended; //Translucent; CTV_BLEND
				ScaleGlow = fmax( 0.1, DistanceToFocus / 40.0 ); //(DistanceToFocus-10) / 30;
				// Loop through inventory adjusting any that are visible
				for( Inv=Inventory; Inv!=None; Inv=Inv.Inventory )
					if ( !Inv.bHidden )
					{
						Inv.Style = STY_Blended;
						if ( CanChangeWeapon(true) || (Inv.ScaleGlow > ScaleGlow) )
							Inv.ScaleGlow = ScaleGlow;
					}
			}
			else
			{
				Style = STY_Normal;
				ScaleGlow = 1.0;
				// Loop through inventory adjusting any that are visible
				if ( CanChangeWeapon(true) )
				{
					for( Inv=Inventory; Inv!=None; Inv=Inv.Inventory )
						if ( !Inv.bHidden )
						{
							Inv.Style = STY_Normal;
							Inv.ScaleGlow = 1.0;
						}
				}
			}
		}
	}

	OldCameraLocation = CameraLocation;
	OldCameraRotation = CameraRotation;
	if ( Camera != None )
	{
		Camera.SetLocation( CameraLocation );
		Camera.SetRotation( CameraRotation );
	}

	// update CameraRegion
	GetRegion( OldCameraLocation, CameraRegion );

//	log("BBHV: " $bBehindView $" BFFP: " $bForceFirstPerson );

//=============================================================
}

//=============================================================
function ViewFlash(float DeltaTime)
//=============================================================
{
	local vector goalFog;
	local float goalscale, delta;
//	local PointRegion CameraRegion;	// michel - took these out and made CameraRegion a var for UnderWaterSound()
//	GetRegion( OldCameraLocation, CameraRegion );

	goalScale = 1 + DesiredFlashScale + ConstantGlowScale + CameraRegion.Zone.ViewFlash.X;
	goalFog = DesiredFlashFog + ConstantGlowFog + CameraRegion.Zone.ViewFog;

	FlashScale.X = goalScale;
	FlashFog = goalFog;

	// If not fading
	if ( myHud != None && CTVE_Hud(myHud).IsScreenFadedUp() )
	{
		DesiredFlashScale -= DesiredFlashScale * 2 * DeltaTime;
		DesiredFlashFog -= DesiredFlashFog * 2 * DeltaTime;
	}
	else
		FlashFog *= 1.0-goalScale;

	if ( FlashScale.X > 0.981 )
		FlashScale.X = 1;
	FlashScale = FlashScale.X * vect(1,1,1);

	if ( FlashFog.X < 0.019 )
		FlashFog.X = 0;
	if ( FlashFog.Y < 0.019 )
		FlashFog.Y = 0;
	if ( FlashFog.Z < 0.019 )
		FlashFog.Z = 0;

/*
	bNoFlash=false;

	if ( bNoFlash )
	{
		InstantFlash = 0;
		InstantFog = vect(0,0,0);
	}

	GetRegion( OldCameraLocation, CameraRegion );

	delta = FMin(0.1, DeltaTime);
	goalScale = 1 + DesiredFlashScale + ConstantGlowScale + CameraRegion.Zone.ViewFlash.X;
	goalFog = DesiredFlashFog + ConstantGlowFog + CameraRegion.Zone.ViewFog;



	FlashScale.X += (goalScale - FlashScale.X + InstantFlash) * 100 * delta;
	FlashFog += (goalFog - FlashFog + InstantFog) * 100 * delta;
	InstantFlash = 0;
	InstantFog = vect(0,0,0);

	DesiredFlashScale -= DesiredFlashScale * 2 * delta;
	DesiredFlashFog -= DesiredFlashFog * 2 * delta;

	if ( FlashScale.X > 0.981 )
		FlashScale.X = 1;
	FlashScale = FlashScale.X * vect(1,1,1);

	if ( FlashFog.X < 0.019 )
		FlashFog.X = 0;
	if ( FlashFog.Y < 0.019 )
		FlashFog.Y = 0;
	if ( FlashFog.Z < 0.019 )
		FlashFog.Z = 0;
*/
//	log("Flash: " $FlashScale $" - " $FlashFog );
}

//============================================================================
function UpdateRotation(float DeltaTime, float maxPitch)
//============================================================================
{
	local rotator	newRotation;
	local float		newPitch, PitchDiff, AnimBob, PitchLimit, NewReturnRate;
	local int		MaxPitchDown, MaxPitchUp, YawDiff;

	OldViewRotation = ViewRotation;
	newRotation = Rotation;

	//********** Y A W ************

	if ( IsInState('PlayerWalking') || IsInState('PlayerSwimming') || IsInState('CheatFlying') /*|| IsInState('PlayerZapped')*/ )
	{
		newRotation.Yaw += 32.0 * DeltaTime * aTurn;
		if ( bTryingToMove )
		{
			// Snap to view rotation if trying to move
			newRotation.Yaw += LocalViewRotation.Yaw;
			LocalViewRotation.Yaw = 0;
		}
		else
		{
			// Reduce local rotation?
			NewReturnRate = fmax( Abs(aForward), fmax( Abs(aStrafe), Abs(aTurn)*0.5 ) ) * 0.002;
			LocalViewReturnRate = fmin( 5.f, fmax( LocalViewReturnRate, NewReturnRate ) );
			LocalViewRotation.Yaw *= (1.0 - fmin( 1.0, LocalViewReturnRate * DeltaTime ) );
			if ( Abs(LocalViewRotation.Yaw) < 8 )
				LocalViewRotation.Yaw = 0;
		}
		ViewRotation.Yaw = newRotation.Yaw + LocalViewRotation.Yaw;
	}
	else
	{
		ViewRotation.Yaw += 20.0 * DeltaTime * aTurn;

		if ( IsInState('PlayerClambering') || IsInState('PlayerClimbDownLadder') || IsInState('PlayerClimbing') || IsInState('PlayerHanging') || IsInState('PlayerActivate') )
		{
			// Confine free view yaw
			YawDiff = newRotation.Yaw - ViewRotation.Yaw;
			while ( YawDiff < -32768 ) YawDiff += 65536;
			while ( YawDiff > 32767 ) YawDiff -= 65536;
			if ( YawDiff < -12000 ) ViewRotation.Yaw = (newRotation.Yaw+12000);
			if ( YawDiff > 12000 ) ViewRotation.Yaw = (newRotation.Yaw-12000);
		}
		else if ( IsInState('PlayerBlown') )
		{
			// Bring camera to neutral pitch
			PitchDiff = 2000 - ViewRotation.Pitch;
			while ( PitchDiff < -32768 ) PitchDiff += 65536;
			while ( PitchDiff > 32767 ) PitchDiff -= 65536;
			PitchDiff /= (4.0-FMin( 3.0, DeltaTime*20.0 ));
			ViewRotation.Pitch = (ViewRotation.Pitch + PitchDiff)&65535;
			return;
		}

		// Set the local rotation offset
		LocalViewReturnRate = 0;
		LocalViewRotation = ViewRotation - newRotation;
		ConstrainRotation( 0, -1, 0, LocalViewRotation );
	}

	//********** P I T C H ************

	// Calculate the new view pitch
	ViewRotation.Pitch += 32.0 * DeltaTime * aLookUp;
	ViewRotation.Pitch = ViewRotation.Pitch & 65535;
	// Gary - confined the pitch a little more than Unreal. (previously 18000, 49152)
	newPitch = (ViewRotation.Pitch + 32768) & 65535;
	if ( GetAnimGroup(AnimSequence) == 'Swimming' || GetAnimGroup(AnimSequence) == 'Treading' )
	{
		MaxPitchUp = 19500 + 32768;
		MaxPitchDown = -15500 + 32768;
		// Give the anim a little bob when in BreastStroke
		if ( AnimSequence == 'SwimF' /*IsInState('PlayerSwimming')*/ )
		{
			AnimBob = AnimFrame+0.8;
			if (AnimBob > 1.0 ) AnimBob -= 1.0;
			newPitch = (newPitch + ((AnimBob-0.5)*200))&65535;
		}
	}
	else if ( IsInState('PlayerClimbing') || IsInState('PlayerHanging') )
	{
		MaxPitchUp = 15000 + 32768;
		MaxPitchDown = -11500 + 32768;
	}
	else if ( IsInState('Frozen') || IsInState('Dying') || LocalViewRotation.Yaw != 0 )
	{
		MaxPitchUp = 13000 + 32768;
		MaxPitchDown = -9500 + 32768;
	}
	else
	{
		MaxPitchUp = 18500 + 32768;
		MaxPitchDown = -16500 + 32768;
	}

	// Constrain the pitch
	if (newPitch < MaxPitchDown)
		newPitch = MaxPitchDown;
	else if (newPitch > MaxPitchUp)
		newPitch = MaxPitchUp;

	// Set the adjusted view pitch
	ViewRotation.Pitch = (newPitch - 32768) & 65535;
/*
	// KLUDGE: Adjust between treading underwater and on surface (until we get proper anim)
	if ( PushToCrawlTimer > 0.0 )
	{
		PushToCrawlTimer = FMax( 0.0, PushToCrawlTimer - DeltaTime);
		PitchAdjust = PushToCrawlTimer * (10000/0.2);
		if ( GetAnimGroup(AnimSequence) == 'Waiting' )
			PitchAdjust = 10000 - PitchAdjust;
	}
*/
	// Adjust player's pitch smoothly to newpitch
	if ( !IsInState('Dying') )
	{
		if ( !IsInState('PlayerSwimming') )
			newPitch = 32768;
		else
		{
			if ( GetAnimGroup(AnimSequence) == 'Treading' && bOnWaterSurface )
				newPitch = 32768;
//			else
//				newPitch -= PitchAdjust;
		}
		PitchDiff = newPitch - ((Rotation.Pitch + 32768)&65535);
		PitchDiff /= (4.0-FMin( 3.0, DeltaTime*20.0 ));
		PitchLimit = 50000 * DeltaTime;
		if ( PitchDiff < -PitchLimit ) PitchDiff = -PitchLimit;
		if ( PitchDiff > PitchLimit ) PitchDiff = PitchLimit;
		newRotation.Pitch = Rotation.Pitch + PitchDiff;
	}
	else
		newRotation = InterpolateRotation( Rotation, DesiredRotation, DeltaTime*2.0 );

	setRotation(newRotation);
}

//============================================================================
event FootZoneChange(ZoneInfo newFootZone)
//============================================================================
{
	local actor HitActor;
	local vector HitNormal, HitLocation;
	local float splashSize;
	local actor splash;
	
	if ( Level.NetMode == NM_Client )
		return;

	// check for adding bubbles
	if ( Level.bHighDetailMode && newFootZone.bWaterZone && newFootZone.DamageType != 'Lava' && (Role==ROLE_Authority) )
		bubbles = Spawn( class'CTVE_Bubbles', self, , Location - CollisionHeight * vect(0,0,1),  );	

	if ( Level.TimeSeconds - SplashTime > 0.25 )
	{
		SplashTime = Level.TimeSeconds;
		if ( FootRegion.Zone.bWaterZone )
		{
			if ( !newFootZone.bWaterZone && (Role==ROLE_Authority) )
			{
				if ( FootRegion.Zone.ExitSound != None )
					PlaySound(FootRegion.Zone.ExitSound, SLOT_Interact, 1);
				if ( FootRegion.Zone.ExitActor != None )
					Spawn(FootRegion.Zone.ExitActor,,,Location - CollisionHeight * vect(0,0,1));
			}
		}
		else if ( newFootZone.bWaterZone && (Role==ROLE_Authority) )
		{
			splashSize = FClamp(0.000025 * Mass * (300 - 0.5 * FMax(-500, Velocity.Z)), 1.0, 4.0 );
		
			// get splash in for big jump - we need to check at some point how much water we are jumping into
			


			if ( newFootZone.EntrySound != None )
			{
				HitActor = Trace(HitLocation, HitNormal,
						Location - (CollisionHeight + 40) * vect(0,0,0.8), Location - CollisionHeight * vect(0,0,0.8), false);
				if ( HitActor == None )
					PlaySound(newFootZone.EntrySound, SLOT_Misc, 2 * splashSize);
				else
					PlaySound(WaterStep, SLOT_Misc, 1.5 + 0.5 * splashSize);
			}
			if( newFootZone.EntryActor != None )
			{
				splash = Spawn(newFootZone.EntryActor,,,Location - CollisionHeight * vect(0,0,1));
				if ( splash != None )
					splash.DrawScale = splashSize;
			}
			//log("Feet entering water");
		}
	}
	
	if (FootRegion.Zone.bPainZone)
	{
		if ( !newFootZone.bPainZone && !HeadRegion.Zone.bWaterZone )
			PainTime = -1.0;
	}
	else if (newFootZone.bPainZone)
		PainTime = 0.01;	

}
	
//============================================================================
event HeadZoneChange(ZoneInfo newHeadZone)
//============================================================================
{
//	log("Head Zone Change: " $Level.TimeSeconds );
	if ( Level.NetMode == NM_Client )
		return;
	if (HeadRegion.Zone.bWaterZone)
	{
		if (!newHeadZone.bWaterZone)
		{
			if ( bIsPlayer && (PainTime > 0) && (PainTime < 8) )
				Gasp();
			if ( Inventory != None )
				Inventory.ReduceDamage(0, 'Breathe', Location); //inform inventory of zone change
			bDrowning = false;
			if ( !FootRegion.Zone.bPainZone )
				PainTime = -1.0;
		}
	}
	else
	{
		if (newHeadZone.bWaterZone)
		{
			if ( !FootRegion.Zone.bPainZone )
				PainTime = UnderWaterTime;
			if ( Inventory != None )
				Inventory.ReduceDamage(0, 'Drowned', Location); //inform inventory of zone change
			//log("Can't breathe");
		}
	}
}

//============================================================================
event ChestZoneChange(ZoneInfo NewZone)
//============================================================================
{
	local bool bWasFalling;

	if (NewZone.bWaterZone && Physics != PHYS_Swimming)
	{
		bWasFalling = (Physics == PHYS_Falling);
		setPhysics(PHYS_Swimming);
		GotoState('PlayerSwimming');
		if ( bWasFalling )
			TakeFallingDamage();
	}
}

// Player scan for actors, occurs every tick.
//============================================================================
function ScanForActors( optional float SightRadius )
//============================================================================
{
}

//============================================================================
event C3DAnimEnd( name AnimGroup )
//============================================================================
{
	C3DTweenOutAnim( AnimGroup, 0.1 );
}

//============================================================================
function PlayerMove( float DeltaTime );
//============================================================================


//============================================================================
function PostBeginPlay()
//============================================================================
{
	GetRegion( OldCameraLocation, CameraRegion );	// this updates each tick but gets accessed before the tick starts
	
	Super.PostBeginPlay();

//	log( "Player got PostBeginPlay ************************************* " $RestoreWeaponSlot );
//	RestoreWeaponAfterLevelLoad();
}

//============================================================================
function RestoreWeaponAfterLevelLoad()
//============================================================================
{
	local inventory inv;

	if( RestoreWeaponSlot != -1 )
	{
		inv = Level.Player.Inventory;
		while( inv != None )
		{
			if( Weapon(inv) != None && Weapon(inv).InventoryGroup == RestoreWeaponSlot )
			{
				Level.Player.PendingWeapon = Weapon( inv );
				Level.Player.ChangedWeapon();
				break;
			}
			inv = inv.Inventory;
		}
	}

	RestoreWeaponSlot = -1;	// make sure it is cleared
}

//============================================================================
function bool SafeResizeActor( float NewRadius, float NewHeight, bool bAlignToFloor, bool bAdjustToFit, optional bool bAlignToTop )
//============================================================================
{
	local float  HeightDiff;
	local bool	 bSuccess;
	local bool	 bForceAlign;
	local vector LastLocation;

	if ( Newradius == CollisionRadius && NewHeight == CollisionHeight )
		return true;

//	log("SafeResize: From:" $CollisionHeight $" To:" $NewHeight $" Within:" $GetStatename() );

	HeightDiff = NewHeight - CollisionHeight;
	LastLocation = Location;

	if ( PivotZ != 0 && !bAlignToFloor )
	{
		log("WARNING: Changing Player size out of sync with pivot offset");
		bForceAlign = true;
	}

	bSuccess = ResizeActor( NewRadius, NewHeight, bAlignToFloor, bAdjustToFit, bAlignToTop );

	if ( bSuccess )
	{
		if ( bAlignToFloor || bForceAlign )
			PivotZ -= HeightDiff;
		else
			PivotOffset -= (Location - LastLocation);
		HeightOffset -= HeightDiff;
		LocationOffset -= (Location - LastLocation);
		EyeHeight = (CollisionHeight + HeightOffset) * 0.8;
	}

	return bSuccess;
}

//============================================================================
function float GetRotAdjust( rotator Rot )
//============================================================================
{
	local float RotAdjust;

	RotAdjust = (Rot.Yaw&16383)/16384;
	if ( RotAdjust > 0.5 )
		RotAdjust = 1.0-RotAdjust;
	RotAdjust = 0.5 - Rotadjust;
	return (sqrt(CollisionRadius*CollisionRadius*2)*Cos(RotAdjust*1.57)) - CollisionRadius;
}

//============================================================================
function AdjustPrePivot( rotator Rot, optional float xd, optional float zd )
//============================================================================
{
	local vector X,Y,Z;
	local float RotAdjust,XA,YA;

	if ( xd != 0 )
	{
		GetAxes(Rot,X,Y,Z);
		RotAdjust = GetRotAdjust( Rot );
		if ( xd < 0 )
			RotAdjust = -RotAdjust;
		Rotadjust += xd;
		XA = xd * X.X;
		YA = xd * X.Y;
		OriginalPrePivot.X += XA;
		OriginalPrePivot.Y += YA;
		PivotOffset.X -= XA;
		PivotOffset.Y -= YA;
	}

	OriginalPrePivot.Z += zd;
	PivotOffset.Z -= zd;

//	log("Adjust: xd:" $xd $" zd:" $zd $" Rot:" $Rot $" State:" $GetStateName() );
}

//============================================================================
function PlayerTick( float DeltaTime )
//============================================================================
{
	local bool bNewUsingBatleth;
	
//	local actor A;
//	foreach RadiusVisiblePathNodes( None, A, 1000 )
//		log("Here's one: " $A );

//	ScriptDebug( true );

	// First time here, run this code. Using bEdSnap just for the hell of it
	if ( !bEdSnap )
	{
//		Level.UnHideFlag = 256;
		bEdSnap = true;
		if ( bCheatConsole )
		{
			BroadCastMessage( "Build Version: " $Level.BuildVersion );
			if( PlayerStart == None )
				BroadCastMessage( "FAILED TO FIND PLAYER START" );
			else
				BroadCastMessage( "LOADED PLAYERSTART: " $ PlayerStart.Tag );
		}
	}

	if ( IsInState('Frozen') )
		return;

	// Turn off fast forwarding?
//	log("HUD: " $myHud $"  LB: " $CTVE_Hud(myHud).IsLetterBoxOn() );

	if ( myHud != None && !CTVE_Hud(myHud).IsLetterBoxOn() )
		if ( FastForward(false) )
			CameraFlag = 0;

	// update the actor list
//	ScanForActors(SightRadius);

	// apply poison
	if( bPoisoned )
	{
		PoisonDelay -= DeltaTime;
		if( PoisonDelay < 0 )
		{
			PoisonDelay = PoisonPainInterval;
			TakeDamage( 1.0, self, Location, Vect(0,0,0), 'poison' );
		}
	}	

	// clear this hack
	bJustLoaded = false; // used to block fire events on first tick from loaded save games

	// Adjust IsConspicuous
	if ( IsConspicuous > 0 )
		IsConspicuous = fmax(0,IsConspicuous-DeltaTime);
	if ( bFire != 0 || bAltFire != 0 || Weapon != None )
		IsConspicuous = FClamp( IsConspicuous+0.5, 0.0, 1.0 );

	// Shake and flash
	ViewShake(deltaTime);
	ViewFlash(deltaTime);

	// Global adjustment of mouse look params
	aLookup  *= 0.24;
	aTurn    *= 0.24;

//	log("AS:" $AnimSequence $"  AG:" $GetAnimGroup(AnimSequence) $"  AF:" $AnimFrame );

	// update underwater ambience
	if( UnderWaterSounds() )
	{
		SoundVolume = 90;
		AmbientSound = Underwater; // some under water ambience
	}
	else
		AmbientSound = None;

	// play some bubbles if we are underwater
	if( UnderWaterSounds() && FRand() < 0.05 && VSize( Velocity ) > 2 )
		PlaySound( BubblesSounds[ Rand( ArrayCount(BubblesSounds) ) ], Slot_None, 0.3 );

	// Flag whether we're holding the batleth (special case weapon)
	bNewUsingBatleth = ( Weapon != None && Weapon.ItemName == "BAT'LETH" );
	if ( bUsingBatleth != bNewUsingBatleth )
	{
		bUsingBatleth = bNewUsingBatleth;
		if ( GetAnimGroup(AnimSequence) == 'Waiting' && IsInState('PlayerWalking') && DuckStage == DST_Standing )
			PlayWaitingX(0.1);
	}
//	log("ITEM: " $Weapon.ItemName );
	bUsingJemLance = ( Weapon != None && Weapon.ItemName == "SHOCK BLADE" );

	// Process Melee combat
	if ( MeleeTimer > 0.0 )
		ProcessMeleeAttack( DeltaTime );

	// Update wall impact tracking float
	SlideSpeed += ((GroundSpeed-SlideSpeed)*FMin(1.0,DeltaTime*6.0));

	// Update Game Play Time
	if( Health > 0 && CTVE_Hud(myHud) != None && CTVE_Hud(myHud).bLetterBox == false )
	if( OpsPhase == 0 ) // ops time doesn't count against the player
		GamePlayedTime += deltaTime;
}

//============================================================================
//============================================================================
//============================================================================
//============= C O L L E C T I V E    S T A T E    C O D E  =================
//============================================================================
//============================================================================
//============================================================================

//============================================================================
state Frozen
//============================================================================
{
	function bool CanHoldWeapon() { return false; }

	exec function Fire( optional float F )
	{
		if( myHud != None )	myHud.HudEvent( 2 );	// hud always gets events
	}

	exec function AltFire( optional float F )
	{
		if( myHud != None )	myHud.HudEvent( 3 );	// hud always gets events
	}

	event PlayerTick( float DeltaTime )
	{
		Global.PlayerTick( DeltaTime );

		// Global adjustment of mouse look params
		aLookup  *= 0.4;
		aTurn    *= 0.4;
		ViewShake(DeltaTime);
		ViewFlash(DeltaTime);

		if ( !CTVE_Hud( Level.Player.myHud ).bLetterBox )
			UpdateRotation( DeltaTime, 1 );
	}
}

//============================================================================
state PlayerActivate
//============================================================================
{
	ignores Bump, FeignDeath;

	exec function Fire( optional float F )
	{
		if( myHud != None )	myHud.HudEvent( 0 );	// hud always gets events
	}

	exec function AltFire( optional float F )
	{
		if( myHud != None )	myHud.HudEvent( 1 );	// hud always gets events
	}

	function PlayTapSound()
	{
		if ( ActivateCaller != None && ActivateCaller.IsA('CTVE_PlayerActivate') )
			CTVE_PlayerActivate(ActivateCaller).PlayTapSound();
	}

	function PlayActivateSound()
	{
		PlayTapSound();
		Success();
	}

	function Timer()
	{
		Success();
	}

	function Success()
	{
		// Tell of success?
		if ( ActivateCaller != None )
		{
			ActivateCaller.BeginEvent();
			ActivateCaller = None;
		}
		GotoState('PlayerWalking');
	}

	event PlayerTick( float DeltaTime )
	{
		Global.PlayerTick(DeltaTime);
		if ( !IsinState('PlayerActivate') )
			return;

		if ( bUpdatePosition )
			ClientUpdatePosition();

		PlayerMove(DeltaTime);
	}

	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,	Vector momentum, name damageType)
	{
		if ( WillPlayerMoveOrTakeDamage( Damage, instigatedBy, hitlocation, momentum, damageType ) )
		{
			Global.TakeDamage( Damage, instigatedBy, hitlocation, momentum, damageType );
			if ( Physics == PHYS_Falling && IsInState('PlayerActivate') )
				GotoState('PlayerWalking');
		}
	}

	function C3DAnimEnd( name AnimGroup )
	{
		C3DTweenOutAnim( AnimGroup, 0.1 );
		Success();
	}

	function AnimEnd()
	{
		local float Duration;
		local vector LocalPos;

		if ( bTakingDamage )
			return;

//		log("AnimEnd: " $AnimSequence $" " $GetAnimGroup(AnimSequence) $" - " $ActivateAnimation );

		if ( GetAnimGroup(AnimSequence) == 'Waiting' || GetAnimGroup(AnimSequence) == 'Turning' )
		{
			if ( ActivateAnimation != '' )
			{
				if ( DuckStage == DST_Ducking )
					C3DPlayAnim( 'UpperTorso', ActivateAnimation, true, 1.0, 0.1, 'Bip01_Spine', false, false, true );
				else
					PlayAnim( ActivateAnimation, , 0.1 );
			}
			else if ( ActivateCaller != None )
			{
				LocalPos = ActivateLocation - Location;
				LocalPos = LocalPos << Rotation;
				SetPlayerLimbIK( 0, LocalPos, 0.7 );
				SetTimer( 0.7, false );
			}
			else
				Success();
		}
		else
			Success();
	}

	function PlayerMove( float DeltaTime )
	{
		SetRotation( InterpolateRotation( Rotation, ActivateRotation, FMin(1.0,DeltaTime*6.0) ) );
		UpdateRotation(DeltaTime, 2);
	}

	function BeginState()
	{
		Velocity = vect(0,0,0);
		Acceleration = vect(0,0,0);
	}

	function EndState()
	{
		// Fix up ducking that we may have overridden
		if ( DuckStage == DST_Standing && bIsCrouching )
		{
			DuckStage = DST_StandToDuck;
			PlayDuck();
			DuckStage = DST_Ducking;
		}
		else if ( DuckStage != DST_Standing && !bIsCrouching )
		{
			DuckStage = DST_DuckToStand;
			PlayDuck();
			DuckStage = DST_Standing;
		}
		// Tell of failure?
		if ( ActivateCaller != None )
		{
			ActivateCaller.EndEvent();
			ActivateCaller = None;
		}
		SetTimer(0,false);
	}
}

//============================================================================
state PlayerZapped
//============================================================================
{
	ignores Bump, FeignDeath;

	exec function Fire( optional float F )
	{
		if( myHud != None )	myHud.HudEvent( 0 );	// hud always gets events
	}

	exec function AltFire( optional float F )
	{
		if( myHud != None )	myHud.HudEvent( 1 );	// hud always gets events
	}

	event PlayerTick( float DeltaTime )
	{
		Global.PlayerTick(DeltaTime);
		if ( !IsinState('PlayerZapped') )
			return;

		if ( bUpdatePosition )
			ClientUpdatePosition();

		PlayerMove(DeltaTime);
	}

	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,	Vector momentum, name damageType)
	{
		if ( damageType == 'electricity' )
			DodgeClickTimer = 0.4;
		Global.TakeDamage( Damage, instigatedBy, hitlocation, momentum, damageType );
	}

	function Landed (vector HitNormal)
	{
		Global.Landed( HitNormal );
	}

	function AnimEnd()
	{
		if ( DodgeClickTimer <= 0.0 )
		{
			if ( DodgeClickTimer <= -1 || Physics != PHYS_Walking )
			{
				PlayWaiting();
				GotoState('PlayerWalking');
			}
			else
			{
				DodgeClickTimer = -1;
				PlayZapRecovery();
			}
		}
		else
			PlayZapped();
	}

	function PlayerMove( float DeltaTime )
	{
		UpdateRotation(DeltaTime, 2);

		Acceleration = vect(0,0,0);
		if ( DodgeClickTimer > 0.0 )
		{
			DodgeClickTimer -= DeltaTime;
			if ( DodgeClickTimer <= 0.0 )
				AnimEnd();
		}
	}

	function BeginState()
	{
		if ( Physics != PHYS_Swimming )
			SetPhysics(PHYS_Falling);
		DodgeClickTimer = 0.4;
		AnimEnd();
	}

	function EndState()
	{
		DodgeClickTimer = DodgeClickTime;
//		SafeResizeActor( Default.CollisionRadius, StandCollisionHeight, true, true );
	}
}

//============================================================================
state PlayerBlown
//============================================================================
{
	ignores Bump, FeignDeath;

	exec function Fire( optional float F )
	{
		if( myHud != None )	myHud.HudEvent( 0 );	// hud always gets events
	}

	exec function AltFire( optional float F )
	{
		if( myHud != None )	myHud.HudEvent( 1 );	// hud always gets events
	}

	event PlayerTick( float DeltaTime )
	{
		Global.PlayerTick(DeltaTime);
		if ( !IsinState('PlayerBlown') )
			return;

		if ( bUpdatePosition )
			ClientUpdatePosition();

		PlayerMove(DeltaTime);
	}

	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,	Vector momentum, name damageType)
	{
		if ( damageType == 'fell' || ( DodgeClickTimer == 0 && CollisionHeight == StandCollisionHeight && AnimFrame > 0.8 ) )
			Global.TakeDamage( Damage, instigatedBy, hitlocation, momentum, damageType );
	}

	function Landed (vector HitNormal)
	{
		TakeFallingDamage();
		PlayFoleySound( FS_BodyFall, 0.3 );
		if ( Health <= 0 )
			return;
		bJustLanded = true;
		Velocity = vect(0,0,0);
		Acceleration = vect(0,0,0);
		SafeResizeActor( Default.CollisionRadius, CrawlCollisionHeight, true, false );
	}
/*
	function ChestZoneChange(ZoneInfo NewZone)
	{
		local PointRegion R;
		local vector Head;

		if ( Physics == PHYS_Falling )
		{
			Head = Location;
			Head.Z += StandCollisionHeight;
			GetRegion( Head, R );
			if ( R.Zone.bWaterZone || CollisionHeight != CrawlCollisionHeight )
				Global.ChestZoneChange(NewZone);
		}
	}
*/
	function ZoneChange( ZoneInfo NewZone )
	{
	}

	function AnimEnd()
	{
		if ( DodgeClickTimer == 0 )
			GotoState('PlayerWalking');
		else
			DodgeClickTimer = -1;
	}

	function PlayerMove( float DeltaTime )
	{
		UpdateRotation(DeltaTime, 2);

		if ( DodgeClickTimer == -1 && Physics != PHYS_Falling )
		{
			Velocity = vect(0,0,0);
			Acceleration = vect(0,0,0);
			DodgeClickTimer = 0.3;
			SafeResizeActor( Default.CollisionRadius, CrawlCollisionHeight, true, false );
		}
		
		if ( DodgeClickTimer > 0 )
		{
			DodgeClickTimer -= DeltaTime;
			if ( DodgeClickTimer < 0 )
			{
				DodgeClickTimer = 0;
				PlayGetUp();
			}
		}
		else if ( DodgeClickTimer == 0 && AnimFrame > 0.4 && CollisionHeight != StandCollisionHeight )
			SafeResizeActor( Default.CollisionRadius, StandCollisionHeight, true, true );
	}

	function SpecialStateEvent()
	{
		Velocity.Z = 300.0;
		DodgeClickTimer = -2;
	}

	function BeginState()
	{
		AutoHolster();
		KillWeaponIK();
	}

	function EndState()
	{
		DodgeClickTimer = DodgeClickTime;
		SafeResizeActor( Default.CollisionRadius, StandCollisionHeight, true, true );

		AutoUnHolster();
	}
}

//============================================================================
state PlayerClambering
//============================================================================
{
	ignores Bump, FeignDeath;

	function bool CanHoldWeapon() { return false; }

	exec function Fire( optional float F )
	{
		if( myHud != None )	myHud.HudEvent( 2 );	// hud always gets events
	}

	exec function AltFire( optional float F )
	{
		if( myHud != None )	myHud.HudEvent( 3 );	// hud always gets events
	}

	event PlayerTick( float DeltaTime )
	{
		Global.PlayerTick(DeltaTime);
		if ( !IsinState('PlayerClambering') )
			return;

		if ( bUpdatePosition )
			ClientUpdatePosition();

		PlayerMove(DeltaTime);
	}

	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,	Vector momentum, name damageType)
	{
		if ( WillPlayerMoveOrTakeDamage( Damage, instigatedBy, hitlocation, momentum, damageType ) )
		{
			Global.TakeDamage( Damage, instigatedBy, hitlocation, momentum, damageType );
			if ( Physics == PHYS_Falling && IsInState('PlayerClambering') )
				GotoState('PlayerWalking');
		}
	}

	function bool ChangePhysics( EPhysics NewPhysics )
	{
		SetPhysics(NewPhysics);
		GotoState('PlayerWalking');
		return true;
	}

	function Landed (vector HitNormal)
	{
		DodgeClickTimer = 0;
		
//		log("Landed: " $bIsCrouching );

		if ( bIsCrouching )
			PlayDuck();
		else if ( AnimSequence == 'LedgeU' )
			TweenAnim('IdleReady1', 0.15);
		else
			TweenAnim('IdleReady1', 0.1);
//			PlayWaiting();
		FootStep();
//		PlayFoleySound( FS_FootStepStop, 0.5 );
	}

	function ZoneChange( ZoneInfo NewZone )
	{
	}

	function AnimEnd()
	{
		if ( bTakingDamage )
			return;

//		if ( AnimFrame == 0.0 )
//		{
			if ( GetAnimGroup(AnimSequence) == 'Clambering' )
				PlayClambering();
			else
			{
				SetPhysics(PHYS_Walking);
				GotoState('PlayerWalking');
			}
//		}
	}

	function PlayerMove( float DeltaTime )
	{
		UpdateRotation(DeltaTime, 2);
/*
		if ( DodgeClickTimer > 0.0 )
		{
			DodgeClickTimer += DeltaTime;
			if ( DodgeClickTimer > 0.15 )
			{
				SetPhysics(PHYS_Walking);
				GotoState('PlayerWalking');
			}
		}
*/
	}

	function BeginState()
	{
		local vector NewLocation;
		local float OldCollisionHeight;

		DodgeClickTimer = 0;
		if ( TweenToClambering(0.1) /*&& HolsteredWeapon == None*/ )
		{
			AutoHolster();
			KillWeaponIK();
		}
		if ( HeadRoom < StandCollisionHeight )
		{
			bIsCrouching = true;
			DuckStage = DST_Ducking;
			OldCollisionHeight = CollisionHeight;
			SafeResizeActor( Default.CollisionRadius, DuckCollisionHeight, true, false );
			if ( CollisionHeightOverride == 0 )
				CollisionHeightOverride = OldCollisionHeight;
			ForceDuckLocation = Location;
		}
		else if ( CollisionHeight != StandCollisionHeight )
			SafeResizeActor( Default.CollisionRadius, StandCollisionHeight, true, false );

		AdjustPrePivot( Rotation, HangingAdjust.Y, 0 ); //ClamberAdjust );
	}

	function EndState()
	{
		DodgeClickTimer = DodgeClickTime;
		AutoUnHolster();

		AdjustPrePivot( Rotation, -HangingAdjust.Y, 0 ); //-ClamberAdjust );
	}
}

//============================================================================
state PlayerClimbing
//============================================================================
{
	ignores Bump,FeignDeath;

	function bool CanHoldWeapon() { return false; }

	exec function Fire( optional float F )
	{
		if( myHud != None )	myHud.HudEvent( 2 );	// hud always gets events
	}

	exec function AltFire( optional float F )
	{
		if( myHud != None )	myHud.HudEvent( 3 );	// hud always gets events
	}

	event PlayerTick( float DeltaTime )
	{
		Global.PlayerTick(DeltaTime);
		if ( !IsinState('PlayerClimbing') )
			return;

		if ( bUpdatePosition )
			ClientUpdatePosition();

		PlayerMove(DeltaTime);
	}

	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,	Vector momentum, name damageType)
	{
		if ( WillPlayerMoveOrTakeDamage( Damage, instigatedBy, hitlocation, momentum, damageType ) )
		{
			Global.TakeDamage( Damage, instigatedBy, hitlocation, momentum, damageType );
			if ( Physics == PHYS_Falling && IsInState('PlayerClimbing') )
				LetGo();
		}
	}

	function bool ChangePhysics( EPhysics NewPhysics )
	{
		if ( NewPhysics == PHYS_Clambering )
		{
			SetPhysics(NewPhysics);
			GotoState('PlayerClambering');
		}
		else
			LetGo();
		return true;
	}

	function Landed (vector HitNormal)
	{
		GotoState('PlayerWalking');
	}

	function ZoneChange( ZoneInfo NewZone )
	{
	}

	function AnimEnd()
	{
		if ( bTakingDamage )
			return;

		PlayClimbing( Velocity.Z );
	}

	function LetGo()
	{
		local vector X,Y,Z;

		GetAxes(Rotation,X,Y,Z);
		Velocity = -100.0*X;
		if ( bWasLeft )
			Velocity += -100.0*Y;
		else if ( bWasRight )
			Velocity += +100.0*Y;
		SetPhysics(PHYS_Falling);
		Falling();
		GotoState('PlayerWalking');
	}

	function PlayerMove( float DeltaTime )
	{
		local vector X,Y,Z;

		// Update rotation.
		UpdateRotation(DeltaTime, 2);

		if ( bPressedJump || bWasLeft || bWasRight )
		{
			LetGo();
		}
		else
		{
			GetAxes(Rotation,X,Y,Z);
			Acceleration = aForward*Z*0.02;
			Acceleration.X = 0.0;
			Acceleration.Y = 0.0;
			PlayClimbing( Acceleration.Z );
		}
	}

	function BeginState()
	{
		local vector NewLocation;

		TweenToClimbing(0.1);
		if ( true ) //HolsteredWeapon == None )
		{
			AutoHolster();
			KillWeaponIK();
		}

		AdjustPrePivot( Rotation, LadderAdjust.Y );
	}

	function EndState()
	{
		if ( Physics != PHYS_Clambering )
			AutoUnHolster();

		AdjustPrePivot( Rotation, -LadderAdjust.Y );
	}
}

//============================================================================
state PlayerHanging
//============================================================================
{
	ignores Bump, FeignDeath, Landed;

	function bool CanHoldWeapon() { return false; }

	exec function Fire( optional float F )
	{
		if( myHud != None )	myHud.HudEvent( 2 );	// hud always gets events
	}

	exec function AltFire( optional float F )
	{
		if( myHud != None )	myHud.HudEvent( 3 );	// hud always gets events
	}

	event PlayerTick( float DeltaTime )
	{
		Global.PlayerTick(DeltaTime);
		if ( !IsinState('PlayerHanging') )
			return;

		if ( bUpdatePosition )
			ClientUpdatePosition();

		PlayerMove(DeltaTime);
	}

	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,	Vector momentum, name damageType)
	{
		if ( WillPlayerMoveOrTakeDamage( Damage, instigatedBy, hitlocation, momentum, damageType ) )
		{
			Global.TakeDamage( Damage, instigatedBy, hitlocation, momentum, damageType );
			if ( Physics == PHYS_Falling && IsInState('PlayerHanging') )
				LetGo();
		}
	}

	function bool ChangePhysics( EPhysics NewPhysics )
	{
		if ( NewPhysics == PHYS_Clambering )
		{
			SetPhysics(NewPhysics);
			GotoState('PlayerClambering');
		}
		else
			LetGo();
		return true;
	}

	function Falling()
	{
		SetPhysics(PHYS_Falling);
		Global.Falling();
		GotoState('PlayerWalking');
	}

	function ZoneChange( ZoneInfo NewZone )
	{
	}

	function AnimEnd()
	{
	}

	function LetGo()
	{
		local vector X,Y,Z;

		Velocity = vect(0,0,0);
		GetAxes(Rotation,X,Y,Z);
		Velocity = -100.0*X;
//		Acceleration = -150.0*X;
		SetPhysics(PHYS_Falling);
//		Global.Falling();
		GotoState('PlayerWalking');
	}

	function PlayerMove( float DeltaTime )
	{
		local vector X,Y,Z;
		local float Lateral;

		// Update rotation.
		UpdateRotation(DeltaTime, 2);

		DodgeClickTimer += DeltaTime;

		if ( bPressedJump || bWasBack )
		{
			LetGo();
		}
		else if ( bWasForward && DodgeClickTimer > 0.5 && (LedgeDepth > CollisionRadius*0.7) && HeadRoom >= (DuckCollisionHeight+2.0) )
		{
			SetPhysics(PHYS_Clambering);
			GotoState('PlayerClambering');
		}
		else
		{
			GetAxes(Rotation,X,Y,Z);
			Acceleration = aStrafe*Y*0.008;
			Acceleration.Z = 0.0;

			Lateral = (Velocity dot Y);
			if ( Abs(Lateral)<10 )
				Lateral=0;
			PlayHanging( Lateral/*aStrafe*/ );
		}
	}

	function BeginState()
	{
		TweenToHanging(0.05);
		DodgeClickTimer = 0.0;

		AdjustPrePivot( Rotation, HangingAdjust.Y, HangingAdjust.Z );

		AutoHolster();
		KillWeaponIK();
	}

	function EndState()
	{
		DodgeClickTimer = DodgeClickTime;

		AdjustPrePivot( Rotation, -HangingAdjust.Y, -HangingAdjust.Z );

		if ( Physics != PHYS_Clambering )
			AutoUnHolster();
	}
}

//============================================================================
state PlayerClimbDownLadder
//============================================================================
{
	ignores Bump, FeignDeath;

	function bool CanHoldWeapon() { return false; }

	exec function Fire( optional float F )
	{
		if( myHud != None )	myHud.HudEvent( 2 );	// hud always gets events
	}

	exec function AltFire( optional float F )
	{
		if( myHud != None )	myHud.HudEvent( 3 );	// hud always gets events
	}

	event PlayerTick( float DeltaTime )
	{
		Global.PlayerTick(DeltaTime);
		if ( !IsinState('PlayerClimbDownLadder') )
			return;

		if ( bUpdatePosition )
			ClientUpdatePosition();

		PlayerMove(DeltaTime);
	}

	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,	Vector momentum, name damageType)
	{
		if ( WillPlayerMoveOrTakeDamage( Damage, instigatedBy, hitlocation, momentum, damageType ) )
		{
			Global.TakeDamage( Damage, instigatedBy, hitlocation, momentum, damageType );
			if ( Physics == PHYS_Falling && IsInState('PlayerClimbDownLadder') )
				GotoState('PlayerWalking');
		}
	}

	function Falling()
	{
		SetPhysics(PHYS_Falling);
		Global.Falling();
		GotoState('PlayerWalking');
	}

	function ZoneChange( ZoneInfo NewZone )
	{
	}

	function AnimEnd()
	{
		local vector NewLocation;

		if ( bTakingDamage )
			return;

		switch(SpecialMoveStage)
		{
			case 0:
//				log("********* Tween to ledgeu");
				SafeResizeActor( Default.CollisionRadius, DuckCollisionHeight, true, false );
				TweenAnim('ledgeu',0.1);
				TweenAnimFrame = ClamberProne;		// The first frame of prone to the floor
				break;
			case 1:
//				log("********* Play ledgeu");
				PlayAnim('ledgeu');
				AnimFrame = ClamberProne;
				bAnimReversed = true;
				break;
			default:
//				log("********* Start climbing: " $Location $" " $LadderLocation );
				PivotOffset -= (LadderLocation-Location);
				LocationOffset -= (LadderLocation-Location);
				SetLocation( LadderLocation );
				SetRotation( rotator(-LedgeNormal) );
				SafeResizeActor( Default.CollisionRadius, Default.CollisionHeight, true, false );
				bIsCrouching = false;
				DuckStage = DST_Standing;
				SetPhysics( PHYS_Climbing );
				GotoState('PlayerClimbing');
		}
		SpecialMoveStage++;
	}

	function PlayerMove( float DeltaTime )
	{
		local vector NewLocation;

		SetRotation( InterpolateRotation( Rotation, rotator(-LedgeNormal), FMin(1.0,DeltaTime*6.0) ) );
		UpdateRotation(DeltaTime, 2);

		switch(SpecialMoveStage)
		{
			case 2:
				NewLocation = LadderLocation - LedgeNormal*(LadderOutDist*FMax(0,AnimFrame-ClamberDown)/(ClamberProne-ClamberDown));
				NewLocation.Z = Location.Z;
				if ( !Move( NewLocation - Location ) )
					Falling();
				else if ( AnimFrame < ClamberDown )		// The first frame to start moving down
				{
					NewLocation = LadderLocation;
					NewLocation.Z += LadderDownDist;
					PivotOffset -= (NewLocation-Location);
					LocationOffset -= (NewLocation-Location);
					SetLocation( NewLocation );
					SpecialMoveStage++;
//					log("********* Start descending: " $Location $" " $NewLocation );
				}
				break;
			case 3:
				NewLocation = LadderLocation;
				NewLocation.Z += (LadderDownDist*FMax(0,AnimFrame-ClamberStop)/(ClamberDown-ClamberStop));
				if ( !Move( NewLocation - Location ) )
					Falling();
				else if ( AnimFrame < ClamberStop )		// The first frame to stop moving down
					AnimEnd();
				break;
		}
	}

	function BeginState()
	{
		local vector MoveDelta;

		AutoHolster();
		KillWeaponIK();

//		log("*************** START LADDER ******************: " $LadderLocation );
		SetPhysics(PHYS_None);
		// Move to starting position (instant with latent offset adjustment)
		MoveDelta = (LadderLocation-Location);
		MoveDelta.Z = 0;
		PivotOffset -= MoveDelta;
		LocationOffset -= MoveDelta;
		SetLocation( Location + MoveDelta );
		// Force into duck animation
		DuckStage = DST_DUCKING;
		PlayDuck();
		bIsCrouching=true;
		// Set LadderLocation to the final intended destination
		LadderLocation += (LedgeNormal * LadderOutDist);
		LadderLocation.Z -= LadderDownDist;
		SpecialMoveStage=0;

		AdjustPrePivot( rotator(-LedgeNormal), LadderAdjust.Y );
	}

	function EndState()
	{
		if ( Physics == PHYS_Falling )
		{
			AutoUnHolster();
		}

		AdjustPrePivot( rotator(-LedgeNormal), -LadderAdjust.Y );
	}
}

//============================================================================
state PlayerWalking
//============================================================================
{
//CTV224 ignores SeePlayer, HearNoise, Bump;
ignores Bump;

	//--------------------------------------
	function HitWall( vector HitNormal, actor Wall )
	//--------------------------------------
	{
		local float Angle, ImpactSpeed;

		Angle = HitNormal.X;
		ImpactSpeed = HitNormal.Y;
//		SlideSpeed = ((HitNormal.Z+SlideSpeed)*0.5);

		if ( Angle < -0.8 )
		{
			if ( Wall.IsA('Decoration') && Decoration(Wall).bPushable )
			{

			}
			else
			{
				if ( SpeechTime < Level.TimeSeconds )
				{
					if ( ImpactSpeed > (300+Rand(100)) )
						PlayFoleySound( FS_MaleExertion, 0.2 );
					if ( ImpactSpeed > 200 )
						PlayFoleySound( FS_HandImpact, 0.4 );
					SpeechTime = Level.TimeSeconds + 0.5;
				}
				ImpactLocation = Location;
				if ( VSize2D(Wall.Velocity) < 10.0f )
					SlideSpeed = 0; //FMin( SlideSpeed, GroundSpeed * 0.3 );
			}
		}

//		log(Physics $" AN:" $Angle $" SS:" $SlideSpeed $" IS:" $ImpactSpeed $" IL:" $ImpactLocation );
	}

	//--------------------------------------
	function bool TestForClimbDownLadder()
	//--------------------------------------
	{
		local texture	T;
		local actor		HitActor;
		local CTVE_LadderTop L;
		local float		RotAdjust;
		local vector	Start, End, Extents, HitLocation, HitNormal;

		// Only try this if the player is pressing the crouch button
		if ( bDuck == 0 )
			return false;
		// Search the touching actors for a "LadderTop" actor
		foreach TouchingActors( class'CTVE_LadderTop', L )
			break;
//		log(L);
		if ( L == None )
			return false;
		// Check the validity of the ladder
		End = L.Location + vect(0,0,-50);
		HitActor = L.Trace( HitLocation, HitNormal, End,, false );		// Trace line straight down to find floor
		if( HitActor != Level )
			return false;
//		log("TFCDL: Found Floor");
		LedgeHeight = HitLocation.Z;
		End = HitLocation + vect(0,0,-2);
		Start = End + vector(L.Rotation) * 50;
//		HitActor = Trace( HitLocation, HitNormal, End, Start, false );	// DEBUG
//		log("Trace HitLocation: " $HitLocation );
		T = GetSurfaceTexture( Start, End );							// Check texture is a ladder
//		log(T);
		if ( T == None || T.TexTag == 0 )
			return false;
//		log("TFCDL: Good Texture");
		HitActor = Trace( HitLocation, HitNormal, End, Start, false );	// Trace line to find ladder normal
		if ( HitActor != Level )
			return false;
//		log("TFCDL: Good Ladder Normal");
		// Ladder seems OK, now make sure we can perform the move onto the ladder
		LedgeNormal = HitNormal;
		RotAdjust = GetRotAdjust( rotator(-LedgeNormal) );
//		log("ROTA: " $RotAdjust );
		LadderLocation = HitLocation + (LedgeNormal * RotAdjust);
		End = LadderLocation;
		End.Z = Location.Z;
		Extents.X = CollisionRadius;
		Extents.Y = CollisionRadius;
		Extents.Z = CollisionHeight;
		HitActor = Trace( HitLocation, HitNormal, End,, true, Extents ); // Move to ladder center (adjusted by rotation because of axis aligned bbox collision) 
		if ( HitActor != None )
			return false;
//		log("TFCDL: Moved to center OK");
		Start = End;
		End += (LedgeNormal * (CollisionRadius + 1));
		HitActor = Trace( HitLocation, HitNormal, End, Start, true, Extents ); // Move out to free-space
		if ( HitActor != None )
			return false;
//		log("TFCDL: Moved out to free-space OK");
		Start = End;
		End.Z -= CollisionHeight;
		HitActor = Trace( HitLocation, HitNormal, End, Start, true, Extents ); // Move down by collision height
		if ( HitActor != None )
			return false;
//		log("TFCDL: Moved down to climb position OK");
		// We've found a ladder top (and a clear path to mount it), so start the ladder move
		NextState = 'PlayerClimbDownLadder';
		GotoState('PlayerClimbDownLadder');
		return true;
	}

	//--------------------------------------
	function MeleeFire( bool Alt )
	//--------------------------------------
	{
		if ( PlayMeleeAttack( Alt ) )
			MeleeTimer = MeleeTimeTillRelax;
	}

	//--------------------------------------
	event PlayerTick( float DeltaTime )
	//--------------------------------------
	{
		Global.PlayerTick(DeltaTime);
		if ( !IsinState('PlayerWalking') )
			return;
		ScanForItemsToPickup();
		if ( !IsinState('PlayerWalking') )
			return;

		// Update "FallHeight" if falling and moving up
		if ( Physics == PHYS_Falling && Velocity.Z > 0 )
			FallHeight = Location.Z;

		// Check whether we're sneaking and have to holster / unholster weapon
		if ( bSneak == 1 )
		{
			if ( Weapon != None )
				AutoHolster();
		}
		else if ( HolsteredWeapon != None )
			AutoUnHolster();
//		bOldbSneak = (bSneak==1);

		if ( bUpdatePosition )
			ClientUpdatePosition();

		PlayerMove(DeltaTime);
	}

	//--------------------------------------
	function bool ChangePhysics( EPhysics NewPhysics )
	//--------------------------------------
	{
		if ( GetAnimGroup(AnimSequence) == 'TakeHit' )
//			|| ( Weapon != None && NewPhysics != PHYS_Clambering ) )
			return false;
		SetPhysics(NewPhysics);
		if ( Physics == PHYS_Clambering )
			GotoState('PlayerClambering');
		else if ( Physics == PHYS_Climbing )
			GotoState('PlayerClimbing');
		else if ( Physics == PHYS_Hanging )
			GotoState('PlayerHanging');
		return true;
	}

	//--------------------------------------
	function ZoneChange( ZoneInfo NewZone )
	//--------------------------------------
	{
	}

	//--------------------------------------
	function Landed(vector HitNormal)
	//--------------------------------------
	{
//		Log( "State PlayerWalking - Landed - PP 2815" );
		if ( CollisionHeight != Default.CollisionHeight )
			SafeResizeActor( Default.CollisionRadius, Default.CollisionHeight, true, false );
		Global.Landed(HitNormal);
		if (DodgeDir == DODGE_Active)
		{
			DodgeDir = DODGE_Done;
			DodgeClickTimer = 0.0;
			Velocity *= 0.1;
		}
		else
			DodgeDir = DODGE_None;
	}

	//--------------------------------------
	function Dodge(eDodgeDir DodgeMove)
	//--------------------------------------
	{
		local vector X,Y,Z;

//		log("State PlayerWalking - Dodge - PP 2831");

		if ( bIsCrouching || (Physics != PHYS_Walking) )
			return;

		GetAxes(Rotation,X,Y,Z);
		if (DodgeMove == DODGE_Forward)
			Velocity = 1.5*GroundSpeed*X + (Velocity Dot Y)*Y;
		else if (DodgeMove == DODGE_Back)
			Velocity = -1.5*GroundSpeed*X + (Velocity Dot Y)*Y;
		else if (DodgeMove == DODGE_Left)
			Velocity = 1.5*GroundSpeed*Y + (Velocity Dot X)*X;
		else if (DodgeMove == DODGE_Right)
			Velocity = -1.5*GroundSpeed*Y + (Velocity Dot X)*X;

		Velocity.Z = 160;
//		if ( Role == ROLE_Authority )
//			PlaySound(JumpSound, SLOT_Talk, 1.0, true, 800, 1.0 );
		PlayDodge(DodgeMove);
		DodgeDir = DODGE_Active;
		SetPhysics(PHYS_Falling);
	}

	// Handle Crouching and crouch walking
	//--------------------------------------
	function HandleCrouching(float DeltaTime)
	//--------------------------------------
	{
		local float NewHeight, NewRadius;
		local bool bReallyCrawling;

		// Check for duck key held down
		if ( bDuck == 0 )
			bDuckHeld = false;

		if ( bIsCrouching )
		{
			// If we are not playing duck animation yet, tween to it now
			if ( DuckStage == DST_Standing )
			{
				DuckStage = DST_StandToDuck;
				PlayDuck();
			}
			else if ( DuckStage == DST_Ducking && bIsCrawling )
			{
				DuckStage = DST_DuckToCrawl;
				PlayDuck();
			}
			else if ( DuckStage == DST_Crawling && !bIsCrawling )
			{
				DuckStage = DST_CrawlToDuck;
				PlayDuck();
			}
			else if ( DuckStage == DST_Crawling || DuckStage == DST_Ducking/*AnimFrame >= 0*/ ) // done tweening?
			{
				// Work out what collisionheight we should have
				if ( DuckStage == DST_Crawling )
				{
					NewHeight = CrawlCollisionHeight;
					NewRadius = CrawlCollisionRadius;
				}
				else
				{
					NewHeight = DuckCollisionHeight;
					NewRadius = Default.CollisionRadius;
				}
				// Change collision height ( done like this so we keep trying to fit if crawling )
				if ( CollisionHeight != NewHeight || CollisionRadius != NewRadius )
				{
					SafeResizeActor( NewRadius, NewHeight, true, false );
				}
				// Pressed again to stand? Or should auto-stand because we auto-ducked?
				ForceDuckLocation.Z = Location.Z;
				if  ( (bDuck != 0 && !bDuckHeld) ||
					( NewHeight == CollisionHeight &&
					  CollisionHeightOverride != 0.0 &&
					  CollisionHeightOverride != CollisionHeight &&
					  VSize(ForceDuckLocation-Location) > 20.0 ) )
				{
					if ( TestForClimbDownLadder() )
						return;
//					log("CH CHO NH VS" $CollisionHeight $CollisionHeightOverride $NewHeight $VSize(ForceDuckLocation-Location) );
//					log("FDL L" $ForceDuckLocation $"  " $Location );
					if ( DuckStage == DST_Ducking )
					{
						if ( SafeResizeActor( Default.CollisionRadius, Default.CollisionHeight, true, false ) )
						{
							bDuckHeld = true;
							DuckStage = DST_DuckToStand;
							PlayDuck();
						}
					}
					else if ( DuckStage == DST_Crawling )
					{
						if ( SafeResizeActor( Default.CollisionRadius, DuckCollisionHeight, true, false ) )
						{
							bDuckHeld = true;
							DuckStage = DST_CrawlToDuck;
							PlayDuck();
						}
					}
				}
			}
		}
		else
		{
			// Pressed to crouch?
			if ( bDuck != 0 && !bDuckHeld )
			{
				if ( TestForClimbDownLadder() )
					return;
				bIsCrouching = true;
				bDuckHeld=true;
				DuckStage = DST_StandToDuck;
//				log("CTVE_PlayerPawn 1481");
				PlayDuck();
			}
		}
	}

	//--------------------------------------
	function AnimEnd()
	//--------------------------------------
	{
		local name MyAnimGroup;

		if (Physics == PHYS_Walking)
		{
			MyAnimGroup = GetAnimGroup(AnimSequence);
			if (bIsCrouching)
			{
//				log("Duck Switching: " $DuckStage $" AF: " $AnimFrame $" AR: " $AnimRate );
				switch( DuckStage )
				{
					case DST_StandToDuck:
						if ( false ) //bIsCrawling || bDuckHeld ) // Turn this back on to allow crawling
						{
							bIsCrawling = true;
							DuckStage = DST_DuckToCrawl;
//							log("CTVE_PlayerPawn 1286");
							PlayDuck();
							return;
						}
						else
							DuckStage = DST_Ducking;
						break;
					case DST_DuckToCrawl:
						SafeResizeActor( Default.CollisionRadius, CrawlCollisionHeight, true, false );
						DuckStage = DST_Crawling;
						break;
					case DST_CrawlToDuck:
						bIsCrawling = false;
						if ( bDuckHeld && SafeResizeActor( Default.CollisionRadius, Default.CollisionHeight, true, false ) )
						{
							DuckStage = DST_DuckToStand;
//							log("CTVE_PlayerPawn 1299");
							PlayDuck();
							return;
						}
						else
							DuckStage = DST_Ducking;
						break;
					case DST_DuckToStand:
						CollisionHeightOverride = 0.0;
						bIsCrouching = false;
						bIsCrawling = false;
						bDuckHeld = true;
						DuckStage = DST_Standing;
						break;
					case DST_Ducking:
					case DST_Crawling:
					default:
						break;
				}
				if ( !bTryingToMove )
					PlayWaiting();
				else
					PlayCrawling();
			}
			else if ( !bTryingToMove )
				PlayWaiting();
			else if ( bIsWalking )
				PlayWalking();
			else
				PlayRunning();
		}
		else
		{
			PlayInAir();
		}
	}

	//--------------------------------------
	function ProcessMove(float DeltaTime, vector NewAccel, eDodgeDir DodgeMove, rotator DeltaRot)
	//--------------------------------------
	{
		local name MyAnimGroup;

		// Kludge
//		if ( ChestRegion.Zone.bWaterZone )
//			ChestZoneChange( ChestRegion.Zone );

//		log("State PlayerWalking - ProcessMove - PP 2858 - AR: " $AnimRate $" " $AnimSequence $" " $Velocity.Z $" " $Location.Z $" " $CollisionHeight $" " $Physics );

		Acceleration = NewAccel;
		bIsTurning = ( Abs(DeltaRot.Yaw/DeltaTime) > 2000 );

		// Dodge if needed. If succeeds it switches physics to PHYS_Falling
		if ( (DodgeMove == DODGE_Active) && (Physics == PHYS_Falling) )
			DodgeDir = DODGE_Active;
		else if ( (DodgeMove != DODGE_None) && (DodgeMove < DODGE_Active) )
			Dodge(DodgeMove);

		// Jump overrides everything else. If this succeeds Physics gets changed to PHYS_Falling.
		if ( bPressedJump )
			DoJump();

		MyAnimGroup = GetAnimGroup(AnimSequence);

		// If we're still walking and not dodging
		if ( (Physics == PHYS_Walking) && (MyAnimGroup != 'Dodge') && (MyAnimGroup != 'Melee') && (MyAnimGroup != 'TakeHit') && (AnimSequence != 'Jump') )
		{
			HandleCrouching(DeltaTime);
			// Check for breaking out to ladder climb down
			if ( !IsInState('PlayerWalking') )
				return;
			MyAnimGroup = GetAnimGroup(AnimSequence);

			if ( !bTryingToMove )
			{
				if ( bWobbling && (DuckStage == DST_Ducking || DuckStage == DST_Standing) )
					PlayWobbling( DeltaTime );
				else if ( ( MyAnimGroup != 'Waiting' || (bSneak==1 && AnimSequence!='SneakIdle') || (bSneak==0 && AnimSequence=='SneakIdle') || ( MeleeTimer > 0.0 && AnimSequence != 'MelIdle') ) &&
					      MyAnimGroup != 'Turning' && ( !bIsCrouching || DuckStage == DST_Crawling || DuckStage == DST_Ducking ) )
					PlayWaitingX(0.1);
			}
			else if ( bIsCrouching )
			{
				if ( ( bIsCrawling && MyAnimGroup != 'Crawling' && DuckStage == DST_Crawling ) || ( !bIsCrawling && MyAnimGroup != 'Ducking' && DuckStage == DST_Ducking ) || bChangedDirection )
				{
//					log("PP - 1841 - " $MyAnimGroup $bIsCrawling $bChangedDirection );
					PlayCrawling();
				}
			}
			else if ( MyAnimGroup == 'Waiting' || bChangedDirection ||
					( bIsWalking && ( (bSneak != 0 && MyAnimGroup != 'Sneaking') || (bSneak == 0 && bKneeDeepWater && MyAnimGroup != 'Wading') || (bSneak == 0 && !bKneeDeepWater && MyAnimGroup != 'Walking') )) ||
					(!bIsWalking && MyAnimGroup != 'Running') )
			{
				if ( bIsWalking )
					PlayWalking();
				else
					PlayRunning();
			}
		}
		else if ( Physics == PHYS_Falling && (MyAnimGroup != 'Dodge') && (MyAnimGroup != 'TakeHit') )
		{
			PlayInAir();
			if ( CollisionHeight != (StandCollisionHeight + ArmCollisionHeight) )
				SafeResizeActor( Default.CollisionRadius, (StandCollisionHeight + ArmCollisionHeight), true, false );
		}
	}

	//--------------------------------------
	function PlayerMove( float DeltaTime )
	//--------------------------------------
	{
		local vector X,Y,Z, NewAccel;
		local EDodgeDir OldDodge;
		local eDodgeDir DodgeMove;
		local rotator OldRotation;
		local float Speed2D;
		local bool	bSaveJump;
		local name AnimGroupName;

		GetAxes(Rotation,X,Y,Z);

		// Stop moving if meleeing or looking
		if ( GetAnimGroup(AnimSequence) == 'Melee' || bLookAround || AnimSequence == 'jump' ) //MeleeType != MT_None && MeleeType < MT_LocalLeftHand )
		{
			aForward = 0.0;
			aStrafe = 0.0;
//			aTurn = 0.0;
			DodgeClickTimer = DodgeClickTime;
			bPressedJump=false;
			bTryingToMove=false;
			bChangedDirection=false;
		}

		// Stop trying to move if hitting wall
		if ( SlideSpeed <= (GroundSpeed*0.3) && VSize2D(ImpactLocation-Location) < 0.01 )
			bTryingToMove = false;

		// Reset Player Activates as soon as the user moves
		if ( bTryingToMove )
			ActivateLocation = vect(0,0,0);

//		log("SS:" $SlideSpeed $" BTTM:" $bTryingToMove );

		aForward *= 0.4;
		aStrafe  *= 0.4;

		// Update acceleration.
		NewAccel = aForward*X + aStrafe*Y;
		NewAccel.Z = 0;
		// Check for Dodge move
		if ( DodgeDir == DODGE_Active )
			DodgeMove = DODGE_Active;
		else
			DodgeMove = DODGE_None;
		if (DodgeClickTime > 0.0)
		{
			if ( DodgeDir < DODGE_Active )
			{
				OldDodge = DodgeDir;
				DodgeDir = DODGE_None;
				if (bEdgeForward && bWasForward)
					DodgeDir = DODGE_Forward;
				if (bEdgeBack && bWasBack)
					DodgeDir = DODGE_Back;
				if (bEdgeLeft && bWasLeft)
					DodgeDir = DODGE_Right;
				if (bEdgeRight && bWasRight)
					DodgeDir = DODGE_Left;
				if ( DodgeDir == DODGE_None)
					DodgeDir = OldDodge;
				else if ( DodgeDir != OldDodge )
					DodgeClickTimer = DodgeClickTime + 0.5 * DeltaTime;
				else
					DodgeMove = DodgeDir;
			}

			if (DodgeDir == DODGE_Done)
			{
				DodgeClickTimer -= DeltaTime;
				if (DodgeClickTimer < -0.05) //-0.35
				{
					DodgeDir = DODGE_None;
					DodgeClickTimer = DodgeClickTime;
				}
			}
			else if ((DodgeDir != DODGE_None) && (DodgeDir != DODGE_Active))
			{
				DodgeClickTimer -= DeltaTime;
				if (DodgeClickTimer < 0)
				{
					DodgeDir = DODGE_None;
					DodgeClickTimer = DodgeClickTime;
				}
			}
		}

		AnimGroupName = GetAnimGroup(AnimSequence);

		// Update rotation.
		OldRotation = Rotation;
		UpdateRotation(DeltaTime, 1);

		if ( bPressedJump && (AnimGroupName == 'Dodge') )
		{
			bSaveJump = true;
			bPressedJump = false;
		}
		else
			bSaveJump = false;

		if ( Role < ROLE_Authority ) // then save this move and replicate it
			ReplicateMove(DeltaTime, NewAccel, DodgeMove, OldRotation - Rotation);
		else
			ProcessMove(DeltaTime, NewAccel, DodgeMove, OldRotation - Rotation);
		bPressedJump = bSaveJump;
	}

	function BeginState()
	{
		WalkBob = vect(0,0,0);
		PushToAutoDuckTimer = 0.0;
		DodgeDir = DODGE_None;
		if ( CollisionHeight >= StandCollisionHeight )
			bIsCrouching = false;
		bIsCrawling = false;
		bIsTurning = false;
		bPressedJump = false;
		bJustlanded = true;
		if (Physics != PHYS_Falling && Physics != PHYS_Walking)
			SetPhysics(PHYS_Walking);
		if ( !IsAnimating() )
			PlayWaiting();
		if ( /*Velocity.Z < 0.0 &&*/ ChestRegion.Zone.bWaterZone )
		{
			if ( CollisionHeight != StandCollisionHeight )
				SafeResizeActor( Default.CollisionRadius, StandCollisionHeight, true, false );
			ChestZoneChange( ChestRegion.Zone );
		}
	}

	function EndState()
	{
		WalkBob = vect(0,0,0);
		if ( NextState != 'PlayerActivate' && NextState != 'PlayerClimbDownLadder' )
		{
			if ( CollisionHeight != Default.CollisionHeight )
				SafeResizeActor( Default.CollisionRadius, Default.CollisionHeight, true, false );
			DuckStage=DST_Standing;
			bIsCrouching = false;
		}
		NextState = '';
	}
}


//============================================================================
state PlayerSwimming
//============================================================================
{
//CTV224 ignores SeePlayer, HearNoise, Bump;
ignores Bump;

	function MeleeFire( bool Alt )
	{
		PlayMeleeAttack( Alt );
	}

	event PlayerTick( float DeltaTime )
	{
		Global.PlayerTick(DeltaTime);
		if ( !IsinState('PlayerSwimming') )
			return;

		if ( bUpdatePosition )
			ClientUpdatePosition();

		PlayerMove(DeltaTime);
	}

	function bool ChangePhysics( EPhysics NewPhysics )
	{
		local float RotAdjustA, RotAdjustB, OldCollRadius;
		local vector OldLocation, NewLocation;

		if ( GetAnimGroup(AnimSequence) == 'TakeHit' )
//			|| ( Weapon != None && NewPhysics != PHYS_Clambering ) )
			return false;
		SetPhysics(NewPhysics);
		if ( Physics == PHYS_Clambering )
		{
			// Because the collision cylinder was probably wider than usual, we have to push closer to the surface
			OldCollRadius = CollisionRadius;
			RotAdjustA = GetRotAdjust( Rotation );
			SafeResizeActor( Default.CollisionRadius, Default.CollisionHeight, false, true );
			RotAdjustB = GetRotAdjust( Rotation );
			NewLocation = Location + ( vector(Rotation) * ((OldCollRadius-CollisionRadius)+(RotAdjustA-RotAdjustB)) );
			OldLocation = Location;
			Move( NewLocation - Location );
			PivotOffset -= (Location-OldLocation);
			LocationOffset -= (Location-OldLocation);
			GotoState('PlayerClambering');
		}
		else if ( Physics == PHYS_Climbing )
			GotoState('PlayerClimbing');
		else if ( Physics == PHYS_Hanging )
			GotoState('PlayerHanging');
		return true;
	}

	function Landed(vector HitNormal)
	{
		GotoState('PlayerWalking');
		AnimEnd();
	}

	function AnimEnd()
	{
		local vector X,Y,Z;
		local float FVel;
		local name MyAnimGroup;

//		log("PlayerSwimming: AnimEnd");

		GetAxes(Rotation, X,Y,Z);
		MyAnimGroup = GetAnimGroup(AnimSequence);
		FVel = VSize(Velocity); //(X Dot Acceleration); //VSize(Acceleration); //(X Dot Acceleration);

		// Idling
		if ( !bTryingToMove )
			PlayWaiting();
		// Swimming
		else if ( !bOnWaterSurface || (FVel >= 60.0 && MyAnimGroup == 'Swimming') || (FVel >= 70.0 && MyAnimGroup == 'Treading' && bWasForward) )
			PlaySwimming();
		// Treading
		else
			PlayTreading();
	}

	function ZoneChange( ZoneInfo NewZone )
	{
	}

	function ChestZoneChange( ZoneInfo NewZone )
	{
//		if (!NewZone.bWaterZone)
//			bOnWaterSurface = true;
	}

	function ProcessMove(float DeltaTime, vector NewAccel, eDodgeDir DodgeMove, rotator DeltaRot)
	{
		local rotator newRotation;
		local vector X,Y,Z;
		local float FVel;
		local name MyAnimGroup;

		// Kludge
//		if ( !ChestRegion.Zone.bWaterZone )
//			Landed(vect(0,0,1));

		MyAnimGroup = GetAnimGroup(AnimSequence);
		Acceleration = NewAccel;

		// Jump up out of water
		if ( bPressedJump && bOnWaterSurface && MyAnimGroup == 'Treading' )
		{
			SetPhysics(PHYS_Falling);
			Acceleration.Z = 0.0;
			Velocity.Z = 280;
			GotoState('PlayerWalking');
			AnimEnd();
			return;
		}

		GetAxes(Rotation,X,Y,Z);
		FVel = VSize(Velocity);

		if ( !bTryingToMove )
		{
			if ( ( bOnWaterSurface && AnimSequence != 'TreadWaterF' ) || ( !bOnWaterSurface && AnimSequence != 'SwimIdle' ) )
				PlayWaiting();
		}
		else if ( bOnWaterSurface && MyAnimGroup != 'Treading' && FVel < 40.0 )
			PlayTreading();
		else if ( MyAnimGroup != 'Swimming' && (!bOnWaterSurface || (bOnWaterSurface && FVel >= 40.0)) )
			PlaySwimming();
		else if ( bChangedDirection )
		{
			if ( MyAnimGroup == 'Swimming' )
				PlaySwimming();
			else
				PlayTreading();
		}
	}

	function PlayerMove(float DeltaTime)
	{
		local rotator oldRotation, AdjustRotation;
		local vector X,Y,Z, NewAccel, LastGoodLocation, HitLocation, HitNormal, End, Extents, NewChestLocation;
		local float Speed2D, OldHeight, NewHeight, MinHeight;
		local float OldCollRadius, OldCollHeight, NewCollRadius, NewCollHeight;
		local int AdjustedPitch;
		local bool Success;
		local actor HitActor;
		local PointRegion R;

		GetAxes(ViewRotation,X,Y,Z);

		if ( aForward > 0.0 )
			aForward *= 0.1;	// Moving forward without weapon
		else
			aForward *= 0.02;		// Moving backwards
		aStrafe  *= 0.02; //0.1;
		aUp		 *= 0.02; //0.1;

		NewAccel = aForward*X + aStrafe*Y + aUp*vect(0,0,1);

		// Update rotation.
		OldRotation = Rotation;
		UpdateRotation(DeltaTime, 2);

		// Adjust collision size depending on pitch
		if ( GetAnimGroup(AnimSequence) == 'Treading' && bOnWaterSurface )
			NewHeight = 1.0;
		else if ( GetAnimGroup(AnimSequence) == 'Waiting' )
			NewHeight = 0.8;
		else
		{
			AdjustedPitch = Rotation.Pitch;
			NewHeight = FMin( 16000.0, abs(AdjustedPitch) ) / 16000.0;
		}

		NewHeight = Sin(NewHeight*1.57);
		MinHeight = StandCollisionHeight * 0.3;
		OldHeight = (CollisionHeight - MinHeight) / (StandCollisionHeight - MinHeight);

		if ( abs(NewHeight - OldHeight) > 0.1 ||
			(NewHeight == 1.0 && OldHeight < 1.0) ||
			(NewHeight < 0.05 && OldHeight >= 0.05) )
		{
//			log("New: " $NewHeight $" - Old: " $OldHeight $" - Pitch" $AdjustedPitch );
			NewCollHeight = MinHeight + (StandCollisionHeight - MinHeight) * NewHeight;
//			if ( bOnWaterSurface || !ChestRegion.Zone.bWaterZone )
//				NewCollRadius = Default.CollisionRadius;
//			else
				NewCollRadius = CrawlCollisionRadius - ((CrawlCollisionRadius-/*30.0f*/Default.CollisionRadius) * NewHeight);
/*
			// Will the new location mean his chest is out of the water?
			if ( NewCollHeight > CollisionHeight )
			{
				NewChestLocation = Location;
				NewChestLocation.Z += ((NewCollHeight-CollisionHeight) + (NewCollHeight*ChestHeight));
				GetRegion( NewChestLocation, R );
				if ( !R.Zone.bWaterZone )
				{
					End = Location;
					End.Z -= (NewCollHeight - CollisionHeight);
					Extents.X = NewCollRadius;
					Extents.Y = NewCollRadius;
					Extents.Z = CollisionHeight;
					HitActor = Trace( HitLocation, HitNormal, End, Location, false, Extents );
				}
			}
			if ( (HitActor != None && HitNormal.Z < 0.65f) || !SafeResizeActor( NewCollRadius, NewCollHeight, false, true, false ) )
*/
			if ( !SafeResizeActor( NewCollRadius, NewCollHeight, false, true, false ) )
			{
				AdjustRotation = Rotation;
				AdjustRotation.Pitch = OldRotation.Pitch;
				SetRotation( AdjustRotation );
			}
		}

		if ( Role < ROLE_Authority ) // then save this move and replicate it
			ReplicateMove(DeltaTime, NewAccel, DODGE_None, OldRotation - Rotation);
		else
			ProcessMove(DeltaTime, NewAccel, DODGE_None, OldRotation - Rotation);

		bPressedJump = false;
	}

	function BeginState()
	{
//		PitchAdjust = 0;
		AnimEnd();
		bOnWaterSurface=true;
//		bProjectsShadows=false; // E3 demo kludge
	}

	function EndState()
	{
		SafeResizeActor( Default.CollisionRadius, Default.CollisionHeight, false, true );
//		bProjectsShadows=true; // E3 demo kludge
	}
}

//============================================================================
state CheatFlying
//============================================================================
{
	// note - added by michel to ignore chestZoneChange
	ignores SeePlayer, HearNoise, Bump, TakeDamage, ChestZoneChange;
}

//============================================================================
state Dying
//============================================================================
{
//CTV224 ignores SeePlayer, HearNoise, KilledBy, Bump, HitWall, HeadZoneChange, FootZoneChange, ZoneChange, SwitchWeapon, Falling, PainTimer;
ignores KilledBy, Bump, HitWall, HeadZoneChange, FootZoneChange, ZoneChange, SwitchWeapon, Falling, PainTimer;

	function PlayerCalcView(out actor ViewActor, out vector CameraLocation, out rotator CameraRotation )
	{
		Global.PlayerCalcView( ViewActor, CameraLocation, CameraRotation );
	}

	function AnimEnd()
	{
		PlayDying('',vect(0,0,0));
	}

	function ChestZoneChange(ZoneInfo NewZone)
	{
		if (NewZone.bWaterZone && Physics != PHYS_Swimming)
			setPhysics(PHYS_Swimming);
	}

	event PlayerTick( float DeltaTime )
	{
		Global.PlayerTick(DeltaTime);

		if ( !IsinState('Dying') )
			return;

		if ( bUpdatePosition )
			ClientUpdatePosition();

		PlayerMove(DeltaTime);

//		PivotOffset.Z = -10;
//		FeetPivotZ = 0;
	}

	function bool ChangePhysics( EPhysics NewPhysics )
	{
		return false;
	}

	function bool CanHoldWeapon() { return false; }

	exec function Fire( optional float F )
	{
		if( myHud != None )
			myHud.HudEvent( 2 );	// hud always gets events

		if( myHud != None && myHud.BlockEvents() )
			return;

		if( Level.Player.bShowMenu )
			return;

		if ( !bFrozen )
			ServerReStartPlayer();	// WARNING: Hacked in to allow QUICK RESTART
	}

	exec function AltFire( optional float F )
	{
		if( myHud != None )
			myHud.HudEvent( 3 );	// hud always gets events

		if( myHud != None && myHud.BlockEvents() )
			return;

		if( Level.Player.bShowMenu )
			return;

		if ( bCheatconsole && !bFrozen )
			Lazarus();	// WARNING: Hacked in to allow QUICK RESTART
		else
			Fire(F);
	}

	function ServerMove
	(
		float TimeStamp,
		vector Accel,
		vector ClientLoc,
		bool NewbRun,
		bool NewbDuck,
		bool NewbJumpStatus,
		bool bFired,
		bool bAltFired,
		bool bForceFire,
		bool bForceAltFire,
		eDodgeDir DodgeMove,
		byte ClientRoll,
		int View,
		optional byte OldTimeDelta,
		optional int OldAccel
	)
	{
		Global.ServerMove(
					TimeStamp,
					Accel,
					ClientLoc,
					false,
					false,
					false,
					false,
					false,
					false,
					false,
					DodgeMove,
					ClientRoll,
					View);
	}

	function PlayerMove(float DeltaTime)
	{
		if ( !bFrozen && bPressedJump )
			Fire(0);
		ChestZoneChange(ChestRegion.Zone);
		UpdateRotation( DeltaTime, 1 );
		bPressedJump = false;
	}

	function FindGoodView()
	{
		local vector CameraLocation, BestCameraLocation, HitLocation, HitNormal, Focus;
		local rotator CameraRotation, BestCameraRotation;
		local actor HitActor;
		local float BestDist;
		local int i;

//		if( Region.Zone.bWaterZone )
//			return; // keep view constant
		CameraFlag = 0;

		// Try to find a view that looks at the enemy
		if ( Enemy != None )
			CameraRotation = rotator(Enemy.Location-Location);
		else
			CameraRotation = rotator(VRand());
		CameraRotation.Roll = 0;
		CameraRotation.Pitch = -4000; //40000;
		
		// Try to find a good view distance
		Focus = Location; // + LocationOffset;
		Focus.Z += 30.0f; //EyeHeight;
		for( i = 0; i < 8; i++ )
		{
			CameraLocation = Focus - ( vector(CameraRotation) * 140.f );
			HitActor = Trace( HitLocation, HitNormal, CameraLocation, Focus, false );
			if ( HitActor == None )
			{
				BestCameraLocation = CameraLocation;
				BestCameraRotation = CameraRotation;
				break;
			}
			if ( VSize(HitLocation-Focus) > BestDist )
			{
				BestDist = VSize(HitLocation-Focus);
				BestCameraLocation = CameraLocation;
				BestCameraRotation = CameraRotation;
			}
			CameraRotation.Yaw += 8192;
		}

		OldCameraLocation = BestCameraLocation;
		OldCameraRotation = BestCameraRotation;
		Camera.SetLocation( BestCameraLocation );
		Camera.SetRotation( BestCameraRotation );

		ViewRotation = BestCameraRotation;
	}

	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		if ( !bHidden )
			Super.TakeDamage(Damage, instigatedBy, hitlocation, momentum, damageType);
	}

	function Timer()
	{
		if ( HeadRegion.Zone.bWaterZone )
			PlayFoleySound( FS_MaleDrown );
		bFrozen = false;
		bShowScores = true;
		bPressedJump = false;
	}

	//-----------------------------------------------------------------------------
	//	Dying:PositionCorpse
	//
	//	Mesh must be offset after rotation since it is not located at center.
	//	The corpse is positioned from 3 trace points which define the plane.
	//  If any point fails to trace, ( in wall or no hit ) - corpse is not altered.
	//
	//-----------------------------------------------------------------------------
	function PositionCorpse()
	{
		if( FootRegion.Zone.bWaterZone == true )
			return; // let float 

		// Resize to a fat squat object to try to bump away from walls, to avoid clipping through walls so much when dead
		if ( SafeResizeActor( CrawlCollisionRadius * 1.2, 5, true, true ) )
			// Resize back to a more sane size, seeing as the above resize would have pusked us away from walls
			SafeResizeActor( CrawlCollisionRadius * 0.7, 5, true, false );
		// Drop down to floor, because resize may have bumped us up
		Move( vect(0,0,-50) );

		Super.PositionCorpse();
	}

	event Landed( Vector HitNormal )
	{
		PositionCorpse();
	}

	function BeginState()
	{
		PrepLazarus();
		ScaleGlow = 1;
		Style = STY_Normal;
        bForceFirstPerson = false;
		bBehindView = true;
		bFrozen = true;
		bPressedJump = false;

		if ( Physics != PHYS_Swimming )
		{
			SetPhysics(PHYS_Falling);
			PositionCorpse();
		}
		FindGoodView();
		SetTimer(1.0, false);
		if( myHud != None )
			myHud.HudEvent( 140 );	// player died event
	}

	function EndState()
	{
		bMultiTextureOn = False;
		bBehindView = false;
		bShowScores = false;
		bHidden = false;
		Style = STY_Normal;
		bCollideWorld = true; // corpse set up changed this
		if ( Carcass(ViewTarget) != None )
			ViewTarget = None;
	}

	function PrepLazarus()
	{
		LastSeenPos=Location;
		DBG_Z = CollisionHeight;
		DBG_X = CollisionRadius;
	}

	function Lazarus()
	{
//		EquipInventory();
		bFrozen=false;
		SetLocation(LastSeenPos);
		DesiredRotation = rot(0,0,0);
		SetRotation( DesiredRotation );
		SetCollision(true,true,true);
		SafeResizeActor( DBG_X, DBG_Z, true, true );
		Health=100;

		DesiredFlashFog = vect(0,0,0);
		DesiredFlashScale = 0;

		if ( ChestRegion.Zone.bWaterZone )
		{
			SetPhysics(PHYS_Swimming);
			GotoState('PlayerSwimming');
		}
		else
		{
			GotoState('PlayerWalking');
		}
	}
}

event bool UnderWaterSounds()	// do we hear sounds as though underwater - player returns true when camera is underwater
{
	if( CameraRegion.Zone.bWaterZone )
		return true;
	return false;
}

function CameraWaterTransitionSound()
{
	// ctv player has the uax
}

//============================================================================
//============================================================================
//============================================================================

// Adjust ArmCollisionHeight to align hands to ledge

