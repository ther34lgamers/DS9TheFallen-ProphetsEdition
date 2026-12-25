// Michel de Messieres

class DS9_ObanakEye expands CTVE_Sprite;

#exec TEXTURE IMPORT NAME=DS9_ObanakEye FILE=Textures\DS9_ParticleWht.pcx
	
var vector oldPos;
var name attachName;

function postBeginPlay()
{
	oldPos = Location;
}

function Tick( float deltaTime )
{
	local CTVE_MultiMesh MM;

	PositionEye();

	MM = NewMultiMesh();
	MM.Lifespan = 0.6;
	MM.ColorFilter.Y = FRand() * 0.2;
	MM.ColorFilter.Z = FRand() * 0.2;
	MM.Velocity = Location - OldPos;
	OldPos = Location;

}

function PositionEye()
{
	local vector  v;
	local rotator r;
	local vector c, d;
	local float dotP;
	local vector BonePos;
	local rotator BoneRot;
	local vector x,y,z;

	if( attachName == '' || Owner == None )
		return;

	Owner.C3DGetAttachPtCoords( attachName, v, r );

	if( attachName == 'LEye' )
		v.z -= 0.5; // kludge to fix bad attachment - too lazy to deal with animed

	Owner.C3DGetJointWorldPos( 'Bip01_Head', BonePos, BoneRot );

	GetAxes( BoneRot, x, y, d );
	d *= -1;

	c = Level.Player.Camera.Location - v;
	c /= VSize( c );

	v += c * 10;

	SetLocation( v );

	dotP = d dot c;

	if( dotP < 0 )
		dotP = 0;
	dotP *= dotP;

	ScaleGlow = dotP * 0.5;
}

