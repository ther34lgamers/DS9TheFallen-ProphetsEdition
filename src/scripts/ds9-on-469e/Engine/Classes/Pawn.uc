//=============================================================================
// Pawn, the base class of all actors that can be controlled by players or AI.
// This is a built-in Unreal class and it shouldn't be modified.
//=============================================================================
class Pawn extends Actor
	abstract
	native
	nativereplication;

#exec Texture Import File=Textures\Pawn.pcx Name=S_Pawn Mips=Off Flags=2

//-----------------------------------------------------------------------------
// Pawn variables.

// General flags.


//*******************************************************************************
//	Collective Additions
//*******************************************************************************




//------------------------
// Head animation variables


// End head animation variables
//------------------------




// order modifiers

//*******************************************************************************
//	End Collective Additions
//*******************************************************************************


//AI flags
										//	so fall back to finding a path to a visible pathnode if none
										//	are reachable

// Ticked pawn timers

// Physics updating time monitoring (for AI monitoring reaching destinations)

// Additional pawn region information.

// Navigation AI

// Player and enemy movement.

// AI basics.
									// physics
									// 128 = normal.  255 = highly visible.

// Player info.

// Movement.
									//	by PHYS_Spider)

// View

// Player game statistics.

//Health

// Selection Mesh

// Inherent Armor (for creatures).

// Inventory to drop when killed (for creatures)

// Zone pain



//var(AI) float		Skill;			// skill, scaled by game difficulty (add difficulty to this value)	

// Sound and noise management

// chained pawn list

// Common sounds

// Input buttons.




//var(Orders) name SharedAlarmTag;


//var() localized  string MenuName; //Name used for this pawn type in menus (e.g. player selection) 
//var() localized  string NameArticle; //article used in conjunction with this class (e.g. "a", "an")

//var() byte VoicePitch; //for speech
//var() string VoiceType; //for speech

// Route Cache for Navigation

// Replication Info
//var() class<PlayerReplicationInfo> PlayerReplicationInfoClass;

// shadow decal
var bool bBehindView;  // Outside-the-player view.
var bool bIsPlayer;  // Pawn is a player or a player-bot.
var bool bJustLanded;  // used by eyeheight adjustment
var bool bUpAndOut;  // used by swimming
var bool bIsWalking;
var const bool bHitSlopedWall;  // used by Physics
var globalconfig bool bNeverSwitchOnPickup;  // if true, don't automatically switch to picked up weapon
var bool bWarping;  // Set when travelling through warpzone (so shouldn't telefrag)
var bool bUpdatingDisplay;  // to avoid infinite recursion through inventory setdisplay
var(Combat) bool bCanStrafe;
var(Orders) bool bFixedStart;
var const bool bReducedSpeed;  //used by movement natives
var bool bCanJump;
var bool bCanWalk;
var bool bCanSwim;
var bool bCanFly;
var bool bCanOpenDoors;
var bool bCanDoSpecial;
var bool bDrowning;
var const bool bLOSflag;  // used for alternating LineOfSight traces
var bool bFromWall;
var bool bHunting;  // tells navigation code that pawn is hunting another pawn,
var bool bAvoidLedges;  // don't get too close to ledges
var bool bStopAtLedges;  // if bAvoidLedges and bStopAtLedges, Pawn doesn't try to walk along the edge at all
var bool bJumpOffPawn;
var bool bShootSpecial;
var bool bAutoActivate;
var bool bIsHuman;  // for games which care about whether a pawn is a human
var bool bIsFemale;
var bool bIsMultiSkinned;
var bool bCountJumps;
var bool bAdvancedTactics;  // used during movement between pathnodes
var bool bViewTarget;
var const bool bPawnLink;
var float SightCounter;  //Used to keep track of when to check player visibility
var float PainTime;  //used for getting PainTimer() messages (for Lava, no air, etc.)
var float SpeechTime;
var const	float AvgPhysicsTime;
var PointRegion FootRegion;
var PointRegion HeadRegion;
var float MoveTimer;
var Actor MoveTarget;  // set by movement natives
var Actor FaceTarget;  // set by strafefacing native
var vector Destination;  // set by Movement natives
var vector Focus;  // set by Movement natives
var float DesiredSpeed;
var float MaxDesiredSpeed;
var(Combat) float MeleeRange;  // Max range for melee attack (not including collision radii)
var(Movement) float GroundSpeed;  // The maximum ground speed.
var(Movement) float WaterSpeed;  // The maximum swimming speed.
var(Movement) float AirSpeed;  // The maximum flying speed.
var(Movement) float AccelRate;  // max acceleration rate
var(Movement) float JumpZ;  // vertical acceleration w/ jump
var(Movement) float MaxStepHeight;  // Maximum size of upward/downward step.
var(Movement) float AirControl;  // amount of AirControl available to the pawn
var float MinHitWall;  // Minimum HitNormal dot Velocity.Normal to get a HitWall from the
var() byte Visibility;  //How visible is the pawn? 0 = invisible.
var float Alertness;  // -1 to 1 ->Used within specific states for varying reaction to stimuli
var float Stimulus;  // Strength of stimulus - Set when stimulus happens, used in Acquisition state
var(AI) float SightRadius;  //Maximum seeing distance.
var(AI) float PeripheralVision;  //Cosine of limits of peripheral vision.
var(AI) float HearingThreshold;  //Minimum noise loudness for hearing
var vector LastSeenPos;  // enemy position when I last saw enemy (auto updated if EnemyNotVisible() enabled)
var vector LastSeeingPos;  // position where I last saw enemy (auto updated if EnemyNotVisible enabled)
var float LastSeenTime;
var Pawn Enemy;
var travel Weapon Weapon;  // The pawn's current weapon.
var Weapon PendingWeapon;  // Will become weapon once current weapon is put down
var travel Inventory SelectedItem;  // currently selected inventory item
var rotator ViewRotation;  // View rotation.
var vector WalkBob;
var() float BaseEyeHeight;  // Base eye height above collision center.
var float EyeHeight;  // Current eye height, adjusted for bobbing and stairs.
var const	vector Floor;  // Normal of floor pawn is standing on (only used
var float SplashTime;  // time of last splash
var float OrthoZoom;  // Orthogonal/map view zoom factor.
var() float FovAngle;  // X field of view angle in degrees, usually 90.
var int DieCount;
var int ItemCount;
var int KillCount;
var int SecretCount;
var int Spree;
var() travel int Health;  // Health: 100 = normal maximum
var() string SelectionMesh;
var() string SpecialMesh;
var() name ReducedDamageType;  //Either a damagetype name or 'All', 'AllEnvironment' (Burned, Corroded, Frozen)
var() float ReducedDamagePct;
var() class<inventory> DropWhenKilled;
var(Movement) float UnderWaterTime;  //how much time pawn can go without air (in seconds)
var(AI) enum EAttitude  
{
	ATTITUDE_Fear,		
	ATTITUDE_Hate,		
	ATTITUDE_Frenzy,	
	ATTITUDE_Threaten,	
	ATTITUDE_Ignore,
	ATTITUDE_Friendly,
	ATTITUDE_Follow 	
} AttitudeToPlayer;  //important - order in decreasing importance
var(AI) enum EIntelligence 
{
	BRAINS_NONE, 
	BRAINS_REPTILE, 
	BRAINS_MAMMAL, 
	BRAINS_HUMAN   
} Intelligence;  //important - order in increasing intelligence
var(AI) float Skill;  // skill, scaled by game difficulty (add difficulty to this value)
var actor SpecialGoal;  // used by navigation AI
var float SpecialPause;
var const 	vector noise1spot;
var const 	float noise1time;
var const	pawn noise1other;
var const	float noise1loudness;
var const 	vector noise2spot;
var const 	float noise2time;
var const	pawn noise2other;
var const	float noise2loudness;
var float LastPainSound;
var const	pawn nextPawn;
var(Sounds) sound HitSound1;
var(Sounds) sound HitSound2;
var(Sounds) sound Land;
var(Sounds) sound Die;
var(Sounds) sound WaterStep;
var input byte bZoom;
var input byte bRun;
var input byte bLook;
var input byte bDuck;
var input byte bSnapLevel;
var input byte bStrafe;
var input byte bFire;
var input byte bAltFire;
var input byte bFreeLook;
var input byte bExtra0;
var input byte bExtra1;
var input byte bExtra2;
var input byte bExtra3;
var(Combat) float CombatStyle;  // -1 to 1 = low means tends to stay off and snipe, high means tends to charge and melee
var NavigationPoint home;  //set when begin play, used for retreating and attitude checks
var name NextState;  //for queueing states
var name NextLabel;  //for queueing states
var float SoundDampening;
var float DamageScaling;
var(Orders) name AlarmTag;  // tag of object to go to when see player
var(Orders) name SharedAlarmTag;
var Decoration carriedDecoration;
var Name PlayerReStartState;
var() localized  string MenuName;  //Name used for this pawn type in menus (e.g. player selection)
var() localized  string NameArticle;  //article used in conjunction with this class (e.g. "a", "an")
var() byte VoicePitch;  //for speech
var() string VoiceType;  //for speech
var float OldMessageTime;  //to limit frequency of voice messages
var NavigationPoint RouteCache[16];
var() class<PlayerReplicationInfo> PlayerReplicationInfoClass;
var PlayerReplicationInfo PlayerReplicationInfo;
var Decal Shadow;
var localized String TricorderName;
var localized String TricorderBig1;
var localized String TricorderBig2;
var localized String TricorderSub1;
var localized String TricorderSub2;
var localized String TricorderSub3;
var localized String ScanString;
var actor ColdBreath;
var actor MovementConstraintActor;
var bool bOutsideConstraint;
var( AI_MovementConstraint ) name MovementConstraintActorTag;
var( AI_MovementConstraint ) bool bKeepInsideCollisionCylinder;
var struct FaceExpData		
{
	var int		Flags;
	var float	Phonemes;
	var float	Blink;
	var float	EyeBrows;
	var float	Mouth;
} ExpressionData[12];  // Facial expressions (NOTE: If this structure is changed, you must update equivalent in UnObj.h)
var() enum EFEX_Type		
{
	FEX_Normal,		
	FEX_Angry,		
	FEX_Happy,		
	FEX_Surprise,	
	FEX_Wince,		
	FEX_Laughing,	
	FEX_Determined,	
	FEX_Ouch,		
	FEX_Dead,		
	FEX_FearScream,	
	FEX_HateScream,	
	FEX_Yawn		
} FacialExpression;  // Facial expression types
var actor HeadTarget;  // Target to focus head bone on
var rotator HeadRotator;  // Current head rotation addition
var rotator TalkRotator;  // Current talking head rotation addition
var vector HeadPosition;  // Cached position of the pawns head, more accurate if listening or talking
var float TalkFrame;  // Current phoneme frame and timer
var float TalkTimer;
var float EyeFrame;  // Current eye frame and timer
var float EyeTimer;
var float BrowFrame;  // Current brow frame and timer
var float BrowTimer;
var float HeadTargetTimer;  // Head target timer
var float FacialTimer;  // Facial expression timer
var name PhonemeTag;  // Animation group tag for phonemes
var name EyesTag;  // Animation group tag for eyes
var name EyebrowsTag;  // Animation group tag for brow
var name MouthTag;  // Animation group tag for mouth
var float ValEnemyListTime;
var float ScanActorsTime;
var float peripCosFOV;  // cosine of FOV without the peripheral vision 
var float cosFOV;  // cosine of FOV
var float runningCosFOV;  // cosine of FOV when running 
var( AI_Orders ) enum			EOrders
{
	Roamer,												
	Wanderer,											
	Worker,												
	HardGuard,											
	HardPatrol,											

	Waiter,												
	Hunter,												
	Ambushing,											
	RandPatroling,										
	Patroling,											
	Idle,
	Wander,												
	Sniper,												
	PlayDead,											
	HuntPawn,
	BangOnWindows,										
	Grenadier,											
	NoOrders											
} Orders;  //Pawn will roam the pathnodes
var(AI_Orders) name OrderTag;  // tag of object referred to by orders
var(AI_Orders) bool bAlarmRunner;  // indicates whether or not this pawn should run for an alarm point
var(AI_Orders) name AlarmPointTag;  // indicates which alarm point to run to
var(AI_Orders) bool bGetToAlarmOrDie;  // indicates that it's a life or death run to the alarm point
var bool bHiddenFromAI;  // is the player concealed from the AI

replication
{
	// Variables the server should send to the client.
	reliable if( Role==ROLE_Authority )
		Weapon, PlayerReplicationInfo, Health, bCanFly;
	// OldUnreal: as of v469c, all of the variables below also replicate if bNetViewingOwner==true		
	reliable if( bNetOwner && Role==ROLE_Authority )
		 bIsPlayer, CarriedDecoration, SelectedItem,
		 GroundSpeed, WaterSpeed, AirSpeed, AccelRate, JumpZ, AirControl,
		 bBehindView, PlayerRestartState;
	// OldUnreal: as of v469c, ViewRotation also replicates if bNetViewingOwner==true		 
	unreliable if( (bNetOwner && bIsPlayer && bNetInitial && Role==ROLE_Authority) || bDemoRecording )
		ViewRotation;
	// OldUnreal: as of v469c, MoveTarget also replicates if bNetViewingOwner==true		
	unreliable if( bNetOwner && Role==ROLE_Authority )
         MoveTarget;
	reliable if( bDemoRecording )
		EyeHeight;

	// Functions the server calls on the client side.
	reliable if( RemoteRole==ROLE_AutonomousProxy )
		ClientDying, ClientReStart, ClientGameEnded, ClientSetRotation, ClientSetLocation, ClientPutDown;
	unreliable if( (!bDemoRecording || bClientDemoRecording && bClientDemoNetFunc) && Role==ROLE_Authority )
		ClientHearSound;
	reliable if ( (!bDemoRecording || (bClientDemoRecording && bClientDemoNetFunc)) && Role == ROLE_Authority )
		ClientVoiceMessage;
	reliable if ( (!bDemoRecording || (bClientDemoRecording && bClientDemoNetFunc) || (Level.NetMode==NM_Standalone && IsA('PlayerPawn'))) && Role == ROLE_Authority )
		ClientMessage, TeamMessage, ReceiveLocalizedMessage;

	// Functions the client calls on the server.
	unreliable if( Role<ROLE_Authority )
		SendVoiceMessage, NextItem, SwitchToBestWeapon, TeamBroadcast;
}


// Latent Movement.
//Note that MoveTo sets the actor's Destination, and MoveToward sets the
//actor's MoveTarget.  Actor will rotate towards destination

native(500) final latent function MoveTo( vector NewDestination, optional float Speed);
native(502) final latent function MoveToward(actor NewTarget, optional float Speed);
native(504) final latent function StrafeTo(vector NewDestination, vector NewFocus);
native(506) final latent function StrafeFacing(vector NewDestination, actor NewTarget);
native(508) final latent function TurnTo(vector NewFocus);
native(510) final latent function TurnToward(actor NewTarget);

//************  Collective Addtion  **********************
//added by MIA, needed a movement function which didn't affect the orientation of the pawn
intrinsic(583) final latent function MoveTo2( vector NewDestination, optional float Speed);
native (837) final function ClearLatentMovement();
//********************************************************

// native AI functions
//LineOfSightTo() returns true if any of several points of Other is visible
// (origin, top, bottom)
native(514) final function bool LineOfSightTo(actor Other);
// CanSee() similar to line of sight, but also takes into account Pawn's peripheral vision
native(533) final function bool CanSee(actor Other);
native(518) final function Actor FindPathTo(vector aPoint, optional bool bSinglePath,
												optional bool bClearPaths);
native(517) final function Actor FindPathToward(actor anActor, optional bool bSinglePath,
												optional bool bClearPaths);

native(525) final function NavigationPoint FindRandomDest(optional bool bClearPaths);

native(522) final function ClearPaths();
native(523) final function vector EAdjustJump();

//Reachable returns what part of direct path from Actor to aPoint is traversable
//using the current locomotion method
native(521) final function bool pointReachable(vector aPoint);
native(520) final function bool actorReachable(actor anActor);

/* PickWallAdjust()
Check if could jump up over obstruction (only if there is a knee height obstruction)
If so, start jump, and return current destination
Else, try to step around - return a destination 90 degrees right or left depending on traces
out and floor checks
*/
native(526) final function bool PickWallAdjust();
native(524) final function int FindStairRotation(float DeltaTime);
native(527) final latent function WaitForLanding();
native(540) final function actor FindBestInventoryPath(out float MinWeight, bool bPredictRespawns);

native(529) final function AddPawn();
native(530) final function RemovePawn();

// Pick best pawn target
native(531) final function pawn PickTarget(out float bestAim, out float bestDist, vector FireDir, vector projStart);
native(534) final function actor PickAnyTarget(out float bestAim, out float bestDist, vector FireDir, vector projStart);

// Force end to sleep
native function StopWaiting();

event MayFall(); //return true if allowed to fall - called by engine when pawn is about to fall
event AlterDestination(); // called when using movetoward with bAdvancedTactics true to temporarily modify destination

// ctv functions

//----------------------------
function bool CanYouPickMeUp( Inventory Item )
//----------------------------
{
	return true;
}

/*****************************************************************************
  FUNCTION:     GetTricorderText
*****************************************************************************/
function String GetTricorderText( int Line )
{
	switch( Line )
	{
		case 1:
			return TricorderName;
			break;
		case 2:
			return TricorderBig1;
			break;
		case 3:
			return TricorderBig2;
			break;
		case 4:
			return TricorderSub1;
			break;
		case 5:
			return TricorderSub2;
			break;
		case 6:
			return TricorderSub3;
			break;	
	}
}

/*****************************************************************************
  FUNCTION:     GetReportText
*****************************************************************************/
function String GetReportText()
{
	return TricorderName;
}


/*****************************************************************************
  FUNCTION:        GetScanText
*****************************************************************************/
function String GetScanText()
{
	if( ScanString != "" )
		return ScanString;
	else
		return TricorderName;
}

/*****************************************************************************
  FUNCTION:        CheckBuriedInStairs
*****************************************************************************/
function CheckBuriedInStairs()
{
	// push up out of floor if body intersects geometry
	local vector x, y, z;
	local actor a;
	local vector v1, v2, p;

	GetAxes( rotation, x, y, z );

	p = Location - z * Default.CollisionHeight + z * 5;
	a = Trace( v1, v2, p + x * 20, p - x * 20, false );

	if( a == Level )
		SetLocation( Location + z * 2 );

	p = Location - z * Default.CollisionHeight + z * 5;
	a = Trace( v1, v2, p + x * 20, p - x * 20, false );

	if( a == Level )
		SetLocation( Location + z * 2 );

	p = Location - z * Default.CollisionHeight + z * 5;
	a = Trace( v1, v2, p + x * 20, p - x * 20, false );

	if( a == Level )
		SetLocation( Location + z * 2 );
}

// end ctv functions

simulated event RenderOverlays( canvas Canvas )
{
	if ( Weapon != None )
		Weapon.RenderOverlays(Canvas);
}

function String GetHumanName()
{
	if ( PlayerReplicationInfo != None )
		return PlayerReplicationInfo.PlayerName;
	return NameArticle$MenuName;
}

function ClientPutDown(Weapon Current, Weapon Next)
{
	Current.ClientPutDown(Next);
}

function SetDisplayProperties(ERenderStyle NewStyle, texture NewTexture, bool bLighting, bool bEnviroMap )
{
	Style = NewStyle;
	texture = NewTexture;
	bUnlit = bLighting;
	bMeshEnviromap = bEnviromap;
	if ( Weapon != None )
		Weapon.SetDisplayProperties(Style, Texture, bUnlit, bMeshEnviromap);

	if ( !bUpdatingDisplay && (Inventory != None) )
	{
		bUpdatingDisplay = true;
		Inventory.SetOwnerDisplay();
	}
	bUpdatingDisplay = false;
}

function SetDefaultDisplayProperties()
{
	Style = Default.Style;
	texture = Default.Texture;
	bUnlit = Default.bUnlit;
	bMeshEnviromap = Default.bMeshEnviromap;
	if ( Weapon != None )
		Weapon.SetDisplayProperties(Weapon.Default.Style, Weapon.Default.Texture, Weapon.Default.bUnlit, Weapon.Default.bMeshEnviromap);

	if ( !bUpdatingDisplay && (Inventory != None) )
	{
		bUpdatingDisplay = true;
		Inventory.SetOwnerDisplay();
	}
	bUpdatingDisplay = false;
}

//
// Client gateway functions.
//
event ClientMessage( coerce string S, optional name Type, optional bool bBeep );
event TeamMessage( PlayerReplicationInfo PRI, coerce string S, name Type, optional bool bBeep );
event ReceiveLocalizedMessage( class<LocalMessage> Message, optional int Switch, optional PlayerReplicationInfo RelatedPRI_1, optional PlayerReplicationInfo RelatedPRI_2, optional Object OptionalObject );

event FellOutOfWorld()
{
	Health = -1;
	SetPhysics(PHYS_None);
	Weapon = None;
	Died(None, 'Fell', Location);
}

function PlayRecoil(float Rate);

function SpecialFire();

function bool CheckFutureSight(float DeltaTime)
{
	return true;
}

function RestartPlayer();

//
// Broadcast a message to all players, or all on the same team.
//
function TeamBroadcast( coerce string Msg)
{
	local Pawn P;
	local bool bGlobal;

	if ( Left(Msg, 1) ~= "@" )
	{
		Msg = Right(Msg, Len(Msg)-1);
		bGlobal = true;
	}

	if ( Left(Msg, 1) ~= "." )
		Msg = "."$VoicePitch$Msg;

	if ( bGlobal || !Level.Game.bTeamGame )
	{
		if ( Level.Game.AllowsBroadcast(self, Len(Msg)) )
			for( P=Level.PawnList; P!=None; P=P.nextPawn )
				if( P.bIsPlayer )
					P.TeamMessage( PlayerReplicationInfo, Msg, 'Say' );
		return;
	}

	if ( Level.Game.AllowsBroadcast(self, Len(Msg)) )
		for( P=Level.PawnList; P!=None; P=P.nextPawn )
			if( P.bIsPlayer && (P.PlayerReplicationInfo.Team == PlayerReplicationInfo.Team) )
			{
				if ( P.IsA('PlayerPawn') )
					P.TeamMessage( PlayerReplicationInfo, Msg, 'TeamSay' );
			}
}

//------------------------------------------------------------------------------
// Speech related

function SendGlobalMessage(PlayerReplicationInfo Recipient, name MessageType, byte MessageID, float Wait)
{
	SendVoiceMessage(PlayerReplicationInfo, Recipient, MessageType, MessageID, 'GLOBAL');
}


function SendTeamMessage(PlayerReplicationInfo Recipient, name MessageType, byte MessageID, float Wait)
{
	SendVoiceMessage(PlayerReplicationInfo, Recipient, MessageType, MessageID, 'TEAM');
}

function SendVoiceMessage(PlayerReplicationInfo Sender, PlayerReplicationInfo Recipient, name messagetype, byte messageID, name broadcasttype)
{
	local Pawn P;
	local bool bNoSpeak;

	if ( Level.TimeSeconds - OldMessageTime < 2.5 )
		bNoSpeak = true;
	else
		OldMessageTime = Level.TimeSeconds;

	for ( P=Level.PawnList; P!=None; P=P.NextPawn )
	{
		if ( P.IsA('PlayerPawn') )
		{
			if ( !bNoSpeak )
			{
				if ( (broadcasttype == 'GLOBAL') || !Level.Game.bTeamGame )
					P.ClientVoiceMessage(Sender, Recipient, messagetype, messageID);
				else if ( P.PlayerReplicationInfo != None && Sender.Team == P.PlayerReplicationInfo.Team )
					P.ClientVoiceMessage(Sender, Recipient, messagetype, messageID);
			}
		}
	}
	for ( P=Level.PawnList; P!=None; P=P.NextPawn )
	{
		if ( !P.IsA('PlayerPawn') && ( (P.PlayerReplicationInfo == Recipient) || ((messagetype == 'ORDER') && (Recipient == None)) ) )
			P.BotVoiceMessage(messagetype, messageID, self);
	}
}

function ClientVoiceMessage(PlayerReplicationInfo Sender, PlayerReplicationInfo Recipient, name messagetype, byte messageID);
function BotVoiceMessage(name messagetype, byte MessageID, Pawn Sender);

//***************************************************************
function HandleHelpMessageFrom(Pawn Other);

function FearThisSpot(Actor ASpot);

function float GetRating()
{
	return 1000;
}

function AddVelocity( vector NewVelocity)
{
	if ( NewVelocity == vect(0,0,0) )
		return;
	if (Physics == PHYS_Walking)
		SetPhysics(PHYS_Falling);
	if ( (Velocity.Z > 380) && (NewVelocity.Z > 0) )
		NewVelocity.Z *= 0.5;
	Velocity += NewVelocity;
}

function ClientSetLocation( vector NewLocation, rotator NewRotation )
{
	local Pawn P;

	ViewRotation      = NewRotation;
	If ( (ViewRotation.Pitch > RotationRate.Pitch) && (ViewRotation.Pitch < 65536 - RotationRate.Pitch) )
	{
		If (ViewRotation.Pitch < 32768)
			NewRotation.Pitch = RotationRate.Pitch;
		else
			NewRotation.Pitch = 65536 - RotationRate.Pitch;
	}

	NewRotation.Roll  = 0;
	SetRotation( NewRotation );
	SetLocation( NewLocation );
}

function ClientSetRotation( rotator NewRotation )
{
	local Pawn P;

	ViewRotation      = NewRotation;
	NewRotation.Pitch = 0;
	NewRotation.Roll  = 0;
	SetRotation( NewRotation );
}

function ClientDying(name DamageType, vector HitLocation)
{
	PlayDying(DamageType, HitLocation);
	GotoState('Dying');
}

function ClientReStart()
{
	//log("client restart");
	Velocity = vect(0,0,0);
	Acceleration = vect(0,0,0);
	BaseEyeHeight = Default.BaseEyeHeight;
	EyeHeight = BaseEyeHeight;
	PlayWaiting();

	if ( Region.Zone.bWaterZone && (PlayerRestartState == 'PlayerWalking') )
	{
		if (HeadRegion.Zone.bWaterZone)
				PainTime = UnderWaterTime;
		setPhysics(PHYS_Swimming);
		GotoState('PlayerSwimming');
	}
	else
		GotoState(PlayerReStartState);
}

function ClientGameEnded()
{
	GotoState('GameEnded');
}

//=============================================================================
// Inventory related functions.

function float AdjustDesireFor(Inventory Inv)
{
	return 0;
}

// toss out the weapon currently held
function TossWeapon()
{
	local vector X,Y,Z;
	if ( Weapon == None )
		return;
	GetAxes(Rotation,X,Y,Z);
	Weapon.DropFrom(Location + 0.8 * CollisionRadius * X + - 0.5 * CollisionRadius * Y);
}

// The player/bot wants to select next item
exec function NextItem()
{
	local Inventory Inv;

	if( Inventory == None )	// ctv - there needs to be a check here
		return;

	if( self == Level.Player )			// ctv - send hud event
	if( Level.Player.myHud != None )
	if( Level.Player.myHud.HudEvent( 40 ) == false )
		return; // signal a selection was made

	if (SelectedItem==None) {
		SelectedItem = Inventory.SelectNext();
		Return;
	}
	if (SelectedItem.Inventory!=None)
		SelectedItem = SelectedItem.Inventory.SelectNext();
	else
		SelectedItem = Inventory.SelectNext();

	if ( SelectedItem == None )
		SelectedItem = Inventory.SelectNext();
}

// FindInventoryType()
// returns the inventory item of the requested class
// if it exists in this pawn's inventory

function Inventory FindInventoryType( class DesiredClass )
{
	local Inventory Inv;

	for( Inv=Inventory; Inv!=None; Inv=Inv.Inventory )
		if ( Inv.class == DesiredClass )
			return Inv;
	return None;
}

// Add Item to this pawn's inventory.
// Returns true if successfully added, false if not.
function bool AddInventory( inventory NewItem )
{
	// Skip if already in the inventory.
	local inventory Inv;

	if (Level.NetMode == NM_Client)
		return false;

	// The item should not have been destroyed if we get here.
	if (NewItem ==None )
		log("tried to add none inventory to "$self);

	for( Inv=Inventory; Inv!=None; Inv=Inv.Inventory )
		if( Inv == NewItem )
			return false;

	// Add to front of inventory chain.
	NewItem.SetOwner(Self);
	NewItem.Inventory = Inventory;
	Inventory = NewItem;

	// make this our selected item - CTV - MDM
	if( NewItem != None && NewItem.bDisplayableInv && NewItem.bActivatable )
		SelectedItem = NewItem;

	return true;
}

// Remove Item from this pawn's inventory, if it exists.
// Returns true if it existed and was deleted, false if it did not exist.
function bool DeleteInventory( inventory Item )
{
	// If this item is in our inventory chain, unlink it.
	local actor Link;
	local bool ItemExisted;

	if ( Item == Weapon )
	{
		Weapon = None;
		ItemExisted = true;
	}
	if ( Item == SelectedItem )
	{
		SelectedItem = None;
		ItemExisted = true;
	}
	for( Link = Self; Link!=None; Link=Link.Inventory )
	{
		if( Link.Inventory == Item )
		{
			Link.Inventory = Item.Inventory;
			ItemExisted = true;
			break;
		}
	}
	Item.SetOwner(None);
	return ItemExisted;
}

// Just changed to pendingWeapon
function ChangedWeapon()
{
	local Weapon OldWeapon;

	OldWeapon = Weapon;

	if (Weapon == PendingWeapon)
	{
		if ( Weapon == None )
			SwitchToBestWeapon();
		else if ( Weapon.IsInState('DownWeapon') )
			Weapon.BringUp();
		if ( Weapon != None )
			Weapon.SetDefaultDisplayProperties();
		Inventory.ChangedWeapon(); // tell inventory that weapon changed (in case any effect was being applied)
		PendingWeapon = None;
		return;
	}
	if ( PendingWeapon == None )
		PendingWeapon = Weapon;
	PlayWeaponSwitch(PendingWeapon);
	if ( (PendingWeapon != None) && (PendingWeapon.Mass > 20) && (carriedDecoration != None) )
		DropDecoration();
	if ( Weapon != None )
		Weapon.SetDefaultDisplayProperties();

	Weapon = PendingWeapon;
	Inventory.ChangedWeapon(); // tell inventory that weapon changed (in case any effect was being applied)
	if ( Weapon != None )
	{
		Weapon.RaiseUp(OldWeapon);
		if ( (Level.Game != None) && (Level.Game.Difficulty > 1) )
			MakeNoise(0.1 * Level.Game.Difficulty);
	}
	PendingWeapon = None;
}

//==============
// Encroachment
event bool EncroachingOn( actor Other )
{
	if ( (Other.Brush != None) || (Brush(Other) != None) )
		return true;

	if ( !bCanTeleport && (Pawn(Other) != None) && (Level.NetMode == NM_Client) )
		return false; // Allow relocating inside pawns during ClientAdjustPosition
		
	if ( (!bIsPlayer || bWarping) && (Pawn(Other) != None))
		return true;

	return false;
}

event EncroachedBy( actor Other )
{
//	if ( Pawn(Other) != None )
//		gibbedBy(Other);
		
}

function gibbedBy(actor Other)
{
	local pawn instigatedBy;

	instigatedBy = pawn(Other);
	if (instigatedBy == None)
		instigatedBy = Pawn(Other.instigator);
	health = -1000; //make sure gibs
	Died(instigatedBy, 'Gibbed', Location);
}

event PlayerTimeOut()
{
	if (Health > 0)
		Died(None, 'Suicided', Location);
}

//Base change - if new base is pawn or decoration, damage based on relative mass and old velocity
// Also, non-players will jump off pawns immediately
function JumpOffPawn()
{
	Velocity += 60 * VRand();
	Velocity.Z = 180;
	SetPhysics(PHYS_Falling);
}

function UnderLift(Mover M);

singular event BaseChange()
{
	local float decorMass;

	if ( (base == None) && (Physics == PHYS_None) )
		SetPhysics(PHYS_Falling);
	else if (Pawn(Base) != None)
	{
		Base.TakeDamage( float(int(1-Velocity.Z/400))* Mass/Base.Mass, Self,Location,0.5 * Velocity , 'stomped');	// DS9-on-469e: written out as the original compiler built it (469e's UCC picks the other operator)
		JumpOffPawn();
	}
	else if ( (Decoration(Base) != None) && (Velocity.Z < -400) )
	{
		decorMass = FMax(Decoration(Base).Mass, 1);
		Base.TakeDamage((-2* Mass/decorMass * Velocity.Z/400), Self, Location, 0.5 * Velocity, 'stomped');
	}
}

event LongFall();

//=============================================================================
// Network related functions.


event Destroyed()
{
	local Inventory Inv;
	local Pawn OtherPawn;

	RemovePawn();

	if ( Shadow != None )
		Shadow.Destroy();
	for( Inv=Inventory; Inv!=None; Inv=Inv.Inventory )   
		Inv.Destroy();
	Weapon = None;
	Inventory = None;
	if ( bIsPlayer && (Level.Game != None) )
		Level.Game.logout(self);
	if ( PlayerReplicationInfo != None )
		PlayerReplicationInfo.Destroy();
	for ( OtherPawn=Level.PawnList; OtherPawn!=None; OtherPawn=OtherPawn.nextPawn )
		OtherPawn.Killed(None, self, '');
	Super.Destroyed();
}

//=============================================================================
// functions.

//
// native client-side functions.
//
native simulated event ClientHearSound (
	actor Actor,
	int Id,
	sound S,
	vector SoundLocation,
	vector Parameters
);

//
// Called immediately before gameplay begins.
//
event PreBeginPlay()
{
	AddPawn();
	Super.PreBeginPlay();
	if ( bDeleteMe )
		return;

	// Set instigator to self.
	Instigator = Self;
	DesiredRotation = Rotation;
	SightCounter = 0.2 * FRand();  //offset randomly
	if ( Level.Game != None )
		Skill += Level.Game.Difficulty;
	Skill = FClamp(Skill, 0, 3);
	PreSetMovement();

	if ( DrawScale != Default.Drawscale )
	{
		SetCollisionSize(CollisionRadius*DrawScale/Default.DrawScale, CollisionHeight*DrawScale/Default.DrawScale);
		Health = Health * DrawScale/Default.DrawScale;
	}
	
	if (bIsPlayer)
	{
		if (PlayerReplicationInfoClass != None)
			PlayerReplicationInfo = Spawn(PlayerReplicationInfoClass, Self,,vect(0,0,0),rot(0,0,0));
		else
			PlayerReplicationInfo = Spawn(class'PlayerReplicationInfo', Self,,vect(0,0,0),rot(0,0,0));
		InitPlayerReplicationInfo();
	}

	if (!bIsPlayer)
	{
		if ( BaseEyeHeight == 0 )
			BaseEyeHeight = 0.8 * CollisionHeight;
		EyeHeight = BaseEyeHeight;
		if (Fatness == 0) //vary monster fatness slightly if at default
			Fatness = 120 + Rand(8) + Rand(8);
	}

	if ( menuname == "" )
		menuname = GetItemName(string(class));

	if (SelectionMesh == "")
		SelectionMesh = string(Mesh);

	// Collective additions
	UpdateFacialTags();

	// Search for a constraint actor
	if ( MovementConstraintActorTag != '' )
		foreach AllActors( class 'Actor', MovementConstraintActor, MovementConstraintActorTag )
			break;
	// Determine whether we're inside the movement actor
	if ( MovementConstraintActor != None )
	{
		bOutsideConstraint = !(  Location.Z < (MovementConstraintActor.Location.Z+MovementConstraintActor.CollisionHeight) &&
								 Location.Z > (MovementConstraintActor.Location.Z-MovementConstraintActor.CollisionHeight) &&
								 Vsize(Location-MovementConstraintActor.Location) < MovementConstraintActor.CollisionRadius );
	}


//	log("bOutsideContraint = "$bOutSideConstraint$"    :"$Self);
}

function UpdateFacialTags()
{
	PhonemeTag = '';
	EyesTag = '';
	EyeBrowsTag = '';
	MouthTag = '';
	// Setup facial animation channels if this is a C3DMesh
	if ( C3DUsesC3DMesh() )
	{
		if ( HasAnim('phonemes') )
			PhonemeTag = C3DPlaySkinAnim();
		if ( HasAnim('blink') )
	 		EyesTag = C3DPlaySkinAnim();
		if ( HasAnim('eyebrows') )
			EyebrowsTag = C3DPlaySkinAnim();
		if ( HasAnim('mouth') )
			MouthTag = C3DPlaySkinAnim();
	}
}

event PostBeginPlay()
{
	Super.PostBeginPlay();
	SplashTime = 0;
}

/* PreSetMovement()
default for walking creature.  Re-implement in subclass
for swimming/flying capability
*/
function PreSetMovement()
{
	if (JumpZ > 0)
		bCanJump = true;
	bCanWalk = true;
	bCanSwim = false;
	bCanFly = false;
	MinHitWall = -0.6;
	if (Intelligence > BRAINS_Reptile)
		bCanOpenDoors = true;
	if (Intelligence == BRAINS_Human)
		bCanDoSpecial = true;
}

//=============================================================================
// Multiskin support
static function SetMultiSkin( actor SkinActor, string SkinName, string FaceName, byte TeamNum )
{
	local Texture NewSkin;

	if(SkinName != "")
	{
		NewSkin = texture(DynamicLoadObject(SkinName, class'Texture'));
		if ( NewSkin != None )
			SkinActor.Skin = NewSkin;
	}
}

static function GetMultiSkin( Actor SkinActor, out string SkinName, out string FaceName )
{
	SkinName = String(SkinActor.Skin);
	FaceName = "";
}

static function bool SetSkinElement(Actor SkinActor, int SkinNo, string SkinName, string DefaultSkinName)
{
	local Texture NewSkin;
	local bool bProscribed;
	local string pkg, MeshName;


	if ( (SkinActor.Level.NetMode != NM_Standalone)
		&& (SkinActor.Level.NetMode != NM_Client)
		&& (DefaultSkinName != "") )
	{
		// make sure that an illegal skin package is not used
		// ignore if already have skins set
		if ( SkinActor.Mesh != None )
			MeshName = SkinActor.GetItemName(string(SkinActor.Mesh));
		else
			MeshName = SkinActor.GetItemName(string(SkinActor.Default.Mesh));
		pkg = Left(SkinName, InStr(SkinName, "."));
		bProscribed = !CheckValidSkinPackage(pkg, MeshName);
		if ( bProscribed )
			log("Attempted to use illegal skin from package "$pkg$" for "$Meshname);
	}

	NewSkin = Texture(DynamicLoadObject(SkinName, class'Texture'));
	if ( NewSkin != None )
	{
		SkinActor.Multiskins[SkinNo] = NewSkin;
		return True;
	}
	else
	{
		log("Failed to load "$SkinName);
		if(DefaultSkinName != "")
		{
			NewSkin = Texture(DynamicLoadObject(DefaultSkinName, class'Texture'));
			SkinActor.Multiskins[SkinNo] = NewSkin;
		}
		return False;
	}
}

//=============================================================================
// Replication
function InitPlayerReplicationInfo()
{
	if (PlayerReplicationInfo.PlayerName == "")
		PlayerReplicationInfo.PlayerName = class'GameInfo'.Default.DefaultPlayerName;
}

//=============================================================================
// Animation playing - should be implemented in subclass,
//
// PlayWaiting, PlayRunning, and PlayGutHit, PlayMovingAttack (if used)
// and PlayDying are required to be implemented in the subclass

function PlayRunning()
{
	////log("Error - PlayRunning should be implemented in subclass of"@class);
}

function PlayWalking()
{
	PlayRunning();
}

function PlayWaiting()
{
	////log("Error - PlayWaiting should be implemented in subclass");
}

function PlayMovingAttack()
{
	////log("Error - PlayMovingAttack should be implemented in subclass");
	//Note - must restart attack timer when done with moving attack
	PlayRunning();
}

function PlayWaitingAmbush()
{
	PlayWaiting();
}

function TweenToFighter(float tweentime)
{
}

function TweenToRunning(float tweentime)
{
	TweenToFighter(0.1);
}

function TweenToWalking(float tweentime)
{
	TweenToRunning(tweentime);
}

function TweenToPatrolStop(float tweentime)
{
	TweenToFighter(tweentime);
}

function TweenToWaiting(float tweentime)
{
	TweenToFighter(tweentime);
}

function PlayThreatening()
{
	TweenToFighter(0.1);
}

function PlayPatrolStop()
{
	PlayWaiting();
}

function PlayTurning()
{
	TweenToFighter(0.1);
}

function PlayBigDeath(name DamageType);
function PlayHeadDeath(name DamageType);
function PlayLeftDeath(name DamageType);
function PlayRightDeath(name DamageType);
function PlayGutDeath(name DamageType);

function PlayDying(name DamageType, vector HitLoc)
{
	local vector X,Y,Z, HitVec, HitVec2D;
	local float dotp;

	if ( Velocity.Z > 250 )
	{
		PlayBigDeath(DamageType);
		return;
	}

	if ( DamageType == 'Decapitated' )
	{
		PlayHeadDeath(DamageType);
		return;
	}

	GetAxes(Rotation,X,Y,Z);
	X.Z = 0;
	HitVec = Normal(HitLoc - Location);
	HitVec2D= HitVec;
	HitVec2D.Z = 0;
	dotp = HitVec2D dot X;

	//first check for head hit
	if ( HitLoc.Z - Location.Z > 0.5 * CollisionHeight )
	{
		if (dotp > 0)
			PlayHeadDeath(DamageType);
		else
			PlayGutDeath(DamageType);
		return;
	}

	if (dotp > 0.71) //then hit in front
		PlayGutDeath(DamageType);
	else
	{
		dotp = HitVec dot Y;
		if (dotp > 0.0)
			PlayLeftDeath(DamageType);
		else
			PlayRightDeath(DamageType);
	}
}

function PlayGutHit(float tweentime)
{
	log("Error - play gut hit must be implemented in subclass of"@class);
}

function PlayHeadHit(float tweentime)
{
	PlayGutHit(tweentime);
}

function PlayLeftHit(float tweentime)
{
	PlayGutHit(tweentime);
}

function PlayRightHit(float tweentime)
{
	PlayGutHit(tweentime);
}

function FireWeapon();

/* TraceShot - used by instant hit weapons, and monsters
*/
function actor TraceShot(out vector HitLocation, out vector HitNormal, vector EndTrace, vector StartTrace)
{
	local Actor A, Other;
	
	ForEach TraceActors( class'Actor', A, HitLocation, HitNormal, EndTrace, StartTrace)
	{
		if ( Pawn(A) != None )
		{
			if ( (A != self) && Pawn(A).AdjustHitLocation( HitLocation, EndTrace - StartTrace) )
				Other = A;
		}
		else if ( (A == Level) || (Mover(A) != None) || A.bProjTarget || (A.bBlockPlayers && A.bBlockActors) )
			Other = A;

		if ( Other != None )
			break;
	}
	return Other;
}

/* Adjust hit location - adjusts the hit location in for pawns, and returns
true if it was really a hit, and false if not (for ducking, etc.)
*/
simulated function bool AdjustHitLocation(out vector HitLocation, vector TraceDir, optional out vector TrueLocation, optional out float TrueCollisionHeight )
{
	local float adjZ, maxZ;

	TrueLocation = Location;
	TrueCollisionHeight = CollisionHeight;

	TraceDir = Normal(TraceDir);
	HitLocation = HitLocation + 0.4 * CollisionRadius * TraceDir;

	if ( HasAnim(AnimSequence) && (GetAnimGroup(AnimSequence) == 'Ducking') && (AnimFrame > -0.03) )
	{
		maxZ = Location.Z + 0.25 * CollisionHeight;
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
	}
	return true;
}

function PlayTakeHit(float tweentime, vector HitLoc, int damage)
{
	local vector X,Y,Z, HitVec, HitVec2D;
	local float dotp;

	GetAxes(Rotation,X,Y,Z);
	X.Z = 0;
	HitVec = Normal(HitLoc - Location);
	HitVec2D= HitVec;
	HitVec2D.Z = 0;
	dotp = HitVec2D dot X;

	//first check for head hit
	if ( HitLoc.Z - Location.Z > 0.5 * CollisionHeight )
	{
		if (dotp > 0)
			PlayHeadHit(tweentime);
		else
			PlayGutHit(tweentime);
		return;
	}

	if (dotp > 0.71) //then hit in front
		PlayGutHit( tweentime);
	else if (dotp < -0.71) // then hit in back
		PlayHeadHit(tweentime);
	else
	{
		dotp = HitVec dot Y;
		if (dotp > 0.0)
			PlayLeftHit(tweentime);
		else
			PlayRightHit(tweentime);
	}
}

function PlayVictoryDance()
{
	TweenToFighter(0.1);
}

function PlayOutOfWater()
{
	TweenToFalling();
}

function PlayDive();
function TweenToFalling();
function PlayInAir();
function PlayDuck();
function PlayCrawling();

function PlayLanded(float impactVel)
{
	local float landVol;
	//default - do nothing (keep playing existing animation)
	landVol = impactVel/JumpZ;
	landVol = 0.005 * Mass * landVol * landVol;
	PlaySound(Land, SLOT_Interact, FMin(20, landVol));
}

function PlayFiring();
function PlayWeaponSwitch(Weapon NewWeapon);
function TweenToSwimming(float tweentime);


//-----------------------------------------------------------------------------
// Sound functions
function PlayTakeHitSound(int Damage, name damageType, int Mult)
{
	if ( Level.TimeSeconds - LastPainSound < 0.25 )
		return;

	if (HitSound1 == None)return;
	LastPainSound = Level.TimeSeconds;
	if (FRand() < 0.5)
		PlaySound(HitSound1, SLOT_Pain, FMax(Mult * TransientSoundVolume, Mult * 2.0));
	else
		PlaySound(HitSound2, SLOT_Pain, FMax(Mult * TransientSoundVolume, Mult * 2.0));
}

function Gasp();

function DropDecoration()
{
	if (CarriedDecoration != None)
	{
		CarriedDecoration.bWasCarried = true;
		CarriedDecoration.SetBase(None);
		CarriedDecoration.SetPhysics(PHYS_Falling);
		CarriedDecoration.Velocity = Velocity + 10 * VRand();
		CarriedDecoration.Instigator = self;
		CarriedDecoration = None;
	}
}

function GrabDecoration()
{
	local vector lookDir, HitLocation, HitNormal, T1, T2, extent;
	local actor HitActor;

	if ( carriedDecoration == None )
	{
		//first trace to find it
		lookDir = vector(Rotation);
		lookDir.Z = 0;
		T1 = Location + BaseEyeHeight * vect(0,0,1) + lookDir * 0.8 * CollisionRadius;
		T2 = T1 + lookDir * 1.2 * CollisionRadius;
		HitActor = Trace(HitLocation, HitNormal, T2, T1, true);
		if ( HitActor == None )
		{
			T1 = T2 - (BaseEyeHeight + CollisionHeight - 2) * vect(0,0,1);
			HitActor = Trace(HitLocation, HitNormal, T1, T2, true);
		}
		else if ( HitActor == Level )
		{
			T2 = HitLocation - lookDir;
			T1 = T2 - (BaseEyeHeight + CollisionHeight - 2) * vect(0,0,1);
			HitActor = Trace(HitLocation, HitNormal, T1, T2, true);
		}
		if ( (HitActor == None) || (HitActor == Level) )
		{
			extent.X = CollisionRadius;
			extent.Y = CollisionRadius;
			extent.Z = CollisionHeight;
			HitActor = Trace(HitLocation, HitNormal, Location + lookDir * 1.2 * CollisionRadius, Location, true, extent);
		}

		if ( Mover(HitActor) != None )
		{
			if ( Mover(HitActor).bUseTriggered )
				HitActor.Trigger( self, self );
		}
		else if ( (Decoration(HitActor) != None)  && ((weapon == None) || (weapon.Mass < 20)) )
		{
			CarriedDecoration = Decoration(HitActor);
			if ( !CarriedDecoration.bPushable || (CarriedDecoration.Mass > 40)
				|| (CarriedDecoration.StandingCount > 0) )
			{
				CarriedDecoration = None;
				return;
			}
			lookDir.Z = 0;
			if ( CarriedDecoration.SetLocation(Location + (0.5 * CollisionRadius + CarriedDecoration.CollisionRadius) * lookDir) )
			{
				CarriedDecoration.SetPhysics(PHYS_None);
				CarriedDecoration.SetBase(self);
			}
			else
				CarriedDecoration = None;
		}
	}
}

function StopFiring();

function ShakeView( float shaketime, float RollMag, float vertmag);

function TakeFallingDamage()
{
	if (Velocity.Z < -1.4 * JumpZ)
	{
		MakeNoise(-0.5 * Velocity.Z/(FMax(JumpZ, 150.0)));
		if (Velocity.Z <= -750 - JumpZ)
		{
			if ( (Velocity.Z < -1650 - JumpZ) && (ReducedDamageType != 'All') )
				TakeDamage(1000, None, Location, vect(0,0,0), 'Fell');
			else if ( Role == ROLE_Authority )
				TakeDamage(-0.15 * (Velocity.Z + 700 + JumpZ), None, Location, vect(0,0,0), 'Fell');
			ShakeView(0.175 - 0.00007 * Velocity.Z, -0.85 * Velocity.Z, -0.002 * Velocity.Z);
		}
	}
	else if ( Velocity.Z > 0.5 * Default.JumpZ )
		MakeNoise(0.35);
}

/* AdjustAim()
ScriptedPawn version does adjustment for non-controlled pawns.
PlayerPawn version does the adjustment for player aiming help.
Only adjusts aiming at pawns
allows more error in Z direction (full as defined by AutoAim - only half that difference for XY)
*/

function rotator AdjustAim(float projSpeed, vector projStart, int aimerror, bool bLeadTarget, bool bWarnTarget)
{
	return ViewRotation;
}

function rotator AdjustToss(float projSpeed, vector projStart, int aimerror, bool bLeadTarget, bool bWarnTarget)
{
	return ViewRotation;
}

function WarnTarget(Pawn shooter, float projSpeed, vector FireDir)
{
	// AI controlled creatures may duck
	// if not falling, and projectile time is long enough
	// often pick opposite to current direction (relative to shooter axis)
}

function SetMovementPhysics()
{
	//implemented in sub-class
}

function PlayHit(float Damage, vector HitLocation, name damageType, vector Momentum)
{
}

function PlayDeathHit(float Damage, vector HitLocation, name damageType, vector Momentum)
{
}

function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation, 
						Vector momentum, name damageType)
{
	local int actualDamage;
	local bool bAlreadyDead;

	if ( Role < ROLE_Authority )
	{
		log(self$" client damage type "$damageType$" by "$instigatedBy);
		return;
	}

	//log(self@"take damage in state"@GetStateName());
	bAlreadyDead = (Health <= 0);

	if (Physics == PHYS_None)
		SetMovementPhysics();
	if (Physics == PHYS_Walking)
		momentum.Z = FMax(momentum.Z, 0.4 * VSize(momentum));
	if ( instigatedBy == self )
		momentum *= 0.6;
	momentum = momentum/Mass;
	AddVelocity( momentum ); 

	actualDamage = Level.Game.ReduceDamage(Damage, DamageType, self, Pawn(instigatedBy));
	if ( bIsPlayer )
	{
		if (ReducedDamageType == 'All') //God mode
			actualDamage = 0;
		else if (Inventory != None) //then check if carrying armor
			actualDamage = Inventory.ReduceDamage(actualDamage, DamageType, HitLocation);
		else
			actualDamage = Damage;
	}
	else if ( (InstigatedBy != None) &&
				(InstigatedBy.IsA(Class.Name) || self.IsA(InstigatedBy.Class.Name)) )
		ActualDamage = ActualDamage * FMin(1 - ReducedDamagePct, 0.35);
	else if ( (ReducedDamageType == 'All') ||
		((ReducedDamageType != '') && (ReducedDamageType == damageType)) )
		actualDamage = float(actualDamage) * (1 - ReducedDamagePct);
	
	Health -= actualDamage;
	if (CarriedDecoration != None)
		DropDecoration();
	if ( HitLocation == vect(0,0,0) )
		HitLocation = Location;
	if (Health > 0)
	{
		if ( (instigatedBy != None) && (instigatedBy != Self) )
			damageAttitudeTo(Pawn(instigatedBy));
		PlayHit(actualDamage, hitLocation, damageType, Momentum);
	}
	else if ( !bAlreadyDead )
	{
		//log(self$" died");
		NextState = '';
		PlayDeathHit(actualDamage, hitLocation, damageType, Momentum);
		if ( actualDamage > mass )
			Health = -1 * actualDamage;
		if ( (instigatedBy != None) && (instigatedBy != Self) )
			damageAttitudeTo(Pawn(instigatedBy));
		Died(instigatedBy, damageType, HitLocation);
	}
/*
	else
	{
		//Warn(self$" took regular damage "$damagetype$" from "$instigator$" while already dead");
		// SpawnGibbedCarcass();
		if ( bIsPlayer )
		{
			HidePlayer();
			GotoState('Dying');
		}
		else
			Destroy();
	}
*/
	MakeNoise(1.0); 
}

function Died(Actor Killer, name damageType, vector HitLocation)
{
	local pawn OtherPawn;
	local actor A;

	if ( bDeleteMe )
		return; //already destroyed
	Health = Min(0, Health);
	for ( OtherPawn=Level.PawnList; OtherPawn!=None; OtherPawn=OtherPawn.nextPawn )
		OtherPawn.Killed(Killer, self, damageType);
	if ( CarriedDecoration != None )
		DropDecoration();
	level.game.Killed(Killer, self, damageType);
	//log(class$" dying");
	if( Event != '' )
		foreach AllActors( class 'Actor', A, Event )
			A.Trigger( Self, Pawn(Killer) );
	Level.Game.DiscardInventory(self);
	Velocity.Z *= 1.3;
/*
	if ( Gibbed(damageType) )
	{
		SpawnGibbedCarcass();
		if ( bIsPlayer )
			HidePlayer();
		else
			Destroy();
	}
*/
	PlayDying(DamageType, HitLocation);
	if ( Level.Game.bGameEnded )
		return;
	if ( RemoteRole == ROLE_AutonomousProxy )
		ClientDying(DamageType, HitLocation);
	GotoState('Dying');
}

function bool Gibbed(name damageType)
{
	return false;
}

function Carcass SpawnCarcass()
{
	log(self$" should never call base spawncarcass");
	return None;
}

function SpawnGibbedCarcass()
{
}

function HidePlayer()
{
	SetCollision(false, false, false);
	TweenToFighter(0.01);
	bHidden = true;
}

event HearNoise( float Loudness, Actor NoiseMaker);
event SeePlayer( actor Seen );
event UpdateEyeHeight( float DeltaTime );
event EnemyNotVisible();

function Killed(Actor Killer, pawn Other, name damageType)
{
	if ( Enemy == Other )
		Enemy = None;
}

//Typically implemented in subclass
function string KillMessage( name damageType, pawn Other )
{
	local string message;

	message = Level.Game.CreatureKillMessage(damageType, Other);
	return (message$namearticle$menuname);
}

function damageAttitudeTo(pawn Other);

function Falling()
	{
		//SetPhysics(PHYS_Falling); //Note - physics changes type to PHYS_Falling by default
		//log(class$" Falling");
		PlayInAir();
	}

// Pawn interface called while PHYS_Walking and PHYS_Swimming to update the pawn with
// the latest information about the walk surface -- added by Legend on 1/31/1999
event WalkTexture( texture Texture, vector StepLocation, vector StepNormal );
//LEGEND:end

event Landed(vector HitNormal)
{
	SetMovementPhysics();
	if ( !IsAnimating() )
		PlayLanded(Velocity.Z);
	if (Velocity.Z < -1.4 * JumpZ)
		MakeNoise(-0.5 * Velocity.Z/(FMax(JumpZ, 150.0)));
	bJustLanded = true;
}

event FootZoneChange(ZoneInfo newFootZone)
{
	local actor HitActor;
	local vector HitNormal, HitLocation;
	local float splashSize;
	local actor splash;

	if ( Level.NetMode == NM_Client )
		return;
	if ( Level.TimeSeconds - SplashTime > 0.25 )
	{
		SplashTime = Level.TimeSeconds;
		if (Physics == PHYS_Falling)
			MakeNoise(1.0);
		else
			MakeNoise(0.3);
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

event HeadZoneChange(ZoneInfo newHeadZone)
{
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

event SpeechTimer();

//Pain timer just expired.
//Check what zone I'm in (and which parts are)
//based on that cause damage, and reset PainTime

event PainTimer()
{
	local float depth;

	//log("Pain Timer");
	if ( (Health < 0) || (Level.NetMode == NM_Client) )
		return;

	if ( FootRegion.Zone.bPainZone )
	{
		FootRegion.Zone.HurtingPawn( self );

		depth = 0.4;
		if (Region.Zone.bPainZone)
			depth += 0.4;
		if (HeadRegion.Zone.bPainZone)
			depth += 0.2;

		if (FootRegion.Zone.DamagePerSec > 0)
		{
			if ( IsA('PlayerPawn') )
				Level.Game.SpecialDamageString = FootRegion.Zone.DamageString;
			// ctv - make instigator self
			TakeDamage(int(float(FootRegion.Zone.DamagePerSec) * depth), FootRegion.Zone, Location, vect(0,0,0), FootRegion.Zone.DamageType); 
		}
		else if ( Health < Default.Health )
			Health = Min(Default.Health, Health - depth * FootRegion.Zone.DamagePerSec);

		if (Health > 0)
			PainTime = 1.0;
	}
	else if ( HeadRegion.Zone.bWaterZone )
	{
		HeadRegion.Zone.HurtingPawn( self );

		// make instigator self
		TakeDamage(5, HeadRegion.Zone, Location + CollisionHeight * vect(0,0,0.5), vect(0,0,0), 'Drowned');
		if ( Health > 0 )
			PainTime = 2.0;
	}
}

function bool CheckWaterJump(out vector WallNormal)
{
	local actor HitActor;
	local vector HitLocation, HitNormal, checkpoint, start, checkNorm, Extent;

	if (CarriedDecoration != None)
		return false;
	checkpoint = vector(Rotation);
	checkpoint.Z = 0.0;
	checkNorm = Normal(checkpoint);
	checkPoint = Location + CollisionRadius * checkNorm;
	Extent = CollisionRadius * vect(1,1,0);
	Extent.Z = CollisionHeight;
	HitActor = Trace(HitLocation, HitNormal, checkpoint, Location, true, Extent);
	if ( (HitActor != None) && (Pawn(HitActor) == None) )
	{
		WallNormal = -1 * HitNormal;
		start = Location;
		start.Z += 1.1 * MaxStepHeight;
		checkPoint = start + 2 * CollisionRadius * checkNorm;
		HitActor = Trace(HitLocation, HitNormal, checkpoint, start, true);
		if (HitActor == None)
			return true;
	}

	return false;
}

exec function bool SwitchToBestWeapon()
{
	local float rating;
	local int usealt;

	if ( Inventory == None )
		return false;

	PendingWeapon = Inventory.RecommendWeapon(rating, usealt);

	if ( PendingWeapon == None )
		return false;

	if ( Weapon == None )
		ChangedWeapon();
	if ( Weapon != PendingWeapon )
		Weapon.PutDown();

	return (usealt > 0);
}

State Dying
{
ignores SeePlayer, EnemyNotVisible, HearNoise, KilledBy, Trigger, Bump, HitWall, HeadZoneChange, FootZoneChange, ZoneChange, Falling, WarnTarget, Died, LongFall, PainTimer;

	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation, 
							Vector momentum, name damageType)
	{
		if ( bDeleteMe )
			return;
		Health = Health - Damage;
		Momentum = Momentum/Mass;
		AddVelocity( momentum );
/*		
		if ( !bHidden && Gibbed(damageType) )
		{
			bHidden = true;
			SpawnGibbedCarcass();
			if ( bIsPlayer )
				HidePlayer();
			else
				Destroy();
		}
*/
	}

	function Timer()
	{
		if ( !bHidden )
		{
			bHidden = true;
			SpawnCarcass();
			if ( bIsPlayer )
				HidePlayer();
			else
				Destroy();
		}
	}

	event Landed(vector HitNormal)
	{
		SetPhysics(PHYS_None);
	}

	function BeginState()
	{
		SetTimer(0.3, false);
	}
}

state GameEnded
{
ignores SeePlayer, HearNoise, KilledBy, Bump, HitWall, HeadZoneChange, FootZoneChange, ZoneChange, Falling, TakeDamage, WarnTarget, Died;

	function BeginState()
	{
		SetPhysics(PHYS_None);
		HidePlayer();
	}
}

//**********************************************************************************
//	Collective Additions
//**********************************************************************************

event bool CanIEnterMovementConstraint()
{
	local vector WallDir;

	if ( !bKeepInsideCollisionCylinder )
	{
		WallDir = Normal(Location-MovementConstraintActor.Location);
		HitWall( WallDir, MovementConstraintActor );
		return false;
	}
	return true;
}

event bool CanIExitMovementConstraint()
{
	local vector WallDir;

	if ( bKeepInsideCollisionCylinder )
	{
		WallDir = Normal(MovementConstraintActor.Location-Location);
		HitWall( WallDir, MovementConstraintActor );
		return false;
	}
	return true;
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		ClearOutEnvironmentLists
//	Purpose:		To Reset all lists used for environment making decisions
//	Parameters:		none
//	Return Val:		none
//	Date:			8/2/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function ClearOutEnvironmentLists()
{
	ClearOutEnemyList();
	ClearOutActorList();
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		ClearOutEnemyList
//	Purpose:		To Reset the Enemy List
//	Parameters:		none
//	Return Val:		none
//	Date:			8/2/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function ClearOutEnemyList()
{
	local int x;

	for ( x = 0; x < 10; x++ )
	{
		EnemyList[x].Item = None;
		EnemyList[x].bHated = 0;
		EnemyList[x].bAttackedMe = 0;
		EnemyList[x].numTimesHitMe = 0;
		EnemyList[x].Priority = 0;
		EnemyList[x].TimeStamp = 0;
	}
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		ClearOutActorList
//	Purpose:		To Reset the Actor List
//	Parameters:		none
//	Return Val:		none
//	Date:			8/2/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function ClearOutActorList()
{
	local int x;

	for ( x = 0; x < 10; x++ )
	{
		ActorList[x].Item = None;
		ActorList[x].bAttackedme = 0;
		ActorList[x].TimeStamp = 0;
	}

}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		ScanForActors
//	Purpose:		To get a list of all actors that are visible and in the area
//	Parameters:		optional float, sightradius, the radius of the search
//	Return Val:		none
//	Date:			7/24/99
//	Version:		1.0
//	Note:			function only refreshes the list after at least 1 second of real time has passed
////////////////////////////////////////////////////////////////////////////////////
function ScanForActors( optional float SightRadius )
{
	local Actor		A;
	local int		x;
	local Vector	HitNormal, HitLocation, outVect;
	local Actor		HitActor;

	x = 0;

	if ( SightRadius <= 0 )
		SightRadius = Self.SightRadius;

	if ( ScanActorsTime + 1.0 + FRand() < Level.TimeSeconds )
	{
		ClearOutActorList();

		ScanActorsTime = Level.TimeSeconds;
		ForEach RadiusActors( class'Actor', A, SightRadius )
		{
			if ( A.IsA('Pawn') || A.IsA('Inventory') || A.IsA('Decoration') )
			{		
//<NOTE>MIA - Original Condition, prior to C++ code change
//				if ( InFieldOfView(A, Self, Self.SightRadius, Self.cosFOV, , 7) != 0 )
				if ( CheckFOV(self.Location, Self.Rotation, Instigator, SightRadius, cosFOV, outVect) > 0.0 )
				{
					if ( x <= 9  &&  A!=Self )
					{
						ActorList[x].Item = A;
						ActorList[x].bAttackedMe = 0;
						ActorList[x].TimeStamp = Level.TimeSeconds;
						x++;	
					}
				}
			}
		}
	}

	//debug
//	if ( self.IsA('DS9_PawnAI') )
//	{
//		for( x = 0; x < 10; x++ )
//		{
//			log("AI : ScanForActors(), done, ActorList["$x$"] = "$ActorList[x].Item$"  self="$self);
//		}
//	}
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		ValidateEnemyList
//	Purpose:		To clean up the Enemy List, to remove obsolete entries
//	Parameters:		none
//	Return Val:		none
//	Date:			8/09/99
//	Version:		1.0
//	Note:			function only refreshes the list after at least 2 second of real time has passed
////////////////////////////////////////////////////////////////////////////////////
function ValidateEnemyList()
{
	local int	x;
	local bool	bClearEntry;

	// only allow this to happen after 2 seconds of time have passed
	if ( ValEnemyListTime + 2.0 + Frand() < Level.TimeSeconds )
	{
		ValEnemyListTime = Level.TimeSeconds;

		for ( x = 0; x < 10; x++ )
		{
			if ( EnemyList[x].Item != None )
			{
				bClearEntry = FALSE;

				// remove "dead" actors from the list
				if ( EnemyList[x].Item.IsA('Pawn') && Pawn(EnemyList[x].Item).Health <= 0 )
				{
					bClearEntry = TRUE;
				}
			
				// remove actors that are too far away
				if ( VSize(EnemyList[x].Item.Location - Location) > sightradius )
				{
					bClearEntry = TRUE;
				}

				if ( bClearEntry )
				{
					EnemyList[x].Item = None;
					EnemyList[x].bHated = 0;
					EnemyList[x].bAttackedMe = 0;
					EnemyList[x].numTimesHitMe = 0;
					EnemyList[x].Priority = 0;
					EnemyList[x].TimeStamp = 0;
				}
			}
		}
	}
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		RemoveFromEnemyList
//	Purpose:		Removes an enemy from the list
//	Parameters:		Pawn,  the enemy to be removed
//	Return Val:		bool .. True if enemy was removed from list
//							False if no enemy was removed, reason=OldEnemy was not in
//								list to begin with
//	Date:			12/28/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool RemoveFromEnemyList( Actor OldEnemy )
{
	local int	x;

	for ( x = 0; x < 10; x++ )
	{
		if ( EnemyList[x].Item == OldEnemy )
		{
			EnemyList[x].Item = None;
			EnemyList[x].numTimesHitMe = 0;
			EnemyList[x].bHated = 0;
			EnemyList[x].Priority = 0;
			EnemyList[x].bAttackedMe = 0;
			EnemyList[x].TimeStamp = Level.TimeSeconds;
			return(TRUE);
		}
	}

	// enemy was not in the list
	return(FALSE);
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		IsActorAnEnemy
//	Purpose:		Checks to see if it is a valid enemy
//	Parameters:		Actor, the potential enemy
//	Return Val:		bool
//	Date:			1/5/00
//	Version:		1.0
//	Note:			Dummy function, Overriden in CTVE_Pawn
////////////////////////////////////////////////////////////////////////////////////
event bool IsActorAnEnemy( Actor PotentialEnemy )
{
//	log("AI : IsActorAnEnemy(), DUMMY FUNCTION CALL "$Self);

	return(FALSE);
} 


////////////////////////////////////////////////////////////////////////////////////
//	Function:		AddEnemyToList
//	Purpose:		To add an enemy to the enemy list that wasn't added from the ActorList
//	Parameters:		Pawn,  the enemy to be added
//	Return Val:		none
//	Date:			7/30/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function AddToEnemyList( Actor NewEnemy )
{
	local int x, slot;
	local bool bFoundSlot;
	local int lowestPriority;

	lowestPriority = 10;
	bFoundSlot = FALSE;

	if ( !IsActorAnEnemy(NewEnemy) )
		return;

	For( x = 0; x < 10; x++ )
	{
		if ( EnemyList[x].Item == NewEnemy )	// enemy is already in list
			return;

		if ( EnemyList[x].Item == None )
		{
			EnemyList[x].Item = NewEnemy;
			EnemyList[x].numTimesHitMe = 1;
			EnemyList[x].bHated = 0;
			EnemyList[x].Priority = 0;
			EnemyList[x].bAttackedMe = 1;
			EnemyList[x].TimeStamp = Level.TimeSeconds;
			bfoundSlot = TRUE;
			break;
		}
	}

	slot = 0;
	if ( !bFoundSlot )
	{
		// find the one with the lowest priority and remove it
		for ( x = 0; x < 10; x++ )
		{
			if ( EnemyList[x].Priority < lowestPriority )
			{
				lowestPriority = EnemyList[x].Priority;
				slot = x;
			}
		}

		EnemyList[slot].Item = NewEnemy;
		EnemyList[slot].numTimesHitMe = 1;
		EnemyList[slot].bHated = 0;
		EnemyList[slot].Priority = 0;
		EnemyList[slot].bAttackedMe = 1;
		EnemyList[slot].TimeStamp = Level.TimeSeconds;
	}
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		C3DSpeechEvent
//	Purpose:		Receives speech events when playing sounds with embedded phoneme data.
//	Parameters:		Index of mouth shape and an associated weight. 
//	Return Val:		none
//	Date:			5/9/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
event C3DSpeechEvent( int MouthShape, float Weight )
{
//	log("SE: " $self $" MS: " $MouthShape $" WE: " $Weight );

	TalkFrame = MouthShape * 0.033;
	if ( PhonemeTag != '' )
		C3DTweenSkinAnimDelay( PhonemeTag, 'phonemes', TalkFrame, 1.0, 0.1 );

	if ( Weight == 0.0 )
	{
//		FacialExpression = FEX_Normal;
/*
		// Temporary test code
		switch( Rand(10) )
		{
			case 0:
				FacialExpression = FEX_Normal;
				break;
			case 1:
				FacialExpression = FEX_Angry;
				break;
			case 2:
				FacialExpression = FEX_Happy;
				break;
			case 3:
				FacialExpression = FEX_Surprise;
				break;
			case 4:
				FacialExpression = FEX_Wince;
				break;
			case 5:
				FacialExpression = FEX_Laughing;
				break;
			case 6:
				FacialExpression = FEX_Determined;
				break;
			case 7:
				FacialExpression = FEX_Ouch;
				break;
			case 8:
				FacialExpression = FEX_Dead;
				break;
			case 9:
				FacialExpression = FEX_FearScream;
				break;
			case 10:
				FacialExpression = FEX_HateScream;
				break;
		}
		log("FE: " $FacialExpression );
*/
	}
	// Random chance of altering talk-head rotator
	else if ( Level.TimeSeconds > TalkTimer && FRand() < 0.4 )
	{
		TalkRotator.Roll = 500 + Rand(800);
		if ( FRand() > 0.5 )
			TalkRotator.Roll *= -1;
		if ( FRand() < 0.5 )
		{
			TalkRotator.Yaw = 500 + Rand(700);
			if ( FRand() > 0.5 )
				TalkRotator.Yaw *= -1;
		}
		if ( FRand() < 0.2 )
		{
			TalkRotator.Pitch = 500 + Rand(500);
			if ( FRand() > 0.5 )
				TalkRotator.Pitch *= -1;
		}
		TalkTimer = Level.TimeSeconds + 0.2; // Minimum 0.2 of a seconds before altering again (stop twitching)
	}
}

/*
var float TalkFrame;
var float EyeFrame, EyeTimer;
var float BrowFrame, BrowTimer;
var float HeadTargetTimer;
if ( HasAnim('phonemes') )
	MouthTag = C3DPlaySkinAnim();
if ( HasAnim('blink') )
	EyesTag = C3DPlaySkinAnim();
if ( HasAnim('eyebrows') )
	EyebrowsTag = C3DPlaySkinAnim();
*/


//--------------------------
function UpdateHeadPosition( optional bool bForceUseBone )
//--------------------------
{
	local rotator Dummy;

//	log(self $" ************ Update Head");

	if ( self == Level.Talker || self == Level.Listener || bIsPlayer || ( ( self == Level.Player.HeadTarget || bForceUseBone ) && C3DIsBoned() && C3DDoesBoneExist('Bip01_Head') ) )
	{
		C3DGetJointWorldPos( 'Bip01_Head', HeadPosition, Dummy );
	}
	else
	{
		HeadPosition = Location;
		if ( Health <= 0 )
			HeadPosition.Z -= CollisionHeight * 0.85;
		else
			HeadPosition.Z += CollisionHeight * 0.85;
	}
}

//--------------------------
// DS9-on-469e: the head and face rolled their dice once a frame (FRand() < Odds), so the faster the frame rate, the more often
// characters blinked, furrowed their brows and dropped the talking roll (at 90 fps three times as often as at 30). Here the odds
// a frame at 30 fps (DS9Settings.bBlinkAt30, the default; Options > Video "Blinking at 30 FPS") or at 60 fps are the same odds a
// second at any frame rate: 1 - (1 - Odds) ^ (rate x the frame's time, LevelInfo.DeltaTime).
final function bool FrameOdds( float Odds )
{
	local float Rate;

	Rate = 60.0;
	if ( class'DS9Settings'.default.bBlinkAt30 )
		Rate = 30.0;
	return FRand() < 1.0 - (1.0 - Odds) ** (Rate * Level.DeltaTime);
}

event UpdateHeadAnimation()
//--------------------------
{
	local float	Latency, Weight, BestWeight, TestValue, NewCosFOV;
	local vector HeadPos, NosePos, EyePos, TargetPos, LookVector, EyeVector;
	local rotator Rot, BoneRot;
	local actor A;
	local pawn P, BestPawn, Talker, Listener;
	local bool bHeadTrack, bOldBlockActors, bCinematic, bVoiceOver;
	local name LineType;

	// Don't update if dormant
	if ( bForceStasis || LastRenderTime < (Level.TimeSeconds - 4.0) )
	{
		HeadTarget = None;
		HeadRotator = rot(0,0,0);
		return;
	}

	// Update the head position (for other pawns as much as myself)
	UpdateHeadPosition();

	// Don't update if not a collective pawn or has no head!
	if ( (!bIsPlayer && !IsA('CTVE_Pawn')) || Speaker_Tag == '' || (!bIsPlayer && CTVE_Pawn(self).RaceType == 'Grigari') )
		return;
	
	// Depending upon whether we're real-time or a cinemtaic, we alter head tracking
	LineType = Level.CurrentLineType;
	bCinematic = LineType == 'CIN';
	bVoiceOver = (Level.CurrentLineFlags & (16+32)) != 0 || LineType == 'HAL' || LineType == 'HOP' || LineType == 'HBO' || LineType == 'HCL';

	if ( !bVoiceOver && ( (self != Level.Talker /*&& !bCinematic*/) || ( Level.Listener != None && (self == Level.Talker || self == Level.Listener) )) )
	{
//		log(self $" - HEAD TRACKING 1");
		bHeadTrack = true;
		Talker = Level.Talker;
		Listener = Level.Listener;
	}

	if ( (Health > 0 && !bHidden) || (bBehindView && !bIsPlayer) )
	{
		// Get best head target?
		if ( bHeadTrack && !bHidden &&
			 ( (HeadTarget == None && HeadTargetTimer < Level.TimeSeconds) ||
			   (Talker != None && HeadTarget != Talker && VSize(Location-Talker.Location) < 600.0) ) )
		{
			foreach RadiusPawns( None, A, 800 )
			{
				P = Pawn(A);
				// Pick a target occasionally ( every three seconds or so, unless player or a talking pawn, or I'm talking, then check now )
				if ( P != self && !P.bHidden && (P.bIsPlayer || P == Talker || self == Talker || P == Enemy || (!P.bForceStasis && FRand() < 0.2)) )
				{
					// Base weight on distance
					Weight = VSize( Location - P.Location );
					if ( Weight < 800.0 )
					{
						Weight = 800.0 - Weight;
						// Favour a talker or an enemy, or make talker look at listener
						if ( P == Talker || P == Enemy || (self == Talker && P == Listener) )
							Weight *= 10.0;
//						if ( bIsPlayer )
//							log(self $" - 1 - " $P $" - Weight: " $Weight );
						// If weight is already worse than the best, don't bother FOV checking
						if ( Weight > BestWeight )
						{
							if ( !bCinematic || (self != Talker && self != Listener) )
							{
								// Use a 190' FOV if either is talking
								if ( self == Talker || P == Talker )
									NewCosFOV = -0.1;
								else
									NewCosFOV = cosFOV;
								// Multiply weight by visibility
								if ( P.bCollideActors )
									Weight *= CheckFOV( HeadPosition, Rotation, P, fmin(800.0,SightRadius), NewCosFOV, LookVector, false, false, P.HeadPosition.Z - P.Location.Z );
								else
								{
									P.SetCollision( true );
									Weight *= CheckFOV( HeadPosition, Rotation, P, fmin(800.0,SightRadius), NewCosFOV, LookVector, false, false, P.HeadPosition.Z - P.Location.Z );
									P.SetCollision( false );
								}
							}
//							if ( bIsPlayer )
//								log(self $" - 2 - " $P $" - Weight: " $Weight $" SR: " $SightRadius $" Cos: " $NewCosFOV $" HP: " $HeadPos );
							if ( Weight > 0.0 )
							{
								// Help out the AI by adding player to the pawns actor list
								if ( P.bIsPlayer )
									CTVE_Pawn(self).AddToActorList2( P );
								// If this is the best yet, remember it
								if ( Weight > BestWeight )
								{
									BestWeight = Weight;
									BestPawn = P;
								}
							}
						}
					}
				}
			}
		}
	
//		if ( !bIsPlayer )
//			log(self $" - 0 LT: " $Level.TimeSeconds $"HTT: " $HeadTargetTimer $"HT: " $HeadTarget $"LTK: " $Level.Talker $" BP: " $BestPawn );

		// If we found a best pawn, set to look at it for a little while
		if ( BestPawn != None && BestPawn != HeadTarget && ( Level.Talker == None || ( BestPawn == Level.Talker || BestPawn == Level.Listener ) ) )
		{
			HeadTarget = BestPawn;
			HeadTargetTimer = Level.TimeSeconds + 0.5 + FRand() * 2.0;
		}
		// If we are still looking at an old target, stop looking if time expired (unless talking)
		else if ( HeadTarget != None )
		{	
			if ( HeadTarget == Level.Talker || (self == Level.Talker && Level.Listener != None ) )
				HeadTargetTimer = Level.TimeSeconds + 0.5 + FRand() * 2.0;
			else
			{
				// Stop looking at target if looking away now?
				if ( HeadTarget.IsA('Pawn') )
					TestValue = vector(Rotation) dot Normal(Pawn(HeadTarget).HeadPosition-HeadPosition);
				else
					TestValue = vector(Rotation) dot Normal(HeadTarget.Location-HeadPosition);
				// Or if timer has expired?
				if ( HeadTargetTimer < Level.TimeSeconds || TestValue < -0.1 )
				{
					HeadTarget = None;
					HeadTargetTimer = Level.TimeSeconds + 2.0 + FRand() * 10.0;
				}
			}
		}
		// If we have no target don't check again for a second or two
		else if ( HeadTargetTimer < Level.TimeSeconds )
			HeadTargetTimer = Level.TimeSeconds + 1.0 + FRand();

//		if ( !bIsPlayer )
//			log(self $" - 1 LT: " $Level.TimeSeconds $"HTT: " $HeadTargetTimer $"HT: " $HeadTarget $"LTK: " $Level.Talker $" BP: " $BestPawn );

		// If we're talking, occasionally "roll" the head (used to show pain on the player too)
		// DS9-on-469e: FrameOdds (the original's FRand() < 0.05, a frame)
		if ( !FrameOdds( 0.05 ) || Level.TimeSeconds < TalkTimer )
			Rot = TalkRotator;
		else
			TalkRotator = rot(0,0,0);
	
		// If we have a head target, set up the desired rotation
		if ( HeadTarget != None )
		{
			// Get head bone position
			C3DGetJointWorldPos( 'Bip01_Head', HeadPos, BoneRot );
			// Create an "additional" rotator to make the head face the target
			EyePos = HeadPos + (vect(-6,0,-6) >> BoneRot);
			EyeVector = vect(0,0,-1) >> BoneRot;
			if ( HeadTarget.IsA('Pawn') )
				TargetPos = Pawn(HeadTarget).HeadPosition;
			else
				TargetPos = HeadTarget.Location;
//			Trace( LookVector, LookVector, TargetPos, EyePos ); // Debug
			LookVector = Normal(TargetPos - EyePos);
			Rot += (rotator(LookVector) - rotator(EyeVector));
		}
	
		// Move the head bone?
		if ( HeadRotator.Pitch != 0 || HeadRotator.Yaw != 0 || HeadRotator.Roll != 0 ||
			 Rot.Pitch != 0 || Rot.Yaw != 0 || Rot.Roll != 0 )
		{
			// Calculate a good latency
			Latency = FClamp( Level.Player.Camera.TimeElapsed * 6.0, 0.01, 0.2 );

			// Constrain the rotation
			ConstrainRotation( 8000, 10000, 4000, Rot );
			if ( Rot.Pitch < -5500 )
				Rot.Pitch = -5500;

			// Smooth rotate the head to the intended rotation
			HeadRotator = InterpolateRotation( HeadRotator, Rot, Latency );
			C3DApplyWorldRotation( 'Bip01_Head', HeadRotator );
//			log(self $"  HEADROT: " $HeadRotator $"   " $self );

			ConstrainRotation( -1, -1, -1, HeadRotator );
			if ( HeadRotator.Pitch > -32 && HeadRotator.Pitch < 32 &&
				 HeadRotator.Yaw > -32 && HeadRotator.Yaw < 32 &&
				 HeadRotator.Roll > -32 && HeadRotator.Roll < 32 )
				 HeadRotator = rot(0,0,0);
		}
	}

	ApplyFacialExpression();

/* // DEBUG
	if ( Level.Player.Weapon != None )
		TestValue = (CTVE_Weapon(Level.Player.Weapon).GetModulationFrequency() - 125) * 0.006;
	log("TV: " $TestValue $" Frame: " $(TestValue/0.033) );
	C3DTweenSkinAnimDelay( PhonemeTag, 'phonemes', TestValue, 1.0, 0.0 );
	C3DTweenSkinAnimDelay( EyesTag, 'blink', TestValue, 1.0, 0.0 );
	C3DTweenSkinAnimDelay( EyeBrowsTag, 'eyebrows', TestValue, 1.0, 0.0 );
*/

}

//------------------------------
function ApplyFacialExpression()
//------------------------------
{
	local float NewTalkFrame, NewEyeFrame, NewBrowFrame;

	// Pick a new facial expression depending upon various criteria (player only, other pawns determine this in CTV_AiPawn)
	if ( bIsPlayer )
	{
		if ( Health <= 0 )
			FacialExpression = FEX_Dead;
	}

	// Update eye frame & blink randomly.
	if ( EyesTag != '' )
	{
		NewEyeFrame = ExpressionData[FacialExpression].Blink * 0.033;

		if ( NewEyeFrame != 0.033 && ( Health > 0 || (bBehindView && !bIsPlayer)) )
		{
			if ( EyeFrame == NewEyeFrame )
			{
				if ( Level.TimeSeconds > EyeTimer && FrameOdds( 0.008 ) )	// Frequency effector (DS9-on-469e: FrameOdds)
				{
					EyeFrame = 0.033;
					EyeTimer = Level.TimeSeconds + 0.05 + FRand() * 0.05;
					C3DTweenSkinAnimDelay( EyesTag, 'blink', EyeFrame, 1.0, 0.02 );
				}
			}
			else if ( Level.TimeSeconds > EyeTimer )
			{
				if ( EyeFrame == 0.033 )
					C3DTweenSkinAnimDelay( EyesTag, 'blink', NewEyeFrame, 1.0, 0.02 );
				else
					C3DTweenSkinAnimDelay( EyesTag, 'blink', NewEyeFrame, 1.0, 0.2 );
				EyeFrame = NewEyeFrame;
				EyeTimer = Level.TimeSeconds + 1.0; // Minimum of one second gap between blinks
			}
		}
		else if ( EyeFrame != NewEyeFrame )
			C3DTweenSkinAnimDelay( EyesTag, 'blink', NewEyeFrame, 1.0, 0.2 );
	}

	// Normal expression
	if ( FacialExpression == FEX_Normal && TalkFrame == 0.0 )
	{
		// Random Brow Furrowing
		if ( EyeBrowsTag != '' )
		{
			if ( BrowFrame == 0.0 )
			{
				if ( Level.TimeSeconds > BrowTimer && FrameOdds( 0.004 ) ) // Frequency effector (DS9-on-469e: FrameOdds)
				{
					BrowFrame = FRand() * 0.066;
					BrowTimer = Level.TimeSeconds + 1.0 + FRand() * 1.0;
					C3DTweenSkinAnimDelay( EyeBrowsTag, 'eyebrows', BrowFrame, 1.0, 0.2 );
				}
			}
			else if ( Level.TimeSeconds > BrowTimer )
			{
				BrowFrame = 0.0;
				BrowTimer = Level.TimeSeconds + 1.0; // Minimum of one second gap between brow movement
				C3DTweenSkinAnimDelay( EyeBrowsTag, 'eyebrows', BrowFrame, 1.0, 0.2 );
			}
		}
	}
	// Specific expression
	else
	{
		NewTalkFrame =	ExpressionData[FacialExpression].Phonemes	* 0.033;
		NewBrowFrame =	ExpressionData[FacialExpression].EyeBrows	* 0.033;

		// Don't force mouth if talking
		if ( PhonemeTag != '' && self != Level.Talker && NewTalkFrame != TalkFrame )
		{
			TalkFrame = NewTalkFrame;
			C3DTweenSkinAnimDelay( PhonemeTag, 'phonemes', TalkFrame, 1.0, 0.2 );
		}
		// Force to proper brow expression
		if ( EyeBrowsTag != '' && NewBrowFrame != BrowFrame )
		{
			BrowFrame = NewBrowFrame;
			C3DTweenSkinAnimDelay( EyeBrowsTag, 'eyebrows', BrowFrame, 1.0, 0.2 );
		}
	}
}

//------------------------------

// ---- restored from OldUnreal 469e (absent in NAB's older base) ----
native static final function bool CheckValidSkinPackage(string SkinPack, string MeshName);

function BecomeViewTarget()
{
	bViewTarget = true;
}

simulated event PostNetBeginPlay()
{
	if ( Role != ROLE_SimulatedProxy )
		return;
	if ( bIsMultiSkinned )
	{
		if ( MultiSkins[1] == None )
		{
			if ( bIsPlayer && PlayerReplicationInfo != None )
				SetMultiSkin(self, "","", PlayerReplicationInfo.team);
			else
				SetMultiSkin(self, "","", 0);
		}
	}
	else if ( Skin == None )
		Skin = Default.Skin;

	if ( (PlayerReplicationInfo != None)
		&& (PlayerReplicationInfo.Owner == None) )
		PlayerReplicationInfo.SetOwner(self);
}

simulated function SetMesh()
{
	mesh = default.mesh;
}

event UpdateTactics(float DeltaTime);

defaultproperties
{
      bBehindView=False
      bIsPlayer=False
      bJustLanded=False
      bUpAndOut=False
      bIsWalking=False
      bHitSlopedWall=False
      bNeverSwitchOnPickup=False
      bWarping=False
      bUpdatingDisplay=False
      bCanStrafe=False
      bFixedStart=False
      bReducedSpeed=False
      bCanJump=False
      bCanWalk=False
      bCanSwim=False
      bCanFly=False
      bCanOpenDoors=False
      bCanDoSpecial=False
      bDrowning=False
      bLOSflag=False
      bFromWall=False
      bHunting=False
      bAvoidLedges=False
      bStopAtLedges=False
      bJumpOffPawn=False
      bShootSpecial=False
      bAutoActivate=False
      bIsHuman=False
      bIsFemale=False
      bIsMultiSkinned=False
      bCountJumps=False
      bAdvancedTactics=False
      bViewTarget=False
      bPawnLink=False
      SightCounter=0.000000
      PainTime=0.000000
      SpeechTime=0.000000
      AvgPhysicsTime=0.100000
      FootRegion=(Zone=None,iLeaf=0,ZoneNumber=0)
      HeadRegion=(Zone=None,iLeaf=0,ZoneNumber=0)
      MoveTimer=0.000000
      MoveTarget=None
      FaceTarget=None
      Destination=(X=0.000000,Y=0.000000,Z=0.000000)
      Focus=(X=0.000000,Y=0.000000,Z=0.000000)
      DesiredSpeed=0.000000
      MaxDesiredSpeed=1.000000
      MeleeRange=0.000000
      GroundSpeed=320.000000
      WaterSpeed=200.000000
      AirSpeed=0.000000
      AccelRate=500.000000
      JumpZ=325.000000
      MaxStepHeight=25.000000
      AirControl=0.050000
      MinHitWall=0.000000
      Visibility=128
      Alertness=0.000000
      Stimulus=0.000000
      SightRadius=2500.000000
      PeripheralVision=0.000000
      HearingThreshold=1.000000
      LastSeenPos=(X=0.000000,Y=0.000000,Z=0.000000)
      LastSeeingPos=(X=0.000000,Y=0.000000,Z=0.000000)
      LastSeenTime=0.000000
      Enemy=None
      Weapon=None
      PendingWeapon=None
      SelectedItem=None
      ViewRotation=(Pitch=0,Yaw=0,Roll=0)
      WalkBob=(X=0.000000,Y=0.000000,Z=0.000000)
      BaseEyeHeight=0.000000
      EyeHeight=0.000000
      Floor=(X=0.000000,Y=0.000000,Z=0.000000)
      SplashTime=0.000000
      OrthoZoom=40000.000000
      FOVAngle=90.000000
      DieCount=0
      ItemCount=0
      KillCount=0
      SecretCount=0
      Spree=0
      Health=100
      SelectionMesh=""
      SpecialMesh=""
      ReducedDamageType="None"
      ReducedDamagePct=0.000000
      DropWhenKilled=None
      UnderWaterTime=0.000000
      AttitudeToPlayer=ATTITUDE_Hate
      Intelligence=BRAINS_MAMMAL
      Skill=0.000000
      SpecialGoal=None
      SpecialPause=0.000000
      noise1spot=(X=0.000000,Y=0.000000,Z=0.000000)
      noise1time=-10.000000
      noise1other=None
      noise1loudness=0.000000
      noise2spot=(X=0.000000,Y=0.000000,Z=0.000000)
      noise2time=-10.000000
      noise2other=None
      noise2loudness=0.000000
      LastPainSound=0.000000
      nextPawn=None
      HitSound1=None
      HitSound2=None
      Land=None
      Die=None
      WaterStep=None
      bZoom=0
      bRun=0
      bLook=0
      bDuck=0
      bSnapLevel=0
      bStrafe=0
      bFire=0
      bAltFire=0
      bFreeLook=0
      bExtra0=0
      bExtra1=0
      bExtra2=0
      bExtra3=0
      CombatStyle=0.000000
      home=None
      NextState="None"
      NextLabel="None"
      SoundDampening=1.000000
      DamageScaling=1.000000
      AlarmTag="None"
      SharedAlarmTag="None"
      carriedDecoration=None
      PlayerReStartState="PlayerWalking"
      MenuName=""
      NameArticle=" a "
      VoicePitch=0
      VoiceType=""
      OldMessageTime=0.000000
      routeCache(0)=None
      routeCache(1)=None
      routeCache(2)=None
      routeCache(3)=None
      routeCache(4)=None
      routeCache(5)=None
      routeCache(6)=None
      routeCache(7)=None
      routeCache(8)=None
      routeCache(9)=None
      routeCache(10)=None
      routeCache(11)=None
      routeCache(12)=None
      routeCache(13)=None
      routeCache(14)=None
      routeCache(15)=None
      PlayerReplicationInfoClass=Class'Engine.PlayerReplicationInfo'
      PlayerReplicationInfo=None
      Shadow=None
      bCanTeleport=True
      bStasis=True
      bIsPawn=True
      RemoteRole=ROLE_SimulatedProxy
      bDirectional=True
      Texture=Texture'Engine.S_Pawn'
      bIsKillGoal=True
      SoundRadius=9
      SoundVolume=240
      TransientSoundVolume=2.000000
      bCollideActors=True
      bCollideWorld=True
      bBlockActors=True
      bBlockPlayers=True
      bRotateToDesired=True
      RotationRate=(Pitch=4096,Yaw=50000,Roll=3072)
      NetPriority=2.000000
      ObstructionFactor=0.400000
      bWakeWhenSeePlayer=True
}
