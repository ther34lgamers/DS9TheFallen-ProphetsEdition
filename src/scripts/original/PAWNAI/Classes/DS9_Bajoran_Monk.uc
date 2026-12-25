
//=============================================================================
//
//	DS9_Bajoran_Monk
//
//=============================================================================

class DS9_Bajoran_Monk expands DS9_FriendlyAI;


//=============================================================================
//
//	Resources
//
//=============================================================================
// animation triggers

#exec MESH C3DIMPORT	MESH=BajMonk	C3DFILE=MODELS\DS9_BajoranMonk2.c3d CHARSCALE=94
#exec MESH C3DALTMESH	MESH=BajMonk	ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=BajMonk BONE=Thumb1-L H11=-0.906309 H12=-0.422618 H13=0.000000 H21=0.422618 H22=-0.906309 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=BajMonk BONE=Thumb1-L R11=0.013908 R12=0.697804 R13=-0.716156 R21=-0.799262 R22=-0.422608 R23=-0.427301 R31=-0.600825 R32=0.578338 R33=0.551850 R41=0.444704 R42=1.726042 R43=1.956163 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=BajMonk BONE=Thumb2-L H11=-0.342021 H12=-0.939695 H13=0.000000 H21=0.939695 H22=-0.342021 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=BajMonk BONE=Thumb2-L R11=0.386242 R12=0.697545 R13=0.603536 R21=-0.480314 R22=-0.406509 R23=0.777211 R31=0.787479 R32=-0.590077 R33=0.178027 R41=0.000000 R42=-0.000000 R43=1.714568 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=BajMonk BONE=Thumb1-R H11=-0.965926 H12=-0.258819 H13=0.000000 H21=0.258819 H22=-0.965926 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=BajMonk BONE=Thumb1-R R11=0.888635 R12=-0.230873 R13=0.396309 R21=0.061177 R22=0.916029 R23=0.396464 R31=-0.454556 R32=-0.328060 R33=0.828125 R41=-1.806358 R42=0.450291 R43=2.317038 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=BajMonk BONE=Thumb2-R H11=0.000000 H12=1.000000 H13=0.000000 H21=-1.000000 H22=0.000000 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=BajMonk BONE=Thumb2-R R11=0.376829 R12=-0.851382 R13=0.364899 R21=0.840683 R22=0.148947 R23=-0.520643 R31=0.388916 R32=0.502957 R33=0.771868 R41=0.000000 R42=-0.000000 R43=1.663461 RFLAG=4

#exec MESH NOTIFY MESH=BajMonk SEQ=ActivateCard			TIME=0.05	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=BajMonk SEQ=ActivateCard			TIME=0.50	FUNCTION=HoldCard

#exec MESH NOTIFY MESH=BajMonk SEQ=Death2				TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajMonk SEQ=Death1				TIME=0.42	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajMonk SEQ=BlownF				TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajMonk SEQ=BlownB				TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajMonk SEQ=BlownR				TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajMonk SEQ=BlownL				TIME=0.516	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=BajMonk SEQ=walkb				TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajMonk SEQ=walkb				TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajMonk SEQ=walkf				TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajMonk SEQ=walkf				TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajMonk SEQ=walkl				TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajMonk SEQ=walkl				TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajMonk SEQ=walkr				TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajMonk SEQ=walkr				TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajMonk SEQ=runb					TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajMonk SEQ=runb					TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajMonk SEQ=runf					TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajMonk SEQ=runf					TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajMonk SEQ=runl					TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajMonk SEQ=runl					TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajMonk SEQ=runr					TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajMonk SEQ=runr					TIME=0.99	FUNCTION=FootStep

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
	dlog("AI-BMonk : Cowering, CowerDone   :"$Self);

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
	dlog("AI-BMonk : Work, Begin   :"$Self);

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
	dlog("AI-BMonk : Attack, Begin   :"$Self);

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
