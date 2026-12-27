import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:tibyan/core/db/content_database.dart';
import 'package:tibyan/core/settings/app_settings.dart';
import 'package:tibyan/features/mushaf/data/page_pack.dart';
import 'package:tibyan/features/mushaf/data/riwaya_data.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart';
import 'package:tibyan/features/word_study/data/word_study_repository.dart';
import 'package:tibyan/features/word_study/word_study_providers.dart';

/// Writes what the app decides for every word of the four riwayat, for
/// tools/check_word_grammar.py --riwayat to hold against the texts with a
/// comparison of its own. Needs the installed packs:
///   `TIBYAN_PACKS=<folder with packs/pages-…> TIBYAN_WORDS_OUT=<folder>`
///   `flutter test test/mushaf/riwaya_every_word_test.dart`
void main() {
  final packs = Platform.environment['TIBYAN_PACKS'];
  final out = Platform.environment['TIBYAN_WORDS_OUT'];

  test(
    'the words of each riwaya that take the Hafs grammar',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final db = ContentDatabase(
        NativeDatabase(
          File('assets/db/content.db'),
          setup: (raw) => raw.execute('PRAGMA query_only = ON'),
        ),
      );
      addTearDown(db.close);
      final rows = await db.select(db.ayah).get();
      for (final (edition, spec) in [
        (MushafEdition.warsh, PagePackSpec.warsh),
        (MushafEdition.qalun, PagePackSpec.qalun),
        (MushafEdition.douri, PagePackSpec.douri),
        (MushafEdition.shubah, PagePackSpec.shubah),
      ]) {
        final data = await RiwayaData.load(
          Directory(p.join(packs!, 'packs', spec.id)),
        );
        // What the app itself decides, for a verse as its sheet asks it.
        final c = ProviderContainer(
          overrides: [
            contentDatabaseProvider.overrideWithValue(db),
            editionProvider.overrideWithValue(edition),
            riwayaDataProvider.overrideWith((ref) async => data),
          ],
        );
        addTearDown(c.dispose);
        final lines = StringBuffer(
          'surah\tayah\tword\tverse\topens\tsame\tirab\thafs\triwaya\tholds\n',
        );
        var opens = 0, same = 0, irab = 0, surah = 0;
        ProviderSubscription<Object?>? grammar;
        for (final a in rows) {
          final hafs = verseWords(a);
          final k = data.fromHafs(a.surah, a.number);
          final own = data.words(k.surah, k.ayah);
          if (a.surah != surah) {
            // Kept while its verses are asked for.
            grammar?.close();
            grammar = c.listen(
              surahGrammarProvider(surah = a.surah),
              (_, _) {},
            );
          }
          final asked = readAsHafsProvider((surah: a.surah, ayah: a.number));
          final kept = c.listen(asked, (_, _) {});
          final (words: alike, irab: holds) = (await c.read(asked.future))!;
          kept.close();
          final alone = data.irabHolds(a.surah, a.number, hafs);
          if (holds) expect(alone, isTrue);
          for (var w = 1; w <= hafs.length; w++) {
            final o =
                data.hafsWord(k.surah, k.ayah, w, hafs) ==
                (a.surah, a.number, w);
            // Nothing is shown for a word whose study does not open.
            if (alike.contains(w)) expect(o, isTrue);
            if (o) opens++;
            if (alike.contains(w)) same++;
            if (alike.contains(w) && holds) irab++;
            lines.writeln(
              [
                a.surah,
                a.number,
                w,
                k.ayah,
                o ? 1 : 0,
                alike.contains(w) ? 1 : 0,
                holds ? 1 : 0,
                hafs[w - 1],
                own.length == hafs.length ? own[w - 1] : '',
                alone ? 1 : 0,
              ].join('\t'),
            );
          }
        }
        Directory(out!).createSync(recursive: true);
        File(p.join(out, 'riwaya-${edition.name}.tsv'))
            .writeAsStringSync('$lines');
        printOnFailure('$opens $same $irab');
        // ignore: avoid_print
        print('${edition.name}: opens $opens, sarf $same, irab $irab');
      }
    },
    skip: packs == null || out == null ? 'needs the installed packs' : false,
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
