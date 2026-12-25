//=============================================================================
// CTV_ExplodingWall.
//=============================================================================

/******************************
// NOTE - ExplosionRadius = 0 makes all particles spawn at random points in the collision zone.

For more controlled explosions ( which should look better )

	- Set ExplosionRadius then the direction applies.

	All fragments are spawned in a disk with direction as the axis and origin at the location.

	CollisionRadius and CollisionHeight don't apply if ExplosionRadius is set.

	You are responsible for making sure that the spawning region ( the disk ) is clear of world geometry.

*******************************/

class CTV_ExplodingWall extends Effects;

#exec Texture Import File=textures\exp001.pcx  Name=s_Exp Mips=Off Flags=2

var() float ExplosionSize;
var() float WallParticleSize;
var() float WoodParticleSize;
var() float GlassParticleSize;
var() int NumWallChunks;
var() int NumWoodChunks;
var() int NumGlassChunks;
var() texture WallTexture;
var() texture WoodTexture;
var() texture GlassTexture;
var() int Health;
var() name ActivatedBy[5];
var() sound BreakingSound;
var() bool bTranslucentGlass;
var() bool bUnlitGlass;
var() float MaxFragmentRadius;
var() float MaxFragmentHeight;
var() float ExplosionRadius;
var() bool  bAutoTexture;
var() int DamagePerChunk;
var() sound OverrideImpactSound;

var vector aX, aY, aZ;

function PreBeginPlay()
{
	DrawType = DT_None;
	Super.PreBeginPlay();
}

Auto State Exploding
{
	singular function Trigger( actor Other, pawn EventInstigator )
	{
		Explode(EventInstigator, Vector(Rotation));
	}

	singular function TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation,
						Vector momentum, name damageType)
	{
		local int i;
		local bool bAbort;	

		if ( bOnlyTriggerable )
			return;
		
		if ( DamageType != 'All' )
		{
			bAbort = true;
			for ( i=0; i<5; i++ )	 
				if (DamageType==ActivatedBy[i]) bAbort=False;
			if ( bAbort )
				return;
		}
		Health -= NDamage;
		if ( Health <= 0 && InstigatedBy.IsA('Pawn') )
			Explode(Pawn(instigatedBy), Momentum);
	}

	function Vector ExplodeLocation()
	{
		local vector v;
		local float range;

		range = FMax( MaxFragmentRadius, MaxFragmentHeight );
		
		if( ExplosionRadius > 0 )
		{

			v += ( FRand() * 2 - 1 ) * aY;
			v += ( FRand() * 2 - 1 ) * az;

			if( VSize( v ) > 0 )
			{
				v *= ( ExplosionRadius - range - 1 ) / VSize( v );
				v *= FRand();
			}

			v += Location;
			v += aX * range;

			return v;
		}
		
		v = Location + VRand() * ( CollisionRadius - MaxFragmentRadius - 2 );
		v.z = Location.Z + ( FRand() * 2 - 1 ) * ( CollisionHeight - MaxFragmentHeight - 2 );

		return v;
	}

	function Explode( pawn EventInstigator, vector Momentum)
	{
		local int i;
		local Fragment s;
		local actor A;
		local vector v;
		local Texture autoTex;

		GetAxes( Rotation, aX, aY, aZ );

		if( bAutoTexture )
		{
			autoTex = GetSurfaceTexture( Location + aX * 50, Location - aX * 10000 );
			if( autoTex != None )
				WallTexture = autoTex;	
		}

		if( Event != '' )
			foreach AllActors( class 'Actor', A, Event )
				A.Trigger( Instigator, Pawn(Instigator) );

		Instigator = EventInstigator;
		if ( Instigator != None )
			MakeNoise(1.0);
		
		PlaySound(BreakingSound, SLOT_None,2.0);
	
		for (i=0 ; i<NumWallChunks ; i++) 
		{
			v = ExplodeLocation();

				s = Spawn( class 'CTV_WallFragments',,,v);
				if ( s != None )
				{
					s.Damage = DamagePerChunk;

					s.CalcVelocity(vect(0,0,0),ExplosionSize);
					s.DrawScale = WallParticleSize;

					if( WallParticleSize < 1.0 )
						s.SetCollisionSize( s.CollisionRadius * WallParticleSize, s.CollisionHeight * WallParticleSize );
			
					s.Skin = WallTexture;

					if( DamagePerChunk > 0 )
						s.SetCollision( true, false, false );

					if( OverrideImpactSound != None )
						s.ImpactSound = OverrideImpactSound;
				}
		}
		for (i=0 ; i<NumWoodChunks ; i++) 
		{
			v = ExplodeLocation();

				s = Spawn( class 'CTV_WoodFragments',,,v);
				if ( s != None )
				{
					s.Damage = DamagePerChunk;

					s.CalcVelocity(vect(0,0,0),ExplosionSize);
					s.DrawScale = WoodParticleSize;

					if( WoodParticleSize < 1.0 )
						s.SetCollisionSize( s.CollisionRadius * WoodParticleSize, s.CollisionHeight * WoodParticleSize );
				
					s.Skin = WoodTexture;

					if( DamagePerChunk > 0 )
						s.SetCollision( true, false, false );

					
					if( OverrideImpactSound != None )
						s.ImpactSound = OverrideImpactSound;
				}
		}
		for (i=0 ; i<NumGlassChunks ; i++) 
		{
			v = ExplodeLocation();

				s = Spawn( class 'CTV_GlassFragments', Owner,, v);
				if ( s != None )
				{
					s.Damage = DamagePerChunk;

					s.CalcVelocity(Momentum, ExplosionSize);
					s.DrawScale = GlassParticleSize;
					
					if( GlassParticleSize < 1.0 )
						s.SetCollisionSize( s.CollisionRadius * GlassParticleSize, s.CollisionHeight * GlassParticleSize );
				
					s.Skin = GlassTexture;
					s.bUnlit = bUnlitGlass;
					if (bTranslucentGlass) s.Style = STY_Translucent;

					if( DamagePerChunk > 0 )
						s.SetCollision( true, false, false );

					if( OverrideImpactSound != None )
						s.ImpactSound = OverrideImpactSound;
				}
		}

		Destroy();
	}
}

