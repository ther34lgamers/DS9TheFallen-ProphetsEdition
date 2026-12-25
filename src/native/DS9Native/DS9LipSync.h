/*=============================================================================
	DS9LipSync.h: mouths that move with the speech.

	The game's dialogue WAVs carry a "phnm" chunk after their data (in the converted packages a Vorbis comment
	DS9PHNM=<base64 of the chunk>, tools/ds9_sounds.py): the line's text (u32 length + text), then the words
	(u32 count; each: name[32], start and end sample (i32), start and end time in seconds (f32), u32 phoneme count, then
	the phonemes, 14 bytes each: an ARPAbet name[4], the IPA code point (u16), the position in the word (f32) and the
	start time in seconds (f32)). The original's audio driver read it and, at every audio update of a playing sound
	(Miles.dll FUN_10602f00), sent the speaking actor `event C3DSpeechEvent(int MouthShape, float Weight)` (Actor.uc;
	Pawn.uc tweens its "phonemes" facial channel to frame MouthShape x 0.033), and (0, 0) when the sound ended
	(FUN_10602e60). 469e's ALAudio knows nothing of it, so mouths stayed shut.

	Here: PlaySound (the wrapper in DS9Dialog.h) starts a track for a sound with a phnm chunk; the level tick runs the
	driver's rule over the time since the last tick, relative to the sound's start:
	  * a word that ends in the window closes the mouth (shape 0), unless the next word's first phoneme starts exactly
	    there;
	  * otherwise, in the first word that the window's start or end falls in, the first phoneme starting in the window
	    gives the shape, by its IPA code (the driver's switch): b m p 3; f v 4; s z S Z tS dZ T D 5; d g h j k l n t r R
	    l~ N 6; o 7; u w U 2; e E 3`1 1; i I 1 at weight 0.2; ae A O @ V 1 at 0.8; the rest weight 1. Other codes send
	    nothing.
	  * past the last word's end the track sends (0, 0) and ends; a new sound by the same actor replaces its track.
	Time is the level's (the driver used the level time as well, Level+0x5cc).
=============================================================================*/

struct FLipPhoneme { _WORD Ipa; FLOAT Time; };
struct FLipWord { FLOAT Start, End; INT First, Count; };
struct FLipSound { USound* Sound; INT FirstWord, NumWords; };        // NumWords 0: no phoneme data
struct FLipTrack { AActor* Actor; INT Sound; DOUBLE Start, Prev; };
static TArray<FLipSound> GLipSounds; static TArray<FLipWord> GLipWords; static TArray<FLipPhoneme> GLipPhonemes;
static TArray<FLipTrack> GLipTracks; static ULevel* GLipLevel = NULL;
static void DS9LipSyncStop( AActor* A ) { for( INT i=0; i<GLipTracks.Num(); i++ ) if( GLipTracks(i).Actor==A ) GLipTracks.Remove( i-- ); }   // its speech was stopped

// The phoneme data of a sound (index into GLipSounds), parsed once.
static INT DS9LipSound( USound* S )
{
	for( INT i=0; i<GLipSounds.Num(); i++ ) if( GLipSounds(i).Sound==S ) return i;
	INT Index = GLipSounds.AddZeroed(); GLipSounds(Index).Sound = S; GLipSounds(Index).FirstWord = GLipWords.Num();
	S->Data.Load();
	const BYTE* D = S->Data.Num() ? &S->Data(0) : NULL; INT Len = S->Data.Num();
	if( !D || Len<12 ) return Index;
	TArray<BYTE> Body;
	if( !appMemcmp( D, "OggS", 4 ) )            // converted (tools/ds9_sounds.py): the chunk as a Vorbis comment, DS9PHNM=<base64>
	{
		for( INT i=8; i+8<Len && i<65536; i++ ) if( !appMemcmp( D+i, "DS9PHNM=", 8 ) )
		{
			INT CLen = *(const INT*)(D+i-4) - 8; const BYTE* B = D+i+8; if( CLen<=0 || i+8+CLen>Len ) break;
			static const char* Al = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
			DWORD Acc = 0; INT Bits = 0;
			for( INT k=0; k<CLen; k++ ) { const char* At = strchr( Al, B[k] ); if( !At || !B[k] ) continue; Acc = (Acc<<6) | (DWORD)(At-Al); Bits += 6; if( Bits>=8 ) { Bits -= 8; Body.AddItem( (BYTE)(Acc>>Bits) ); } }
			break;
		}
	}
	else if( !appMemcmp( D, "RIFF", 4 ) && !appMemcmp( D+8, "WAVE", 4 ) )
		for( INT At = 12; At + 8 <= Len; )
		{
			INT Size = *(const INT*)(D+At+4); if( Size<0 || At + 8 + Size > Len ) Size = Len - At - 8;
			if( !appMemcmp( D+At, "phnm", 4 ) ) { Body.Add( Size ); appMemcpy( &Body(0), D+At+8, Size ); break; }
			At += 8 + Size + (Size & 1);
		}
	if( Body.Num() )
		{
			const BYTE* P = &Body(0); const BYTE* End = P + Body.Num();
			#define NEED(n) if( P + (n) > End ) break;
			do
			{
				NEED(4) INT TextLen = *(const INT*)P; P += 4; NEED(TextLen) P += TextLen;
				NEED(4) INT Words = *(const INT*)P; P += 4;
				for( INT w=0; w<Words; w++ )
				{
					NEED(32 + 20) P += 32 + 8;
					FLipWord W; W.Start = *(const FLOAT*)P; W.End = *(const FLOAT*)(P+4); INT N = *(const INT*)(P+8); P += 12;
					W.First = GLipPhonemes.Num(); W.Count = 0;
					for( INT k=0; k<N; k++ )
					{
						NEED(14) FLipPhoneme Ph; Ph.Ipa = *(const _WORD*)(P+4); Ph.Time = *(const FLOAT*)(P+10); P += 14;
						GLipPhonemes.AddItem( Ph ); W.Count++;
					}
					GLipWords.AddItem( W ); GLipSounds(Index).NumWords++;
				}
			} while( 0 );
			#undef NEED
		}
	if( NativeLog()>1 ) fprintf( stderr, "DS9LipSync: %ls: %d words\n", S->GetPathName(), GLipSounds(Index).NumWords );
	return Index;
}

// The driver's mouth shape and weight for an IPA code (0x20 = a word's end); 0 if it sends nothing.
static UBOOL DS9MouthShape( INT Code, INT& Shape, FLOAT& Weight )
{
	Weight = 1.f;
	switch( Code )
	{
		case 0x20: Shape = 0; return 1;
		case 'b': case 'm': case 'p': Shape = 3; return 1;
		case 'f': case 'v': Shape = 4; return 1;
		case 's': case 'z': case 0xf0: case 0x283: case 0x292: case 0x2a4: case 0x2a7: case 0x3b8: Shape = 5; return 1;
		case 'd': case 'g': case 'h': case 'j': case 'k': case 'l': case 'n': case 't': case 0x14b: case 0x26b: case 0x279: case 0x27e: Shape = 6; return 1;
		case 'o': Shape = 7; return 1;
		case 'u': case 'w': case 0x28a: Shape = 2; return 1;
		case 'e': case 0x25a: case 0x25b: Shape = 1; return 1;
		case 'i': case 0x26a: Shape = 1; Weight = 0.2f; return 1;
		case 0xe6: case 0x251: case 0x254: case 0x259: case 0x28c: Shape = 1; Weight = 0.8f; return 1;
	}
	return 0;
}

static void DS9SpeechEvent( AActor* A, INT Shape, FLOAT Weight )
{
	static FName Event( TEXT("C3DSpeechEvent") );
	UFunction* F = A->FindFunction( Event );
	if( NativeLog()>2 ) fprintf( stderr, "DS9LipSync: %ls mouth %d weight %.1f%s\n", A->GetName(), Shape, Weight, F ? "" : " (no event)" );
	if( !F ) return;
	struct { INT MouthShape; FLOAT Weight; } Parms = { Shape, Weight };
	A->ProcessEvent( F, &Parms );
}

// PlaySound of a sound with phoneme data by an actor: (re)start its track.
static void DS9LipSyncPlay( AActor* A, USound* S )
{
	if( !A || !S || !A->XLevel ) return;
	if( A->XLevel!=GLipLevel ) { GLipTracks.Empty(); GLipSounds.Empty(); GLipWords.Empty(); GLipPhonemes.Empty(); GLipLevel = A->XLevel; }
	INT Sound = DS9LipSound( S ); if( !GLipSounds(Sound).NumWords ) return;
	for( INT i=0; i<GLipTracks.Num(); i++ ) if( GLipTracks(i).Actor==A ) GLipTracks.Remove( i-- );
	FLipTrack T; T.Actor = A; T.Sound = Sound; T.Start = T.Prev = A->Level->TimeSeconds; GLipTracks.AddItem( T );
}

// Every level tick: the driver's rule for each track over [previous tick, now).
static void DS9LipSyncTick( ULevel* Level )
{
	if( Level!=GLipLevel || !GLipTracks.Num() || !Level->GetLevelInfo() ) return;
	DOUBLE Now = Level->GetLevelInfo()->TimeSeconds;
	for( INT t=0; t<GLipTracks.Num(); t++ )
	{
		FLipTrack& T = GLipTracks(t); AActor* A = T.Actor;
		if( A->bDeleteMe ) { GLipTracks.Remove( t-- ); continue; }
		const FLipSound& S = GLipSounds(T.Sound);
		FLOAT From = (FLOAT)(T.Prev - T.Start), To = (FLOAT)(Now - T.Start); T.Prev = Now;
		if( To <= From ) continue;
		INT Code = -1;
		for( INT w=0; w<S.NumWords && Code<0; w++ )
		{
			const FLipWord& W = GLipWords(S.FirstWord + w);
			if( From <= W.End && W.End < To )
			{
				const FLipWord* Next = w+1<S.NumWords ? &GLipWords(S.FirstWord + w + 1) : NULL;
				if( !(Next && Next->Count>0 && GLipPhonemes(Next->First).Time==W.End) ) Code = 0x20;
			}
			else if( (W.Start <= From && From < W.End) || (W.Start <= To && To < W.End) )
				for( INT k=0; k<W.Count && Code<0; k++ ) { FLOAT Time = GLipPhonemes(W.First + k).Time; if( From <= Time && Time < To ) Code = GLipPhonemes(W.First + k).Ipa; }
		}
		INT Shape; FLOAT Weight; FLipTrack Copy = T;
		if( Code>=0 && DS9MouthShape( Code, Shape, Weight ) ) DS9SpeechEvent( A, Shape, Weight );      // may start another sound (track list changes)
		const FLipWord& Last = GLipWords(GLipSounds(Copy.Sound).FirstWord + GLipSounds(Copy.Sound).NumWords - 1);
		if( To > Last.End )
		{
			for( INT i=0; i<GLipTracks.Num(); i++ ) if( GLipTracks(i).Actor==Copy.Actor && GLipTracks(i).Start==Copy.Start ) { GLipTracks.Remove( i ); if( i<=t ) t--; break; }
			DS9SpeechEvent( A, 0, 0.f );
		}
	}
}
