//=============================================================================
// CIN_Player.
//=============================================================================
class CIN_Player expands CTVE_Pawn;

#exec MESH NOTIFY MESH=DS9_Worf		SEQ=TricorderGet	TIME=0.2	FUNCTION=ShowTricorder
#exec MESH NOTIFY MESH=DS9_Worf		SEQ=TricorderHide	TIME=0.8	FUNCTION=HideTricorder

#exec MESH NOTIFY MESH=DS9_Kira		SEQ=TricorderGet	TIME=0.2	FUNCTION=ShowTricorder
#exec MESH NOTIFY MESH=DS9_Kira		SEQ=TricorderHide	TIME=0.8	FUNCTION=HideTricorder

#exec MESH NOTIFY MESH=DS9_Sisko	SEQ=TricorderGet	TIME=0.2	FUNCTION=ShowTricorder
#exec MESH NOTIFY MESH=DS9_Sisko	SEQ=TricorderHide	TIME=0.8	FUNCTION=HideTricorder

#exec MESH NOTIFY MESH=DS9_WorfEVA	SEQ=TricorderGet	TIME=0.2	FUNCTION=ShowTricorder
#exec MESH NOTIFY MESH=DS9_WorfEVA	SEQ=TricorderHide	TIME=0.8	FUNCTION=HideTricorder

#exec MESH NOTIFY MESH=DS9_KiraEVA	SEQ=TricorderGet	TIME=0.2	FUNCTION=ShowTricorder
#exec MESH NOTIFY MESH=DS9_KiraEVA	SEQ=TricorderHide	TIME=0.8	FUNCTION=HideTricorder

#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=TricorderGet	TIME=0.2	FUNCTION=ShowTricorder
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=TricorderHide	TIME=0.8	FUNCTION=HideTricorder

var() enum EBeamState
{
	BeamOut,
	BeamIn
} BeamState;

var() bool bBeamAtLevelStart;

var CIN_Tricorder theTricorder;

auto State() StartUpAI
{
	function BeginState()
	{
	}

	function Falling()
	{
	}

	function Landed( vector HitNormal )
	{
	}

Begin:
}

/*****************************************************************************
  FUNCTION:     PostBeginPlay   
*****************************************************************************/
function PostBeginPlay()
{
	TricorderName = "";

	if( BeamState == BeamIn )
		bHidden = true;

	if( bBeamAtLevelStart )
		Trigger( self, self );	// let's go
}

/*****************************************************************************
  FUNCTION:     Trigger   
*****************************************************************************/
function Trigger( actor Other, pawn EventInstigator )
{
	switch( BeamState )
	{
		case BeamOut:
			Spawn( class'CTV_TransporterBeamOut', self );
			break;
		case BeamIn:
			BeamState = BeamOut;	// so we can beam out again if we want
			Spawn( class'CTV_TransporterBeamIn', self );
			bHidden = false;
			break;
	}
}

/*****************************************************************************
  FUNCTION:     ShowTricorder   
*****************************************************************************/
function ShowTricorder()
{
	if( theTricorder == None )
		theTricorder = Spawn( class'CIN_Tricorder', self );
	theTricorder.Activate();
	theTricorder.SoundVolume = SoundVolume; // so sound volume can be adjusted
	theTricorder.SoundRadius = SoundRadius; // so sound radius can be adjusted
	theTricorder.C3DAttach( self, 'RightHand', 'RightHand' );
}

/*****************************************************************************
  FUNCTION:     HideTricorder   
*****************************************************************************/
function HideTricorder()
{
	theTricorder.C3DDetach( self );
	theTricorder.Deactivate();
}

/*****************************************************************************
  FUNCTION:     Destroyed   
*****************************************************************************/
function Destroyed()
{
	if( theTricorder != None )
		theTricorder.Destroy();

	Super.Destroyed();
}

/*****************************************************************************
  FUNCTION:     FootStep   
*****************************************************************************/
function FootStep()
{
	if ( GetAnimGroup(AnimSequence) == 'Running' )
		PlayFoleySound( FS_FootStepRun, 1.2 + Frand() * 0.2 );
	else
		PlayFoleySound( FS_FootStepWalk, 1.2 + Frand() * 0.2 );
}

auto state Frozen{}

