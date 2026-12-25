//=============================================================================
// Actor: The base class of all actors.
// This is a built-in Unreal class and it shouldn't be modified.
//=============================================================================
class Actor extends Object
	abstract
	native
	nativereplication;

// Imported data (during full rebuild).
#exec Texture Import File=Textures\S_Actor.pcx Name=S_Actor Mips=Off Flags=2

// Flags.

// Other flags.

// Priority Parameters
// Actor's current physics mode.

// Net variables.
enum ENetRole
{
	ROLE_None,              // No role at all.
	ROLE_DumbProxy,			// Dumb proxy of this actor.
	ROLE_SimulatedProxy,	// Locally simulated proxy of this actor.
	ROLE_AutonomousProxy,	// Locally autonomous proxy of this actor.
	ROLE_Authority,			// Authoritative control over the actor.
};

// Owner.

// Execution and timer variables.

// Animation variables.

//-----------------------------------------------------------------------------
// Structures.

// Identifies a unique convex volume in the world.
struct PointRegion
{
	var zoneinfo Zone;       // Zone.
	var int      iLeaf;      // Bsp leaf.
	var byte     ZoneNumber; // Zone number.
};

//-----------------------------------------------------------------------------
// Major actor properties.

// Scriptable.
//<NOTE> MIA - old variable definition
//var Pawn                  Instigator;    // Pawn responsible for damage.

// Internal.

// OldUnreal: Sound priority multiplier for regular sounds. 1=Lowest Prio, 255=Highest Prio.
// You can set this property's value in defaultproperties and still be compatible with UT v436.
// Setting this value programatically will break your actor in UT v436, however.
// We squeezed this variable into the 1 byte padding zone between LatentByte and
// LatentInt to preserve binary compatibility with native mods
 


// Internal tags.

// The actor's position and rotation.

//Editing flags

// What kind of gameplay scenarios to appear in.

//-----------------------------------------------------------------------------
// Display properties.

// Drawing effect.

// Style for rendering sprites, meshes.

// Other display properties.

// Display.
//var(Display)  float     VisibilityHeight;// cylinder.  Zero=infinite visibility.

// Not yet implemented.
//var(Display) bool       bShadowCast;     // Casts shadows.

// Advanced.


// Multiple skin support.

// CTV - LOD Options

//-----------------------------------------------------------------------------
// Sound.

// Ambient sound.

// Low pass


// OldUnreal: Sound priority multiplier for ambient sound. 1=Lowest Prio, 255=Highest Prio.
// You can set this property's value in defaultproperties and still be compatible with UT v436.
// Setting this value programatically will break your actor in UT v436, however.
   

// Regular sounds.

// Sound slots for actors.
enum ESoundSlot
{
	SLOT_None,      // Allows multiple interruptless playback of multiple Sounds in this slot.
	SLOT_Misc,
	SLOT_Pain,
	SLOT_Interact,
	SLOT_Ambient,
	SLOT_Talk,
	SLOT_Interface, // Will make this sound playback as is without any spatial effects or distance attenuation applied.
};

// Music transitions.
enum EMusicTransition
{
	MTRAN_None,
	MTRAN_Instant,
	MTRAN_Segue,
	MTRAN_Fade,
	MTRAN_FastFade,
	MTRAN_SlowFade,
};

//-----------------------------------------------------------------------------
// Collision.

// Collision size.

// Collision flags.

//-----------------------------------------------------------------------------
// Lighting.

// Light modulation.

// Spatial light effect to use.

// Lighting info.

// Light properties.

// Lighting.

//-----------------------------------------------------------------------------
// Physics.

// Options.

// Dodge move direction.

// Physics properties.
//-----------------------------------------------------------------------------
// Animation.

// Animation control.

//-----------------------------------------------------------------------------
// Networking.

// Network control.

// Symmetric network flags, valid during replication only.

//-----------------------------------------------------------------------------
//The Collective - our additions to the Actor class (variables).
//-----------------------------------------------------------------------------

// Misc

// Dialogue stuff

enum EFoleySoundType
{
	FS_FootStepWalk,
	FS_FootStepRun,
	FS_FootStepStop,
	FS_FootStepLand,
	FS_BodyFall,
	FS_HandImpact,
	FS_PunchImpact,
	FS_KickImpact,
	FS_BoneImpact,
	FS_SwordImpact,
	FS_MeleeMiss,
	FS_MalePain,
	FS_FemalePain,
	FS_MaleDie,
	FS_FemaleDie,
	FS_MaleBreath,
	FS_FemaleBreath,
	FS_MaleGasp,
	FS_FemaleGasp,
	FS_MaleExertion,
	FS_FemaleExertion,
	FS_MaleDrown,
	FS_FemaleDrown,
};




// Tricorder Data
// Tricorder Stuff

// Frozen actor state stuff
// Ghost system flags

// Dynamic mesh/skeleton info.


// Index into manager list if this actor is managed

// Floor Shadow stuff

// Last surface hit, or stepped on, textures ( used for sound or physics, or world texture manipulation )

// Multi Mesh Stuff

// Multi Texture Stuff

// Commander & Spline stuff

//<NOTE> added by MIA
struct ActorListEntry
{
	var Actor	Item;
	var int		bAttackedMe;
	var float	TimeStamp;
};

struct EnemyListEntry
{
	var Actor	Item;
	var int		bAttackedMe;
	var int		bHated;
	var int		numTimesHitMe;
	var int		priority;
	var float	TimeStamp;
};

// TODO - Move these lists to pawn.uc?? GP.
//<NOTE> end additions

//-----------------------------------------------------------------------------
// Enums.

// Travelling from server to server.
enum ETravelType
{
	TRAVEL_Absolute,	// Absolute URL.
	TRAVEL_Partial,		// Partial (carry name, reset server).
	TRAVEL_Relative,	// Relative URL.
};

// Input system states.
enum EInputAction
{
	IST_None,    // Not performing special input processing.
	IST_Press,   // Handling a keypress or button press.
	IST_Hold,    // Handling holding a key or button.
	IST_Release, // Handling a key or button release.
	IST_Axis,    // Handling analog axis movement.
};

// Input keys.
enum EInputKey
{
	/*00*/	IK_None			,IK_LeftMouse	,IK_RightMouse	,IK_Cancel		,
	/*04*/	IK_MiddleMouse	,IK_Unknown05	,IK_Unknown06	,IK_Unknown07	,
	/*08*/	IK_Backspace	,IK_Tab         ,IK_Unknown0A	,IK_Unknown0B	,
	/*0C*/	IK_Unknown0C	,IK_Enter	    ,IK_Unknown0E	,IK_Unknown0F	,
	/*10*/	IK_Shift		,IK_Ctrl	    ,IK_Alt			,IK_Pause       ,
	/*14*/	IK_CapsLock		,IK_MouseButton4,IK_MouseButton5,IK_MouseButton6,
	/*18*/	IK_MouseButton7	,IK_MouseButton8,IK_Unknown1A	,IK_Escape		,
	/*1C*/	IK_Unknown1C	,IK_Unknown1D	,IK_Unknown1E	,IK_Unknown1F	,
	/*20*/	IK_Space		,IK_PageUp      ,IK_PageDown    ,IK_End         ,
	/*24*/	IK_Home			,IK_Left        ,IK_Up          ,IK_Right       ,
	/*28*/	IK_Down			,IK_Select      ,IK_Print       ,IK_Execute     ,
	/*2C*/	IK_PrintScrn	,IK_Insert      ,IK_Delete      ,IK_Help		,
	/*30*/	IK_0			,IK_1			,IK_2			,IK_3			,
	/*34*/	IK_4			,IK_5			,IK_6			,IK_7			,
	/*38*/	IK_8			,IK_9			,IK_Unknown3A	,IK_Unknown3B	,
	/*3C*/	IK_Unknown3C	,IK_Unknown3D	,IK_Unknown3E	,IK_Unknown3F	,
	/*40*/	IK_Unknown40	,IK_A			,IK_B			,IK_C			,
	/*44*/	IK_D			,IK_E			,IK_F			,IK_G			,
	/*48*/	IK_H			,IK_I			,IK_J			,IK_K			,
	/*4C*/	IK_L			,IK_M			,IK_N			,IK_O			,
	/*50*/	IK_P			,IK_Q			,IK_R			,IK_S			,
	/*54*/	IK_T			,IK_U			,IK_V			,IK_W			,
	/*58*/	IK_X			,IK_Y			,IK_Z			,IK_Unknown5B	,
	/*5C*/	IK_Unknown5C	,IK_Unknown5D	,IK_Unknown5E	,IK_Unknown5F	,
	/*60*/	IK_NumPad0		,IK_NumPad1     ,IK_NumPad2     ,IK_NumPad3     ,
	/*64*/	IK_NumPad4		,IK_NumPad5     ,IK_NumPad6     ,IK_NumPad7     ,
	/*68*/	IK_NumPad8		,IK_NumPad9     ,IK_GreyStar    ,IK_GreyPlus    ,
	/*6C*/	IK_Separator	,IK_GreyMinus	,IK_NumPadPeriod,IK_GreySlash   ,
	/*70*/	IK_F1			,IK_F2          ,IK_F3          ,IK_F4          ,
	/*74*/	IK_F5			,IK_F6          ,IK_F7          ,IK_F8          ,
	/*78*/	IK_F9           ,IK_F10         ,IK_F11         ,IK_F12         ,
	/*7C*/	IK_F13			,IK_F14         ,IK_F15         ,IK_F16         ,
	/*80*/	IK_F17			,IK_F18         ,IK_F19         ,IK_F20         ,
	/*84*/	IK_F21			,IK_F22         ,IK_F23         ,IK_F24         ,
	/*88*/	IK_Unknown88	,IK_Unknown89	,IK_Unknown8A	,IK_Unknown8B	,
	/*8C*/	IK_Unknown8C	,IK_Unknown8D	,IK_Unknown8E	,IK_Unknown8F	,
	/*90*/	IK_NumLock		,IK_ScrollLock  ,IK_Unknown92	,IK_Unknown93	,
	/*94*/	IK_Unknown94	,IK_Unknown95	,IK_Unknown96	,IK_Unknown97	,
	/*98*/	IK_Unknown98	,IK_Unknown99	,IK_Unknown9A	,IK_Unknown9B	,
	/*9C*/	IK_Unknown9C	,IK_Unknown9D	,IK_Unknown9E	,IK_Unknown9F	,
	/*A0*/	IK_LShift		,IK_RShift      ,IK_LControl    ,IK_RControl    ,
	/*A4*/	IK_UnknownA4	,IK_UnknownA5	,IK_UnknownA6	,IK_UnknownA7	,
	/*A8*/	IK_UnknownA8	,IK_UnknownA9	,IK_UnknownAA	,IK_UnknownAB	,
	/*AC*/	IK_UnknownAC	,IK_UnknownAD	,IK_UnknownAE	,IK_UnknownAF	,
	/*B0*/	IK_UnknownB0	,IK_UnknownB1	,IK_UnknownB2	,IK_UnknownB3	,
	/*B4*/	IK_UnknownB4	,IK_UnknownB5	,IK_UnknownB6	,IK_UnknownB7	,
	/*B8*/	IK_UnknownB8	,IK_UnknownB9	,IK_Semicolon	,IK_Equals		,
	/*BC*/	IK_Comma		,IK_Minus		,IK_Period		,IK_Slash		,
	/*C0*/	IK_Tilde		,IK_UnknownC1	,IK_UnknownC2	,IK_UnknownC3	,
	/*C4*/	IK_UnknownC4	,IK_UnknownC5	,IK_UnknownC6	,IK_UnknownC7	,
	/*C8*/	IK_Joy1	        ,IK_Joy2	    ,IK_Joy3	    ,IK_Joy4	    ,
	/*CC*/	IK_Joy5	        ,IK_Joy6	    ,IK_Joy7	    ,IK_Joy8	    ,
	/*D0*/	IK_Joy9	        ,IK_Joy10	    ,IK_Joy11	    ,IK_Joy12		,
	/*D4*/	IK_Joy13		,IK_Joy14	    ,IK_Joy15	    ,IK_Joy16	    ,
	/*D8*/	IK_UnknownD8	,IK_UnknownD9	,IK_UnknownDA	,IK_LeftBracket	,
	/*DC*/	IK_Backslash	,IK_RightBracket,IK_SingleQuote	,IK_UnknownDF	,
	/*E0*/  IK_JoyX			,IK_JoyY		,IK_JoyZ		,IK_JoyR		,
	/*E4*/	IK_MouseX		,IK_MouseY		,IK_MouseZ		,IK_MouseW		,
	/*E8*/	IK_JoyU			,IK_JoyV		,IK_UnknownEA	,IK_UnknownEB	,
	/*EC*/	IK_MouseWheelUp ,IK_MouseWheelDown,IK_Unknown10E,UK_Unknown10F  ,
	/*F0*/	IK_JoyPovUp     ,IK_JoyPovDown	,IK_JoyPovLeft	,IK_JoyPovRight	,
	/*F4*/	IK_UnknownF4	,IK_UnknownF5	,IK_Attn		,IK_CrSel		,
	/*F8*/	IK_ExSel		,IK_ErEof		,IK_Play		,IK_Zoom		,
	/*FC*/	IK_NoName		,IK_PA1			,IK_OEMClear
};

var(Advanced) const bool bStatic;  // Does not move or change over time.
var(Advanced) bool bHidden;  // Is hidden during gameplay.
var(Advanced) const bool bNoDelete;  // Cannot be deleted during play.
var bool bAnimFinished;  // Unlooped animation sequence has finished.
var bool bAnimLoop;  // Whether animation is looping.
var bool bAnimNotify;  // Whether a notify is applied to the current sequence.
var bool bAnimByOwner;  // Animation dictated by owner.
var const bool bDeleteMe;  // About to be deleted.
var transient const bool bAssimilated;  // Actor dynamics are assimilated in world geometry.
var transient const bool bTicked;  // Actor has been updated.
var transient bool bLightChanged;  // Recalculate this light's lighting now.
var bool bDynamicLight;  // Temporarily treat this as a dynamic light.
var bool bTimerLoop;  // Timer loops (else is one-shot).
var(Advanced) bool bCanTeleport;  // This actor can be teleported.
var(Advanced) bool bOwnerNoSee;  // Everything but the owner can see this actor.
var(Advanced) bool bOnlyOwnerSee;  // Only owner can see this actor.
var Const     bool bIsMover;  // Is a mover.
var(Advanced) bool bAlwaysRelevant;  // Always relevant for network.
var Const	  bool bAlwaysTick;  // Update even when players-only.
var(Advanced) bool bHighDetail;  // Only show up on high-detail.
var(Advanced) bool bStasis;  // In StandAlone games, turn off if not in a recently rendered zone turned off if  bCanStasis  and physics = PHYS_None or PHYS_Rotating.
var(Advanced) bool bForceStasis;  // Force stasis when not recently rendered, even if physics not none or rotating.
var const	  bool bIsPawn;  // True only for pawns.
var(Advanced) const bool bNetTemporary;  // Tear-off simulation in network play.
var(Advanced) const bool bNetOptional;  // Actor should only be replicated if bandwidth available.
var bool bReplicateInstigator;  // Replicate instigator to client (used by bNetTemporary projectiles).
var bool bTrailerSameRotation;  // If PHYS_Trailer and true, have same rotation as owner.
var bool bTrailerPrePivot;  // If PHYS_Trailer and true, offset from owner by PrePivot.
var bool bClientAnim;
var bool bSimFall;  // dumb proxy should simulate fall
var(Movement) const enum EPhysics
{
	// DS9-on-469e: 469e's values keep 469e's numbers (the engine switches on them); the game's added modes follow.
	// The game had PHYS_CTVE_Interpolating at 9, so its compiled packages and maps number four values differently
	// (9 -> 12, 10 -> 9, 11 -> 10, 12 -> 11): see DECISIONS.md, "Enums".
	PHYS_None,
	PHYS_Walking,
	PHYS_Falling,
	PHYS_Swimming,
	PHYS_Flying,
	PHYS_Rotating,
	PHYS_Projectile,
	PHYS_Rolling,
	PHYS_Interpolating,
	PHYS_MovingBrush,
	PHYS_Spider,
	PHYS_Trailer,
	PHYS_CTVE_Interpolating,
	PHYS_Clambering,
	PHYS_Climbing,
	PHYS_Hanging,
	PHYS_Particle,
	PHYS_Newtonian,
	PHYS_Weather,
	PHYS_Bubble,
	PHYS_PipePath,
	PHYS_Spark,
	PHYS_FanParticle,
	PHYS_RotatingYaw,
	PHYS_RotatingPitch,
	PHYS_SteamJet,
	PHYS_HotSpark,
	PHYS_ExhaustJet,
	PHYS_PlasmaThrower,
	PHYS_EMPulseRifle,
	PHYS_EMPulseRifleQuad,
	PHYS_Disintigration,
	PHYS_SimpleWalking,
	PHYS_SwarmObject,
	PHYS_WaterRing,
	PHYS_Fish,
	PHYS_Smoke,
	PHYS_Lava,
	PHYS_GasCloudM4,
	PHYS_BeamSustain,
	PHYS_BeamFadeTailCatchup,
	PHYS_BeamFadeTailStationary,
	PHYS_PlasmaJet,
	PHYS_EXP_Trail,
	PHYS_EXP_Core,
	PHYS_EXP_Ring,
	PHYS_EXP_Smoke,
	PHYS_EXP_Cinder,
	PHYS_EXP_Particle,
	PHYS_EXP_Column,
	PHYS_Fire_Gas,
	PHYS_SpiralJet,
	PHYS_DisintigrationPhaser,
	PHYS_CTVE_Sparks,
	PHYS_FishInTank,
} Physics;
var ENetRole Role;
var(Networking) ENetRole RemoteRole;
var const transient int NetTag;
var const Actor Owner;  // Owner actor.
var(Object) name InitialState;
var(Object) name Group;
var float TimerRate;  // Timer event, 0=no timer.
var const float TimerCounter;  // Counts up until it reaches TimerRate.
var(Advanced) float LifeSpan;  // How old the object lives before dying, 0=forever.
var(Display) name AnimSequence;  // Animation sequence we're playing.
var(Display) float AnimFrame;  // Current animation frame, 0.0 to 1.0.
var(Display) float AnimRate;  // Animation rate in frames per second, 0=none, negative=velocity scaled.
var float TweenRate;  // Tween-into rate.
var Animation SkelAnim;
var(Display) float LODBias;
var const LevelInfo Level;  // Level this actor is on.
var transient const Level XLevel;  // Level object.
var(Events) name Tag;  // Actor's tag name.
var(Events) name Event;  // The event this actor causes.
var Actor Target;  // Actor we're aiming at (other uses as well).
var Actor Instigator;  // DS9-on-469e: an Actor in this game (469e: Pawn); same slot, see DECISIONS.md
var(Sound) sound AmbientSound;  // Ambient sound effect.
var travel Inventory Inventory;  // Inventory chain.
var const Actor Base;  // Moving brush actor we're standing on.
var const PointRegion Region;  // Region this actor is in.
var(Movement) name AttachTag;
var const byte StandingCount;  // Count of actors standing on this actor.
var const byte MiscNumber;  // Internal use.
var const byte LatentByte;  // Internal latent function use.
var(Sound) byte TransientSoundPriority;
var const int LatentInt;  // Internal latent function use.
var const float LatentFloat;  // Internal latent function use.
var const actor LatentActor;  // Internal latent function use.
var const array<actor,4> Touching;  // List of touching actors.
var private const int Unused;
var const actor Deleted;  // Next actor in just-deleted chain.
var const transient int CollisionTag;
var const transient int LightingTag;
var const transient int OtherTag;
var const transient int ExtraTag;
var const transient int SpecialTag;
var(Movement) const vector Location;  // Actor's location; use Move to set.
var(Movement) const rotator Rotation;  // Rotation.
var const vector OldLocation;  // Actor's old location one tick ago.
var const vector ColLocation;  // Actor's old location one move ago.
var(Movement) vector Velocity;  // Velocity.
var vector Acceleration;  // Acceleration.
var(Filter) float OddsOfAppearing;  // 0-1 - chance actor will appear in relevant game modes.
var(Advanced) bool bHiddenEd;  // Is hidden during editing.
var(Advanced) bool bDirectional;  // Actor shows direction arrow during editing.
var const bool bSelected;  // Selected in UnrealEd.
var const bool bMemorized;  // Remembered in UnrealEd.
var const bool bHighlighted;  // Highlighted in UnrealEd.
var bool bEdLocked;  // Locked in editor (no movement or rotation).
var(Advanced) bool bEdShouldSnap;  // Snap to grid in editor.
var transient bool bEdSnap;  // Should snap to grid in UnrealEd.
var transient const bool bTempEditor;  // Internal UnrealEd.
var(Filter) bool bDifficulty0;  // Appear in difficulty 0.
var(Filter) bool bDifficulty1;  // Appear in difficulty 1.
var(Filter) bool bDifficulty2;  // Appear in difficulty 2.
var(Filter) bool bDifficulty3;  // Appear in difficulty 3.
var(Filter) bool bSinglePlayer;  // Appear in single player.
var(Filter) bool bNet;  // Appear in regular network play.
var(Filter) bool bNetSpecial;  // Appear in special network play mode.
var bool bScriptInitialized;
var Actor HitActor;  // Actor to return instead of this one, if hit.
var(Display) enum EDrawType
{
	DT_None,
	DT_Sprite,
	DT_Mesh,
	DT_Brush,
	DT_RopeSprite,
	DT_VerticalSprite,
	DT_Terraform,
	DT_SpriteAnimOnce,
} DrawType;
var(Display) enum ERenderStyle
{
	STY_None,
	STY_Normal,
	STY_Masked,
	STY_Translucent,
	STY_Modulated,
	STY_Blended,
	STY_Subtractive,
	STY_PartialMasked,
} Style;
var(Display) texture Sprite;  // Sprite texture if DrawType=DT_Sprite.
var(Display) texture Texture;  // Misc texture.
var(Display) texture Skin;  // Special skin or enviro map texture.
var(Display) mesh Mesh;  // Mesh if DrawType=DT_Mesh.
var const export model Brush;  // Brush if DrawType=DT_Brush.
var(Display) float DrawScale;  // Scaling factor, 1.0=normal size.
var(Display) vector PrePivot;  // Offset from box center for drawing.
var(Display) float ScaleGlow;  // Multiplies lighting.
var(Display) float VisibilityRadius;  // Actor is drawn if viewer is within its visibility
var(Display) float VisibilityHeight;  // cylinder.  Zero=infinite visibility.
var(Display) byte AmbientGlow;  // Ambient brightness, or 255=pulsing.
var(Display) byte Fatness;  // Fatness (mesh distortion).
var(Display) float SpriteProjForward;  // Distance forward to draw sprite from actual location.
var(Display) bool bUnlit;  // Lights don't affect actor.
var(Display) bool bNoSmooth;  // Don't smooth actor's texture.
var(Display) bool bParticles;  // Mesh is a particle system.
var(Display) bool bRandomFrame;  // Particles use a random texture from among the default texture and the multiskins textures
var(Display) bool bMeshEnviroMap;  // Environment-map the mesh.
var(Display) bool bMeshCurvy;  // Curvy mesh.
var(Display) bool bFilterByVolume;  // Filter this sprite by its Visibility volume.
var(Display) bool bShadowCast;  // Casts shadows.
var bool bHurtEntry;  // keep HurtRadius from being reentrant
var(Advanced) bool bGameRelevant;  // Always relevant for game
var bool bCarriedItem;  // being carried, and not responsible for displaying self, so don't replicated location and rotation
var bool bForcePhysicsUpdate;  // force a physics update for simulated pawns
var(Advanced) bool bIsSecretGoal;  // This actor counts in the "secret" total.
var(Advanced) bool bIsKillGoal;  // This actor counts in the "death" toll.
var(Advanced) bool bIsItemGoal;  // This actor counts in the "item" count.
var(Advanced) bool bCollideWhenPlacing;  // This actor collides with the world when placing.
var(Advanced) bool bTravel;  // Actor is capable of travelling among servers.
var(Advanced) bool bMovable;  // Actor is capable of travelling among servers.
var(Display) texture MultiSkins[8];
var(Sound) byte SoundRadius;  // Radius of ambient sound.
var(Sound) byte SoundVolume;  // Volume of ambient sound.
var(Sound) byte SoundPitch;  // Sound pitch shift, 64.0=none.
var(Sound) byte SoundPriority;
var(Sound) float TransientSoundVolume;
var(Sound) float TransientSoundRadius;
var(Collision) const float CollisionRadius;  // Radius of collision cyllinder.
var(Collision) const float CollisionHeight;  // Half-height cyllinder.
var(Collision) const bool bCollideActors;  // Collides with other actors.
var(Collision) bool bCollideWorld;  // Collides with the world.
var(Collision) bool bBlockActors;  // Blocks other nonplayer actors.
var(Collision) bool bBlockPlayers;  // Blocks other player actors.
var(Collision) bool bProjTarget;  // Projectiles should potentially target this actor.
var(Lighting) enum ELightType
{
	LT_None,
	LT_Steady,
	LT_Pulse,
	LT_Blink,
	LT_Flicker,
	LT_Strobe,
	LT_BackdropLight,
	LT_SubtlePulse,
	LT_TexturePaletteOnce,
	LT_TexturePaletteLoop
} LightType;
var(Lighting) enum ELightEffect
{
	LE_None,
	LE_TorchWaver,
	LE_FireWaver,
	LE_WateryShimmer,
	LE_Searchlight,
	LE_SlowWave,
	LE_FastWave,
	LE_CloudCast,
	LE_StaticSpot,
	LE_Shock,
	LE_Disco,
	LE_Warp,
	LE_Spotlight,
	LE_NonIncidence,
	LE_Shell,
	LE_OmniBumpMap,
	LE_Interference,
	LE_Cylinder,
	LE_Rotor,
	LE_Unused,
	LE_DistanceFog,
} LightEffect;
var(LightColor) byte LightBrightness;
var(LightColor) byte LightHue;
var(LightColor) byte LightSaturation;
var(Lighting) byte LightRadius;
var(Lighting) byte LightPeriod;
var(Lighting) byte LightPhase;
var(Lighting) byte LightCone;
var(Lighting) byte VolumeBrightness;
var(Lighting) byte VolumeRadius;
var(Lighting) byte VolumeFog;
var(Lighting) bool bSpecialLit;  // Only affects special-lit surfaces.
var(Lighting) bool bActorShadows;  // Light casts actor shadows.
var(Lighting) bool bCorona;  // Light uses Skin as a corona.
var(Lighting) bool bLensFlare;  // Whether to use zone lens flare.
var(Movement) bool bBounce;  // Bounces when hits ground fast.
var(Movement) bool bFixedRotationDir;  // Fixed direction of rotation.
var(Movement) bool bRotateToDesired;  // Rotate to DesiredRotation.
var bool bInterpolating;  // Performing interpolating.
var const bool bJustTeleported;  // Used by engine physics - not valid for scripts.
var enum EDodgeDir
{
	DODGE_None,
	DODGE_Left,
	DODGE_Right,
	DODGE_Forward,
	DODGE_Back,
	DODGE_Active,
	DODGE_Done
} DodgeDir;
var(Movement) float Mass;  // Mass of this actor.
var(Movement) float Buoyancy;  // Water buoyancy.
var(Movement) rotator RotationRate;  // Change in rotation per second.
var(Movement) rotator DesiredRotation;  // Physics will rotate pawn to this if bRotateToDesired.
var float PhysAlpha;  // Interpolating position, 0.0-1.0.
var float PhysRate;  // Interpolation rate per second.
var Actor PendingTouch;  // Actor touched during move which wants to add an effect after the movement completes 
var float AnimLast;  // Last frame.
var float AnimMinRate;  // Minimum rate for velocity-scaled animation.
var float OldAnimRate;  // Animation rate of previous animation (= AnimRate until animation completes).
var plane SimAnim;  // replicated to simulated proxies.
var(Networking) float NetPriority;  // Higher priorities means update it more frequently.
var(Networking) float NetUpdateFrequency;  // How many seconds between net updates.
var const bool bNetInitial;  // Initial network update.
var const bool bNetOwner;  // Player owns this actor.
var const bool bNetRelevant;  // Actor is currently relevant. Only valid server side, only when replicating variables.
var const bool bNetSee;  // Player sees it in network play.
var const bool bNetHear;  // Player hears it in network play.
var const bool bNetFeel;  // Player collides with/feels it in network play.
var const bool bSimulatedPawn;  // True if Pawn and simulated proxy.
var const bool bDemoRecording;  // True we are currently demo recording
var const bool bClientDemoRecording;  // True we are currently recording a client-side demo
var const bool bClientDemoNetFunc;  // True if we're client-side demo recording and this call originated from the remote.
var const bool bNetViewingOwner;  // OldUnreal: The player's viewtarget owns this actor.
var(Display) class<RenderIterator> RenderIteratorClass;  // class to instantiate as the actor's RenderInterface
var transient RenderIterator RenderInterface;  // abstract iterator initialized in the Rendering engine
var bool bAnimReversed;  // Whether animation plays reversed. CTV
var float TweenAnimFrame;  // Which frame we're tweening to. (Currently Bones only) CTV
var(Display) vector AxisScale;  // Scaling factor along each axis
var(FarClipping) float ActorVisibilityRadius;  // Actor is drawn if viewer is within its visibility
var(Display) bool bForceFullLOD;  // hud turns this on temp to force max lod when scanning and other hud activites
var(SoundFilter) float LowPass;  // low-pass filtering - CTV
var(SoundFilter) float HighPass;  // high-pass filtering - CTV
var(Sound) float ObstructionFactor;  // How much obstructions effect sound (0.0 = none, 1.0 = max) - CTV
var(Sound) float StartTimeOffset;  // How many seconds into the sound the sound starts playing
var(Sound) float TransientSoundPitch;  // ctv
var rotator PreRotate;
var(Dialog) name Speaker_Tag;  // used to identify speaker types (three letter id)
var(Dialog) name Dialogue_Tag;  // used to identify SPECIFIC speaker types
var(Advanced) bool bHiddenInReflections;  // Is not drawn in reflections
var(Advanced) enum ERenderDetail
{
	RD_High_HardwareOnly,
	RD_High,
	RD_Low_HardWareOnly,
	RD_Low
} RenderDetail;
var(Lighting) float Specular;  // how much specular to apply. ( 0-1 )
var(Display) bool bRotatesInTricorder;  // some meshes don't have a back and need to be still
var(Display) bool bWaterEffects;
var CTVE_Bubbles bubbles;  // ptr to the water fx
var( FileInfo ) String TextInfo;  // the section
var( FileInfo ) String FileName;  // the file
var(Frozen) Name PreferredExitFrozenState;
var transient float LastRenderTime;
var transient bool bScriptSpawned;
var(ShutDown) bool bMustNotShutDown;
var(ShutDown) bool bWakeWhenSeePlayer;
var(ShutDown) bool bWakeWhenSeeZone;
var(ShutDown) bool bDestroyOnShutDown;
var bool bAskMeBeforeShuttingDown;
var bool bHasBegunPlay;
var(ShutDown) bool bIsGhost;
var(Display) int AnimType;
var(advanced) C3DMESHSTATE C3DOurMeshState;
var bool bC3DCallPreRender;
var(Display) bool bAutoTarget;  // ctv - do we autotarget this actor
var int ManagedIndex;
var transient float ScriptCycles;  // How many msecs were expended processing this actors scripts last cycle
var transient float AveScriptCycles;  // Average script msecs per cycle
var transient int NumWarnings;  // The number of script warnings this actor generated last cycle
var transient int NumLogs;  // The number of log statements this actor generated last cycle
var actor FloorShadow;
var class<actor> FloorShadowActor;
var Actor ShadowLightActor;
var float ShadowBrightness;
var(Display) bool bProjectsShadows;
var int HitSurface;
var texture HitTexture;
var texture FloorTexture;
var CTVE_MultiMesh MultiMesh;
var(Advanced) bool bMultiMeshSlowFilter;
var(Advanced) bool bMultiMeshRenderInitial;
var(Advanced) vector ColorFilter;
var(Advanced) float MotionBlur;
var(MultiTexture) bool bMultiTextureOn;  // Turn multi texturing on / off
var(MultiTexture) bool bMultiTextureEnvMap;  // Whether to pseudo environment map the second channel
var(MultiTexture) Texture MultiTextureTwo;  // The second channel texture
var(MultiTexture) ERenderStyle MultiTextureOneStyle;  // The render style for the first channel
var(MultiTexture) ERenderStyle MultiTextureTwoStyle;  // The render style for the second channel
var(MultiTexture) float MultiTextureOneScaleGlow;  // The blend ratio of the first channel
var(MultiTexture) float MultiTextureTwoScaleGlow;  // The blend ratio of the second channel
var(MultiTexture) bool bMultiTextureOneUnlit;  // Render the first channel unlit (max bright)
var(MultiTexture) bool bMultiTextureTwoUnlit;  // Render the second channel unlit (max bright)
var(MultiTexture) byte MultiTextureTwoFatness;  // The fatness of the second channel mesh
var CTVE_Commander AnimCommander;  // An animation commander who's currently controlling this actor
var actor MoveCommander;  // A move commander who's currently controlling this actor
var ActorListEntry ActorList[10];  // list of actors near me
var EnemyListEntry EnemyList[10];  // list of my enemies, those whom I am in combat with

//-----------------------------------------------------------------------------
// Camera

enum ECameraType
{
	CAM_None,
	CAM_Point,
	CAM_First,
	CAM_Third,
	CAM_Rail
};

//-----------------------------------------------------------------------------
// natives.

// Execute a console command in the context of the current level and game engine.
native function string ConsoleCommand( string Command );

//-----------------------------------------------------------------------------
//The Collective - our additions to the Actor class (functions).
//-----------------------------------------------------------------------------

//---------------------------------------
// Main functions.
//---------------------------------------

// new events

// ctv events

event bool CanIShutYouDown() { return true; }
event Bump2( Actor Other, Vector HitLocation, Vector HitNormal );
event C3DPreRender();

// ctv addition: bool UnderWaterSounds()
event bool UnderWaterSounds()	// do we hear sounds as though underwater - player returns true when camera is underwater
{
	if( Region.Zone.bWaterZone )
		return true;
	return false;
}

// end ctv events

event bool ChangePhysics( EPhysics NewPhysics );
event ProxyTick( actor A, float DeltaTime );
event ProxyAnimEnd( actor A );
event ProxyC3DAnimEnd( actor A, name AnimGroup );

native (600) final function bool ResizeActor( float NewRadius, float NewHeight, optional bool bAlignToFloor, optional bool bAdjustToFit, optional bool bAdjustToTop );
native (601) final function bool PointCheck( vector Pos, optional vector Extents );
native (602) final function GetRegion( vector Pos, out PointRegion Region );
native (603) final function GetWaterLine( vector Start, out Vector End );
native (604) final function SetSurfaceTexture( vector Start, vector End, Texture NewTexture, optional bool bReplaceAllWorld, optional int XORPolyFlags );
native (605) final function texture GetSurfaceTexture( vector Start, vector End );
native (606) final function C3DGetBoundingBox( out vector Min, vector Max );

native (835) final function PerformPhysics( float DeltaTime );			// ctv
native (902) final function ScriptTick( float DeltaTime ); //  perform the actor tick - used by hud to update animations

native(408) final function C3DActorInit();

native(413) final function bool C3DUsesC3DMesh();
native(495) final function bool C3DIsBoned();
native(496) final function bool C3DDoesBoneExist( name BoneName );

native (453) final function float Power(float X, float Y);  // a way for us to call std math pow(X, Y) function from script
native (454) final function rotator InterpolateRotation( rotator A, rotator B, float Alpha );
native (460) final function float CheckFOV( vector Pos, rotator Rot, actor Target, float Radius, float CosFOV, out vector BestHitLocation, optional bool bCheckExtents, optional bool bCalcVisible, optional float LocationZAdjust, optional float HeightAdjust );

native (834) final function bool IsKeyDown( int Key );

native (836) final function UpdateMultiSkins();

native (838) final function MakeGhost( bool bGhost ); // Turn into a ghost and vice versa (make into a ghost if bGhost is true)

native (839) final function float GetAnimDuration( name SequenceName ); // Return the duration of an animation in seconds

native (850) final function UpdateBeamSections( float DeltaTime );

native (906) final function string GetMapTitle();
native (851) final function int StartDialog( String Type, optional name FilterTag, optional name ListenerTag, optional name SpeakerTag, optional string LineID );
native (852) final function bool GetDialogueCameraData( out vector Pos, out rotator Rot, out float FOV, out float Dist );
native (950) final function bool TestCondition( String Condition );
native (853) final function int FindBestDialogLine( out int Index, String Type, optional name FilterTag, optional name ListenerTag, optional name SpeakerTag, optional string LineID );
native (854) final function bool IsDialogThreadPlaying( int Thread );
native (855) final function bool FastForward( bool TurnOn );
native (856) final function bool IsDialogLineSpecial( int Index );
native (857) final function actor SpawnUsingString
(
	string			  ClassName,
	optional actor	  SpawnOwner,
	optional name     SpawnTag,
	optional vector   SpawnLocation,
	optional rotator  SpawnRotation,
	optional actor    SpawnTemplate
);
// Returns bit-packed information about the current renderer and detail state. 1 - software mode, 2 - ProjectedShadows, 4 - Decals.
// NOTE: Shadows and decals cannot exist in software mode, so this will always return 0 if in software mode
native (858) final function int GetRendererFlags();

//---------------------------------------
// Animation group functions.
//---------------------------------------

native(426) final function C3DPlayAnim( name AnimGroup,
										name Sequence,
										bool Boned,
										optional float Rate,
										optional float TweenTime,
										optional name InheritBone,
										optional bool ClearYaw,
										optional bool ClearPitch,
										optional bool ClearRoll );

native(427) final function C3DLoopAnim( name AnimGroup,
										name Sequence,
										bool Boned,
										optional float Rate,
										optional float TweenTime,
										optional float MinRate,
										optional name InheritBone,
										optional bool ClearYaw,
										optional bool ClearPitch,
										optional bool ClearRoll );

native(428) final function C3DTweenAnim(	name AnimGroup,
											name Sequence,
											bool Boned,
											float Time,
											optional name InheritBone,
											optional bool ClearYaw,
											optional bool ClearPitch,
											optional bool ClearRoll );

native(429) final function bool C3DIsAnimating( name AnimGroup );
native(430) final latent function C3DFinishAnim( name AnimGroup );
native(461) final function C3DTweenOutAnim( name AnimGroup, float Time );
event C3DAnimEnd( name AnimGroup );

// NOTE: Intentionally didn't implement these two because I though they
// were less important. Might need implementing in future.
//native(293) final function name GetAnimGroup( name Sequence );
//native(263) final function bool HasAnim( name Sequence );

native(462) final function name C3DGetAnimName( int AnimIndex );
native(463) final function name C3DGetAnimSource( int AnimIndex );
native(479) final function name C3DGetAnimSourceFromName( name Sequence );
native(477) final function C3DInitAltMeshes( Mesh Ptr );

// Skin animation functions
native(444) final function name C3DPlaySkinAnim();
native(445) final function C3DSetSkinAnim( name Tag, name Sequence, float FrameTime, float Weight );
native(448) final function C3DTweenSkinAnim( name Tag, name Sequence, float FrameTime, float Weight, float TweenTime );
native(449) final function C3DTweenSkinAnimDelay( name Tag, name Sequence, float FrameTime, float Weight, float TweenTime );
native(447) final function C3DClearSkinAnim( name Tag );

// Speech driven animation functions
event C3DSpeechEvent( int MouthShape, float Weight );

native(451) final function C3DSetFullBodyAnimType( int AnimType );	// 0 - auto detemine
																	// 1 - mesh
																	// 2 - skeleton
//---------------------------------------
// IK functions.
//---------------------------------------
// Actor target based
native(409) final function C3DSetIkTargetPosition(	name IkChain,
													actor Target,
													vector Offset,
													float BlendFactor );

native(421) final function C3DSetIkTargetOrientation(	name IkChain,
														actor Target,
														rotator RelRotation,
														float BlendFactor );

// Absolute world position/orientation based
native(440) final function C3DSetIkTargetPositionAbs(	name IkChain,
														vector Location,
														float BlendFactor );

native(441) final function C3DSetIkTargetOrientationAbs(	name IkChain,
															rotator Rotation,
															float BlendFactor );

native(411) final function C3DClearIkTarget(	name IkChain );


native(452) final function C3DApplyIKOnBasePose(	name IkChain, int Val );	// 0 - No
																				// 1 - Yes

//---------------------------------------
// Attachment points.
//---------------------------------------

native(432) final function C3DAttach( actor Obj, optional name ObjPt, optional name ThisPt );
native(433) final function C3DDetach( actor Obj );

native(442) final function C3DGetAttachPtCoords(	name	AttachPtName,
												out	vector	Pos,
												out	rotator	Orientation	);

native(455) final function C3DGetAttachPtOffset( name AttachPtName,
												 out vector Location,
												 out Rotator Rotation );

native(478) final function C3DGetAttachPtCoordsPrecomputed(	name		EntryName,
															out	vector	Pos,
															out	rotator	Orientation	);

//---------------------------------------
// Bone collision detection.
//---------------------------------------

// Do a bone level collision test on a specific actor.
// Tests to see if the line segment defined by TraceStart and
// TraceEnd intersects the actor.
// Returns true or false.
native(412) final function bool C3DBonedTrace(	actor		Target,
												out vector	HitLocation,
												vector		TraceStart,
												vector		TraceEnd );


native(414) final function C3DDrawHelpObjects( canvas Canvas,	texture Tex1,
																texture Tex2,
																texture Tex3,
																texture Tex4,
																texture Tex5,
																texture Tex6,
																texture Tex7 );
//---------------------------------------
// Misc functions.
//---------------------------------------

// Get position and rotation of joint in local character space
native(450) final function C3DGetJointLocalPos(	name Bone,
												out vector Location,
												out rotator Rotation );

// Get position and rotation of joint in unreal world space
native(422) final function C3DGetJointWorldPos(	name Bone,
												out vector Location,
												out rotator Rotation );

// Get position and rotation of joint in local character space as if the
// base pose corresponded to a rotation of (0, 0, 0). i.e. the rotation
// is relative to the aligned character coordinate system.
native(457) final function C3DGetJointLocalPosRel(	name Bone,
												out vector Location,
												out rotator Rotation );

// Get position and rotation of joint in unreal world space as if the
// base pose corresponded to a rotation of (0, 0, 0). i.e. the rotation
// is relative to the aligned character coordinate system.
native(458) final function C3DGetJointWorldPosRel(	name Bone,
												out vector Location,
												out rotator Rotation );

native(443) final function C3DApplyRotation(	name Bone,
												name Axis,
												float Angle );

// Applies a rotation to a bone in unreal character space. i.e. no matter
// what the orientation of the bone, a rotator of ( 0, 16384, 0 ) - 90 degrees yaw
// will always occur about the vertical axis.
native(456) final function C3DApplyWorldRotation(	name Bone,
													rotator Rotation );

// Removes any rotation for a particular bone about the character aligned
// axis away from the base pose.
native(459) final function C3DRemoveRotation(	name Bone,
												bool bYawAxis,
												bool bPitchAxis,
												bool bRollAxis );

// Updates the AnimGroupState[0] animation variables based on the Actor variables
// and determine skeleton state for a boned animation.
native(490) final function C3DUpdateAnimationState(	actor TheActor );


// Copies across the state of any entries in the animgroupstate list that
// are playing skin anims.
native(491) final function C3DCopySkinAnimState( actor OtherActor );


// This is purely a DEBUG TEST function which has SEVERE overheads.
// Do not call in regular script code.
// When called for the first time this loads in all the packages 
// in the ini package list, and searches through the object list
// for all the classes which are derived from Actor and use a UMesh
// which contains C3DMesh info. It then compiles a static list of this
// info. Then as the function is called repeatedly it returns the data in 
// this list. NOTE however that the pointer to the actor that is passed
// back is not a real actor but just a data buffer which contains the default
// variables for this class of actor.
native(492) final function C3DGetNextClassProps(	out Actor Act,
													out name ClassNAme,
													int Flags );

native(493) final function C3DGetNumAnims( out int Res );
native(494) final function C3DGetNumAttachPts( out int Res );
native(497) final function C3DThumbDebug( int Action );

//-----------------------------------------------------------------------------
// Network replication.

replication
{
	// Relationships.
	unreliable if( Role==ROLE_Authority )
		Owner, Role, RemoteRole;
	// OldUnreal: as of v469c, bNetOwner and Inventory also replicate if bNetViewingOwner==true
	unreliable if( bNetOwner && Role==ROLE_Authority )
		bNetOwner, Inventory;
	unreliable if( bReplicateInstigator && (RemoteRole>=ROLE_SimulatedProxy) && (Role==ROLE_Authority) )
		Instigator;

	// Ambient sound.
	unreliable if( (Role==ROLE_Authority) && (!bNetOwner || !bClientAnim) )
		AmbientSound;
	unreliable if( AmbientSound!=None && Role==ROLE_Authority  && (!bNetOwner || !bClientAnim) )
		SoundRadius, SoundVolume, SoundPitch;
	unreliable if( bDemoRecording )
		DemoPlaySound;

	// Collision.
	unreliable if( Role==ROLE_Authority )
		bCollideActors, bCollideWorld;
	unreliable if( (bCollideActors || bCollideWorld) && Role==ROLE_Authority )
		bBlockActors, bBlockPlayers, CollisionRadius, CollisionHeight;

	// Location.
	unreliable if( !bCarriedItem && (bNetInitial || bSimulatedPawn || RemoteRole<ROLE_SimulatedProxy) && Role==ROLE_Authority )
		Location;
	unreliable if( !bCarriedItem && (DrawType==DT_Mesh || DrawType==DT_Brush) && (bNetInitial || bSimulatedPawn || RemoteRole<ROLE_SimulatedProxy) && Role==ROLE_Authority )
		Rotation;
	unreliable if( RemoteRole==ROLE_SimulatedProxy )
		Base;

	// Velocity.
	unreliable if( bSimFall || ((RemoteRole==ROLE_SimulatedProxy && (bNetInitial || bSimulatedPawn)) || bIsMover) )
		Velocity;

	// Physics.
	unreliable if( bSimFall || (RemoteRole==ROLE_SimulatedProxy && bNetInitial && !bSimulatedPawn) )
		Physics, Acceleration, bBounce;
	unreliable if( RemoteRole==ROLE_SimulatedProxy && Physics==PHYS_Rotating && bNetInitial )
		bFixedRotationDir, bRotateToDesired, RotationRate, DesiredRotation;

	// Animation.
	unreliable if( DrawType==DT_Mesh && ((RemoteRole<=ROLE_SimulatedProxy && (!bNetOwner || !bClientAnim)) || bDemoRecording) )
		AnimSequence, SimAnim, AnimMinRate, bAnimNotify;

	// Rendering.
	unreliable if( Role==ROLE_Authority )
		bHidden, bOnlyOwnerSee;
	unreliable if( Role==ROLE_Authority )
		Texture, DrawScale, PrePivot, DrawType, AmbientGlow, Fatness, ScaleGlow, bUnlit, Style;
	unreliable if( DrawType==DT_Sprite && !bHidden && (!bOnlyOwnerSee || bNetOwner) && Role==ROLE_Authority)
		Sprite;
	unreliable if( DrawType==DT_Mesh && Role==ROLE_Authority )
		Mesh, bMeshEnviroMap, Skin, MultiSkins;
	unreliable if( DrawType==DT_Brush && Role==ROLE_Authority )
		Brush;

	// Lighting.
	unreliable if( Role==ROLE_Authority )
		LightType;
	unreliable if( LightType!=LT_None && Role==ROLE_Authority )
		LightEffect, LightBrightness, LightHue, LightSaturation,
		LightRadius, LightPeriod, LightPhase,
		VolumeBrightness, VolumeRadius,
		bSpecialLit;

	// Messages
	reliable if( Role<ROLE_Authority )
		BroadcastMessage, BroadcastLocalizedMessage;
}

//=============================================================================
// Actor error handling.

// Handle an error and kill this one actor.
native(233) final function Error( coerce string S );

//=============================================================================
// General functions.

// Latent functions.
native(256) final latent function Sleep( float Seconds );

// Collision.
native(262) final function SetCollision( optional bool NewColActors, optional bool NewBlockActors, optional bool NewBlockPlayers );
native(283) final function bool SetCollisionSize( float NewRadius, float NewHeight );

// Movement.
native(266) final function bool Move( vector Delta );
native(267) final function bool SetLocation( vector NewLocation );
native(299) final function bool SetRotation( rotator NewRotation );
native(3969) final function bool MoveSmooth( vector Delta );
native(3971) final function AutonomousPhysics(float DeltaSeconds);

// Relations.
native(298) final function SetBase( actor NewBase );
native(272) final function SetOwner( actor NewOwner );

//=============================================================================
// Animation.

// Animation functions.
native(259) final function PlayAnim( name Sequence, optional float Rate, optional float TweenTime );
native(260) final function LoopAnim( name Sequence, optional float Rate, optional float TweenTime, optional float MinRate );
native(294) final function TweenAnim( name Sequence, float Time );
native(282) final function bool IsAnimating();
native(293) final function name GetAnimGroup( name Sequence );
native(261) final latent function FinishAnim();
native(263) final function bool HasAnim( name Sequence );

// Animation notifications.
event AnimEnd();

//=========================================================================
// Physics.

// Physics control.
native(301) final latent function FinishInterpolation();
native(3970) final function SetPhysics( EPhysics newPhysics );

//=============================================================================
// Engine notification functions.

//
// Major notifications.
//
event Spawned();
event Destroyed();
event Expired();
event GainedChild( Actor Other );
event LostChild( Actor Other );
event Tick( float DeltaTime );

//
// Triggers.
//
event Trigger( Actor Other, Pawn EventInstigator );
event UnTrigger( Actor Other, Pawn EventInstigator );
event BeginEvent();
event EndEvent();

//
// Physics & world interaction.
//
event Timer();
event HitWall( vector HitNormal, actor HitWall );
event Falling();
event Landed( vector HitNormal );
event ZoneChange( ZoneInfo NewZone );
event Touch( Actor Other );
event PostTouch( Actor Other ); // called for PendingTouch actor after physics completes
event UnTouch( Actor Other );
event Bump( Actor Other );
event BaseChange();
event Attach( Actor Other );
event Detach( Actor Other );
event KillCredit( Actor Other );
event Actor SpecialHandling(Pawn Other);
event bool EncroachingOn( actor Other );
event EncroachedBy( actor Other );
event InterpolateEnd( actor Other );
event EndedRotation();

event FellOutOfWorld()
{
	SetPhysics(PHYS_None);
	Destroy();
}	

//
// Damage and kills.
//
//<NOTE> MIA - Old function declaration
//event KilledBy( pawn EventInstigator );
event KilledBy( Actor EventInstigator );
//<NOTE> MIA - old function declaration
//event TakeDamage( int Damage, Pawn EventInstigator, vector HitLocation, vector Momentum, name DamageType);
event TakeDamage( int Damage, Actor EventInstigator, vector HitLocation, vector Momentum, name DamageType);

//
// Trace a line and see what it collides with first.
// Takes this actor's collision properties into account.
// Returns first hit actor, Level if hit level, or None if hit nothing.
//
native(277) final function Actor Trace
(
	out vector      HitLocation,
	out vector      HitNormal,
	vector          TraceEnd,
	optional vector TraceStart,
	optional bool   bTraceActors,
	optional vector Extent
);

//
// Spawn an actor. Returns an actor of the specified class, not
// of class Actor (this is hardcoded in the compiler). Returns None
// if the actor could not be spawned (either the actor wouldn't fit in
// the specified location, or the actor list is full).
// Defaults to spawning at the spawner's location.
//
native(278) final function actor Spawn
(
	class<actor>      SpawnClass,
	optional actor	  SpawnOwner,
	optional name     SpawnTag,
	optional vector   SpawnLocation,
	optional rotator  SpawnRotation,
	optional actor    SpawnTemplate
);

//
// Destroy this actor. Returns true if destroyed, false if indestructable.
// Destruction is latent. It occurs at the end of the tick.
//
native(279) final function bool Destroy();

//=============================================================================
// Timing.

// Causes Timer() events every NewTimerRate seconds.
native(280) final function SetTimer( float NewTimerRate, bool bLoop );

//=============================================================================
// Sound functions.

// Play a dummy sound effect - this is a sound that doesn't make any real noise, but notifies other pawns that a dummy sound happened
native(265) final event PlayDummySound
(
	float		Volume,
	float		Radius
);

// Play a sound effect.
native(264) final event PlaySound
(
	sound				Sound,
	optional ESoundSlot Slot,
	optional float		Volume,
	optional bool		bNoOverride,
	optional float		Radius,
	optional float		Pitch,
	optional bool       bNoHearNoise
);

// play a sound effect, but don't propagate to a remote owner
// (he is playing the sound clientside
native simulated final function PlayOwnedSound
(
	sound				Sound,
	optional ESoundSlot Slot,
	optional float		Volume,
	optional bool		bNoOverride,
	optional float		Radius,
	optional float		Pitch
);

native simulated event DemoPlaySound
(
	sound				Sound,
	optional ESoundSlot Slot,
	optional float		Volume,
	optional bool		bNoOverride,
	optional float		Radius,
	optional float		Pitch
);

// Get a sound duration.
native final function float GetSoundDuration( sound Sound );

//=============================================================================
// AI functions.

//
// Inform other creatures that you've made a noise
// they might hear (they are sent a HearNoise message)
// Senders of MakeNoise should have an instigator if they are not pawns.
//
native(512) final function MakeNoise( float Loudness );

//
// PlayerCanSeeMe returns true if some player has a line of sight to
// actor's location.
//
native(532) final function bool PlayerCanSeeMe();

//=============================================================================
// Regular engine functions.

// Teleportation.
event bool PreTeleport( Teleporter InTeleporter );
event PostTeleport( Teleporter OutTeleporter );

// Level state.
event BeginPlay();

//========================================================================
// Disk access.

// Find files.
native(539) final function string GetMapName( string NameEnding, string MapName, int Dir );
native(545) final function GetNextSkin( string Prefix, string CurrentSkin, int Dir, out string SkinName, out string SkinDesc );
native(547) final function string GetURLMap();
native final function string GetNextInt( string ClassName, int Num );
native final function GetNextIntDesc( string ClassName, int Num, out string Entry, out string Description );

//=============================================================================
// Iterator functions.

// Iterator functions for dealing with sets of actors.
native(304) final iterator function AllActors     ( class<actor> BaseClass, out actor Actor, optional name MatchTag );
native(305) final iterator function ChildActors   ( class<actor> BaseClass, out actor Actor );
native(306) final iterator function BasedActors   ( class<actor> BaseClass, out actor Actor );
native(307) final iterator function TouchingActors( class<actor> BaseClass, out actor Actor );
native(309) final iterator function TraceActors   ( class<actor> BaseClass, out actor Actor, out vector HitLoc, out vector HitNorm, vector End, optional vector Start, optional vector Extent );
native(310) final iterator function RadiusActors  ( class<actor> BaseClass, out actor Actor, float Radius, optional vector Loc );
native(311) final iterator function VisibleActors ( class<actor> BaseClass, out actor Actor, optional float Radius, optional vector Loc );
native(312) final iterator function VisibleCollidingActors ( class<actor> BaseClass, out actor Actor, optional float Radius, optional vector Loc, optional bool bIgnoreHidden, optional bool bAddOtherRadius );

//=============================================================================
// Networking.

native(1718) final function bool AddToPackageMap( optional string PackageName );
native(1719) final function bool IsInPackageMap( optional string PackageName, optional bool bServerPackagesOnly );


native(350) final iterator function ListActors   ( class<actor> BaseClass, out actor Actor, out ActorListEntry ListEntry, actor inActor);
native(351) final iterator function EnemyActors  ( class<actor> BaseClass, out actor Actor, out EnemyListEntry ListEntry, actor inActor);

native(352) final iterator function GhostActors  ( class<actor> BaseClass, out actor Actor, optional name MatchTag, optional bool bDontUnghostAutomatically );

native(353) final iterator function AllPawns				( class<actor> BaseClass, out actor Actor, optional name MatchTag );
native(354) final iterator function RadiusPawns				( class<actor> BaseClass, out actor Actor, float Radius, optional vector Loc );
native(355) final iterator function AllPathNodes			( class<actor> BaseClass, out actor Actor, optional name MatchTag );
native(356) final iterator function RadiusPathNodes			( class<actor> BaseClass, out actor Actor, float Radius, optional vector Loc );
native(357) final iterator function RadiusVisiblePathNodes	( class<actor> BaseClass, out actor Actor, float Radius, optional vector Loc );
native(358) final iterator function TricorderActors			( out actor Actor, float Radius, optional vector Loc );

//=================================================

//=============================================================================
// Scripted Actor functions.

// draw on canvas before flash and fog are applied (used for drawing weapons)
event RenderOverlays( canvas Canvas );

//
// Called immediately before gameplay begins.
//
event PreBeginPlay()
{
	// Handle autodestruction if desired.
	if( !bGameRelevant && (Level.NetMode != NM_Client) && !Level.Game.IsRelevant(Self) )
		Destroy();

	// The Collective
	// Initialise any relevant variables before play begins.
	LastRenderTime = Level.TimeSeconds-4.0; // Awake for at least one second before shutting down

	C3DActorInit();
}

//
// Broadcast a message to all players.
//
event BroadcastMessage( coerce string Msg, optional bool bBeep, optional name Type )
{
	local Pawn P;

	// GARY - Added this because so many people have left broadcast messages active!!
	if ( !Level.Player.bCheatConsole )
		return;

	if (Type == '')
		Type = 'Event';

	if ( Level.Game.AllowsBroadcast(self, Len(Msg)) )
		for( P=Level.PawnList; P!=None; P=P.nextPawn )
			if( P.bIsPlayer || P.IsA('DemoRecSpectator') )
				P.ClientMessage( Msg, Type, bBeep );
}

//
// Broadcast a localized message to all players.
// Most message deal with 0 to 2 related PRIs.
// The LocalMessage class defines how the PRI's and optional actor are used.
//
event BroadcastLocalizedMessage( class<LocalMessage> Message, optional int Switch, optional PlayerReplicationInfo RelatedPRI_1, optional PlayerReplicationInfo RelatedPRI_2, optional Object OptionalObject )
{
	local Pawn P;

	for ( P=Level.PawnList; P != None; P=P.nextPawn )
		if ( P.bIsPlayer || P.IsA('DemoRecSpectator') )
			P.ReceiveLocalizedMessage( Message, Switch, RelatedPRI_1, RelatedPRI_2, OptionalObject );
}

//
// Called immediately after gameplay begins.
//
event PostBeginPlay();

//
// Called after PostBeginPlay.
//
simulated event SetInitialState()
{
	if( InitialState!='' )
		GotoState( InitialState );
	else
		GotoState( 'Auto' );
}

//
// Hurt actors within the radius.
//
final function HurtRadius( float DamageAmount, float DamageRadius, name DamageName, float Momentum, vector HitLocation )
{
	local actor Victims;
	local float damageScale, dist;
	local vector dir;
	
	if( bHurtEntry )
		return;

	bHurtEntry = true;
	foreach VisibleCollidingActors( class 'Actor', Victims, DamageRadius, HitLocation, , true)
	{
		if( Victims != self )
		{
			dir = Victims.Location - HitLocation;
			dist = FMax(1,VSize(dir));
			dir = dir/dist;
			damageScale = 1 - FMax(0,(dist - Victims.CollisionRadius)/DamageRadius);
			Victims.TakeDamage
			(
				damageScale * DamageAmount,
				Instigator,
				Victims.Location - 0.5 * (Victims.CollisionHeight + Victims.CollisionRadius) * dir,
				(damageScale * Momentum * dir),
				DamageName
			);
		}
	}
	bHurtEntry = false;
}

//
// Called when carried onto a new level, before AcceptInventory.
//
event TravelPreAccept();

//
// Called when carried into a new level, after AcceptInventory.
//
event TravelPostAccept();

//
// Called when a scripted texture needs rendering
//
event RenderTexture(ScriptedTexture Tex);

//
// Called by PlayerPawn when this actor becomes its ViewTarget.
//
function BecomeViewTarget();

//
// Returns the string representation of the name of an object without the package
// prefixes.
//
function String GetItemName( string FullName )
{
	local int pos;

	pos = InStr(FullName, ".");
	While ( pos != -1 )
	{
		FullName = Right(FullName, Len(FullName) - pos - 1);
		pos = InStr(FullName, ".");
	}

	return FullName;
}

//
// Returns the human readable string representation of an object.
//

function String GetHumanName()
{
	return GetItemName(string(class));
}

//
// Set the display properties of an actor.  By setting them through this function, it allows
// the actor to modify other components (such as a Pawn's weapon) or to adjust the result
// based on other factors (such as a Pawn's other inventory wanting to affect the result)
function SetDisplayProperties(ERenderStyle NewStyle, texture NewTexture, bool bLighting, bool bEnviroMap )
{
	Style = NewStyle;
	texture = NewTexture;
	bUnlit = bLighting;
	bMeshEnviromap = bEnviromap;
}

function SetDefaultDisplayProperties()
{
	Style = Default.Style;
	texture = Default.Texture;
	bUnlit = Default.bUnlit;
	bMeshEnviromap = Default.bMeshEnviromap;
}

// Spawn a shadow that exists below actor
final function SpawnFloorShadow()
{
	local vector Offset;
	if ( (FloorShadow == None) && (FloorShadowActor != class'Actor') )
	{
		Offset.Z = -CollisionHeight;
		FloorShadow = Spawn( FloorShadowActor, self,, Location + Offset, rotator(vect(0,0,1)) );		
	}
}

// Generate a new multimesh element
final function CTVE_MultiMesh NewMultiMesh()
{
	if( bDeleteMe )
		return None;

	if ( MultiMesh == None )
		MultiMesh = new(self) class'CTVE_MultiMesh';

	return MultiMesh.New();
}

// Generate a new multimesh element
final function CreateMultiMeshBase()
{
	if( bDeleteMe )
		return;

	if ( MultiMesh == None )
		MultiMesh = new(self) class'CTVE_MultiMesh';
}

event PlaySpeech( Sound theSound, optional float volume, optional bool bForceNoReverb, optional bool bForceNoHighPass )
{
	if( volume == 0.0 )
		volume = 1.0;

	if ( IsA('DS9_Hud_Mesh_Actor') && !bForceNoHighPass )
	{
		HighPass = 600.0f;
		Volume *= 1.3;
	}
	else if ( bForceNoReverb )
		HighPass = 20;
	else
		HighPass = 0;

	PlaySound( theSound, SLOT_Talk, volume, false, 1100.0 );
	HighPass = 0;
}

function DisableShutdownForSomeTime( float Time )
{
	local float PreferredLastRenderTime;

	PreferredLastRenderTime = Level.TimeSeconds - 5 + Time;
	if ( PreferredLastRenderTime > LastRenderTime )
		LastRenderTime = PreferredLastRenderTime;
}

function SpawnDecal( vector Loc, rotator Rot, texture Tex, float Scale, optional vector Dir )
{
	local Decal D;

	D = Spawn(class'Decal',,, Loc, Rot );
	if ( D != None )
	{
		D.Texture = Tex;
		D.DrawScale = Scale;
		D.AttachToSurface( Dir );
	}
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		InFieldOfView
//	Purpose:		To determine if an object is within the pawns field of view
//	Parameters:		Actor, the item that is to be checked on, whether or not in FOV
//					Actor, the item which is viewing, ie-> from this persons view
//					float, the sight radius of the actor
//					float, the cosine of the angle of the FOV of the Viewer
//					float, the cosine of the angle of the FOV without the Peripheral vision
//					optional, byte(bit flag), the conditions on the check,
//					  bits:	
//						0 - check middle of collision cylinder, head height
//						1 - check middle of collision cylinder, midsection height
//						2 - check middle of collision cylinder, feet height
//						3 - check extents of collision cylinder, head height( ie-> top right, top left )
//						4 - check extents of collision cylinder, midsection height( ie-> mid right, mid left )
//						5 - check extents of collision cylinder, feet height( ie-> bottom right, bottom left )
//						6 - perform visibility threshold test
//					
//	Return Val:		float, true if in FOV, false in not within FOV
//						   if VisibilityThreshold was asked for, value returned is in the range 0..1
//								0.125 for each corner of the collision cylinder that is within view
//								how far within viewing angle object is (makes up 0.25 of the value)
//								distance/sightradius is the remaining modifier (up to 0.25 of the value)
//	Date:			7/20/99
//	Version:		3.0
//	Note:			This function should be moved to the CPP side of things, when time permits
////////////////////////////////////////////////////////////////////////////////////
final function float InFieldOfView( Actor Other, Actor Viewer, float SightRadius, float tCosFOV, optional float tPeripCosFOV, optional byte flag)
{
	local float result, distance;
	local vector t1, t2;
	local actor HitActor;
	local vector HitLocation, HitNormal;
	local vector right, left;
	local float totalrange, perip, visThresh;

//	log("AI : InFieldOfView - "$Self);

	if ( Other == None || Viewer == None || SightRadius <= 0 )
	{
//		log("InFieldOfView - Bad Parameters");
		return(0);
	}

	if ( flag > 64 || flag < 1 )
		flag = 0;	// default to let the function "think"

	visThresh = 0;	// reset the visThresh

	// calculate the distance
	t1 = Other.Location - Viewer.Location;
	distance = t1.x*t1.x + t1.y*t1.y + t1.z*t1.z;

	// is it within the sight radius?
	if ( distance < (SightRadius*SightRadius) )
	{
		if ( (flag & 64) != 0 )
		{
			visThresh = (VSize(Other.Location - Viewer.Location)/SightRadius) * 0.25;
//			log("InFieldOfView - within sight radius : visThresh="$visThresh);
		}

		HitActor = None;

		t1 = Vector(Viewer.Rotation);
		t2 = Normal(Other.Location - Viewer.Location);

		result = t1 dot t2;

		t1 = Viewer.Location;
		t1.Z += 0.95*Viewer.CollisionHeight;

		if ( result > tCosFOV )
		{
			//the object is within the FOV, no need to wrap this with an if, faster just to set it, whether used or not
			visThresh += 0.125;
//GARY			log("InFieldOfView - within FOV : visThresh="$visThresh);

			t1 = Viewer.Location;
			t1.Z += 0.95 * Viewer.CollisionHeight;

			// it is in the range and in FOV, but is there geom in the way
			if ( (flag & 1) != 0 )
			{
				t2 = Other.Location;
				t2.Z += 0.95*Other.CollisionHeight;
				HitActor = Trace(HitLocation, HitNormal, t2, t1);
				if ( HitActor == Other )
					return(1);
			}

			// user specified flags
			if ( ((flag & 2) != 0) || ((Other.CollisionHeight>20) && (flag==0)) )
			{
				t2 = Other.Location;
				HitActor = Trace(HitLocation, HitNormal, t2, t1);
				if ( HitActor == Other )
					return(1);
			}

			if ( ((flag & 4) != 0) || ((Other.CollisionHeight>10) && (flag==0)) )
			{
				t2 = Other.Location;
				t2.Z -= 0.95*Other.CollisionHeight;
				HitActor = Trace(HitLocation, HitNormal, t2, t1);
				if ( HitActor == Other )
					return(1);
			}

			//////////////////////////////////////////////////////////////////////////////////////////
			// the normal( middle of Collision Cylinder ) checks failed
			if ( flag < 8 && flag > 0 )
				return(0);

			if ( (flag & 8) != 0 )
			{
				t2 = Other.Location - Viewer.Location; // the vector from viewer to other(viewee)
				t2.Z += 0.95 * Other.CollisionHeight;

				// create a T, where the cross of the T is the center of the viewee
				// the base of the T is the vector from the viewer to the viewee
				// and Top of the T stretches across the collision cylinder
				right = vect(0,0,1) cross t2;
				right = Normal(right);
				right *= Other.CollisionRadius;
				left = right * -1;

				HitActor = Trace(HitLocation, HitNormal, left+Other.Location, t1);
				if ( HitActor == Other )
				{
					if ( (flag & 64) != 0 )
					{
//						log("InFieldOfView() - Top Left hit : visThresh="$visThresh);
						visThresh += 0.125;
					}
					else
						return(1);
				}

				HitActor = Trace(HitLocation, HitNormal, right+Other.Location, t1);
				if ( HitActor == Other )
				{
					if ( (flag & 64) != 0 )
					{
//						log("InFieldOfView() - Top right hit : visThresh="$visThresh);
						visThresh += 0.125;
					}
					else
						return(1);
				}
			}

			if ( ((flag & 16) != 0) || ((Other.CollisionHeight > 20) && (flag == 0)) )
			{
				t2 = Other.Location - Viewer.Location; // the vector from viewer to other(viewee)

				// create a T, where the cross of the T is the center of the viewee
				// the base of the T is the vector from the viewer to the viewee
				// and Top of the T stretches across the collision cylinder
				right = vect(0,0,1) cross t2;
				right = Normal(right);
				right *= Other.CollisionRadius;
				left = right * -1;

				HitActor = Trace(HitLocation, HitNormal, left+Other.Location, t1);
				if ( HitActor == Other )
					return(1);

				HitActor = Trace(HitLocation, HitNormal, right+Other.Location, t1);
				if ( HitActor == Other )
					return(1);
			}	
				
			if ( ((flag & 32) != 0) || ((Other.CollisionHeight>10) && (flag==0)) || ((flag & 64) != 0) )
			{
				t2 = Other.Location - Viewer.Location; // the vector from viewer to other(viewee)
				t2.Z -= 0.95*Other.CollisionHeight;

				// create a T, where the cross of the T is the center of the viewee
				// the base of the T is the vector from the viewer to the viewee
				// and Top of the T stretches across the collision cylinder
				right = vect(0,0,1) cross t2;
				right = Normal(right);
				right *= Other.CollisionRadius;
				left = right * -1;

				HitActor = Trace(HitLocation, HitNormal, left+Other.Location, t1);
				if ( HitActor == Other )
				{
					if ( (flag&64) != 0)
					{
						visThresh += 0.125;
//						log("InFieldOfView() - bottom left hit : visThresh="$visThresh);
					}
					else
						return(1);
				}

				HitActor = Trace(HitLocation, HitNormal, right+Other.Location, t1);
				if ( HitActor == Other )
				{
					if ( (flag&64) != 0)
					{
//						log("InFieldOfView() - bottom right hit : visThresh="$visThresh);
						visThresh += 0.125;
					}
					else
						return(1);
				}
			}	


			if ( (flag & 64) != 0 && (tPeripCosFOV != 0) )
			{
				// pawn is in total sight FOV, now check how much it's in the FOV
				if ( result > tPeripCosFOV)
				{
					// pawn is clearly within view
//					log("InFieldOfView() - within main view area, not in perip : visThresh"$visThresh);
					visThresh += 0.125;
				}
			}

			if ( (flag & 64) != 0 )
				return( visThresh );
			else
				// all vision checks failed
				return(0);
		}
		else
			return(0);
	}
	else
		return(0);

}

/*****************************************************************************
  FUNCTION:     Uncloak
  DESCRIPTION:  this needs to be fixed ( REMOVE IT ) - CTV_AiPawn accessed DS9_CloakFX with an actor pointer
*****************************************************************************/
function Uncloak( )
{
}

/*****************************************************************************
  FUNCTION:     Cloak
  DESCRIPTION:  this needs to be fixed ( REMOVE IT ) - CTV_AiPawn accessed DS9_CloakFX with an actor pointer
*****************************************************************************/
function Cloak( )
{
}

/*****************************************************************************
  FUNCTION:     ElectricJolt
  DESCRIPTION:  return false if we don't do jolting from electricity
  REVISIONS:    00-02-16 Michel  -started-
*****************************************************************************/
function bool ElectricJolt( Vector force, int Damage, Pawn InstigatedBy )
{
	return false;
}

/*****************************************************************************
  FUNCTION:     HudMessage
  DESCRIPTION:  Send a message to the hud, which will be graphically
  REVISIONS:    00-02-02 Michel  -started-
*****************************************************************************/
event HudMessage( String Message )
{
	if( Level.Player.myHud != None )
		Level.Player.myHud.HudMessage( Message );
}

/*****************************************************************************
  FUNCTION:     TricorderFOV
  DESCRIPTION:  What FOV do we display in the tricorder - default 0 means none
*****************************************************************************/
function GetTricorderFOVData( out float theFov, out float theRange )
{
	theFOV = 0;
	theRange = 0;
}

/*****************************************************************************
  FUNCTION:     PlayDialog
  DESCRIPTION:  Hook to the Dialog Engine
*****************************************************************************/
event int PlayDialog( String Type, optional name FilterTag, optional name ListenerTag, optional name SpeakerTag, optional string LineID  )
{
	// pass to engine the Type and this actor class
	return StartDialog( Type, FilterTag, ListenerTag, SpeakerTag, LineID );
}

/*****************************************************************************
  FUNCTION:     PlayDialogAnim
  DESCRIPTION:  Hook to the Dialog Engine to play animations
*****************************************************************************/
event PlayDialogAnim( name Sequence, optional float Rate, optional float TweenTime )
{
	PlayAnim( Sequence, Rate, TweenTime );
}

/*****************************************************************************
  FUNCTION:     GetSpeakerActor
*****************************************************************************/
event actor GetSpeakerActor( name SpeakerTag, optional name DialogueTag, optional bool bForceUseHudMeshActor )
{
	// first do a search for a character within range of the player
	local Actor A, Closest;
	local float Distance, ClosestDistance;

	if( SpeakerTag == 'CPU' && Level.Player.bShowMenu )
		return Level.Player.myHUD; //Camera;

	if ( !bForceUseHudMeshActor )
	if ( SpeakerTag != '' || DialogueTag != '' )
	{
		foreach RadiusActors( class'Actor', A, 1000, Level.Player.Camera.Location )
		{
			if( A.IsA( 'DS9_Hud_Mesh_Actor' ) == false )
			{
				if( A.Speaker_Tag == SpeakerTag )
				{
					Distance = VSize( Level.Player.Camera.Location - A.Location );
					if ( Closest == None || Distance < ClosestDistance )
					{
						Closest = A;
						ClosestDistance = Distance;
					}
				}
				if ( DialogueTag != '' && A.Dialogue_Tag == DialogueTag )
				{
					Closest = A;
					break;
				}
			}
		}
		if ( Closest != None )
			return Closest;
	}

//	log("CLOSEST: " $Closest $" " $SpeakerTag $" " $DialogueTag );

	// we didn't find the speaker so query the hud to give us one
	if( Level.Player.myHud != None && CTVE_Hud( Level.Player.myHud ) != None )
		return CTVE_Hud( Level.Player.myHud ).GetCommunicateActor( SpeakerTag, bForceUseHudMeshActor );

	return None;	
}

//--------------------
function SearchForObjectsToAlert()
//--------------------
{
	local pawn	Next;
	local vector	T1;

	Next = Level.PawnList;

	While ( Next != None )
	{
		if ( Next.IsA('CTVE_Pawn') )
		if ( Next.Health > 0 )
		{
			t1 = Next.Location - Self.Location;
			if ( t1.x*t1.x + t1.y*t1.y + t1.z*t1.z < 2048*2048 ) 
				CTVE_Pawn(Next).AddToHazardList(Self);
		}

		Next = Next.NextPawn;
	}
}

//--------------------
function SearchForObjectsToNotify()
//--------------------
{
	local pawn	Next;
	local vector	T1;

	Next = Level.PawnList;

	While ( Next != None )
	{
		if ( Next.IsA('CTVE_Pawn') )
		if ( Next.Health > 0 )
		{
			t1 = Next.Location - Self.Location;
			if ( t1.x*t1.x + t1.y*t1.y + t1.z*t1.z < 2048*2048 ) 
				CTVE_Pawn(Next).RemoveFromHazardList(Self);
		}

		Next = Next.NextPawn;
	}
}

function bool GetPointGroundInfo( vector in, out vector v, out vector n, optional vector extents )
{
	local actor a;

	a = Trace( v, n, in - Vect( 0,0,150 ), in + Vect( 0,0,50 ), false, extents );

	if( a == None )
		return false;

	return true;
}

function bool GetPointGroundInfo2( vector in, out vector v, out vector n, optional vector extents )
{
	local actor a;

	a = Trace( v, n, in - Vect( 0,0,150 ), in + Vect( 0,0,25 ), false, extents );

	if( a == None )
		return false;

	return true;
}

function int StairCheck( vector seed )
{
	local vector v;
	local vector n;
	local float ab;

	GetPointGroundInfo( seed, v, n );

	if( n.Z < 0.99 ) // failure
		return -100;

	ab = Abs( v.z - seed.z );

	if( ab < 0.1 )
		return 0; // same height

	if( v.z < seed.z && ab < 30 )
		return -1; // found lower step
	
	if( v.z > seed.z && ab < 30 )
		return  1; // found higher step

	return -100; // failure
}

function bool DetectStairs( out vector norm )
{
	local vector seed, n;
	local float scale;
	local int posY, posX, negY, negX;	// set to 1 if we find
	local float pitchScale;
	local int mission;

	pitchScale = 6.0;
	scale = 35;

	mission = GetMissionLevel();

	switch( mission )
	{
		case 3: // jerrado
			scale = 20;
			pitchScale = 3.0; // 45 degree stairs
			break;
	}

	if( GetPointGroundInfo( Location, seed, n ) == false )
	{
		norm = Vect( 0,0,1 );
		return false;
	}

	norm = n;

	if( n.Z < 0.99 )
		return false; // not on stairs

	posX = StairCheck( seed + Vect(1,0,0) * scale );
	negX = StairCheck( seed - Vect(1,0,0) * scale );
	posY = StairCheck( seed + Vect(0,1,0) * scale );
	negY = StairCheck( seed - Vect(0,1,0) * scale );

	if( posX == 1  && negX == -1 ) // steps going up
	{ norm = Normal( NumberVect(-3,0,pitchScale) ); return true; }
	if( posX == -1 && negX ==  1 ) // steps going down
	{ norm = Normal( NumberVect(3,0,pitchScale) );	return true; }
	if( posY == 1  && negY == -1 ) // steps going up
	{ norm = Normal( NumberVect(0,-3,pitchScale) ); return true; }
	if( posY == -1 && negY ==  1 ) // steps going down
	{ norm = Normal( NumberVect(0,3,pitchScale) );	return true; }

	return false;
}

function PositionCorpse()
{
	local vector ground;
	local vector X, Y, Z, v, n;
	local bool bStairs;
	local float offset;
	local vector extents;

	GetAxes( Rotation, X, Y, Z );

	offset = CollisionHeight;

	if( DetectStairs( Z ) )
	{
		bStairs = true;
		offset += 10.0;
	}
	else
	{
		offset -= 15.0;
		extents = Vect( 15,15,15 );
	}

	Y = Z Cross X;
	X = Y Cross Z;

	DesiredRotation = OrthoRotation( X, Y, Z );

	ground = Location;
	if( GetPointGroundInfo2( Location, ground, n, extents ) )
	{
		ground += Z * offset;
		bCollideWorld = false; // have to slide into floor
		SetLocation( ground );
		bCollideWorld = true; // ok, let it go back on or we fall in phys_falling - don't know why
	}

	if( self != Level.Player )
		SetRotation( DesiredRotation );

	SetPhysics( PHYS_None );

	Velocity = Vect(0,0,0);
	Acceleration = Vect(0,0,0);
}

function vector NumberVect( float x, float y, float z )
{
	local vector v;
	v.x = x;
	v.y = y;
	v.z = z;
	return v;
}

function int GetModulation()
{
	return 0;	// not defined for general case
}

function bool InTrainingMap()
{
	if( Caps( Left( Level.LevelName, 5 ) ) == "TRAIN" )
		return true;
	return false;
}

/*****************************************************************************
  FUNCTION:     GetMissionLevel
*****************************************************************************/
function int GetMissionLevel()
{
	local String LevelName;

	LevelName = "" $ Level;			    // this gives us levelname.levelinfo0

	LevelName = Left(  LevelName, 3 );  // gives us Mxx where xx is a two digit number

	if( Caps( LevelName ) == "DS9" ) // it's ops or promenade
	{
		switch( Level.Player.OpsPhase )
		{
			// NOTE: always return 1 higher -ie - ops before m05 counts as mission 5
			case 0:
				return 0;
				break;
			case 1:
				return 3;
				break;
			case 2:
				return 4;
				break;
			case 3:
				return 5;
				break;
			case 4:
				return 10;
				break;
		}
	}
	
	LevelName = Right( LevelName, 2 );  // gives us xx where xx is a two digit number

	if( LevelName == "01" )	return 1;
	if( LevelName == "02" )	return 2;
	if( LevelName == "03" )	return 3;
	if( LevelName == "04" )	return 4;
	if( LevelName == "05" )	return 5;
	if( LevelName == "06" )	return 6;
	if( LevelName == "07" )	return 7;
	if( LevelName == "08" )	return 8;
	if( LevelName == "09" )	return 9;
	if( LevelName == "10" )	return 10;
	if( LevelName == "11" )	return 11;
	if( LevelName == "12" )	return 12;

	if( InTrainingMap() )
		return 0;

	return 100;	// this is a test level - display all documents
}

/*****************************************************************************
  FUNCTION:     TransporterBeamIn
  DESCRIPTION:  Plays the beam in effect & freezes the TransportActor while
                the effect is happening, once the effect is completed the
                TransportActor will begin executing the state contained in
                PreferredExitFrozenState or the 'Auto' state if undefined.
  REVISIONS:    00-02-02 Simon  -started-
*****************************************************************************/
function TransporterBeamIn(Class<Actor> TransporterClassToSpawn, Actor TransportActor)
{
	spawn(TransporterClassToSpawn, TransportActor,, TransportActor.Location);
}

//--------------------
event PlayFoleySound( EFoleySoundType Type, optional float VolumeModifier, optional float Radius, optional float PitchModifier )
//--------------------
{
	Level.Player.PlayerPlayFoleySound( self, Type, VolumeModifier, Radius, PitchModifier );
}

// Test to see if two actors can see each other. Just checks geometry and traces from "eye" height
//--------------------
function bool CanSeeActor( actor A )
//--------------------
{
	local actor			HitActor;
	local vector		HitLocation, HitNormal, Start, End;

	Start = Location;
	Start.Z += CollisionHeight*0.9;
	End = A.Location;
	End.Z += A.CollisionHeight*0.9;
	HitActor = Trace( HitLocation, HitNormal, End, Start, false );
	if ( HitActor == None )
		return true;

	return false;
}

//---------------------------------
function ConstrainRotation( int PitchConstraint, int YawConstraint, int RollConstraint, out rotator Rot )
//---------------------------------
{
	local int Pitch, Yaw, Roll;

	Pitch = Rot.Pitch;
	Yaw = Rot.Yaw;
	Roll = Rot.Roll;
	while ( Pitch < -32768 )	Pitch += 65536;
	while ( Pitch > 32767 )		Pitch -= 65536;
	while ( Yaw < -32768 )		Yaw   += 65536;
	while ( Yaw > 32767 )		Yaw   -= 65536;
	while ( Roll < -32768 )		Roll  += 65536;
	while ( Roll > 32767 )		Roll  -= 65536;
	Rot.Pitch = Pitch;
	Rot.Yaw = Yaw;
	Rot.Roll = Roll;

	if ( PitchConstraint >= 0 )
	{
		if ( Pitch > PitchConstraint && Pitch <= 32767 )
			Rot.Pitch = PitchConstraint;
		else if ( Pitch < -PitchConstraint && Pitch >= -32768 )
			Rot.Pitch = -PitchConstraint;
	}
	if ( YawConstraint >= 0 )
	{
		if ( Yaw > YawConstraint && Yaw <= 32767 )
			Rot.Yaw = YawConstraint;
		else if ( Yaw < -YawConstraint && Yaw >= -32768 )
			Rot.Yaw = -YawConstraint;
	}
	if ( RollConstraint >= 0 )
	{
		if ( Roll > RollConstraint && Roll <= 32767 )
			Rot.Roll = RollConstraint;
		else if ( Roll < -RollConstraint && Roll >= -32768 )
			Rot.Roll = -RollConstraint;
	}
}

function CutSceneFire( optional actor Target );

function bool InSoftwareMode()
{
	local string VideoDriverClassName;

	VideoDriverClassName = Level.Player.ConsoleCommand("get ini:Engine.Engine.GameRenderDevice Class");

	if( VideoDriverClassName == "Class'SoftDrv.SoftwareRenderDevice'" )
		return true;
	else
		return false;
}

function ScriptDebug( bool bOn )
{
	if ( bOn )
		SetFlags( 128 );
	else
		ClearFlags( 128 );
}

//-----------------------------------------------------------------------------
// Begin Collective Specific - our state code additions
//-----------------------------------------------------------------------------

/*****************************************************************************
  STATE:        Frozen
  DESCRIPTION:  State we switch to when we want this actor to do absolutely
                nothing for a while, used when we're transporting an object &
                when we're in cinematic camera mode.
  REVISIONS:    00-02-02 Simon  -started-
                00-02-07 Simon  Added more complete list of events to ignore
                                while in this state
*****************************************************************************/
state() Frozen
{
    ignores	HearNoise,
		    Bump,
		    Spawned,
		    Destroyed,
		    Expired,
		    GainedChild,
		    LostChild,
		    Trigger,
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

	event BeginState()
	{
		SetPhysics(PHYS_None);
	}

	event Tick( float DeltaTime )
	{
//		log("TICK: " $Self $" M:" $MoveCommander $" A:" $AnimCommander $" " $bCollideWorld );
		if ( MoveCommander != None )
			MoveCommander.ProxyTick( Self, DeltaTime );
		if ( AnimCommander != None )
			AnimCommander.ProxyTick( Self, DeltaTime );
	}
	event AnimEnd()
	{
//		log("ANIMEND: " $Self $" M:" $MoveCommander $" A:" $AnimCommander );
		if ( MoveCommander != None )
			MoveCommander.ProxyAnimEnd( Self );
		if ( AnimCommander != None )
			AnimCommander.ProxyAnimEnd( Self );
	}

	event C3DAnimEnd( name AnimGroup )
	{
//		log("C3DANIMEND: " $Self $" M:" $MoveCommander $" A:" $AnimCommander $" AG:" $AnimGroup );
		if ( MoveCommander != None )
			MoveCommander.ProxyC3DAnimEnd( Self, AnimGroup );
		if ( AnimCommander != None )
			AnimCommander.ProxyC3DAnimEnd( Self, AnimGroup );
	}

	event EndState()
	{
		if ( MoveCommander != None || AnimCommander != None )
			log("ERROR: Actor '" $self $"' is leaving 'Frozen' state before commanders have released control.");
	}
}

function bool ScannableByTricorder()
{
	if( Decoration( self ) != None && Decoration( self ).TricorderName != "" )
		return true;
	if( Inventory( self ) != None && Inventory( self ).TricorderName != "" )
		return true;
	if( CTVE_TricorderInfo( self ) != None && CTVE_TricorderInfo( self ).TricorderName != "" )
		return true;
	if( Pawn( self ) != None && Pawn( self ).TricorderName != "" )
		return true;
	return false;
}

//-----------------------------------------------------------------------------
// End Collective Specific - our state code additions
//-----------------------------------------------------------------------------

// ---- restored from OldUnreal 469e (absent in NAB's older base) ----
native final function LinkSkelAnim( Animation Anim );

native(548) final function bool FastTrace
(
	vector          TraceEnd,
	optional vector TraceStart
);

native final function bool GetCacheEntry( int Num, out string GUID, out string Filename );

native final function bool MoveCacheEntry( string GUID, optional string NewFilename );

simulated event PostNetBeginPlay();

defaultproperties
{
      bStatic=False
      bHidden=False
      bNoDelete=False
      bAnimFinished=False
      bAnimLoop=False
      bAnimNotify=False
      bAnimByOwner=False
      bDeleteMe=False
      bDynamicLight=False
      bTimerLoop=False
      bCanTeleport=False
      bOwnerNoSee=False
      bOnlyOwnerSee=False
      bIsMover=False
      bAlwaysRelevant=False
      bAlwaysTick=False
      bHighDetail=False
      bStasis=False
      bForceStasis=False
      bIsPawn=False
      bNetTemporary=False
      bNetOptional=False
      bReplicateInstigator=False
      bTrailerSameRotation=False
      bTrailerPrePivot=False
      bClientAnim=False
      bSimFall=False
      Physics=PHYS_None
      Role=ROLE_Authority
      RemoteRole=ROLE_DumbProxy
      Owner=None
      InitialState="None"
      Group="None"
      TimerRate=0.000000
      TimerCounter=0.000000
      LifeSpan=0.000000
      AnimSequence="None"
      AnimFrame=0.000000
      AnimRate=0.000000
      TweenRate=0.000000
      SkelAnim=None
      LODBias=1.000000
      Level=None
      Tag="None"
      Event="None"
      Target=None
      Instigator=None
      AmbientSound=None
      Inventory=None
      Base=None
      Region=(Zone=None,iLeaf=0,ZoneNumber=0)
      AttachTag="None"
      StandingCount=0
      MiscNumber=0
      LatentByte=0
      TransientSoundPriority=16
      LatentInt=0
      LatentFloat=0.000000
      LatentActor=None
      Touching=()
      Unused=0
      Deleted=None
      Location=(X=0.000000,Y=0.000000,Z=0.000000)
      Rotation=(Pitch=0,Yaw=0,Roll=0)
      OldLocation=(X=0.000000,Y=0.000000,Z=0.000000)
      ColLocation=(X=0.000000,Y=0.000000,Z=0.000000)
      Velocity=(X=0.000000,Y=0.000000,Z=0.000000)
      Acceleration=(X=0.000000,Y=0.000000,Z=0.000000)
      OddsOfAppearing=1.000000
      bHiddenEd=False
      bDirectional=False
      bSelected=False
      bMemorized=False
      bHighlighted=False
      bEdLocked=False
      bEdShouldSnap=False
      bDifficulty0=True
      bDifficulty1=True
      bDifficulty2=True
      bDifficulty3=True
      bSinglePlayer=True
      bNet=True
      bNetSpecial=True
      bScriptInitialized=False
      HitActor=None
      DrawType=DT_Sprite
      Style=STY_Normal
      Sprite=None
      Texture=Texture'Engine.S_Actor'
      Skin=None
      Mesh=None
      Brush=None
      DrawScale=1.000000
      PrePivot=(X=0.000000,Y=0.000000,Z=0.000000)
      ScaleGlow=1.000000
      VisibilityRadius=0.000000
      VisibilityHeight=0.000000
      AmbientGlow=0
      Fatness=128
      SpriteProjForward=32.000000
      bUnlit=False
      bNoSmooth=False
      bParticles=False
      bRandomFrame=False
      bMeshEnviroMap=False
      bMeshCurvy=False
      bFilterByVolume=False
      bShadowCast=False
      bHurtEntry=False
      bGameRelevant=False
      bCarriedItem=False
      bForcePhysicsUpdate=False
      bIsSecretGoal=False
      bIsKillGoal=False
      bIsItemGoal=False
      bCollideWhenPlacing=False
      bTravel=False
      bMovable=True
      MultiSkins(0)=None
      MultiSkins(1)=None
      MultiSkins(2)=None
      MultiSkins(3)=None
      MultiSkins(4)=None
      MultiSkins(5)=None
      MultiSkins(6)=None
      MultiSkins(7)=None
      SoundRadius=32
      SoundVolume=128
      SoundPitch=64
      SoundPriority=16
      TransientSoundVolume=1.000000
      TransientSoundRadius=0.000000
      CollisionRadius=22.000000
      CollisionHeight=22.000000
      bCollideActors=False
      bCollideWorld=False
      bBlockActors=False
      bBlockPlayers=False
      bProjTarget=False
      LightType=LT_None
      LightEffect=LE_None
      LightBrightness=0
      LightHue=0
      LightSaturation=0
      LightRadius=0
      LightPeriod=0
      LightPhase=0
      LightCone=0
      VolumeBrightness=0
      VolumeRadius=0
      VolumeFog=0
      bSpecialLit=False
      bActorShadows=False
      bCorona=False
      bLensFlare=False
      bBounce=False
      bFixedRotationDir=False
      bRotateToDesired=False
      bInterpolating=False
      bJustTeleported=True
      DodgeDir=DODGE_None
      Mass=100.000000
      Buoyancy=0.000000
      RotationRate=(Pitch=0,Yaw=0,Roll=0)
      DesiredRotation=(Pitch=0,Yaw=0,Roll=0)
      PhysAlpha=0.000000
      PhysRate=0.000000
      PendingTouch=None
      AnimLast=0.000000
      AnimMinRate=0.000000
      OldAnimRate=0.000000
      SimAnim=(W=0.000000,X=0.000000,Y=0.000000,Z=0.000000)
      NetPriority=1.000000
      NetUpdateFrequency=100.000000
      bNetInitial=False
      bNetOwner=False
      bNetRelevant=False
      bNetSee=False
      bNetHear=False
      bNetFeel=False
      bSimulatedPawn=False
      bDemoRecording=False
      bClientDemoRecording=False
      bClientDemoNetFunc=False
      bNetViewingOwner=False
      RenderIteratorClass=None
      MultiTextureOneScaleGlow=1.000000
      RenderDetail=3
      ColorFilter=(X=1.000000,Y=1.000000,Z=1.000000)
      ObstructionFactor=0.600000
      bWaterEffects=True
      AxisScale=(X=1.000000,Y=1.000000,Z=1.000000)
      bRotatesInTricorder=True
      Specular=1.000000
      MultiTextureTwoScaleGlow=1.000000
      TransientSoundPitch=1.000000
      MultiTextureTwoFatness=128
}
