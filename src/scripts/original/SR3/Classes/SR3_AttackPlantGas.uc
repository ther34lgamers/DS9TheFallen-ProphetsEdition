/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         SR3_AttackPlantGas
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

class SR3_AttackPlantGas expands CTVE_Generator;

#exec TEXTURE IMPORT NAME=SR3_AttackPlantGas_A FILE=Textures\Sr3APGas01.pcx GROUP="SR3_AttackPlantGas" FLAGS=2 MIPS=OFF
#exec TEXTURE IMPORT NAME=SR3_AttackPlantGas_B FILE=Textures\Sr3APGas02.pcx GROUP="SR3_AttackPlantGas" FLAGS=2 MIPS=OFF
#exec TEXTURE IMPORT NAME=SR3_AttackPlantGas_C FILE=Textures\Sr3APGas03.pcx GROUP="SR3_AttackPlantGas" FLAGS=2 MIPS=OFF
#exec TEXTURE IMPORT NAME=SR3_AttackPlantGas_D FILE=Textures\Sr3APGas04.pcx GROUP="SR3_AttackPlantGas" FLAGS=2 MIPS=OFF
#exec TEXTURE IMPORT NAME=SR3_AttackPlantGas_E FILE=Textures\Sr3APGas05.pcx GROUP="SR3_AttackPlantGas" FLAGS=2 MIPS=OFF

/************************************
** Editable Variables
*************************************/

var float CloudRadius;	// size of cloud
var int   CloudDamage;	// damage from cloud

/************************************
** Internal Variables
*************************************/

var float   HurtWaitTime;
var int	    TickWait;
var float   Radius;			// this is the working radius as we expand
var int		cycleTex;
var Texture gasTex[5];
var SR3_AttackPlant ownerPlant;

function PostBeginPlay()
{
	Super.PostBeginPlay();

	if( Owner != None )
		ownerPlant = SR3_AttackPlant( Owner );
}

/*****************************************************************************
  FUNCTION:		Tick
  DESCRIPTION:	
  REVISIONS:    99-11-20 Michel  -started-
*****************************************************************************/
function Tick( float DeltaTime )
{
	++TickWait;

	if( Radius < CloudRadius )
		Radius += 3 * deltaTime;
	if( LifeSpan < 8 )
		Radius += 15 * deltaTime;

	LocationVariance.X = Radius;
	LocationVariance.Y = Radius;
	LocationVariance.Z = Radius;

	if( TickWait == 1 )
	{
		TickMultiMeshes( DeltaTime );
		TickWait = 0;
	}

	if( HurtWaitTime <= 0 )
	{
		if( VSize( Level.Player.Location - Location ) < Radius + 50 )
		{
			Instigator = Level.Player;
			HurtRadius( CloudDamage, Radius + 50, 'Exploded', 0, Location );
			HurtWaitTime = 0.5;

			if( FRand() < 0.3 && !Level.Player.bPoisoned )
			{
				if( Level.Player.myHud != None && ownerPlant != None )
					Level.Player.myHud.HudMessage( ownerPlant.PoisonedPlayerString );
				Level.Player.bPoisoned = True;
			}
		}
		else
			HurtWaitTime = 0.25;
	}
	else
		HurtWaitTime -= deltaTime;
}

/*****************************************************************************
  FUNCTION      SetUpMultiMesh
  DESCRIPTION:  
  REVISIONS:    99-11-06 Michel  -started-
*****************************************************************************/
function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{
	local float ran;

	MM.Acceleration = VRand() * 30;

	// set to a random texture
	ran = FRand();

	MM.Texture = gasTex[ cycleTex ];

	++cycleTex;

	if( cycleTex > 4 )
		cycleTex = 0;
}

/*****************************************************************************
  FUNCTION:		TickMultiMeshes
  DESCRIPTION:	
  REVISIONS:    99-11-20 Michel  -started-
*****************************************************************************/
function TickMultiMeshes( float DeltaTime )
{
	local CTVE_MultiMesh MM;
	local vector offset;
	local float dist;
	local float bright;

	if( InitialActor == None )
		return;

	if( InitialActor.MultiMesh == None )
		return;

	MM = InitialActor.MultiMesh.GetFirst();

	if( MM == None )
		return;

	bright = MM.Lifespan * 20;
	if( bright > 255 )
		bright = 255;
	LightBrightness = bright;

	while( MM != None )
	{
		/**************************************************************/
		/*********************** Tick MM ******************************/	
			
		offset = MM.Location - Location;

		dist = VSize( offset );

		if( dist < Radius * 0.5 )
			MM.Acceleration = MM.Location - Location + ( VRand() * 400 );
		else
			MM.Acceleration = Location - MM.Location + ( VRand() * 400 );

		MM.Acceleration *= 0.06;

		MM.ScaleGlow = MM.LifeSpan / 20.0;

		if( dist > Radius )
		{
			MM.Velocity = Location - MM.Location;
			MM.Velocity *= 0.1;
		}

		MM.DrawScale = CloudRadius * 0.04;

		/**************************************************************/

		MM = InitialActor.MultiMesh.GetNext();
	}
} 

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
