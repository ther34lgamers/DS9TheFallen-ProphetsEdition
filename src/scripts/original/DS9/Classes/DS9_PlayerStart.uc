//=============================================================================
// Collective's Player start location.
//=============================================================================
class DS9_PlayerStart extends CTVE_PlayerStart;

var() string SetMapTitle;
var() bool bPlayFinalCredits;
var() bool bFromTrainingMap;

/*
	Weapons(0)=class'DS9_Phaser'
	Weapons(1)=class'DS9_FederationPhaserRifle'
	Weapons(2)=class'DS9_CardDisruptor'
	Weapons(3)=class'DS9_M4Rifle'
	Weapons(4)=class'DS9_FederationPhaserMines'
	Weapons(5)=class'DS9_FederationPhotonGrenadeLauncher'
	Weapons(6)=class'DS9_Jem_Lance'
	Weapons(7)=class'PLYR.DS9_Batleth'

	Items(0)=class'DS9_Tricorder'
*/

function InitAtLoad()
{
	local DS9_Credits A;

	if( SetMapTitle != "" )
		Level.Title = SetMapTitle;

	if( bPlayFinalCredits || bFromTrainingMap )
	{
		foreach AllActors( class'DS9_Credits', A )
		{
			if( bPlayFinalCredits )
			{
				log( "Playing Final Credits" );
				Level.bIntroLevel = true;
				A.bFinalCredits = true;
			}
			else if( bFromTrainingMap )
			{
				Level.bIntroLevel = true;
				A.Destroy();
			}	
		}
	}

	Super.InitAtLoad();
}

