/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         ARD_SubspaceMineHalo
*
*  Author        Simon Hallam
*
*  Date          00-03-10
*********************************************************************************/
class ARD_SubspaceMineHalo expands CTV_Quad;

#exec TEXTURE IMPORT NAME=SubspaceMineHaloTexture FILE=Textures\coronavio01.pcx

var float BounceVelocity;
var int   PrevBounceVelocitySign;
var int   CrossZeroCount;

/*****************************************************************************
  STATE:        PhaseInVertical
*****************************************************************************/
auto state PhaseInVertical
{
	function Tick(float DeltaTime)
	{
        local rotator NewRotation;

        NewRotation = rotator( Level.Player.OldCameraLocation - Location );
        SetRotation(NewRotation);

        AxisScale.Z += DeltaTime * 3.0;
        if(AxisScale.Z > 0.4)
            GotoState('PhaseInHorizontal');

        if(ScaleGlow < 0.5)
            ScaleGlow += DeltaTime * 2.0;
	}

    function BeginState()
    {
        AxisScale.X = 0.05;
        AxisScale.Y = 0.05;
        AxisScale.Z = 0.05;
    }

Begin:

}

/*****************************************************************************
  STATE:        PhaseInHorizontal
*****************************************************************************/
state PhaseInHorizontal
{
	function Tick(float DeltaTime)
	{
        local rotator NewRotation;

        NewRotation = rotator(Level.Player.OldCameraLocation - Location);
        SetRotation(NewRotation);

        AxisScale.X += DeltaTime * 3.0;
        if(AxisScale.X > AxisScale.Z)
        {
            AxisScale.Z = AxisScale.X;
            GotoState('PhaseInAll');
        }

        if(ScaleGlow < 0.5)
            ScaleGlow += DeltaTime * 2.0;
	}

Begin:
}

/*****************************************************************************
  STATE:        PhaseInAll
*****************************************************************************/
state PhaseInAll
{
	function Tick(float DeltaTime)
	{
        local rotator NewRotation;

        NewRotation = rotator(Level.Player.OldCameraLocation - Location);
        SetRotation(NewRotation);

        AxisScale.X += DeltaTime * 2.0;
        AxisScale.Z += DeltaTime * 2.0;
        if(AxisScale.X > 1.0)
            GotoState('FadeOut');
	}

Begin:
}

/*****************************************************************************
  STATE:        FadeOut
*****************************************************************************/
state FadeOut
{
	function Tick(float DeltaTime)
	{
        local rotator NewRotation;

        NewRotation = rotator(Level.Player.OldCameraLocation - Location);
        SetRotation(NewRotation);

        if(CrossZeroCount < 3)
        {
            DrawScale += DeltaTime * BounceVelocity;

            if(BounceVelocity > 0.0)
            {
                BounceVelocity -= DrawScale * 4.0;

                if(PrevBounceVelocitySign == 0)
                {
                    PrevBounceVelocitySign = 1;
                    CrossZeroCount++;
                }
            }
            else
            {
                BounceVelocity += DrawScale * 4.0;

                if(PrevBounceVelocitySign == 1)
                {
                    PrevBounceVelocitySign = 0;
                    CrossZeroCount++;
                }
            }
        }

        if(ScaleGlow > 0.0)
            ScaleGlow -= DeltaTime * 0.8;
        else
            Destroy();
	}

    function BeginState()
    {
        DrawScale = AxisScale.X;

        AxisScale.X = 1.0;
        AxisScale.Y = 1.0;
        AxisScale.Z = 1.0;

        BounceVelocity = 0.9;
        PrevBounceVelocitySign = 1;
        CrossZeroCount = 0;
    }

Begin:
}

