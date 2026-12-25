/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Bajoran_Fanatic_FX
*
*  Author        Michel de Messieres - From Simon ARD_ExplosionSmallBlue
*********************************************************************************/
class DS9_Bajoran_Fanatic_FX expands CTV_Quad;

#exec OBJ LOAD FILE=..\textures\ds9genfx.utx

#exec TEXTURE IMPORT NAME=DS9_Bajoran_Fanatic_FX FILE=Textures\BF_Explo.flc GROUP=Skins Mips=Off

var CTVE_MultiMesh StationaryMM, CameraFacingMM;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
*****************************************************************************/
function PostBeginPlay()
{
	local DS9_DisintigrationFX fx;

	if( Owner == none )
		SetOwner( Level.Player );

    Spawn( class'DS9_ExplosionSound', self,, location, rotation);

	FliTexture(Texture).Mode = Play_Once;

//	FliTexture(Texture).Rate = 0.05;

    StationaryMM   = NewMultiMesh();
    CameraFacingMM = NewMultiMesh();

	StationaryMM.Rotation = Rotator( Vect( 0, 0, 1 ) );
	StationaryMM.Location.Z -= Owner.CollisionHeight - 5;

//	fx = Owner.Spawn( class'DS9.DS9_DisintigrationFX', Owner );
//	fx.SetDisintigrateTime( 0.02 );

	Spawn( class'DS9_Bajoran_Fanatic_Particles', self, , Location );

	Spawn( class'DS9_Bajoran_Fanatic_Ring', self, , Location );

	Quake();

	if( Owner == None || Pawn( Owner ) == None )
		return;

	Instigator = Pawn( Owner );

    
	if( Owner != None )
	{
		Spawn( class'DS9_DisintigrationFX', Owner );
		Owner.SetPhysics( PHYS_Falling );
		Owner.Velocity = Vector( Rotation ) * -300 + Vect( 0,0,50 );
		Owner.Acceleration = Vect(0,0,-500);
	}

	HurtRadius( 40, 200, 'Exploded', 1200, Location + Vector( Rotation ) * 10 );

	if( Owner != None && DS9_Bajoran_Fanatic( Owner ) != None )
		DS9_Bajoran_Fanatic( Owner ).TweenAnim('BlownF', 0.1 );
}


function Quake()
{
	local CTV_Earthquake quake;

	quake = Spawn( class'CTV_Earthquake', self,, Location, );
	quake.Duration = 1.0;
	quake.Radius = 1000;
	quake.Magnitude = 1.0;
}

/*****************************************************************************
  STATE:        Explode
*****************************************************************************/
auto state Explode
{
	function Tick( float deltaTime )
	{
        CameraFacingMM.Rotation = rotator( Level.Player.OldCameraLocation - Location);

	    if( FliTexture(Texture).Mode == Play_Stop )
		{
			ImpactMark();
			Destroy();
		}
	}
}

/*****************************************************************************
  STATE:        ImpactMark
*****************************************************************************/
function ImpactMark()
{
	local vector HitLocation, HitNormal;

	if( Trace( hitLocation, hitNormal, Location - Vect( 0,0,80 ), Location , false, ) == Level )
			SpawnDecal( HitLocation, Rotator(HitNormal), Texture'EXPLO.EXP_Crater', 2 ); // New Decal Code
}

/*****************************************************************************
  FUNCTION:        defaultproperties
*****************************************************************************/
