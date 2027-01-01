import 'dart:typed_data';

/// 1-based Mushaf word coordinate matching both `content.db` (`word_box.word`)
/// and Tilawa's `WordRef`.
typedef RecitationWordRef = ({int surah, int ayah, int word});

/// High-level recitation tracking mode.
enum RecitationSessionMode {
  /// Hide verses and reveal word-by-word as the user recites a passage.
  memorization,

  /// Follow along freely across the Mushaf without hiding verses.
  followAlong,
}

/// A passage in a single surah (1-based inclusive ayahs).
class RecitationPassage {
  const RecitationPassage({
    required this.surah,
    required this.fromAyah,
    required this.toAyah,
  });

  final int surah;
  final int fromAyah;
  final int toAyah;
}

/// Top-level mistake category used to differentiate visual markers and analytics.
enum RecitationErrorCategory {
  /// Wrong, omitted, added word, or skipped passage (red marker).
  memorization,

  /// Tilawa v5 Tajweed / pronunciation slip (amber/orange marker).
  pronunciation,
}

/// Lifecycle state of a detected mistake.
enum RecitationMistakeState { suspected, confirmed, resolved, uncertain }

/// A single mistake reported by a [RecitationEngine].
class RecitationMistake {
  const RecitationMistake({
    required this.id,
    required this.location,
    required this.category,
    required this.errorClass,
    required this.state,
    required this.due,
    required this.confidence,
    required this.elapsedAudioMs,
    this.expectedPhonemes,
    this.observedPhonemes,
  });

  final String id;
  final RecitationWordRef location;
  final RecitationErrorCategory category;

  /// Canonical Tilawa error class (e.g. `wrong_word`, `omitted_word`,
  /// `added_word`, `skipped_passage`, `harakat`, `shadda`, `madd`, `ghunna`,
  /// `tafkheem`, `qalqalah`, `makharij`).
  final String errorClass;

  final RecitationMistakeState state;

  /// True when a suspected omission is already owed (~1.1 s earlier indicator).
  final bool due;

  final double confidence;

  /// Offset from the start of the active session audio recording in ms.
  final int elapsedAudioMs;

  final String? expectedPhonemes;
  final String? observedPhonemes;

  /// Whether this mistake should currently be displayed on the Mushaf.
  bool get isVisible =>
      state == RecitationMistakeState.confirmed ||
      (state == RecitationMistakeState.suspected && due);

  bool get isResolved => state == RecitationMistakeState.resolved;

  RecitationMistake copyWith({
    RecitationMistakeState? state,
    bool? due,
    double? confidence,
    int? elapsedAudioMs,
  }) => RecitationMistake(
    id: id,
    location: location,
    category: category,
    errorClass: errorClass,
    state: state ?? this.state,
    due: due ?? this.due,
    confidence: confidence ?? this.confidence,
    elapsedAudioMs: elapsedAudioMs ?? this.elapsedAudioMs,
    expectedPhonemes: expectedPhonemes,
    observedPhonemes: observedPhonemes,
  );
}

/// Events emitted by a [RecitationEngine] during an active session.
sealed class RecitationEngineEvent {
  const RecitationEngineEvent();
}

/// Live word-level cursor update on the Mushaf.
final class RecitationPositionEvent extends RecitationEngineEvent {
  const RecitationPositionEvent({
    required this.word,
    required this.elapsedAudioMs,
    this.state = 'locked',
    this.expected,
    this.withdrawn = const [],
    this.observed = const [],
  });

  final RecitationWordRef word;
  final int elapsedAudioMs;
  final String state;
  final RecitationWordRef? expected;
  final List<RecitationWordRef> withdrawn;
  final List<RecitationWordRef> observed;
}

/// Mistake created, escalated (`due: true` / `confirmed`), or resolved.
final class RecitationMistakeEvent extends RecitationEngineEvent {
  const RecitationMistakeEvent(this.mistake);

  final RecitationMistake mistake;
}

/// Debug-only rolling latency telemetry sample.
final class RecitationRtfEvent extends RecitationEngineEvent {
  const RecitationRtfEvent({
    required this.chunkAudioMs,
    required this.processingMs,
    required this.rollingRtf,
  });

  final double chunkAudioMs;
  final double processingMs;
  final double rollingRtf;
}

/// Engine-agnostic interface for on-device Quran recitation tracking.
///
/// Implementations (e.g. `TilawaRecitationEngine`, legacy Sherpa adapter)
/// accept strictly 16 kHz mono 16-bit signed PCM audio and emit Mushaf-indexed
/// position and mistake events.
abstract interface class RecitationEngine {
  static const int sampleRate = 16000;

  Stream<RecitationEngineEvent> get events;

  /// Rolling Real-Time Factor (< 0.5x target on mobile CPUs).
  double get rollingRtf;

  /// Total active audio milliseconds fed across all takes in this session.
  int get elapsedAudioMs;

  bool get isPaused;
  bool get isActive;

  Future<void> startMemorization(RecitationPassage passage);
  Future<void> startFollowAlong();

  /// Feeds raw 16 kHz mono PCM16 samples into the engine.
  Future<void> pushPcm16(Int16List samples);

  /// Pauses audio feeding without ending the logical session.
  Future<void> pause();

  /// Resumes the logical session (starting a continuation take if needed).
  Future<void> resume();

  /// Ends the session, draining pending audio and finalizing mistakes.
  Future<List<RecitationMistake>> end();

  Future<void> dispose();
}

/// Bilingual (Arabic + English) rule metadata for Tajweed and memorization errors.
class TajweedRuleInfo {
  const TajweedRuleInfo({
    required this.canonicalKey,
    required this.category,
    required this.titleAr,
    required this.titleEn,
    required this.explanationAr,
    required this.explanationEn,
  });

  final String canonicalKey;
  final RecitationErrorCategory category;
  final String titleAr;
  final String titleEn;
  final String explanationAr;
  final String explanationEn;

  String titleFor(String languageCode) =>
      languageCode == 'ar' ? titleAr : titleEn;

  String explanationFor(String languageCode) =>
      languageCode == 'ar' ? explanationAr : explanationEn;
}

/// Maps Tilawa v3/v5 error class strings to canonical categories & AR/EN explanations.
abstract final class TajweedRuleCatalog {
  static const _memorizationClasses = {
    'wrong_word',
    'omitted_word',
    'added_word',
    'skipped_passage',
  };

  /// Classifies a Tilawa `errorClass` string into memorization vs pronunciation.
  static RecitationErrorCategory classify(String errorClass) {
    final normalized = errorClass.toLowerCase();
    if (_memorizationClasses.contains(normalized)) {
      return RecitationErrorCategory.memorization;
    }
    return RecitationErrorCategory.pronunciation;
  }

  /// Normalizes granular Tilawa v5 classes (e.g. `madd_natural`, `short_vowel`)
  /// into the 11 canonical keys used for analytics and UI badges.
  static String canonicalKey(String errorClass) {
    final e = errorClass.toLowerCase();
    if (_memorizationClasses.contains(e)) return e;
    if (e.contains('harakat') ||
        e.contains('vowel') ||
        e.contains('tashkeel')) {
      return 'harakat';
    }
    if (e.contains('shadda') || e.contains('gemin')) return 'shadda';
    if (e.contains('madd') || e.contains('elong')) return 'madd';
    if (e.contains('ghunna') ||
        e.contains('ikhfa') ||
        e.contains('idgham') ||
        e.contains('iqlab')) {
      return 'ghunna';
    }
    if (e.contains('tafkheem') ||
        e.contains('tafkhim') ||
        e.contains('tarqeeq') ||
        e.contains('heavy') ||
        e.contains('light')) {
      return 'tafkheem';
    }
    if (e.contains('qalqal')) return 'qalqalah';
    return 'makharij';
  }

  static TajweedRuleInfo describe(String errorClass) {
    final key = canonicalKey(errorClass);
    return _catalog[key] ?? _catalog['makharij']!;
  }

  static const Map<String, TajweedRuleInfo> _catalog = {
    'wrong_word': TajweedRuleInfo(
      canonicalKey: 'wrong_word',
      category: RecitationErrorCategory.memorization,
      titleAr: 'كلمة خاطئة',
      titleEn: 'Wrong Word',
      explanationAr: 'تمت تلاوة كلمة مختلفة عن الكلمة الموجودة في المصحف.',
      explanationEn:
          'A different word was recited in place of the Mushaf word.',
    ),
    'omitted_word': TajweedRuleInfo(
      canonicalKey: 'omitted_word',
      category: RecitationErrorCategory.memorization,
      titleAr: 'كلمة محذوفة',
      titleEn: 'Omitted Word',
      explanationAr: 'تم تجاوز هذه الكلمة دون تلاوتها.',
      explanationEn: 'This word was skipped during recitation.',
    ),
    'added_word': TajweedRuleInfo(
      canonicalKey: 'added_word',
      category: RecitationErrorCategory.memorization,
      titleAr: 'كلمة زائدة',
      titleEn: 'Added Word',
      explanationAr: 'تمت إضافة كلمة غير موجودة في هذا الموضع.',
      explanationEn: 'An extra word was inserted that is not in this ayah.',
    ),
    'skipped_passage': TajweedRuleInfo(
      canonicalKey: 'skipped_passage',
      category: RecitationErrorCategory.memorization,
      titleAr: 'مقطع متجاوَز',
      titleEn: 'Skipped Passage',
      explanationAr: 'تم الانتقال إلى موضع لاحق وتجاوز عدة كلمات أو آيات.',
      explanationEn: 'Multiple words or ayahs were skipped ahead.',
    ),
    'harakat': TajweedRuleInfo(
      canonicalKey: 'harakat',
      category: RecitationErrorCategory.pronunciation,
      titleAr: 'خطأ في الحركة (التشكيل)',
      titleEn: 'Harakat (Short Vowel)',
      explanationAr:
          'تحقق من الفتحة أو الضمة أو الكسرة أو السكون في هذه الكلمة.',
      explanationEn: 'Check the fatha, damma, kasra, or sukun on this word.',
    ),
    'shadda': TajweedRuleInfo(
      canonicalKey: 'shadda',
      category: RecitationErrorCategory.pronunciation,
      titleAr: 'الشدة (التشديد)',
      titleEn: 'Shadda (Gemination)',
      explanationAr: 'يلزم تشديد الحرف وإعطاؤه زمن حرفين (ساكن فمتحرك).',
      explanationEn: 'Hold the doubled consonant firmly with full gemination.',
    ),
    'madd': TajweedRuleInfo(
      canonicalKey: 'madd',
      category: RecitationErrorCategory.pronunciation,
      titleAr: 'المد',
      titleEn: 'Madd (Elongation)',
      explanationAr:
          'أعطِ حرف المد حقه من الحركات (طبيعي حركتان أو فرعي حسب الحكم).',
      explanationEn:
          'Sustain the vowel elongation for its required count of beats.',
    ),
    'ghunna': TajweedRuleInfo(
      canonicalKey: 'ghunna',
      category: RecitationErrorCategory.pronunciation,
      titleAr: 'الغنة',
      titleEn: 'Ghunna (Nasalization)',
      explanationAr: 'أظهر صوت الغنة من الخيشوم بمقدار حركتين (في النون والميم المشددتين أو الإخفاء والإدغام).',
      explanationEn:
          'Produce a clear two-beat nasal resonance from the nasal passage.',
    ),
    'tafkheem': TajweedRuleInfo(
      canonicalKey: 'tafkheem',
      category: RecitationErrorCategory.pronunciation,
      titleAr: 'التفخيم والترقيق',
      titleEn: 'Tafkheem & Tarqeeq',
      explanationAr:
          'انتبه لتفخيم حروف الاستعلاء والراء/اللام المفخمة وترقيق ما عداها.',
      explanationEn: 'Check heavy (tafkheem) vs. light (tarqeeq) articulation on this letter.',
    ),
    'qalqalah': TajweedRuleInfo(
      canonicalKey: 'qalqalah',
      category: RecitationErrorCategory.pronunciation,
      titleAr: 'القلقلة',
      titleEn: 'Qalqalah (Echoing Bounce)',
      explanationAr: 'أظهر اضطراب المخرج عند سكون أحد حروف (ق ط ب ج د).',
      explanationEn: 'Release a crisp echoing bounce on the resting qalqalah letter (ق ط ب ج د).',
    ),
    'makharij': TajweedRuleInfo(
      canonicalKey: 'makharij',
      category: RecitationErrorCategory.pronunciation,
      titleAr: 'مخارج الحروف',
      titleEn: 'Makharij (Articulation Point)',
      explanationAr: 'تحقق من مخرج الحرف وصفاته لئلا يلتبس بحرف مجاور.',
      explanationEn: 'Articulate each consonant from its precise point so it does not blend with a similar letter.',
    ),
  };
}
