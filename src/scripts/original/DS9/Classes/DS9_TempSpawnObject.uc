class DS9_TempSpawnObject expands KeyPoint;

function Trigger( actor Other, pawn EventInstigator )
{
	local DS9_FederationPhaserRifleAmmo theAmmo;

	theAmmo = Spawn( class'DS9_FederationPhaserRifleAmmo', Level, , Other.Location );

	theAmmo.TransporterBeamIn( class'CTV_TransporterBeamIn' , theAmmo );
}

