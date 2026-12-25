//=============================================================================
// DS9_DisintigrateZone
//
// Michel de Messieres
//
//=============================================================================
class DS9_DisintigrateZone expands CTV_PainZone;

//============================================================================
function Hurt( Pawn A )
//============================================================================
{
	local DS9_DisintigrationFX fx;
	local DS9_FireOnAi fire;

	if( A != None && A.Health > 0 )
	{
		A.TakeDamage( 1000, self, A.Location, Vect(0,0,0), 'Disintigrated' );

		fx = Spawn( class'DS9_DisintigrationFX', A );
		fx.bSound = false;

		Spawn( class'DS9_FireOnAiRed', A, , A.Location ); //  cook him / her
	}
}

