
//=============================================================================
//
//	DS9_PawnAI
//
//	expands on the General AI in CTVE_Pawn
//	all functionality should be general(generic) for Bipedal Creatures
//
//=============================================================================
class DS9_PawnAI expands CTV_AiPawn
	abstract;


////////////////////////////////////////////////////////////////////////////////////
//	Function:		AlertMyFriends
//	Purpose:		To alert any friendly NPC's to come to my aid, my being the pawn
//	Parameters:		none
//	Return Val:		none
//	Date:			8/6/99
//	Version:		3.0
////////////////////////////////////////////////////////////////////////////////////
function AlertMyFriends()
{
	local pawn Next;

	Next = Level.PawnList;

	if ( Self.IsInState('Frozen') ) // protect the cinematics
		return;

	While ( Next != None )
	{
		if ( Next.IsA('CTV_AiPawn') && (CTV_AiPawn(Next).RaceType == Self.RaceType) && (Next!=Self) && (Next.Health>0) && !Next.IsInState('ShutDown') )	// is it a buddy of mine and not myself
		{
			if ( VSize(Next.Location - Location) < CallForHelpDistance )	// are they in range to hear my pleas
			{
				if ( !CTV_AiPawn(Next).bIsAttacking && CTV_AiPawn(Next).bRespondsToHelp )
				{
					if ( ( CTV_AiPawn(Next).bInterrogates && CTV_AiPawn(Next).bCanAttackPlayer && Self.Enemy.IsA('PlayerPawn') ) || CTV_AiPawn(Next).IsActorAnEnemy(Enemy) )
					{
						slog("AI : AlertMyFriends() - Telling "$Next$"  to attack   :"$Self);
						CTV_AiPawn(Next).bInformed = TRUE;	// stop chaining
						Next.Enemy = Enemy;					// set my enemy as thier enemy, work together to kill
						Next.AddToEnemyList( Self.Enemy );	// add my enemy to thier list
						Next.GotoState('Acquisition','Begin');
					}
				}
			}
		}
		else if ( Next.IsA('DS9_TurretController') )	// inform camera's
		{
			if ( VSize(Next.Location - Self.Location) < DS9_TurretController(Next).MaxAttackRange )
//<NOTE> Had to remove the guns check, cause it was blowing up
//			if ( VSize(Next.Location - Self.Location) < CallForHelpDistance )
				DS9_TurretController(Next).SetTarget(Enemy);
		}

		Next = Next.NextPawn;
	}

}

