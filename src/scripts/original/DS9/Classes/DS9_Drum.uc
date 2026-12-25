/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Drum
*
*  Author        Michel de Messieres
*
*  Date          99-07-27
*
*  Portability   Platform dependent (unreal)
*
*  Description   Base class for DS9 Drum type decoration objects
*********************************************************************************/
class DS9_Drum expands DS9_Decoration_Generic
        abstract;

var( DS9_Drum ) bool  bEnvironmentMap;	// set true to have environment mapping
var( DS9_Drum ) bool  bCanExplode;		// can we blow it up - if not, it's invincible
var( DS9_Drum ) int	  Health;			// Health of Drum
var( DS9_Drum ) float DamageMomentum;
var( DS9_Drum ) sound ExplosionSound;
var( DS9_Drum ) float ExplodeDelay;		// delay before we explode after dying from explo damage
var( DS9_Drum ) float DamageRadius;		// range of damage
var( DS9_Drum ) float ExplodeDamage;	// how much damage we do

var( DS9_Drum ) class<actor> ExplosionClass;	// which explosion to use
var( DS9_Drum ) bool bFragments;		// do we have fragments
var( DS9_Drum )	bool bCanPunchOpen;

var( DS9_Drum ) bool bNoContents;
var bool bDisplayContents;		// do we display contents in tricorder
var bool bPossessed;		// used for obanak fighting
var string ContentsName;
var localized string EmptyContents; // display this when empty
var localized string PhaserRifleAmmoContents;

#exec OBJ LOAD FILE=..\sounds\explodebris.uax

var sound ExploSound[3];

// #exec TEXTURE IMPORT NAME=BarrelEnvMap FILE=textures\ardADL02.pcx

#exec OBJ LOAD FILE=..\textures\ds9arduria.utx

var int FragTexID;	// some drums have more than 1 texture and the first is not appropiate
var vector path;
var rotator Rot;
var float time;
var float flyTime;
var bool bObanakToss;

/*****************************************************************************
  FUNCTION:     GetTricorderText
*****************************************************************************/
function String GetTricorderText( int Line )
{
	switch( Line )
	{
		case 1:
			return TricorderName;
			break;
		case 2:
			return TricorderBig1;
			break;
		case 3:
			return TricorderBig2 $ " " $ ContentsName;
			break;
		case 4:
			return TricorderSub1;
			break;
		case 5:
			return TricorderSub2;
			break;
		case 6:
			return TricorderSub3;
			break;	
	}
}

auto state Idle
{
	function PushHard( Vector Source, Vector SourceDir )
	{
		local vector dir;
		local float power;
		local float dot;
		dir = Location - Source;
		dir /= VSize( dir );
		sourceDir /= VSize( sourceDir );
		dot = sourceDir DOT dir;
		if( dot < 0.8 )
			return;

		Instigator = Level.Player;

		Rot.Roll = FRand() * 65535;
		Rot.Yaw  = FRand() * 65535;
		path = 2 * dir;
		GotoState( 'Flying' );
	}

	function BeginState()
	{
		Instigator = Level.Player;
	}
}


function PushHard( Vector Dir, Vector SourceDir )
{
}

function AttackPlayer()
{
	// obanak can hurl these at the player
		Instigator = Level.Player;
		bPossessed = true;
		DamageMomentum = 1000;
		Rot.Roll = FRand() * 65535;
		Rot.Yaw  = FRand() * 65535;
		Acceleration = Vect( 0,0,0 );
		Velocity = Vect( 0,0,0 );
		Path = Velocity;
		bObanakToss = true;
		flyTime = 0;
		GotoState( 'Flying' );
}

state Flying
{
	function Smash( Vector HitNormal )
	{
		HitNormal /= VSize( HitNormal );

		if( flyTime < 1.0 )
		{
			Velocity += -1.6 * ( Velocity dot HitNormal ) * HitNormal;	// reflect off wall with dampening
			Velocity *= 0.8;
			Rot.Roll = FRand() * 65535;
			Rot.Yaw  = FRand() * 65535;
		}
		else
			BlowUp();
	}

	function PushHard( Vector Source, Vector SourceDir )
	{
		local vector dir;
		local float power;
		local float dot;
		local float lift;
		dir = Location - Source;
		dir /= VSize( dir );
		sourceDir /= VSize( sourceDir );
		dot = sourceDir DOT dir;
		if( dot < 0.8 )
			return;

		power = 500 - VSize( Source - Location );
		if( power < 0 )
			power = 0;
		Velocity   += time * dot * power * dir;

		lift = 5 * time * dot * power;

		if( lift < 20 )
			lift = 20;
		if( lift > 40 )
			lift = 40;
		Velocity.Z += lift;

		if( flyTime < 0.4 )
			Velocity += Vector( Rotation ) * 5;

		Instigator = Level.Player;
	}

	function Tick( float deltaTime )
	{
		SetRotation( Rotation + Rot * deltaTime );

		if( bObanakToss == false )
			Velocity.Z -= 600 * deltaTime;
		time = DeltaTime;
		flyTime += DeltaTime;

		if( flyTime > 1.0 && ! bObanakToss )
			BlowUp();

		if( bObanakToss )
		{
			if( flyTime < 1.0 )
				Velocity = Vect( 0,0,100 );
			else if( flyTime - deltaTime < 1.0 )
			{
				Velocity = Vect( 0,0,0 );
				Acceleration = Level.Player.Location - Location;
				Acceleration *= 4;
				Velocity += 300 * Acceleration / VSize( Acceleration );
			}
			Velocity += Acceleration * deltaTime;
		}
	}

	function HitWall( Vector HitNormal, Actor Wall )
	{
		Smash( HitNormal );
	}

	function Bump( Actor Other )
	{
		Smash( Location - Other.Location );	
	}

	begin:
		SetPhysics( PHYS_Newtonian );
		Velocity = Path;
		Velocity.Z += 100;
}

function PostBeginPlay()
{
	local inventory temp;

	if( bEnvironmentMap && Level.bHighDetailMode )
	{
		bMultiTextureOn				= True;
		MultiTextureTwo				= Texture'ds9arduria.lights.ardADL02';
		bMultiTextureEnvMap			= True;
		MultiTextureTwoScaleGlow	= 0.5;
		MultiTextureTwoStyle		= STY_Modulated;
	}

	// we need to spawn a temp version so we can find out what it's called
	if( bNoContents )
		Contents = None;

	if( bDisplayContents )
	{
		if( Contents != None )
		{
			temp = Spawn( Contents );
			if( temp != None )
			{
				if( temp.IsA( 'DS9_FederationPhaserRifleAmmo' ) )
					ContentsName = PhaserRifleAmmoContents;
				else if( temp.IsA( 'DS9_FederationPhaserMines' ) )
					ContentsName = temp.ItemName;
				else
					ContentsName = temp.TricorderBig1;
				
				temp.Destroy();
			}
			else
				log( "Failed to spawn temp: " $ Contents );
		}
		else
			ContentsName = EmptyContents;
	}
}

function BlowUp()
{
	if( !bCanExplode )
	{
		GotoState( 'idle' );
		return;
	}

	if( ExplosionSound != None )
		PlaySound( ExplosionSound, Slot_NONE, 1 );
	else
		PlaySound( ExploSound[Rand(ArrayCount(ExploSound))], SLOT_NONE, 1.0, false, 20000 , 1.0 );

	if( ExplosionClass != None )
		Spawn( ExplosionClass, self,, Location, Rotator( Vect(0,0,1) ) );

	if( bCanPunchOpen )
		HurtRadius( ExplodeDamage, DamageRadius, 'Exploded', 0, Location );
	else
		HurtRadius( ExplodeDamage, DamageRadius, 'Exploded', DamageMomentum, Location );

	if( bFragments && Level.bHighDetailMode )
	{
		SetCollision( false, false, false );	// so fragments can spawn
		skinnedFrag( class'CTV_Fragment1', MultiSkins[FragTexID], Vect(20000,0,0), 0.1 + CollisionHeight / 100.0 + CollisionRadius / 100.0, 2 + CollisionHeight / 5 + CollisionRadius / 5 );
	}

	Destroy();
}

state BlowingUp
{
	function TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation,
                                        Vector momentum, name damageType)
	{
	}

	begin:
		if( ExplodeDelay > 0 )
			Sleep( ExplodeDelay );
		BlowUp();	
}

function TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation,
                                        Vector momentum, name damageType)
{
	if( Health <= 0 )
		return; // already taken care of

	if( bCanPunchOpen && NDamage > 0 )
		NDamage = 1000;

	if( damageType == 'pummelled' && bCanPunchOpen == false )
		return; // can't be hurt by kicks and punches

	if( damageType != 'Exploded' )
		ExplodeDelay = 0.15;
	else
	{
		ExplodeDelay *= FRand();
		ExplodeDelay += 0.15;
	}

	if( !bCanExplode )
		return;

	if ( InstigatedBy != None && InstigatedBy.IsA('Pawn') )
		instigator = Pawn(instigatedBy);
	else
		instigator = Level.Player;

	switch( DamageType )
	{
		case 'stomped':
			return;
			break;
		default:
			Health -= NDamage;
			break;
	}

	if( Health <= 0 )
	{
		DisableShutdownForSomeTime( 5.0 );
		GotoState( 'BlowingUp' );
	}
}


