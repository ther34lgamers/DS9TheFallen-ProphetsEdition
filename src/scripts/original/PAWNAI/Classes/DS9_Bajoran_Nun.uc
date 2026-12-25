
//=============================================================================
//
//	DS9_Bajoran_Nun
//
//=============================================================================

class DS9_Bajoran_Nun expands DS9_FriendlyAI;

//=============================================================================
//
//	Resources
//
//=============================================================================
// animation triggers

#exec MESH C3DIMPORT		MESH=BajNun		C3DFILE=MODELS\DS9_BajorianNun.c3d CHARSCALE=87
#exec MESH C3DALTMESH		MESH=BajNun		ALTMESH=shared.FeMale
#exec MESH C3DALTMESH		MESH=BajNun		ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=BajNun BONE=Thumb1-L H11=0.087155 H12=-0.996196 H13=0.000000 H21=0.996196 H22=0.087155 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=BajNun BONE=Thumb1-L R11=0.287490 R12=0.213011 R13=-0.933799 R21=-0.916706 R22=-0.221277 R23=-0.332703 R31=-0.277497 R32=0.951665 R33=0.131653 R41=-0.287572 R42=0.925125 R43=1.474129 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=BajNun BONE=Thumb2-L H11=0.984808 H12=-0.173648 H13=0.000000 H21=0.173648 H22=0.984808 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=BajNun BONE=Thumb2-L R11=-0.500183 R12=0.833099 R13=0.236148 R21=-0.862059 R22=-0.453348 R23=-0.226567 R31=-0.081696 R32=-0.316898 R33=0.944935 R41=0.000000 R42=-0.000000 R43=1.663460 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=BajNun BONE=Thumb1-R H11=-0.500000 H12=0.866026 H13=0.000000 H21=-0.866026 H22=-0.500000 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=BajNun BONE=Thumb1-R R11=0.968754 R12=0.051600 R13=-0.242667 R21=0.047333 R22=0.921741 R23=0.384953 R31=0.243535 R32=-0.384403 R33=0.890483 R41=-1.396926 R42=-0.273291 R43=1.114071 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=BajNun BONE=Thumb2-R H11=0.996195 H12=0.087156 H13=0.000000 H21=-0.087156 H22=0.996195 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=BajNun BONE=Thumb2-R R11=0.050728 R12=-0.912640 R13=0.405606 R21=0.905682 R22=0.213203 R23=0.366449 R31=-0.420913 R32=0.348761 R33=0.837376 R41=0.000000 R42=-0.000000 R43=1.663461 RFLAG=4

#exec MESH NOTIFY MESH=BajNun SEQ=ActivateCard		TIME=0.05	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=BajNun SEQ=ActivateCard		TIME=0.50	FUNCTION=HoldCard

#exec MESH NOTIFY MESH=BajNun SEQ=Death2				TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajNun SEQ=Death1				TIME=0.42	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajNun SEQ=BlownF				TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajNun SEQ=BlownB				TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajNun SEQ=BlownR				TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajNun SEQ=BlownL				TIME=0.516	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=BajNun SEQ=walkb					TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajNun SEQ=walkb					TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajNun SEQ=walkf					TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajNun SEQ=walkf					TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajNun SEQ=walkl					TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajNun SEQ=walkl					TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajNun SEQ=walkr					TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajNun SEQ=walkr					TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajNun SEQ=runb					TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajNun SEQ=runb					TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajNun SEQ=runf					TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajNun SEQ=runf					TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajNun SEQ=runl					TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajNun SEQ=runl					TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajNun SEQ=runr					TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajNun SEQ=runr					TIME=0.99	FUNCTION=FootStep


//=============================================================================
//
//	Global Variables ( Global to this Class )
//
//=============================================================================
// modifyable vars
var(AI_MeleeCombat)	int		PunchDamage;
var(AI_MeleeCombat) int		PunchMomentum;

//=============================================================================
// Misc	
//=============================================================================
function PostBeginPlay()
{
	Extents.X = 10;
	Extents.Y = 10;
	Extents.Z = 10;

	AltExtents.X = 10;
	AltExtents.Y = 10;
	AltExtents.Z = 10;

	Super.PostBeginPlay();
}

function PlayDeath()
{
	if	( ( AnimSequence == 'PrayStart' ) || ( AnimSequence == 'PrayIdle' ) )
		PlayAnim('PrayDeath', 1.0, 0.1 );
	else if ( GetAnimGroup(AnimSequence) == 'Ducking' )
		PlayCrouchDeath('Killed');
	else if ( FRand() < 0.5 )
		PlayDeath1();
	else
		PlayDeath2();
		
}

function PlayStandToCrouch()
{
	PlayAnim('PrayStart', 1.0, 0.1);
}

function PlayCowerCrch()
{
	PlayAnim('PrayIdle', 1.0, 0.1);
}

function PlayCowerCrchLook()
{
	PlayAnim('PrayIdle', 1.0, 0.1);
}

function PlayPreyStandUp()
{
	PlayAnim('PrayUp', 1.0, 0.1);
}

//*****************************************************************************
//	Cowering
//*****************************************************************************
State Cowering
{
ignores	HearNoise,
		EncroachingOn,
		EncroachedBy,
		Touch,
		AnimEnd,
		Spawned,
		GainedChild,
		LostChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		HitWall,
		ZoneChange,
		UnTouch,
		BaseChange,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

CowerDone:
	dlog("AI-BN : Cowering, CowerDone   :"$Self);

	if ( AnimSequence == 'PrayIdle'	|| AnimSequence == 'PrayStart' )
	{
		PlayPreyStandUp();
		FinishAnim();
	}

	if ( NextState == '' )
		ChooseNextState();
	else
		GotoState( NextState, NextLabel );
}

//*******************************************************************************
//	Work
//*******************************************************************************
State Work
{
ignores	HearNoise,
		AnimEnd,
		Spawned,
		Expired,
		GainedChild,
		LostChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		Timer,
		HitWall,
		Falling,
		Landed,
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
	dlog("AI-BN : Work, Begin   :"$Self);

	GotoState('Roaming','Begin');
}


//*******************************************************************************
//	Attack
//*******************************************************************************
State Attack
{
ignores	HearNoise,
		Tick,
		Bump,
		EncroachingOn,
		EncroachedBy,
		Touch,
		AnimEnd,
		Spawned,
		GainedChild,
		LostChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		HitWall,
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

Begin:
	dlog("AI-BN : Attack, Begin   :"$Self);

	GotoState('Cowering','Begin');
}




//=============================================================================
//	General Functions
//=============================================================================
////////////////////////////////////////////////////////////////////////////////////
//	Function:		ChooseLeader
//	Purpose:		To Choose A Leader among a group of attackers
//	Parameters:		none
//	Return Val:		none
//	Date:			8/30/99
//	Version:		1.0
//	NOTE:			this should handle all cases
//					1) if the pawn is the only entry in the enemy list he becomes the leader
//					2) as each item is added to the enemy list of the enemy they check the first entry
//						and get the leadership info from them
//					so by default the first one on the scene becomes the leader, and all later additions
//					will follow that one
////////////////////////////////////////////////////////////////////////////////////
function ChooseLeader( float Radius )
{
}




//=============================================================================
//
//	Constructor, Default Values
//
//=============================================================================
