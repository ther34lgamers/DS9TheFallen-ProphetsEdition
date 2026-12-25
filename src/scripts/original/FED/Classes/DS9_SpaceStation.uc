//=============================================================================
// DS9_SpaceStation.
//=============================================================================
class DS9_SpaceStation expands CTVE_DeleteMe;
/*
#exec MESH IMPORT MESH=DS9_SpaceStation ANIVFILE=MODELS\DS9_SpaceStation_a.3d DATAFILE=MODELS\DS9_SpaceStation_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=DS9_SpaceStation X=0 Y=0 Z=0

#exec MESH SEQUENCE MESH=DS9_SpaceStation SEQ=All                      STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=DS9_SpaceStation SEQ=base                     STARTFRAME=0 NUMFRAMES=1

#exec MESHMAP NEW   MESHMAP=DS9_SpaceStation MESH=DS9_SpaceStation
#exec MESHMAP SCALE MESHMAP=DS9_SpaceStation X=0.1 Y=0.1 Z=0.2

#exec TEXTURE IMPORT NAME=JDS9_SpaceStation_01 FILE=Textures\DS9_SpaceStation_01.PCX GROUP=Skins FLAGS=2        //Station01

#exec MESHMAP SETTEXTURE MESHMAP=DS9_SpaceStation NUM=1 TEXTURE=JDS9_SpaceStation_01

*/
