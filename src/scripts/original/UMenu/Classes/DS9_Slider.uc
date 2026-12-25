// Michel de Messieres

class DS9_Slider extends UWindowHSliderControl;
 
#exec TEXTURE IMPORT NAME=Pointer	FILE=Textures\DS9_Pointer.pcx	GROUP="Icons"	MIPS=OFF
#exec TEXTURE IMPORT NAME=Bar		FILE=Textures\DS9_Bar.pcx		GROUP="Icons"	MIPS=OFF
 
function Paint(Canvas C, float X, float Y)
{
	local Texture T;
	local Region R;

	T = GetLookAndFeelTexture();


	if(Text != "")
	{
		C.DrawColor = TextColor;
		ClipText(C, TextX, TextY, Text);
		C.DrawColor.R = 255;
		C.DrawColor.G = 255;
		C.DrawColor.B = 255;
	}
	
	R = LookAndFeel.HLine;
	DrawStretchedTextureSegment( C, SliderDrawX, SliderDrawY, SliderWidth, 6, 0, 0, SliderWidth, 6, Texture'Bar' );

	DrawStretchedTextureSegment( C, TrackStart, SliderDrawY,   3, 6, 0, 0, 3, 6, Texture'Pointer' );
}

