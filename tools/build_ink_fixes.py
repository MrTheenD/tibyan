"""Whose each mark of a page is, checked against the text and put right.

To hide a word the app must know which pieces of the page's ink are its own
(lib/features/mushaf/data/page_ink.dart). Its rules go by place alone, and a
mark can lie nearer another word's letters than its own. The text tells: it
says which letters and signs each word has, and in what order. This tool
 1. has the app read every page of an edition, and give each piece of ink to
    a word by its rules (test/tools/ink_parts_test.dart);
 2. matches the text's groups of joined letters with the big pieces of each
    page, in reading order, by the shape each group has across the edition;
 3. matches every sign and dot of the text with a small piece, by where it
    stands on its letter and its shape, all of a page at once; how many
    pieces each is drawn with is learned from the edition too;
 4. gives a piece that nothing asks for (a scan's specks, a stroke broken in
    two) to the word of the ink nearest it;
 5. writes what differs from the rules to
    lib/features/mushaf/data/ink_fixes.dart, which the app applies after
    them. Other editions' entries stay as they are.
No text, artwork or word box is changed.

    python3 tools/build_ink_fixes.py <edition> <its pack: folder or zip>
    python3 tools/build_ink_fixes.py --check <edition> <pack>

--check changes nothing: it reads the shares with the fixes in, and lists the
pieces that the match would give to another word (none, when they are up to
date), then the least certain matches, to be looked at on the page.
<edition> is as for tools/audit_hidden_words.sh; for a riwaya new to the app,
its pack must hold riwaya.json.xz.
--owners=<file> makes the fixes that give every piece the word it has in
<file>, the full owners that test/tools/ink_owners_test.dart writes
(INK_OWNERS), and matches only the verses that had no word boxes when it was
written. For when only the word boxes change.
--to-pack <edition> takes its entries out of ink_fixes.dart and into
tools/server_riwayat/<edition>_ink_fixes.json, from where
tools/build_riwaya_packs.py puts them in its pack: for a riwaya whose pack
carries its own (al-Susi, and those that come after a release).
--shares=<file> keeps the reading of the pages there, and takes it from there
when the file is there already (only good while the rules are the same).

Run it when an edition's pages, words or text change, or the rules in
page_ink.dart or svg_words.dart do (the app leaves the fixes of a page alone
once the shares they were made for are others), then
tools/audit_hidden_words.sh. Needs numpy and scipy; about 25 minutes an
edition.
"""
import collections
import json
import lzma
import math
import os
import re
import sqlite3
import statistics
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

import numpy as np
from scipy.optimize import linear_sum_assignment

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build_word_boxes as boxes  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
TABLE = ROOT / 'lib/features/mushaf/data/ink_fixes.dart'

LETTERS = ({chr(c) for c in range(0x621, 0x64b)} - {'\u0640'}
           | {'\u0671', '\u06d2'})
JOINS_NOT = set('\u0622\u0623\u0624\u0625\u0627\u0629\u062f\u0630\u0631\u0632'
                '\u0648\u0671\u06d2\u0649')
# Scans with room between the words.
APART = {'madina1405'}
# What the match gets wrong, as seen on the page: (edition, page) ->
# {(middle of the piece, in the units of [Ink]): its word, or None for a
# basmala's}.
BY_HAND = {
    # A dot of the pause sign over the first line, under the basmala.
    ('sousi', 554): {(89.9, 287.4): (63, 1, 8)},
    # One of the two dots of a ya, by the tail of the waw before it.
    ('sousi', 589): {(78.3, 68.4): (83, 36, 6)},
    ('douri', 251): {
        (209.0, 83.5): (13, 16, 1),
    },
    ('douri', 340): {
        (24.5, 239.6): (22, 67, 2),
        (15.8, 229.2): (22, 67, 2),
        (11.6, 242.7): (22, 67, 2),
        (29.8, 237.3): (22, 67, 2),
        (35.8, 232.4): (22, 67, 2),
        (38.8, 250.4): (22, 67, 2),
        (302.6, 278.9): (22, 67, 3),
        (331.2, 338.0): (22, 67, 3),
        (286.5, 268.7): (22, 67, 3),
        (278.1, 271.8): (22, 67, 3),
        (315.8, 270.6): (22, 67, 3),
        (323.8, 271.0): (22, 67, 3),
        (330.7, 270.9): (22, 67, 3),
        (317.6, 277.1): (22, 67, 3),
        (324.9, 287.8): (22, 67, 3),
        (333.2, 287.3): (22, 67, 3),
        (260.2, 281.9): (22, 67, 4),
        (251.2, 282.2): (22, 67, 4),
        (252.7, 271.7): (22, 67, 4),
        (264.5, 270.0): (22, 67, 4),
        (260.0, 274.8): (22, 67, 4),
        (266.9, 285.5): (22, 67, 4),
    },
    ('douri', 367): {
        (64.2, 137.4): (26, 3, 7),
    },
    ('madina1405', 2): {
        (130.2, 120.6): (2, 2, 5),
        (132.8, 121.6): (2, 2, 5),
    },
    ('madina1405', 30): {
        (221.6, 309.1): (2, 195, 14),
    },
    ('madina1405', 98): {
        (281.7, 74.7): (4, 122, 16),
    },
    ('madina1405', 112): {
        (70.6, 12.1): (5, 24, 9),
    },
    ('madina1405', 256): {
        (113.2, 256.8): (14, 9, 10),
    },
    ('madina1405', 339): {
        (280.3, 205.2): (22, 58, 18),
    },
    ('madina1405', 341): {
        (99.7, 263.6): (22, 77, 0, 4),
    },
    ('madina1405', 355): {
        (263.8, 263.1): (24, 40, 13),
    },
    ('madina1405', 363): {
        (198.0, 390.5): (25, 40, 16),
    },
    ('madina1405', 405): {
        (132.0, 538.7): (30, 15, 8),
    },
    ('madina1405', 414): {
        (206.6, 46.5): (31, 29, 16),
        (206.2, 49.6): (31, 29, 16),
    },
    ('madina1405', 449): {
        (127.2, 194.8): (37, 88, 2),
    },
    ('madina1405', 454): {
        (323.2, 421.5): (38, 24, 0, 33),
        (323.3, 422.3): (38, 24, 0, 33),
    },
    ('madina1405', 456): {
        (74.0, 230.0): (38, 50, 3),
    },
    ('madina1405', 508): {
        (41.1, 270.7): (47, 15, 39),
    },
    ('madina1405', 576): {
        (223.8, 162.5): (74, 31, 4),
    },
    ('madina1405', 589): {
        (232.1, 449.7): (84, 21, 0, 5),
    },
    ('madina1405', 597): {
        (132.4, 531.2): (96, 19, 0, 3),
    },
    ('madina1441', 138): {
        (143.9, 133.2): (6, 84, 5),
    },
    ('qalun', 57): {
        (249.9, 341.7): (3, 57, 5),
    },
    ('qalun', 82): {
        (92.5, 105.4): (4, 24, 23),
    },
    ('qalun', 110): {
        (180.5, 282.6): (5, 18, 5),
    },
    ('qalun', 112): {
        (138.3, 237.1): (5, 29, 16),
    },
    ('qalun', 126): {
        (178.3, 422.9): (5, 114, 5),
    },
    ('qalun', 151): {
        (57.2, 484.8): (7, 10, 8),
    },
    ('qalun', 193): {
        (175.0, 228.5): (9, 38, 20),
    },
    ('qalun', 256): {
        (82.7, 126.9): (14, 9, 2),
    },
    ('qalun', 299): {
        (58.9, 272.7): (18, 49, 4),
    },
    ('qalun', 330): {
        (284.9, 454.3): (21, 98, 4),
    },
    ('qalun', 333): {
        (50.6, 246.7): (22, 11, 11),
    },
    ('qalun', 343): {
        (316.5, 458.6): (23, 27, 4),
    },
    ('qalun', 362): {
        (278.2, 318.1): (25, 27, 8),
    },
    ('qalun', 385): {
        (80.1, 485.2): (28, 4, 6),
    },
    ('qalun', 497): {
        (167.3, 342.1): (44, 32, 3),
    },
    ('qalun', 509): {
        (134.1, 282.3): (47, 26, 3),
    },
    ('shamarly', 3): {
        (89.6, 185.4): (2, 2, 4),
    },
    ('shamarly', 4): {
        (217.2, 527.7): (2, 16, 2),
    },
    ('shamarly', 15): {
        (271.2, 497.5): (2, 104, 5),
    },
    ('shamarly', 25): {
        (15.0, 306.8): (2, 184, 0, 2),
    },
    ('shamarly', 33): {
        (213.1, 184.5): (2, 234, 17),
    },
    ('shamarly', 42): {
        (70.4, 339.9): (3, 3, 3),
    },
    ('shamarly', 43): {
        (11.7, 427.0): (3, 13, 0, 2),
    },
    ('shamarly', 49): {
        (30.3, 299.1): (3, 67, 10),
        (83.4, 345.3): (3, 68, 5),
    },
    ('shamarly', 55): {
        (42.4, 546.6): (3, 126, 11),
        (307.2, 549.1): (3, 126, 3),
    },
    ('shamarly', 59): {
        (66.1, 171.0): (3, 156, 25),
    },
    ('shamarly', 61): {
        (124.5, 265.0): (3, 177, 5),
        (122.9, 60.3): (3, 173, 16),
    },
    ('shamarly', 86): {
        (138.0, 36.6): (4, 163, 0),
    },
    ('shamarly', 88): {
        (31.6, 425.1): (5, 4, 17),
    },
    ('shamarly', 89): {
        (273.1, 322.5): (5, 7, 0),
    },
    ('shamarly', 92): {
        (250.1, 131.0): (5, 26, 5),
        (251.1, 134.9): (5, 26, 5),
    },
    ('shamarly', 93): {
        (253.0, 135.0): (5, 33, 0),
    },
    ('shamarly', 97): {
        (193.0, 354.8): (5, 64, 33),
    },
    ('shamarly', 102): {
        (160.6, 516.5): (5, 106, 0, 4),
        (157.0, 516.9): (5, 106, 0, 4),
    },
    ('shamarly', 110): {
        (273.7, 313.8): (6, 55, 5),
    },
    ('shamarly', 115): {
        (20.7, 483.9): (6, 102, 0, 0),
        (13.5, 490.1): (6, 102, 0, 0),
        (10.1, 499.7): (6, 102, 0, 0),
    },
    ('shamarly', 116): {
        (251.5, 133.8): (6, 106, 8),
    },
    ('shamarly', 126): {
        (53.4, 91.6): (7, 29, 13),
        (53.8, 92.0): (7, 29, 13),
    },
    ('shamarly', 130): {
        (289.9, 465.5): (7, 70, 4),
    },
    ('shamarly', 133): {
        (58.5, 240.3): (7, 94, 13),
    },
    ('shamarly', 135): {
        (339.9, 525.0): (7, 130, 7),
    },
    ('shamarly', 140): {
        (164.7, 424.5): (7, 164, 19),
    },
    ('shamarly', 141): {
        (126.2, 376.4): (7, 172, 17),
        (124.9, 379.9): (7, 172, 17),
        (128.2, 379.5): (7, 172, 17),
    },
    ('shamarly', 144): {
        (274.9, 74.8): (7, 196, 8),
    },
    ('shamarly', 146): {
        (50.8, 342.8): (8, 17, 14),
    },
    ('shamarly', 149): {
        (249.4, 124.0): (8, 42, 0, 2),
    },
    ('shamarly', 150): {
        (189.0, 501.0): (8, 57, 10),
        (188.6, 518.0): (8, 57, 10),
    },
    ('shamarly', 151): {
        (326.6, 25.4): (8, 59, 3),
        (327.6, 423.4): (8, 66, 1),
        (320.5, 417.1): (8, 66, 2),
    },
    ('shamarly', 165): {
        (278.2, 394.4): (9, 100, 19),
        (36.4, 534.7): (9, 103, 4),
    },
    ('shamarly', 167): {
        (23.0, 355.0): (9, 115, 0, 1),
        (13.2, 361.9): (9, 115, 0, 1),
        (13.0, 366.3): (9, 115, 0, 1),
        (13.0, 369.3): (9, 115, 0, 1),
    },
    ('shamarly', 179): {
        (74.2, 477.3): (10, 96, 8),
    },
    ('shamarly', 184): {
        (320.6, 382.0): (11, 31, 31),
    },
    ('shamarly', 186): {
        (55.6, 235.8): (11, 49, 17),
    },
    ('shamarly', 187): {
        (275.4, 288.6): (11, 61, 0),
    },
    ('shamarly', 198): {
        (288.7, 320.2): (12, 48, 11),
        (274.1, 336.4): (12, 48, 12),
        (340.1, 171.9): (12, 46, 6),
    },
    ('shamarly', 199): {
        (99.4, 116.2): (12, 54, 10),
    },
    ('shamarly', 200): {
        (155.9, 142.6): (12, 66, 0, 0),
    },
    ('shamarly', 202): {
        (312.7, 390.7): (12, 89, 2),
    },
    ('shamarly', 206): {
        (68.1, 457.2): (13, 15, 4),
    },
    ('shamarly', 211): {
        (166.9, 342.1): (14, 9, 0),
    },
    ('shamarly', 218): {
        (309.9, 277.8): (15, 42, 6),
    },
    ('shamarly', 219): {
        (303.3, 50.9): (15, 55, 4),
        (311.1, 52.5): (15, 55, 4),
    },
    ('shamarly', 223): {
        (284.2, 347.8): (16, 30, 19),
    },
    ('shamarly', 225): {
        (184.9, 496.9): (16, 56, 0, 1),
    },
    ('shamarly', 228): {
        (9.9, 277.0): (16, 80, 17),
    },
    ('shamarly', 229): {
        (248.8, 380.3): (16, 91, 11),
    },
    ('shamarly', 232): {
        (203.6, 406.4): (16, 123, 3),
        (117.6, 61.3): (16, 115, 22),
        (214.5, 279.7): (16, 119, 19),
    },
    ('shamarly', 236): {
        (28.6, 23.3): (17, 29, 7),
    },
    ('shamarly', 240): {
        (147.0, 348.2): (17, 79, 1),
        (174.8, 453.3): (17, 81, 6),
    },
    ('shamarly', 241): {
        (216.7, 141.7): (17, 86, 13),
    },
    ('shamarly', 244): {
        (172.6, 155.4): (18, 10, 4),
    },
    ('shamarly', 248): {
        (271.6, 557.4): (18, 52, 9),
        (130.2, 463.4): (18, 51, 7),
    },
    ('shamarly', 252): {
        (34.4, 429.6): (18, 99, 7),
        (309.6, 497.1): (18, 101, 1),
    },
    ('shamarly', 259): {
        (120.2, 130.1): (19, 82, 1),
    },
    ('shamarly', 260): {
        (35.4, 161.8): None,
        (157.7, 521.5): (20, 15, 6),
    },
    ('shamarly', 266): {
        (205.0, 176.5): (20, 102, 2),
    },
    ('shamarly', 268): {
        (317.8, 279.1): (20, 133, 13),
    },
    ('shamarly', 276): {
        (245.1, 152.4): (21, 105, 4),
    },
    ('shamarly', 282): {
        (221.4, 311.2): (22, 57, 1),
    },
    ('shamarly', 290): {
        (186.4, 203.2): (23, 94, 4),
    },
    ('shamarly', 292): {
        (254.4, 301.0): (24, 6, 0, 2),
    },
    ('shamarly', 296): {
        (265.0, 185.5): (24, 37, 4),
    },
    ('shamarly', 301): {
        (196.5, 274.6): (25, 12, 7),
    },
    ('shamarly', 302): {
        (195.1, 352.1): (25, 26, 2),
    },
    ('shamarly', 310): {
        (107.2, 295.7): (26, 98, 1),
    },
    ('shamarly', 312): {
        (170.6, 29.8): (26, 140, 2),
    },
    ('shamarly', 317): {
        (348.9, 434.6): (27, 27, 0),
    },
    ('shamarly', 321): {
        (228.2, 346.1): (27, 75, 0),
        (13.6, 489.5): (27, 81, 0, 0),
        (8.9, 497.4): (27, 81, 0, 0),
        (15.3, 514.3): (27, 81, 0, 0),
    },
    ('shamarly', 341): {
        (10.6, 192.6): (30, 33, 0),
        (310.7, 237.5): (30, 34, 5),
    },
    ('shamarly', 343): {
        (219.0, 239.8): (30, 55, 8),
    },
    ('shamarly', 347): {
        (34.7, 348.4): (32, 3, 14),
    },
    ('shamarly', 348): {
        (156.0, 340.5): (32, 15, 0, 1),
    },
    ('shamarly', 351): {
        (308.6, 166.5): (33, 11, 6),
    },
    ('shamarly', 355): {
        (246.3, 35.6): (33, 43, 4),
        (239.8, 22.8): (33, 43, 5),
        (171.8, 44.1): (33, 43, 5),
    },
    ('shamarly', 361): {
        (62.7, 96.0): (34, 24, 4),
    },
    ('shamarly', 374): {
        (114.5, 279.2): (37, 9, 0),
    },
    ('shamarly', 376): {
        (100.2, 21.9): (37, 52, 4),
    },
    ('shamarly', 377): {
        (63.3, 150.8): (37, 89, 3),
    },
    ('shamarly', 383): {
        (270.8, 29.8): (38, 38, 2),
        (275.4, 526.9): (38, 57, 3),
    },
    ('shamarly', 384): {
        (244.1, 132.2): (38, 62, 9),
    },
    ('shamarly', 388): {
        (240.7, 429.0): (39, 33, 3),
        (246.8, 425.5): (39, 33, 4),
        (75.2, 105.2): (39, 24, 12),
    },
    ('shamarly', 391): {
        (106.6, 142.3): (39, 61, 5),
    },
    ('shamarly', 396): {
        (282.1, 22.0): (40, 34, 20),
    },
    ('shamarly', 404): {
        (44.0, 128.4): (41, 41, 2),
    },
    ('shamarly', 406): {
        (47.0, 272.5): (42, 8, 19),
    },
    ('shamarly', 408): {
        (45.7, 386.6): (42, 26, 1),
    },
    ('shamarly', 413): {
        (197.0, 527.4): (43, 39, 2),
    },
    ('shamarly', 414): {
        (27.8, 128.5): (43, 44, 3),
        (199.7, 348.8): (43, 49, 8),
    },
    ('shamarly', 417): {
        (88.6, 234.6): (44, 8, 2),
        (69.2, 386.6): (44, 14, 5),
    },
    ('shamarly', 419): {
        (275.0, 17.6): (44, 45, 3),
    },
    ('shamarly', 421): {
        (73.0, 62.3): (45, 18, 1),
        (260.7, 516.1): (45, 26, 5),
    },
    ('shamarly', 422): {
        (43.5, 23.1): (45, 28, 3),
    },
    ('shamarly', 429): {
        (161.8, 293.4): (47, 24, 2),
    },
    ('shamarly', 431): {
        (26.2, 17.9): (48, 3, 2),
    },
    ('shamarly', 439): {
        (173.7, 200.5): (50, 40, 1),
    },
    ('shamarly', 443): {
        (284.2, 162.2): (52, 21, 14),
    },
    ('shamarly', 447): {
        (18.4, 19.6): (53, 59, 2),
        (14.3, 24.2): (53, 59, 2),
    },
    ('shamarly', 450): {
        (58.9, 415.7): (55, 29, 3),
    },
    ('shamarly', 451): {
        (128.9, 92.7): (55, 37, 3),
    },
    ('shamarly', 455): {
        (338.8, 489.5): None,
    },
    ('shamarly', 463): {
        (18.0, 234.8): (59, 7, 0, 0),
        (13.3, 259.9): (59, 7, 0, 0),
    },
    ('shamarly', 480): {
        (88.4, 91.8): (67, 29, 2),
        (110.0, 382.0): (68, 7, 7),
    },
    ('shamarly', 481): {
        (46.7, 509.8): (68, 39, 9),
        (177.6, 418.9): (68, 35, 2),
    },
    ('shamarly', 482): {
        (317.0, 92.6): (68, 43, 5),
    },
    ('shamarly', 484): {
        (231.6, 136.3): (69, 37, 2),
    },
    ('shamarly', 485): {
        (111.0, 491.6): (70, 34, 4),
    },
    ('shamarly', 488): {
        (10.5, 202.5): (72, 3, 0, 0),
        (11.0, 208.3): (72, 3, 0, 0),
        (17.6, 227.1): (72, 3, 0, 0),
    },
    ('shamarly', 490): {
        (187.9, 417.9): (73, 15, 4),
    },
    ('shamarly', 492): {
        (120.7, 135.1): (74, 24, 3),
    },
    ('shamarly', 498): {
        (268.2, 419.5): (78, 5, 1),
    },
    ('shamarly', 499): {
        (287.6, 426.9): (78, 39, 5),
    },
    ('shamarly', 500): {
        (206.8, 177.4): (79, 10, 4),
    },
    ('shamarly', 503): {
        (229.1, 313.8): (81, 29, 8),
        (309.6, 235.8): (81, 25, 5),
    },
    ('shamarly', 505): {
        (55.2, 537.7): (84, 3, 2),
        (352.2, 536.5): (84, 1, 1),
    },
    ('shamarly', 506): {
        (30.1, 56.1): (84, 7, 0),
        (36.2, 57.3): (84, 7, 0),
        (14.8, 61.2): (84, 7, 0),
        (35.2, 63.9): (84, 7, 0),
        (25.8, 64.5): (84, 7, 0),
        (10.6, 75.2): (84, 7, 0),
        (52.1, 77.1): (84, 7, 0),
        (25.0, 78.3): (84, 7, 0),
    },
    ('shamarly', 508): {
        (314.0, 429.6): (87, 6, 3),
        (109.6, 47.9): (86, 5, 2),
        (315.5, 555.0): (87, 13, 6),
    },
    ('shamarly', 509): {
        (12.7, 238.6): (88, 6, 0, 0),
        (113.2, 56.0): (87, 19, 3),
    },
    ('shamarly', 512): {
        (59.0, 542.2): (92, 9, 2),
    },
    ('shamarly', 513): {
        (311.1, 92.7): (92, 15, 2),
        (162.7, 17.5): (92, 11, 4),
        (148.8, 465.6): (93, 11, 2),
        (298.0, 340.7): (93, 4, 1),
    },
    ('shamarly', 514): {
        (338.8, 519.0): None,
        (143.0, 87.4): (94, 5, 1),
        (130.3, 90.1): (94, 5, 2),
    },
    ('shamarly', 517): {
        (71.8, 530.0): (101, 5, 1),
    },
    ('shamarly', 519): {
        (28.0, 357.2): None,
        (327.4, 357.9): None,
    },
    ('shamarly', 520): {
        (311.2, 214.0): None,
        (279.5, 440.1): (108, 1, 2),
    },
    ('shamarly', 521): {
        (328.0, 439.4): None,
        (328.4, 443.0): None,
    },
    ('shamarly', 522): {
        (287.8, 455.7): (114, 1, 4),
        (27.6, 265.5): None,
        (334.2, 266.5): None,
    },
    ('shubah', 309): {
        (229.9, 247.9): (19, 58, 18),
    },
    ('shubah', 334): {
        (284.0, 144.5): (22, 17, 17),
    },
    ('shubah', 379): {
        (189.1, 114.0): (27, 25, 1),
    },
    ('warsh', 145): {
        (241.1, 202.2): (6, 135, 4),
        (241.3, 206.3): (6, 135, 4),
    },
    ('warsh', 415): {
        (307.9, 100.7): (32, 1, 2),
        (317.7, 95.1): (32, 1, 1),
    },
    ('warsh', 539): {
        (139.9, 281.7): (57, 13, 47),
    },
}
SIGN = '\u06de'  # ۞: hidden and shown with the word after it

# -- the app's reading of the pages ------------------------------------------

def page_file(pack, page):
    for name in (f'{page:03d}.svg.xz', f'{page}.svg.xz', f'{page:03d}.svg'):
        f = pack / name
        if f.exists():
            return f
    return None


def page_count(pack):
    names = [re.fullmatch(r'p?0*(\d+)\.(svg|svg\.xz|png)', f.name)
             for f in pack.iterdir()]
    return max(int(m[1]) for m in names if m)


def records(edition, file):
    return [{**json.loads(x), 'edition': edition}
            for x in file.read_text().splitlines()]


def read_shares(edition, pack, out):
    """The app's own reading of every page, as ink_parts_test.dart has it."""
    if out.exists():
        return records(edition, out)
    count = page_count(pack)
    for a in range(1, count + 1, 100):
        done = subprocess.run(
            ['nice', '-n', '15', 'flutter', 'test', '--no-pub', '-j', '1',
             'test/tools/ink_parts_test.dart'],
            cwd=ROOT, capture_output=True, text=True,
            env={**os.environ, 'INK_PARTS': str(out), 'HIDE_AUDIT': edition,
                 'HIDE_PACK': str(pack),
                 'HIDE_PAGES': f'{a}-{min(a + 99, count)}'})
        if done.returncode:
            sys.exit(done.stdout[-3000:])
    return records(edition, out)


# -- the words ----------------------------------------------------------------

def verse_words(pack):
    """(surah, ayah) -> its written words, as the app numbers them."""
    own = pack / 'riwaya.json.xz'
    if own.exists():
        rows = [(v[0], v[1], v[-1])
                for v in json.load(lzma.open(own))['verses']]
    else:
        db = sqlite3.connect(f'file:{ROOT}/assets/db/content.db?mode=ro',
                             uri=True)
        rows = list(db.execute('select surah, number, display_text from ayah'))
    out = {}
    for surah, ayah, text in rows:
        words = [x for x in re.split('[\u00a0 ]', text) if x]
        words = [(SIGN if j and words[j - 1] == SIGN else '') + x
                 for j, x in enumerate(words) if x != SIGN]
        # The verse's number, in the font's own signs or in digits.
        words[-1] = re.sub('[\ufc00-\ufdff\u0660-\u0669]+$', '', words[-1])
        if not words[-1]:
            words.pop()
        out[(surah, ayah)] = words
    return out


def features(word):
    """What is counted of a word: its signs, its letters by their joined
    form, the runs of joined letters, its lam-alifs."""
    letters = [c for c in word if c in LETTERS]
    f = collections.Counter(c for c in word if c not in LETTERS)
    f['1'] = 1
    joined = False
    for i, c in enumerate(letters):
        last = i + 1 == len(letters)
        on = (not last and c not in JOINS_NOT and c != '\u0621'
              and letters[i + 1] != '\u0621')
        if c == '\u0649' and not last:
            on = True
        form = ('m' if joined and on else 'i' if on else 'f' if joined
                else 'o')
        f[c + form] += 1
        joined = on
    f['runs'] = sum(1 for k in f.elements() if len(k) == 2 and k[-1] in 'fo')
    f['lam-alif'] = len(re.findall(
        '\u0644[^\u0621-\u064a]*[\u0627\u0623\u0625\u0622]', word))
    return f


# -- the ink ------------------------------------------------------------------

class Ink:
    """A piece of ink: its box, area, points, the piece it is a hole of, its
    line, its verse, whether it is a letter on the line."""
    __slots__ = 'box area points parent line verse core'.split()

    def __init__(self, box, area, points, parent=-1, line=None, verse=None,
                 core=False):
        self.box, self.area, self.points = box, area, points
        self.parent, self.line = parent, line
        self.verse, self.core = verse, core


def svg_ink(file):
    text = (lzma.open(file, 'rt', encoding='utf-8').read()
            if file.suffix == '.xz' else file.read_text(encoding='utf-8'))
    items, _ = boxes.read_page(text)
    at = collections.defaultdict(list)
    for n, (b, pts) in enumerate(items):
        at[(b, len(pts))].append(n)
    known = {}
    for verse, line, pieces, contours in boxes.page_segments(text):
        core = {id(b) for piece in pieces for b in piece[2]}
        for b, pts in contours:
            for n in at[(b, len(pts))]:
                known[n] = (line, verse, id(b) in core)
    out = []
    for n, (b, pts) in enumerate(items):
        q = np.array(pts, dtype=np.float32)
        x, y = q[:, 0], q[:, 1]
        area = abs(float(np.sum(x * np.roll(y, -1) - y * np.roll(x, -1)))) / 2
        out.append(Ink(b, area, q, -1, *known.get(n, (None, None, False))))
    # Holes.
    size = [(i.box[2] - i.box[0]) * (i.box[3] - i.box[1]) for i in out]
    order = sorted(range(len(out)), key=size.__getitem__)
    for i in order:
        b = out[i].box
        for j in order:
            c = out[j].box
            if (j != i and c[0] <= b[0] and c[1] <= b[1] and c[2] >= b[2]
                    and c[3] >= b[3] and out[j].area > out[i].area
                    and boxes.inside(tuple(out[i].points[0]), out[j].points)):
                out[i].parent = j
                break
    return out


def image_ink(record, pitch):
    """In the units of an SVG page, whose lines are 36.4 apart."""
    k = pitch / 36.4
    units = record['units']
    tops, bottoms = record['tops'], record['bottoms']

    def line_of(u):
        c = (min(u[4::4]) + max(u[6::4])) / 2
        if record['whole']:
            return round(c / k / 20)
        j = 0
        while j < len(tops) - 1 and c > bottoms[j]:
            j += 1
        return j

    lines = [line_of(u) for u in units]
    parts = []
    rows = collections.defaultdict(collections.Counter)
    for owner, runs in zip(record['owners'], record['runs']):
        a = np.array(runs, dtype=np.int32).reshape(-1, 3)
        y, x0, x1 = a.T
        points = np.concatenate([np.stack([x, y + .5], 1)
                                 for x in (x0, x1, (x0 + x1) / 2)]) / k
        box = (int(x0.min()) / k, int(y.min()) / k, int(x1.max()) / k,
               (int(y.max()) + 1) / k)
        parts.append(Ink(box, float((x1 - x0).sum()) / k / k,
                         points.astype(np.float32)))
        if owner >= 0 and box[3] - box[1] >= 8:
            for r, a0, a1 in a.tolist():
                rows[lines[owner]][r] += a1 - a0
    # The row of a line with the most ink.
    base = {j: max(c, key=lambda r: c[r]) / k for j, c in rows.items()}
    for owner, ink in zip(record['owners'], parts):
        if owner < 0:
            continue
        b, y = ink.box, base.get(lines[owner], -99)
        ink.line, ink.verse = lines[owner], tuple(units[owner][:2])
        # An alif can end well above the line.
        ink.core = (b[3] - b[1] >= 2.5 and b[1] <= y + 1 and b[3] >= y - 1
                    or b[3] - b[1] >= max(11, 2 * (b[2] - b[0]))
                    and y - 9 <= b[3] < y)
    return parts, k


def sliced(record):
    """(j, i): the piece i goes on at the right of j without a gap, where the
    app cut a letter at the edge of a word's box; with the rows of the cut."""
    ends, rows = {}, collections.Counter()
    parts = [np.array(q, dtype=np.int32).reshape(-1, 3).tolist()
             for q in record['runs']]
    for j, runs in enumerate(parts):
        for y, _, x1 in runs:
            ends[y, x1] = j
    for i, runs in enumerate(parts):
        for y, x0, _ in runs:
            j = ends.get((y, x0), i)
            if j != i:
                rows[j, i] += 1
    return rows


class Page:
    """A page's ink and the units its text is hidden by. [drawn]: from
    outlines, not a scan."""

    def __init__(self, record, ink, scale, drawn):
        self.number, self.ink, self.drawn = record['p'], ink, drawn
        self.start = record['owners']
        self.sliced = {} if drawn else sliced(record)
        # Words with room between them: a sign is not nearer the word after
        # its own (in the Shamarly print it often is).
        self.apart = not drawn and record['edition'] in APART
        self.by_hand = BY_HAND.get((record['edition'], self.number), {})
        self.words = [tuple(u[:3]) for u in record['units']]
        self.boxes = [(min(u[3::4]) / scale, min(u[4::4]) / scale,
                       max(u[5::4]) / scale, max(u[6::4]) / scale)
                      for u in record['units']]
        self.outer = [i for i, c in enumerate(ink) if c.parent < 0]
        self.own = {i: self.start[i] for i in self.outer}
        self.signs, self.sign_dots = [], set()
        if drawn:
            # An alif or a lam-alif drawn above the line is a letter too.
            tall = collections.defaultdict(list)
            for i in self.outer:
                c = ink[i]
                if c.core and c.box[3] - c.box[1] > 8:
                    tall[c.line].append((c.box[1] + c.box[3]) / 2)
            base = {k: float(np.median(v)) + 2 for k, v in tall.items()}
            for i in self.outer:
                c = ink[i]
                w, h = c.box[2] - c.box[0], c.box[3] - c.box[1]
                if (not c.core and h >= 12 and h > w and c.line in base
                        and c.box[3] >= base[c.line] - 3
                        and c.box[1] <= base[c.line] - 6):
                    c.core = True
        self.area = {i: ink[i].area for i in self.outer}
        self.holed = {c.parent for c in ink}
        for c in ink:
            if c.parent in self.area:
                self.area[c.parent] -= c.area
        self._dense = {}

    def outline(self, j):
        """Points of its edge, at most about a unit apart."""
        if j not in self._dense:
            q = self.ink[j].points
            if self.drawn:
                out = []
                for a, b in zip(q, np.roll(q, -1, 0)):
                    m = max(1, math.ceil(np.hypot(*(b - a))))
                    out.append(a + (b - a) * np.arange(m)[:, None] / m)
                q = np.concatenate(out)
            self._dense[j] = q
        return self._dense[j]

    def gap(self, i, j):
        a, b = self.outline(i), self.outline(j)
        return math.sqrt(((a[:, None] - b[None]) ** 2).sum(2).min())

    def find_signs(self, texts):
        """The dots of each ۞, which are no word's marks."""
        for w, (s, a, n) in enumerate(self.words):
            words = texts.get((s, a), [])
            if not n or n > len(words) or words[n - 1][0] != SIGN:
                continue
            small = [(i, (b[0] + b[2]) / 2, (b[1] + b[3]) / 2)
                     for i in self.outer for b in [self.ink[i].box]
                     if b[2] - b[0] < 5 and b[3] - b[1] < 5
                     and self.own[i] >= 0]
            box, best = self.boxes[w], None
            for _, x, y in small:
                group = [j for j, u, v in small
                         if (u - x) ** 2 + (v - y) ** 2 < 5.5 ** 2]
                if len(group) < 8:
                    continue
                d = abs(y - (box[1] + box[3]) / 2) * 3 + abs(x - box[2])
                if (best is None or d < best[0] - 1
                        or d < best[0] + 1 and len(group) > len(best[1])):
                    best = (d, group)
            if best and best[0] < 120:
                self.signs.append((best[1], w))
                self.sign_dots.update(best[1])


# -- the text -----------------------------------------------------------------

# Letters that look alike once their dots are off.
SHAPES = {
    'بتثنيئى': 'B', 'جحخ': 'J', 'دذ': 'D', 'رز': 'R', 'سش': 'S',
    'صض': 'C', 'طظ': 'T', 'عغ': 'E', 'فق': 'F', 'ك': 'K', 'ل': 'L',
    'م': 'M', 'هة': 'h', 'وؤ': 'W', 'اأٱآ': 'A', 'إ': 'I',
}
SHAPE = {c: k for cs, k in SHAPES.items() for c in cs} | {'\u06d2': 'B'}
# The dot of a wasl alif in the Maghribi prints: above, below, beside it.
WASL = '\u06ec\u06ea\u06df'
LAST = {'ن': 'N', 'ي': 'Y', 'ى': 'Y', 'ئ': 'Y', '\u06d2': 'Y', 'ق': 'Q'}


def parse(word):
    """The groups of joined letters of [word], each (its shape, its letters),
    and its signs, each (type, where it stands): in the group and at the
    letter, or, of a lone hamza, ('h', the group it stands before)."""
    chars = [c for c in word if c != SIGN]
    letters = [i for i, c in enumerate(chars) if c in LETTERS]
    groups, at, current = [], {}, None
    for q, i in enumerate(letters):
        c = chars[i]
        if c == 'ء':
            current, at[i] = None, None
            continue
        if current is None:
            groups.append([])
            current = groups[-1]
        current.append(c)
        at[i] = (len(groups) - 1, len(current) - 1)
        after = chars[letters[q + 1]] if q + 1 < len(letters) else None
        if after in (None, 'ء') or c in JOINS_NOT and c != 'ى':
            current = None
    shaped = [
        (('' if len(g) > 1 else 'o') + ''.join(SHAPE[c] for c in g[:-1])
         + LAST.get(g[-1], SHAPE[g[-1]]), g) for g in groups]
    signs, last, seen = [], (0, 0), 0
    for i, c in enumerate(chars):
        if i in at:
            if at[i] is None:
                last = ('h', seen)
                signs.append((('hamza',), last))
                continue
            last, seen = at[i], at[i][0] + 1
            end = last[1] == len(groups[last[0]]) - 1
            # A hamza with a kasra can stand under its letter.
            low = c in 'ئؤ' and any(
                x in '\u0650\u0656\u064d' for x in chars[i + 1:i + 3])
            signs.append((('dot', c + ('f' if end else 'm')
                           + ('_' if low else '')), last))
        elif c not in '\u0640\u200d\u200f\u06e4':  # nor a sajda's line
            # The vowel of a bare alif: a bar or a foot drawn with it, in the
            # Maghribi prints, or nothing.
            bare = i and chars[i - 1] == 'ا' and c in '\u064e\u064f\u0650'
            if bare and i == 1 and chars[2:3] and chars[2] in WASL:
                continue  # only the dot by it is a piece, where it says
            signs.append(
                (('sign', ('' if not bare else 'ا' if i == 1 else 'xا') + c),
                 last))
    return shaped, signs


# -- letters ------------------------------------------------------------------

def longest(b):
    return max(b[2] - b[0], b[3] - b[1])


class Text:
    """The text of a page beside its ink. [groups]: (word, shape, letters);
    [signs]: (word, type, group, where in it, groups of the word or None).
    A word is its unit's index, or ('v', surah, ayah, n) in a verse known by
    its lines only."""

    def __init__(self, page, texts):
        self.page, ink = page, page.ink
        self.stars = {} if page.drawn else self.find_stars()
        apart = {*self.stars, *self.stars.values()}
        self.outer = [i for i in page.outer if page.own[i] >= 0
                      and longest(ink[i].box) >= .2 and i not in apart]
        # The base of each line, and which lines are one row: a line cut in
        # two by its tall and low letters is one.
        tall = collections.defaultdict(list)
        for i in self.outer:
            c = ink[i]
            if c.core and c.box[3] - c.box[1] > 8 and c.line is not None:
                tall[c.line].append((c.box[1] + c.box[3]) / 2)
        self.base = {k: float(np.median(v)) + 2 for k, v in tall.items()}
        self.row, last = {}, None
        for line, b in sorted(self.base.items(), key=lambda t: t[1]):
            self.row[line] = (self.row[last] if last is not None
                              and b - self.base[last] < 14 else line)
            last = line
        self.scale = 1.0
        items, seen = [], set()
        self.lines_of = collections.defaultdict(list)
        for w in sorted(range(len(page.words)),
                        key=lambda w: (page.words[w][:2], w)):
            s, a, n = page.words[w]
            words = texts.get((s, a), [])
            if n:
                items.append((w, (s, a), words[n - 1]))
                continue
            self.lines_of[(s, a)].append(w)
            if (s, a) not in seen:
                seen.add((s, a))
                items += [(('v', s, a, k), (s, a), x)
                          for k, x in enumerate(words)]
        self.groups, self.signs, self.verse, self.starred = [], [], [], set()
        self.first = set()
        for w, v, text in items:
            groups, signs = parse(text)
            r = len(self.groups)
            self.first.add(r)
            if text.startswith(SIGN):
                self.starred.add(r)
            self.verse += [v] * len(groups)
            self.groups += [(w, shape, ls) for shape, ls in groups]
            for kind, (g, k) in signs:
                if g == 'h':
                    self.signs.append((w, kind, r, k, len(groups)))
                else:
                    self.signs.append(
                        (w, kind, r + g, (k + .5) / len(groups[g][1]), None))
        # Words of a verse known by its lines can be on the page before or
        # after.
        self.head = self.tail = 0
        if items and isinstance(items[0][0], tuple):
            self.head = self.verse.count(items[0][1])
        if items and isinstance(items[-1][0], tuple):
            self.tail = self.verse.count(items[-1][1])
        self.at, self.joined, self.unit = {}, set(), {}

    def find_stars(self):
        """The ۞ of a page image: a small dot amid a big round ornament."""
        page, out = self.page, {}
        box = {i: page.ink[i].box for i in page.outer if page.own[i] >= 0}
        for i, b in box.items():
            if not (13 < b[2] - b[0] < 20 and 15 < b[3] - b[1] < 23
                    and page.area[i] > 95):
                continue
            for j, c in box.items():
                if (j != i and longest(c) < 3.6
                        and abs(c[0] + c[2] - b[0] - b[2]) < 3
                        and abs(c[1] + c[3] - b[1] - b[3]) < 3):
                    out[i] = j
        return out

    def is_letter(self, i):
        c = self.page.ink[i]
        w = (c.box[2] - c.box[0]) / self.scale
        h = (c.box[3] - c.box[1]) / self.scale
        if c.line not in self.base:
            return False
        if h >= 10 or c.core and (max(w, h) >= BIG or w >= 4.4 and h >= 4.8):
            return True
        # A narrow heh by itself: round a hole, and taller than a small waw.
        if (c.core and self.page.drawn and h >= 5.8 and w >= 4
                and i in self.page.holed):
            return True
        # Of a scan: a short alif, a heh by itself.
        middle = (c.box[1] + c.box[3]) / 2 - self.base[c.line]
        return not self.page.drawn and (
            h >= 8 and h > 2.2 * w
            or min(w, h) >= 4 and -8 * self.scale < middle < 3 * self.scale)

    def place(self, i):
        """Top and bottom against the line's base, width, height."""
        b, base = self.page.ink[i].box, self.base[self.page.ink[i].line]
        return np.array([b[1] - base, b[3] - base, b[2] - b[0],
                         b[3] - b[1]]) / self.scale

    def of(self, w):
        """The unit of a word."""
        return self.unit[w] if isinstance(w, tuple) else w

    def settle_units(self):
        """Of each word of a verse known by its lines: the line that most of
        its letters are on."""
        votes = collections.defaultdict(collections.Counter)
        for g, i in self.at.items():
            w, b = self.groups[g][0], self.page.ink[i].box
            if not isinstance(w, tuple):
                continue
            x, y = (b[0] + b[2]) / 2, (b[1] + b[3]) / 2
            for u in self.lines_of[w[1:3]]:
                c = self.page.boxes[u]
                over = (max(0, min(b[2], c[2]) - max(b[0], c[0]))
                        * max(0, min(b[3], c[3]) - max(b[1], c[1])))
                far = math.hypot(max(0, c[0] - x, x - c[2]),
                                 2 * max(0, c[1] - y, y - c[3]))
                votes[w][u] += over + 1e-3 / (1 + far)
        self.unit = {w: v.most_common(1)[0][0] for w, v in votes.items()}
        found = list(self.unit)
        for w, _, _ in self.groups:
            if isinstance(w, tuple) and w not in self.unit:
                near = [k for k in found if k[:3] == w[:3]]
                self.unit[w] = (
                    self.unit[min(near, key=lambda k: abs(k[3] - w[3]))]
                    if near else self.lines_of[w[1:3]][0])


# A letter piece is at least this long.
BIG = 7.4


def like(shape):
    """Shapes seen too seldom are taken as those of like letters."""
    s = shape.lstrip('o')
    return any(c in 'AILKT' for c in s), s[-1], min(len(s), 6)


class Shapes:
    """How each group of letters is drawn: the median and the spread of its
    [Text.place], from the words with as many pieces as groups."""

    def __init__(self, pages, own):
        seen = collections.defaultdict(list)
        for p, t in pages.items():
            pieces = collections.defaultdict(list)
            for i in t.outer:
                if t.is_letter(i):
                    pieces[own[p][i]].append(i)
            groups = collections.defaultdict(list)
            for w, shape, _ in t.groups:
                if not isinstance(w, tuple):
                    groups[w].append(shape)
            for w, shapes in groups.items():
                q = sorted(pieces[w], key=lambda i: -t.page.ink[i].box[2])
                if len(q) == len(shapes):
                    for shape, i in zip(shapes, q):
                        seen[shape].append(t.place(i))
        alike = collections.defaultdict(list)
        for shape, v in seen.items():
            alike[like(shape)] += v
        self.of = {k: spread(v) for k, v in seen.items()}
        self.alike = {k: spread(v) for k, v in alike.items()}

    def get(self, shape, letters):
        t = self.of.get(shape)
        if t is None or t[2] < 4 or t[0][2] < 1.8 * len(letters):
            t = self.alike.get(like(shape)) or (
                np.array([-18., 6., 8. * len(letters), 24.]),
                np.array([6., 5., 8., 8.]), 1)
        return t


def spread(v):
    v = np.array(v)
    m = np.median(v, 0)
    return m, np.median(np.abs(v - m), 0) * 1.48, len(v)


def letter_costs(t, pieces, shapes, own):
    """What it costs each group to be each piece, and to be it together with
    the next group (letters that touch)."""
    x = np.array([t.place(i) for i in pieces]).reshape(-1, 4)
    cap = 6. if t.page.drawn else 10.

    def cost(top, bottom, width, s_top, s_bottom, s_width):
        # A joined line can be drawn out, but not shortened.
        d = np.log(np.maximum(x[:, 2], 1) / max(width, 1)) / s_width
        return (np.minimum(((x[:, 0] - top) / s_top) ** 2 / 2, cap)
                + np.minimum(((x[:, 1] - bottom) / s_bottom) ** 2 / 2, cap)
                + np.minimum(d * d / 2, np.where(d < 0, cap, 3.)))

    known = [shapes.get(shape, ls) for _, shape, ls in t.groups]
    one = np.zeros((len(known), len(pieces)))
    two = np.full((len(known), len(pieces)), 1e3)
    for g, (m, s, n) in enumerate(known):
        s = s * (1 + 6 / n)
        one[g] = cost(m[0], m[1], m[2], max(s[0], 1.2) * (1 + 3 / n),
                      max(s[1], 1.2) * (1 + 3 / n),
                      max(.18 * (1 + 6 / n), s[2] / max(m[2], 1)))
        if g + 1 < len(known):
            q = known[g + 1][0]
            two[g] = cost(min(m[0], q[0]), max(m[1], q[1]), m[2] + q[2] - 1,
                          1.5, 1.5, .18)
    # Another word than the rules say asks for more.
    words = t.page.words
    now = [words[own[i]] if words[own[i]][2] else words[own[i]][:2]
           for i in pieces]
    known = [w[1:3] if isinstance(w, tuple) else words[w]
             for w, _, _ in t.groups]
    other = np.array([[a != b for b in now] for a in known]).reshape(one.shape)
    more = 1. if t.page.drawn else 4.
    one += more * other
    two[:-1] += more * (other[:-1] & other[1:])
    return one, two


def beside(a, b):
    """Whether letters stand so far over each other that the eye may read
    them in either order."""
    both = min(a[2], b[2]) - max(a[0], b[0])
    return both > .4 * min(a[2] - a[0], b[2] - b[0])


def align(t, shapes, own, slack=9):
    """The page's groups and letter pieces, both in reading order, matched at
    the least cost; its [own] is by the words now, for where to look."""
    ink = t.page.ink

    def row(i):
        return t.base[t.row[ink[i].line]]

    pieces = sorted((i for i in t.outer if t.is_letter(i)),
                    key=lambda i: (row(i), -(ink[i].box[0] + ink[i].box[2])))
    n, m = len(pieces), len(t.groups)
    one, two = letter_costs(t, pieces, shapes, t.page.own)
    drawn = t.page.drawn
    touch, touch_words, swap = (6., 0., 6.) if drawn else (5., 4., 1e3)
    no_piece = 9.
    no_group = []
    for i in pieces:
        b = ink[i].box
        big = longest(b) >= BIG * t.scale
        no_group.append(
            14. if not drawn and longest(b) >= BIG * 1.3 * t.scale
            else 9. if ink[i].core and big
            or b[3] - b[1] >= (10 if drawn else 8) * t.scale else 1.5)
    new_row = [k > 0 and k < n and row(pieces[k]) != row(pieces[k - 1])
               for k in range(n + 1)]
    # Where the pieces of each group are now, about.
    here = collections.defaultdict(list)
    for k, i in enumerate(pieces):
        w = t.page.words[own[i]]
        here[own[i] if w[2] else ('v', *w[:2])].append(k)
    low, high, last = [], [], 0
    for w, _, _ in t.groups:
        k = here.get(w[:3] if isinstance(w, tuple) else w)
        low.append(k[0] if k else last)
        last = k[-1] + 1 if k else last
        high.append(last)
    for g in range(m - 2, -1, -1):
        low[g] = min(low[g], low[g + 1])
    for g in range(1, m):
        high[g] = max(high[g], high[g - 1])
    best = np.full((m + 1, n + 1), np.inf)
    came = {}
    best[0, 0] = 0
    for g in range(1, t.head + 1):
        if g in t.first:
            best[g, 0] = 0
    for g in range(m + 1):
        a = max(0, (low[g] if g < m else n) - slack) if g else 0
        z = min(n, (high[g] if g < m else n) + slack)
        for i in range(a, z + 1):
            v = best[g, i]
            if not np.isfinite(v):
                continue

            def step(g2, i2, cost, how):
                if v + cost < best[g2, i2]:
                    best[g2, i2] = v + cost
                    came[g2, i2] = g, i, how

            if i < n:
                step(g, i + 1, no_group[i], 'no group')
            if g < m:
                step(g + 1, i, no_piece, 'no piece')
            if i == n or g == m:
                continue
            # A row that begins inside a word.
            broken = 10. if new_row[i] and g not in t.first else 0.
            step(g + 1, i + 1, one[g, i] + broken, 'one')
            if g + 1 < m:
                step(g + 2, i + 1, two[g, i] + touch + broken
                     + (touch_words if g + 1 in t.first else 0.), 'two')
                if (i + 1 < n and not new_row[i + 1]
                        and beside(ink[pieces[i]].box, ink[pieces[i + 1]].box)):
                    step(g + 2, i + 2, one[g, i + 1] + one[g + 1, i] + swap
                         + broken, 'swapped')
    ends = [m] + [g for g in range(m - t.tail, m) if g in t.first]
    g, i = min(ends, key=lambda g: best[g, n]), n
    if not np.isfinite(best[g, i]):
        sys.exit(f'no match of the letters of page {t.page.number}')
    t.at, t.joined = {}, set()
    while (g, i) in came:
        a, b, how = came[g, i]
        if how in ('one', 'two'):
            t.at[a] = pieces[b]
        if how == 'two':
            t.at[a + 1] = pieces[b]
            t.joined.add(a)
        if how == 'swapped':
            t.at[a], t.at[a + 1] = pieces[b + 1], pieces[b]
        g, i = a, b


def settle_size(t, shapes):
    """The size of the page's script and each line's base, by the letters
    matched."""
    rows, sizes = collections.defaultdict(list), []
    for g, i in t.at.items():
        known = shapes.of.get(t.groups[g][1])
        if known is None or known[2] < 4:
            continue
        b = t.page.ink[i].box
        if known[0][3] > 8:
            sizes.append((b[3] - b[1]) / known[0][3])
        rows[t.page.ink[i].line].append((b, known[0]))
    if len(sizes) >= 15:
        k = float(np.median(sizes))
        t.scale = k if abs(k - 1) > .04 else 1.
    for line, v in rows.items():
        if len(v) >= 3:
            t.base[line] = float(np.median([
                (b[1] - m[0] * t.scale + b[3] - m[1] * t.scale) / 2
                for b, m in v]))


def match_letters(pages):
    """Sets each [Text.at]; page -> the unit of each of its pieces so far."""
    own = {p: dict(t.page.own) for p, t in pages.items()}
    # The opening pages are written smaller.
    high = {p: np.median([b[3] - b[1] for i in t.outer if t.page.ink[i].core
                          for b in [t.page.ink[i].box] if b[3] - b[1] > 12]
                         or [np.nan]) for p, t in pages.items()}
    middle = np.nanmedian(list(high.values()))
    for p, t in pages.items():
        k = float(high[p] / middle)
        t.scale = k if abs(k - 1) > .06 else 1.
    for _ in range(3):
        shapes = Shapes(pages, own)
        new = {}
        for p, t in pages.items():
            align(t, shapes, own[p])
            for _ in range(2):
                settle_size(t, shapes)
                align(t, shapes, own[p])
            t.settle_units()
            new[p] = dict(own[p])
            for g, i in t.at.items():
                new[p][i] = t.of(t.groups[g][0])
            for g in t.joined:
                # Two words in one piece: whose it was, if one of theirs.
                i, two = t.at[g], [t.of(t.groups[k][0]) for k in (g, g + 1)]
                new[p][i] = own[p][i] if own[p][i] in two else two[1]
        own = new
    return own


# -- signs --------------------------------------------------------------------

ABOVE = set('\u064b\u064c\u064e\u064f\u0651\u0652\u0653\u0654\u0657\u065c'
            '\u065e\u0670\u0671\u06d6\u06d7\u06d8\u06d9\u06da\u06db\u06dc'
            '\u06df\u06e0\u06e1\u06e2\u06e4\u06e7\u06e8\u06ec')
PAUSES = set('\u06d6\u06d7\u06d8\u06d9\u06da\u06db\u06dc')
BELOW = set('\u064d\u0650\u0655\u0656\u06e3\u06ea\u06ed')
# Width and height, about, until the edition tells.
SIZE = {
    '\u064b': (7, 4), '\u064c': (6.5, 7), '\u064d': (7, 4), '\u064e': (7, 4),
    '\u064f': (6.5, 7), '\u0650': (7, 4), '\u0651': (7, 5.5),
    '\u0652': (5, 5.5), '\u0653': (9, 4), '\u0654': (4, 4.3),
    '\u0655': (4, 4.3), '\u0656': (7, 4), '\u0657': (7, 4),
    '\u065e': (6.5, 7), '\u0670': (2.3, 6.2), '\u06e1': (5, 4),
}


def first_guess(kind, k):
    """Where the [k]th piece of a sign is and how big, before any is seen."""
    if kind[0] == 'hamza':
        y, w, h = -4., 5, 6
    elif kind[0] == 'sign':
        c = kind[1][-1]
        y = -20. if c in ABOVE else 9. if c in BELOW else -4.
        w, h = SIZE.get(c, (5, 5))
    else:
        c = kind[1][0]
        y = 6. if c in 'بجيإ' or kind[1][-1] == '_' else -12.
        w, h = ((4, 4.3) if c in 'أإؤئ' else (6, 4) if c == '\u0671'
                else (5, 3) if c in 'تقيةثش' else (5, 5) if c == 'ك'
                else (2.7, 2.7))
    return (np.array([0., y + 3 * k, math.log(w), math.log(h)]),
            np.array([4., 6., .3, .3]), 0)


def far_off(r):
    a = np.abs(r)
    return np.where(a < 3, a * a / 2, 3 * a - 4.5)


def places_of_signs(t):
    """One per sign: (word, type, letter, x, base, width), or None."""
    ink, at, out, part = t.page.ink, t.at, [], {}
    for g in t.joined:
        a, b = len(t.groups[g][2]), len(t.groups[g + 1][2])
        part[g], part[g + 1] = (0, a / (a + b)), (a / (a + b), 1)

    def near(*groups):
        return next((g for g in groups if g in at), None)

    for w, kind, g, x, groups in t.signs:
        if groups is not None:  # a lone hamza, or on one
            before = at.get(g + x - 1) if x else None
            after = at.get(g + x) if x < groups else None
            i = before if before is not None else after
            left = i is not after
            if i is None:
                k = near(g - 1, g + x + 1, g - 2, g + x + 2)
                if k is None:
                    out.append(None)
                    continue
                i, left = at[k], True
            b = ink[i].box
            out.append((w, kind, 'n' if before is None else 'p',
                        b[0] if left else b[2], t.base[ink[i].line], 0.))
            continue
        i = at.get(g)
        if i is None:
            k = near(g - 1, g + 1, g - 2, g + 2)
            if k is None:
                out.append(None)
                continue
            i, width = at[k], 8.
            at_x = ink[i].box[0] if k < g else ink[i].box[2]
        else:
            b, (u, v) = ink[i].box, part.get(g, (0, 1))
            width = (b[2] - b[0]) * (v - u)
            at_x = b[2] - u * (b[2] - b[0]) - x * width
        _, shape, letters = t.groups[g]
        letter = shape.removeprefix('o')[min(len(letters) - 1,
                                             int(x * len(letters)))]
        out.append((w, kind, letter, at_x, t.base[ink[i].line], width))
    return out


class Signs:
    """How the edition draws its signs: how many pieces each, where on each
    letter, how big."""

    def __init__(self, pages, own):
        self.pages = pages
        self.least = .12 if all(t.page.drawn for t in pages.values()) else .25
        self.known = {}
        self.places = {p: places_of_signs(t) for p, t in pages.items()}
        # Signs of letters that have no piece: no telling where they are.
        self.adrift = {
            p: {q for q, s in zip(self.places[p], t.signs)
                if q and s[4] is None and s[2] not in t.at}
            for p, t in pages.items()}
        self.count(own)
        # From the words with as many small pieces as signs.
        for turn in range(4):
            seen = collections.defaultdict(list)
            for p, t in pages.items():
                if t.scale != 1 or turn > 1 and p % 3:
                    continue
                pieces, slots = (collections.defaultdict(list)
                                 for _ in range(2))
                for i in self.small(t):
                    pieces[own[p][i]].append(i)
                for q in self.slots(p):
                    if not isinstance(q[0], tuple):
                        slots[q[0]].append(q)
                for w, qs in slots.items():
                    if len(pieces[w]) != len(qs):
                        continue
                    x = self.look(t, pieces[w])
                    a, b = linear_sum_assignment(self.cost(qs, x))
                    self.note(seen, [(qs[j], x[k]) for j, k in zip(a, b)])
            self.known = {k: spread(v) for k, v in seen.items()}

    def small(self, t):
        big = set(t.at.values()) | t.page.sign_dots
        return [i for i in t.outer if i not in big]

    def count(self, own):
        """Least squares, in which words shared wrongly count for little."""
        rows, have, place = [], [], {}
        for p, t in self.pages.items():
            n = collections.Counter(own[p][i] for i in self.small(t))
            signs = collections.defaultdict(collections.Counter)
            for w, kind, *_ in t.signs:
                signs[w][kind] += 1
            for w, (_, _, k) in enumerate(t.page.words):
                if k:
                    rows.append({place.setdefault(k, len(place)): v
                                 for k, v in signs[w].items()})
                    have.append(n[w])
        x, y = np.zeros((len(rows), len(place))), np.array(have, float)
        for r, row in enumerate(rows):
            for k, v in row.items():
                x[r, k] = v
        weight = np.ones(len(y))
        for _ in range(20):
            c = np.linalg.solve((x * weight[:, None]).T @ x
                                + 1e-3 * np.eye(x.shape[1]),
                                (x * weight[:, None]).T @ y)
            weight = 1 / np.maximum(np.abs(y - x @ c) / .2, 1) ** 1.5
        often = x.sum(0)
        self.pieces = {
            kind: max(0 if often[k] >= 5 else 1, int(round(float(c[k]))))
            for kind, k in place.items()}

    def slots(self, p):
        return [(*q, k) for q in self.places[p] if q
                for k in range(self.pieces.get(q[1], 1))]

    def look(self, t, pieces):
        """Middle, and the logarithms of width and height."""
        return np.array([
            ((b[0] + b[2]) / 2, (b[1] + b[3]) / 2,
             math.log(max(b[2] - b[0], .3) / t.scale),
             math.log(max(b[3] - b[1], .3) / t.scale))
            for i in pieces for b in [t.page.ink[i].box]]).reshape(-1, 4)

    def known_of(self, q):
        _, kind, letter, _, _, _, k = q
        all_ = self.known.get((kind, k))
        here = self.known.get((kind, letter, k))
        if all_ is None or all_[2] < 8:
            return first_guess(kind, k)
        if here is None or here[2] < 8:
            return all_
        # Its place by the letter it is on, its size as everywhere.
        return (np.concatenate([here[0][:2], all_[0][2:]]),
                np.concatenate([here[1][:2], all_[1][2:]]), here[2])

    def cost(self, slots, x, scale=1.):
        out = np.zeros((len(slots), len(x)))
        for j, q in enumerate(slots):
            m, s, _ = self.known_of(q)
            out[j] = (
                far_off((x[:, 0] - q[3] - m[0] * scale)
                        / (max(s[0], 1.5) + .05 * q[5]))
                + far_off((x[:, 1] - q[4] - m[1] * scale) / max(s[1], 1.2))
                + far_off((x[:, 2] - m[2]) / max(s[2], self.least))
                + far_off((x[:, 3] - m[3]) / max(s[3], self.least)))
        return out

    def note(self, seen, pairs):
        """Adds matches to [seen]; the pieces of one sign always in the same
        order: the bigger first, else from the top."""
        signs = collections.defaultdict(list)
        for q, f in pairs:
            signs[q[:6]].append((q[6], f))
        for q, v in signs.items():
            area = [f[2] + f[3] for _, f in v]
            by = ((lambda f: -(f[2] + f[3])) if max(area) - min(area) > .6
                  else (lambda f: f[1]))
            for k, f in zip(sorted(k for k, _ in v),
                            sorted((f for _, f in v), key=by)):
                f = (f[0] - q[3], f[1] - q[4], f[2], f[3])
                seen[q[1], q[2], k].append(f)
                seen[q[1], k].append(f)

    def match(self, p):
        """piece -> (its slot, the cost); and the slots without a piece."""
        t, slots = self.pages[p], self.slots(p)
        pieces = self.small(t)
        x = self.look(t, pieces)
        c = self.cost(slots, x, t.scale)
        if not t.page.drawn:
            # The rules are seldom wrong where words have room.
            now = np.array([t.page.own[i] for i in pieces])
            c += [7.5 * (now != t.of(q[0])) for q in slots]
            if t.page.apart:
                c += [30. * (now > t.of(q[0])) * (q[1][-1] not in PAUSES)
                      for q in slots]
        n, m = c.shape
        square = np.zeros((n + m, n + m))
        square[:n, :m] = np.minimum(c, 1e4)
        square[:n, m:] = square[n:, :m] = 1e6
        alone = 14. if t.page.drawn else 7.
        square[np.arange(n), m + np.arange(n)] = alone
        square[n + np.arange(m), np.arange(m)] = alone
        found, without = {}, []
        for a, b in zip(*linear_sum_assignment(square)):
            if a < n and b < m:
                found[pieces[b]] = slots[a], float(c[a, b])
            elif a < n:
                without.append(slots[a])
        return found, without

    def refine(self):
        """Learns again from a third of the pages, as matched."""
        seen = collections.defaultdict(list)
        for p, t in self.pages.items():
            if p % 3 or t.scale != 1:
                continue
            found, signs = self.match(p)[0], collections.defaultdict(list)
            x = self.look(t, found)
            for (q, cost), f in zip(found.values(), x):
                if cost < 8:
                    signs[q[:6]].append((q, f))
            for v in signs.values():
                if len(v) == self.pieces.get(v[0][0][1], 1):
                    self.note(seen, v)
        self.known = {k: spread(v) for k, v in seen.items()}


# How much nearer the ink of another word must be than that of the rules'.
NEARER = 1.2
# A piece this far from a word's ink is no part of its letters.
FLOATS = 2.


def like_pause(ink):
    """Whether a scan's piece has the shape of ۖ ۗ or ۚ ۙ, and is no stroke,
    hamza or damma, by the units of [Ink]."""
    y, x = ink.points[:, 1], ink.points[:, 0]
    w, h = ink.box[2] - ink.box[0], ink.box[3] - ink.box[1]
    rows = np.unique(y, return_counts=True)[1]  # each run has three points
    low = y > np.median(y)
    lean = abs(x[~low].mean() - x[low].mean()) / w if low.any() else 0
    if w >= 9:
        return rows.max() >= 9 and lean <= .25
    return rows.max() >= 6 and lean <= .12 and h >= 5.5


def more_pauses(t, signs, loose):
    """The pause signs that a print has and the text has not, between two
    lines: piece -> the word of the line below that ends under it."""
    known = [signs.known[k] for c in sorted(PAUSES)
             for k in [(('sign', c), 0)]
             if k in signs.known and signs.known[k][2] >= 8]
    ends = collections.defaultdict(dict)
    for g, i in t.at.items():
        c, w = t.page.ink[i], t.groups[g][0]
        x = ends[c.line].get(w, 1e9)
        ends[c.line][w] = min(x, c.box[0])
    out, box = {}, {}
    for i in loose:
        if not like_pause(t.page.ink[i]):
            continue
        b = t.page.ink[i].box
        # Its middle is a little before the word's end.
        x, y = (b[0] + b[2]) / 2 - 5, (b[1] + b[3]) / 2
        w, h = (math.log(max(v, .3) / t.scale)
                for v in (b[2] - b[0], b[3] - b[1]))
        cost, line = min(
            ((sum(float(far_off((v - m[k]) / max(s[k], a)))
                  for k, v, a in ((1, (y - t.base[j]) / t.scale, 1.2),
                                  (2, w, signs.least), (3, h, signs.least))),
              j) for m, s, _ in known for j in ends), default=(99., 0))
        if cost < 6:
            out[i] = t.of(min(ends[line], key=lambda k: abs(ends[line][k] - x)))
            box[i] = b
    for i in loose:
        b = t.page.ink[i].box
        if i not in out and b[2] - b[0] < 4:
            # The dot of one.
            for k, c in box.items():
                if (c[0] - 1 <= b[0] and b[2] <= c[2] + 1
                        and c[1] - 1 <= b[1] and b[3] <= c[3] + 1):
                    out[i] = out[k]
    return out


def stands_alone(b):
    """Whether an outlined piece has the size of a pause sign."""
    return 6 < b[2] - b[0] < 12 and 5 < b[3] - b[1] < 9.5


def under(t, sure, b, now):
    """The word that the pause sign at [b] stands over: the one it has [now]
    when that has letters below it, else the one that ends nearest."""
    x, ends = (b[0] + b[2]) / 2, {}
    for i in set(t.at.values()):
        c = t.page.ink[i].box
        if (c[1] > b[1] - 2 and c[3] - b[3] < 32 * t.scale
                and c[0] - 12 < x < c[2] + 12):
            ends[sure[i]] = min(abs(x - c[0]), ends.get(sure[i], 1e9))
    return now if now in ends or not ends else min(ends, key=ends.get)


def put_in_order(t, found, own):
    """Two signs of a shape between two words, each given to the other's
    word: the right one is of the word on the right."""
    ink, spans = t.page.ink, collections.defaultdict(list)
    for i in set(t.at.values()):
        spans[own[i]].append(ink[i].box)
    at = {w: (min(b[0] for b in v) + max(b[2] for b in v),
              sum(b[1] + b[3] for b in v) / len(v) / 2)
          for w, v in spans.items()}
    small = sorted((ink[i].box[0] + ink[i].box[2], i) for i in found
                   if own[i] in at)
    for n, (x, i) in enumerate(small):
        for z, j in small[n + 1:]:
            if z - x > 32:
                break
            v, w = own[i], own[j]
            b, c = ink[i].box, ink[j].box
            if (v != w and z - x > 2 and at[v][0] > at[w][0]
                    and abs(at[v][1] - at[w][1]) < 8
                    and abs(b[1] + b[3] - c[1] - c[3]) < 18
                    and all(abs(math.log((b[k + 2] - b[k] + .1)
                                         / (c[k + 2] - c[k] + .1))) < .3
                            for k in (0, 1))):
                own[i], own[j] = w, v


def owners(t, signs, p, letters):
    """The unit of each piece of page [p], and the cost of each match."""
    page = t.page
    found, without = signs.match(p)
    sure = {i: letters[i] for i in t.at.values()}
    sure |= {i: t.of(q[0]) for i, (q, _) in found.items()}
    put_in_order(t, found, sure)
    for dots, w in page.signs:
        sure |= dict.fromkeys(dots, w)
    own = {**page.own, **sure}
    for i, j in t.stars.items():
        # An ornament goes with the word it stands before.
        b, s, at = page.ink[i].box, page.words[page.own[i]], []
        for g in t.starred & t.at.keys():
            c = page.ink[t.at[g]].box
            if (abs(c[1] + c[3] - b[1] - b[3]) < 28 and c[2] < b[0] + 3):
                at.append((b[0] - c[2], g))
        if at and (s[2] or all(t.verse[g] != s[:2] for _, g in at)):
            own[i] = t.of(t.groups[min(at)[1]][0])
        own[j] = own[i]
    lost = [(q[3] + m[0] * t.scale, q[4] + m[1] * t.scale, t.of(q[0]))
            for q in without if q[:6] not in signs.adrift[p]
            for m in [signs.known_of(q)[0]]]
    pauses = {} if page.drawn or page.apart else more_pauses(
        t, signs, [i for i in t.outer
                   if i not in sure and i not in t.stars
                   and i not in t.stars.values()])
    for i in t.outer:
        if i in sure:
            continue
        b = page.ink[i].box
        if i in pauses:
            own[i] = pauses[i]
            continue
        if page.drawn and (
                stands_alone(b) or any(
                    k not in sure and stands_alone(c)
                    and c[0] - 1 < b[0] and b[2] < c[2] + 1
                    and c[1] - 1 < b[1] and b[3] < c[3] + 1
                    for k in t.outer for c in [page.ink[k].box])):
            # A pause sign that the print has and the text has not.
            own[i] = under(t, sure, b, own[i])
            continue
        apart = {}
        for k in sure:
            c = page.ink[k].box
            apart[k] = math.hypot(max(0, b[0] - c[2], c[0] - b[2]),
                                  max(0, b[1] - c[3], c[1] - b[3]))
        least = min(apart.values()) + 4
        gaps = {}
        for k, x in apart.items():
            if x <= least:
                w = sure[k]
                gaps[w] = min(page.gap(i, k), gaps.get(w, 1e9))
        # The rules' word when it is about as near, in a scan; else that of
        # a sign without a piece that should be there (two signs in one
        # piece); else the word of the nearest ink.
        near = gaps.get(own[i], 1e9) <= min(gaps.values()) + NEARER
        if near and not page.drawn:
            continue
        dot = b[2] - b[0] < 4 and b[3] - b[1] < 4
        over = collections.Counter(
            w for x, y, w in lost
            if b[0] - 4 <= x <= b[2] + 4 and b[1] - 4 <= y <= b[3] + 4)
        if over and (page.drawn or not dot):
            own[i] = over.most_common(1)[0][0]
            continue
        if near:
            continue
        w = min(gaps, key=gaps.get)
        if page.apart and w > own[i] and gaps[w] > FLOATS:
            # A pause sign that this print has and the text has not: it goes
            # with the word before it.
            continue
        own[i] = w
    # The end of a kaf's stroke, over the word before, is the kaf's.
    kaf = {own[t.at[g]] for g in t.first & t.at.keys()
           if t.groups[g][2][0] == 'ك'}
    for (j, i), rows in page.sliced.items():
        b = page.ink[i].box
        if (rows > 1 and own.get(j) in kaf and own.get(i, -1) >= 0
                and b[2] - b[0] < 14 and b[3] - b[1] < 7):
            own[i] = own[j]
    for (x, y), word in page.by_hand.items():
        at = [i for i in page.outer for b in [page.ink[i].box]
              if abs(b[0] + b[2] - 2 * x) < 1 and abs(b[1] + b[3] - 2 * y) < 1]
        if not at:
            sys.exit(f'page {p}: no piece at {x}, {y}')
        if word is None:  # a basmala's
            own |= dict.fromkeys(at, -1)
            continue
        # A verse without word boxes has a unit for each of its lines: the one
        # nearest, or the fourth of [word] of them, from 0.
        same = [w for w, u in enumerate(page.words) if u == word[:3]]
        unit = same[word[3]] if len(word) > 3 else min(
            same,
            key=lambda w: max(page.boxes[w][1] - y, y - page.boxes[w][3], 0)
            + max(page.boxes[w][0] - x, x - page.boxes[w][2], 0))
        for i in at:  # with the dot in its middle
            own[i] = unit
    return own, {i: x for i, (_, x) in found.items()}


def match(pages):
    """page -> the unit of each piece; page -> the cost of each sign's."""
    letters = match_letters(pages)
    print('letters matched', flush=True)
    own = letters
    for _ in range(8):
        # Learns anew from what was matched, until it stays.
        signs = Signs(pages, own)
        signs.refine()
        new, costs, moved = {}, {}, 0
        for p, t in pages.items():
            new[p], costs[p] = owners(t, signs, p, letters[p])
            moved += sum(own[p][i] != w for i, w in new[p].items())
        own = new
        print('  moved', moved, flush=True)
        if moved < 4:
            break
    return own, costs


# -- the table ----------------------------------------------------------------

def base36(n):
    if n < 0:
        return '-' + base36(-n)
    s = ''
    while True:
        s = '0123456789abcdefghijklmnopqrstuvwxyz'[n % 36] + s
        n //= 36
        if not n:
            return s


def read_owners(file):
    """The owners that test/tools/ink_owners_test.dart wrote (INK_OWNERS):
    page -> each piece's word, or -1, or -2."""
    pages = collections.defaultdict(list)
    for l in open(file):
        p, i, who = l.split()[:3]
        assert int(i) == len(pages[int(p)]), l
        pages[int(p)].append({'fixed': -1, 'marker': -2}.get(who) or tuple(
            map(int, who.split(':'))))
    return pages


def unknown(page, owners):
    """The pieces whose word in [owners] is no longer on [page]: those of a
    verse that was one unit, and has word boxes now."""
    at = {tuple(w) for w in page.words}
    return [i for i, o in enumerate(owners)
            if not isinstance(o, int) and o not in at]


def as_frozen(edition, p, page, owners, own):
    """The entry that gives every piece of [page] its word in [owners],
    whatever the rules say now; those [unknown] there, as in [own]."""
    start, at = page.start, {}
    for u, w in enumerate(page.words):
        assert at.setdefault(tuple(w), u) == u, (p, w)
    assert len(start) == len(owners), p
    moved = {i: o if isinstance(o, int) else at[o] if o in at
             else own.get(i, start[i]) for i, o in enumerate(owners)}
    return line(edition, p, start,
                {i: w for i, w in moved.items() if w != start[i]})


def entry(edition, p, page):
    """As `fixOwners` in page_ink.dart reads it."""
    start, moved = page.start, {}
    for i, c in enumerate(page.ink):
        j = i
        while page.ink[j].parent >= 0:
            j = page.ink[j].parent
        # The holes of a letter go with it.
        if -2 < page.own[j] != start[i] > -2:
            moved[i] = page.own[j]
    return line(edition, p, start, moved)


def line(edition, p, start, moved):
    if not moved:
        return None
    ours = [o for o in start if o > -2]  # the markers of an image come last
    mark = sum((i + 1) * (o + 3) for i, o in enumerate(ours)) % 36 ** 5
    return (f"  '{edition}/{p}':\n      '{len(ours)}/{base36(mark)} "
            + ' '.join(f'{base36(i)}:{base36(w)}'
                       for i, w in sorted(moved.items())) + "',\n")


HEAD = """// Generated by tools/build_ink_fixes.py: do not edit.
// dart format off

/// The ink the rules of `page_ink.dart` and `svg_words.dart` give to a wrong
/// word, page by page (edition/page): the mark of the shares it was made for
/// (`ownersMark`), then piece:word for each, in base 36. Found by matching
/// the page's ink with its text.
const inkFixes = <String, String>{
"""


def write_table(edition, entries):
    old = re.findall(r"  '([^'/]+)/(\d+)':\n      '[^']*',\n",
                     TABLE.read_text()) if TABLE.exists() else []
    kept = {}
    if old:
        for m in re.finditer(r"  '([^'/]+)/(\d+)':\n      '[^']*',\n",
                             TABLE.read_text()):
            if m[1] != edition:
                kept.setdefault(m[1], []).append(m[0])
    if entries:
        kept[edition] = entries
    TABLE.write_text(
        HEAD + ''.join(x for e in sorted(kept) for x in kept[e]) + '};\n')


def to_pack(edition):
    pages = dict(re.findall(rf"  '({edition}/\d+)':\n      '([^']*)',\n",
                            TABLE.read_text()))
    if not pages:
        sys.exit(f'no fixes of {edition} in {TABLE.name}')
    out = ROOT / 'tools/server_riwayat' / f'{edition}_ink_fixes.json'
    out.parent.mkdir(exist_ok=True)
    out.write_text(json.dumps({'format': 1, 'pages': pages}, indent=0) + '\n')
    write_table(edition, [])
    print(len(pages), 'pages ->', out.relative_to(ROOT))


def read_pages(records, pack, texts):
    pages, pitch = {}, 91.0
    for r in records:
        if r['runs']:
            gaps = [b - a for a, b in zip(r['tops'], r['tops'][1:])]
            if not r['whole'] and len(gaps) > 1:
                pitch = statistics.median(gaps)
            ink, scale = image_ink(r, pitch)
        else:
            ink, scale = svg_ink(page_file(pack, r['p'])), 1.0
        assert len(ink) == len(r['owners']), r['p']
        page = Page(r, ink, scale, not r['runs'])
        if page.drawn:
            page.find_signs(texts)
        if page.words:
            pages[r['p']] = Text(page, texts)
    return pages


def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    if '--to-pack' in sys.argv and len(args) == 1:
        return to_pack(args[0])
    if len(args) != 2:
        sys.exit(__doc__)
    check = '--check' in sys.argv
    edition, pack = args[0], Path(args[1]).resolve()
    kept = next((Path(a[9:]).resolve() for a in sys.argv
                 if a.startswith('--shares=')), None)
    frozen = next((read_owners(a[9:]) for a in sys.argv
                   if a.startswith('--owners=')), None)
    work = Path(tempfile.mkdtemp())
    if pack.is_file():
        # In the system's temporary folder, which it cleans itself.
        with zipfile.ZipFile(pack) as z:
            for name in z.namelist():
                if not name.endswith('/'):
                    (work / Path(name).name).write_bytes(z.read(name))
        pack = work
    texts = verse_words(pack)
    before = TABLE.read_text() if TABLE.exists() else None
    if not check:
        write_table(edition, [])  # read by the rules alone
    try:
        records = read_shares(edition, pack, kept or work / 'shares.jsonl')
        pages = read_pages(records, pack, texts)
        print(len(pages), 'pages read', flush=True)
        if frozen:
            new = {p: n for p, t in pages.items()
                   if (n := unknown(t.page, frozen[p]))}
            # Fifty pages round them are enough to learn the shapes from.
            own = match({p: t for p, t in pages.items()
                         if any(abs(p - q) <= 25 for q in new)}
                        )[0] if new else {}
            for p, some in sorted(new.items()):
                print(f'  page {p}: {len(some)} pieces matched anew, of',
                      *sorted({':'.join(map(str, frozen[p][i][:2]))
                               for i in some}))
            entries = [x for p in sorted(pages)
                       if (x := as_frozen(edition, p, pages[p].page,
                                          frozen[p], own.get(p, {})))]
            write_table(edition, entries)
            print(len(entries), 'pages put right;', TABLE.stat().st_size,
                  'bytes in all')
            before = None
            return
        own, costs = match(pages)

        def show(p, i, *more):
            t = pages[p]
            b = ' '.join(f'{x:.0f}' for x in t.page.ink[i].box)
            print(f'  page {p} piece {i} at {b}:', ':'.join(
                map(str, t.page.words[own[p][i]])), *more)

        moved = [(p, i) for p, t in pages.items() for i, w in own[p].items()
                 if w != t.page.own[i]]
        print(len(moved), 'pieces of another word than the rules say')
        if check:
            for p, i in moved:
                show(p, i, 'not', ':'.join(map(str, pages[p].page.words[
                    pages[p].page.own[i]])))
            print('The least certain:')
            for x, p, i in sorted(((x, p, i) for p, c in costs.items()
                                   for i, x in c.items()), reverse=True)[:100]:
                show(p, i, f'({x:.0f})')
            return
        for p, t in pages.items():
            t.page.own.update(own[p])
        entries = [x for p in sorted(pages)
                   if (x := entry(edition, p, pages[p].page))]
        write_table(edition, entries)
        print(len(entries), 'pages put right;', TABLE.stat().st_size,
              'bytes in all')
        before = None
    finally:
        if before is not None and not check:
            TABLE.write_text(before)


if __name__ == '__main__':
    main()
