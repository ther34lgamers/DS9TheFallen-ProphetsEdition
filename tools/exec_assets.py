#!/usr/bin/env python3
"""Point the `#exec` import lines of a package's sources (a sandbox copy) at assets recovered from the game's own compiled
package, so that 469e's UCC can rebuild it without the artists' files.

  exec_assets.py <sandbox package dir> <game's compiled package> [--sounds DIR] [--textures DIR] [--assets FILE]

With --assets (the preferred way; FILE as UCC will see it, e.g. ..\\Assets\\DS9.u): the package's assets come whole from an
asset package written by the engine itself (`ucc Engine.DS9Assets`, src/native/DS9Native). Every `#exec` line that
creates or edits an asset is commented out, and each file that had one gets `#exec OBJ LOAD FILE=<FILE> PACKAGE=<Pkg>`
instead; only the package paths of other OBJ LOAD lines and literals naming embedded groups are still adjusted.
Without it (packages whose classes are merged, like Engine), assets are re-imported one by one:

<sandbox package dir>/DS9Assets must hold the textures and sounds exported with tools/uepkg_assets.py. Per kind of line:
  TEXTURE / AUDIO / FONT IMPORT   FILE= points at the exported asset when the named file is absent (a font: its first page)
  HUDTEXTURE [IMPORT] NAME=..     (the game's own command) becomes TEXTURE IMPORT in group HudTextures; its placement values are dropped
  *.flc / *.fli files             469e cannot import FLIC: a still texture of that name (the first frame, flic_still.py; else a placeholder); literals typed FliTexture'X'
                                  become FliTexture(Texture'X') in code and Texture'X' in default values
  MESH IMPORT                     the .3d pair is written from the stored mesh when absent
  MESH C3DIMPORT                  becomes MESH IMPORT of a .3d pair (tools/c3d_to_3d.py): exact for vertex-animated meshes, one
                                  placeholder frame for skinned ones; the mesh's sequences are declared so that notifies resolve
  MESH C3D..., MESH C3DALTMESH    (C3D options) commented out: the C3D data is the converter's business
  OBJ LOAD FILE=x.utx PACKAGE=P.G a texture package embedded as a group, file absent: its textures are imported one by one from the
                                  recovered assets; procedural ones (fire, water) become placeholder stills
  OBJ LOAD FILE=                  the path becomes ..\\Sounds\\<file> or ..\\Textures\\<file> as found in --sounds / --textures
Prints one summary line.
"""
import os, re, sys
here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here); sys.path.insert(0, os.path.join(here, '..', '..', '..', 'tools'))
import uepkg, c3d, c3d_to_3d, flic_still


def main():
    a = [x for x in sys.argv[1:] if not x.startswith('--')]
    opt = lambda k: sys.argv[sys.argv.index(k) + 1] if k in sys.argv else None
    pkg, gamepkg = a[0], a[1]
    adir = os.path.join(pkg, 'DS9Assets'); os.makedirs(adir, exist_ok=True)
    assets = {f.lower(): f for f in os.listdir(adir)}
    libs = {}
    for kind, d in (('Sounds', opt('--sounds')), ('Textures', opt('--textures'))):
        if d and os.path.isdir(d):
            for f in os.listdir(d): libs.setdefault(f.lower(), f'..\\{kind}\\{f}')
    gp = uepkg.Package(gamepkg); gmesh = {}
    for x in c3d.meshes(gp): gmesh.setdefault(x['name'].lower(), x)
    n = dict(whole=0, grouprefs=0, fliliterals=0, embedded=0, procedural=0, fixed=0, meshes=0, stock=0, flics=0, missing=0, hud=0, c3dopts=0, objload=0, skinned=0); other = {}; notes = []
    kvs = lambda line: {k.upper(): v.strip('"') for k, v in re.findall(r'(\w+)\s*=\s*("[^"]*"|\S+)', line)}
    # groups of this package that came from embedded packages (`OBJ LOAD FILE=x.utx PACKAGE=<Pkg>.<Group>`), over all files
    pkgname = os.path.basename(os.path.normpath(pkg)); groups = set()
    for f in os.listdir(os.path.join(pkg, 'Classes')):
        for mm in re.finditer(r'(?im)^\s*#exec\s+OBJ\s+LOAD\b.*?\bPACKAGE\s*=\s*(\w+)\.(\w+)', open(os.path.join(pkg, 'Classes', f), encoding='latin-1').read()):
            if mm.group(1).lower() == pkgname.lower(): groups.add(mm.group(2).lower())
    done_groups = set()
    # names imported from FLIC files anywhere in the package: their objects are FliTexture in the game
    flicnames = set()
    for f in os.listdir(os.path.join(pkg, 'Classes')):
        for mm in re.finditer(r'(?im)^\s*#exec\s+(?:HUDTEXTURE|TEXTURE)\b[^\n]*', open(os.path.join(pkg, 'Classes', f), encoding='latin-1').read()):
            kv0 = kvs(mm.group(0))
            if kv0.get('FILE', '').lower().endswith(('.flc', '.fli')) and 'NAME' in kv0: flicnames.add(kv0['NAME'].lower())
    whole = opt('--assets')
    if whole: flicnames = set()                                 # the real FliTexture objects are there: no literal has to change
    for f in sorted(os.listdir(os.path.join(pkg, 'Classes'))):
        p = os.path.join(pkg, 'Classes', f); lines = open(p, encoding='latin-1', newline='').read().split('\n'); changed = False
        loaded = False
        for i, line in enumerate(lines):
            m = re.match(r'\s*#exec\s+(\w+)\s+(\w+)', line, re.I)
            if not m: continue
            kind = (m.group(1) + ' ' + m.group(2)).upper(); kv = kvs(line); eol = '\r' if line.endswith('\r') else ''
            if whole:
                base = kv.get('FILE', '').replace('\\', '/').split('/')[-1].lower()
                if kind == 'OBJ LOAD' and base in libs and not kv.get('PACKAGE', '').lower().startswith(pkgname.lower() + '.'):
                    lines[i] = re.sub(r'(FILE\s*=\s*)("[^"]*"|\S+)', lambda mm: mm.group(1) + libs[base], line, count=1, flags=re.I); changed = True; n['objload'] += 1
                    continue
                first = '' if loaded else f'#exec OBJ LOAD FILE={whole} PACKAGE={pkgname}' + eol + '\n'
                lines[i] = first + '//DS9-asset ' + line; loaded = True; changed = True; n['whole'] += 1
                continue
            if kind == 'MESH C3DIMPORT':
                x = gmesh.get(kv.get('MESH', '').lower())
                if x is None: n['missing'] += 1; notes.append(f'no mesh for: {line.strip()[:120]}'); continue
                m_ = c3d.decode(gp, x)
                if not m_.c3d:                                  # stored without C3D data after all: as a stock mesh
                    d_, a_ = c3d_to_3d.stock_3d(m_); scale, exact, nfr = None, True, m_.anim_frames
                else: d_, a_, scale, exact, nfr = c3d_to_3d.to_3d(m_)
                open(os.path.join(adir, f'{m_.name}_d.3d'), 'wb').write(d_); open(os.path.join(adir, f'{m_.name}_a.3d'), 'wb').write(a_)
                out = c3d_to_3d.exec_lines(m_.name, 'DS9Assets', scale or (1, 1, 1), nfr, lod=(m_.cls == 'LodMesh'), seqs=m_.seqs)
                lines[i] = '\n'.join(l + eol for l in out).rstrip('\r') + eol; changed = True; n['meshes'] += 1; n['skinned'] += (not exact)
                continue
            if kind.startswith('MESH C3D'):
                lines[i] = '//DS9-c3d ' + line; changed = True; n['c3dopts'] += 1; continue
            if kind == 'MESH IMPORT':
                files = [kv.get('ANIVFILE', ''), kv.get('DATAFILE', '')]
                if all(os.path.exists(os.path.join(pkg, x.replace('\\', '/'))) for x in files): continue
                x = gmesh.get(kv.get('MESH', '').lower())
                if x is None: n['missing'] += 1; notes.append(f'no mesh for: {line.strip()[:120]}'); continue
                m_ = c3d.decode(gp, x); d_, a_ = c3d_to_3d.stock_3d(m_)
                open(os.path.join(adir, f'{m_.name}_d.3d'), 'wb').write(d_); open(os.path.join(adir, f'{m_.name}_a.3d'), 'wb').write(a_)
                line = re.sub(r'(ANIVFILE\s*=\s*)\S+', lambda mm: mm.group(1) + f'DS9Assets\\{m_.name}_a.3d', line, flags=re.I)
                lines[i] = re.sub(r'(DATAFILE\s*=\s*)\S+', lambda mm: mm.group(1) + f'DS9Assets\\{m_.name}_d.3d', line, flags=re.I)
                changed = True; n['stock'] += 1; continue
            if kind == 'OBJ LOAD':
                base = kv.get('FILE', '').replace('\\', '/').split('/')[-1].lower()
                if base in libs:
                    lines[i] = re.sub(r'(FILE\s*=\s*)("[^"]*"|\S+)', lambda mm: mm.group(1) + libs[base], line, count=1, flags=re.I); changed = True; n['objload'] += 1
                elif base.endswith('.utx') and '.' not in kv.get('PACKAGE', '') and base[:-4] in groups:
                    lines[i] = '//DS9-embedded ' + line; changed = True       # the same file loaded on its own as well: the group covers it
                elif base.endswith('.utx') and '.' in kv.get('PACKAGE', '') and kv['PACKAGE'].split('.', 1)[1].lower() in done_groups:
                    lines[i] = '//DS9-embedded ' + line; changed = True       # that group has been imported by an earlier line
                elif base.endswith('.utx') and '.' in kv.get('PACKAGE', ''):
                    # a texture package loaded INTO a group of this package: the file is gone, its objects are in the game's
                    # compiled package under that group. Plain textures are re-imported; procedural ones (fire, water, ...)
                    # cannot be, and get a placeholder still texture of the same name.
                    group = kv['PACKAGE'].split('.', 1)[1]; out = []; done_groups.add(group.lower())
                    for ex in gp.exports:
                        cls = gp.class_name_of(ex['cls']); path = gp.outer_path(ex) or ''
                        if path.lower().split('.')[0] != group.lower() or not cls.endswith('Texture'): continue
                        hit = assets.get(f"{path}.{ex['name']}.pcx".lower())
                        if hit is None or cls != 'Texture':
                            any_pcx = next((v for k, v in sorted(assets.items()) if k.endswith('.pcx') and '.placeholder' not in k), None)
                            if any_pcx is None: continue
                            hit = f"{path}.{ex['name']}.placeholder.pcx"; n['procedural'] += 1
                            open(os.path.join(adir, hit), 'wb').write(open(os.path.join(adir, any_pcx), 'rb').read())
                        out.append(f"#exec TEXTURE IMPORT NAME={ex['name']} FILE=DS9Assets\\{hit} GROUP={path}" + eol)
                    lines[i] = ('//DS9-embedded ' + line.rstrip('\r') + eol + '\n' + '\n'.join(out)).rstrip('\r') + eol; changed = True; n['embedded'] += len(out)
                elif base.endswith(('.utx', '.uax')): notes.append(f'package not found: {base}')
                continue
            hud = kind.startswith('HUDTEXTURE ')
            if kind not in ('TEXTURE IMPORT', 'AUDIO IMPORT', 'FONT IMPORT') and not hud:
                if kind != 'NEW TRUETYPEFONTFACTORY' and not kind.startswith(('MESH ', 'MESHMAP ')): other[kind] = other.get(kind, 0) + 1
                continue
            if 'FILE' not in kv or 'NAME' not in kv: continue
            if hud:                                             # `#exec HUDTEXTURE NAME=X FILE=.. XP= YP= Style= Justify=`
                line = re.sub(r'#exec\s+HUDTEXTURE\s+(IMPORT\s+)?', '#exec TEXTURE IMPORT ', line, flags=re.I)
                if 'GROUP' not in kv: line = line.rstrip('\r').rstrip() + ' GROUP=HudTextures' + eol; kv['GROUP'] = 'HudTextures'
                line = re.sub(r'\s+(XP|YP|Style|Justify|XL|YL|Scale)\s*=\s*\S+', '', line, flags=re.I)
                lines[i] = line; changed = True; n['hud'] += 1
            if os.path.exists(os.path.join(pkg, kv['FILE'].replace('\\', '/'))): continue
            ext = '.wav' if kind.startswith('AUDIO') else '.pcx'
            cand = [f"{kv['GROUP']}.{kv['NAME']}{ext}"] if 'GROUP' in kv else []
            hit = next((assets[c.lower()] for c in cand + [kv['NAME'] + ext] if c.lower() in assets), None)
            if hit is None and ext == '.pcx':                   # exported with a group the line does not name
                hit = next((v for k, v in sorted(assets.items()) if k.endswith('.' + kv['NAME'].lower() + ext)), None)
            if kind == 'FONT IMPORT':                           # a font's page is exported as <Font>.Texture<N>.pcx
                pages = sorted(v for k, v in assets.items() if k.startswith(kv['NAME'].lower() + '.texture') and k.endswith('.pcx'))
                hit = pages[0] if pages else None
                if len(pages) > 1: notes.append(f"font {kv['NAME']}: {len(pages)} pages in the game's package, only the first is imported")
            if hit is None and kv['FILE'].lower().endswith(('.flc', '.fli')):
                # the FliTexture's first frame, decoded from the game's package (flic_still.py); it stays a still texture
                still = kv['NAME'] + '.flicframe.pcx'
                try: ok = flic_still.still(gp, kv['NAME'], os.path.join(adir, still))
                except Exception as e: ok = False; notes.append(f"{kv['NAME']}: first FLIC frame not decoded ({e})")
                if ok: hit = still; n['flics'] += 1; assets[still.lower()] = still
            if hit is None and kv['FILE'].lower().endswith(('.flc', '.fli')):
                src_pcx = next((v for k, v in sorted(assets.items()) if k.endswith('.pcx') and '.texture' not in k and '.placeholder' not in k), None)
                if src_pcx:
                    hit = kv['NAME'] + '.placeholder.pcx'; n['flics'] += 1
                    open(os.path.join(adir, hit), 'wb').write(open(os.path.join(adir, src_pcx), 'rb').read()); assets[hit.lower()] = hit
            if hit is None and ext == '.pcx':                   # not in the game's package under that name: a placeholder, and a note
                src_pcx = next((v for k, v in sorted(assets.items()) if k.endswith('.pcx') and '.placeholder' not in k), None)
                if src_pcx:
                    hit = kv['NAME'] + '.placeholder.pcx'; notes.append(f'no asset (placeholder): {line.strip()[:110]}')
                    open(os.path.join(adir, hit), 'wb').write(open(os.path.join(adir, src_pcx), 'rb').read()); assets[hit.lower()] = hit
            if hit is None: n['missing'] += 1; notes.append(f'no asset for: {line.strip()[:120]}'); continue
            lines[i] = re.sub(r'(FILE\s*=\s*)("[^"]*"|\S+)', lambda mm: mm.group(1) + 'DS9Assets\\' + hit, lines[i], count=1, flags=re.I); changed = True; n['fixed'] += 1
        # FLIC textures are plain placeholder textures here, so a literal typed FliTexture'X' would not resolve: in code it
        # becomes a cast of the plain literal (None until the real object is back), in default values the plain literal.
        indef = False
        for i, line in enumerate(lines):
            if re.match(r'\s*defaultproperties\b', line, re.I): indef = True
            # an object literal that names an embedded group, Texture'Group.Name': 469e's compiler takes the first part for a
            # top-level package, so the package is spelled out
            if groups and "'" in line and not line.lstrip().startswith(('#exec', '//')):
                new = re.sub(r"(\b\w+\s*')(\w+)\.(?=\w)", lambda mm: mm.group(1) + (pkgname + '.' if mm.group(2).lower() in groups else '') + mm.group(2) + '.', line)
                if new != line: lines[i] = line = new; changed = True; n['grouprefs'] += 1
            if flicnames and not indef and "texture'" in line.lower() and not line.lstrip().startswith(('#exec', '//')):
                # Texture'X' where X is a FLIC texture: assigned to FliTexture variables in the game's code
                new = re.sub(r"(?<![\w(])Texture\s*'((?:\w+\.)*(\w+))'", lambda mm: f"FliTexture(Texture'{mm.group(1)}')" if mm.group(2).lower() in flicnames else mm.group(0), line, flags=re.I)
                if new != line: lines[i] = line = new; changed = True; n['fliliterals'] += 1
            if whole:
                # the game's own code casts some literals, FliTexture( Texture'X' ); with the real object there 469e's
                # compiler calls the cast unnecessary (it types a literal by the object's class): the typed literal instead
                new = re.sub(r"\bFliTexture\s*\(\s*Texture\s*'([\w.]+)'\s*\)", r"FliTexture'\1'", line, flags=re.I)
                if new != line and not line.lstrip().startswith(('#exec', '//')): lines[i] = new; changed = True; n['fliliterals'] += 1
                continue
            if "litexture'" not in line.lower() or line.lstrip().startswith('#exec'): continue
            new = re.sub(r"\bFliTexture\s*'([\w.]+)'", (lambda mm: f"Texture'{mm.group(1)}'") if indef else (lambda mm: f"FliTexture(Texture'{mm.group(1)}')"), line, flags=re.I)
            if new != line: lines[i] = new; changed = True; n['fliliterals'] += 1
        if changed: open(p, 'w', encoding='latin-1', newline='').write('\n'.join(lines))
    for t in sorted(set(notes))[:40]: print('  ' + t)
    if whole:
        print(f"assets from {whole}: {n['whole']} #exec lines off; package paths: {n['objload']}; literals given the package name: {n['grouprefs']}"); return
    print(f"imports pointed at recovered assets: {n['fixed']}; HUD textures: {n['hud']}; stock meshes written: {n['stock']}; C3D meshes converted: {n['meshes']} "
          f"({n['skinned']} skinned placeholders); C3D option lines off: {n['c3dopts']}; FLIC placeholders: {n['flics']} ({n['fliliterals']} FliTexture literals rewritten); package paths: {n['objload']}; "
          f"textures of embedded packages: {n['embedded']} ({n['procedural']} procedural, as placeholders; {n['grouprefs']} literals given the package name); without an asset: {n['missing']}; other #exec kinds left: {other}")


if __name__ == '__main__':
    main()
