class DS9_PhaserImpactParticle1 expands CTVE_Sprite;

#exec TEXTURE IMPORT NAME=JDS9_PhaserImpactParticle1 FILE=Textures\DS9_ParticleOra.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

var float ScaleFade;
var float Speed;

event Spawned()
{
	local vector X, Y, Z;
    local DS9_Projectile OwnerProj;

	GetAxes( Rotation, X, Y, Z );

    OwnerProj = DS9_Projectile(owner);

    if(OwnerProj != None && OwnerProj.HitActor != None && OwnerProj.HitActor != Level)
    {
    	Velocity = X * FRand() * Speed * -0.4 + Y * (FRand() - 0.5) * Speed + Z * (FRand() - 0.5) * Speed;
    }
    else
    {
    	Velocity = X * FRand() * Speed * 0.06 + Y * (FRand() - 0.5) * Speed + Z * (FRand() - 0.5) * Speed;
    }
	
	Acceleration = vect(0,0,-160);
}


event Tick( float DeltaTime )
{

	Velocity += (Acceleration * DeltaTime);
	SetLocation( Location + (Velocity * DeltaTime) );

	DrawScale -= DeltaTime * ScaleFade;

	if ( DrawScale < 0.0 ) Destroy();
}


