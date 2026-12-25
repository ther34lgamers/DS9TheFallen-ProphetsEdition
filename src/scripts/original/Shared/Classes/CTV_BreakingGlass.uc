//=============================================================================
// CTV_BreakingGlass.
//=============================================================================
class CTV_BreakingGlass extends CTV_ExplodingWall;

#exec AUDIO IMPORT FILE="Sounds\glass.WAV" NAME="BreakGlass"

var() float ParticleSize;
var() float Numparticles;

Auto State Exploding
{
	singular function TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation,
						Vector momentum, name damageType)
	{
		if ( !bOnlyTriggerable && InstigatedBy.IsA('Pawn') ) 
			Explode(Pawn(instigatedBy), Momentum);
	}

	function BeginState()
	{
		Super.BeginState();
		NumGlassChunks = NumParticles;
		GlassParticleSize = ParticleSize;
	}
}

