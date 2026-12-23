#!/usr/bin/env python3
"""The banners that show the app: Google Play's feature graphic (also
AppGallery's) and the Microsoft Store's two 16:9 heroes.

    python3 tools/store/compose_art.py <shots-dir> <out-dir>

The feature graphic is docs/brand/store/src/feature_graphic.html with today's
captures. No price and no «no ads» in the words: stores refuse both in art.
"""
import os
import re
import subprocess
import sys

from PIL import Image, ImageDraw

from compose_store_shots import CHROME, LOGO, ROOT, fit
from compose_videos import background, caption, device, rounded, shadow_layer

SRC = os.path.join(ROOT, 'docs/brand/store/src')
WORDS = {
    'ar': ('تبيان — القرآن الكريم', 'مصحف وتفسير وتلاوة وحفظ ومواقيت صلاة',
           ('اقرأ', 'استمع', 'احفظ', 'سمّع'), ('يعمل دون إنترنت', 'اقتراحات تتعلّم منك')),
    'en': ('Tibyan: The Holy Quran', 'Mushaf, tafsir, recitation, hifz and prayer times',
           ('Read', 'Listen', 'Memorize', 'Recite'), ('Works offline', 'Suggestions that learn from you')),
}


def feature(shots, lang, out):
    html = open(os.path.join(SRC, 'feature_graphic.html'), encoding='utf-8').read()
    html = re.sub(r"file://[^']*?/assets/fonts", f'file://{ROOT}/assets/fonts', html)
    raw = lambda n: 'file://' + os.path.join(os.path.abspath(shots), 'raw-android', f'{lang}-{n}.png')
    html = html.replace('url(mushaf.jpg)', f"url('{raw('03-mushaf')}')").replace('url(home.jpg)', f"url('{raw('01-home')}')")
    html = html.replace('background-position:center -12px', 'background-position:center 0').replace('opacity:0.85;', '')
    html = html.replace('url(logo_F6F1E8.svg)', f"url('file://{SRC}/logo_F6F1E8.svg')")
    title, sub, pills, foot = WORDS[lang]
    html = html.replace('تبيان — القرآن الكريم', title).replace('مصحف بلا إعلانات: استماع وتفسير وتسميع', sub)
    for old, new in zip(WORDS['ar'][2], pills):
        html = html.replace(f'>{old}</span>', f'>{new}</span>')
    html, n = re.subn(r'<span>✦ مجاني.*?يعمل دون إنترنت</span>', ''.join(f'<span>✦ {f}</span>' for f in foot), html, flags=re.S)
    assert n == 1
    if lang == 'en':
        # The words read from the left, in the column the Arabic ends at.
        html = html.replace('dir="rtl" lang="ar"', 'dir="ltr" lang="en"')
        html = html.replace('right:80px;top:55px;width:220px', 'left:440px;top:55px;width:220px')
        html = html.replace('right:80px;top:185px;text-align:right', 'left:440px;top:185px;text-align:left')
        html = html.replace('right:80px;top:285px;display:flex;gap:18px', 'left:440px;top:285px;display:flex;gap:10px')
        html = html.replace('right:80px;top:370px', 'left:440px;top:370px')
    src = out + '.html'
    open(src, 'w', encoding='utf-8').write(html)
    subprocess.run([CHROME, '--headless=new', '--disable-gpu', '--hide-scrollbars', '--allow-file-access-from-files',
                    '--force-device-scale-factor=1', '--window-size=1024,500', '--virtual-time-budget=3000',
                    f'--screenshot={out}', f'file://{src}'], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    os.remove(src)
    Image.open(out).convert('RGB').save(out)


def hero(shots, w, h, titled, lang, out):
    """The desktop window on the brand background; [titled] adds the logo and
    the name beside it."""
    c = background(w, h)
    shot = Image.open(os.path.join(shots, 'raw-desktop', f'{lang}-01-home.png')).convert('RGBA')
    ww = round(w * (0.52 if titled else 0.56))
    shot = shot.resize((ww, round(ww * shot.height / shot.width)), Image.Resampling.LANCZOS)
    x, y = round(w * 0.95) - ww, (h - shot.height) // 2 if titled else round(h * 0.12)
    m = rounded(shot.size, round(w * 0.006))
    c.alpha_composite(shadow_layer((w, h), [(m, (x, y), round(w * 0.018), 140)]))
    c.paste(shot, (x, y), m)
    ImageDraw.Draw(c).rounded_rectangle((x, y, x + ww - 1, y + shot.height - 1), round(w * 0.006), outline=(90, 120, 112, 255))
    if titled:
        logo = Image.open(LOGO).convert('RGBA')
        lw = round(w * 0.24)
        logo = logo.resize((lw, round(logo.height * lw / logo.width)), Image.Resampling.LANCZOS)
        col = round(w * 0.22)
        y0 = round(h * 0.25)
        c.alpha_composite(logo, (col - lw // 2, y0))
        for text, size, top in (('تبيان - القرآن الكريم', 0.062, 0.03), ('Tibyan - The Holy Quran', 0.04, 0.14)):
            layer = out + '.t.png'
            caption(text, w, h, 'ar' if size > .05 else 'en', round(h * size),
                    (col - round(w * .2), y0 + logo.height + round(h * top), round(w * .4), round(h * .1)), layer)
            c.alpha_composite(Image.open(layer).convert('RGBA'))
            os.remove(layer)
            os.remove(layer + '.html')
    c.convert('RGB').save(out)


def cover(shots, lang, out, w=960, h=720):
    """AppGallery's 4:3 video cover: the phone, the logo and the name."""
    c = background(w, h)
    frame, _, _ = device('android_phone/1080x1920', 1)
    frame, mask, (sx, sy, sw, sh) = device('android_phone/1080x1920', h * 0.88 / frame.height)
    x, y = (round(w * .07) if lang == 'ar' else round(w * .93) - frame.width), (h - frame.height) // 2
    whole = Image.new('L', frame.size, 0)
    whole.paste(frame.getchannel('A'))
    whole.paste(mask, (sx, sy), mask)
    c.alpha_composite(shadow_layer((w, h), [(whole, (x, y), 24, 140)]))
    shot = Image.open(os.path.join(shots, 'raw-android', f'{lang}-01-home.png')).convert('RGB')
    c.paste(fit(shot, sw, sh), (x + sx, y + sy), mask)
    c.alpha_composite(frame, (x, y))
    col = round(w * (.7 if lang == 'ar' else .3))
    logo = Image.open(LOGO).convert('RGBA')
    lw = round(w * .34)
    logo = logo.resize((lw, round(logo.height * lw / logo.width)), Image.Resampling.LANCZOS)
    c.alpha_composite(logo, (col - lw // 2, round(h * .2)))
    layer = out + '.t.png'
    caption(WORDS[lang][0], w, h, lang, 40, (col - round(w * .24), round(h * .22) + logo.height, round(w * .48), 130), layer)
    c.alpha_composite(Image.open(layer).convert('RGBA'))
    os.remove(layer)
    os.remove(layer + '.html')
    c.convert('RGB').save(out, quality=92)


def main():
    shots, out = sys.argv[1:3]
    os.makedirs(out, exist_ok=True)
    p = lambda n: os.path.join(out, n)
    for lang in ('ar', 'en'):
        feature(shots, lang, p(f'feature-1024x500-{lang}.png'))
        cover(shots, lang, p(f'cover-960x720-{lang}.jpg'))
        hero(shots, 1920, 1080, True, lang, p(f'titled-hero-1920x1080-{lang}.png'))
        for w, h in ((1920, 1080), (3840, 2160)):
            hero(shots, w, h, False, lang, p(f'superhero-16x9-{w}x{h}-{lang}.png'))


if __name__ == '__main__':
    main()
