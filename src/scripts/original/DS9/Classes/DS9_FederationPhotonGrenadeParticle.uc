/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FederationPhotonGrenadeParticle
*
*  Author        Michel de Messieres
*
*  Date          00-01-03
*
*  Portability   Platform dependent (unreal)
*
*  Description	
*
*********************************************************************************/
class DS9_FederationPhotonGrenadeParticle expands Projectile;

#exec MESH C3DIMPORT MESH=DS9_FederationPhotonGrenadeParticle C3DFILE=MODELS\FedGLprojectile.c3d

#exec TEXTURE IMPORT NAME=DS9_FederationPhotonGrenadeParticle FILE=Textures\FGLexpparticle02.flc GROUP=Skins Mips=Off Mask=Off Flags=2

#exec  MESHMAP NEW MESHMAP=DS9_FederationPhotonGrenadeParticle MESH=DS9_FederationPhotonGrenadeParticle
#exec MESHMAP SETTEXTURE MESHMAP=DS9_FederationPhotonGrenadeParticle NUM=0 TEXTURE=DS9_FederationPhotonGrenadeParticle
#exec MESHMAP SETTEXTURE MESHMAP=DS9_FederationPhotonGrenadeParticle NUM=1 TEXTURE=DS9_FederationPhotonGrenadeParticle

var DS9_FederationPhotonGrenadeTrail myTrail;

var int NumBounces;
var bool bToPlayer;	// do we fly past player

/************************************
** Sound Data
*************************************/
#exec AUDIO IMPORT 	NAME=FlyBySound  FILE=Sounds\FPDG_flyby_3.wav	

function SendByCamera()
{
	local vector v;

	Velocity = Level.Player.Location - Location;
	Velocity *= Speed / VSize( Velocity );
	Velocity.Z = FRand() * 100 + 60;
	Velocity *= 800 / VSize( Velocity );
	
	// now shift it to make sure we don't actually hit the player
	v.X = Velocity.Y;		// get the perpindicular
	v.Y = -Velocity.X;
	v /= VSize( v );
	
	if( FRand() < 0.5 )
		Velocity += v * ( 30 + FRand() * 70 );
	else
		Velocity -= v * ( 30 + FRand() * 70 );
}

auto state flying
{
	ignores zoneChange;

	begin:

//	myTrail = Spawn( class'DS9_FederationPhotonGrenadeTrail', self,, Location, );	

	Velocity.X = FRand() * Speed * 2 - Speed;
	Velocity.Y = FRand() * Speed * 2 - Speed;

	Velocity *= ( Speed / 2.0 + FRand() * Speed ) / VSize( Velocity );

	Velocity.Z = FRand() * Speed * 1.6;

	if( bToPlayer )
		SendByCamera();
	else
		AmbientSound = none;

	SetRotation( Rotator( Velocity ) );

	SetPhysics( PHYS_Falling );

	SetLocation( Location + Velocity * 0.05 );
}

function Tick( float deltaTime )
{
	SetRotation( Rotator( Velocity ) );

	ColorFilter.Z = FRand() / 2 + 0.5;

//	if( ColorFilter.Z > 0.5 )
//		ColorFilter.Z = 0.5;
}

function Destroyed()
{
	if( myTrail != None )
		myTrail.MaxGenerated = 1;

	AmbientSound = None;
}

event Bump( Actor Other )
{
	HurtActor( Other );
}

event Touch( Actor Other )
{
	HurtActor( Other );
}

function HurtActor( Actor a )
{
	if( Pawn( a ) == None )
		return;

	Spawn( class'DS9_FederationPhotonGrenadeTrailExplosion', self,, Location, );
	
	Destroy();	
}

event Landed( Vector HitNormal )
{
	HitWall( HitNormal, None );
}

event HitWall( vector HitNormal, actor Wall)
{
	local vector XYVel;

	HitNormal / VSize( HitNormal );
	Velocity += -2 * ( Velocity dot HitNormal ) * HitNormal;	// reflect off wall
	Speed = VSize( Velocity );

	Spawn( class'DS9_FederationPhotonGrenadeTrailBurst', self,, Location, Rotator( HitNormal ));	

	++NumBounces;

	Destroy();
} 

