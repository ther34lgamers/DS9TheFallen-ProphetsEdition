class DS9_PhaserImpactParticle2 expands CTVE_Sprite;

#exec TEXTURE IMPORT NAME=JDS9_PhaserImpactParticle2 FILE=Textures\DS9_ParticleYel.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

var float ScaleFade;
var float Speed;


event Spawned()
{
	local vector X, Y, Z;

	GetAxes( Rotation, X, Y, Z );

	Velocity = X * FRand() * Speed * 0.04 + Y * ( FRand() - 0.5 ) * Speed + Z * ( FRand() - 0.5 ) * Speed;
//	Velocity = X * FRand() * Speed * 0.5 + Y * ( FRand() - 0.5 ) * Speed + Z * ( FRand() - 0.5 ) * Speed;
	
	Acceleration = vect(0,0,-160);
//	Acceleration = vect(0,0,-100);
}


event Tick( float DeltaTime )
{

	Velocity += (Acceleration * DeltaTime);
	SetLocation( Location + (Velocity * DeltaTime) );

	DrawScale -= DeltaTime * ScaleFade;

	if ( DrawScale < 0.0 ) Destroy();
}


