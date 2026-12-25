/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_M4RifleProjFX
*
*  Author        Simon Hallam
*
*  Date          99-11-24
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_M4RifleProjFX expands DS9_Projectile;

//
// import graphic resources we need
//
#exec MESH C3DIMPORT MESH=DS9_M4RifleProjMesh C3DFILE=..\ds9\MODELS\DS9_JemHadarM4RifleProj.c3d

/*****************************************************************************
  FUNCTION:     Explode
  DESCRIPTION:
  REVISIONS:    99-09-09 Simon  -started-
*****************************************************************************/
simulated function Explode(vector HitLocation, vector HitNormal)
{
    Destroy();
}

/*****************************************************************************
  STATE:        Fadeout
  DESCRIPTION:
  REVISIONS:    99-12-02 Simon  -started-
*****************************************************************************/
auto state FadeOut
{
    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:
      REVISIONS:    99-12-02 Simon  -started-
    *****************************************************************************/
    event Tick(float DeltaTime)
    {
        DrawScale -= DeltaTime * 7.0;
        ScaleGlow -= DeltaTime * 7.0;
        if(DrawScale <= 0.0 || ScaleGlow <= 0.0)
            Destroy();
    }

Begin:

    Acceleration = (100000.0 * vector(Rotation));
}

//
// defaults
//
