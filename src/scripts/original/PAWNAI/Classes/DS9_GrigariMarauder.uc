//*****************************************************************************
//*****************************************************************************
//
//	DS9_GrigariMarauder.uc
//
//*****************************************************************************
//*****************************************************************************
class DS9_GrigariMarauder expands DS9_Grigari;


//*****************************************************************************
//*****************************************************************************
//								Resources
//*****************************************************************************
//*****************************************************************************
// model data
#exec MESH C3DIMPORT	MESH=GrigariMarauder		C3DFILE=MODELS\DS9_GrigariMarauder.c3d

// set to meshmap texture slot 1 ( or any slot )
#exec MESHMAP NEW MESHMAP=GrigariMarauder			MESH=GrigariMarauder 
#exec MESHMAP SETTEXTURE MESHMAP=GrigariMarauder	NUM=1 TEXTURE=EyeFlick 

// Animation Triggers
#exec MESH NOTIFY MESH=GrigariMarauder SEQ=PunchL		TIME=0.45	FUNCTION=PunchL
#exec MESH NOTIFY MESH=GrigariMarauder SEQ=PunchL		TIME=0.98	FUNCTION=MissedEnemy
#exec MESH NOTIFY MESH=GrigariMarauder SEQ=PunchR		TIME=0.45	FUNCTION=PunchR
#exec MESH NOTIFY MESH=GrigariMarauder SEQ=PunchR		TIME=0.98	FUNCTION=MissedEnemy
#exec MESH NOTIFY MESH=GrigariMarauder SEQ=Pound		TIME=0.45	FUNCTION=Pound
#exec MESH NOTIFY MESH=GrigariMarauder SEQ=Pound		TIME=0.98	FUNCTION=MissedEnemy
#exec MESH NOTIFY MESH=GrigariMarauder SEQ=PoundRunF	TIME=0.25   FUNCTION=BackHand
#exec MESH NOTIFY MESH=GrigariMarauder SEQ=PoundRunF	TIME=0.98   FUNCTION=MissedEnemy

#exec MESH NOTIFY MESH=GrigariMarauder SEQ=ScavengeLFloor		TIME=0.571  FUNCTION=CarryObject
#exec MESH NOTIFY MESH=GrigariMarauder SEQ=ScavengeLCon			TIME=0.339  FUNCTION=CarryObject
#exec MESH NOTIFY MESH=GrigariMarauder SEQ=ScavengeLConAngle	TIME=0.339  FUNCTION=CarryObject
#exec MESH NOTIFY MESH=GrigariMarauder SEQ=ScavengeLWall		TIME=0.781  FUNCTION=CarryObject
#exec MESH NOTIFY MESH=GrigariMarauder SEQ=ObjectLThrow			TIME=0.53	FUNCTION=DropThrowObject
#exec MESH NOTIFY MESH=GrigariMarauder SEQ=ObjectLDrop			TIME=0.573	FUNCTION=DropObject
#exec MESH NOTIFY MESH=GrigariMarauder SEQ=ScavengeSFloor		TIME=0.571  FUNCTION=CarryObject
#exec MESH NOTIFY MESH=GrigariMarauder SEQ=ScavengeSCon			TIME=0.339  FUNCTION=CarryObject
#exec MESH NOTIFY MESH=GrigariMarauder SEQ=ScavengeSConAngle	TIME=0.339  FUNCTION=CarryObject
#exec MESH NOTIFY MESH=GrigariMarauder SEQ=ScavengeSWall		TIME=0.781  FUNCTION=CarryObject
#exec MESH NOTIFY MESH=GrigariMarauder SEQ=ObjectSThrow			TIME=0.53	FUNCTION=DropThrowObject
#exec MESH NOTIFY MESH=GrigariMarauder SEQ=ObjectSDrop			TIME=0.573	FUNCTION=DropObject

// Sound Triggers
#exec MESH NOTIFY MESH=GrigariMarauder SEQ=WalkF		TIME=0.310  FUNCTION=FootStep
#exec MESH NOTIFY MESH=GrigariMarauder SEQ=WalkF		TIME=0.800  FUNCTION=FootStep
#exec MESH NOTIFY MESH=GrigariMarauder SEQ=RunF			TIME=0.313  FUNCTION=FootStep
#exec MESH NOTIFY MESH=GrigariMarauder SEQ=RunF			TIME=0.821  FUNCTION=FootStep
#exec MESH NOTIFY MESH=GrigariMarauder SEQ=ObjectLWalk	TIME=0.240	FUNCTION=FootStep
#exec MESH NOTIFY MESH=GrigariMarauder SEQ=ObjectLWalk	TIME=0.680	FUNCTION=FootStep
#exec MESH NOTIFY MESH=GrigariMarauder SEQ=ObjectSWalk	TIME=0.240	FUNCTION=FootStep
#exec MESH NOTIFY MESH=GrigariMarauder SEQ=ObjectSWalk	TIME=0.680	FUNCTION=FootStep
#exec MESH NOTIFY MESH=GrigariMarauder SEQ=DodgeR		TIME=0.495	FUNCTION=FootStep
#exec MESH NOTIFY MESH=GrigariMarauder SEQ=DodgeR		TIME=0.598	FUNCTION=FootStep
#exec MESH NOTIFY MESH=GrigariMarauder SEQ=DodgeL		TIME=0.495	FUNCTION=FootStep
#exec MESH NOTIFY MESH=GrigariMarauder SEQ=DodgeL		TIME=0.598	FUNCTION=FootStep
#exec MESH NOTIFY MESH=GrigariMarauder SEQ=JumpLand		TIME=0.373	FUNCTION=FootStep



//=============================================================================
//
//	Constructor, Default Values
//
//=============================================================================
