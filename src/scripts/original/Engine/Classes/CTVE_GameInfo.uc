//=============================================================================
// CTVE_GameInfo.
//
// Wrapper for Unreal's Gameinfo
//
//=============================================================================
class CTVE_GameInfo extends GameInfo;

event playerpawn Login(	string Portal, string Options, out string Error, class<playerpawn> SpawnClass )
{
	local playerpawn NewPlayer;
	local byte InTeam;

	NewPlayer = Super.Login( Portal, Options, Error, SpawnClass );

	// Collective additions
	InTeam = GetIntOption( Options, "Team", 255 );
	CTVE_PlayerPawn(NewPlayer).PlayerStart = CTVE_PlayerStart(FindPlayerStart( None, InTeam, Portal ));

	if ( HasOption( Options, "load" ) )
		bSavedGame=true;

	return NewPlayer;
}	

event PostLogin( playerpawn NewPlayer )
{
	Super.PostLogin( NewPlayer );

	// Collective Additions
	if ( !bSavedGame )
		CTVE_PlayerPawn(NewPlayer).InitPlayerStart();
}

