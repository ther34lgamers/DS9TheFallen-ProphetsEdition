/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_PainZone
*
*  Author        Michel de Messieres

*********************************************************************************/
class CTV_PainZone expands KeyPoint;

var() bool	bHurtsPlayer;
var() bool	bHurtsPawns;
var() bool	bActive;
var() int	Damage;
var() name	DamageType;
var() float Delay;
var() float Force;
var() bool	bForcePawnsBack;

var float   WaitTime;

//============================================================================
function Tick( float deltaTime )
//============================================================================
{
	local Pawn A;	

	if( !bActive )
		return;

	WaitTime -= deltaTime;

	if( WaitTime > 0 )
		return;

	ForEach TouchingActors( class'Pawn', A )
	{
		if( PlayerPawn( A ) != None )
		{
			if( bHurtsPlayer )
				Hurt( A );
		}
		else if( bHurtsPawns )
			Hurt( A );
	}
}

//============================================================================
function Hurt( Pawn A )
//============================================================================
{
	local vector momentum;

	if( bForcePawnsBack )
		A.Velocity = Vect( 0,0,0 );

	momentum = Normal( A.Location - Location ) * Force;
	A.TakeDamage( Damage, self, A.Location, momentum, DamageType );
	WaitTime = Delay;
}

//============================================================================
function Trigger( actor Other, pawn EventInstigator )
//============================================================================
{
	bActive = !bActive;
}

