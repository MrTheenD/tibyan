#!/usr/bin/env python3
"""Builds the store videos and the site's hero from the scenes recorded by
record.sh.

    python3 tools/store/compose_videos.py <kind> <recordings> <lang> <out>

<recordings>/<lang>/<scene>.mp4

preview-phone 886×1920, preview-tablet 1600×1200, preview-desktop 1920×1080:
  the app's own picture only (Apple's rule), under 30 s, H.264, silent track.
trailer-desktop 1920×1080: a plain window on the brand background, captions.
trailer-phone 1920×1080, intro-phone 1080×1920: the phone with captions.
hero (the recordings of the desktop, then --phone those of the phone):
  a window with a phone in front on a transparent ground, WebM and HEVC.

No sound in any of them: no music, and no recitation cut in the middle.
"""
import argparse
import json
import os
import subprocess
import tempfile
from concurrent.futures import ThreadPoolExecutor

from PIL import Image, ImageDraw, ImageFilter

from compose_store_shots import CHROME, FONT, LOGO, ROOT

T = os.path.join(ROOT, 'docs/brand/store/templates')
FPS = 30
# Scene: seconds used, then its caption.
SCENES = {
    'home': (3.6, 'رفيقك اليومي مع القرآن', 'Your daily Quran companion'),
    'suggest': (3.4, 'اقتراحات تتعلّم منك', 'Suggestions that learn from you'),
    'mushaf': (4.0, 'تصفّح كالمصحف المطبوع', 'Pages that turn like the printed mushaf'),
    'listen': (4.0, 'استمع والكلمة تضيء أمامك', 'Listen as each word lights up'),
    'tafsir': (3.2, 'افهم ما تقرأ', 'Understand what you read'),
    'memorize': (3.2, 'احفظ وراجع', 'Memorize and review'),
    'prayer': (2.0, 'مواقيت الصلاة بحسب موقعك', 'Prayer times for your location'),
    'adhan': (3.0, 'أذان بصوت من تختار', 'The adhan in the voice you choose'),
    'adhkar': (3.0, 'مكتبة الأذكار', 'The adhkar library'),
    'qibla': (3.0, 'بوصلة ترشدك إلى القبلة', 'A compass that finds the qibla'),
    'tasbih': (3.2, 'مسبحة ثلاثية الأبعاد', 'A 3D misbaha'),
}
PLANS = {
    'preview-phone': ['home', 'suggest', 'mushaf', 'listen', 'memorize', 'adhan', 'qibla', 'tasbih'],
    'preview-tablet': ['home', 'suggest', 'mushaf', 'listen', 'tafsir', 'memorize', 'adhan', 'tasbih'],
    'preview-desktop': ['home', 'suggest', 'mushaf', 'listen', 'tafsir', 'memorize', 'adhan', 'tasbih'],
    'trailer-desktop': ['home', 'suggest', 'mushaf', 'listen', 'tafsir', 'memorize', 'prayer', 'adhan', 'adhkar', 'tasbih'],
    'trailer-phone': list(SCENES),
    'intro-phone': list(SCENES),
    'hero': ['home', 'suggest', 'mushaf', 'listen', 'adhan', 'tasbih'],
}
X264 = ['-c:v', 'libx264', '-preset', 'medium', '-crf', '17', '-pix_fmt', 'yuv420p',
        '-profile:v', 'high', '-level', '4.0', '-r', str(FPS)]


def ff(*args):
    subprocess.run(['ffmpeg', '-y', '-v', 'error', *map(str, args)], check=True)


def recording(folder, lang):
    """{scene: (its file, its seconds)}"""
    out = {}
    for n in SCENES:
        f = os.path.join(folder, lang, n + '.mp4')
        if os.path.exists(f):
            out[n] = (f, float(subprocess.check_output(
                ['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', f])))
    return out


def cut(rec, scene, seconds, out, size):
    """The first [seconds] of a scene, filling [size]."""
    video, length = rec[scene]
    seconds = round(min(seconds, length - 0.1) * FPS) / FPS
    ff('-ss', '0.1', '-i', video, '-t', f'{seconds:.3f}', '-an',
       '-vf', f'fps={FPS},scale={size[0]}:{size[1]}:force_original_aspect_ratio=increase:flags=lanczos,crop={size[0]}:{size[1]},setsar=1',
       '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '10', '-pix_fmt', 'yuv420p', out)
    return seconds


def caption(text, w, h, lang, size, box, out):
    """A caption centred in [box] (x, y, w, h) on a transparent w×h layer."""
    x, y, bw, bh = box
    rtl = 'rtl' if lang == 'ar' else 'ltr'
    html = f'''<!doctype html><meta charset="utf-8"><style>
@font-face{{font-family:Changa;src:url('file://{FONT}');font-weight:200 800}}
*{{margin:0}}body{{width:{w}px;height:{h}px;overflow:hidden;background:transparent}}
div{{position:absolute;left:{x}px;top:{y}px;width:{bw}px;height:{bh}px;display:flex;align-items:center;justify-content:center;text-align:center;
font:700 {size}px/1.35 Changa;color:#ECC87D;text-shadow:0 3px 12px rgba(0,0,0,.4);text-wrap:balance}}</style><div dir="{rtl}">{text}</div>'''
    src = out + '.html'
    open(src, 'w', encoding='utf-8').write(html)
    subprocess.run([CHROME, '--headless=new', '--disable-gpu', '--hide-scrollbars',
                    '--allow-file-access-from-files', '--force-device-scale-factor=1',
                    '--default-background-color=00000000', f'--window-size={w},{h}',
                    '--virtual-time-budget=2000', f'--screenshot={out}', f'file://{src}'],
                   check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def join(parts, out, extra=()):
    """The parts one after the other, with a silent stereo track."""
    with tempfile.NamedTemporaryFile('w', suffix='.txt', delete=False) as f:
        f.writelines(f"file '{p}'\n" for p in parts)
    ff('-f', 'concat', '-safe', '0', '-i', f.name, '-f', 'lavfi', '-i', 'anullsrc=r=48000:cl=stereo',
       '-shortest', *X264, *extra, '-c:a', 'aac', '-b:a', '128k', '-movflags', '+faststart', out)
    os.unlink(f.name)


def rounded(size, r):
    m = Image.new('L', size, 0)
    ImageDraw.Draw(m).rounded_rectangle((0, 0, size[0] - 1, size[1] - 1), r, fill=255)
    return m


def device(template, scale):
    """The template's phone cut out: (frame, mask, screen box) at [scale]."""
    d = os.path.join(T, template)
    sc = json.load(open(os.path.join(d, 'screen.json')))['screen']
    frame = Image.open(os.path.join(d, 'layers/frame.png')).convert('RGBA')
    mask = Image.open(os.path.join(d, 'layers/screen_mask.png')).convert('RGBA').getchannel('A')
    box = Image.merge('RGBA', [mask] * 3 + [mask]).getbbox()
    fb = frame.getchannel('A').point(lambda v: 255 if v > 200 else 0).getbbox() or box
    box = (min(box[0], fb[0]), min(box[1], fb[1]), max(box[2], fb[2]), max(box[3], fb[3]))
    size = (round((box[2] - box[0]) * scale) // 2 * 2, round((box[3] - box[1]) * scale) // 2 * 2)
    fr = frame.crop(box).resize(size, Image.Resampling.LANCZOS)
    ma = mask.crop(box).resize(size, Image.Resampling.LANCZOS)
    x, y = round((sc['x'] - box[0]) * scale), round((sc['y'] - box[1]) * scale)
    w, h = round(sc['w'] * scale) // 2 * 2 + 2, round(sc['h'] * scale) // 2 * 2 + 2
    return fr, ma.crop((x, y, x + w, y + h)), (x, y, w, h)


def shadow_layer(size, items):
    out = Image.new('RGBA', size, (0, 0, 0, 0))
    for mask, (x, y), blur, alpha in items:
        s = Image.new('RGBA', size, (0, 0, 0, 0))
        s.paste((0, 0, 0, alpha), (x, y + blur // 2), mask)
        out.alpha_composite(s.filter(ImageFilter.GaussianBlur(blur)))
    return out


def background(w, h):
    bg = Image.open(os.path.join(T, 'mac/2880x1800/layers/background.png')).convert('RGBA')
    r = max(w / bg.width, h / bg.height)
    bg = bg.resize((round(bg.width * r), round(bg.height * r)), Image.Resampling.LANCZOS)
    return bg.crop(((bg.width - w) // 2, (bg.height - h) // 2, (bg.width + w) // 2, (bg.height + h) // 2))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('kind', choices=list(PLANS))
    ap.add_argument('recordings')
    ap.add_argument('lang')
    ap.add_argument('out')
    ap.add_argument('--phone', help='the phone recordings (hero)')
    a = ap.parse_args()
    rec = recording(a.recordings, a.lang)
    plan = [s for s in PLANS[a.kind] if s in rec]
    os.makedirs(os.path.dirname(os.path.abspath(a.out)), exist_ok=True)
    cap = {s: SCENES[s][1 if a.lang == 'ar' else 2] for s in plan}
    with tempfile.TemporaryDirectory() as d:
        p = lambda n: os.path.join(d, n)
        parts = []
        if a.kind.startswith('preview'):
            size = {'phone': (886, 1920), 'tablet': (1600, 1200), 'desktop': (1920, 1080)}[a.kind[8:]]
            for s in plan:
                cut(rec, s, SCENES[s][0], p(s + '.mp4'), size)
                parts.append(p(s + '.mp4'))
            join(parts, a.out)
        elif a.kind == 'hero':
            hero(a, rec, plan, d)
        else:
            W, H = (1080, 1920) if a.kind == 'intro-phone' else (1920, 1080)
            bg = background(W, H)
            logo = Image.open(LOGO).convert('RGBA')
            if a.kind == 'trailer-desktop':
                ww, wh = 1568, 882
                x, y = (W - ww) // 2, 158
                mask, frame, fx, fy = rounded((ww, wh), 12), None, x, y
                bg.alpha_composite(shadow_layer((W, H), [(mask, (x, y), 40, 130)]))
                size, box = 60, (240, 20, W - 480, 124)
                lh = 116
                lpos = lambda lw: (W - lw - 36, 24)
            else:
                scale = 0.9 if a.kind == 'intro-phone' else 0.66
                fr, mask, (sx, sy, ww, wh) = device('android_phone/1080x1920', 1)
                want = 1420 if a.kind == 'intro-phone' else 980
                scale = want / fr.height
                frame, mask, (sx, sy, ww, wh) = device('android_phone/1080x1920', scale)
                if a.kind == 'intro-phone':
                    fx, fy = (W - frame.width) // 2, 440
                    size, box, lh = 66, (60, 250, W - 120, 170), 190
                    lpos = lambda lw: ((W - lw) // 2, 50)
                else:
                    fx, fy = (300 if a.lang == 'ar' else W - 300 - frame.width), (H - frame.height) // 2
                    tx = 910 if a.lang == 'ar' else 40
                    size, box, lh = 76, (tx, 480, 960, 260), 230
                    lpos = lambda lw: (tx + (960 - lw) // 2, 230)
                x, y = fx + sx, fy + sy
                whole = Image.new('L', frame.size, 0)
                whole.paste(frame.getchannel('A'))
                whole.paste(mask, (sx, sy), mask)
                bg.alpha_composite(shadow_layer((W, H), [(whole, (fx, fy), 40, 130)]))
            logo = logo.resize((round(logo.width * lh / logo.height), lh), Image.Resampling.LANCZOS)
            bg.alpha_composite(logo, lpos(logo.width))
            bg.convert('RGB').save(p('bg.png'))
            mask.save(p('mask.png'))
            top = Image.new('RGBA', (W, H), (0, 0, 0, 0))
            if frame:
                top.alpha_composite(frame, (fx, fy))
            top.save(p('top.png'))

            def one(s):
                n = cut(rec, s, SCENES[s][0], p(s + '.mp4'), (ww, wh))
                caption(cap[s], W, H, a.lang, size, box, p(s + '.png'))
                ff('-loop', 1, '-i', p('bg.png'), '-i', p(s + '.mp4'), '-loop', 1, '-i', p('mask.png'),
                   '-loop', 1, '-i', p('top.png'), '-loop', 1, '-i', p(s + '.png'), '-filter_complex',
                   f'[2]format=gray[m];[1][m]alphamerge,fade=in:d=0.25:alpha=1,fade=out:st={n - .25:.3f}:d=0.25:alpha=1[s];'
                   f'[4]format=rgba,fade=in:d=0.3:alpha=1,fade=out:st={n - .3:.3f}:d=0.3:alpha=1[c];'
                   f'[0][s]overlay={x}:{y}[a];[a][3]overlay=0:0[b];[b][c]overlay=0:0,format=yuv420p',
                   '-t', f'{n:.3f}', *X264, p('o_' + s + '.mp4'))
                return p('o_' + s + '.mp4')

            with ThreadPoolExecutor(4) as pool:
                parts = list(pool.map(one, plan))
            join(parts, a.out)
    print('wrote', a.out)


def hero(a, rec, plan, d):
    """A window with a phone in front, on nothing."""
    p = lambda n: os.path.join(d, n)
    phone = recording(a.phone, a.lang)
    W, H = 1280, 860
    ww, wh = 1104, 622
    frame, pm, (sx, sy, pw, ph) = device('android_phone/1080x1920', 1)
    frame, pm, (sx, sy, pw, ph) = device('android_phone/1080x1920', 700 / frame.height)
    wx, wy = (W - ww - 8, 40) if a.lang == 'ar' else (8, 40)
    fx, fy = (24 if a.lang == 'ar' else W - frame.width - 24), H - frame.height - 40
    wm = rounded((ww, wh), 12)
    whole = Image.new('L', frame.size, 0)
    whole.paste(frame.getchannel('A'))
    whole.paste(pm, (sx, sy), pm)
    base = shadow_layer((W, H), [(wm, (wx, wy), 26, 120)])
    base.save(p('base.png'))
    mid = shadow_layer((W, H), [(whole, (fx, fy), 26, 150)])
    mid.save(p('mid.png'))
    top = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    top.alpha_composite(frame, (fx, fy))
    top.save(p('top.png'))
    wm.save(p('wm.png'))
    pm.save(p('pm.png'))
    parts = []
    for s in plan:
        if s not in phone:
            continue
        n = min(SCENES[s][0], rec[s][1] - .1, phone[s][1] - .1)
        cut(rec, s, n, p('w.mp4'), (ww, wh))
        cut(phone, s, n, p('p.mp4'), (pw, ph))
        fade = f'fade=in:d=0.25,fade=out:st={n - .25:.3f}:d=0.25'
        ff('-loop', 1, '-i', p('base.png'), '-i', p('w.mp4'), '-loop', 1, '-i', p('wm.png'),
           '-loop', 1, '-i', p('mid.png'), '-i', p('p.mp4'), '-loop', 1, '-i', p('pm.png'),
           '-loop', 1, '-i', p('top.png'), '-filter_complex',
           f'[2]format=gray[a];[1]{fade}[b];[b][a]alphamerge[w];[5]format=gray[c];[4]{fade}[e];[e][c]alphamerge[q];'
           f'[0]format=rgba[z];[z][w]overlay={wx}:{wy}:format=auto[1a];[1a][3]overlay=0:0:format=auto[2a];'
           f'[2a][q]overlay={fx + sx}:{fy + sy}:format=auto[3a];[3a][6]overlay=0:0:format=auto,format=yuva444p10le',
           '-t', f'{n:.3f}', '-r', FPS, '-c:v', 'prores_ks', '-profile:v', '4', p(s + '.mov'))
        parts.append(p(s + '.mov'))
    with open(p('l.txt'), 'w') as f:
        f.writelines(f"file '{x}'\n" for x in parts)
    ff('-f', 'concat', '-safe', '0', '-i', p('l.txt'), '-c', 'copy', p('all.mov'))
    ff('-i', p('all.mov'), '-c:v', 'libvpx-vp9', '-pix_fmt', 'yuva420p', '-b:v', '0', '-crf', '36',
       '-row-mt', '1', '-threads', '6', '-cpu-used', '3', '-an', a.out + '.webm')
    ff('-i', p('all.mov'), '-c:v', 'hevc_videotoolbox', '-alpha_quality', '0.8', '-b:v', '1500k',
       '-tag:v', 'hvc1', '-pix_fmt', 'bgra', '-movflags', '+faststart', '-an', a.out + '.mp4')
    ff('-ss', '1.5', '-i', p('all.mov'), '-frames:v', '1', '-pix_fmt', 'rgba', p('poster.png'))
    Image.open(p('poster.png')).save(a.out + '.webp', quality=82)


if __name__ == '__main__':
    main()
