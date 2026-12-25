
//=============================================================================
//
//	DS9_Sovak.uc
//
//=============================================================================

class DS9_Sovak expands DS9_PawnAI;


//=============================================================================
//
//	Resources
//
//=============================================================================
// animation triggers

#exec MESH C3DIMPORT	MESH=Sovak		C3DFILE=MODELS\DS9_Sovak.c3d CHARSCALE=95
#exec MESH C3DALTMESH	MESH=Sovak		ALTMESH=shared.Male


// audio assets
//#exec OBJ LOAD FILE=..\Sounds\DS9_Punches_SFX.uax PACKAGE=DS9_Punches_SFX
#exec OBJ LOAD FILE=..\Sounds\DS9_Punches_SFX.uax

// precedural fx
#exec OBJ LOAD FILE=..\textures\ds9genfx.utx

var float FXTime;	// how long it takes to morph

var bool bNoFX;	// used to block fx until ready in unsquelch

var	bool bSquelched;

//-----------------------------------
event Trigger( Actor Other, Pawn EventInstigator )
//-----------------------------------
{
//	if( bMultiTextureOn )
	if( bSquelched )
		GotoState('Frozen','UnSquelch');
	else
		GotoState('Frozen','Squelch');
}

//=============================================================================
// Procedural FX
//=============================================================================
function InitMelt()
{
	bMultiTextureOn = True;
	MultiTextureOneStyle = STY_Blended;
	MultiTextureTwoStyle = STY_Blended;
	MultiTextureOneScaleGlow = 1.0;
	MultiTextureTwoScaleGlow = 0.0;			// this will be ramped up in tick
	MultiTextureTwoFatness = 132;
	bMultiTextureTwoUnlit = True;		
}

function InitUnmelt()
{
	bMultiTextureOn = True;
	MultiTextureOneStyle = STY_Blended;
	MultiTextureTwoStyle = STY_Blended;
	MultiTextureOneScaleGlow = 0.0;
	MultiTextureTwoScaleGlow = 1.0;			// this will be ramped up in tick
	MultiTextureTwoFatness = 132;
	bMultiTextureTwoUnlit = True;		
}

function FXOff()
{
	bMultiTextureOn = False;
	AmbientGlow = 8;
	bProjectsShadows = True;
}

//=============================================================================
// Misc	
//=============================================================================
function PostBeginPlay()
{
	bMultiTextureOn = FALSE;
	Super.PostBeginPlay();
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

//*******************************************************************************
//	Waiting
//*******************************************************************************
State Waiting
{
ignores	EncroachingOn,
		EncroachedBy,
		Touch,
		AnimEnd,
		Spawned,
		Touch,
		HitWall,
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;
}

//*******************************************************************************
//	Frozen
//*******************************************************************************
state Frozen
{
    ignores	HearNoise,
		    Bump,
		    Spawned,
//		    Destroyed,
		    Expired,
		    GainedChild,
		    LostChild,
		    UnTrigger,
			TakeDamage,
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

	//**********************************************************
	// Camera Cut-Scene code requires these functions for control
	//**********************************************************

	//-----------------------------------------------------------------------------
	//	Frozen:Tick
	//-----------------------------------------------------------------------------
	event Tick( float DeltaTime )
	{
		if( ! bNoFX )
		{
			if ( bSquelched )
				UnSquelchUpdateFX( deltaTime );
			else
				SquelchUpdateFX( deltaTime );
		}

		Super.Tick(DeltaTime);
	}

	//-----------------------------------------------------------------------------
	//	Frozen:SquelchUpdateFX
	//-----------------------------------------------------------------------------
	function SquelchUpdateFX( float deltaTime )
	{
		if( bMultiTextureOn && MultiTextureTwoScaleGlow < 1.0 )
		{
			if( MultiTextureTwoScaleGlow > 0.5 )
				bProjectsShadows = False;		// turn it off when player is most distracted by changing fx

			MultiTextureTwoScaleGlow += deltaTime / FXTime;
			if( MultiTextureTwoScaleGlow > 1.0 )
				MultiTextureTwoScaleGlow = 1.0;
			AmbientGlow = MultiTextureTwoScaleGlow * 255;
			MultiTextureOneScaleGlow = 1.0 - MultiTextureTwoScaleGlow;
		}
	}

	//-----------------------------------------------------------------------------
	//	Frozen:UnSquelchUpdateFX
	//-----------------------------------------------------------------------------
	function UnSquelchUpdateFX( float deltaTime )
	{
		if( bMultiTextureOn && MultiTextureTwoScaleGlow > 0.0 )
		{
			if( MultiTextureTwoScaleGlow < 0.5 )
				bProjectsShadows = True;		// turn it on when player is most distracted by changing fx

			MultiTextureTwoScaleGlow -= deltaTime / FXTime;
			if( MultiTextureTwoScaleGlow < 0.0 )
				MultiTextureTwoScaleGlow = 0.0;
			AmbientGlow = MultiTextureTwoScaleGlow * 255;
			MultiTextureOneScaleGlow = 1.0 - MultiTextureTwoScaleGlow;
		}
	}

UnSquelch:
	dlog("AI : Sovak, Frozen. UnSquelching   :"$Self);

	bNoFX = true;	// keep the fx from transitioning until we "stand" up from being gooey
	InitUnMelt();	// sets up all the data to begin transition - won't happen till we set bNoFx = false

	PlayAnim('Melt', 0.5, 0.05);
	bAnimReversed=TRUE;
	AnimFrame=1.0;
	FinishAnim();

	Sleep(1.7);		// NOTE - FinishAnim() is returning immediately - something about that reversed anim
	bNoFx = false;	// activates the multitexture fx
	Sleep( 1.3 );	// some time to unsquelch from gooey to human
	FXOff();		// turn off the multitexturing

	bSquelched = false;
	bNoFX = true;

	Goto('Done');

Squelch:
	dlog("AI : Sovak,Frozen. Squelching   :"$Self);

	bNoFX = false;		// start it up
	InitMelt();

	Sleep(FXTime);

	PlayAnim('Melt', 1.0, 0.05);
	FinishAnim();

	LoopAnim('Ripple', 1.0);

	bSquelched = true;
	bNoFX = true;	// we are done - block now or he will unfade

	Goto('Done');

Done:
}



//*******************************************************************************
//	Squelching
//*******************************************************************************
State Squelching2
{
ignores	EncroachingOn,
		EncroachedBy,
		Touch,
		AnimEnd,
		Spawned,
		Touch,
		HitWall,
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	function UpdateFX( float deltaTime )
	{
		if( bMultiTextureOn && MultiTextureTwoScaleGlow < 1.0 )
		{
			if( MultiTextureTwoScaleGlow > 0.5 )
				bProjectsShadows = False;		// turn it off when player is most distracted by changing fx

			MultiTextureTwoScaleGlow += deltaTime / FXTime;
			if( MultiTextureTwoScaleGlow > 1.0 )
				MultiTextureTwoScaleGlow = 1.0;
			AmbientGlow = MultiTextureTwoScaleGlow * 255;
			MultiTextureOneScaleGlow = 1.0 - MultiTextureTwoScaleGlow;
		}
	}

	function BeginEvent()
	{
		log("SQUELCH - BEGIN EVENT");
		GotoState('UnSquelching','Begin');
	}

	function Tick( float deltaTime )
	{
		UpdateFX( deltaTime );
	}

	function ProxyTick( actor A, float DeltaTime )
	{
		UpdateFX( deltaTime );
	}

Begin:
	dlog("AI : Sovak. Squelching   :"$Self);

	InitMelt();

	Sleep(FXTime);

	PlayAnim('Melt', 1.0, 0.05);
	FinishAnim();

	LoopAnim('Ripple', 1.0);
}

//*******************************************************************************
//	UnSquelching
//*******************************************************************************
State UnSquelching2
{
ignores	EncroachingOn,
		EncroachedBy,
		Touch,
		AnimEnd,
		Spawned,
		Touch,
		HitWall,
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	function UpdateFX( float deltaTime )
	{
		if( bNoFX )
			return;		// have to block it till we are ready

		if( bMultiTextureOn && MultiTextureTwoScaleGlow > 0.0 )
		{
			if( MultiTextureTwoScaleGlow < 0.5 )
				bProjectsShadows = True;		// turn it on when player is most distracted by changing fx

			MultiTextureTwoScaleGlow -= deltaTime / FXTime;
			if( MultiTextureTwoScaleGlow < 0.0 )
				MultiTextureTwoScaleGlow = 0.0;
			AmbientGlow = MultiTextureTwoScaleGlow * 255;
			MultiTextureOneScaleGlow = 1.0 - MultiTextureTwoScaleGlow;
		}
	}

	function BeginEvent()
	{
		log("UNSQUELCH - BEGIN EVENT");
		GotoState('Squelching','Begin');
	}

	function Tick( float deltaTime )
	{
		UpdateFX( deltaTime );
	}

	function ProxyTick( actor A, float DeltaTime )
	{
		UpdateFX( deltaTime );
	}

Begin:
	dlog("AI : Sovak. UnSquelching   :"$Self);

	bNoFX = true;	// keep the fx from transitioning until we "stand" up from being gooey
	InitUnMelt();	// sets up all the data to begin transition - won't happen till we set bNoFx = false

	PlayAnim('Melt', 1.0, 0.05);
	bAnimReversed=TRUE;
	AnimFrame=1.0;
	FinishAnim();

	Sleep(1.7);		// NOTE - FinishAnim() is returning immediately - something about that reversed anim
	bNoFx = false;	// activates the multitexture fx
	Sleep( 1.3 );	// some time to unsquelch from gooey to human
	FXOff();		// turn off the multitexturing
}


//*******************************************************************************
//	PatrolRoute
//*******************************************************************************
State PatrolRoute
{
ignores	EncroachingOn,
		EncroachedBy,
		Touch,
		AnimEnd,
		Spawned,
		Touch,
		HitWall,
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;
}


//*****************************************************************************
//	Roaming
//*****************************************************************************
State Roaming
{
ignores	EncroachingOn,
		EncroachedBy,
		Touch,
		AnimEnd,
		Spawned,
		Touch,
		HitWall,
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;
}

//=============================================================================
//
//	Constructor, Default Values
//
//=============================================================================
