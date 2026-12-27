# Publishing a riwaya without an app update

Since 2.1.0 the app knows four more riwayat by name (al-Bazzi, Qunbul, Khalaf
from Hamza, Hisham) and shows none of them until a signed list on our server
offers it. The list is `mirror/packs/riwayat-v1.json` with its signature
`riwayat-v1.json.sig`, on `altibyan.app` and `tibyan.ahmedhelal.dev`. The app
asks for it at most once a day, and asks the second when the first does not
answer or its list fails the check.

**The list and its signature never go on `files.altibyan.app`** (R2): it may
serve an old copy. The packs do go there: the app tries it first for every
pack, then `tibyan.ahmedhelal.dev`, whichever of our hosts the list names.

## Once: the key

Done on 26 December 2026: the private half is
`~/.config/tibyan/riwayat-list-key.pem` on Ahmed's Mac, the public half is in
the app. Never print it, copy it into the repository or make it again over the
old one. The steps, for a new key:

1. Make the key outside the repository, and keep a second copy of it somewhere
   safe:
   `openssl genpkey -algorithm ed25519 -out ~/.config/tibyan/riwayat-list-key.pem`
2. Print its public half:
   `python3 tools/build_riwayat_list.py --key ~/.config/tibyan/riwayat-list-key.pem --public-key`
3. Put that text in `riwayaListPublicKey`
   (`lib/features/mushaf/data/server_riwayat.dart`) before the release is
   built. While it is empty, the app never asks for a list.

A lost key means no new riwaya until an app update brings another one. A key
someone else has means the same, at once: he could offer packs of his own.

## Each riwaya

1. Finish the riwaya as the others were: two sources compared, every page
   looked at, every hide mode checked.
2. Put its tables in `tools/server_riwayat/`: `<id>_quarters.json` (240 verses,
   `[[1, 1], …]`, read from its own print, never from Hafs),
   `<id>_ink_fixes.json` (`{"format": 1, "pages": {"<id>/3": "…"}}`, the
   strings of `ink_fixes.dart`), `<id>_ink_cues.json` (the same form, the
   strings of `ink_cues.dart`; both tools write it with `--to-pack <id>`) and,
   if its source must be named, `<id>_note.json` (`{"ar": "…", "en": "…"}`).
3. Build the pack: `python3 tools/build_riwaya_packs.py <id>`. Its name is
   `pages-<id>-v<N>.zip`; a published name is never used for other bytes.
4. Install that very file on a phone (a test build, a test key, a test list)
   and look at it.
5. Get the list now on the server, with its `.sig`, and make the next one:
   `python3 tools/build_riwayat_list.py --key ~/.config/tibyan/riwayat-list-key.pem --previous riwayat-v1.json --out out/list pages-<id>-v<N>.zip`
   (the first time ever: `--first` in place of `--previous …`).
   The tool refuses a damaged pack, or one that lacks a table the app needs.
6. Upload **the pack first**, to `mirror/packs/` on our server and on
   `files.altibyan.app`, and download it back from `files.altibyan.app` and
   `tibyan.ahmedhelal.dev` to compare its SHA-256.
7. Upload the list and its signature together, on our server only (it
   serves both `altibyan.app` and `tibyan.ahmedhelal.dev`).
8. Open the app after a day, or on a fresh install: the riwaya is in the mushaf
   picker and the downloads centre, marked «جديد».

## A corrected pack

Build version N+1 and a small update, `pages-<id>-v<N>-to-v<N+1>.zip` (the
changed files and the new `manifest.json`), and give the tool the old pack, the
new one and the update. Whoever has version N is moved to N+1; the tool refuses
a new version without its update.

## Taking a riwaya back

`--drop <id>` makes a list without it. Nobody new can download it. Whoever has
it keeps it: the app never deletes a mushaf by itself.

## What still needs an app update

- A riwaya other than those four: its id and names are in the app.
- A mushaf not of 604 pages, or whose pages are not SVG on 15 lines.
- A pack with a table the app does not know (`riwayaPackSchema` goes up). Its
  list then goes under a new name, `riwayat-v2.json`: an app that meets a newer
  schema refuses the whole list, so it must never be put in `riwayat-v1.json`.
- Its recitations: the reciters and their timings are in `content.db`.
- Its name, or the wording of any screen.
- A correction to the rules of hiding (`page_ink.dart`), as opposed to the
  fixes in the pack. Such a change may also make a pack's fixes stale: each is
  tied to the shares it was made for and is skipped when they differ, so run
  the hiding audit on the published packs before every release.
