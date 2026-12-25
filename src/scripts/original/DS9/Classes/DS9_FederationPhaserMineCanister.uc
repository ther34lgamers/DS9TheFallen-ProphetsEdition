/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FederationPhaserMineCanister
*
*  Author        Michel de Messieres
*
*  Date          99-12-24
*
*  Portability   Platform dependent (unreal)
*
*  Description   
*
*********************************************************************************/
class DS9_FederationPhaserMineCanister expands Projectile;

// #exec OBJ LOAD FILE=..\Textures\DS9_FedPhseMine.utx

#exec MESH C3DIMPORT MESH=DS9_FederationPhaserMineCanister C3DFILE=MODELS\FedPhaserMineCanister.c3d
#exec MESHMAP NEW MESHMAP=DS9_FederationPhaserMineCanister MESH=DS9_FederationPhaserMineCanister
#exec MESHMAP SETTEXTURE MESHMAP=DS9_FederationPhaserMineCanister NUM=2 TEXTURE=Fed_MineR01

var() float  ExploDamage;			// damage of mine - passed from mine
var() float  ExploRadius;			// damage in this radius - passed from mine

/*****************************************************************************
  EVENT:		Bump
  DESCRIPTION:	
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
event Bump( Actor Other )
{
	Destroy();
}

/*****************************************************************************
  EVENT:		HitWall
  DESCRIPTION:	
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
event HitWall( Vector HitNormal, Actor Wall )
{
	Destroy();
}

/*****************************************************************************
  EVENT:		Landed
  DESCRIPTION:	
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
event Landed( Vector HitNormal )
{
	Destroy();
}

/*****************************************************************************
  EVENT:		Touch
  DESCRIPTION:	
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
event Touch( Actor Other )
{
	Destroy();
}

/*****************************************************************************
  EVENT:		Destroyed
  DESCRIPTION:	
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
event Destroyed()
{
	local DS9_FederationPhaserMineExplosion explo;

	explo = Spawn(class'DS9_FederationPhaserMineExplosion', Self,, Location );
//	explo.DamageRadius = ExploRadius;
//	explo.Damage = ExploDamage;
}

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:  
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
