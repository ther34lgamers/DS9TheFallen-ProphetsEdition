
//=============================================================================
//
//	DS9_Bajoran_FeMale
//
//=============================================================================

class DS9_Bajoran_FeMale expands DS9_FriendlyAI;


//=============================================================================
//
//	Resources
//
//=============================================================================
// animation triggers

#exec MESH C3DIMPORT	MESH=BajFeMale	C3DFILE=MODELS\DS9_BajoranFemale.c3d CHARSCALE=92
#exec MESH C3DALTMESH	MESH=BajFeMale	ALTMESH=shared.FeMale
#exec MESH C3DALTMESH	MESH=BajFeMale	ALTMESH=shared.Male

#exec MESH NOTIFY MESH=BajFeMale SEQ=ActivateCard		TIME=0.05	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=BajFeMale SEQ=ActivateCard		TIME=0.50	FUNCTION=HoldCard

#exec MESH NOTIFY MESH=BajFemale SEQ=TricorderScanLoop	TIME=0.10	FUNCTION=PlayTricorderScanSound
#exec MESH NOTIFY MESH=BajFemale SEQ=TricorderScan1		TIME=0.10	FUNCTION=PlayTricorderScanSound
#exec MESH NOTIFY MESH=BajFemale SEQ=TricorderScan2		TIME=0.10	FUNCTION=PlayTricorderScanSound
#exec MESH NOTIFY MESH=BajFemale SEQ=TricorderIdle		TIME=0.10	FUNCTION=PlayTricorderScanSound

#exec MESH NOTIFY MESH=BajFeMale SEQ=Death2				TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajFeMale SEQ=Death1				TIME=0.42	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajFeMale SEQ=BlownF				TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajFeMale SEQ=BlownB				TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajFeMale SEQ=BlownR				TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajFeMale SEQ=BlownL				TIME=0.516	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=BajFeMale SEQ=walkb				TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFeMale SEQ=walkb				TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFeMale SEQ=walkf				TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFeMale SEQ=walkf				TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFeMale SEQ=walkl				TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFeMale SEQ=walkl				TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFeMale SEQ=walkr				TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFeMale SEQ=walkr				TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFeMale SEQ=runb				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFeMale SEQ=runb				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFeMale SEQ=runf				TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFeMale SEQ=runf				TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFeMale SEQ=runl				TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFeMale SEQ=runl				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFeMale SEQ=runr				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFeMale SEQ=runr				TIME=0.99	FUNCTION=FootStep

//=============================================================================
//
//	Global Variables ( Global to this Class )
//
//=============================================================================
// modifyable vars
var (AI_MeleeCombat) int	PunchDamage;
var (AI_MeleeCombat) int	PunchMomentum;

//=============================================================================
//
//	Function Definitions
//
//=============================================================================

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

////////////////////////////////////////////////////////////////////////////////////
//	Function:		CreateTricorder
//	Purpose:		Creates the Tricorder for the pawns which have them
//	Parameters:		none
//	Date:			8/10/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function CreateTricorder()
{
	if ( TriCorder == None )
	{
		TriCorder = spawn( class'BAJ_InfoPad_Actor',self,'', Self.Location, Self.Rotation);
		if ( TriCorder == None )
			elog("AI-BF :  Work, CreateTricorder()  Failed to create Tricorder     "$Self);
		else
		{
			// put Tricorder on Belt
			Tricorder.C3DDetach( Self );
			Tricorder.C3DAttach( Self, 'BeltClip', 'RightHand' );
			bScaning = FALSE;
		}
	}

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
	dlog("AI-BF : Attack, Begin   :"$Self);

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
