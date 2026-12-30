import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tibyan/features/home/whats_new.dart';
import 'package:tibyan/features/settings/settings_catalog.dart';
import 'package:tibyan/l10n/app_localizations.dart';
import 'package:tibyan/l10n/app_localizations_ar.dart';
import 'package:tibyan/l10n/app_localizations_en.dart';

void main() {
  final languages = <AppLocalizations>[
    AppLocalizationsAr(),
    AppLocalizationsEn(),
  ];

  Future<SharedPreferences> prefs(Map<String, Object> values) async {
    SharedPreferences.setMockInitialValues(values);
    return SharedPreferences.getInstance();
  }

  group('once', () {
    for (final old in ['build-42b', '2026-10-e', 'v2', '2.0.4', '2.0.5']) {
      test('an update from «$old» shows the notes once', () async {
        final p = await prefs({
          'settings.onboardingDone': true,
          whatsNewSeenKey: old,
        });
        expect(shouldShowWhatsNew(p), isTrue);
        await markWhatsNewSeen(p);
        expect(p.getString(whatsNewSeenKey), whatsNewId);
        expect(shouldShowWhatsNew(p), isFalse);
      });
    }

    test('an update from a version that kept no mark shows them', () async {
      final p = await prefs({'settings.onboardingDone': true});
      expect(shouldShowWhatsNew(p), isTrue);
    });

    test('a reader from before the first-run flag gets them too', () async {
      final p = await prefs({whatsNewSeenKey: 'older'});
      expect(shouldShowWhatsNew(p), isTrue);
    });

    test('a first install never shows them, nor one half set up', () async {
      expect(shouldShowWhatsNew(await prefs({})), isFalse);
      final p = await prefs({'settings.onboardingDone': false});
      expect(shouldShowWhatsNew(p), isFalse);
    });

    test('a later version seen: these older notes stay closed', () async {
      final p = await prefs({
        'settings.onboardingDone': true,
        whatsNewSeenKey: '2.10.0',
      });
      expect(shouldShowWhatsNew(p), isFalse);
      await markWhatsNewSeen(p);
      expect(p.getString(whatsNewSeenKey), '2.10.0');
    });

    test('a mark from a backup only ever moves this device forward', () async {
      final seen = await prefs({whatsNewSeenKey: whatsNewId});
      expect(await restoreWhatsNewSeen(seen, 'build-42b'), isFalse);
      expect(await restoreWhatsNewSeen(seen, '2.0.5'), isFalse);
      expect(seen.getString(whatsNewSeenKey), whatsNewId);

      final unseen = await prefs({
        'settings.onboardingDone': true,
        whatsNewSeenKey: 'build-42b',
      });
      expect(await restoreWhatsNewSeen(unseen, whatsNewId), isTrue);
      expect(shouldShowWhatsNew(unseen), isFalse);
    });
  });

  group('the notes', () {
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    List<WhatsNewItem> items(
      AppLocalizations l, {
      bool large = false,
      List<WhatsNewRiwaya> riwayat = const [],
    }) => [
      for (final g in whatsNewGroups(l, large: large, riwayat: riwayat))
        ...g.items,
    ];
    String text(Iterable<WhatsNewItem> items) =>
        [for (final i in items) '${i.title}\n${i.body}'].join('\n');

    test('versions are newest first, and the sheet opens for the newest', () {
      for (final l in languages) {
        final groups = whatsNewGroups(l, large: true);
        expect(
          [for (final g in groups) g.version],
          ['2.2.2', '2.2.0', '2.1.0', '2.0.5'],
        );
        expect(groups.first.version, whatsNewId);
        for (final i in items(l, large: true)) {
          expect(i.title.trim(), isNotEmpty);
          expect(i.body.trim(), isNotEmpty);
        }
      }
    });

    List<WhatsNewItem> riwayaRelease(
      AppLocalizations l, {
      List<WhatsNewRiwaya> riwayat = whatsNewRiwayat,
    }) => whatsNewGroups(
      l,
      large: false,
      riwayat: riwayat,
    ).singleWhere((g) => g.version == '2.1.0').items;

    test('no riwaya is announced until it is listed', () {
      expect(whatsNewRiwayat, [WhatsNewRiwaya.susi]);
      for (final l in languages) {
        expect(riwayaRelease(l, riwayat: const []).first.title, l.wn210Hidden);
        final first = riwayaRelease(l).first;
        expect(first.body, contains(l.wn210RiwayaSusi));
        expect(first.body, isNot(contains(l.wn210RiwayaHisham)));
      }
    });

    test('2.2.0 presents the offered riwayat before the other highlights', () {
      for (final l in languages) {
        final notes = whatsNewGroups(
          l,
          large: false,
          serverRiwayat: const [WhatsNewRiwaya.bazzi, WhatsNewRiwaya.qunbul],
        ).singleWhere((g) => g.version == '2.2.0').items;
        expect(notes.first.body, contains(l.wn210RiwayaBazziQunbul));
        expect(notes[1].title, l.wn220Sync);
        expect(notes[2].title, l.wn220WordTiming);
      }
    });

    test('the riwayat card reads right with one, two, three and all', () {
      const susi = WhatsNewRiwaya.susi, bazzi = WhatsNewRiwaya.bazzi;
      const qunbul = WhatsNewRiwaya.qunbul, khalaf = WhatsNewRiwaya.khalaf;
      const hisham = WhatsNewRiwaya.hisham;
      const ar = {
        [susi]: (
          'رواية جديدة',
          'مصحف رواية السوسي عن أبي عمرو متاح الآن في التطبيق. '
              'نزّله واختره من قائمة المصاحف.',
        ),
        [qunbul]: (
          'رواية جديدة',
          'مصحف رواية قنبل عن ابن كثير متاح الآن في التطبيق. '
              'نزّله واختره من قائمة المصاحف.',
        ),
        [bazzi, qunbul]: (
          'روايتان جديدتان',
          'مصحفا روايتي البزي وقنبل عن ابن كثير متاحان الآن في التطبيق. '
              'نزّلهما واخترهما من قائمة المصاحف.',
        ),
        [hisham, khalaf]: (
          'روايتان جديدتان',
          'مصحفا روايتي خلف عن حمزة، وهشام عن ابن عامر متاحان الآن في '
              'التطبيق. نزّلهما واخترهما من قائمة المصاحف.',
        ),
        [susi, bazzi, qunbul]: (
          'روايات جديدة',
          'مصاحف روايات السوسي عن أبي عمرو، والبزي وقنبل عن ابن كثير '
              'متاحة الآن في التطبيق. نزّل ما تريده منها واختره من قائمة '
              'المصاحف.',
        ),
        [susi, bazzi, khalaf]: (
          'روايات جديدة',
          'مصاحف روايات السوسي عن أبي عمرو، والبزي عن ابن كثير، وخلف عن '
              'حمزة متاحة الآن في التطبيق. نزّل ما تريده منها واختره من '
              'قائمة المصاحف.',
        ),
        WhatsNewRiwaya.values: (
          'روايات جديدة',
          'مصاحف روايات السوسي عن أبي عمرو، والبزي وقنبل عن ابن كثير، '
              'وخلف عن حمزة، وهشام عن ابن عامر متاحة الآن في التطبيق. '
              'نزّل ما تريده منها واختره من قائمة المصاحف.',
        ),
      };
      const en = {
        [susi]: (
          'A new riwaya',
          'The mushaf of al-Susi from Abu Amr is now available in the app. '
              'Download it and choose it from the mushaf list.',
        ),
        [bazzi, qunbul]: (
          'New riwayat',
          'The mushafs of al-Bazzi and Qunbul from Ibn Kathir are now '
              'available in the app. Download the ones you want and choose '
              'them from the mushaf list.',
        ),
        [khalaf, hisham]: (
          'New riwayat',
          'The mushafs of Khalaf from Hamzah, and Hisham from Ibn Amir are '
              'now available in the app. Download the ones you want and '
              'choose them from the mushaf list.',
        ),
        WhatsNewRiwaya.values: (
          'New riwayat',
          'The mushafs of al-Susi from Abu Amr, al-Bazzi and Qunbul from '
              'Ibn Kathir, Khalaf from Hamzah, and Hisham from Ibn Amir are '
              'now available in the app. Download the ones you want and '
              'choose them from the mushaf list.',
        ),
      };
      for (final (l, cases) in [(languages[0], ar), (languages[1], en)]) {
        for (final MapEntry(key: riwayat, value: (title, body))
            in cases.entries) {
          final first = riwayaRelease(l, riwayat: riwayat).first;
          expect(first.title, title);
          expect(first.body, body);
        }
      }
    });

    test('a platform reads its own lines only', () {
      for (final l in languages) {
        String on(TargetPlatform platform, {bool large = false}) {
          debugDefaultTargetPlatformOverride = platform;
          return text(items(l, large: large));
        }

        for (final phone in [TargetPlatform.android, TargetPlatform.iOS]) {
          expect(on(phone), isNot(contains(l.wn205Zoom)));
          expect(on(phone), isNot(contains('⌘')));
          expect(on(phone), isNot(contains('Ctrl')));
          // A tablet has the buttons, and no keys to speak of.
          expect(on(phone, large: true), contains(l.wn205ZoomBody));
          expect(on(phone, large: true), isNot(contains('⌘')));
          expect(on(phone, large: true), isNot(contains('Ctrl')));
        }
        final mac = on(TargetPlatform.macOS, large: true);
        expect(mac, contains(l.wn205ZoomBodyMac));
        expect(mac, isNot(contains('Ctrl')));
        for (final pc in [TargetPlatform.windows, TargetPlatform.linux]) {
          expect(on(pc, large: true), contains('Ctrl'));
          expect(on(pc, large: true), isNot(contains('⌘')));
        }
      }
    });

    test('no platform, store or price is named', () {
      final named = RegExp(
        r'android|ios\b|iphone|ipad|windows|linux|macos|\bmac\b|google|apple|'
        r'huawei|microsoft|store|\bfree\b|price|paid|'
        'أندرويد|آيفون|آيباد|ويندوز|لينكس|(^|[^أ])ماك|جوجل|آبل|هواوي|'
        'مايكروسوفت|متجر|مجان|سعر|ثمن|مدفوع',
        caseSensitive: false,
      );
      for (final platform in TargetPlatform.values) {
        debugDefaultTargetPlatformOverride = platform;
        for (final l in languages) {
          final all = text(
            items(l, large: true, riwayat: WhatsNewRiwaya.values),
          );
          expect(named.firstMatch(all)?[0], isNull, reason: '$platform');
        }
      }
    });

    test('«جرّبها» opens places that exist', () {
      final settings = {for (final (_, e) in allSettings) e.id};
      for (final i in items(
        languages.first,
        large: true,
        riwayat: WhatsNewRiwaya.values,
      )) {
        if (i.route == null) continue;
        final uri = Uri.parse(i.route!);
        if (uri.queryParameters['focus'] case final focus?) {
          expect(uri.path, '/settings/section/mushaf');
          expect(settings, contains(focus));
        } else {
          expect(
            uri.path,
            anyOf(
              '/khatma',
              '/search',
              '/settings/sync',
              '/downloads',
              '/mushaf/audio',
            ),
          );
        }
      }
    });

    test('a note and its strings come and go together', () {
      final code = File('lib/features/home/whats_new.dart').readAsStringSync();
      final used = {
        for (final m in RegExp(r'\bl\.(wn\d\w+)').allMatches(code)) m[1]!,
      };
      final arb =
          jsonDecode(File('lib/l10n/app_ar.arb').readAsStringSync()) as Map;
      final kept = {
        for (final k in arb.keys.cast<String>())
          if (RegExp(r'^wn\d').hasMatch(k)) k,
      };
      expect(kept.difference(used), isEmpty, reason: 'strings of no note');
      expect(used.difference(kept), isEmpty);
    });
  });
}
