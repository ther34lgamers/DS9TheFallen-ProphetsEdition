class DS9_PlasmaThrower_Ring expands CTVE_Quad;

#exec OBJ LOAD FILE=textures\DS9_GriPThrower.utx PACKAGE=DS9.DS9_GriPThrower

#exec TEXTURE IMPORT NAME=DS9_PlasmaThrower_Ring FILE=Textures\GriPTdistort1.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

var float Speed, dist;
var float RotSpeed;
var float GrowthRate;
var CTV_Weapon wpn;

function PostBeginPlay()
{
	wpn = CTV_Weapon( Owner );
	MultiSkins[0]=Texture'DS9_PlasmaThrower_Ring';
}

function Tick( float deltaTime )
{
	local rotator r;
	r = Rotation;
	r.Roll += RotSpeed * deltaTime;
	SetRotation( r );

	ScaleGlow -= deltaTime;
	if( ScaleGlow < 0 )
		Destroy();

	if( wpn != None )
	{
		dist += Speed * DeltaTime;
		SetLocation( wpn.WeaponTipLocation + Vector( wpn.WeaponTipRotation ) * dist );
		SetRotation( wpn.WeaponTipRotation );
	}

	DrawScale += GrowthRate * DeltaTime;
}

state QuickDeath
{
	function Tick( float deltaTime )
	{
		ScaleGlow -= 1 * deltaTime;	// accelerate death
		DrawScale += 50 * deltaTime;
		Global.Tick( deltaTime );
	}
}

