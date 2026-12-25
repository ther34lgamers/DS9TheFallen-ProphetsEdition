//=============================================================================
// LevelInfo contains information about the current level. There should 
// be one per level and it should be actor 0. UnrealEd creates each level's 
// LevelInfo automatically so you should never have to place one
// manually.
//
// The ZoneInfo properties in the LevelInfo are used to define
// the properties of all zones which don't themselves have ZoneInfo.
//=============================================================================
class LevelInfo extends ZoneInfo
	native;

// Textures.
#exec Texture Import File=Textures\DefaultTexture.pcx
#exec Texture Import Name=ShadowTexture File=Textures\Whitepen.pcx
//#exec Texture Import Name=ShadowTexture File=Textures\CTVE_BlackPen.pcx

//-----------------------------------------------------------------------------
// Level time.

// Time passage.
var() float TimeDilation;          // Normally 1 - scales real time passage.

// Current time.
var           float	TimeSeconds;   // Time in seconds since level began play.
var transient int   Year;          // Year.
var transient int   Month;         // Month.
var transient int   Day;           // Day of month.
var transient int   DayOfWeek;     // Day of week.
var transient int   Hour;          // Hour.
var transient int   Minute;        // Minute.
var transient int   Second;        // Second.
var transient int   Millisecond;   // Millisecond.

//-----------------------------------------------------------------------------
// Text info about level.

var() localized string Title;
var()           string Author;		    // Who built it.
var() localized string IdealPlayerCount;// Ideal number of players for this level. I.E.: 6-8
var() int	RecommendedEnemies;			// number of enemy bots recommended (used by rated games)
var() int	RecommendedTeammates;		// number of friendly bots recommended (used by rated games)
var() localized string LevelEnterText;  // Message to tell players when they enter.
var()           string LocalizedPkg;    // Package to look in for localizations.
var             string Pauser;          // If paused, name of person pausing the game.
var levelsummary Summary;

//-----------------------------------------------------------------------------
// Flags affecting the level.

var() bool           bLonePlayer;     // No multiplayer coordination, i.e. for entranceways.
var bool             bBegunPlay;      // Whether gameplay has begun.
var bool             bPlayersOnly;    // Only update players.
var bool             bHighDetailMode; // Client high-detail mode.
var bool			 bDropDetail;	  // frame rate is below DesiredFrameRate, so drop high detail actors
var bool             bStartup;        // Starting gameplay.
var() bool			 bHumansOnly;	  // Only allow "human" player pawns in this level
var bool			 bNoCheating;	  
var bool			 bAllowFOV;
var int				 UnHideFlag;

//-----------------------------------------------------------------------------
// Audio properties.

var const music  Song;          // Default song for level.
var const byte   SongSection;   // Default song order for level.
var const byte   CdTrack;       // Default CD track for level.
var float        PlayerDoppler; // Player doppler shift, 0=none, 1=full.

//-----------------------------------------------------------------------------
// Miscellaneous information.

var() float Brightness;
var() texture Screenshot;
var texture DefaultTexture;
var texture BlackTexture;
var int HubStackLevel;
var transient enum ELevelAction
{
	LEVACT_None,
	LEVACT_Loading,
	LEVACT_Saving,
	LEVACT_Connecting,
	LEVACT_Precaching
} LevelAction;

//-----------------------------------------------------------------------------
// Renderer Management.
var() bool bNeverPrecache;

//-----------------------------------------------------------------------------
// Networking.

var enum ENetMode
{
	NM_Standalone,        // Standalone game.
	NM_DedicatedServer,   // Dedicated server, no local client.
	NM_ListenServer,      // Listen server.
	NM_Client             // Client only, no local server.
} NetMode;
var string ComputerName;  // Machine's name according to the OS.
var string EngineVersion; // Engine version.
var string MinNetVersion; // Min engine version that is net compatible.

//-----------------------------------------------------------------------------
// Gameplay rules

var() class<gameinfo> DefaultGameType;
var GameInfo Game;

//-----------------------------------------------------------------------------
// Navigation point and Pawn lists (chained using nextNavigationPoint and nextPawn).

var const NavigationPoint NavigationPointList;
var const Pawn PawnList;

// ************** COLLECTIVE ADDITIONS *********************

// Dialog
var(Dialog) string	DialogFile;
var Pawn			Talker;
var Pawn			Listener;
var Name			CurrentLineType;
var int				CurrentLineIndex;
var int				CurrentLineFlags;

var CTVE_PlayerPawn Player;

var(PathNodes) float SmallestRadius;
var(PathNodes) float SmallestHeight;
var(PathNodes) float NormalRadius;
var(PathNodes) float NormalHeight;
var(PathNodes) float LargestRadius;
var(PathNodes) float LargestHeight;

// Objective Data - The data is loaded from the int file with keyword [ M01_KiraL1_OBJ1 ]
var int MaxObjectives;
var(Objective) int Objective_State[15];		// -1 inactive, 0 incomplete, 1 complete
var(Objective) int Objective_bCritical[15];
var(Objective) string Objective_Title[15];

var(Communicate) bool bSisko;
var(Communicate) bool bWorf;
var(Communicate) bool bKira;
var(Communicate) bool bObrien;
var(Communicate) bool bDax;
var(Communicate) bool bBashir;
var(Communicate) bool bOdo;
var(Communicate) bool bGarak;
var(Communicate) bool bObanak;

var(BlockCommunication) bool bBlockSisko;
var(BlockCommunication) bool bBlockWorf;
var(BlockCommunication) bool bBlockKira;
var(BlockCommunication) bool bBlockObrien;
var(BlockCommunication) bool bBlockDax;
var(BlockCommunication) bool bBlockBashir;
var(BlockCommunication) bool bBlockOdo;
var(BlockCommunication) bool bBlockGarak;
var(BlockCommunication) bool bBlockObanak;

var bool bWantSisko;
var bool bWantWorf;
var bool bWantKira;
var bool bWantObrien;
var bool bWantDax;
var bool bWantBashir;
var bool bWantOdo;
var bool bWantGarak;
var bool bWantObanak;

var(CommunicateMesh) enum ESiskoMesh
{
	SM_Normal,
	SM_EVA,
	SM_ES

} SiskoMesh;

var(CommunicateMesh) enum EKiraMesh
{
	KM_Normal,
	KM_EVA,
	KM_Cardassian
} KiraMesh;

var(CommunicateMesh) enum EWorfMesh
{
	WM_Normal,
	WM_EVA,
	WM_ES
} WorfMesh;


var() bool bIntroLevel;					// is this level a/the intro level
var() bool bSnowHack;				// is this level a level 10 mission requiring snow hackage to get footprints right
var() bool bCanBeamDownItems;
var() bool bNoActionLevel;			// true for promenade and ops


var string BuildVersion;		// Whatever build number this is
var string LevelName;			// The name of the level (generated when the game loads anything other than autoplay.dsm)

var CTVE_DialogInput	DialogInput;	// the dialog input engine
var float				DeltaTime;		// Handy record of the delta time for this frame
var float				NoPauseTimeSeconds;	// Time in seconds since level begun, including and time paused

var					bool	bRebuilt;
var(BatchRebuild)	bool	bPreventBatchRebuild;
var(BatchRebuild)	int		PreferredRebuildBalance;
var(LastRebuild)	enum	ELastBuildOpt { LBO_Lame, LBO_Good, LBO_Optimal, LBO_Unknown } LastBuildBSPOpt;
var(LastRebuild)	int		LastBuildBSPBalance;

var(AmbientSoundBus) byte	AmbientBus;

//-----------------------------------------------------------------------------
// Server related.

var string NextURL;
var bool bNextItems;
var float NextSwitchCountdown;

//-----------------------------------------------------------------------------
// Actor Performance Management

var int AIProfile[8]; // TEMP statistics
var float AvgAITime;	//moving average of Actor time

//-----------------------------------------------------------------------------
// Physics control

var() bool bCheckWalkSurfaces; // enable texture-specific physics code for Pawns.

//-----------------------------------------------------------------------------
// Functions.

// CTV - michel
function SetSiskoMesh( int newMesh )
{
	switch( newMesh )
	{
	case 0:
		SiskoMesh = SM_Normal;
		break;
	case 1:
		SiskoMesh = SM_EVA;
		break;
	case 2:
		SiskoMesh = SM_ES;
		break;
	}
}

function SetWorfMesh( int newMesh )
{
	switch( newMesh )
	{
	case 0:
		WorfMesh = WM_Normal;
		break;
	case 1:
		WorfMesh = WM_EVA;
		break;
	case 2:
		WorfMesh = WM_ES;
		break;
	}
}

function SetKiraMesh( int newMesh )
{
	switch( newMesh )
	{
	case 0:
		KiraMesh = KM_Normal;
		break;
	case 1:
		KiraMesh = KM_EVA;
		break;
	case 2:
		KiraMesh = KM_Cardassian;
		break;
	}
}

function PostBeginPlay()
{
	if( dialogInput == None )
		dialogInput = Spawn( class'CTVE_DialogInput', self );	// spawns the dialog engine

	Super.PostBeginPlay();
}

function ClearSpecialHails( int LoadBalance )
{
	switch( LoadBalance )
	{
		case 0:
			bWantSisko = false;
			break;
		case 1:
			bWantWorf = false;
			break;
		case 2:
			bWantKira = false;
			break;
		case 3:
			bWantObrien = false;
			break;
		case 4:
			bWantDax = false;
			break;
		case 5:
			bWantBashir = false;
			break;
		case 6:
			bWantOdo = false;
			break;
		case 7:
			bWantGarak = false;
			break;
		case 8:
			bWantObanak = false;
			break;
		default:
			bWantSisko = false;
			bWantWorf = false;
			bWantKira = false;
			bWantObrien = false;
			bWantDax = false;
			bWantBashir = false;
			bWantOdo = false;
			bWantGarak = false;
			bWantObanak = false;
			break;
	}
}

//
// Return the URL of this level on the local machine.
//
native simulated function string GetLocalURL();

//
// Return the URL of this level, which may possibly
// exist on a remote machine.
//
native simulated function string GetAddressURL();

//
// Jump the server to a new level.
//
event ServerTravel( string URL, bool bItems )
{
	if( NextURL=="" )
	{
		bNextItems          = bItems;
		NextURL             = URL;
		if( Game!=None )
			Game.ProcessServerTravel( URL, bItems );
		else
			NextSwitchCountdown = 0;
	}
}


//-----------------------------------------------------------------------------
// Network replication.

replication
{
	reliable if( Role==ROLE_Authority )
		Pauser, TimeDilation, bNoCheating, bAllowFOV;
}

