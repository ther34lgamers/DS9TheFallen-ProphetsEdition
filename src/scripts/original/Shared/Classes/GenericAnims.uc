class GenericAnims expands Actor;


// Male mesh - acts as main generic mesh that defines the base pose and 
// changes to bone coordinate system orientations that the other 
// models are transformed to match.
#exec MESH C3DIMPORT	MESH=Male		C3DFILE=models\Male.c3d CHARSCALE=100 ANIMSONLY=ON

#exec MESH NOTIFY MESH=Male SEQ=BatLethL TIME=0.22 FUNCTION=MeleeImpact
#exec MESH NOTIFY MESH=Male SEQ=BatLethR TIME=0.22 FUNCTION=MeleeImpact

#exec MESH NOTIFY MESH=Male SEQ=BatLethRunL TIME=0.15 FUNCTION=MeleeImpact
#exec MESH NOTIFY MESH=Male SEQ=BatLethRunR TIME=0.19 FUNCTION=MeleeImpact

#exec MESH NOTIFY MESH=Male SEQ=MelKickL TIME=0.43 FUNCTION=MeleeImpact
#exec MESH NOTIFY MESH=Male SEQ=MelKickR TIME=0.3 FUNCTION=MeleeImpact

#exec MESH NOTIFY MESH=Male SEQ=MelPnchL TIME=0.25 FUNCTION=MeleeImpact
#exec MESH NOTIFY MESH=Male SEQ=MelPnchR TIME=0.23 FUNCTION=MeleeImpact

#exec MESH NOTIFY MESH=Male SEQ=MelRunPnchL TIME=0.26 FUNCTION=MeleeImpact
#exec MESH NOTIFY MESH=Male SEQ=MelRunPnchR TIME=0.23 FUNCTION=MeleeImpact

#exec MESH NOTIFY MESH=Male SEQ=MelSneakChop TIME=0.25 FUNCTION=PlaySwoosh
#exec MESH NOTIFY MESH=Male SEQ=MelSneakChop TIME=0.42 FUNCTION=ChopImpact

#exec MESH NOTIFY MESH=Male SEQ=LanceL TIME=0.41 FUNCTION=MeleeImpact
#exec MESH NOTIFY MESH=Male SEQ=LanceR TIME=0.47 FUNCTION=MeleeImpact
#exec MESH NOTIFY MESH=Male SEQ=LanceRunL TIME=0.41 FUNCTION=MeleeImpact
#exec MESH NOTIFY MESH=Male SEQ=LanceRunR TIME=0.47 FUNCTION=MeleeImpact

//#exec MESH NOTIFY MESH=Male SEQ=Pickup TIME=0.51 FUNCTION=PlayActivateSound

//#exec MESH C3DIMPORT	MESH=MaleOne	C3DFILE=models\MaleOne.c3d ANIMSONLY=ON
//#exec MESH C3DALTMESH	MESH=MaleOne	ALTMESH=shared.Male

#exec MESH C3DIMPORT	MESH=MaleTwo	C3DFILE=models\MaleTwo.c3d CHARSCALE=100 ANIMSONLY=ON
#exec MESH C3DALTMESH	MESH=MaleTwo	ALTMESH=shared.Male

#exec MESH C3DIMPORT	MESH=Female		C3DFILE=models\Female.c3d CHARSCALE=94 ANIMSONLY=ON
#exec MESH C3DALTMESH	MESH=Female		ALTMESH=shared.Male

//#exec MESH C3DIMPORT	MESH=FemaleOne	C3DFILE=models\FemaleOne.c3d ANIMSONLY=ON
//#exec MESH C3DALTMESH	MESH=FemaleOne	ALTMESH=Male

//#exec MESH C3DIMPORT	MESH=FemaleTwo	C3DFILE=models\FemaleTwo.c3d ANIMSONLY=ON
//#exec MESH C3DALTMESH	MESH=FemaleTwo	ALTMESH=Male


