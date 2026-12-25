
//=============================================================================
//
//	DS9_JemHadar.
//
//	SuperClass for all JemHadar
//
//=============================================================================

class DS9_JemHadar expands DS9_PawnAI;

var(AI_Startup)		bool		bStartOffCloaked;	// set this to have the jem haddar start out cloaked

//*******************************************************************************
//	StartUpAI2
//*******************************************************************************
State StartUpAI2
{
ignores	Tick,
		HearNoise,
		Bump,
		AnimEnd,
		Spawned,
//		Destroyed,
		Expired,
		GainedChild,
		LostChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		Timer,
		HitWall,
		ZoneChange,
		Touch,
		UnTouch,
		BaseChange,
		Attach,
		Detach,
		KillCredit,
		SpecialHandling,
		EncroachingOn,
		EncroachedBy,
		KilledBy,
		PreTeleport,
		PostTeleport;
Begin:
	dlog("AI : StartupAI2, Begin  :"$Self);

	TweenToFighter(0.01);

	if ( bTransported )
		bHidden = FALSE;

	if ( bCloaks )
		CloakDevice = Spawn( CloakDeviceClass, Self,, Self.Location, Self.Rotation);

	if ( CloakDevice == None )
	{
		ELog("AI-JH : StartupAI2 - Unable to Create Cloak Device : CloakDeviceClass="$CloakDeviceClass$"    :"$Self);
		bCloaks = FALSE;
		bIsCloaked = FALSE;
	}
	else
	{
		if ( bStartOffCloaked )
		{
			bIsCloaked = TRUE;
			CloakDevice.Cloak();
			LastCloakTime = Level.TimeSeconds;
		}
		else
			bIsCloaked = FALSE;
	}

	if ( bTransportsIn && !bTransported )
	{
		bHidden = FALSE;
		Acceleration = Vect(0,0,0);
		bTransported = TRUE;
//		BroadCastMessage("BeamInDeviceClass ="$BeamInDeviceClass);
		TransporterBeamIn(BeamInDeviceClass, self);
		Sleep(4.8);
	}

	if ( bIdleTillPlayer )
		GotoState('Stasis');
	else
		ChooseNextState();

}


