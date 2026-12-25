#!/usr/bin/env python3
"""The Fallen's IMA ADPCM sounds as Ogg Vorbis, for OldUnreal 469e (tools/convert_pkg.py uses it on every sound).

Nearly every sound of the game is a WAV with IMA ADPCM data (format tag 0x11, Microsoft's block layout): all dialogue and
486 of 489 effects. 469e's ALAudio hands them to libsndfile, which ignores the "fact" sample count and decodes the last,
partial block in full, reading past the data chunk into the next chunk: every sound ended in up to ~900 samples of
noise, often at full scale (heard as pops, worst when a sound loops). Here the data is decoded exactly to the fact count
(the reference IMA algorithm) and encoded as Ogg Vorbis (ffmpeg's libvorbis, quality QUALITY), which libsndfile decodes
to the exact length. The dialogue's lip-sync data (the "phnm" chunk, src/native/DS9Native/DS9LipSync.h) goes into a
Vorbis comment, DS9PHNM=<base64 of the chunk's body>. A sound that loops (Miles.dll 0x10606bd0 LoadSample: a 60-byte "smpl"
chunk with its loop points, 0x10601760; or an empty "LOOP" chunk at the file's end, 0x10601840) gets the comment
DS9LOOP=<first sample>,<last sample> (0,-1: all of it), for src/native/DS9Native/DS9Mixer.h. Other chunks ("LIST", "cue ")
are not carried; the engine never read them.

  ds9_sounds.py <in.wav> <out.ogg>        one file (a check)
Needs numpy (decoding; a slower plain loop without it) and ffmpeg with libvorbis.
"""
import base64, os, struct, subprocess, sys
try: import numpy as np
except ImportError: np = None

QUALITY = 5            # libvorbis -q: about 64 kbit/s at 22 kHz mono, against IMA ADPCM's 88; the source is ADPCM already
INDEX = [-1, -1, -1, -1, 2, 4, 6, 8, -1, -1, -1, -1, 2, 4, 6, 8]
STEP = [7, 8, 9, 10, 11, 12, 13, 14, 16, 17, 19, 21, 23, 25, 28, 31, 34, 37, 41, 45, 50, 55, 60, 66, 73, 80, 88, 97, 107, 118, 130, 143,
        157, 173, 190, 209, 230, 253, 279, 307, 337, 371, 408, 449, 494, 544, 598, 658, 724, 796, 876, 963, 1060, 1166, 1282, 1411, 1552,
        1707, 1878, 2066, 2272, 2499, 2749, 3024, 3327, 3660, 4026, 4428, 4871, 5358, 5894, 6484, 7132, 7845, 8630, 9493, 10442, 11487,
        12635, 13899, 15289, 16818, 18500, 20350, 22385, 24623, 27086, 29794, 32767]


def chunks(wav):
    """{chunk id: body} of a RIFF WAVE file (first of each id), or None."""
    if len(wav) < 12 or wav[:4] != b'RIFF' or wav[8:12] != b'WAVE': return None
    out = {}; at = 12
    while at + 8 <= len(wav):
        cid = wav[at:at + 4].decode('latin-1'); size = min(struct.unpack_from('<I', wav, at + 4)[0], len(wav) - at - 8)
        out.setdefault(cid, wav[at + 8:at + 8 + size]); at += 8 + size + (size & 1)
    return out


def ima_format(c):
    """(channels, rate, block align) of an IMA ADPCM WAV's chunks, or None."""
    if not c or 'fmt ' not in c or 'data' not in c or len(c['fmt ']) < 16: return None
    tag, ch, rate = struct.unpack_from('<HHI', c['fmt ']); align, bits = struct.unpack_from('<HH', c['fmt '], 12)
    return (ch, rate, align) if tag == 0x11 and bits == 4 and ch in (1, 2) and align > 4 * ch else None


def _decode_np(blocks, ch):
    n = blocks.shape[0]; hdr = blocks[:, :4 * ch].reshape(n, ch, 4)
    pred = hdr[:, :, 0].astype(np.int32) | (hdr[:, :, 1].astype(np.int32) << 8); pred = np.where(pred >= 32768, pred - 65536, pred)
    index = np.clip(hdr[:, :, 2].astype(np.int32), 0, 88)
    groups = (blocks.shape[1] - 4 * ch) // (4 * ch)
    g = blocks[:, 4 * ch:4 * ch + groups * 4 * ch].reshape(n, groups, ch, 4)
    nib = np.stack([g & 15, g >> 4], axis=-1).reshape(n, groups, ch, 8).transpose(0, 2, 1, 3).reshape(n, ch, groups * 8).astype(np.int32)
    step_t = np.array(STEP, np.int32); index_t = np.array(INDEX, np.int32)
    out = np.empty((n, ch, 1 + groups * 8), np.int16); out[:, :, 0] = pred
    for k in range(groups * 8):
        d = nib[:, :, k]; step = step_t[index]
        diff = (step >> 3) + np.where(d & 1, step >> 2, 0) + np.where(d & 2, step >> 1, 0) + np.where(d & 4, step, 0)
        pred = np.clip(np.where(d & 8, pred - diff, pred + diff), -32768, 32767)
        index = np.clip(index + index_t[d], 0, 88); out[:, :, k + 1] = pred
    return out.transpose(0, 2, 1).reshape(-1, ch)


def _decode_py(data, align, ch):
    frames = []
    for b in range(0, len(data), align):
        blk = data[b:b + align]
        if len(blk) < 4 * ch: break
        pred = [struct.unpack_from('<h', blk, 4 * c)[0] for c in range(ch)]; index = [min(blk[4 * c + 2], 88) for c in range(ch)]
        frames.append(tuple(pred))
        for q in range(4 * ch, len(blk) - 4 * ch + 1, 4 * ch):
            grp = [[0] * ch for _ in range(8)]
            for c in range(ch):
                for k in range(8):
                    byte = blk[q + 4 * c + k // 2]; d = (byte >> 4) if k & 1 else (byte & 15); step = STEP[index[c]]; diff = step >> 3
                    if d & 1: diff += step >> 2
                    if d & 2: diff += step >> 1
                    if d & 4: diff += step
                    pred[c] = max(-32768, min(32767, pred[c] - diff if d & 8 else pred[c] + diff)); index[c] = max(0, min(88, index[c] + INDEX[d])); grp[k][c] = pred[c]
            frames += [tuple(x) for x in grp]
    return frames


def decode(wav):
    """(16-bit little-endian PCM bytes, channels, rate) of an IMA ADPCM WAV, exactly the fact count long; None otherwise."""
    c = chunks(wav); f = ima_format(c)
    if not f: return None
    ch, rate, align = f; data = c['data']
    total = struct.unpack_from('<I', c['fact'])[0] if 'fact' in c and len(c['fact']) >= 4 else None
    if np is not None:
        full = len(data) // align; parts = []
        if full: parts.append(_decode_np(np.frombuffer(data[:full * align], np.uint8).reshape(full, align), ch))
        rest = data[full * align:]
        if len(rest) >= 4 * ch:
            g = (len(rest) - 4 * ch) // (4 * ch); parts.append(_decode_np(np.frombuffer(rest[:4 * ch * (g + 1)], np.uint8).reshape(1, -1), ch))
        pcm = np.concatenate(parts) if parts else np.zeros((0, ch), np.int16)
        if total is not None: pcm = pcm[:total]
        return pcm.astype('<i2').tobytes(), ch, rate
    frames = _decode_py(data, align, ch)
    if total is not None: frames = frames[:total]
    return b''.join(struct.pack(f'<{ch}h', *x) for x in frames), ch, rate


def loop_points(wav):
    """(first, last sample) of a looping sound ((0, -1): the whole of it), or None, as Miles.dll's LoadSample decides."""
    c = chunks(wav)
    if not c: return None
    if 'smpl' in c and len(c['smpl']) == 60:
        first, end = struct.unpack_from('<II', c['smpl'], 0x2c); return first, end - 1
    at = struct.unpack_from('<I', wav, 4)[0]
    return (0, -1) if wav[at:at + 4].lower() == b'loop' else None


def to_ogg(wav, quality=QUALITY):
    """The Ogg Vorbis file for an IMA ADPCM WAV (with its phnm chunk as the DS9PHNM comment), or None for anything else."""
    d = decode(wav)
    if d is None: return None
    pcm, ch, rate = d
    if not pcm: return None
    c = chunks(wav); meta = ['-metadata', 'DS9PHNM=' + base64.b64encode(c['phnm']).decode()] if 'phnm' in c else []
    loop = loop_points(wav)
    if loop: meta += ['-metadata', 'DS9LOOP=%d,%d' % loop]
    if os.environ.get('DS9_FFMPEG_WAV'):        # the Windows Kit's ffmpeg has no raw PCM input and no pipes: the same samples in a WAV file, the Ogg in a file
        import tempfile
        wav = b'RIFF' + struct.pack('<I', 36 + len(pcm)) + b'WAVEfmt ' + struct.pack('<IHHIIHH', 16, 1, ch, rate, rate * ch * 2, ch * 2, 16) + b'data' + struct.pack('<I', len(pcm)) + pcm
        with tempfile.TemporaryDirectory(prefix='ds9snd-') as td:
            i, o = os.path.join(td, 'in.wav'), os.path.join(td, 'out.ogg')
            open(i, 'wb').write(wav)
            r = subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', i, '-c:a', 'libvorbis', '-q:a', str(quality), *meta, '-f', 'ogg', o], capture_output=True)
            r.stdout = open(o, 'rb').read() if r.returncode == 0 and os.path.isfile(o) else b''
    else:
        r = subprocess.run(['ffmpeg', '-v', 'error', '-f', 's16le', '-ar', str(rate), '-ac', str(ch), '-i', '-', '-c:a', 'libvorbis', '-q:a', str(quality),
                            *meta, '-f', 'ogg', '-'], input=pcm, capture_output=True)
    if r.returncode or not r.stdout.startswith(b'OggS'): raise RuntimeError('ffmpeg: ' + r.stderr.decode(errors='replace')[-300:])
    return r.stdout


if __name__ == '__main__':
    out = to_ogg(open(sys.argv[1], 'rb').read())
    if out is None: sys.exit(f'{sys.argv[1]}: not an IMA ADPCM WAV')
    open(sys.argv[2], 'wb').write(out)
