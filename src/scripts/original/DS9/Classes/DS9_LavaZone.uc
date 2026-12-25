//=============================================================================
// DS9_LavaZone
//
// Michel de Messieres
//
//=============================================================================
class DS9_LavaZone expands ZoneInfo;


function HurtingPawn( Pawn P )
{
	local DS9_DisintigrationFX fx;
	local DS9_FireOnAi fire;

	if( P != None && P.Health > 0 )
	{
		P.TakeDamage( 1000, self, P.Location, Vect(0,0,0), 'Disintigrated' );

		fx = Spawn( class'DS9_DisintigrationFX', P );
		fx.TimeDelay = 1.0; // wait to fall into ground
		fx.bSound = false;

		Spawn( class'DS9_FireOnAiRed', P, , P.Location ); //  cook him / her
	}
}

