#!/usr/bin/env python3
"""Joins the screenshots an integration test printed as base64 lines
(«PNG:<name>:<chunk>» … «PNGEND:<name>») into PNG files.

    flutter test integration_test/store_shots_test.dart -d <device> | \
        python3 tools/store/join_shots.py <out-dir>
"""
import base64
import os
import sys

out = sys.argv[1] if len(sys.argv) > 1 else 'shots'
os.makedirs(out, exist_ok=True)
parts = {}
for line in sys.stdin:
    i = line.find('PNG')
    if i < 0:
        if 'SHOTFAIL' in line or 'Exception' in line or 'All tests' in line:
            print(line.rstrip()[:300], flush=True)
        continue
    line = line[i:].strip()
    if line.startswith('PNGEND:'):
        name = line[len('PNGEND:'):]
        data = ''.join(parts.pop(name, []))
        path = os.path.join(out, name + '.png')
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, 'wb') as f:
            f.write(base64.b64decode(data))
        print('wrote', path, flush=True)
    elif line.startswith('PNG:'):
        rest = line[len('PNG:'):]
        name, _, chunk = rest.partition(':')
        parts.setdefault(name, []).append(chunk)
