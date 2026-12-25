//=============================================================================
// DS9_PatternEnhancerPlaced - Michel
//
// Beams injured npcs out - placed by DS9_PatternEnhancer
//=============================================================================
class DS9_PatternEnhancerPlaced expands Effects;

var float waitTime;

#exec MESH C3DIMPORT MESH=DS9_PatternEnhancer C3DFILE=MODELS\PatternEnhancer.c3d

auto state Executing
{ 
	function Tick( float deltaTime )
	{	
		if( Style == STY_Blended )
		{
			ScaleGlow -= deltaTime;

			if( ScaleGlow < 0 )
				ScaleGlow = 0;

			if( Owner == None )
				Destroy();	// we got nothing left to do here
		}
	}

	begin:
		if( WaitTime == 4.6 )	// if not it's a grigari and we don't do this
			C3DAttach( Owner, 'enhancer', 'enhancer' );
		else
			ScaleGlow = 0.0;	// make it invisible

		Sleep( waitTime );	// brief pause so owner can come to a stop if moving

	holdingPattern: // if someone is talking - hold off until done
		if( level.CurrentLineType == 'TTP' && 
			Level.Player.myHud != None &&
			DS9_Hud( Level.Player.myHud ).meshActor != None &&
			DS9_Hud( Level.Player.myHud ).meshActor.mugShotActor == Owner )
		{
			Sleep( 1.0 );
			Goto( 'holdingPattern' );
		}

		// we can no longer allow this guy to speak
		Owner.Speaker_Tag = ''; // that will do it

		Owner.GotoState( 'Frozen' );
		Owner.bAnimLoop = false;
		Spawn( class'CTV_TransporterBeamOut', Owner, , Owner.Location );
		Style = STY_Blended;	// we fade out too
}

