/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         SR3_Slugala
*
*  Author        Michel de Messieres
*
*  Date          99-12-12
*
*  Portability   Platform dependent (unreal)
*
*  Description   Little tree slug
*
*********************************************************************************/

class SR3_Slugala expands DS9_Creature;

#exec MESH C3DIMPORT MESH=SR3_Slugala C3DFILE=MODELS\SR3_Slugala.c3d

/*****************************************************************************
  STATE:		Idle
  DESCRIPTION:
  REVISIONS:    99-12-12 Michel  -started-
*****************************************************************************/
auto state Idle
{ 
	begin:
		PlayAnim( 'Idle1' , 0.4 , 0.1 );
		FinishAnim();
		if( FRand() < 0.2 )
			PlayAnim( 'Idle2', , 0.1 );
		FinishAnim();
		Goto( 'begin' );
}

/*****************************************************************************
  STATE:		Corpse
  DESCRIPTION:
  REVISIONS:    99-12-12 Michel  -started-
*****************************************************************************/
state Corpse
{
	ignores TakeDamage;

	event Landed( Vector HitNormal )
	{
		SetPhysics( PHYS_None ); // do something here...
	}

	begin:
		SetOwner( Level );	// so creature factory knows we are dead
		SetCollisionSize( 0, 0 );
		SetPhysics( PHYS_Falling );
		PlayAnim( 'Death', , 0.1 );
}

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

	if( Health < -10 )
		Destroy();
	else if( Health <= 0 )
		GotoState( 'Corpse' );
}

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:
  REVISIONS:    99-12-12 Michel  -started-
*****************************************************************************/
