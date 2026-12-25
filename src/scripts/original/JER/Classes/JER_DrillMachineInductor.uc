/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         JER_DrillMachineInductor
*
*  Author        Simon Hallam
*
*  Date          00-08-07
*
*  Portability   Platform dependent (unreal)
*********************************************************************************/
class JER_DrillMachineInductor expands DS9_Inductor;

var JER_LaserDrillMachine theSlot;

function PlaceInductor(vector NewLoc, Rotator NewRot)
{
}

state GetPlayerIntoPosition
{
	event BeginEvent()
	{
		// success
    	DropFrom(Level.Player.Location);		// player no longer has inductor
	    SetPhysics( PHYS_None );				// we are fully controlled
		HudMessage(PlacedInductor);
		GotoState('Sliding');
	}

	event EndEvent()
	{
		GotoState('Idle');		// it failed - player couldn't get into position
	}

	event BeginState()
	{
		if(Level.Player.SetPlayerActivate(BeginSlide + vector(Rotation) * 32.0,
                                          rotator(-vector(Rotation)),
                                          TRUE,
                                          TRUE,
                                          'Pickup',
                                          self) == FALSE)
        {
			GotoState('Idle');	// failed
        }
	}
}

state Finished
{
	function Tick( float deltaTime )
	{
        local vector InductorPlaceLocation;
        local rotator InductorPlaceRotation;
        theSlot.C3DGetAttachPtCoords('InductorPoint1', InductorPlaceLocation, InductorPlaceRotation);
        SetLocation(InductorPlaceLocation);
        SetRotation(InductorPlaceRotation);
	}

	function BeginState()
	{
        theSlot.Inductor = self;
        theSlot.GoToState('WaitForTrigger');
		MultiSkins[1] = Texture'DS9_Inductor_On';
	}
}

state Idle
{
}

function Activate()
{
	local JER_LaserDrillMachine SlotCandidate;
    local vector InductorPlaceLocation;
    local rotator InductorPlaceRotation;

	if( InSoftwareMode() )
		bHidden = true;

	ForEach RadiusActors(class'JER_LaserDrillMachine', SlotCandidate, CloseEnough, Level.Player.Location)
		theSlot = SlotCandidate;



	if(theSlot == None)
	{
		HudMessage(NoInductorClose);
		return;
	}

    theSlot.C3DGetAttachPtCoords('InductorPoint1', InductorPlaceLocation, InductorPlaceRotation);
	BeginSlide = InductorPlaceLocation;// + vector(NewRot) * 16.0;
	EndSlide = InductorPlaceLocation;
	SetRotation(InductorPlaceRotation);
	GotoState('GetPlayerIntoPosition');
}

