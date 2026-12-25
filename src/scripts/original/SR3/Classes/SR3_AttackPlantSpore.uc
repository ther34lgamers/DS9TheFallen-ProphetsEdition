/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         SR3_AttackPlantSpore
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

class SR3_AttackPlantSpore expands Projectile;

#exec TEXTURE IMPORT NAME=SR3_AttackPlantSpore FILE=Textures\Sr3APSpore.pcx GROUP="SR3_AttackPlantGas" FLAGS=2 MIPS=OFF
#exec TEXTURE IMPORT NAME=SR3_AttackPlantSpore_Gas FILE=Textures\Sr3APGas01.pcx GROUP="SR3_AttackPlantGas" FLAGS=2 MIPS=OFF

/*****************************************************************************
  FUNCTION:     PostBeginPlay
*****************************************************************************/
function PostBeginPlay()
{
	Velocity = Vector( Rotation ) * Speed;
	Acceleration = Vect( 0,0,-400 );
}

/*****************************************************************************
  FUNCTION:     Destroyed
*****************************************************************************/
function Destroyed()
{
	Spawn( class'SR3_AttackPlantSporePop', self,, Location, Rotator( Vect(0,0,1) ) );
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
