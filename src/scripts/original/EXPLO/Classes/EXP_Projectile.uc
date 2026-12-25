/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         EXP_Projectile
*
*  Author        Michel de Messieres
*********************************************************************************/

class EXP_Projectile expands Projectile;

#exec MESH C3DIMPORT MESH=EXP_Projectile C3DFILE=MODELS\EXP_Projectile.c3d

#exec TEXTURE IMPORT NAME=EXP_Projectile FILE=Textures\EXP_Projectile.flc GROUP=Skins Mips=Off Mask=Off Flags=2

#exec MESHMAP NEW MESHMAP=EXP_Projectile MESH=EXP_Projectile
#exec MESHMAP SETTEXTURE MESHMAP=EXP_Projectile NUM=0 TEXTURE=EXP_Projectile
#exec MESHMAP SETTEXTURE MESHMAP=EXP_Projectile NUM=1 TEXTURE=EXP_Projectile

var int NumBounces;
var bool bToPlayer;	// do we fly past player
var vector MinColor;
var vector MaxColor;
var bool bFlicker;
var bool bImpacts;
var vector f;
var float torque;
var float startLife;

var float impactSize;
var float impactSpeed;
var int impactCount;

/************************************
** Sound Data
*************************************/
#exec AUDIO IMPORT 	NAME=EXP_Projectile_FlyBy  FILE=Sounds\EXP_Projectile_Loop.wav	

function PostBeginPlay()
{
	local EXP_Explosion explo;

	local rotator r;
	local float DirVar;

	explo = EXP_Explosion( Owner );

	if( explo == None )
	{
		Destroy();
		return;
	}

	DirVar = explo.Projectile_DirectionVariance / 90 * 16384 * 2;
	r.Pitch = DirVar * (FRand() - 0.5);
	r.Roll  = DirVar * (FRand() - 0.5);
	r.Yaw   = DirVar * (FRand() - 0.5);

	r += explo.Rotation;

	r.Pitch *= 0.3; // flatten out projectiles

	SetRotation( r );

	Speed = explo.Projectile_Speed * FRand() + explo.Projectile_Speed / 2;

	Velocity = Vector( Rotation ) * Speed;

	SetLocation( Location + Vector( Rotation ) * explo.Projectile_LocationVariance * FRand() );

	bFlicker = explo.Projectile_bFlickerColor;
	MinColor = explo.Projectile_Color;
	MaxColor = explo.Projectile_FlickerColor;
	ColorFilter = MinColor;

	DrawScale = explo.Projectile_Size * FRand() + explo.Projectile_Size / 2;

	bBounce = explo.Projectile_bBounce;

	bImpacts = explo.Projectile_bImpacts;

	if( explo.Projectile_Mesh != None )
		Mesh = explo.Projectile_Mesh;

	if( explo.Projectile_Sprite != None )
	{		
		DrawType = DT_Sprite;
		Texture = explo.Projectile_Sprite;
	}

	f = VRand(); // field

	torque = explo.Projectile_Torque;

	Acceleration = explo.Projectile_Forces;

	LifeSpan = explo.Projectile_Life;

	startLife = LifeSpan;

	impactCount = explo.Projectile_ImpactCount;
	impactSpeed = explo.Projectile_ImpactSpeed;
	impactSize  = explo.Projectile_ImpactSize;
}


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
		
	Torque = 0;	// we want straight
}

auto state flying
{
	begin:
		if( bToPlayer )
			SendByCamera();
		else
			AmbientSound = none;
}

function Tick( float deltaTime )
{
	SetRotation( Rotator( Velocity ) );

	if( bFlicker )
		ColorFilter = MinColor + ( MaxColor - MinColor ) * FRand();

	if( torque > 0 )
		ApplyTorque( deltaTime );

	ScaleGlow = LifeSpan / StartLife;
}

function ApplyTorque( float deltaTime )
{
	local Vector v, c;

	v = Normal( Velocity );

	c.X = f.Y * v.Z - f.Z * v.Y;
	c.Y = f.Z * v.X - f.X * v.Z;
	c.Z = f.X * v.Y - f.Y * v.X;

	c *= 2500 * DeltaTime * torque;

	Velocity += c;

	Velocity = Normal( Velocity ) * Speed; // restore original velocity mag

	if( FRand() < 0.1 )
		f = VRand();
}

function Destroyed()
{
	AmbientSound = None;
}

event Bump( Actor Other )
{
	HurtActor( Other );
}

function HurtActor( Actor a )
{
	Spawn( class'EXP_ProjectileImpact', self,, Location, );
	Destroy();	
}

event Landed( Vector HitNormal )
{
	HitWall( HitNormal, None );
}

event HitWall( vector HitNormal, actor Wall)
{
	if( bBounce )
	{
		HitNormal / VSize( HitNormal );
		Velocity += -2 * ( Velocity dot HitNormal ) * HitNormal;	// reflect off wall
		Speed = VSize( Velocity );
		++numBounces;
		if( numBounces > 3 )
			Destroy();
	}
	else
		Destroy();

	if( bImpacts )
		Spawn( class'EXP_ProjectileImpact', self,, Location, );
} 

