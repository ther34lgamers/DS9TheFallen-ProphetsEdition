
//=============================================================================
//
//	DS9_Bajoran_Security_FeMale.
//
//=============================================================================

class DS9_Bajoran_Security_FeMale expands DS9_FriendlyAI;


//=============================================================================
//
//	Resources
//
//=============================================================================
// animation triggers

#exec MESH C3DIMPORT	MESH=BajSecurityFeMale	C3DFILE=MODELS\DS9_BajoranSecurityFeMale.c3d CHARSCALE=93
#exec MESH C3DALTMESH	MESH=BajSecurityFeMale	ALTMESH=shared.FeMale
#exec MESH C3DALTMESH	MESH=BajSecurityFeMale	ALTMESH=shared.Male

#exec MESH NOTIFY MESH=BajSecurityFeMale SEQ=ActivateCard		TIME=0.05	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=BajSecurityFeMale SEQ=ActivateCard		TIME=0.50	FUNCTION=HoldCard

#exec MESH NOTIFY MESH=BajSecurityFeMale SEQ=TricorderScanLoop	TIME=0.10	FUNCTION=PlayTricorderScanSound
#exec MESH NOTIFY MESH=BajSecurityFeMale SEQ=TricorderScan1		TIME=0.10	FUNCTION=PlayTricorderScanSound
#exec MESH NOTIFY MESH=BajSecurityFeMale SEQ=TricorderScan2		TIME=0.10	FUNCTION=PlayTricorderScanSound
#exec MESH NOTIFY MESH=BajSecurityFeMale SEQ=TricorderIdle		TIME=0.10	FUNCTION=PlayTricorderScanSound

#exec MESH NOTIFY MESH=BajSecurityFeMale SEQ=BlownF				TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajSecurityFeMale SEQ=BlownB				TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajSecurityFeMale SEQ=BlownR				TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajSecurityFeMale SEQ=BlownL				TIME=0.516	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajSecurityFeMale SEQ=Death2				TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajSecurityFeMale SEQ=Death1				TIME=0.42	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=BajSecurityFeMale SEQ=walkb				TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajSecurityFeMale SEQ=walkb				TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajSecurityFeMale SEQ=walkf				TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajSecurityFeMale SEQ=walkf				TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajSecurityFeMale SEQ=walkl				TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajSecurityFeMale SEQ=walkl				TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajSecurityFeMale SEQ=walkr				TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajSecurityFeMale SEQ=walkr				TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajSecurityFeMale SEQ=runb				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajSecurityFeMale SEQ=runb				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajSecurityFeMale SEQ=runf				TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajSecurityFeMale SEQ=runf				TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajSecurityFeMale SEQ=runl				TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajSecurityFeMale SEQ=runl				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajSecurityFeMale SEQ=runr				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajSecurityFeMale SEQ=runr				TIME=0.99	FUNCTION=FootStep

#exec MESH NOTIFY MESH=BajSecurityFeMale SEQ=FirePhaser			TIME=0.10	FUNCTION=FirePhaser

//=============================================================================
//
//	Global Variables ( Global to this Class )
//
//=============================================================================
// modifyable vars
var (AI_MeleeCombat) int	PunchDamage;
var (AI_MeleeCombat) int	PunchMomentum;

//=============================================================================
// Misc	
//=============================================================================
function PostBeginPlay()
{
	Extents.X = 5;
	Extents.Y = 5;
	Extents.Z = 5;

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
			elog("AI-BSF :  Work, CreateTricorder()  Failed to create Tricorder     "$Self);
		else
		{
			// put Tricorder on Belt
			Tricorder.C3DDetach( Self );
			Tricorder.C3DAttach( Self, 'BeltClip', 'RightHand' );
			bScaning = FALSE;
		}
	}

}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		CreatePhaser
//	Purpose:		Creates the Phaser for the pawns which have them
//	Parameters:		none
//	Date:			8/10/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function CreatePhaser()
{
	if ( Phaser == None )
	{
		Phaser = spawn( class'BAJ_Phaser_Actor',self,'', Self.Location, Self.Rotation);
		if ( Phaser == None )
			elog("AI-BSF :  ArmPhaser, CreatePhaser()  Failed to create Phaser     "$Self);
		else
		{
			// put phaser on belt
			Phaser.C3DDetach( Self );
			Phaser.C3DAttach( Self, 'BeltClip', 'RightHand');
			Phaser.SetCollision( FALSE, FALSE, FALSE );
			bPhaserArmed = FALSE;
		}
	}
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		FirePhaser
//	Purpose:		Fire Phaser 
//	Parameters:		none
//	Date:			10/04/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function FirePhaser()
{
	local vector	WeaponTipLocation;
	local rotator	tRotation;

	lastFireTime = Level.TimeSeconds;
	
	CanFireAtEnemy(FIRE_Waist, Enemy, DetermineProjectileExtents());

	Phaser.C3DGetAttachPtCoords( 'FirePoint', WeaponTipLocation, tRotation );
	
	Spawn(class'DS9_BajoranPhaserFX', self,'', WeaponTipLocation, Rotator(FireVector));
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
