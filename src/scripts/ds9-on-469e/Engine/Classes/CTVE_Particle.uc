//=============================================================================
// CTVE_Particle
//=============================================================================
class CTVE_Particle expands CTVE_Sprite
	native;

// Camera facing textured sprite

#exec TEXTURE IMPORT NAME=BallParticle FILE=Textures\CTVE_Glow_01.PCX GROUP=Skins

//-------------------------------------------

//****************
event Spawned()
//****************
{
	Velocity = VRand() * 100.0;
	Acceleration = vect(0,0,-160);
}

// NOTE: Particles used to move themselves before a new physics state was added
// and they are now moved on the C++ side. Because there could be hundreds of 
// particles alive at once, this change became necessary to keep speed up. The
// legacy code is left here as a reference for using MultiMesh. GEP.

/*
function TickMultiMesh( float DeltaTime, CTVE_MultiMesh MM )
{
	local float VelocitySize;

	if ( Owner != None && CTVE_Generator(Owner) != None && CTVE_Generator(Owner).bIsWindy )
		MM.Acceleration = CTVE_Generator(Owner).Forces;

	VelocitySize = VSize(MM.Velocity);
	if ( VelocitySize > 0 )
		MM.Velocity -= ( MM.Velocity * (Deceleration / VSize(MM.Velocity) * DeltaTime) );
	MM.Velocity += (MM.Acceleration * DeltaTime);
	MM.Location += (MM.Velocity * DeltaTime);
	MM.ScaleGlow=FMin(1.0,MM.LifeSpan);
	MM.DrawScale*=MM.ScaleGlow;

	MM.LifeSpan -= DeltaTime;
	if ( MM.LifeSpan <= 0.0 )
		MM.Delete();
}

event Tick( float DeltaTime )
{
	local float VelocitySize;
	local CTVE_MultiMesh MM;

	if ( MultiMesh != None )
	{
		MM = MultiMesh.GetFirst();
		while( MM != None )
		{
			TickMultiMesh( DeltaTime, MM );
			MM = MultiMesh.GetNext();
		}
	}

	else
	{
		if ( Owner != None && CTVE_Generator(Owner) != None && CTVE_Generator(Owner).bIsWindy )
			Acceleration = CTVE_Generator(Owner).Forces;
		VelocitySize = VSize(Velocity);
		if ( VelocitySize > 0 )
			Velocity -= ( Velocity * (Deceleration / VSize(Velocity) * DeltaTime) );
		Velocity += (Acceleration * DeltaTime);
		SetLocation( Location + (Velocity * DeltaTime) );
		ScaleGlow=FMin(1.0,LifeSpan);
		DrawScale*=ScaleGlow;
	}

}
*/

defaultproperties
{
      Physics=16
      LifeSpan=1.000000
      Texture=Texture'Engine.Skins.BallParticle'
      DrawScale=0.010000
}
