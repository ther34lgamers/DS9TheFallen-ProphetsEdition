class DS9_PhaserImpactParticle3 expands CTVE_Sprite;

//#exec TEXTURE IMPORT NAME=JDS9_PhaserImpactParticle3 FILE=Textures\DS9_ParticleWht.pcx GROUP=Skins Mips=Off Mask=Off Flags=2
#exec TEXTURE IMPORT NAME=JDS9_PhaserImpactParticle3 FILE=Textures\FedImpactDrip.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

var float ScaleFade;
var float Speed;

event Spawned()
{
	local vector X, Y, Z;
	local vector Pos;

	GetAxes( Rotation, X, Y, Z );

//	Pos = Location + Y * ( FRand() - 0.5 ) * 10.0 + Z * ( FRand() - 0.5 ) * 10.0;
//	Pos = Location + Y * ( FRand() - 0.5 ) * 10.0 + Z * ( FRand() ) * -10.0;
	Pos = Location + Y * ( FRand() - 0.5 ) * 5.0 + Z * ( FRand() ) * -5.0;
	
	SetLocation( Pos );

	Velocity = vect(0,0,0);
	
//	Acceleration = vect(0,0,-100);
	Acceleration = vect(0,0,-160);

    DrawScale = (Frand() * 0.5) + 0.1;
}


event Tick( float DeltaTime )
{

	Velocity += (Acceleration * DeltaTime);
	SetLocation( Location + (Velocity * DeltaTime) );

	DrawScale -= DeltaTime * ScaleFade;

	if ( DrawScale < 0.0 ) Destroy();
}


