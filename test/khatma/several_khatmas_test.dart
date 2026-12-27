import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tibyan/core/backup/backup.dart';
import 'package:tibyan/core/db/content_database.dart';
import 'package:tibyan/core/db/user_database.dart';
import 'package:tibyan/core/settings/app_settings.dart';
import 'package:tibyan/core/settings/settings_controller.dart';
import 'package:tibyan/core/theme/theme_registry.dart';
import 'package:tibyan/features/khatma/data/khatmah_book.dart';
import 'package:tibyan/features/khatma/data/khatmah_store.dart';
import 'package:tibyan/features/khatma/data/quran_index_loader.dart';
import 'package:tibyan/features/khatma/domain/day.dart';
import 'package:tibyan/features/khatma/domain/interval_set.dart';
import 'package:tibyan/features/khatma/domain/khatma_plan.dart';
import 'package:tibyan/features/khatma/domain/khatmah.dart';
import 'package:tibyan/features/khatma/domain/planner.dart';
import 'package:tibyan/features/khatma/domain/quran_index.dart';
import 'package:tibyan/features/khatma/khatma_providers.dart';
import 'package:tibyan/features/khatma/services/home_widget_sync.dart';
import 'package:tibyan/features/khatma/services/reminder_scheduler.dart';
import 'package:tibyan/features/mushaf/data/riwaya_data.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart';

import 'old_khatmas.dart';
import 'support.dart';

/// Several khatmas at once: each keeps its own name, plan, mushaf, place
/// and progress; one is the primary one and what reads «the khatma»
/// follows it.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final packs = Platform.environment['RIWAYA_PACKS'];
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late QuranIndex index;
  late ThemeRegistry registry;
  setUpAll(() async {
    index = await realIndex();
    registry = await ThemeRegistry.load(rootBundle);
  });

  group('the app\'s own service', () {
    late UserDatabase db;
    late ContentDatabase content;
    late ProviderContainer c;
    late KhatmaService service;
    late KhatmahStore store;
    late NoHomeWidget widget;
    late NoReminders reminders;

    setUp(() async {
      SharedPreferences.setMockInitialValues({
        'settings.edition': MushafEdition.madina1441.name,
      });
      final prefs = await SharedPreferences.getInstance();
      db = UserDatabase(NativeDatabase.memory());
      content = ContentDatabase(
        NativeDatabase(
          File('assets/db/content.db'),
          setup: (raw) => raw.execute('PRAGMA query_only = ON'),
        ),
      );
      widget = NoHomeWidget();
      reminders = NoReminders();
      c = ProviderContainer(
        overrides: [
          userDatabaseProvider.overrideWithValue(db),
          contentDatabaseProvider.overrideWithValue(content),
          themeRegistryProvider.overrideWithValue(registry),
          sharedPreferencesProvider.overrideWithValue(prefs),
          quranIndexProvider.overrideWith((ref) async => index),
          homeWidgetSyncProvider.overrideWithValue(widget),
          reminderSchedulerProvider.overrideWithValue(reminders),
          installedEditionsProvider.overrideWithValue({
            MushafEdition.madina1441,
            MushafEdition.madina1405,
            MushafEdition.shamarly,
            if (packs != null) ...[
              for (final e in MushafEdition.values)
                if (e.isRiwaya) e,
            ],
          }),
          if (packs != null)
            editionRiwayaDataProvider.overrideWith(
              (ref, e) async => e.isRiwaya
                  ? RiwayaData.load(Directory('$packs/${e.name}'))
                  : null,
            ),
        ],
      );
      service = c.read(khatmaServiceProvider);
      store = c.read(khatmahStoreProvider);
    });
    tearDown(() async {
      c.dispose();
      await db.close();
      await content.close();
    });

    Future<Khatmah> make(
      String title, {
      bool primary = false,
      MushafEdition edition = MushafEdition.madina1441,
      bool own = true,
      int? reminder,
      CountingMode counting = CountingMode.manual,
    }) {
      final today = Day.logical(DateTime.now(), 3);
      return service.createPlan(
        Khatmah(
          uuid: '',
          title: title,
          startDate: today,
          targetDate: today.add(29),
          isPrimary: primary,
          counting: counting,
          edition: edition.name,
          editionOwn: own,
          reminderTime: reminder,
        ),
      );
    }

    Future<Map<String, KhatmaStatus>> all() async => {
      for (final s in await service.openStatuses()) s.khatmah.title: s,
    };

    test('each has its own mushaf and place; reading one leaves the other '
        'where it was', () async {
      final a = await make('أ', primary: true);
      final b = await make('ب', edition: MushafEdition.shamarly);
      await service.markRead(b.uuid, index.shamarly.versesReadOn([2, 3]));
      final s = await all();
      expect(s['أ']!.edition, MushafEdition.madina1441);
      expect(s['أ']!.done, 0);
      expect(s['ب']!.edition, MushafEdition.shamarly);
      expect(s['ب']!.read, {2, 3});
      expect(s['ب']!.nextPage, 4);
      expect(s['ب']!.total, index.shamarly.textPages.length);
      expect((await store.byUuid(a.uuid))!.isPrimary, isTrue);
    });

    test('finishing one, then deleting another, leaves the rest', () async {
      final a = await make('أ', primary: true);
      final b = await make('ب');
      final d = await make('ج');
      await service.markRead(d.uuid, index.madina1441.versesReadOn([1, 2]));
      await service.markRead(a.uuid, IntervalSet.range(1, 6236));
      expect((await store.byUuid(a.uuid))!.status, KhatmahStatus.completed);
      expect((await all()).keys, unorderedEquals(['ب', 'ج']));
      // One of those left is the primary one.
      expect((await service.openStatuses()).first.khatmah.isPrimary, isTrue);
      await service.delete(b.uuid);
      final s = await all();
      expect(s.keys, ['ج']);
      expect(s['ج']!.done, 2);
      expect(s['ج']!.khatmah.isPrimary, isTrue);
    });

    test('two khatmas of days that follow (the Ramadan plan): the first is '
        'read, the second waits for its days', () async {
      await c
          .read(settingsProvider.notifier)
          .setKhatmaCountingMode(CountingMode.auto);
      final today = Day.logical(DateTime.now(), 3);
      for (var i = 0; i < 2; i++) {
        await service.create(
          title: 'رمضان ${i + 1}',
          edition: MushafEdition.shamarly,
          unit: PortionUnit.page,
          start: today.add(i * 15),
          target: today.add(i * 15 + 14),
          primary: i == 0,
        );
      }
      await c
          .read(settingsProvider.notifier)
          .setEdition(MushafEdition.shamarly);
      await service.pageRead((
        session: 's',
        page: 2,
        edition: 'shamarly',
        at: DateTime.now(),
      ));
      final s = await all();
      expect(s['رمضان 1']!.khatmah.isPrimary, isTrue);
      expect(s['رمضان 1']!.read, {2});
      expect(s['رمضان 2']!.done, 0);
      expect(s['رمضان 2']!.edition, MushafEdition.shamarly);
      expect(
        await (await c.read(khatmahBookProvider.future)).pending(),
        isEmpty,
      );
    });

    test('the widget and «continue» follow the primary one', () async {
      await make('أ', primary: true);
      final b = await make('ب', edition: MushafEdition.shamarly);
      expect(widget.last!.title, 'أ');
      expect(widget.last!.edition, 'madina1441');
      await service.setPrimary(b.uuid);
      expect(widget.last!.title, 'ب');
      expect(widget.last!.edition, 'shamarly');
      expect((await store.khatmahs()).where((k) => k.isPrimary), hasLength(1));
      // The reader's own edition is not turned by a switch…
      expect(c.read(editionProvider), MushafEdition.madina1441);
      // …the widget's page of it opens in its own mushaf.
      final uri = Uri.parse(
        await service.routeFor(
          Uri.parse('tibyan://khatma?page=2&edition=shamarly'),
        ),
      );
      expect(uri.queryParameters['page'], '2');
      expect(c.read(editionProvider), MushafEdition.shamarly);
    });

    test('continuing a khatma makes it the primary one and turns the '
        'reader to its mushaf', () async {
      final a = await make('أ', primary: true, counting: CountingMode.auto);
      final b = await make(
        'ب',
        edition: MushafEdition.shamarly,
        counting: CountingMode.ask,
      );
      await service.markRead(b.uuid, index.shamarly.versesReadOn([2, 3]));
      final uri = Uri.parse(
        await service.routeFor(
          Uri.parse('tibyan://khatmah/${b.uuid}/continue'),
        ),
      );
      expect(uri.path, '/mushaf');
      expect(uri.queryParameters['page'], '4');
      expect(c.read(editionProvider), MushafEdition.shamarly);
      final now = {for (final k in await store.khatmahs()) k.uuid: k};
      expect(now[b.uuid]!.isPrimary, isTrue);
      expect(now[b.uuid]!.counting, CountingMode.auto);
      expect(now[a.uuid]!.isPrimary, isFalse);
      expect(now[a.uuid]!.counting, CountingMode.ask);
      await pumpEventQueue();
      await service.refresh();
    });

    test('each khatma reminds for itself', () async {
      final at = DateTime.now().add(const Duration(hours: 1));
      final minutes = at.hour * 60 + at.minute;
      final a = await make('أ', primary: true, reminder: minutes);
      final b = await make('ب', reminder: minutes);
      expect(
        {
          for (final n in reminders.replaced.last)
            Uri.parse(n.payload).pathSegments[0],
        },
        {a.uuid, b.uuid},
      );
      await service.delete(a.uuid);
      expect(
        {
          for (final n in reminders.replaced.last)
            Uri.parse(n.payload).pathSegments[0],
        },
        {b.uuid},
      );
    });

    test('a khatma whose mushaf is not on the device shows in the one '
        'open; one that follows it always does', () async {
      await make('أ', primary: true, edition: MushafEdition.warsh);
      await make('ب', edition: MushafEdition.shamarly, own: false);
      final s = await all();
      expect(s['أ']!.edition, MushafEdition.madina1441);
      expect(s['ب']!.edition, MushafEdition.madina1441);
      // The choice itself is kept.
      expect(s['أ']!.khatmah.edition, 'warsh');
      expect(s['أ']!.khatmah.editionOwn, isTrue);
    }, skip: packs != null ? 'the pack of Warsh is given' : null);

    test('khatmas in every mushaf: whatever is done with one, the others '
        'keep their plan, place, progress and record', () async {
      final editions = [
        MushafEdition.madina1441,
        MushafEdition.madina1405,
        MushafEdition.shamarly,
        if (packs != null) ...[
          for (final e in MushafEdition.values)
            if (e.isRiwaya) e,
        ],
        // A second one in the same mushaf.
        MushafEdition.madina1441,
      ];
      final uuids = <String>[];
      for (final (i, e) in editions.indexed) {
        final k = await make(
          'ختمة $i',
          primary: i == 0,
          edition: e,
          reminder: 1200 + i,
          counting: i.isEven ? CountingMode.auto : CountingMode.wirdConfirm,
        );
        uuids.add(k.uuid);
        // Each at a place of its own.
        await service.markRead(
          k.uuid,
          IntervalSet.range(500 * i + 1, 500 * i + 40 + i),
        );
      }

      /// All there is of the khatmas other than [uuid]: their rows and
      /// what the screens show. Which one is the primary is left out, and
      /// [passes], when it passes to another, the time of that change.
      Future<Map<String, String>> others(
        String uuid, {
        bool passes = false,
      }) async {
        final rows = await dumpRows(
          db,
          without: {'is_primary', if (passes) 'updated_at'},
        );
        final shown = {
          for (final s in await service.openStatuses()) s.khatmah.uuid: s,
        };
        return {
          for (final u in uuids)
            if (u != uuid)
              u: [
                for (final r in rows['khatma']!)
                  if (r['uuid'] == u) r,
                for (final t in ['khatma_pause', 'session_attribution'])
                  for (final r in rows[t]!)
                    if (r['khatma_uuid'] == u) r,
                if (shown[u] case final s?) ...[
                  s.edition,
                  s.read,
                  s.total,
                  s.nextPage,
                  s.progress,
                  s.todayPortion,
                  s.behind,
                  s.end,
                ],
              ].join('\n'),
        };
      }

      for (final (i, uuid) in uuids.indexed) {
        final edition = editions[i];
        Future<void> alone(String what, Future<void> Function() f) async {
          final before = await others(uuid);
          await f();
          await pumpEventQueue();
          expect(await others(uuid), before, reason: '$what $i $edition');
        }

        Future<Khatmah> k() async => (await store.byUuid(uuid))!;
        await service.setPrimary(uuid);
        // Read in its own mushaf, page by page.
        await c.read(settingsProvider.notifier).setEdition(edition);
        final at = DateTime.now();
        await alone('reading', () async {
          for (final page in [100, 101]) {
            await service.pageRead((
              session: 'session-$i',
              page: page,
              edition: edition.name,
              at: at,
            ));
          }
        });
        final auto = (await k()).counting == CountingMode.auto;
        final own = {
          for (final s in await service.openStatuses()) s.khatmah.uuid: s,
        }[uuid]!;
        expect(own.edition, edition);
        expect(own.read.containsAll({100, 101}), auto);
        await alone(
          'marking the portion',
          () => service.markTodayRead(uuid: uuid),
        );
        await alone(
          'renaming',
          () async => service.updatePlan((await k()).copyWith(title: 'اسم $i')),
        );
        expect((await k()).title, 'اسم $i');
        await alone('its reminder', () => service.setReminder(60, uuid: uuid));
        await alone('its plan', () => service.moveTarget(uuid: uuid));
        await alone('pausing', () => service.pause(uuid));
        await alone('resuming', () => service.resume(uuid));
        await alone(
          'its mushaf',
          () async =>
              service.updatePlan((await k()).copyWith(editionOwn: false)),
        );
        await alone(
          'its mushaf back',
          () async =>
              service.updatePlan((await k()).copyWith(editionOwn: true)),
        );
      }
      // Finished, the primary one; then deleted, one after another.
      for (final (i, uuid) in uuids.indexed) {
        if (i == uuids.length - 1) break;
        await service.setPrimary(uuid);
        final before = await others(uuid, passes: true);
        if (i.isEven) {
          await service.markRead(uuid, IntervalSet.range(1, 6236));
          expect((await store.byUuid(uuid))!.status, KhatmahStatus.completed);
        } else {
          await service.delete(uuid);
          expect((await store.byUuid(uuid))!.status, KhatmahStatus.cancelled);
        }
        expect(await others(uuid, passes: true), before, reason: 'closing $i');
        expect(
          (await service.openStatuses()).where((s) => s.khatmah.isPrimary),
          hasLength(1),
        );
      }
      // The finished ones stay in the history, whole.
      final done = await c
          .read(khatmaRepositoryProvider)
          .watchCompleted()
          .first;
      expect(done, hasLength(uuids.length ~/ 2));
      for (final r in done) {
        final l = await store.ledger((await store.byUuid(r.uuid))!, index);
        expect(l.complete, isTrue);
      }
    });

    test('the reader\'s own marks follow the mushaf open', () async {
      await make('أ', primary: true, edition: MushafEdition.shamarly);
      expect(
        (await c.read(khatmaStatusProvider.future))!.edition,
        MushafEdition.shamarly,
      );
      expect(
        (await c.read(readerKhatmaStatusProvider.future))!.edition,
        MushafEdition.madina1441,
      );
      expect(await c.read(openKhatmaCountProvider.future), 1);
    });
  });

  test('two primary khatmas after a sync: one steps down and asks', () async {
    final db = UserDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final store = KhatmahStore(db);
    final book = KhatmahBook(store: store, index: index);
    for (final (i, uuid) in ['old', 'new'].indexed) {
      await store.insert(
        Khatmah(
          uuid: uuid,
          title: uuid,
          startDate: Day(2026, 10, 1),
          targetDate: Day(2026, 10, 30),
          dailyWeight: 20,
          isPrimary: true,
          counting: CountingMode.auto,
          createdAt: DateTime(2026, 10, 1 + i),
        ),
      );
    }
    await book.prepare((e) => index.hafsPages(e));
    final old = (await store.byUuid('old'))!,
        neu = (await store.byUuid('new'))!;
    expect((old.isPrimary, old.counting), (true, CountingMode.auto));
    expect((neu.isPrimary, neu.counting), (false, CountingMode.ask));
  });

  group('backups', () {
    /// A database holding what 2.0.5 wrote.
    UserDatabase version205(OldKhatmas old) => UserDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          userDbSchema(14).forEach(raw.execute);
          insertRows(raw, old.rows);
          raw.userVersion = 14;
        },
      ),
    );

    test('one made by 2.0.5 is read: every khatma, its progress and its '
        'history', () async {
      final old = await OldKhatmas.write(index);
      final a = version205(old);
      final text = await Backup(a).export();
      await a.close();
      final b = UserDatabase(NativeDatabase.memory());
      addTearDown(b.close);
      final store = KhatmahStore(b);
      // Beside the khatma already on this device, which stays as it was.
      await store.insert(
        Khatmah(
          uuid: 'here',
          title: 'هنا',
          startDate: Day(2026, 9, 1),
          isPrimary: true,
          edition: 'shamarly',
          editionOwn: true,
          createdAt: DateTime(2026, 9),
        ),
      );
      for (var i = 0; i < 2; i++) {
        await Backup(b).import(text);
        await KhatmahBook(store: store, index: index).prepare(index.hafsPages);
      }
      final now = {for (final k in await store.khatmahs()) k.uuid: k};
      expect(now, hasLength(old.khatmahs.length + 1));
      expect((now['here']!.isPrimary, now['here']!.editionOwn), (true, true));
      for (final o in old.khatmahs) {
        final k = now[o.uuid]!;
        expect(
          (k.title, k.edition, k.status.name),
          (o.title, o.edition, o.status.name),
        );
        expect(k.isPrimary, isFalse);
        expect(
          describeLedger(await store.ledger(k, index)),
          describeLedger(old.ledgers[o.uuid]),
        );
      }
    });

    test('one of several khatmas brings each back with its mushaf', () async {
      final a = UserDatabase(NativeDatabase.memory());
      final b = UserDatabase(NativeDatabase.memory());
      addTearDown(a.close);
      addTearDown(b.close);
      for (final (i, e) in ['shamarly', 'warsh', 'madina1405'].indexed) {
        await KhatmahStore(a).insert(
          Khatmah(
            uuid: e,
            title: e,
            startDate: Day(2026, 10, 1),
            dailyWeight: 20,
            isPrimary: i == 0,
            edition: e,
            editionOwn: i < 2,
          ),
        );
      }
      await Backup(b).import(await Backup(a).export());
      final got = {for (final k in await KhatmahStore(b).khatmahs()) k.uuid: k};
      expect(got['shamarly']!.isPrimary, isTrue);
      expect(got['warsh']!.isPrimary, isFalse);
      expect(got['warsh']!.edition, 'warsh');
      expect([for (final k in got.values) k.editionOwn], [true, true, false]);
    });
  });

  // `RIWAYA_PACKS=<dir>` with <riwaya>/riwaya.json.xz of the page packs.
  for (final id in const ['warsh', 'qalun', 'douri', 'shubah']) {
    test('$id: portions stop at its own divisions and verses', () async {
      final data = await RiwayaData.load(Directory('$packs/$id'));
      final pages = riwayaPages(id, data, index);
      final d = pages.divisions!;
      expect(d.juzEnds, hasLength(30));
      expect(d.hizbEnds, hasLength(60));
      expect(d.quarterEnds, hasLength(240));
      for (final ends in [d.juzEnds, d.hizbEnds, d.quarterEnds]) {
        expect(ends.last, 6236);
        for (var i = 1; i < ends.length; i++) {
          expect(ends[i], greaterThan(ends[i - 1]));
        }
      }
      if (id == 'warsh') {
        // Its second quarter starts at its own 2:25, Hafs 2:26; the ends
        // are not all Hafs's.
        final h = data.firstHafs(2, 25);
        expect(d.quarterEnds.first, index.idOf(h.surah, h.ayah) - 1);
        expect(d.quarterEnds, isNot(index.quarterEnds));
      }
      // The last verse of al-Baqara by its own number.
      final r = riwayaRangeInHafs(
        data,
        index,
        (surah: 2, ayah: 1),
        (surah: 2, ayah: data.surahCounts[1]),
      )!;
      expect((r.from, r.to), (index.idOf(2, 1), index.idOf(2, 286)));
      expect(Snapper(index, pages, quarters: false), isNotNull);
    }, skip: packs == null);
  }
}
