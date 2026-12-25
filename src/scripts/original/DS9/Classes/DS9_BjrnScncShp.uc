/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_BjrnScncShp
*
*  Author        Paul Im
*
*********************************************************************************/
class DS9_BjrnScncShp expands Decoration;


#exec MESH C3DIMPORT	MESH=DS9_BjrnScncShp		C3DFILE=MODELS\BjrnScncShp.c3d

var() float ExplosionSize;
var() float ExplosionPartSize;
var() float ExplosionPower;
var() float ExplosionParticleSize;
var() float ExplosionParticleAcceleration;
var() float ExplosionParticleFadeRate;
var() float NumberOfParticles;
var() float RingSize;

function Trigger( actor Other, pawn EventInstigator )
{
	gotoState('blowup');
}
    

state blowup
{
	function beginState()
	{
		local int i;
		local DS9_BjrnScncShpExp ob;
		local DS9_BjrnScncShpPart1 obPart1;
		local DS9_BjrnScncShpPart2 obPart2;
		local DS9_BjrnScncShpPart3 obPart3;
		local DS9_BjrnScncShpPart4 obPart4;
		local DS9_BjrnScncShpParticle pfly;
		local DS9_BjrnScncShpRing ring;
		local vector flyDirection;

		
		ob = spawn(class'DS9_BjrnScncShpExp',self,,Location,Rotation);
		ob.DrawScale = ExplosionSize;
		ob.ExplosionStart();
		
		obPart1 = spawn(class'DS9_BjrnScncShpPart1',self,,Location,Rotation);
		obPart1.DrawScale = ExplosionPartSize;		
		obPart1.velocity = Vrand() * ExplosionPower ;
		obPart1.x = Frand() * 35000;
		obPart1.y = Frand() * 35000;
		obPart1.z = Frand() * 35000;
		obPart1.SetPhysics( PHYS_Particle );
		

		obPart2 = spawn(class'DS9_BjrnScncShpPart2',self,,Location,Rotation);
		//obPart2.texture = obPart1.texture;
		//obPart2.Skin = obPart1.Skin;
		obPart2.DrawScale = ExplosionPartSize;		
		obPart2.velocity = Vrand() * ExplosionPower ;
		obPart2.x = Frand() * 35000;
		obPart2.y = Frand() * 35000;
		obPart2.z = Frand() * 35000;
		obPart2.SetPhysics( PHYS_Particle );


		obPart3 = spawn(class'DS9_BjrnScncShpPart3',self,,Location,Rotation);
		//obPart3.texture = obPart1.texture;
		//obPart3.Skin = obPart1.Skin;
		obPart3.DrawScale = ExplosionPartSize;		
		obPart3.velocity = Vrand() * ExplosionPower ;
		obPart3.x = Frand() * 35000;
		obPart3.y = Frand() * 35000;
		obPart3.z = Frand() * 35000;
		obPart3.SetPhysics( PHYS_Particle );

		

		ring = spawn(class'DS9_BjrnScncShpRing',self,,Location,Rotation);
		ring.drawScale = RingSize;

		for(i=0;i<5;i++)
		{
			obPart4 = spawn(class'DS9_BjrnScncShpPart4',self,,Location,Rotation);
			//obPart4.texture = obPart1.texture;
			//obPart4.Skin = obPart1.Skin;
			obPart4.DrawScale = ExplosionPartSize;		
			obPart4.velocity = Vrand() * ExplosionPower;
			obPart4.x = Frand() * 65000;
			obPart4.y = Frand() * 65000;
			obPart4.z = Frand() * 65000;
			obPart4.SetPhysics( PHYS_Particle );
			spawn(class'DS9_BjrnScncShpDisinitFx',obPart4,,Location,Rotation);			
		}		
		for(i=0;i<NumberOfParticles;i++)
		{
			pfly = spawn(class'DS9_BjrnScncShpParticle',self,,Location,Rotation);
			pfly.DrawScale = ExplosionParticleSize;		
			pfly.velocity = Vrand() * ExplosionPower;	
			pfly.Acceleration = ExplosionParticleAcceleration;
			pfly.FadeRate = ExplosionParticleFadeRate;
			pfly.SetPhysics( PHYS_Particle );			
		}		
		Destroy();
	}
}

