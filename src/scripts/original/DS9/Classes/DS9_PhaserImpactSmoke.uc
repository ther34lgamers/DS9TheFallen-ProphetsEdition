class DS9_PhaserImpactSmoke extends CTVE_Generator;

/*****************************************************************************
  FUNCTION      PostBeginPlay
  DESCRIPTION:
  REVISIONS:    99-11-16 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
    MaxGenerated = Rand(3) + 1;
}

