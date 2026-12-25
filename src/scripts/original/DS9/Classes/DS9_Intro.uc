

//=============================================================================
// Intro.
//=============================================================================

class DS9_Intro expands DS9_GameInfo;

var PlayerPawn NewPlayer;

event playerpawn Login
(
	string Portal,
	string Options,
	out string Error,
	class<playerpawn> SpawnClass
)
{
	NewPlayer = Super.Login(Portal, Options, Error, SpawnClass);	
	SetTimer(0.05,False);
	NewPlayer.bBehindView = FALSE;
	NewPlayer.bHidden = TRUE;
	return NewPlayer;
}

Function Timer()
{
	local Actor A;
	local CTVE_InterpolationPoint i;	

	if ( NewPlayer != None )
	{	
		foreach AllActors( class 'CTVE_InterpolationPoint', i, 'Path' )
		{
			if( i.Position == 0 )
			{
				// Set collide actor flag to true so that we can trigger
				// things when doing 'fly arounds'
				NewPlayer.SetCollisionSize( 0.1, 0.1 );
				NewPlayer.SetCollision(true,false,false);
				NewPlayer.Target = i;
				NewPlayer.SetPhysics(PHYS_CTVE_Interpolating);
				NewPlayer.PhysRate = 1.0;
				NewPlayer.PhysAlpha = 0.0;
				NewPlayer.bInterpolating = true;
//				NewPlayer.GotoState('');				
			}
		}
	}


}

