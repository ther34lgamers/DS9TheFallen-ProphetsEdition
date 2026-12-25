


//=============================================================================
//
// CTVE_HunterTrigger.
//
//	Used to cause a pawn to go from a passive state ( ie-> patroling ) to an aggressive state
// 
//	Will only work on pawns in the PATROLING, WAITING, and ROAMING states
//  once a pawn encounters a trigger of this type, they will immediately switch
//  to the hunting state, with the player as the target
//
//
//	BE WARNED:::::::::::::
//	this trigger must be used with caution
//  if it is placed in an area where the pawns will encounter it but not be able to 
//  get to the player, the user will see HUGE spikes in processing time and a decrease
//	in frame rate
//	USE WITH EXTREME CAUTION
//=============================================================================

class CTVE_HunterTrigger extends Trigger;



//
// Called when something touches the trigger.
//
function Touch( actor Other )
{
	local actor A;
	if( IsRelevant( Other ) )
	{
		if( bInitiallyActive )
		{
			if ( ReTriggerDelay > 0 )
			{
				if ( Level.TimeSeconds - TriggerTime < ReTriggerDelay )
					return;
				TriggerTime = Level.TimeSeconds;
			}
			// Broadcast the Trigger message to all matching actors.
			if( Event != '' )
			{
				foreach AllActors( class 'Actor', A, Event )
					A.GotoState('Hunting','Begin');
				foreach GhostActors( class 'Actor', A, Event )
					A.GotoState('Hunting','Begin');
			}

			TriggerMessage( Message );

			if ( Other.IsA('Pawn') && (Pawn(Other).SpecialGoal == self) )
				Pawn(Other).SpecialGoal = None;
					
	//		if( Message != "" )// ctv
				// Send a string message to the toucher.
	//			Other.Instigator.ClientMessage( Message ); // ctv

			if( bTriggerOnceOnly )
				// Ignore future touches.
				SetCollision(False);
			else if ( RepeatTriggerTime > 0 )
				SetTimer(RepeatTriggerTime, false);
		}
		else
			TriggerMessage( InactiveMessage );
	}
}


function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation, 
						Vector momentum, name damageType)
{
	local actor A;

	// ctv - added TT_Damage so that trigger can be activated by damage and nothing else
	if(
	( bInitiallyActive && ( TriggerType == TT_Shoot ) && (Damage >= DamageThreshold) && (instigatedBy != None) )
		|| TriggerType == TT_Damage )

	{
		if ( ReTriggerDelay > 0 )
		{
			if ( Level.TimeSeconds - TriggerTime < ReTriggerDelay )
				return;
			TriggerTime = Level.TimeSeconds;
		}
		// Broadcast the Trigger message to all matching actors.
		if( Event != '' && InstigatedBy.IsA('Pawn') )
		{
			foreach AllActors( class 'Actor', A, Event )
				A.GotoState('Hunting','Begin');
			foreach GhostActors( class 'Actor', A, Event )
				A.GotoState('Hunting','Begin');
		}

//		if( Message != "" )
			// Send a string message to the toucher.
//			instigatedBy.Instigator.ClientMessage( Message );

		if( bTriggerOnceOnly )
			// Ignore future touches.
			SetCollision(False);
	}
}
