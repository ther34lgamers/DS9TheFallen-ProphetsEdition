//=============================================================================
// PlayerReplicationInfo.
//=============================================================================
class PlayerReplicationInfo expands ReplicationInfo
	native nativereplication;


// Time elapsed.
var string PlayerName;  // Player name, or blank if none.
var string OldName;  // Temporary value.
var int PlayerID;  // Unique id number.
var string TeamName;  // Team name, or blank if none.
var byte Team;  // Player Team, 255 = None for player.
var int TeamID;  // Player position in team.
var float Score;  // Player's current score.
var float Deaths;  // Number of player's deaths.
var class<VoicePack> VoiceType;
var Decoration HasFlag;
var int Ping;
var byte PacketLoss;
var bool bIsFemale;
var bool bIsABot;
var bool bFeigningDeath;
var bool bIsSpectator;
var bool bWaitingPlayer;
var bool bAdmin;
var Texture TalkTexture;
var ZoneInfo PlayerZone;
var LocationID PlayerLocation;
var int StartTime;
var int TimeAcc;
var float Spree;  // Player is on a killing spree.
var name SuicideType;
var int Rank;
var int Lead;
var int FPH;
var int Time;

replication
{
	// Things the server should send to the client.
	reliable if ( Role == ROLE_Authority )
		PlayerName, OldName, PlayerID, TeamName, Team, TeamID, Score, Deaths, Spree, VoiceType,
		HasFlag, Ping, PacketLoss, bIsFemale, bIsABot, bFeigningDeath, bIsSpectator, bWaitingPlayer,
		bAdmin, TalkTexture, PlayerZone, PlayerLocation, SuicideType, Rank, Lead, Time, FPH;
}

function PostBeginPlay()
{
	Timer();
	SetTimer(2.0, true);
	bIsFemale = Pawn(Owner).bIsFemale;
}
 					
function Timer()
{
	local float MinDist, Dist;
	local LocationID L;
	local float Minute;

	MinDist = 1000000;
	PlayerLocation = None;
	if ( PlayerZone != None )
		for ( L=PlayerZone.LocationID; L!=None; L=L.NextLocation )
		{
			Dist = VSize(Owner.Location - L.Location);
			if ( (Dist < L.Radius) && (Dist < MinDist) )
			{
				PlayerLocation = L;
				MinDist = Dist;
			}
		}

	if (PlayerPawn(Owner) != None)
		Ping = int(PlayerPawn(Owner).ConsoleCommand("GETPING"));

	if (PlayerPawn(Owner) != None)
		PacketLoss = int(PlayerPawn(Owner).ConsoleCommand("GETLOSS"));

	TimeAcc += 2;
	if (TimeAcc >= 60)
	{
		TimeAcc = 0;
		Time++;
	}

	// Update FPH.
	if (!Level.Game.bGameEnded)
	{
		Minute = Time + (float(TimeAcc) / 60.0);
		if (Minute != 0)
			FPH = int( (Score/Minute) * 60.0 );
	}
}

defaultproperties
{
      PlayerName=""
      OldName=""
      PlayerID=0
      TeamName=""
      Team=255
      TeamID=0
      Score=0.000000
      Deaths=0.000000
      VoiceType=None
      HasFlag=None
      Ping=0
      PacketLoss=0
      bIsFemale=False
      bIsABot=False
      bFeigningDeath=False
      bIsSpectator=False
      bWaitingPlayer=False
      bAdmin=False
      TalkTexture=None
      PlayerZone=None
      PlayerLocation=None
      StartTime=0
      TimeAcc=0
      NetUpdateFrequency=5.000000
}
