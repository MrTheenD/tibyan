#!/usr/bin/env python3
"""Receives the frames integration_test/store_video_test.dart draws and writes
each scene as a 30 fps video.

    python3 tools/store/frame_server.py <port> <out-dir>

The app connects once a scene and sends `<name> <width> <height>\\n`, then for
each frame its time in ms (8 bytes, big endian) and its RGBA bytes. A frame is
held until the next one's time, so the motion keeps its real speed. Ends when
a scene is called `end`.
"""
import os
import socket
import struct
import subprocess
import sys

FPS = 30


def exactly(f, n):
    data = f.read(n)
    return data if data is not None and len(data) == n else None


def main():
    port, out = int(sys.argv[1]), sys.argv[2]
    os.makedirs(out, exist_ok=True)
    s = socket.create_server(('0.0.0.0' if '--any' in sys.argv else '127.0.0.1', port))
    print('listening', flush=True)
    while True:
        c, _ = s.accept()
        f = c.makefile('rb', buffering=1 << 20)
        name, w, h = f.readline().decode().split()
        if name == 'end':
            return
        w, h = int(w), int(h)
        ff = subprocess.Popen([
            'ffmpeg', '-y', '-v', 'error', '-f', 'rawvideo', '-pix_fmt', 'rgba', '-s', f'{w}x{h}', '-r', str(FPS), '-i', '-',
            '-c:v', 'libx264', '-preset', 'ultrafast', '-crf', '8', '-pix_fmt', 'yuv420p',
            '-vf', 'crop=trunc(iw/2)*2:trunc(ih/2)*2', os.path.join(out, name + '.mp4')], stdin=subprocess.PIPE)
        first, last, written, got = None, None, 0, 0
        while True:
            head = exactly(f, 8)
            data = head and exactly(f, w * h * 4)
            if not data:
                break
            t = struct.unpack('>q', head)[0]
            first = t if first is None else first
            due = round((t - first) * FPS / 1000)
            while last is not None and written < due:
                ff.stdin.write(last)
                written += 1
            last, got = data, got + 1
        if last is not None:
            ff.stdin.write(last)
        ff.stdin.close()
        ff.wait()
        print(f'{name}: {got} frames, {written / FPS:.1f} s, {got / max(written / FPS, .1):.0f} a second', flush=True)


if __name__ == '__main__':
    main()
