/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FederationPhaserMines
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
class DS9_FederationPhaserMines expands DS9_Weapon;

#exec MESH C3DIMPORT MESH=DS9_FederationPhaserMines C3DFILE=MODELS\FedPhaserMine.c3d
#exec MESH C3DIMPORT MESH=DS9_FederationPhaserMinesPickUp C3DFILE=MODELS\FedPhaserMinePack.c3d
#exec TEXTURE IMPORT NAME=DS9_MinesHudTexture FILE=Textures\W_FedPhaseMine.flc GROUP="DS9_Icons" FLAGS=2 MIPS=OFF

var() localized string HaveMaxAmmo;


/*****************************************************************************
  FUNCTION:     PlayFireSound
*****************************************************************************/
function PlayFireSound()
{
}

/*****************************************************************************
  FUNCTION:     PlayAltFireSound
*****************************************************************************/
function PlayAltFireSound()
{
}

/*****************************************************************************
  FUNCTION:     Fire
*****************************************************************************/
function Fire(float Value)
{
	local vector v;
	local rotator r;
	local DS9_FederationPhaserMine mine;
		
	if( !AmmoType.UseAmmo( 1 ) )
		return;

//	C3DGetAttachPtCoords( 'FirePoint', v, r );
	// Spawn at the exact location that the player is holding the inventory item (this item)
	mine = Spawn( class'DS9_FederationPhaserMine', Owner, , Location , Rotation );
	if( mine == None )
	{
		++AmmoType.AmmoAmount;
		return;			// spawned in a wall
	}
	// Set the mine's trajectory
	mine.Velocity = Owner.Velocity;
	if ( Owner.IsA('CTVE_PlayerPawn') )
	{
		// Hide the inventory item for a bit
		bHidden = true;
		// Set trajectory based upon current view rotation
		mine.Velocity += vector(CTVE_PlayerPawn(Owner).ViewRotation) * 400.0f;
	}

	if( AmmoType.AmmoAmount <= 0 )
		Destroy(); // kill it
	else
		GotoState( 'NormalFire' );
}

state NormalFire
{
	function Fire( float Value )
	{
	}

	begin:
		Sleep( 0.9 );

		if( AmmoType.AmmoAmount <= 0 )
		{
			Destroy(); // kill it
		}
		else
		{
			if( Level.Player.Health > 0 && Level.Player.Weapon == self )
				bHidden = false;
			GotoState( 'Idle' );
		}
}

/*****************************************************************************
  FUNCTION:     AltFire
*****************************************************************************/
function AltFire(float Value)
{
	local vector v;
	local rotator r;
	local DS9_FederationPhaserMine mine;
		
	if( !AmmoType.UseAmmo( 1 ) )
		return;

	C3DGetAttachPtCoords( 'FirePoint', v, r );

	mine = Spawn(class'DS9_FederationPhaserMine', Owner, , v , Rotation );

	if( mine == None )
	{
		++AmmoType.AmmoAmount;
		return;			// spawned in a wall
	}

	mine.Velocity = Owner.Velocity;

	mine.Delayed();

	if( AmmoType.AmmoAmount <= 0 )
		Destroy(); // kill it
	else
		GotoState( 'NormalFire' );
}
 
/*****************************************************************************
  FUNCTION:     ProjectileFire
*****************************************************************************/
function Projectile ProjectileFire(class<projectile> ProjClass, float ProjSpeed, bool bWarn)
{
    return None;
}

/*****************************************************************************
  STATE:        defaultproperties
*****************************************************************************/
