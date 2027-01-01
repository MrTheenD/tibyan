#!/usr/bin/env python3
"""Names the functions in a Windows error or crash on our crash server.

    tools/symbolicate_windows.py <issue id> [--event <event id>] [--symbols <dir>]

The server stores raw addresses for Windows builds and cannot name them. This
turns them into functions and lines, from the symbols GitHub keeps with every
Windows build (artifacts «tibyan-msstore-symbols» and
«tibyan-windows-symbols»). Without --symbols it downloads the ones of the
build that crashed; --symbols takes a folder already downloaded.

Reads only. Needs `gh`, the Android NDK (llvm-symbolizer, llvm-nm) and
~/.config/tibyan/glitchtip.env.
"""
import argparse
import bisect
import json
import os
import pathlib
import re
import subprocess
import sys
import urllib.request
import zipfile

CACHE = pathlib.Path.home() / ".cache/tibyan"
REPO = "helalrules7/tibyan"
ENGINE_URL = ("https://storage.googleapis.com/flutter_infra_release/flutter/"
              "{}/windows-x64-release/windows-x64-flutter.zip")


def fail(text):
    sys.exit(f"symbolicate_windows: {text}")


def config():
    conf = {}
    path = pathlib.Path.home() / ".config/tibyan/glitchtip.env"
    if path.exists():
        for line in path.read_text().splitlines():
            key, eq, value = line.partition("=")
            if eq:
                conf[key.replace("export ", "").strip()] = value.strip().strip("\"'")
    conf.update({k: v for k, v in os.environ.items() if k.startswith("SENTRY_")})
    for key in ("SENTRY_URL", "SENTRY_AUTH_TOKEN"):
        if not conf.get(key):
            fail(f"{key} is missing")
    return conf


def tool(name):
    sdk = pathlib.Path(os.environ.get("ANDROID_HOME", pathlib.Path.home() / "Library/Android/sdk"))
    found = sorted(sdk.glob(f"ndk/*/toolchains/llvm/prebuilt/*/bin/{name}"))
    return str(found[-1]) if found else fail(f"{name} not found: install the Android NDK")


def event_of(conf, issue, event):
    request = urllib.request.Request(
        f"{conf['SENTRY_URL'].rstrip('/')}/api/0/issues/{int(issue)}/events/{event}/",
        headers={"Authorization": "Bearer " + conf["SENTRY_AUTH_TOKEN"], "User-Agent": "curl/8"})
    with urllib.request.urlopen(request, timeout=30) as answer:
        return json.load(answer)


def download_symbols(version, store):
    """The symbols of [version], from the newest build of its tag's commit or later."""
    folder = CACHE / "windows-symbols" / f"{version}-{'store' if store else 'github'}"
    if list(folder.rglob("*.symbols")):
        return folder
    name = "tibyan-msstore-symbols" if store else "tibyan-windows-symbols"
    listing = subprocess.run(
        ["gh", "api", f"repos/{REPO}/actions/artifacts?per_page=100&name={name}", "--jq",
         '.artifacts[]|select(.expired|not)|"\\(.id) \\(.workflow_run.head_sha)"'],
        capture_output=True, text=True, check=True).stdout.split("\n")
    for line in filter(None, listing):
        artifact, commit = line.split()
        pubspec = subprocess.run(["git", "show", f"{commit}:pubspec.yaml"],
                                 capture_output=True, text=True).stdout
        if re.search(rf"^version: {re.escape(version)}\s*$", pubspec, re.M):
            folder.mkdir(parents=True, exist_ok=True)
            archive = folder / "symbols.zip"
            with archive.open("wb") as out:
                subprocess.run(["gh", "api", f"repos/{REPO}/actions/artifacts/{artifact}/zip"],
                               stdout=out, check=True)
            with zipfile.ZipFile(archive) as z:
                z.extractall(folder)
            archive.unlink()
            return folder
    fail(f"no {name} kept on GitHub for {version} (run `git fetch` and try again, or pass --symbols)")


def engine_symbols():
    """flutter_windows.dll and its .pdb for this SDK's engine."""
    flutter = pathlib.Path(subprocess.run(["which", "flutter"], capture_output=True, text=True)
                           .stdout.strip()).resolve()
    engine = (flutter.parent / "internal/engine.version").read_text().strip()
    folder = CACHE / "engine-symbols" / engine / "windows-x64-release"
    if not (folder / "flutter_windows.dll.pdb").exists():
        folder.mkdir(parents=True, exist_ok=True)
        archive = folder / "engine.zip"
        subprocess.run(["curl", "-fsSL", "-o", archive, ENGINE_URL.format(engine)], check=True)
        with zipfile.ZipFile(archive) as z:
            for member in ("flutter_windows.dll", "flutter_windows.dll.pdb"):
                z.extract(member, folder)
        archive.unlink()
    return folder


def symbolize(binary, offsets):
    out = subprocess.run([tool("llvm-symbolizer"), f"--obj={binary}", "--relative-address",
                          "--output-style=GNU", "-f", "-C", "-p", "--no-inlines"]
                         + [hex(o) for o in offsets], capture_output=True, text=True).stdout
    clean = [re.sub(r" at (?:.*[/\\](?=(?:lib|packages|flutter|sdk)[/\\]))?", " at ", x)
             for x in out.splitlines() if x.strip()]
    return clean if len(clean) == len(offsets) else ["?"] * len(offsets)


def guess_dart_base(symbols, addresses):
    """Older builds did not send the address Dart's code was loaded at.

    It is a multiple of 64 KB, and each Dart stack that reaches the framework
    starts in one of a few functions: try them.
    """
    table = []
    for line in subprocess.run([tool("llvm-nm"), "-nC", "--defined-only", symbols],
                               capture_output=True, text=True).stdout.splitlines():
        m = re.match(r"([0-9a-f]+) \w (.*)", line)
        if m and not m[2].startswith("_kDart"):
            table.append((int(m[1], 16), m[2]))
    starts = [a for a, _ in table]
    roots = re.compile(r"^(_drawFrame|_rootRun\w*|_startMicrotaskLoop|_microtaskLoop|_invoke\d?|"
                       r"_dispatchPointerDataPacket|_RawReceivePort\._handleMessage|_Timer\._\w+)$")
    found = []
    for base in range((addresses[0] - starts[-1]) & ~0xFFFF, addresses[0] - starts[0], 0x10000):
        inside = [a - base for a in addresses]
        if min(inside) < starts[0] or max(inside) > starts[-1]:
            continue
        if roots.match(table[bisect.bisect_right(starts, inside[0] - 1) - 1][1]):
            found.append(base)
    return found[0] if len(found) == 1 else None


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawTextHelpFormatter)
    parser.add_argument("issue")
    parser.add_argument("--event", default="latest")
    parser.add_argument("--symbols", type=pathlib.Path)
    args = parser.parse_args()

    event = event_of(config(), args.issue, args.event)
    tags = {t["key"]: t["value"] for t in event.get("tags", [])}
    contexts = event.get("contexts") or {}
    release = tags.get("release") or fail("the report names no release")
    print(f"{event['title']}\n{release} ({tags.get('environment')})\n")
    folder = args.symbols or download_symbols(
        release.split("@")[-1], store=tags.get("environment") == "production")
    dart = next(iter(folder.rglob("app.windows-x64.symbols")), None)
    pdbs = {p.stem.lower(): p for p in folder.rglob("*.pdb")}
    modules = {k.lower(): int(v, 16) for k, v in (contexts.get("windows_modules") or {}).items()
               if isinstance(v, str) and v.startswith("0x")}
    bases = sorted((base, name) for name, base in modules.items())

    for entry in event["entries"]:
        if entry["type"] != "exception":
            continue
        for error in entry["data"]["values"]:
            print(f"{error.get('type')}: {str(error.get('value')).splitlines()[0]}")
            frames = (error.get("stacktrace") or {}).get("frames") or []
            raw = [int(f["instruction_addr"], 16) for f in frames if f.get("instruction_addr")]
            sent = next((int(f["image_addr"], 16) for f in frames if f.get("image_addr")), None)
            dart_base = modules.get("app.so") or sent
            if raw and not dart_base and not modules and dart:
                dart_base = guess_dart_base(dart, raw)
            # The newest call last on the server; first here, as Dart prints it.
            for i, frame in enumerate(reversed(frames)):
                if not frame.get("instruction_addr"):
                    print(f"#{i:<3}{frame.get('function') or frame.get('filename') or '?'}")
                    continue
                address = int(frame["instruction_addr"], 16)
                k = bisect.bisect_right(bases, (address, "\uffff")) - 1
                base, name = bases[k] if k >= 0 else (dart_base, "app.so")
                if base is None:
                    print(f"#{i:<3}{address:#x} (load address unknown)")
                    continue
                # A return address: the call is just before it.
                offset = address - base - (1 if i else 0)
                if name == "app.so" and dart:
                    text = symbolize(dart, [offset])[0]
                elif name == "flutter_windows.dll":
                    text = symbolize(engine_symbols() / name, [offset])[0]
                elif pathlib.Path(name).stem in pdbs:
                    text = symbolize(pdbs[pathlib.Path(name).stem], [offset])[0]
                else:
                    text = "(no symbols)"
                print(f"#{i:<3}{name}+{offset:#x}  {text}")
            print()


if __name__ == "__main__":
    main()
