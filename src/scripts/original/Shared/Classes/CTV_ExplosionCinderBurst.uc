/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_ExplosionCinderBurst
*
*  Author        Michel de Messieres
*
*  Date          99-09-22
*
*  Portability   Platform dependent (unreal)
*
*  Description   Explosion ring: Growing spinning ring of sprites / particles
*
*********************************************************************************/

class CTV_ExplosionCinderBurst expands CTVE_Generator;

/*****************
Editable Variables
*****************/
var() float EnergyScale;	// affects how much energy in motion

/******************************************
** Definition of MultiMesh Variables ******
*******************************************
bUse		Random flipping of z direction
Vect1		Wind Force
Use1		Saves Initial Lifespan
Use3		Wind Change Time
******************************************/

/*****************************************************************************
  FUNCTION      TickMultiMesh
  DESCRIPTION:  
  REVISIONS:    99-09-28 Michel  -started-
*****************************************************************************/
function TickMultiMesh( CTVE_MultiMesh MM, float DeltaTime )
{
	MM.Velocity += MM.Vect1 * DeltaTime; // MM.Vect1 = Wind Force

	if(	MM.bUse ) // bUse = bFlipDirection
	{
		if( MM.LifeSpan > MM.Use1 / 3 )
			MM.Velocity.Z +=  150 * DeltaTime;	// gentle upward breeze
		else
			MM.Velocity.Z -= 75 * DeltaTime;	// gentle downward breeze
	}
	else
	{
		if( MM.LifeSpan < MM.Use1 / 3 )
			MM.Velocity.Z += 150 * DeltaTime;	// gentle upward breeze
		else
			MM.Velocity.Z -= 75 * DeltaTime;	// gentle downward breeze
	}

	if( FRand() < 0.03 )
		MM.bUse = false;
	if( FRand() < 0.01 )
		MM.bUse = true;


	if( MM.Velocity.Z < EnergyScale * -25.0 )
		MM.Velocity.Z = EnergyScale * -25.0;

	if( MM.Velocity.Z > EnergyScale * 100.0 )
		MM.Velocity.Z = EnergyScale * 100.0;

	MM.Use3 -= DeltaTime;
	if( MM.Use3 < 0 )
	{
		MM.Vect1 = VRand() * 150 * EnergyScale;
		MM.Use3 = FRand(); // about a second for max wind change time
	} 

	if( MM.Velocity.X > 0 ) 
		MM.Velocity.X -= MM.Velocity.X * DeltaTime * 0.5;
	else
		MM.Velocity.X -= MM.Velocity.X * DeltaTime * 0.5;

	if( MM.Velocity.Y > 0 ) 
		MM.Velocity.Y -= MM.Velocity.Y * DeltaTime * 0.5;
	else
		MM.Velocity.Y -= MM.Velocity.Y * DeltaTime * 0.5;
}

/*****************************************************************************
  FUNCTION      SetUpMultiMesh
  DESCRIPTION:  
  REVISIONS:    99-09-28 Michel  -started-
*****************************************************************************/
function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{
	MM.Use1 = MM.LifeSpan;				// save initial lifespan
	MM.Velocity.Z = FRand() * 80 + 40;	// give initial upward force
	MM.Use3 = 0.0;						// time to wind change

	MM.Velocity.Z = 100;

	MM.Velocity.X = FRand() * 30 - 15;
	MM.Velocity.Y = FRand() * 30 - 15;

	SetLocation( Location + VRand() * 2 );
}

/*****************************************************************************
  FUNCTION:     HitWall
  DESCRIPTION:	Push fire and particle away form the wall
  REVISIONS:    99-09-22 Michel  -started-
*****************************************************************************/
event HitWall( vector HitNormal, actor Wall)
{
	local Vector n;
	local float mag;

	n = HitNormal;

	n /= VSize( n );

	n *= 100 + FRand() * 50;

	Velocity += n;

	// if we are hitting mostly flat surface, kill velocity so it will burn out on floor
	if( n.z > Abs( n.x ) + Abs( n.y ) )
		Velocity = Vect( 0, 0, 0 );
}

/*****************************************************************************
  STATE:        DefaultProperties
  DESCRIPTION:
  REVISIONS:    99-09-29 Michel  -started-
*****************************************************************************/
