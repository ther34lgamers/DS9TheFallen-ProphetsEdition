#!/usr/bin/env python3
"""The larger textures' recipes on an NVIDIA GPU (docs/TEXTURE_UPSCALING.md; docs/HD_TEXTURES.md "GPU").

  import hd_gpu; hd_gpu.enable()      # before any recipe runs, in the process that runs them (never before forking workers)

points the array code of hd_post.py, hd_bound.py, hd_eval.py and (when loaded) gen_hd.py at CuPy: `np` becomes cupy, `nd`
cupyx.scipy.ndimage (wrapped where CuPy's signature differs), LUMA a GPU array. The recipes then take and give CuPy arrays: put the
pictures on the GPU with to_gpu() and bring results back with to_host(). PIL's Lanczos and the grain's seeded noise stay on the host
(hd_post._resize, hd_post._noise), so the pictures are the same as without the GPU but for float rounding (measured: see the log).

Needs CuPy for the driver's CUDA (cupy-cuda12x for driver 560 / CUDA 12.6) in the same Python as the recipes (HD_VENV).
"""
import sys

ENABLED = False


class _ND:
    """cupyx.scipy.ndimage, with SciPy's forms where CuPy's differ: map_coordinates takes a list of coordinate arrays (CuPy wants
    one array), binary_dilation with iterations (CuPy needs brute_force)."""

    def __init__(self, cnd, cp):
        self._nd, self._cp = cnd, cp

    def __getattr__(self, name):
        return getattr(self._nd, name)

    def map_coordinates(self, a, coords, *args, **kw):
        if isinstance(coords, (list, tuple)): coords = self._cp.stack(coords)
        return self._nd.map_coordinates(a, coords, *args, **kw)

    def binary_dilation(self, a, *args, **kw):
        if kw.get("iterations", 1) != 1: kw.setdefault("brute_force", True)
        return self._nd.binary_dilation(a, *args, **kw)


def enable():
    """Switch the recipe modules to the GPU. Returns the device's name."""
    global ENABLED, cp
    import cupy as cp, cupyx.scipy.ndimage as cnd
    nd = _ND(cnd, cp)
    for name in ("hd_post", "hd_bound", "hd_eval", "gen_hd", "ds9_gen_hd"):
        m = sys.modules.get(name)
        if m is None and name in ("hd_post", "hd_bound", "hd_eval"): m = __import__(name)
        if m is None: continue
        m.np = cp
        if hasattr(m, "nd"): m.nd = nd
        if hasattr(m, "LUMA"): m.LUMA = cp.asarray(m.LUMA)
    ENABLED = True
    return cp.cuda.runtime.getDeviceProperties(0)["name"].decode()


def to_gpu(a):
    return cp.asarray(a) if ENABLED else a


def to_host(a):
    return a.get() if hasattr(a, "get") else a
