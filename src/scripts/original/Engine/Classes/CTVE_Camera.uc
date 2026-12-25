class CTVE_Camera expands Actor
	native;

#exec TEXTURE IMPORT NAME=CameraIcon FILE=Textures\CTVE_Camera.pcx

//============================================
/*
enum EFocusType
{
	FOC_Player,
//	FOC_World
};
*/
enum ERailType
{
	RAL_ClampToPlayer,
	RAL_ClampToCamera
};

//============================================

// Editable Globals

var() ECameraType	CameraType;
var() ERailType		RailType;
var() vector		FocusOffset;
//var() EFocusType	FocusType;
var() float			FocusRotation;
var() float			FocusPitch;
var() bool			bPitchEffectsDistance;
var() float			FocusDistance;
var() float			LatencyHorizontal;
var() float			LatencyVertical;
var() float			LatencyRotation;
var() bool			bSmoothIn;
var() bool			bSmoothRotate;
var() bool			bLineOfSightCheck;
var() bool			bNoMouseLook;
var() bool			bEnforceDistance;
var() bool			bConstrainToRailLength;
var() name			NextCamera;

// Non-Editable Globals

var bool			bFreeRot;
var bool			bFirstPersonKludge;
var	CTVE_Camera		Next;
var float			TimeElapsed;
var vector			Focus;
var rotator			CameraDesiredRotation;	// not latent

var sound CameraSplash1, CameraSplash2;

//-----------------------
function PreBeginPlay()
//-----------------------
{
	//find the camerainfo point with the tag specified by NextCamera
	foreach AllActors(class 'CTVE_Camera', Next, NextCamera)
		break;
	
	Super.PreBeginPlay();
}

//-----------------------
function Tick( float DeltaSeconds )
//-----------------------
{
	TimeElapsed = FMax( 0.01, FMin( 0.5, DeltaSeconds ) );
//	log("Delta:" $DeltaSeconds );
}

//-----------------------------------------
event ZoneChange( ZoneInfo NewZone )
//-----------------------------------------
{
	// if the camera moves into or out of the water, play a splash sound to break
	// up the transition from underwater ambience to out of water ambience
	if( Level.Player != None )
	if( NewZone.bWaterZone != Region.Zone.bWaterZone )	// water transition?
		Level.Player.CameraWaterTransitionSound(); // splash sound as we go under or out of water
}

//-----------------------
function float CalcFadeOut( vector CameraLocation, CTVE_PlayerPawn Player )
//-----------------------
{
	local vector vTemp;

	// Calculate camera fade-out didtance
	vTemp = Player.Location - CameraLocation;
	if ( vTemp.z > Player.CollisionHeight )
		vTemp.z -= Player.CollisionHeight;
	else if ( vTemp.Z < -Player.CollisionHeight )
		vTemp.z += Player.CollisionHeight;
	else
		vTemp.Z = 0.0;

	return VSize(vTemp);
}

//-----------------------
function CameraLatency( CTVE_PlayerPawn Player, out vector CameraLocation )
//-----------------------
{
	local vector	X,Y,Z,V1,V2,V1r,V2r;
	local vector	CamDiff;
	local float		lh, lv, Dist, Angle, Mult;
	local rotator	Rot;

	// TODO:
	// * Make the transition to 1st person lock
	// * Only constrain camera if previously third
	Rot.Yaw = Player.Rotation.Yaw;			// Player yaw
	GetAxes(Rot,X,Y,Z);

	// Get the difference between the old and new intended camera position
	CamDiff = Player.OldCameraLocation - CameraLocation;

	if ( CameraType == CAM_None || CameraType == CAM_First || CameraType == CAM_Third )
	{
		// Negate any "mover" movement from latency
		if ( Mover(Player.Base) != None )
			CamDiff += (Player.Base.Location-Player.Base.OldLocation);
		// Negate any "strafing" player movement from latency
		if ( Player.Physics == PHYS_Walking )
		{
			V1 = Player.Location - Player.OldLocation;
			V2 = (V1 Dot Y)*Y;
			CamDiff += V2;
		}
	}

	// Latency factor varies 0.0-1.0 ( 0.0 = Instant Move, 1.0 = Latent Move )
	// Also vary latency depending upon 2D distance from focus. To avoid wierd camera flips when
	// the camera crosses the player's zenith.
	if ( /*Player.bBehindView ||*/ (CameraType != CAM_First && Player.bForceFirstPerson != TRUE) )
	{
		if ( !bFreeRot )
		{
			// Calculate 2D vectors to new and old camera
			V1 = CameraLocation - Focus;			// Vector from player origin to intended camera location
			V2 = V1 + CamDiff;						// Vector from player origin to old camera location
	
			// Calculate distance to X axis of player (vary latency depending upon this)
			V1r = V1 << Rot;						// V1 relative to player
			V2r = V2 << Rot;						// V2 relative to player
			if ( (V1r.X < 0.0 && V2r.X < 0.0) || (V1r.X >= 0.0 && V2r.X >= 0.0) )
			{
				if ( FMax( V1r.Z/VSize(V1r), v2r.Z/VSize(V2r) ) > 0.7 )
					Dist = FMin( 50.0, FMin( abs(V1r.X), abs(V2r.X) ) ) * 0.02;
				else
					Dist = 1.0;
			}
			
			// Negate movement in the Y axis depending upon distance from X axis origin
			Y = (CamDiff Dot Y)*Y;
			V2 -= (Y*(1.0-Dist));
	
			// Calculate angle between old and new vectors (vary latency depending upon this)
			V1.Z = 0.0;
			V2.Z = 0.0;
			V1 = Normal(V1);
			V2 = Normal(V2);
			Angle = FMin( 1.0, abs(V1 dot V2) * 1.2 );
	
			// Adjust Camdiff Y axis according to angle and distance
			Mult = Dist * Angle;
			if ( Mult < 0.1 ) Mult = 0.0;
			Camdiff -= ((1.0-(Dist*Angle))*Y);
		}

		// Apply latency factoring in time
		Mult = FMin( 1.0, 1.0 - (TimeElapsed * 4) );

		lh = FMin( 0.95, LatencyHorizontal * Mult );
		lv = FMin( 0.95, LatencyVertical * Mult );

//		log("Dist: " $Dist $" - Angle: " $Angle $" - Mult: " $Mult $" - lh: " $lh );
	}

	CamDiff.x *= lh;
	CamDiff.y *= lh;
	CamDiff.z *= lv;

//	log("CamDiff: " $CamDiff );

	CameraLocation = CameraLocation + CamDiff;

}

//-----------------------
function float CameraAI( CTVE_PlayerPawn Player, out vector CameraLocation, out rotator CameraRotation, bool Changed )
//-----------------------
{
	local vector	vTemp, X, Y, Z;
	local float		fTemp, ViewDist, WallOutDist;
	local rotator	RotationToPlayer, rTemp;
	local int		YawAdjust;
	local bool		bOnSurface;

//	log("***********");

	bFreeRot = ( Player.LocalViewRotation.Yaw != 0 || (!Player.IsInState('PlayerWalking') && !Player.IsInState('PlayerSwimming')) );

	if ( Target != None )
	{
		Level.Player.bForceFirstPerson = false;
		Player.ViewRotation = Player.Rotation;
		Player.ViewRotation.Pitch = 0;
//		if ( Player.Weapon != None )
//			Player.DoHolsterWeapon();
		CameraLocation = Location;
		CameraRotation = Rotation;
		return CalcFadeOut( CameraLocation, Player );
	}
	else if( Player.bSpecialCameraControl )
	{
		CameraLocation = Player.SpecialCameraLocation;
		CameraRotation = Player.ViewRotation;
	//	CameraRotation = Player.SpecialCameraRotation;
		return( 200 ); // temp test
	}
	else
	{
		// Set up camera view rotation depending upon players orientation & mouselook
		CameraRotation = Player.ViewRotation;
	
		if ( bNoMouseLook )
			CameraRotation.Pitch = 0;
	
		if ( bFirstPersonKludge != Player.bForceFirstPerson )
			Changed = true;
		bFirstPersonKludge = Player.bForceFirstPerson;

		// 1st person camera
		if ( CameraType == CAM_First || Player.bForceFirstPerson == TRUE )
		{
			Focus = Player.Location + Player.LocationOffset + Player.ShakeCamera;
			Focus.Z += Player.EyeHeight;
			CameraLocation = Focus; // + Player.WalkBob;
		}
		// Point camera
		else if ( CameraType == CAM_Point )
		{
			Focus = Player.Location + Player.PivotOffset + FocusOffset * (vect(0,0,1) >> Player.Rotation);
			Focus.Z +=  (Player.CollisionHeight-Player.Default.CollisionHeight);
			CameraLocation = Location;
		}
		// 3rd person & rail camera
		else
		{
			// Calculate new focus, with latency
			Focus = Player.Location;
			if ( Player.IsInState('Dying') )
			{
				Focus.Z += 30.0f;
			}
			else
			{
				Focus += Player.LocationOffset;
				Focus.Z += Player.EyeHeight;
			}
			Focus += Player.ShakeCamera;
//			log("Focus: " $Focus  $"   Shake: " $Player.ShakeCamera );

			// Calculate the preferred camera position
			rTemp.Pitch = FocusPitch * 32767;
			rTemp.Yaw = FocusRotation * 32767;
			CameraRotation = CameraRotation * rTemp;
	
			// Alter distance to focus dependant upon camera pitch?
			if ( bPitchEffectsDistance && Player.GetAnimGroup(Player.AnimSequence) != 'Swimming' )
			{
				fTemp = CameraRotation.Pitch & 65535;
				if ( fTemp < 32768 )
					ViewDist = FocusDistance * ((65535-fTemp)-49535)/16000;
				else
					ViewDist = FocusDistance * ((fTemp)-45535)/20000;
				CameraLocation = Focus - ( vector(CameraRotation) * ViewDist );
			}
			else
			{
				if ( Player.bLockCamera )
					CameraLocation = Player.OldCameraLocation;
				else if ( Player.bLookAround )
					CameraLocation = Focus;
				else if ( Target == None )
				{
					if ( Player.IsInState('Dying') )
						CameraLocation = Focus - ( vector(CameraRotation) * (FocusDistance+30.0f) );
					else
						CameraLocation = Focus - ( vector(CameraRotation) * FocusDistance );
				}
			}
	
			// Clamp to a rail?
			if ( CameraType == CAM_Rail )
			{
				// Get camera rail position
				if ( RailType == RAL_ClampToPlayer )
					CameraLocation = GetCameraRailPos( Focus, Focus );
				else
					CameraLocation = GetCameraRailPos( CameraLocation, Focus );
			}
		}
	}
/*
	log("****************************");
	log("TimeElapsed " $TimeElapsed );
	log("EyeHeight " $Player.EyeHeight );
	log("OldLocation " $Player.OldLocation );
	log("Location " $Player.Location );
	log("CameraLocation " $CameraLocation );
	log("Pivot" $Player.PivotOffset );
	log("FocusZ" $Focus.Z );
*/
	if ( /*Player.bBehindView ||*/ Focus != CameraLocation )
	{
		// Check for line of sight?
		if ( bLineOfSightCheck && !Player.bLockCamera && Target == None )
			bOnSurface = CheckLineOfSight( CameraLocation, Focus );

		CameraDesiredRotation = Rotator( Focus - CameraLocation );

//		log("1 - CAMZ: " $CameraLocation.Z $"  OLDZ: " $Player.OldCameraLocation.Z );

		// Camera Latency
		if ( Player.CameraFlag != 0 )
			if ( !Changed || bSmoothIn )
			{
				ViewDist = VSize(CameraLocation-Focus);
				CameraLatency( Player, CameraLocation );
				// Try to maintain distance?
				if ( !bOnSurface && bFreeRot && Abs(Player.aTurn) > 1000.0f )
					CameraLocation = Focus + ((CameraLocation-Focus) * (ViewDist/VSize(CameraLocation-Focus)));
			}

//		log("2 - CAMZ: " $CameraLocation.Z $"  OLDZ: " $Player.OldCameraLocation.Z );

		// If the camera is outside the bsp, fix it
//		if ( !PointCheck( CameraLocation, vect(1,1,1) ) )
			CheckLineOfSight( CameraLocation, Focus );

		// Look at focus if there's a distance between camera and focus
		vTemp = Focus-CameraLocation;
		ViewDist = VSize(vTemp);
		if ( ViewDist > 0 && Target == None )
		{
			CameraRotation = rotator( vTemp );

//			if ( (CameraType == CAM_None || CameraType == CAM_Third) && !Player.bLockCamera && Target == None && !(Player.IsInState('Frozen')||Player.IsInState('Dying')) )
			if ( (CameraType == CAM_None || CameraType == CAM_Third) && !Player.bLockCamera && Target == None && !bFreeRot )
			{
				// Adjust if camera has swung in front of player
				rTemp.Yaw = Player.Rotation.Yaw;
				rTemp.Pitch = 0;
				rTemp.Roll = 0;
				X = vTemp << rTemp; //Relative position
				if ( X.X >= 0.0 )
				{
					if ( X.X < 1.0 )
						CameraRotation.Yaw = Player.Rotation.Yaw;
//					log("Rot1: " $CameraRotation $" - " $X.X);
				}
				else
				{
					if ( X.X > -1.0 )
						CameraRotation.Yaw = Player.Rotation.Yaw;
					else
						CameraRotation.Yaw += 32768;
					CameraRotation.Pitch = 49152 - (CameraRotation.Pitch-49152);
//					log("Rot2: " $CameraRotation $" - " $X.X);
				}
			}
		}

		// Add on roll for shake effects
		CameraRotation.Roll += Player.ViewRotation.Roll;
		
		// Rotate the camera with latency?
		if ( (ViewDist > 0) && (Player.CameraFlag != 0) )
		{
			if ( (!Changed && bSmoothRotate) ) //|| Player.IsInState('Frozen') )
			{
				rTemp = CameraRotation - Player.OldCameraRotation;
				rTemp /= LatencyRotation;
				CameraRotation.Pitch = Player.OldCameraRotation.Pitch + rTemp.Pitch;
			}
		}
	}
	else if ( Player.bLookAround )
	{
		// Camera Latency
		if ( Player.CameraFlag != 0 )
			if ( !Changed || bSmoothIn )
				CameraLatency( Player, CameraLocation );
		// Latent rotation
		CameraRotation = InterpolateRotation( Player.OldCameraRotation, CameraRotation, fmin( 1.0, TimeElapsed * 12.0 ) );
		// Add on roll for shake effects
		CameraRotation.Roll += Player.ViewRotation.Roll;
	}

	Player.CameraFlag = 1;
	SetLocation(CameraLocation);
	SetRotation(CameraRotation);

//	log("CameraLocation: " $CameraLocation );

	return CalcFadeOut( CameraLocation, Player );
}

//-----------------------
function bool CheckLineOfSight( out vector CameraLocation, vector Focus )
//-----------------------
{
	local vector vTemp, HitLocation, HitNormal;
	local float fTemp;

	if( Trace( HitLocation, HitNormal, CameraLocation, Focus, False, vect(1,1,1) ) != None )
	{
		if ( Focus != HitLocation )
		{
			CameraLocation = HitLocation; // + HitNormal; //*1.0);
//			log("HitLocZ: " $HitLocation.Z );
			return true;
		}
		if ( bEnforceDistance )
		{
			// Find closest point on plane to focus
			fTemp = (Focus - CameraLocation) dot HitNormal;
			vTemp = Focus - ( HitNormal * fTemp );
			CameraLocation = CalcDistancePoint( Focus, vTemp, CameraLocation );
		}
	}
}

//-----------------------
function vector CalcDistancePoint( vector Focus, vector Closest, vector Point )
//-----------------------
{
	local vector	v, HitLocation, HitNormal;
	local float		Hyp;
	
	if ( Point == Closest )
		return Closest;

	Hyp = VSize(Focus - Point);
	v = Point - Closest;
	v = (v * (FocusDistance / Hyp)) + Closest;
	if ( bLineOfSightCheck )
		if( Trace( HitLocation, HitNormal, v, Closest, False ) != None )
			return HitLocation; // + (HitNormal * 2.0);
	return v;
}

//-----------------------
function vector GetCameraRailPos( vector SnapPoint, vector Focus )
//-----------------------
{
	local vector v1, v2, Loc;
	local float Distance, FirstDistance, SecondDistance;
	local CTVE_Camera First, Second, Current;

	// Calculate which two interpolation points are the closest
	FirstDistance = 999999.0;
	SecondDistance = 999999.0;
	Current = self;
	while(TRUE)
	{
		Distance = VSize( Current.Location - SnapPoint );
		if ( Distance < SecondDistance )
		{
			if ( Distance < FirstDistance )
			{
				SecondDistance = FirstDistance;
				Second = First;
				FirstDistance = Distance;
				First = Current;
			}
			else
			{
				SecondDistance = Distance;
				Second = Current;
			}
		}
		if ( (Current.Next == None) || (Current.Next == self) )
			break;
		Current = Current.Next;
	}
	// Check to see if we got two points, if so find closest point on the line to current location
	if ( (First != None) && (Second != None) )
	{
		v1 = Second.Location - First.Location;
		FirstDistance = VSize( v1 );
		v1 = Normal( v1 );
		v2 = SnapPoint - First.Location;
		SecondDistance = v1 dot v2;

		if ( bConstrainToRailLength )
		{
			if ( SecondDistance < 0.0 )
				return First.Location;
			if ( SecondDistance > FirstDistance )
				return Second.Location;
		}

		Loc = ( First.Location + ( v1 * SecondDistance ) );

		// Find point on line, distance units away
		if ( bEnforceDistance && (SnapPoint != Focus) )
		{
			v2 = Focus - First.Location;
			SecondDistance = v1 dot v2;
			v2 = ( First.Location + ( v1 * SecondDistance ) );
			return CalcDistancePoint( Focus, v2, Loc );
		}
		else
			return Loc;
	}

//	log("ERROR");
	return Location;
}

//============================================

