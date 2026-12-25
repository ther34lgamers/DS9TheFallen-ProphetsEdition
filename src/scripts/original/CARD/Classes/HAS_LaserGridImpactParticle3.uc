class HAS_LaserGridImpactParticle3 expands CTVE_Sprite;

#exec TEXTURE IMPORT NAME=HAS_LaserGridImpactParticle3T FILE=Textures\DS9_ParticleYel.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

var float ScaleFade;
var float Speed;


event Spawned()
{
	local vector X, Y, Z;

	GetAxes( Rotation, X, Y, Z );

	Velocity = X * FRand() * Speed * 0.04 + Y * ( FRand() - 0.5 ) * Speed + Z * ( FRand() - 0.5 ) * Speed;
	ColorFilter.x = 0.3;
	Acceleration = vect(0,0,-160);

}

/*****************************************************************************
  FUNCTION:     Tick   
*****************************************************************************/
event Tick( float DeltaTime )
{

	Velocity += (Acceleration * DeltaTime);
	SetLocation( Location + (Velocity * DeltaTime) );

	DrawScale -= DeltaTime * ScaleFade;

	if ( DrawScale < 0.0 ) Destroy();
}


