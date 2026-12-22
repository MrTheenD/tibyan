#!/usr/bin/env python3
"""Uploads the App Store screenshots and app previews of the version being
prepared, through the App Store Connect API.

    python3 tools/store/asc_media.py <sets-dir> <videos-dir> [--check] [IOS MAC_OS]

Needs pyjwt, cryptography and requests, and ~/.config/tibyan/asc.env (key id,
issuer, key path). Each display type below loses its old images and gets the
folder's, in order; types not listed (the watch) are left as they are.
"""
import hashlib
import json
import os
import sys
import time

import jwt
import requests

API = 'https://api.appstoreconnect.apple.com/v1'
EDITABLE = ('PREPARE_FOR_SUBMISSION', 'DEVELOPER_REJECTED', 'REJECTED', 'METADATA_REJECTED')
SHOTS = {
    'IOS': {'APP_IPHONE_67': 'iphone-6.7', 'APP_IPHONE_65': 'iphone-6.5', 'APP_IPHONE_61': 'iphone-6.1',
            'APP_IPHONE_DUO': 'iphone-duo', 'APP_IPAD_PRO_3GEN_129': 'ipad-13'},
    'MAC_OS': {'APP_DESKTOP': 'mac'},
}
PREVIEWS = {
    'IOS': {'IPHONE_67': 'preview-phone', 'IPAD_PRO_3GEN_129': 'preview-tablet'},
    'MAC_OS': {'DESKTOP': 'preview-desktop'},
}
env = dict(x.strip().split('=', 1) for x in open(os.path.expanduser('~/.config/tibyan/asc.env')) if '=' in x)
key = open(os.path.expanduser(env['ASC_KEY_PATH'])).read()


def call(method, path, body=None):
    token = jwt.encode({'iss': env['ASC_ISSUER_ID'], 'exp': int(time.time()) + 1100, 'aud': 'appstoreconnect-v1'},
                       key, algorithm='ES256', headers={'kid': env['ASC_KEY_ID']})
    for attempt in range(4):
        r = requests.request(method, API + path, json=body, timeout=60, headers={'Authorization': f'Bearer {token}'})
        if r.status_code < 500 and r.status_code != 429:
            break
        time.sleep(5 * (attempt + 1))
    if r.status_code >= 400:
        sys.exit(f'{method} {path}: {r.status_code} {r.text[:600]}')
    return r.json() if r.text else {}


def upload(kind, parent, parent_type, path, extra=None):
    """Reserves the asset, sends its parts, then commits it with its MD5."""
    data = open(path, 'rb').read()
    asset = call('POST', f'/{kind}', {'data': {
        'type': kind,
        'attributes': {'fileName': os.path.basename(path), 'fileSize': len(data), **(extra or {})},
        'relationships': {parent_type[:-1]: {'data': {'type': parent_type, 'id': parent}}}}})['data']
    for op in asset['attributes']['uploadOperations']:
        part = data[op['offset']:op['offset'] + op['length']]
        r = requests.request(op['method'], op['url'], data=part, timeout=300,
                             headers={x['name']: x['value'] for x in op['requestHeaders']})
        r.raise_for_status()
    call('PATCH', f'/{kind}/{asset["id"]}', {'data': {'type': kind, 'id': asset['id'], 'attributes': {
        'uploaded': True, 'sourceFileChecksum': hashlib.md5(data).hexdigest()}}})
    return asset['id']


def sets(loc, kind, type_key):
    data = call('GET', f'/appStoreVersionLocalizations/{loc}/{kind}?limit=50')['data']
    return {x['attributes'][type_key]: x['id'] for x in data}


def new_set(loc, kind, type_key, value):
    return call('POST', f'/{kind}', {'data': {'type': kind, 'attributes': {type_key: value}, 'relationships': {
        'appStoreVersionLocalization': {'data': {'type': 'appStoreVersionLocalizations', 'id': loc}}}}})['data']['id']


def main():
    args = [x for x in sys.argv[1:] if x != '--check']
    check = '--check' in sys.argv
    images, videos = args[:2]
    app = call('GET', '/apps?filter[bundleId]=app.tibyan.tibyan')['data'][0]['id']
    waiting = []
    for platform in args[2:] or list(SHOTS):
        versions = call('GET', f'/apps/{app}/appStoreVersions?filter[platform]={platform}&limit=5')['data']
        v = next((x for x in versions if x['attributes']['appStoreState'] in EDITABLE), None)
        if v is None:
            sys.exit(f'{platform}: no version is being prepared')
        print(platform, v['attributes']['versionString'])
        for loc in call('GET', f'/appStoreVersions/{v["id"]}/appStoreVersionLocalizations')['data']:
            lang = loc['attributes']['locale'][:2]
            have = sets(loc['id'], 'appScreenshotSets', 'screenshotDisplayType')
            for display, folder in SHOTS[platform].items():
                files = sorted(os.path.join(images, folder, lang, f) for f in os.listdir(os.path.join(images, folder, lang)))[:10]
                print(' ', loc['attributes']['locale'], display, len(files))
                if check:
                    continue
                sid = have.get(display) or new_set(loc['id'], 'appScreenshotSets', 'screenshotDisplayType', display)
                for old in call('GET', f'/appScreenshotSets/{sid}/appScreenshots?limit=20')['data']:
                    call('DELETE', f'/appScreenshots/{old["id"]}')
                ids = [upload('appScreenshots', sid, 'appScreenshotSets', f) for f in files]
                call('PATCH', f'/appScreenshotSets/{sid}/relationships/appScreenshots',
                     {'data': [{'type': 'appScreenshots', 'id': i} for i in ids]})
                waiting += [('appScreenshots', i) for i in ids]
            have = sets(loc['id'], 'appPreviewSets', 'previewType')
            for display, name in PREVIEWS[platform].items():
                f = os.path.join(videos, f'{name}-{lang}.mp4')
                print(' ', loc['attributes']['locale'], 'preview', display, os.path.exists(f))
                if check or not os.path.exists(f):
                    continue
                sid = have.get(display) or new_set(loc['id'], 'appPreviewSets', 'previewType', display)
                for old in call('GET', f'/appPreviewSets/{sid}/appPreviews?limit=10')['data']:
                    call('DELETE', f'/appPreviews/{old["id"]}')
                waiting.append(('appPreviews', upload('appPreviews', sid, 'appPreviewSets', f,
                                                      {'mimeType': 'video/mp4', 'previewFrameTimeCode': '00:00:02:00'})))
    # Apple checks each file after the upload; a refused one says why here.
    bad = 0
    for _ in range(60):
        left = []
        for kind, i in waiting:
            a = call('GET', f'/{kind}/{i}')['data']['attributes']
            st = a['assetDeliveryState']
            if st['state'] == 'FAILED':
                bad += 1
                print('FAILED', kind, a['fileName'], json.dumps(st.get('errors')))
            elif st['state'] != 'COMPLETE':
                left.append((kind, i))
        waiting = left
        if not waiting:
            break
        time.sleep(15)
    print('done, failed:', bad, 'still processing:', len(waiting))
    sys.exit(bool(bad or waiting))


if __name__ == '__main__':
    main()
