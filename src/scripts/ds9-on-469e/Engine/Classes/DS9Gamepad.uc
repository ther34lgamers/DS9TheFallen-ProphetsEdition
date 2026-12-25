//=============================================================================
// DS9Gamepad: DS9-on-469e. Gamepad play for The Fallen (the original read pads only as raw joystick axes).
//
// Ported from NAB RePumped's NabGamepad (.../Engine/Classes/NabGamepad.uc): the same natives and backend (SDL2
// GameController on Linux, XInput/DirectInput on Windows; src/native/DS9Native/DS9Gamepad.h), radial dead zones, response
// curves, look ramping, console-style aim assist and rumble, with The Fallen's commands:
//  * held commands press the game's input buttons while the pad button is down (Fire, AltFire, Duck, Jump, Sneaking,
//    LookAround, ShowObjectives, CenterView, Walking, Strafe, the phaser frequency keys); Jump and Duck also swim up/down;
//  * other commands run once per press (weapons, inventory, tricorder, flashlight, health item, menu, quick save/load);
//  * the left stick drives aBaseY/aStrafe like the movement keys, so the game's own walking logic sees it.
// CTVE_PlayerPawn.PlayerInput calls Process during play; DS9_Console (UMenu) calls PollUI while the LCARS menu or the
// options window is open (menu navigation with the D-pad/stick, a cursor in the options). Settings live in User.ini
// ([Engine.DS9Gamepad]) and are edited on the Gamepad page of the options (UMenu.DS9_GamepadClientWindow).
//=============================================================================
class DS9Gamepad extends Object
	config(User);

// ---- general ----
var() config bool  bEnabled;
var() config bool  bDebug;                   // log pad state four times a second
var() config float TriggerThreshold;        // trigger pull that counts as a button press

// ---- sticks ----
var() config float LeftDeadzone;            // radial inner dead zone, 0..0.5
var() config float RightDeadzone;
var() config float OuterDeadzone;           // stick travel treated as full, 0.5..1
var() config float LookCurve;               // response exponent: 1 linear, 2 fine control near the centre
var() config float MoveCurve;
var() config bool  bStickGaits;              // the left stick's push picks the gait: sneak, walk, run (each at its own pace)
var() config float SneakZone;                // shaped push below which the player sneaks, 0..1
var() config float WalkZone;                 // below which the player walks; above it the player runs
var() config float LookSpeedYaw;            // degrees per second at full deflection (FOV 90)
var() config float LookSpeedPitch;
var() config bool  bInvertY;

// ---- look ramping ----
var() config bool  bLookRamp;
var() config float RampTime;                // seconds of full deflection to reach the maximum boost
var() config float RampMax;                 // look speed multiplier at full ramp
var() config float RampThreshold;           // stick magnitude that starts the ramp
var() config float RampDecay;               // seconds to lose the ramp once released

// ---- aim assist ----
var() config float AimAssist;               // master strength 0..1 (0 = off)
var() config float AimSlowdown;             // 0..1: how much to slow the stick near a target
var() config float AimMagnetism;            // 0..1: how strongly the view is pulled toward a target
var() config float AimRange;                // largest assist distance (world units)
var() config float AimCone;                 // assist cone half angle (degrees, widened for big/near targets)

// ---- bindings: 0..14 pad buttons (A B X Y Back Guide Start LS RS LB RB Up Down Left Right), 15 LT, 16 RT ----
var() config string ButtonBind[17];

// ---- feedback ----
var() config bool  bRumble;
var() config float RumbleScale;

// ---- menus ----
var() config float CursorSpeed;             // options window cursor, pixels per second at full left stick

// ---- runtime state ----
var bool   bConnected, bWasConnected, bInUI;
var int    OldMask, UIOldMask, UIMask;
var int    SuppressMask;                     // buttons still down from a menu: ignored in play until released
var float  UILX, UILY, UIRX, UIRY;
var float  RampValue;
var Pawn   AimTarget;
var string PadName;
var float  NextDebugTime;
var int    LastHealth, LastFireState;
var float  NextFirePulse;
var int    StickGait;                       // the gait the left stick chose: 0 none, 1 sneak, 2 walk, 3 run
var bool   bStickSneak, bStickWalk;         // bSneak / bRun pressed by the stick (let go when it leaves that gait)
var string HeldCmd[12];                     // held commands the pad has pressed (released when no slot holds them any more)
var int    LastPressed, PressSerial;        // the last pressed slot (the options page's "press a button" assignment)

// the pad (natives numbered as NAB RePumped's; DS9Gamepad.h)
native(741) static final function bool NabGamepadPoll( out float LX, out float LY, out float RX, out float RY, out float LT, out float RT, out int Buttons );
native(742) static final function NabGamepadRumble( float Low, float High, float Seconds );
native(743) static final function string NabGamepadName();
native(744) static final function bool WarpMouse( float X, float Y );      // the system mouse, in window pixels (options cursor)

// aTurn units per degree/second: UpdateRotation adds 32*dt*aTurn rotation units (65536 = 360 degrees) and PlayerMove scales
// aTurn/aLookUp by 0.24 first, so degrees/second = aTurn * 32 * 0.24 / 182.04
const DEG_TO_AXIS = 23.70;
// The movement keys ("Axis aBaseY Speed=300") reach PlayerInput as 6000 (key axis speeds are scaled by 20).
const MOVE_AXIS = 6000.0;

static function string SlotName( int i )
{
	switch( i )
	{
		case 0: return "A";            case 1: return "B";             case 2: return "X";
		case 3: return "Y";            case 4: return "Back";          case 5: return "Guide";
		case 6: return "Start";        case 7: return "Left stick";    case 8: return "Right stick";
		case 9: return "LB";           case 10: return "RB";           case 11: return "D-pad up";
		case 12: return "D-pad down";  case 13: return "D-pad left";   case 14: return "D-pad right";
		case 15: return "LT";          case 16: return "RT";
	}
	return "?";
}

// the input button a held command presses, or "" for a command that runs once per press
static function string HeldVar( string Cmd )
{
	if( Cmd ~= "Fire" ) return "bFire";
	if( Cmd ~= "AltFire" ) return "bAltFire";
	if( Cmd ~= "Duck" ) return "bDuck";
	if( Cmd ~= "Jump" ) return "bExtra1";
	if( Cmd ~= "Sneaking" ) return "bSneak";
	if( Cmd ~= "LookAround" ) return "bLookKey";
	if( Cmd ~= "ShowObjectives" ) return "bShowObjectives";
	if( Cmd ~= "CenterView" ) return "bSnapLevel";
	if( Cmd ~= "Walking" ) return "bRun";
	if( Cmd ~= "Strafe" ) return "bStrafe";
	if( Cmd ~= "IncreasePhaserFrequency" ) return "bModulationUp";
	if( Cmd ~= "DecreasePhaserFrequency" ) return "bModulationDown";
	return "";
}

function float Pow( float X, float Y )
{
	if( X <= 0.0 )
		return 0.0;
	return Exp( Y * Loge( X ) );
}

// radial dead zone and response curve: returns the shaped magnitude; OX/OY keep the direction
function float Shape( float X, float Y, float Inner, float Curve, out float OX, out float OY )
{
	local float M, M2, Span;

	M = Sqrt( X * X + Y * Y );
	OX = 0; OY = 0;
	if( M <= Inner )
		return 0.0;
	Span = FMax( 0.05, OuterDeadzone - Inner );
	M2 = FClamp( (M - Inner) / Span, 0.0, 1.0 );
	M2 = Pow( M2, FMax( 0.1, Curve ) );
	OX = X / M * M2;
	OY = Y / M * M2;
	return M2;
}

function float DegDiff( int A, int B )
{
	local int D;

	D = (A - B) & 65535;
	if( D > 32767 )
		D -= 65536;
	return D * 0.0054931640625;                 // 360/65536
}

// The Fallen is played against the AI: an enemy is a live pawn that hunts the player or is hostile to him.
function bool IsEnemy( PlayerPawn P, Pawn T )
{
	if( T == None || T == P || T.Health <= 0 || T.IsA('PlayerPawn') || T.bHidden )
		return false;
	return T.Enemy == P || T.AttitudeToPlayer <= ATTITUDE_Threaten;
}

// The best visible enemy near the crosshair: slow factor for the stick (1 = none) and the turn (degrees/second) that
// magnetism adds.
function AimAssistUpdate( PlayerPawn P, float DeltaTime, float StickMag, out float SlowFactor, out float YawPull, out float PitchPull )
{
	local Pawn T, Best;
	local vector Eye, Aim;
	local rotator R, V;
	local float Dist, Dy, Dp, Ang, Cone, Score, BestScore, BestDy, BestDp, BestAng, BestCone, Falloff, Strength, Rate;

	SlowFactor = 1.0; YawPull = 0.0; PitchPull = 0.0;
	if( AimAssist <= 0.0 || P == None )
	{
		AimTarget = None;
		return;
	}
	Eye = P.Location;
	Eye.Z += P.EyeHeight;
	V = P.ViewRotation;
	BestScore = 99999.0;
	foreach P.AllActors( class'Pawn', T )
	{
		if( !IsEnemy( P, T ) )
			continue;
		Dist = VSize( T.Location - Eye );
		if( Dist > AimRange || Dist < 64.0 )
			continue;
		Aim = T.Location;
		Aim.Z += T.CollisionHeight * 0.35;
		R = rotator( Aim - Eye );
		Dy = DegDiff( R.Yaw, V.Yaw );
		Dp = DegDiff( R.Pitch, V.Pitch );
		Ang = Sqrt( Dy * Dy * Square( Cos( Dp * 0.0174533 ) ) + Dp * Dp );
		Cone = AimCone + Atan( T.CollisionRadius / Dist ) * 57.29578;
		if( T == AimTarget )
			Cone *= 1.5;                         // hysteresis: stay with the current target
		if( Ang > Cone || !P.LineOfSightTo( T ) )
			continue;
		Score = Ang / Cone + Dist / AimRange * 0.25;
		if( Score < BestScore )
		{
			BestScore = Score; Best = T; BestDy = Dy; BestDp = Dp; BestAng = Ang; BestCone = Cone;
		}
	}
	AimTarget = Best;
	if( Best == None )
		return;
	Falloff = FClamp( 1.0 - BestAng / BestCone, 0.0, 1.0 );
	if( StickMag > 0.0 )
		SlowFactor = 1.0 - FClamp( AimSlowdown, 0.0, 1.0 ) * AimAssist * (0.35 + 0.65 * Falloff);
	Strength = FClamp( AimMagnetism, 0.0, 1.0 ) * AimAssist * Falloff;
	if( Strength > 0.0 && StickMag > 0.0 )
	{
		Rate = 6.0 * Strength;                   // fraction of the remaining error closed per second
		YawPull = BestDy * Rate;
		PitchPull = BestDp * Rate;
		if( DeltaTime > 0.0 )
		{
			if( Abs( YawPull ) * DeltaTime > Abs( BestDy ) ) YawPull = BestDy / DeltaTime;
			if( Abs( PitchPull ) * DeltaTime > Abs( BestDp ) ) PitchPull = BestDp / DeltaTime;
		}
	}
}

// A command that runs once per press. Names that are also input aliases (NextWeapon is "NextWeapon") would resolve to the
// alias and do nothing as a console command: those call the pawn directly.
function RunCommand( PlayerPawn P, string Cmd )
{
	if( Cmd == "" )
		return;
	if( Cmd ~= "NextWeapon" )             { P.NextWeapon(); return; }
	if( Cmd ~= "PrevWeapon" )             { P.PrevWeapon(); return; }
	if( Cmd ~= "InventoryActivate" )      { P.ActivateItem(); return; }
	if( Cmd ~= "InventoryNext" )          { P.NextItem(); return; }
	if( Cmd ~= "InventoryPrevious" )      { P.PrevItem(); return; }
	if( bDebug )
		Log( "DS9Gamepad: "$Cmd$" -> ["$P.ConsoleCommand( Cmd )$"]" );
	else
		P.ConsoleCommand( Cmd );
}

// Held commands: pressed while any slot bound to them is down.
function UpdateHeld( PlayerPawn P, int Mask )
{
	local int i, j, k;
	local string Cmd, Var;
	local bool bDown, bWas;

	// what is held now
	for( i = 0; i < 17; i++ )
	{
		Cmd = ButtonBind[i];
		if( (Mask & (1 << i)) == 0 || HeldVar( Cmd ) == "" )
			continue;
		for( j = 0; j < 12; j++ )
			if( HeldCmd[j] ~= Cmd )
				break;
		if( j < 12 )
			continue;                            // already held
		for( j = 0; j < 12; j++ )
			if( HeldCmd[j] == "" )
				break;
		if( j == 12 )
			continue;
		HeldCmd[j] = Cmd;
		P.SetPropertyText( HeldVar( Cmd ), "1" );
		if( bDebug )
			Log( "DS9Gamepad: hold "$Cmd$" ("$HeldVar( Cmd )$" = "$P.GetPropertyText( HeldVar( Cmd ) )$")" );
		if( Cmd ~= "Fire" ) P.Fire( 0 );
		else if( Cmd ~= "AltFire" ) P.AltFire( 0 );
		else if( Cmd ~= "Jump" ) P.Jump( 0 );
	}
	// what was let go
	for( j = 0; j < 12; j++ )
	{
		if( HeldCmd[j] == "" )
			continue;
		bDown = false;
		for( k = 0; k < 17; k++ )
			if( (Mask & (1 << k)) != 0 && ButtonBind[k] ~= HeldCmd[j] )
				bDown = true;
		if( bDown )
		{
			// swimming and flying: Jump and Duck also push up/down, as their key aliases do (Axis aUp Speed=+-300)
			if( HeldCmd[j] ~= "Jump" ) P.aUp += MOVE_AXIS;
			else if( HeldCmd[j] ~= "Duck" ) P.aUp -= MOVE_AXIS;
			continue;
		}
		P.SetPropertyText( HeldVar( HeldCmd[j] ), "0" );
		if( bDebug )
			Log( "DS9Gamepad: release "$HeldCmd[j] );
		HeldCmd[j] = "";
	}
}

// Release anything the pad holds (menus opened, pad unplugged, disabled).
function ReleaseAll( PlayerPawn P )
{
	local int j;

	for( j = 0; j < 12; j++ )
		if( HeldCmd[j] != "" )
		{
			if( P != None )
				P.SetPropertyText( HeldVar( HeldCmd[j] ), "0" );
			HeldCmd[j] = "";
		}
	SetStickGait( P, 0 );
	RampValue = 0.0; AimTarget = None;
}

// whether a held pad command presses this input button
function bool PadHolds( string Var )
{
	local int j;

	for( j = 0; j < 12; j++ )
		if( HeldCmd[j] != "" && HeldVar( HeldCmd[j] ) ~= Var )
			return true;
	return false;
}

// The stick's gait: sneaking presses bSneak, walking bRun (the Walking key's button), as the keys do; on leaving a gait the
// button is let go unless a pad button holds it. The game's walking logic then sets the pace and the animations.
function SetStickGait( PlayerPawn P, int Gait )
{
	StickGait = Gait;
	if( CTVE_PlayerPawn(P) != None )
	{
		if( Gait == 1 )
			CTVE_PlayerPawn(P).bSneak = 1;
		else if( bStickSneak && !PadHolds( "bSneak" ) )
			CTVE_PlayerPawn(P).bSneak = 0;
	}
	if( P != None )
	{
		if( Gait == 2 )
			P.bRun = 1;
		else if( bStickWalk && !PadHolds( "bRun" ) )
			P.bRun = 0;
	}
	bStickSneak = Gait == 1;
	bStickWalk = Gait == 2;
}

// the gait for a shaped push, with a little hysteresis so that a stick held at a border does not flicker between two gaits
function int GaitFor( float M )
{
	local float S, W;

	S = SneakZone; W = WalkZone;
	if( StickGait == 1 ) S += 0.04;
	if( StickGait == 2 ) { S -= 0.04; W += 0.04; }
	if( StickGait == 3 ) W -= 0.04;
	if( M < S ) return 1;
	if( M < W ) return 2;
	return 3;
}

function Rumble( float Low, float High, float Seconds )
{
	if( bRumble && RumbleScale > 0.0 )
		NabGamepadRumble( Low * RumbleScale, High * RumbleScale, Seconds );
}

// rumble for shots and damage
function Feedback( PlayerPawn P )
{
	local int St, Dmg;
	local float S;

	if( !bRumble || P == None )
	{
		if( P != None ) LastHealth = P.Health;
		return;
	}
	if( LastHealth > 0 && P.Health < LastHealth )
	{
		Dmg = LastHealth - P.Health;
		if( P.Health <= 0 )
			Rumble( 1.0, 0.9, 0.6 );
		else
		{
			S = FClamp( Dmg / 30.0, 0.25, 1.0 );
			Rumble( 0.3 + 0.7 * S, 0.2 + 0.6 * S, 0.12 + 0.28 * S );
		}
	}
	LastHealth = P.Health;
	St = 0;
	if( P.Health > 0 && P.Weapon != None )
	{
		if( P.Weapon.IsInState('NormalFire') )
			St = 1;
		else if( P.Weapon.IsInState('AltFiring') )
			St = 2;
	}
	if( St != 0 && (St != LastFireState || P.Level.TimeSeconds >= NextFirePulse) )
	{
		NextFirePulse = P.Level.TimeSeconds + 0.16;
		if( St == 1 )
			Rumble( 0.06, 0.33, 0.07 );
		else
			Rumble( 0.21, 0.45, 0.12 );
	}
	LastFireState = St;
}

function name WeaponState( PlayerPawn P )
{
	if( P.Weapon == None )
		return '';
	return P.Weapon.GetStateName();
}

// bDebug: the weapon's state as the player's fire input sees it (CTV_Player's raise, obstruction and hand placement)
function string WeaponDebug( PlayerPawn P )
{
	if( P.Weapon == None )
		return "";
	return " switch="$P.GetPropertyText("WeaponSwitch")$" obstructed="$P.GetPropertyText("bWeaponObstructed")$" glow="$P.Weapon.ScaleGlow
		$" weapon at "$((P.Weapon.Location - P.Location) << P.Rotation)$" (player space)";
}

// The pad's state with the triggers as slots 15 and 16; false without a pad.
function bool Poll( out float LX, out float LY, out float RX, out float RY, out int Mask )
{
	local float LT, RT;

	bConnected = NabGamepadPoll( LX, LY, RX, RY, LT, RT, Mask );
	if( bConnected && PadName == "" )
		PadName = NabGamepadName();
	if( !bConnected )
		PadName = "";
	if( LT > TriggerThreshold ) Mask = Mask | (1 << 15);
	if( RT > TriggerThreshold ) Mask = Mask | (1 << 16);
	return bConnected;
}

// While a menu is open (DS9_Console): nothing is run, the live state is published for the menu navigation and presses
// are recorded (the options page's button assignment). Returns the buttons newly pressed since the last call.
function int PollUI( PlayerPawn P )
{
	local float LX, LY, RX, RY;
	local int Mask, Pressed, i;

	if( !bInUI )
	{
		ReleaseAll( P );
		bInUI = true;
	}
	if( !Poll( LX, LY, RX, RY, Mask ) || !bEnabled )
	{
		UIMask = 0; UIOldMask = 0; UILX = 0; UILY = 0; UIRX = 0; UIRY = 0;
		return 0;
	}
	UIMask = Mask; UILX = LX; UILY = LY; UIRX = RX; UIRY = RY;
	Pressed = Mask & ~UIOldMask;
	for( i = 0; i < 17; i++ )
		if( (Pressed & (1 << i)) != 0 )
		{
			LastPressed = i;
			PressSerial++;
		}
	UIOldMask = Mask;
	OldMask = Mask;
	SuppressMask = Mask;                         // what is still held when the game resumes does nothing there (B closing
	                                             // the menu must not crouch) until it is let go
	if( P != None )
		LastHealth = P.Health;
	return Pressed;
}

// Called from CTVE_PlayerPawn.PlayerInput once per frame while playing (after mouse and keyboard, before the movement keys
// are turned into acceleration).
function Process( PlayerPawn P, float DeltaTime )
{
	local float LX, LY, RX, RY, OX, OY, SX, SY;
	local float LMag, RMag, FOVScale, Speed, SlowFactor, YawPull, PitchPull;
	local int Mask, Changed, i;

	bInUI = false;
	if( !Poll( LX, LY, RX, RY, Mask ) || !bEnabled )
	{
		if( bWasConnected )
			ReleaseAll( P );
		bWasConnected = false;
		OldMask = 0; UIOldMask = 0;
		return;
	}
	bWasConnected = true;
	UIOldMask = Mask;
	SuppressMask = SuppressMask & Mask;
	Mask = Mask & ~SuppressMask;
	Feedback( P );

	// once-per-press commands
	Changed = Mask & ~OldMask;
	for( i = 0; i < 17; i++ )
		if( (Changed & (1 << i)) != 0 )
		{
			LastPressed = i;
			PressSerial++;
			if( i == 0 && P.IsInState('Frozen') )
				P.ConsoleCommand( "DS9SkipLine" );      // A in a scene (the player held): the line being spoken ends, the next starts
			else if( HeldVar( ButtonBind[i] ) == "" )
				RunCommand( P, ButtonBind[i] );
		}
	OldMask = Mask;
	UpdateHeld( P, Mask );

	FOVScale = P.DesiredFOV * 0.01111;

	// left stick: movement, as the movement keys. With bStickGaits the push picks the gait (sneak, walk, run) and the
	// player moves at that gait's full pace (the stick's direction at full strength); without, the push scales the
	// acceleration only, as before.
	LMag = Shape( LX, LY, LeftDeadzone, MoveCurve, OX, OY );
	if( bStickGaits && LMag > 0.0 )
	{
		SetStickGait( P, GaitFor( LMag ) );
		OX /= LMag; OY /= LMag;
	}
	else
		SetStickGait( P, 0 );
	if( LMag > 0.0 )
	{
		P.aStrafe += OX * MOVE_AXIS;
		P.aBaseY += OY * MOVE_AXIS;
	}

	// right stick: look
	RMag = Shape( RX, RY, RightDeadzone, LookCurve, SX, SY );
	if( bLookRamp )
	{
		if( RMag >= RampThreshold )
			RampValue = FMin( 1.0, RampValue + DeltaTime / FMax( 0.05, RampTime ) );
		else
			RampValue = FMax( 0.0, RampValue - DeltaTime / FMax( 0.02, RampDecay ) );
		Speed = 1.0 + (RampMax - 1.0) * RampValue * RampValue * (3.0 - 2.0 * RampValue);
	}
	else
		Speed = 1.0;
	AimAssistUpdate( P, DeltaTime, RMag, SlowFactor, YawPull, PitchPull );
	if( bInvertY )
		SY = -SY;
	P.aTurn += (SX * LookSpeedYaw * Speed * SlowFactor * FOVScale + YawPull) * DEG_TO_AXIS;
	P.aLookUp += (SY * LookSpeedPitch * Speed * SlowFactor * FOVScale + PitchPull) * DEG_TO_AXIS;
	if( bDebug && P.Level.TimeSeconds >= NextDebugTime )
	{
		NextDebugTime = P.Level.TimeSeconds + 0.25;
		Log( "DS9Gamepad L="$LX$","$LY$" R="$RX$","$RY$" mask="$Mask$" ramp="$RampValue$" slow="$SlowFactor$" target="$AimTarget$" aTurn="$P.aTurn$" aBaseY="$P.aBaseY$" aStrafe="$P.aStrafe$" gait="$StickGait$" bRun="$P.bRun$" speed="$int(VSize(P.Velocity))$" bFire="$P.bFire$" state="$P.GetStateName()$" weapon="$P.Weapon$" in "$WeaponState( P )$WeaponDebug( P ) );
	}
}

// ---- helpers of the options page ----

// Bind Cmd to a slot: the slot's old command is dropped and Cmd leaves its other slots.
function AssignBinding( string Cmd, int Slot )
{
	local int i;

	if( Slot < 0 || Slot > 16 )
		return;
	if( Cmd != "" )
		for( i = 0; i < 17; i++ )
			if( ButtonBind[i] ~= Cmd )
				ButtonBind[i] = "";
	ButtonBind[Slot] = Cmd;
}

// 0 off, 1 low, 2 standard, 3 high
function ApplyAimPreset( int Level )
{
	switch( Level )
	{
		case 0: AimAssist = 0.0; break;
		case 1: AimAssist = 0.35; AimSlowdown = 0.30; AimMagnetism = 0.20; AimRange = 2500.0; AimCone = 5.0; break;
		case 2: AimAssist = 0.60; AimSlowdown = 0.50; AimMagnetism = 0.40; AimRange = 3000.0; AimCone = 6.0; break;
		case 3: AimAssist = 0.90; AimSlowdown = 0.70; AimMagnetism = 0.70; AimRange = 4000.0; AimCone = 9.0; break;
	}
}

function int AimPreset()
{
	if( AimAssist <= 0.0 ) return 0;
	if( AimAssist < 0.5 ) return 1;
	if( AimAssist < 0.8 ) return 2;
	return 3;
}

function ResetToDefaults()
{
	bEnabled = true; TriggerThreshold = 0.30;
	LeftDeadzone = 0.20; RightDeadzone = 0.15; OuterDeadzone = 0.95;
	LookCurve = 1.80; MoveCurve = 1.00; bStickGaits = true; SneakZone = 0.35; WalkZone = 0.75; LookSpeedYaw = 180.0; LookSpeedPitch = 120.0; bInvertY = false;
	bLookRamp = true; RampTime = 0.40; RampMax = 1.60; RampThreshold = 0.90; RampDecay = 0.15;
	ApplyAimPreset( 1 );
	bRumble = true; RumbleScale = 1.0; CursorSpeed = 700.0;
	ButtonBind[0] = "Jump"; ButtonBind[1] = "Duck"; ButtonBind[2] = "InventoryActivate"; ButtonBind[3] = "Tricorder";
	ButtonBind[4] = "ShowObjectives"; ButtonBind[5] = ""; ButtonBind[6] = "ShowMenu"; ButtonBind[7] = "Sneaking";
	ButtonBind[8] = "CenterView"; ButtonBind[9] = "PrevWeapon"; ButtonBind[10] = "NextWeapon"; ButtonBind[11] = "Flashlight";
	ButtonBind[12] = "UseHealthItem"; ButtonBind[13] = "InventoryPrevious"; ButtonBind[14] = "InventoryNext";
	ButtonBind[15] = "AltFire"; ButtonBind[16] = "Fire";
}

defaultproperties
{
	bEnabled=True
	TriggerThreshold=0.30
	LeftDeadzone=0.20
	RightDeadzone=0.15
	OuterDeadzone=0.95
	LookCurve=1.80
	MoveCurve=1.00
	bStickGaits=True
	SneakZone=0.35
	WalkZone=0.75
	LookSpeedYaw=180.0
	LookSpeedPitch=120.0
	bLookRamp=True
	RampTime=0.40
	RampMax=1.60
	RampThreshold=0.90
	RampDecay=0.15
	AimAssist=0.35
	AimSlowdown=0.30
	AimMagnetism=0.20
	AimRange=2500.0
	AimCone=5.0
	ButtonBind(0)="Jump"
	ButtonBind(1)="Duck"
	ButtonBind(2)="InventoryActivate"
	ButtonBind(3)="Tricorder"
	ButtonBind(4)="ShowObjectives"
	ButtonBind(6)="ShowMenu"
	ButtonBind(7)="Sneaking"
	ButtonBind(8)="CenterView"
	ButtonBind(9)="PrevWeapon"
	ButtonBind(10)="NextWeapon"
	ButtonBind(11)="Flashlight"
	ButtonBind(12)="UseHealthItem"
	ButtonBind(13)="InventoryPrevious"
	ButtonBind(14)="InventoryNext"
	ButtonBind(15)="AltFire"
	ButtonBind(16)="Fire"
	bRumble=True
	RumbleScale=1.00
	CursorSpeed=700.0
}
