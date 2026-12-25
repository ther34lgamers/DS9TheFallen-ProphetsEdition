#!/usr/bin/env python3
"""DS9 The Fallen larger textures: a fidelity-trained upscaling model over gen_hd.py's exported pictures, on a CUDA GPU with PyTorch.
Stands alone (no other file of the repository is needed): copy it to the GPU machine with the pictures. docs/TEXTURE_DETAIL.md.

  hd_torch.py <in dir> [<in dir> ...] --out <dir> [--x4 <model.pth>] --x2 <model.pth> [--tile 192] [--limit N] [--only FILE] [--cpu]

--down N: the result reduced N times (block means) before it is written: with gen_hd.py bil2's pictures (bilinear 2x) and --down 2
the chain bilinear 2x -> model 2x -> reduced 2x, a net 2x.
--chain N: on the exported pictures themselves (<work>/in/...), N rounds of that chain, each a net 2x: --chain 3 gives 8x.
With --x4 alone only the 4x model runs (the recipes' model, RealESRGAN_x4plus.pth, over <work>/in: gen_hd.py finish --source recipe
--model-dir <the result folder>).
Without --x4 only the 2x model runs: for pictures that are 4x already (gen_hd.py base4 -> <work>/in4base, the non-neural base).

Every <id>.png of the in folders (gen_hd.py export: <work>/in/light, <work>/in/heavy) is enlarged 4x by the first model and 2x by
the second, in tiles with 16 pixels of overlap (6 GB of GPU memory: --tile 192; less memory: 128), and written as <out>/<id>.png.
Pictures already there are skipped, so a stopped run goes on where it was. --limit N: the first N only (a trial).
--only FILE: only the ids listed in FILE (one per line, as 00042 or 42).
Models: any that spandrel loads; meant are the "classical" ones trained on plain reduction (SwinIR-M classical SR x4 and x2),
which sharpen what is there and do not repaint it.
"""
import argparse, os, sys, time
import numpy as np
import torch
from PIL import Image
from spandrel import ImageModelDescriptor, ModelLoader

Image.MAX_IMAGE_PIXELS = None
BF16 = False      # --bf16: models without half precision (DAT, PLKSR) in bfloat16 autocast on the GPU


def load(path, dev, half):
    m = ModelLoader().load_from_file(path)
    if not isinstance(m, ImageModelDescriptor): sys.exit(f"{path}: not a picture-to-picture model")
    m.to(dev).eval()
    if half and m.supports_half: m.model.half()
    return m


@torch.inference_mode()
def run(m, a, tile, dev, half):
    """a: (H, W, 3) float32 0..1 -> (H*s, W*s, 3). Tiles of `tile` pixels, 16 of overlap, blended with a ramp; each tile padded
    (reflected) to a multiple of 64 so that window-based models take it."""
    s = m.scale; H, W = a.shape[:2]; ov = 16; out = np.zeros((H * s, W * s, 3), np.float32); wsum = np.zeros((H * s, W * s, 1), np.float32)
    step = max(tile - 2 * ov, 32)
    for y in range(0, H, step):
        for x in range(0, W, step):
            y0, x0 = max(y - ov, 0), max(x - ov, 0); y1, x1 = min(y + step + ov, H), min(x + step + ov, W)
            t = a[y0:y1, x0:x1]; h, w = t.shape[:2]; ph, pw = (-h) % 64, (-w) % 64
            t = np.pad(t, ((0, ph), (0, pw), (0, 0)), mode="reflect" if min(h, w) > max(ph, pw) else "edge")
            v = torch.from_numpy(np.ascontiguousarray(t.transpose(2, 0, 1)))[None].to(dev)
            v = v.half() if half and m.supports_half else v
            if BF16 and not (half and m.supports_half) and dev.type == "cuda":
                with torch.autocast("cuda", dtype=torch.bfloat16): r = m.model(v)
            else: r = m.model(v)
            r = r.float().clamp(0, 1)[0].permute(1, 2, 0).cpu().numpy()[:h * s, :w * s]
            ramp = lambda n, lo, hi: np.minimum(np.minimum(np.arange(n) + 1, n - np.arange(n)) / (ov * s), 1.0) if (lo or hi) else np.ones(n)
            wy = np.ones(h * s, np.float32); wx = np.ones(w * s, np.float32)
            if y0 > 0: wy[:ov * s] = (np.arange(ov * s) + 1) / (ov * s)
            if y1 < H: wy[-ov * s:] = np.minimum(wy[-ov * s:], (ov * s - np.arange(ov * s)) / (ov * s))
            if x0 > 0: wx[:ov * s] = (np.arange(ov * s) + 1) / (ov * s)
            if x1 < W: wx[-ov * s:] = np.minimum(wx[-ov * s:], (ov * s - np.arange(ov * s)) / (ov * s))
            wt = (wy[:, None] * wx[None, :])[..., None]
            out[y0 * s:y1 * s, x0 * s:x1 * s] += r * wt; wsum[y0 * s:y1 * s, x0 * s:x1 * s] += wt
    return out / np.maximum(wsum, 1e-6)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("inputs", nargs="+"); ap.add_argument("--out", required=True); ap.add_argument("--x4"); ap.add_argument("--x2")
    ap.add_argument("--tile", type=int, default=192); ap.add_argument("--limit", type=int, default=0); ap.add_argument("--only"); ap.add_argument("--cpu", action="store_true"); ap.add_argument("--down", type=int, default=1); ap.add_argument("--chain", type=int, default=0)
    ap.add_argument("--bf16", action="store_true", help="models without half precision in bfloat16 (Ampere and newer: faster, slightly different)")
    ap.add_argument("--no-tf32", action="store_true", help="full-precision matrix products (TF32 is on by default for the models that run in float32)")
    a = ap.parse_args()
    global BF16; BF16 = a.bf16
    dev = torch.device("cpu" if a.cpu or not torch.cuda.is_available() else "cuda"); half = dev.type == "cuda"
    torch.backends.cudnn.benchmark = True                    # tiles come in few sizes: cuDNN picks its fastest kernels for each once
    torch.backends.cuda.matmul.allow_tf32 = torch.backends.cudnn.allow_tf32 = not a.no_tf32
    print("device:", torch.cuda.get_device_name(0) if dev.type == "cuda" else "CPU (slow)", flush=True)
    files = sorted((f, os.path.join(d, f)) for d in a.inputs for f in os.listdir(d) if f.endswith(".png"))
    if a.only:
        want = {f"{int(l):05d}.png" for l in open(a.only).read().split()}; files = [x for x in files if x[0] in want]
    if a.limit: files = files[:a.limit]
    os.makedirs(a.out, exist_ok=True); todo = [x for x in files if not os.path.exists(os.path.join(a.out, x[0]))]
    print(f"{len(files)} pictures, {len(todo)} to do", flush=True)
    if not todo: return
    if not a.x4 and not a.x2: sys.exit("name a model: --x4 <file> and/or --x2 <file>")
    m4, m2 = load(a.x4, dev, half) if a.x4 else None, load(a.x2, dev, half) if a.x2 else None
    if (m4 and m4.scale != 4) or (m2 and m2.scale != 2): sys.exit("--x4 must be a 4x model and --x2 a 2x model")
    if a.chain and not m2: sys.exit("--chain needs --x2")
    t0 = time.time(); px = 0
    import concurrent.futures
    saver = concurrent.futures.ThreadPoolExecutor(2); saving = []      # PNG writing beside the GPU's next picture (PIL lets go of the GIL)

    def save(r, f):
        tmp = os.path.join(a.out, f + ".tmp"); Image.fromarray((r * 255 + 0.5).astype(np.uint8)).save(tmp, "PNG", compress_level=3); os.replace(tmp, os.path.join(a.out, f))
    for n, (f, path) in enumerate(todo):
        im = np.asarray(Image.open(path).convert("RGB"), np.float32) / 255
        try:
            if a.chain:                                      # rounds of: bilinear 2x -> the 2x model -> reduced 2x (block means): 2x each
                r = im
                for _ in range(a.chain):
                    b = np.stack([np.asarray(Image.fromarray(np.ascontiguousarray(r[..., c]), "F").resize((r.shape[1] * 2, r.shape[0] * 2), Image.BILINEAR)) for c in range(3)], -1)
                    b = run(m2, np.clip(b, 0, 1).astype(np.float32), a.tile, dev, half)
                    r = b.reshape(b.shape[0] // 2, 2, b.shape[1] // 2, 2, 3).mean((1, 3))
            else:
                r = run(m4, im, a.tile, dev, half) if m4 else im
                if m2: r = run(m2, r, a.tile, dev, half)
        except torch.cuda.OutOfMemoryError: sys.exit(f"out of GPU memory at {f}: run again with a smaller --tile (it goes on where it stopped)")
        if a.down > 1:                                       # reduced by a whole factor: the mean of each block
            d = a.down; r = r[:r.shape[0] // d * d, :r.shape[1] // d * d].reshape(r.shape[0] // d, d, r.shape[1] // d, d, 3).mean((1, 3))
        saving.append(saver.submit(save, r, f))
        for x in [x for x in saving if x.done()]: x.result()          # (a failed write stops the run)
        saving = [x for x in saving if not x.done()]
        while len(saving) > 4: saving.pop(0).result()
        px += im.shape[0] * im.shape[1]
        if (n + 1) % 20 == 0 or n + 1 == len(todo):
            el = time.time() - t0; left = sum(os.path.getsize(p) for _, p in todo[n + 1:]) / max(sum(os.path.getsize(p) for _, p in todo[:n + 1]), 1) * el
            print(f"{n + 1} of {len(todo)}, {el:.0f} s, about {left / 60:.0f} min left", flush=True)
    for x in saving: x.result()
    saver.shutdown()


if __name__ == "__main__":
    main()
