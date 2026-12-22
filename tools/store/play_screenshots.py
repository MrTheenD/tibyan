#!/usr/bin/env python3
"""Replaces the Google Play phone (or tablet) screenshots of each listing
language through the Play Developer API, with the service account's key.

    python3 tools/store/play_screenshots.py --check
    python3 tools/store/play_screenshots.py --type phoneScreenshots \
        --dir ar=<out>/play-phone/ar --dir en-US=<out>/play-phone/en \
        --pick 01,02,03,04,05,06,08,09
    python3 tools/store/play_screenshots.py --sets <shots>/sets --art <shots>/art

--sets and --art replace the phone, 7" and 10" images and the feature graphic
of both languages in one edit.
--check only lists what each listing has now (the edit is then deleted).
Otherwise every listed language loses its screenshots of that type and gets
the picked images (Play takes 2 to 8), in order, and the edit is committed.
"""
import argparse
import os
import sys
import urllib.parse

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..'))
from play_upload import API, KEY, PACKAGE, UPLOAD, call, token  # noqa: E402

TYPES = ('phoneScreenshots', 'sevenInchScreenshots', 'tenInchScreenshots',
         'wearScreenshots')


SETS = {'phoneScreenshots': 'play-phone', 'sevenInchScreenshots': 'play-tab7',
        'tenInchScreenshots': 'play-tab10'}


def replace(tok, edit, lang, kind, files):
    call('DELETE', f'{API}/{PACKAGE}/edits/{edit}/listings/{lang}/{kind}', tok)
    for f in files:
        mime = 'image/png' if f.endswith('.png') else 'image/jpeg'
        call('POST', f'{UPLOAD}/{PACKAGE}/edits/{edit}/listings/{lang}/{kind}?uploadType=media',
             tok, data=open(f, 'rb').read(), headers={'Content-Type': mime})
    print(f'  {lang} {kind}: {len(files)}', flush=True)


def everything(tok, sets, art):
    plan = []
    for lang in ('ar', 'en-US'):
        for kind, folder in SETS.items():
            d = os.path.join(sets, folder, lang[:2])
            files = sorted(os.path.join(d, f) for f in os.listdir(d))
            if len(files) != 8:
                sys.exit(f'{d}: {len(files)} images, not 8; nothing changed')
            plan.append((lang, kind, files))
        graphic = os.path.join(art, f'feature-1024x500-{lang[:2]}.png')
        if not os.path.exists(graphic):
            sys.exit(f'missing {graphic}; nothing changed')
        plan.append((lang, 'featureGraphic', [graphic]))
    edit = call('POST', f'{API}/{PACKAGE}/edits', tok, body={})['id']
    for lang, kind, files in plan:
        replace(tok, edit, lang, kind, files)
    e = f'{API}/{PACKAGE}/edits/{edit}'
    call('POST', f'{e}:validate', tok)
    call('POST', f'{e}:commit', tok)
    print('committed')


def main():
    p = argparse.ArgumentParser()
    p.add_argument('--check', action='store_true')
    p.add_argument('--type', default='phoneScreenshots', choices=TYPES)
    p.add_argument('--dir', action='append', default=[],
                   help='language=folder, e.g. ar=out/play-phone/ar')
    p.add_argument('--pick', default='', help='image names without the extension, in order')
    p.add_argument('--ext', default='jpg', choices=('jpg', 'png'))
    p.add_argument('--key', default=KEY)
    p.add_argument('--sets')
    p.add_argument('--art')
    a = p.parse_args()
    mime = 'image/png' if a.ext == 'png' else 'image/jpeg'

    tok = token(a.key)
    if a.sets:
        if not a.art:
            sys.exit('--sets needs --art')
        return everything(tok, a.sets, a.art)
    base = f'{API}/{PACKAGE}/edits'
    edit = call('POST', base, tok, body={})['id']
    e = f'{base}/{edit}'
    langs = [x['language'] for x in call('GET', f'{e}/listings', tok).get('listings', [])]
    print('listings:', ', '.join(langs))

    if a.check:
        for lang in langs:
            for t in TYPES:
                imgs = call('GET', f'{e}/listings/{lang}/{t}', tok).get('images', [])
                print(f'  {lang} {t}: {len(imgs)}')
        call('DELETE', e, tok)
        print('edit deleted, nothing changed')
        return

    pick = [x for x in a.pick.split(',') if x]
    if not 2 <= len(pick) <= 8:
        sys.exit('Play takes 2 to 8 screenshots of a type')
    dirs = dict(x.split('=', 1) for x in a.dir)
    for lang in dirs:
        if lang not in langs:
            call('DELETE', e, tok)
            sys.exit(f'no {lang} listing (have {langs}); nothing changed')
        for name in pick:
            if not os.path.exists(os.path.join(dirs[lang], f'{name}.{a.ext}')):
                call('DELETE', e, tok)
                sys.exit(f'missing {dirs[lang]}/{name}.{a.ext}; nothing changed')

    for lang, folder in dirs.items():
        call('DELETE', f'{e}/listings/{lang}/{a.type}', tok)
        for name in pick:
            with open(os.path.join(folder, f'{name}.{a.ext}'), 'rb') as f:
                data = f.read()
            q = urllib.parse.urlencode({'uploadType': 'media'})
            call('POST', f'{UPLOAD}/{PACKAGE}/edits/{edit}/listings/{lang}/{a.type}?{q}',
                 tok, data=data, headers={'Content-Type': mime})
            print(f'  {lang} {a.type} {name}.{a.ext}')
    call('POST', f'{e}:validate', tok)
    call('POST', f'{e}:commit', tok)
    print('committed')


if __name__ == '__main__':
    main()
