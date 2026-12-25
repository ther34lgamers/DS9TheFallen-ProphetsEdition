/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         SR3_AttackPlant
*
*  Author        Michel de Messieres
*
*  Date          99-11-20
*
*  Portability   Platform dependent (unreal)
*
*  Description   
*
*********************************************************************************/

class SR3_AttackPlant expands DS9_Creature;

/************************************
** Editable Variables
*************************************/

var(SR3_AttackPlant) float	AttackCloudRadius;		// size of cloud when plant attacks
var(SR3_AttackPlant) int	AttackCloudDamage;		// damage of an attack cloud
var(SR3_AttackPlant) float	AttackCloudLifeSpan;	// how long an attack cloud lasts ( death cloud is permanent )
var(SR3_AttackPlant) float	DeathCloudRadius;		// size of cloud when plant is killed
var(SR3_AttackPlant) int	DeathCloudDamage;		// damage of death cloud
var(SR3_AttackPlant) float	DeathCloudLifeSpan;		// 0 means infinite
var(SR3_AttackPlant) float	ResponseRadius;			// if player inside this radius, plant coils up
var(SR3_AttackPlant) float	AttackRadius;			// if player inside this radius, plant attacks
var(SR3_AttackPlant) int	NumSpores;				// how many spores to launch

/************************************
** Internal Variables
*************************************/

var bool  bAttacked;	// did we attack this alerted state
var	int	  TickCount;	// optimize scan for player
var	bool  bCoiled;		// used by pain to determine what hit animation to play
var localized string PoisonedPlayerString;

/************************************
** Sound Data
*************************************/

/************************************
** Animation Data
*************************************/
 
#exec MESH C3DIMPORT MESH=SR3_AttackPlant C3DFILE=MODELS\SR3_AttackPlant.c3d

/******************************************************************************
****************	States		***********************************************
*******************************************************************************/
 
/*****************************************************************************
  STATE:		Activate
  DESCRIPTION:	Returning from ShutDown
  REVISIONS:    99-11-20 Michel  -started-
*****************************************************************************/
auto state Activate
{
	begin:
		GotoState( 'Idle' );
}

/*****************************************************************************
  STATE:		Idle
  DESCRIPTION:
  REVISIONS:    99-11-20 Michel  -started-
*****************************************************************************/
state Idle
{
	event Tick( float deltaTime )
	{
		if( Threatened() )	// this returns false on most ticks, to optimize
			GotoState( 'Idle', 'coil' );
	}

	coil:
		GotoState( 'Coil' );		
	
	begin:
		LoopAnim( 'Idle1', ,0.1 );
}

/*****************************************************************************
  STATE:		Coil
  DESCRIPTION:
  REVISIONS:    99-11-20 Michel  -started-
*****************************************************************************/
state Coil
{
	begin:		
		bCoiled = true;
		PlayAnim( 'CoilIn', , 0.1 );
		FinishAnim();
		GotoState( 'Alarmed' );		
}

/*****************************************************************************
  STATE:		Alarmed
  DESCRIPTION:	
  REVISIONS:    99-11-20 Michel  -started-
*****************************************************************************/
state Alarmed
{
	event Bump( Actor Other )
	{
		if( PlayerPawn( Other ) != None )
			GotoState( 'Alarmed', 'attack' );
	}

	function Tick( float deltaTime )
	{
		if( VSize( Location - Level.Player.Location ) < AttackRadius )
			GotoState( 'Alarmed', 'attack' );
	}

	attack:
		GotoState( 'attack' );

	uncoil:
		GotoState( 'Uncoil' );

	begin:
		LoopAnim( 'Idle2', , 0.1 );

	wait:
		Sleep( FRand() * 5 ); // wait to unrelax	
		if( Threatened() )
			Goto( 'wait' );
				
		Goto( 'uncoil' );
}

/*****************************************************************************
  STATE:		Uncoil
  DESCRIPTION:
  REVISIONS:    99-11-20 Michel  -started-
*****************************************************************************/
state Uncoil
{
	event Tick( float deltaTime )
	{
		if( Threatened() )	// this returns false on most ticks, to optimize
			GotoState( 'Uncoil', 'alarmed' );
	}

	alarmed:
		GotoState( 'Alarmed' );

	begin:	
		bAttacked = false;	// each time we are idle we can spawn spores again		
		PlayAnim( 'CoilOut', 0.1 , 0.1 );
		FinishAnim();
		bCoiled = false;
		GotoState( 'Idle' );	
}

/*****************************************************************************
  STATE:		Pain
  DESCRIPTION:	
  REVISIONS:    99-11-20 Michel  -started-
*****************************************************************************/
state Pain
{
	ignores takeDamage;

	begin:
		if( bCoiled )
			PlayAnim( 'Hit2', , 0.1 );
		else
			PlayAnim( 'Hit1', , 0.1 );

		FinishAnim();

		if( bCoiled )
			GotoState( 'Alarmed' );
		else
			GotoState( 'Coil' );
}

/*****************************************************************************
  STATE:		Attack
  DESCRIPTION:	
  REVISIONS:    99-11-20 Michel  -started-
*****************************************************************************/
state Attack
{
	begin:
		if( bAttacked )
			GotoState( 'Alarmed' );

		PlayAnim( 'Attack' , , 0.1 );
		Sleep( 0.5 );
		bAttacked=true;
		AttackSporesGroup();

		FinishAnim();
		Sleep( 5.0 );
		GotoState( 'Alarmed' );
}

/*****************************************************************************
  STATE:		Corpse
  DESCRIPTION:	
  REVISIONS:    99-11-20 Michel  -started-
*****************************************************************************/
state Corpse
{
	ignores takeDamage, zoneChange, bump, touch, hitwall;

	begin:
		PlayAnim( 'Death', , 0.1 );
		FinishAnim();
		DeathSporesGroup();

	corpse:
		Sleep( 10.0 );
		if( !Visible() )
			Destroy();
		Goto( 'corpse' );
}

/******************************************************************************
****************	Events		***********************************************
*******************************************************************************/

/*****************************************************************************
  EVENT:		TakeDamage
  DESCRIPTION:	
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
event TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation,
                                        Vector momentum, name damageType)
{
	if( Health <=0 || instigatedBy == self )
		return;

	Super.TakeDamage( NDamage, instigatedBy, hitlocation, momentum, damageType );

	if( Health <= 0 )
		GotoState( 'Corpse' );
	else
		GotoState( 'Pain' );
}

/******************************************************************************
****************	Sounds		***********************************************
*******************************************************************************/

/******************************************************************************
****************	Tools		***********************************************
*******************************************************************************/

/*****************************************************************************
  FUNCTION:     Threatened
  DESCRIPTION:	Is player inside response radius
  REVISIONS:    99-11-20 Michel  -started-
*****************************************************************************/
function bool Threatened()
{
	if( TickCount == 0 )
	{
		if( VSize( Level.Player.Location - Location ) < ResponseRadius )
			return true;
	}
	else
	{
		++TickCount;
		if( TickCount > 10 )
			TickCount = 0;
	}

	return false;
}

/*****************************************************************************
  FUNCTION:     AttackSpores
  DESCRIPTION:
  REVISIONS:    99-11-20 Michel  -started-
*****************************************************************************/
function LaunchSpores( vector v )
{
	local int x;

	if( ! Level.bHighDetailMode )
		return;

	for( x = 0; x < NumSpores; ++x )
		Spawn( class'SR3_AttackPlantSpore', self,, v, Rotator( VRand() + Vect( 0,0,1.5) ) );
}

/*****************************************************************************
  FUNCTION:     AttackSporesGroup
*****************************************************************************/
function AttackSporesGroup()
{
	local rotator r;
	local vector v;
	C3DGetAttachPtCoords( 'Pod1', v, r );
	AttackSpores( v, false );
	C3DGetAttachPtCoords( 'Pod2', v, r );
	AttackSpores( v, false );
	C3DGetAttachPtCoords( 'Pod3', v, r );
	AttackSpores( v, true );
}

/*****************************************************************************
  FUNCTION:     DeathSporesGroup
*****************************************************************************/
function DeathSporesGroup()
{
	local rotator r;
	local vector v;
	C3DGetAttachPtCoords( 'Pod1', v, r );
	AttackSpores( v, false );
	C3DGetAttachPtCoords( 'Pod2', v, r );
	AttackSpores( v, false );
	C3DGetAttachPtCoords( 'Pod3', v, r );
	AttackSpores( v, true );
}

/*****************************************************************************
  FUNCTION:     AttackSpores
  DESCRIPTION:
  REVISIONS:    99-11-20 Michel  -started-
*****************************************************************************/
function AttackSpores( Vector v, bool light )
{
	local SR3_AttackPlantGas sporeCloud;

	LaunchSpores( v );

	sporeCloud = Spawn( class'SR3_AttackPlantGas', self,, v, );
	sporeCloud.CloudRadius = AttackCloudRadius;
	sporeCloud.CloudDamage = AttackCloudDamage;
	sporeCloud.ActorLifeSpan = AttackCloudLifeSpan;
	sporeCloud.ActorLifeSpanVariance = 0.1;
	sporeCloud.MaxGenerated = 10;
	sporeCloud.Velocity = Vect( 0, 0, 100 );

	if( !light )
	{
		sporeCloud.LightEffect=LE_None;
		sporeCloud.LightType=LT_None;
	}
}

/*****************************************************************************
  FUNCTION:     DeathSpores
  DESCRIPTION:
  REVISIONS:    99-11-20 Michel  -started-
*****************************************************************************/
function DeathSpores( vector v, bool light )
{
	local SR3_AttackPlantGas sporeCloud;

	LaunchSpores( v );
 
	sporeCloud = Spawn( class'SR3_AttackPlantGas', self,, v, );
	sporeCloud.CloudRadius = DeathCloudRadius;
	sporeCloud.CloudDamage = DeathCloudDamage; 
	sporeCloud.ActorLifeSpan = DeathCloudLifeSpan;
	sporeCloud.MaxGenerated = 10;

	if( !light )
	{
		sporeCloud.LightEffect=LE_None;
		sporeCloud.LightType=LT_None;
	}
} 

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
