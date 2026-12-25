/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_CardassianMine
*
*  Author        Lee Cooper, Taken over by Simon 00-08-08
*
*  Date          99-09-20
*
*  Portability   Platform dependent (unreal)
*
*  Description   Mine with animating texture.
*********************************************************************************/
class DS9_CardassianMine expands DS9_Drum;

#exec MESH C3DIMPORT MESH=DS9_CardassianMine C3DFILE=MODELS\DS9_CardassianMine.c3d
#exec TEXTURE IMPORT NAME=CardassianMineFlic FILE=Textures\CardassianMineA01.flc

var(Mine) float ExplosionDelayInSeconds;
var(Mine) float CheckForPlayerFrequencyInSeconds;
var(Mine) float CheckForPlayerRadius;

var sound   TimerSound;

/*****************************************************************************
  FUNCTION      PostBeginPlay
  DESCRIPTION:
  REVISIONS:    00-08-09 Simon  -started-
*****************************************************************************/
function PreBeginPlay()
{
    MultiSkins[0] = Texture'CardassianMineFlic';
    SetTimer(CheckForPlayerFrequencyInSeconds, FALSE);
}

auto state Active
{
    /*****************************************************************************
      FUNCTION      TakeDamage
      DESCRIPTION:
      REVISIONS:    00-08-09 Simon  -started-
    *****************************************************************************/
    function TakeDamage(int NDamage, Actor instigatedBy, Vector hitlocation, Vector momentum, name damageType)
    {
        SetTimer(0.1, FALSE);
        GotoState('Exploding');
    }

    /*****************************************************************************
      FUNCTION      Touch
      DESCRIPTION:
      REVISIONS:    00-08-09 Simon  -started-
    *****************************************************************************/
    function Touch(actor Other)
    {
		PlaySound(TimerSound, SLOT_None, , FALSE, 1000, 1.0);
        SetTimer(ExplosionDelayInSeconds, FALSE);
        GotoState('Exploding');
    }

    /*****************************************************************************
      FUNCTION      Timer
      DESCRIPTION:
      REVISIONS:    00-08-09 Simon  -started-
    *****************************************************************************/
    function Timer()
    {
        if(vsize(Level.Player.Location - location) < CheckForPlayerRadius)
        {
        	PlaySound(TimerSound, SLOT_None, 0.3, FALSE, 1000, 1.0);
            SetTimer(ExplosionDelayInSeconds, FALSE);
            GotoState('Exploding');
            return;
        }

        SetTimer(CheckForPlayerFrequencyInSeconds, FALSE);
    }
}

state Exploding
{
    /*****************************************************************************
      FUNCTION      BeginState
      DESCRIPTION:
      REVISIONS:    00-10-29 Simon  -started-
    *****************************************************************************/
    event BeginState()
    {
//        SetPhysics(PHYS_None);
    	bBlockPlayers = FALSE;
        bBlockActors = FALSE;
    }

    /*****************************************************************************
      FUNCTION      Timer
      DESCRIPTION:
      REVISIONS:    00-08-09 Simon  -started-
    *****************************************************************************/
    function Timer()
    {
        Spawn(class'Mine_Explosion', self,, location, rotator(vect(0.0, 0.0, 1.0)));
		Destroy();
    }
}

function PostBeginPlay()
{
	Super.PostBeginPlay();
	SearchForObjectsToAlert();
}

function Destroyed()
{
	SearchForObjectsToNotify();
	Super.Destroyed();
}

