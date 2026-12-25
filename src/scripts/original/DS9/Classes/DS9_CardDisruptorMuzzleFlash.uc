/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_CardDisruptorMuzzleFlash
*
*  Author        Simon Hallam
*
*  Date          99-11-17
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_CardDisruptorMuzzleFlash expands CTV_MuzzleFlash;

#exec TEXTURE IMPORT NAME=CarDisruptorMuzzleFlash FILE=..\ds9\Textures\CarDisruptorMuzzleFlash.PCX GROUP=Skins

/*****************************************************************************
  FUNCTION:     Fire
  DESCRIPTION:
  REVISIONS:    00-10-15 Simon -started-
*****************************************************************************/
function Fire()
{
    bHidden = FALSE;
    DrawScale = MaxDrawScale;
	ScaleGlow = 1.0;
    GotoState('FadeOut');
}

/*****************************************************************************
  STATE:        Idle
  DESCRIPTION:
  REVISIONS:    00-10-15 Simon  -started-
*****************************************************************************/
auto state Idle
{
    /*****************************************************************************
      FUNCTION:     BeginState
      DESCRIPTION:
      REVISIONS:    00-10-15 Simon -started-
    *****************************************************************************/
    event BeginState()
    {
        bHidden = TRUE;
    	DrawScale = 0.0;
	    ScaleGlow = 1.0;
    }

    /*****************************************************************************
      FUNCTION:     EndState
      DESCRIPTION:
      REVISIONS:    00-10-15 Simon -started-
    *****************************************************************************/
    event EndState()
    {
        bHidden = FALSE;
    }
}

/*****************************************************************************
  STATE:        FadeOut
  DESCRIPTION:  yousay weesa gonna fadeout & die?
  REVISIONS:    00-10-15 Simon  -started-
*****************************************************************************/
state FadeOut
{
    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:  the sprite fades out, we kill ourself when ScaleGlow is less
                    than Zero
      REVISIONS:    99-08-18 Simon -started-
    *****************************************************************************/
    function Tick(float DeltaTime)
    {
        LockToWeaponTip();

        ScaleGlow -= 8.0 * DeltaTime;

        if(ScaleGlow < 0.0)
            GotoState('Idle');
    }
}

