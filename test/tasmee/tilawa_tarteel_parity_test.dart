import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:tibyan/core/db/user_database.dart';
import 'package:tibyan/features/hifz/data/tilawa_analytics_repository.dart';
import 'package:tibyan/features/hifz/domain/hifz_analytics_calculator.dart';
import 'package:tibyan/features/tasmee/data/mistake_audio_player.dart';
import 'package:tibyan/features/tasmee/data/session_audio_recorder.dart';
import 'package:tibyan/features/tasmee/data/tasmee_backend.dart';
import 'package:tibyan/features/tasmee/data/tasmee_feedback.dart';
import 'package:tibyan/features/tasmee/domain/alignment_engine.dart';
import 'package:tibyan/features/tasmee/domain/expected_words.dart';
import 'package:tibyan/features/tasmee/domain/recitation_range.dart';
import 'package:tibyan/features/tasmee/domain/tasmee_session_request.dart';
import 'package:tibyan/features/tasmee/domain/word_match.dart';
import 'package:tibyan/features/tasmee/presentation/tasmee_session_controller.dart';
import 'package:tibyan/features/tasmee/data/tilawa_model_manager.dart';
import 'package:tibyan/features/tasmee/data/tilawa_recitation_engine.dart';
import 'package:tibyan/features/tasmee/domain/alignment_engine.dart';
import 'package:tibyan/features/tasmee/domain/expected_words.dart';
import 'package:tibyan/features/tasmee/domain/recitation_engine.dart';
import 'package:tibyan/features/tasmee/domain/tilawa_mushaf_state.dart';
import 'package:tilawa_sdk/tilawa_sdk.dart';

List<ExpectedWord> _sampleFatihaWords() => const [
  ExpectedWord(
    index: 0,
    verseId: 1,
    surah: 1,
    ayah: 1,
    word: 1,
    page: 1,
    display: 'بِسْمِ',
    matching: 'بسم',
    isLastInVerse: false,
  ),
  ExpectedWord(
    index: 1,
    verseId: 1,
    surah: 1,
    ayah: 1,
    word: 2,
    page: 1,
    display: 'ٱللَّهِ',
    matching: 'الله',
    isLastInVerse: false,
  ),
  ExpectedWord(
    index: 2,
    verseId: 1,
    surah: 1,
    ayah: 1,
    word: 3,
    page: 1,
    display: 'ٱلرَّحْمَـٰنِ',
    matching: 'الرحمن',
    isLastInVerse: false,
  ),
  ExpectedWord(
    index: 3,
    verseId: 1,
    surah: 1,
    ayah: 1,
    word: 4,
    page: 1,
    display: 'ٱلرَّحِيمِ',
    matching: 'الرحيم',
    isLastInVerse: true,
  ),
];

void main() {
  group('Latency & Audio Tuning Profile', () {
    test('default TilawaModelState enforces Lite, telemetry=false, next-word, Pronunciation.all', () {
      const state = TilawaModelState();
      expect(state.tier, TilawaTier.lite);
      expect(state.pronunciationEnabled, isTrue);
      expect(state.confirmMode, TilawaConfirmMode.nextWord);

      final opts = state.toTilawaOptions();
      expect(opts.tier, TilawaTier.lite);
      expect(opts.models, 'v3');
      expect(opts.threads, 1);
      expect(opts.telemetry, isFalse);

      final policy = state.toSessionPolicy();
      expect(policy.confirm, Confirm.nextWord);
      expect(policy.pronunciation, Pronunciation.all);
      expect(policy.countSelfCorrections, isFalse);
    });

    test('pcm16ToFloat32 normalizes 16-bit signed PCM without resampling', () {
      final pcm = Int16List.fromList([0, 16384, -32768, 32767]);
      final floats = pcm16ToFloat32(pcm);
      expect(floats.length, 4);
      expect(floats[0], closeTo(0.0, 1e-6));
      expect(floats[1], closeTo(0.5, 1e-6));
      expect(floats[2], closeTo(-1.0, 1e-6));
      expect(floats[3], closeTo(32767 / 32768.0, 1e-5));
    });
  });

  group('TilawaEventMapper & TilawaMushafState', () {
    test('maps PositionEvent, early due:true omission, Tajweed error, and self-correction', () {
      final state = TilawaMushafState(_sampleFatihaWords(), hideVerses: true);
      expect(state.statusOf(0), WordStatus.hidden);

      // 1. PositionEvent reveals words up through (1:1:2)
      final posRaw = TilawaEvent.parse(
        jsonEncode({
          'type': 'position',
          'timeMs': 1200,
          'referenceVersion': 'v3',
          'state': 'locked',
          'observed': [
            {
              'word': {'surah': 1, 'ayah': 1, 'word': 2},
              'span': {
                'start': {'surah': 1, 'ayah': 1, 'word': 1},
                'end': {'surah': 1, 'ayah': 1, 'word': 2},
              },
              'confidence': 0.95,
              'cost': 0.1,
              'per': 0.05,
            },
          ],
        }),
      );
      final posEvent = TilawaEventMapper.mapEvent(posRaw, baseOffsetMs: 500)!;
      expect(posEvent, isA<RecitationPositionEvent>());
      expect((posEvent as RecitationPositionEvent).elapsedAudioMs, 1700);
      expect(state.apply(posEvent), isTrue);
      expect(state.statusOf(0), WordStatus.correct);
      expect(state.statusOf(1), WordStatus.correct);
      expect(state.statusOf(2), WordStatus.hidden);
      expect(state.cursor, 2);

      // 2. Early suspected omission with due: true flags word 2 immediately
      final dueRaw = TilawaEvent.parse(
        jsonEncode({
          'type': 'checker',
          'id': 'm-omit-1',
          'timeMs': 2100,
          'state': 'suspected',
          'errorClass': 'omitted_word',
          'location': {'surah': 1, 'ayah': 1, 'word': 3},
          'confidence': 0.82,
          'due': true,
        }),
      );
      final dueEvent = TilawaEventMapper.mapEvent(dueRaw, baseOffsetMs: 500)!;
      expect(state.apply(dueEvent), isTrue);
      expect(state.statusOf(2), WordStatus.skipped);
      expect(state.dueOmissions.contains(2), isTrue);

      // 3. Pronunciation / Tajweed error (madd_natural -> canonical 'madd')
      final tajweedRaw = TilawaEvent.parse(
        jsonEncode({
          'type': 'checker',
          'id': 'm-tajweed-1',
          'timeMs': 3400,
          'state': 'confirmed',
          'errorClass': 'madd_natural',
          'location': {'surah': 1, 'ayah': 1, 'word': 4},
          'confidence': 0.91,
          'due': false,
        }),
      );
      final tajweedEvent =
          TilawaEventMapper.mapEvent(tajweedRaw, baseOffsetMs: 500)!;
      expect(state.apply(tajweedEvent), isTrue);
      expect(state.pronunciationMistakes[3]?.errorClass, 'madd');
      expect(
        state.pronunciationMistakes[3]?.category,
        RecitationErrorCategory.pronunciation,
      );
      expect(state.pronunciationMistakes[3]?.elapsedAudioMs, 3900);
      expect(state.tajweedMistakeCount, 1);

      // 4. Self-correction resolves omission cleanly
      final resolvedRaw = TilawaEvent.parse(
        jsonEncode({
          'type': 'checker',
          'id': 'm-omit-1',
          'timeMs': 3600,
          'state': 'resolved',
          'errorClass': 'omitted_word',
          'location': {'surah': 1, 'ayah': 1, 'word': 3},
          'confidence': 0.88,
          'due': false,
        }),
      );
      final resolvedEvent =
          TilawaEventMapper.mapEvent(resolvedRaw, baseOffsetMs: 500)!;
      expect(state.apply(resolvedEvent), isTrue);
      expect(state.statusOf(2), WordStatus.correctedAfterError);
      expect(state.dueOmissions.contains(2), isFalse);
      expect(state.selfCorrected.contains(2), isTrue);
    });

    test('peekNextWord and peekCurrentAyah reveal hidden words as hints', () {
      final state = TilawaMushafState(_sampleFatihaWords(), hideVerses: true);
      expect(state.peekNextWord(), 0);
      expect(state.hinted, contains(0));
      final rest = state.peekCurrentAyah();
      expect(rest, [1, 2, 3]);
      expect(state.hinted, {0, 1, 2, 3});
    });
  });

  group('SessionWavRecorder & MistakeAudioPlayer', () {
    test('tees 16 kHz mono PCM16 to WAV and trims mistake clip window', () async {
      final tmp = await Directory.systemTemp.createTemp('tibyan_wav_test_');
      try {
        final recorder = await SessionWavRecorder.create(directory: tmp);
        // Write 5 seconds of 16 kHz mono PCM16 (80,000 samples)
        final samples = Int16List(80000);
        for (var i = 0; i < samples.length; i++) {
          samples[i] = (i % 1000) - 500;
        }
        await recorder.writePcm16(samples);
        expect(recorder.elapsedAudioMs, 5000);
        final path = await recorder.finalize();

        final fileBytes = await File(path).readAsBytes();
        // 44-byte RIFF header + 160,000 bytes of PCM16
        expect(fileBytes.length, 44 + 160000);
        expect(String.fromCharCodes(fileBytes.sublist(0, 4)), 'RIFF');
        expect(String.fromCharCodes(fileBytes.sublist(8, 12)), 'WAVE');

        // Clip window clamps at 0 for early timestamps
        final earlyWin = MistakeAudioPlayer.clipWindow(800);
        expect(earlyWin.start, Duration.zero);
        expect(earlyWin.end, const Duration(milliseconds: 3300));

        // Extract [max(0, 2500 - 1500), 2500 + 2500] = [1000ms, 5000ms] = 4s
        final clip = await SessionWavRecorder.extractMistakeClip(
          sourceWavPath: path,
          elapsedAudioMs: 2500,
          outputDir: tmp,
        );
        final clipBytes = await clip.readAsBytes();
        expect(clipBytes.length, 44 + 4000 * 32);
      } finally {
        await tmp.delete(recursive: true);
      }
    });
    test(
      'concurrent unawaited writePcm16 calls serialize cleanly before finalize',
      () async {
        final tmp = await Directory.systemTemp.createTemp('tilawa_wav_race_');
        addTearDown(() => tmp.delete(recursive: true));

        final recorder = await SessionWavRecorder.create(directory: tmp);
        final frame = Int16List.fromList(List<int>.filled(512, 1000));
        // Fire 50 concurrent writes without awaiting each one (simulating 32 ms mic frames).
        for (var i = 0; i < 50; i++) {
          recorder.writePcm16(frame);
        }
        final wavPath = await recorder.finalize();
        final bytes = await File(wavPath).readAsBytes();
        // 44-byte header + 50 * 512 samples * 2 bytes/sample = 51244 bytes.
        expect(bytes.length, 44 + 50 * 512 * 2);
        expect(String.fromCharCodes(bytes.sublist(0, 4)), 'RIFF');
        expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WAVE');
      },
    );
  });

  group('HifzAnalyticsCalculator Streaks & Badges', () {
    test('computes streaks across in-app & external sessions and midnight boundaries', () {
      // Simulate local dates across consecutive days including late-night (23:55)
      // and early-morning (00:05) sessions.
      final now = DateTime(2026, 12, 19, 14, 0);
      final sessions = [
        // Day -2 at 23:55 local
        AnalyticsSessionSample(
          startedAt: DateTime(2026, 12, 17, 23, 55),
          durationSec: 300,
          mode: 'memorization',
          surahStart: 1,
          ayahStart: 1,
          surahEnd: 1,
          ayahEnd: 7,
          versesRecited: 7,
          wordsRecited: 29,
          memorizationMistakesCount: 0,
          tajweedMistakesCount: 0,
        ),
        // Day -1 at 00:05 local (external session!)
        AnalyticsSessionSample(
          startedAt: DateTime(2026, 12, 18, 0, 5),
          durationSec: 600,
          mode: 'external',
          surahStart: 78,
          ayahStart: 1,
          surahEnd: 78,
          ayahEnd: 40,
          versesRecited: 40,
          wordsRecited: 0,
          memorizationMistakesCount: 0,
          tajweedMistakesCount: 0,
        ),
        // Today at 08:30 local
        AnalyticsSessionSample(
          startedAt: DateTime(2026, 12, 19, 8, 30),
          durationSec: 420,
          mode: 'follow_along',
          surahStart: 36,
          ayahStart: 1,
          surahEnd: 36,
          ayahEnd: 12,
          versesRecited: 12,
          wordsRecited: 90,
          memorizationMistakesCount: 1,
          tajweedMistakesCount: 0,
        ),
      ];

      final summary = HifzAnalyticsCalculator.computeStreaks(sessions, now: now);
      expect(summary.currentStreak, 3);
      expect(summary.longestStreak, 3);
      expect(summary.totalActiveDays, 3);
      expect(summary.activeDaysLast7, [false, false, false, false, true, true, true]);
    });
  });

  group('UserDatabase v14 -> v15 Migration & Analytics Persistence', () {
    test('migrates non-destructively from upstream schema v14 and persists timestamped mistakes', () async {
      // 1. Seed a raw SQLite DB stamped at upstream Tibyan schemaVersion 14
      //    with an existing upstream `recitation_session` row.
      final rawDb = sqlite.sqlite3.openInMemory();
      rawDb.execute('PRAGMA user_version = 14;');
      rawDb.execute('''
        CREATE TABLE recitation_session (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          uuid TEXT NOT NULL,
          updated_at INTEGER NOT NULL,
          deleted_at INTEGER,
          kind TEXT NOT NULL,
          from_verse INTEGER NOT NULL,
          to_verse INTEGER NOT NULL,
          started_at INTEGER NOT NULL,
          ended_at INTEGER NOT NULL,
          accuracy REAL,
          sensitivity TEXT
        );
      ''');
      rawDb.execute('''
        INSERT INTO recitation_session
          (uuid, updated_at, kind, from_verse, to_verse, started_at, ended_at, accuracy)
        VALUES ('upstream-uuid-1', 1700000000, 'voice', 1, 7, 1700000000, 1700000120, 0.95);
      ''');

      // 2. Open UserDatabase over the v14 DB -> triggers onUpgrade(14 -> 15)
      final db = UserDatabase(NativeDatabase.opened(rawDb));
      addTearDown(db.close);

      final repo = TilawaAnalyticsRepository(db);

      // Verify upstream row survived intact
      final upstreamRows = await db
          .customSelect('SELECT uuid FROM recitation_session')
          .get();
      expect(upstreamRows.length, 1);
      expect(upstreamRows.first.read<String>('uuid'), 'upstream-uuid-1');

      // 3. Persist a Tilawa session with timestamped mistakes
      final start = DateTime(2026, 12, 19, 10, 0);
      final end = DateTime(2026, 12, 19, 10, 5);
      final sid = await repo.saveRecitationSession(
        startedAt: start,
        endedAt: end,
        mode: 'memorization',
        surahStart: 1,
        ayahStart: 1,
        surahEnd: 1,
        ayahEnd: 7,
        versesRecited: 7,
        wordsRecited: 29,
        audioFilePath: '/tmp/session_1.wav',
        mistakes: const [
          RecitationMistake(
            id: 'm1',
            location: (surah: 1, ayah: 1, word: 3),
            category: RecitationErrorCategory.pronunciation,
            errorClass: 'madd',
            state: RecitationMistakeState.confirmed,
            due: false,
            confidence: 0.9,
            elapsedAudioMs: 4250,
          ),
        ],
        wordTexts: const {(surah: 1, ayah: 1, word: 3): 'ٱلرَّحْمَـٰنِ'},
      );
      expect(sid, greaterThan(0));

      final mistakes = await repo.listMistakes(sessionId: sid);
      expect(mistakes.length, 1);
      expect(mistakes.first.audioOffsetMs, 4250);
      expect(mistakes.first.category, 'pronunciation');
      expect(mistakes.first.errorType, 'madd');

      // 4. Log external session, create custom goal, record voice search
      await repo.logExternalSession(
        date: DateTime(2026, 12, 18, 9, 0),
        durationMinutes: 20,
        surahStart: 2,
        ayahStart: 1,
        surahEnd: 2,
        ayahEnd: 10,
        versesRecited: 10,
        notes: 'Fajr revision',
      );
      await repo.createGoal(
        title: 'Daily 15 min',
        type: 'daily_minutes',
        targetValue: 15,
        reminderTime: '06:00',
      );
      await repo.recordSearch(
        queryText: 'ٱلْحَمْدُ لِلَّهِ',
        source: 'voice',
        matchedSurah: 1,
        matchedAyah: 2,
      );

      final streaks = await repo.computeStreaks(now: DateTime(2026, 12, 19, 14, 0));
      expect(streaks.currentStreak, 2);
      expect((await repo.listGoals(activeOnly: true)).length, 1);
      expect((await repo.listSearchHistory()).first.source, 'voice');
      expect((await repo.weakSpots(category: 'pronunciation')).first.count, 1);
    });
  });

  group('TasmeeFeedback Word-Only Alerts', () {
    test(
      'triggers 2x mistake alert + sound on word mistakes, 1x on correction, and ignores Tajweed/harakat/madd/ghunnah',
      () {
        final spy = _SpyTasmeeFeedback();
        final words = [
          const ExpectedWord(
            index: 0,
            verseId: 1,
            surah: 1,
            ayah: 1,
            word: 1,
            page: 1,
            display: 'بِسْمِ',
            matching: 'بسم',
            isLastInVerse: false,
          ),
          const ExpectedWord(
            index: 1,
            verseId: 1,
            surah: 1,
            ayah: 1,
            word: 2,
            page: 1,
            display: 'ٱللَّهِ',
            matching: 'الله',
            isLastInVerse: true,
          ),
        ];
        final ctrl = TasmeeSessionController(
          request: TasmeeSessionRequest(
            range: const VerseRange(
              fromSurah: 1,
              fromAyah: 1,
              toSurah: 1,
              toAyah: 1,
            ),
            words: words,
            mode: TasmeeMode.continuous,
          ),
          backend: TasmeeBackend(),
          onError: ErrorBehavior.continueReading,
          strictness: MatchStrictness.medium,
          toastSeconds: 2,
          vibration: true,
          feedback: spy,
        );
        addTearDown(ctrl.dispose);

        // 1. Tajweed / harakat / madd / ghunnah mistakes MUST NOT trigger alerts.
        for (final cls in const ['short_vowel', 'madd_natural', 'ghunnah', 'shadda']) {
          ctrl.handleTilawaEventForTest(
            RecitationMistakeEvent(
              RecitationMistake(
                id: 'taj_$cls',
                location: (surah: 1, ayah: 1, word: 1),
                category: RecitationErrorCategory.pronunciation,
                errorClass: cls,
                state: RecitationMistakeState.confirmed,
                due: false,
                confidence: 0.9,
                elapsedAudioMs: 500,
              ),
            ),
            phase: TasmeePhase.listening,
          );
          ctrl.handleTilawaEventForTest(
            RecitationMistakeEvent(
              RecitationMistake(
                id: 'taj_$cls',
                location: (surah: 1, ayah: 1, word: 1),
                category: RecitationErrorCategory.pronunciation,
                errorClass: cls,
                state: RecitationMistakeState.resolved,
                due: false,
                confidence: 0.9,
                elapsedAudioMs: 700,
              ),
            ),
            phase: TasmeePhase.listening,
          );
        }
        expect(spy.mistakeCalls, 0);
        expect(spy.correctionCalls, 0);

        // 2. Word omission (due: true) followed by confirmed for same ID fires ONCE.
        ctrl.handleTilawaEventForTest(
          RecitationMistakeEvent(
            const RecitationMistake(
              id: 'm1',
              location: (surah: 1, ayah: 1, word: 2),
              category: RecitationErrorCategory.memorization,
              errorClass: 'omitted_word',
              state: RecitationMistakeState.suspected,
              due: true,
              confidence: 0.85,
              elapsedAudioMs: 1200,
            ),
          ),
          phase: TasmeePhase.listening,
        );
        ctrl.handleTilawaEventForTest(
          RecitationMistakeEvent(
            const RecitationMistake(
              id: 'm1',
              location: (surah: 1, ayah: 1, word: 2),
              category: RecitationErrorCategory.memorization,
              errorClass: 'omitted_word',
              state: RecitationMistakeState.confirmed,
              due: true,
              confidence: 0.95,
              elapsedAudioMs: 1400,
            ),
          ),
          phase: TasmeePhase.listening,
        );
        expect(spy.mistakeCalls, 1);
        expect(spy.correctionCalls, 0);

        // 3. Correction (resolved) fires 1x correction vibration and no extra mistake alert.
        ctrl.handleTilawaEventForTest(
          RecitationMistakeEvent(
            const RecitationMistake(
              id: 'm1',
              location: (surah: 1, ayah: 1, word: 2),
              category: RecitationErrorCategory.memorization,
              errorClass: 'omitted_word',
              state: RecitationMistakeState.resolved,
              due: false,
              confidence: 0.95,
              elapsedAudioMs: 1800,
            ),
          ),
          phase: TasmeePhase.listening,
        );
        expect(spy.mistakeCalls, 1);
        expect(spy.correctionCalls, 1);

        // 4. When paused (not listening), word mistakes do not trigger alerts.
        ctrl.handleTilawaEventForTest(
          RecitationMistakeEvent(
            const RecitationMistake(
              id: 'm2',
              location: (surah: 1, ayah: 1, word: 1),
              category: RecitationErrorCategory.memorization,
              errorClass: 'wrong_word',
              state: RecitationMistakeState.confirmed,
              due: false,
              confidence: 0.9,
              elapsedAudioMs: 2200,
            ),
          ),
          phase: TasmeePhase.paused,
        );
        expect(spy.mistakeCalls, 1);
      },
    );
  });
}


class _SpyTasmeeFeedback extends TasmeeFeedback {
  int mistakeCalls = 0;
  int correctionCalls = 0;

  @override
  Future<void> warmUp() async {}

  @override
  Future<void> onWordMistake({required bool vibrate}) async {
    mistakeCalls++;
  }

  @override
  Future<void> onWordCorrected({required bool vibrate}) async {
    correctionCalls++;
  }

  @override
  Future<void> dispose() async {}
}
