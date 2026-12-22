#!/usr/bin/env python3
"""The foldable phone's store screenshots (1398×2034): the open phone in
landscape behind, the closed one in front, each with a real capture, on the
same background, logo and headline as the other sets.

    python3 tools/store/compose_duo.py <raw-duo> <raw-iphone> <out-dir> --lang ar|en
"""
import argparse
import os
import subprocess
import tempfile

from PIL import Image

from compose_store_shots import CHROME, LOGO, ROOT, SHOTS, TEN, find, render_headline

T = os.path.join(ROOT, 'docs/brand/store/templates/iphone_duo/1398x2034')
W, H = 1398, 2034


def scene(opened, closed):
    """Both phones, transparent (the published layout's geometry)."""
    html = f'''<!doctype html><meta charset="utf-8"><style>
*{{margin:0;padding:0;box-sizing:border-box}}
body{{width:{W}px;height:{H}px;overflow:hidden;background:transparent;position:relative}}
.open{{position:absolute;right:25px;top:500px;width:1180px;height:820px;background:#151a1b;border-radius:40px;padding:14px;box-shadow:0 40px 90px rgba(0,0,0,.7),0 0 0 2px #5a6467}}
.open div{{width:100%;height:100%;border-radius:28px;background:url('file://{opened}') center/100% 100%}}
.closed{{position:absolute;left:45px;top:910px;width:490px;height:1028px;background:#151a1b;border-radius:54px;padding:16px;box-shadow:0 50px 110px rgba(0,0,0,.9),0 0 0 2.5px #5a6467}}
.closed div{{width:100%;height:100%;border-radius:40px;background:url('file://{closed}') center/cover}}
.closed i{{position:absolute;top:32px;left:50%;transform:translateX(-50%);width:110px;height:32px;border-radius:16px;background:#000}}
</style><div class="open"><div></div></div><div class="closed"><div></div><i></i></div>'''
    with tempfile.TemporaryDirectory() as d:
        src, png = os.path.join(d, 's.html'), os.path.join(d, 's.png')
        open(src, 'w', encoding='utf-8').write(html)
        subprocess.run([
            CHROME, '--headless=new', '--disable-gpu', '--hide-scrollbars',
            '--allow-file-access-from-files', '--force-device-scale-factor=1',
            '--default-background-color=00000000', f'--window-size={W},{H}',
            f'--screenshot={png}', f'file://{src}',
        ], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        return Image.open(png).convert('RGBA')


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('duo')
    ap.add_argument('phone')
    ap.add_argument('out')
    ap.add_argument('--lang', default='ar')
    a = ap.parse_args()
    bg = Image.open(os.path.join(T, 'layers/background.png')).convert('RGBA')
    logo = Image.open(LOGO).convert('RGBA')
    lh = 190
    logo = logo.resize((round(logo.width * lh / logo.height), lh), Image.Resampling.LANCZOS)
    ids = {x['id']: x for x in SHOTS}
    os.makedirs(a.out, exist_ok=True)
    for n, item in enumerate(TEN, 1):
        pair = item['pair'] if isinstance(item, dict) else (item, item)
        text = (item if isinstance(item, dict) else ids[item])[a.lang]
        opened, closed = find(a.duo, a.lang, ids[pair[0]]), find(a.phone, a.lang, ids[pair[1]])
        if not opened or not closed:
            print('missing capture for', n)
            continue
        out = bg.copy()
        out.alpha_composite(scene(os.path.abspath(opened), os.path.abspath(closed)))
        out.alpha_composite(logo, ((W - logo.width) // 2, 40))
        band = {'x': 50, 'y': 40, 'w': W - 100, 'h': 420}
        out.alpha_composite(render_headline(W, H, band, *text, a.lang, lh, 240))
        out.convert('RGB').save(os.path.join(a.out, f'{n:02d}.jpg'), quality=93)
        print('wrote', n, flush=True)


if __name__ == '__main__':
    main()
