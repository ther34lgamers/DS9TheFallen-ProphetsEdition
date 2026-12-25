/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         JER_LaserDrillMachine
*
*  Author        Simon Hallam
*
*  Date          99-10-05
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class JER_LaserDrillMachine expands DS9_Decoration_Jerrado;

//
// import the graphic resources we'll need
//
#exec MESH C3DIMPORT MESH=JerradoLaserDrill C3DFILE=MODELS\JER_LaserDrillMachine.c3d

#exec TEXTURE IMPORT NAME=JerradoLaserDrillActivated01 FILE=Textures\JER_LaserDrillMachine01_a01.PCX
#exec TEXTURE IMPORT NAME=JerradoLaserDrillActivated02 FILE=Textures\JER_LaserDrillMachine01_a02.PCX
#exec TEXTURE IMPORT NAME=JerradoLaserDrillActivated03 FILE=Textures\JER_LaserDrillMachine01_a03.PCX
#exec TEXTURE IMPORT NAME=JerradoLaserDrillActivated04 FILE=Textures\JER_LaserDrillMachine01_a04.PCX

//
// import the sound resources we need
//
#exec AUDIO IMPORT NAME=JER_Audio_Drill_Spinup FILE=sounds\DS9_drill_wind_up.wav
#exec AUDIO IMPORT NAME=JER_Audio_Drill_SpinDown FILE=sounds\DS9_drill_wind_dwn.wav
#exec AUDIO IMPORT NAME=JER_Audio_Drill_Spin FILE=sounds\DS9_drill_run.wav

//
// variables
//
var() float ActivatedAnimationRate;                         // rate at which ActivatedList animation textures get switched
var() int   SpinSustainRepeatCount;                         // number of times we'll play the spin sustain anim before spinning down

var   texture ActivatedList[4];                             // list of textures to cycle when we become "activated"
var   int   ActivatedAnimationIndex;                        // current ActivatedList animation index
var   int   SpinSustainCount;                               // number of times we've played the spin sustain anim

var   DS9_BeamWeaponFX BeamList[3];                         // array of references to laser beam fx
var   vector LaserEmitterList[3];                           // array of locations of beam emitters

var  sound   AudioSpinup;
var  sound   AudioSpindown;
var  sound   AudioSpin;

var  JER_DrillMachineInductor Inductor;

var  actor MatchingTagActor;

var()  name InductorInsertedEvent;
var()  name BeamsStartedEvent;
var()  name BeamsStoppedEvent;

var localized string TricorderBig2b;

function PostBeginPlay()
{	
	Multiskins[2] = Multiskins[0];
	Multiskins[3] = Multiskins[1];	
}

/*****************************************************************************
  FUNCTION:     GetTricorderText
*****************************************************************************/
function String GetTricorderText( int Line )
{
	switch( Line )
	{
		case 1:
			return TricorderName;
			break;
		case 2:
			return TricorderBig1;
			break;
		case 3:
			if( Inductor != None )
				return TricorderBig2b;
			else
				return TricorderBig2;
			break;
		case 4:
			return TricorderSub1;
			break;
		case 5:
			return TricorderSub2;
			break;
		case 6:
			return TricorderSub3;
			break;	
	}
}

/*****************************************************************************
  FUNCTION      CreateBeams
  DESCRIPTION:
  REVISIONS:    99-10-18 Simon  -started-
*****************************************************************************/
function CreateBeams()
{
    local vector FirePointLocation;
    local int i;

    for(i = 0; i < 3; i++)
    {
        BeamList[i] = Spawn(class'JER_LaserDrillMachineBeam', self,, location, rotation);
        BeamList[i].TextureRate = FRand() * 10.0 + 50.0;
        BeamList[i].WaveTravelVelocity = FRand() * 10.0 + 64.0;
    }
}

/*****************************************************************************
  FUNCTION      Timer
  DESCRIPTION:
  REVISIONS:    99-07-19 Simon  -started-
*****************************************************************************/
function Timer()
{
    ActivatedAnimationIndex++;
    if(ActivatedAnimationIndex >= 4)
        ActivatedAnimationIndex = 0;

    MultiSkins[0] = ActivatedList[ActivatedAnimationIndex];
}

/*****************************************************************************
  STATE:        IDontGotMeAnInductorYet
  DESCRIPTION:
  REVISIONS:    00-08-08 Simon  -started-
*****************************************************************************/
auto state IDontGotMeAnInductorYet
{
    /*****************************************************************************
      FUNCTION      Trigger
      DESCRIPTION:
      REVISIONS:    99-10-06 Simon  -started-
    *****************************************************************************/
	function Trigger(actor Other, pawn EventInstigator)
	{
	}
}

/*****************************************************************************
  STATE:        WaitForTrigger
  DESCRIPTION:
  REVISIONS:    99-10-06 Simon  -started-
*****************************************************************************/
state WaitForTrigger
{
    /*****************************************************************************
      FUNCTION      Trigger
      DESCRIPTION:
      REVISIONS:    99-10-06 Simon  -started-
    *****************************************************************************/
	function Trigger(actor Other, pawn EventInstigator)
	{
        if(Inductor != None)
            GoToState('SpinUp');
	}

Begin:

    if(Self.InductorInsertedEvent != '')
       	foreach AllActors(class'Actor', MatchingTagActor, Self.InductorInsertedEvent)
            MatchingTagActor.Trigger(Self, Level.Player);

    SetTimer(ActivatedAnimationRate, TRUE);
}

/*****************************************************************************
  STATE:        SpinUp
  DESCRIPTION:
  REVISIONS:    99-10-06 Simon  -started-
*****************************************************************************/
state SpinUp
{
    /*****************************************************************************
      FUNCTION      Trigger
      DESCRIPTION:
      REVISIONS:    99-10-18 Simon  -started-
    *****************************************************************************/
	function Trigger(actor Other, pawn EventInstigator)
	{
	}

Begin:

    DisableShutdownForSomeTime(10.0);

    ActivatedAnimationIndex = 0;

    PlayAnim('SpinUp');
    PlaySound(AudioSpinup, Slot_NONE, 500);
    FinishAnim();

    GotoState('DrillForAWhile');
}

/*****************************************************************************
  STATE:        DrillForAWhile
  DESCRIPTION:
  REVISIONS:    99-10-06 Simon  -started-
*****************************************************************************/
state DrillForAWhile
{
    /*****************************************************************************
      FUNCTION      Trigger
      DESCRIPTION:
      REVISIONS:    99-10-18 Simon  -started-
    *****************************************************************************/
	function Trigger(actor Other, pawn EventInstigator)
	{
	}

    /*****************************************************************************
      FUNCTION      Timer
      DESCRIPTION:
      REVISIONS:    99-07-19 Simon  -started-
    *****************************************************************************/
    function Timer()
    {
        ActivatedAnimationIndex++;
        if(ActivatedAnimationIndex >= 4)
            ActivatedAnimationIndex = 0;

        MultiSkins[0] = ActivatedList[ActivatedAnimationIndex];
    }

    /*****************************************************************************
      FUNCTION      Tick
      DESCRIPTION:
      REVISIONS:    99-10-18 Simon  -started-
    *****************************************************************************/
	function Tick(float DeltaTime)
	{
        local vector FirePointLocation;
        local rotator dummy;

        C3DGetAttachPtCoords('FirePoint1', FirePointLocation, dummy);
        BeamList[0].SetLocation(FirePointLocation);

        C3DGetAttachPtCoords('FirePoint2', FirePointLocation, dummy);
        BeamList[1].SetLocation(FirePointLocation);

        C3DGetAttachPtCoords('FirePoint3', FirePointLocation, dummy);
        BeamList[2].SetLocation(FirePointLocation);
    }

Begin:

//    if(Self.Event != '')
//       	foreach AllActors(class'Actor', MatchingTagActor, Self.Event)
//            MatchingTagActor.Trigger(Self, Level.Player);

    if(Self.BeamsStartedEvent != '')
       	foreach AllActors(class'Actor', MatchingTagActor, Self.BeamsStartedEvent)
            MatchingTagActor.Trigger(Self, Level.Player);

    CreateBeams();

    PlaySound(AudioSpin, Slot_Talk, 500);
    SpinSustainCount = 0;
    while(SpinSustainCount < SpinSustainRepeatCount)
    {
        PlayAnim('SpinSustain');
        FinishAnim();
        SpinSustainCount++;
    }

    GotoState('SpinDown');
}

/*****************************************************************************
  STATE:        SpinDown
  DESCRIPTION:
  REVISIONS:    99-10-18 Simon  -started-
*****************************************************************************/
state SpinDown
{
    /*****************************************************************************
      FUNCTION      Trigger
      DESCRIPTION:
      REVISIONS:    99-10-18 Simon  -started-
    *****************************************************************************/
	function Trigger(actor Other, pawn EventInstigator)
	{
	}

    /*****************************************************************************
      FUNCTION      StopBeams
      DESCRIPTION:
      REVISIONS:    99-10-22 Simon  -started-
    *****************************************************************************/
	function StopBeams()
	{
        local int i;

        for(i = 0; i < 3; i++)
            BeamList[i].GotoState('OwnerStoppedFiring');
    }

Begin:

    if(Self.BeamsStoppedEvent != '')
       	foreach AllActors(class'Actor', MatchingTagActor, Self.BeamsStoppedEvent)
            MatchingTagActor.Trigger(Self, Level.Player);

    StopBeams();
    PlaySound(AudioSpindown, Slot_Talk, 500);
    PlayAnim('SpinDown');
    FinishAnim();
    GotoState('WaitForTrigger');
}

//
// preset defaults
//
