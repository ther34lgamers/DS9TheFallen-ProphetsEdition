//=============================================================================
// CIN_SiskoEVA.
//=============================================================================
class CIN_SiskoEVA expands CIN_Player;

function PostBeginPlay()
{
	FliTexture'EVA_Suit_Flick'.Mode = Play_Loop;
	FliTexture'EVA_Suit_Flick'.Rate = 0.125;
	MultiSkins[2] = texture'EVA_Suit_Flick';
	Super.PostBeginPlay();
}

