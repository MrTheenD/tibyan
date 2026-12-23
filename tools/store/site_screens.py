#!/usr/bin/env python3
"""The site's screens and the README's, from the raw captures: each file keeps
the size it already has (the templates write it down).

    python3 tools/store/site_screens.py <shots-dir>
"""
import os
import sys

from PIL import Image

from compose_store_shots import ROOT, fit

PHONE = {
    'adhan-screen': '08-adhan', 'adhkar': '11-adhkar', 'ayah-repeat': '42-ayah-repeat',
    'book-downloads': '33-downloads', 'device-sync': '34-sync', 'group-khatma': '29-group',
    'hifz-map': '26-hifz-map', 'hifz-review': '25-hifz', 'hijri-calendar': '30-hijri',
    'home': '01-home', 'home-handasi': '14-home-handasi', 'home-layli': '15-home-layli',
    'home-makhtuta': '02-home-sections', 'khatma-plan': '28-khatma-new', 'memorize': '06-memorize',
    'mushaf-page': '03-mushaf', 'my-prayers': '12-my-prayers', 'player-highlight': '04-listen',
    'prayer-times': '07-prayer-times', 'qibla': '09-qibla', 'recitation-downloads': '36-audio',
    'settings': '13-settings', 'smart-search': '38-search', 'tafsir': '05-tafsir', 'tasbih': '10-tasbih',
    'tasmee': '24-tasmee', 'verse-share': '40-share', 'widget-settings': '43-widgets', 'word-study': '39-word',
    'suggestions': '19-suggestions', 'suggestion-kinds': '18-suggestion-kinds',
}
DESKTOP = {'desktop-home': '01-home', 'desktop-spread': '03-mushaf'}
SITE = os.path.join(ROOT, 'training-platform/app/static/screens')
DOCS = os.path.join(ROOT, 'docs/screenshots')


def main():
    shots = sys.argv[1]
    for names, folder in ((PHONE, 'raw-iphone'), (DESKTOP, 'raw-desktop')):
        for name, raw in names.items():
            src = os.path.join(shots, folder, f'ar-{raw}.png')
            if not os.path.exists(src):
                print('missing', src)
                continue
            for out in (SITE, DOCS):
                dest = os.path.join(out, name + '.webp')
                if os.path.exists(dest):
                    size = Image.open(dest).size
                elif out == SITE:
                    size = (540, 1200)
                else:
                    continue
                fit(Image.open(src).convert('RGB'), *size).save(dest, quality=86, method=6)


if __name__ == '__main__':
    main()
