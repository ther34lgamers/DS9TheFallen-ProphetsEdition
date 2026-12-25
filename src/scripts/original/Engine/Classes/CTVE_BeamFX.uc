/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTVE_BeamFX
*
*  Author        Simon
*
*  Date          00-07-18
*
*  Portability   Platform dependent (unreal)
*
*  Description   Support class for multimesh beam effect physics states
*********************************************************************************/
class CTVE_BeamFX extends Projectile native;

//
// some useful constants
//
const SectionListSize = 128;

//
// variables
//
var() float  FadeoutRange;                                  // The range from the tip of the gun where the beam has faded to being invisible

var  CTVE_MultiMesh BeamSectionList[128];                   // the array of beam section multi meshes that'll be positioned end-to-end
var  CTVE_Particle BeamParticle;                            // beam particle multimesh base object

var  texture TextureArray[16];                              // an array of textures to animate on the beam geometry
var  float  TextureRate;
var  float  TextureIndex;
var  int    MaxTextureCount;

var  int    BeamSectionIndexFirst;                          // index referring to the 'closest' active beam section in the list
var  int    BeamSectionIndexLast;                           // index referring to the 'furthest' active beam section in the list

var  vector  BeamOrigin;                                    // current origin of the beam (point where we most recently exited the gun tip)
var  rotator BeamRotation;                                  // current orientation of the beam
var  vector  BeamAxesX;                                     // most recent X axis orientation vector where the beam was locked to the gun tip
var  vector  BeamSectionAxesX;                              // most recent X axis orientation vector where beam was locked to the gun tip multiplied by the beam SectionLength
var  vector  BeamSectionColorFilter;                        // color filter that gets applied to each beam section

var  vector  WeaponTipLocation;                             // current location of the gun tip
var  rotator WeaponTipRotation;                             // current orientation of the gun tip
var  vector  WeaponAxesX;                                   // current X axis orientation of the gun tip

var  float  RangeScaleGlowFactor;                           // How much the ScaleGlow should reduce with each section added
var  float  MaxSectionsAllowedToUse;                        // Maximum number of beams sections we can use based on FadeoutRange & SectionLength
var  float  OwnerStoppedFiringFadeRate;                     // Rate at which the beam fades out once the beam stops firing

var  float  AliveTime;                                      // total time this object has been alive
var  float  HeadTime;                                       // total time since the beam started flying out *NOTE* as the beam gets sliced by hitting objects this time value gets adjusted accordingly
var  float  TailTime;                                       // total time since the gun finished firing
var  float  HeadVelocity;                                   // velocity at which the head shoots out
var  float  TailVelocity;                                   // velocity at which the tail shoots out
var  float  TailParticleVelocity;                           // velocity at which the particles behind the tail shoot out
var  vector TailParticleColorFilter;                        // color filter applied to trailing particles
var  float  TrailingParticleTime;

var  float  SectionLength;                                  // the length of a single beam section
var  float  OneOverSectionLength;                           // reciprocal of the length of a single beam section (speeds up math)

var  vector SectionAxisScale;                               // overall axis scale to be applied to every section

var  float  SectionAxisYZRandomFactor;                      //

var  float  WaveLength;                                     //
var  float  WaveAmplitude;                                  //
var  float  WaveStartOffset;                                //
var  float  WaveTravelVelocity;                             //

var  int    FrameCount;

//
// default values
//
