//=============================================================================
// DS9_flashlight
// Michel
//=============================================================================
class DS9_Flashlight extends Pickup;

#exec MESH C3DIMPORT MESH=DS9_Flashlight C3DFILE=MODELS\SimmsBeacon.c3d

#exec AUDIO IMPORT FILE="Sounds\FSHLITE1.WAV" NAME="FSHLITE1"   GROUP="Pickups"
#exec AUDIO IMPORT FILE="Sounds\fshlite2.WAV" NAME="FSHLITE2"   GROUP="Pickups"

#exec TEXTURE IMPORT NAME=I_Flashlight FILE=TEXTURES\i_simmsbeacon.flc GROUP="Icons" MIPS=OFF

var DS9_FlashLightBeam s;
var float TimeChange;
var Vector HitNormal,HitLocation,EndTrace,StartTrace,X,Y,Z,NewHitLocation;

var int LightMode;
var bool bAttached;

//var DS9_FlashLight_Actor attachActor;

function SetSize()
{
	if( CTV_Female( Level.Player ) != None )
		DrawScale = 0.8;
	else
		DrawScale = 1.0;
}

function DoAttach()
{
	SetSize();
	bHidden = false;
	if( bAttached )
		return;
	bAttached = true;

	if( InSoftwareMode() )
		bHidden = true;
	else
		bHidden = false;

	C3DAttach( Level.Player, 'Wrist', 'Arm' );		
}

function DoDetach()
{
	bHidden = true;
	if( bAttached == false )
		return;
	bAttached = false;
	C3DDetach( Level.Player );	
}

function bool DoBeamVisualFX()
{
	return ( ! bHidden );
}

state Activated
{
	function EndState()
	{
		if( s!=None ) 
			s.Destroy();
		s = None;

		Super.EndState();		
	}
	
	function Tick( float DeltaTime )
	{ 
		local Actor A;
		local int ffCount;
		local vector path;
		local vector start;
		local rotator rot;

		TimeChange += DeltaTime * 3.3333;

		if (TimeChange > 1) 
		{	
			Charge -= int(TimeChange);
			TimeChange = TimeChange - int( TimeChange );
		}
		
		if( Charge <= 0 ) 
		{
			if( Level.Player.MyHud != None )
				Level.Player.MyHud.HudMessage( ExpireMessage );	
			Activate();
		}

		if( s == None || Pawn( Owner ) == None ) 
			Return;

		if( Charge < 400 ) 
			s.LightBrightness = byte( Charge * 0.6 + 10 );
	
		if( Level.Player.bForceFirstPerson && Level.Player.Weapon != None )
			rot = Level.Player.Weapon.Rotation;
		else
			rot = Level.Player.Camera.CameraDesiredRotation;
		
		EndTrace = Level.Player.Location + 10000* Vector( rot );

		EndTrace.Z += 4000;	// scale this to adjust pitch player holds flashlight

		start = Level.Player.Location;

		A = Trace(HitLocation,HitNormal,EndTrace,start, True);

		path = EndTrace - Level.Player.Location;
		path /= vsize( path );

		while( A != None && DS9_ForceField_Mover( A ) != None )
		{
			++ffCount;

			start = HitLocation;
			start += path * 25; // through field

			A = Trace(HitLocation,HitNormal,EndTrace,start, True);

			if( ffCount > 5 )
				break;
		}

		if( A == None )
			HitLocation = EndTrace;

		if( Level.Player.Health <= 0 )
			Activate(); // send to around player mode
		s.SetLocation(HitLocation-vector(Level.Player.Camera.CameraDesiredRotation)*64);
	}
	
	function BeginState()
	{
		DoAttach();

		if( Level.Player.MyHud != None )
			Level.Player.MyHud.HudEvent( 20 ); // queues hud to update supplies

		if ( LightMode == 0 )
		{
			TimeChange = 0;
			Owner.PlaySound( ActivateSound, , , , , , true );		
			GetAxes(Level.Player.Camera.CameraDesiredRotation,X,Y,Z);	
			EndTrace = Level.Player.Location + 10000* Vector(Level.Player.Camera.CameraDesiredRotation);
			Trace(HitLocation,HitNormal,EndTrace,Level.Player.Location+Y*17);
			s = Spawn(class'DS9_FlashLightBeam', Level.Player, '', HitLocation+HitNormal*40);
			s.LightHue = LightHue;
			s.LightRadius = LightRadius;		
			if (Charge<400) s.LightBrightness=byte(Charge*0.6+10);	
			if (s==None) GoToState('DeActivated');	
		}
	}
	
	function Activate()
	{
		Level.Player.MyHud.HudEvent( 20 ); // queues hud to update supplies
	
		if ( LightMode==0 && Charge > 0  )
		{
			if( s != None )
				s.Destroy();
			s = None;

			LightMode++;
			LightType = LT_Steady;
			LightEffect = LE_CloudCast;
			LightBrightness = 255;
			LightHue = 39;
			LightSaturation = 100;
			LightRadius = 5;
		}	
		else
			GoToState('DeActivated');	
	}

	Begin:
}

state DeActivated
{
	function BeginState()
	{
		DoDetach();

		Level.Player.MyHud.HudEvent( 20 ); // queues hud to update supplies
		Level.Player.PlaySound( DeActivateSound, , , , , , true );
		LightType = LT_None;
		LightEffect = LE_None;
		LightMode = 0;
	}

	function Tick( float DeltaTime )
	{
		TimeChange += DeltaTime * 6.6666;

		if( TimeChange > 1 && Charge < Default.Charge ) 
		{		
			Charge += int(TimeChange);
			TimeChange = TimeChange - int(TimeChange);
		}
	}
}

