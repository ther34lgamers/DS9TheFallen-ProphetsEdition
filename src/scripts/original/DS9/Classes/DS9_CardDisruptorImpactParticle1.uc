

class DS9_CardDisruptorImpactParticle1 expands CTVE_Sprite;

//#exec TEXTURE IMPORT NAME=JDS9_CardDisImpactParticle1 FILE=Textures\DS9_ParticleOra.pcx GROUP=Skins Mips=Off Mask=Off Flags=2
#exec TEXTURE IMPORT NAME=JDS9_CardDisImpactParticle1 FILE=Textures\ParticleRed.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

var float ScaleFade;
var float Speed;

event Spawned()
{
	local vector X, Y, Z;

//	Velocity = VRand() * 100.0;
//	if ( Velocity.X < 0 ) Velocity.X *= -1.0;


	GetAxes( Rotation, X, Y, Z );

	Velocity = X * FRand() * Speed * 0.04 + Y * ( FRand() - 0.5 ) * Speed + Z * ( FRand() - 0.5 ) * Speed;

	
	Acceleration = vect(0,0,-160);

}


event Tick( float DeltaTime )
{

	Velocity += (Acceleration * DeltaTime);
	SetLocation( Location + (Velocity * DeltaTime) );

	DrawScale -= DeltaTime * ScaleFade;

	if ( DrawScale < 0.0 ) Destroy();
}


