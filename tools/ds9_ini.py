#!/usr/bin/env python3
"""The game's own settings file (system/Default.ini) made usable by 469e: the 2000-era drivers swapped for what 469e has
and the server actors of packages it lacks (IpServer, UWeb) dropped. Used by scripts/game-test.sh (desktop) and
scripts/android-data.sh (the Android data folder; the app then sets the render device it uses) and scripts/windows-package.sh
(--client WinDrv.WindowsClient).

  ds9_ini.py <game Default.ini> <out ini> [--render <Package.Class>] [--client <Package.Class>]
      (defaults: render device OpenGLDrv.OpenGLRenderDevice, viewport manager SDLDrv.SDLClient)
"""
import argparse, re


def convert(text, render, client='SDLDrv.SDLClient'):
    sub = {'GameRenderDevice': render, 'WindowedRenderDevice': render, 'RenderDevice': render,
           'AudioDevice': 'ALAudio.ALAudioSubsystem', 'ViewportManager': client}
    if client.startswith('WinDrv.'):           # Windows: no first-run wizard (it would pick UT's drivers), 32-bit colour, a window of 1280x720
        sub.update(FirstRun='469', WindowedColorBits='32', FullscreenColorBits='32', WindowedViewportX='1280', WindowedViewportY='720')
    out = []
    for l in text.replace('\r\n', '\n').split('\n'):
        m = re.match(r'(\w+)=', l)
        if m and m.group(1) in sub: l = f'{m.group(1)}={sub[m.group(1)]}'
        if re.match(r'ServerActors=(IpServer|UWeb)\.', l): continue
        out.append(l)
    return ('\r\n' if client.startswith('WinDrv.') else '\n').join(out)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('src'); ap.add_argument('dst'); ap.add_argument('--render', default='OpenGLDrv.OpenGLRenderDevice')
    ap.add_argument('--client', default='SDLDrv.SDLClient')
    a = ap.parse_args()
    t = open(a.src, encoding='latin-1').read()
    open(a.dst, 'w', encoding='latin-1', newline='').write(convert(t, a.render, a.client))


if __name__ == '__main__':
    main()
