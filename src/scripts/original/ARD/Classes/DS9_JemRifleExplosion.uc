/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_JemRifleExplosion
*
*  Author        Simon Hallam
*
*  Date          00-01-24
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_JemRifleExplosion expands CTV_QuadAnim;

//
// inport the graphic resources we need
//
#exec Texture Import Name=JemRifleExplosionTexture_00 File=textures\jemr100.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=JemRifleExplosionTexture_01 File=textures\jemr101.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=JemRifleExplosionTexture_02 File=textures\jemr102.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=JemRifleExplosionTexture_03 File=textures\jemr103.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=JemRifleExplosionTexture_04 File=textures\jemr104.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=JemRifleExplosionTexture_05 File=textures\jemr105.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=JemRifleExplosionTexture_06 File=textures\jemr106.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=JemRifleExplosionTexture_07 File=textures\jemr107.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=JemRifleExplosionTexture_08 File=textures\jemr108.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=JemRifleExplosionTexture_09 File=textures\jemr109.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=JemRifleExplosionTexture_10 File=textures\jemr110.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=JemRifleExplosionTexture_11 File=textures\jemr111.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=JemRifleExplosionTexture_12 File=textures\jemr112.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=JemRifleExplosionTexture_13 File=textures\jemr113.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=JemRifleExplosionTexture_14 File=textures\jemr114.pcx Mips=Off Mask=Off Flags=2

//
// variables
//
var CTVE_MultiMesh StationaryMM, CameraFacingMM;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:
  REVISIONS:    00-02-04 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
    local Rotator		NewRot;
	local Vector		camVec;
	local Ds9_Projectile OwnerProj;


    Super.PostBeginPlay();
    SetLocation(Location + vector(Rotation) * 16.0);

	camVec = Level.Player.OldCameraLocation - Location;
    NewRot = Rotation;
    NewRot.Roll += Rand(65536);
											// move it forw
	if(owner.isa('Ds9_Projectile'))
	{
		OwnerProj = Ds9_Projectile(owner);
		//BroadCastMessage( OwnerProj.HitActor);
		if(OwnerProj.HitActor.isa('Pawn'))
		{
			Velocity = OwnerProj.Velocity / 30;
		}
	}
	//BroadCastMessage( Owner );
	
    SetRotation(NewRot);
    StationaryMM = NewMultiMesh();
    StationaryMM.Rotation = NewRot;
    StationaryMM.Texture = Texture;
															// Take out the if 90 from camera
	StationaryMM.ScaleGlow =  (abs(  vector(NewRot) dot Normal(camVec)  ) * 10) - 3 ;

	//BroadCastMessage( StationaryMM.ScaleGlow );
	//BroadCastMessage(  abs(  vector(NewRot) dot Normal(camVec)  ) );
	

    CameraFacingMM = NewMultiMesh();
    CameraFacingMM.Texture = Texture;
	
	
}

auto state DoStuff
{
    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:
      REVISIONS:    00-02-04 Simon  -started-
    *****************************************************************************/
    function Tick(float DeltaTime)
    {
        if(bStickToOwner)
            SetLocation(Owner.Location);

        CameraFacingMM.Rotation = rotator(Level.Player.OldCameraLocation - Location);
    }

    /*****************************************************************************
      FUNCTION:     Timer
      DESCRIPTION:  Increment counter and display new frame
      REVISIONS:    00-02-04 Simon  -started-
    *****************************************************************************/
    function Timer()
    {
    	i++;
    	if(i >= NumFrames)
        {
            Destroy();
            return;
        }

        StationaryMM.Texture = TextureArray[i];
        CameraFacingMM.Texture = TextureArray[i];

    	SetTimer(Rate, FALSE);
    }
}

//
// defaults
//
