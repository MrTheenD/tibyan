import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/settings/app_settings.dart';
import '../../../core/ui/look_kit.dart';
import '../../audio/recitation.dart';
import '../data/page_pack.dart';
import '../data/riwaya_data.dart';
import '../mushaf_providers.dart';
import '../../../core/ui/meta_separator.dart';

const studyPreviewEnabled = bool.fromEnvironment('TIBYAN_STUDY_PREVIEW');

enum StudyAction { tafsir, words, note }

/// Closes the verse services first, so the page stays visible above the
/// reflection sheet, then opens the sheet.
Future<StudyAction?> openStudyPreview(
  BuildContext context, {
  required VoidCallback closeServices,
  required String reference,
}) {
  closeServices();
  return showStudyPreview(context, reference: reference);
}

Future<StudyAction?> showStudyPreview(
  BuildContext context, {
  required String reference,
}) => showModalBottomSheet<StudyAction>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => LookTheme(
    child: FractionallySizedBox(
      heightFactor: .56,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(
            studyText(context, 'مساحة التدبّر', 'Reflection space'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          MetaText(reference),
          const SizedBox(height: 16),
          for (final (action, icon, ar, en) in [
            (
              StudyAction.tafsir,
              Icons.menu_book_outlined,
              'قارن التفاسير',
              'Compare tafsirs',
            ),
            (
              StudyAction.words,
              Icons.notes,
              'معاني كلمات الآية',
              'Verse word meanings',
            ),
            (StudyAction.note, Icons.edit_note, 'اكتب ملاحظة', 'Write a note'),
          ])
            ListTile(
              leading: Icon(icon),
              title: Text(studyText(context, ar, en)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).pop(action),
            ),
        ],
      ),
    ),
  ),
);

String studyText(BuildContext context, String ar, String en) =>
    Localizations.localeOf(context).languageCode == 'ar' ? ar : en;

Future<bool?> showVoiceStudyPreview(BuildContext context) =>
    showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (_) => const LookTheme(child: _VoicePreview()),
    );

class _VoicePreview extends StatefulWidget {
  const _VoicePreview();

  @override
  State<_VoicePreview> createState() => _VoicePreviewState();
}

class _VoicePreviewState extends State<_VoicePreview> {
  static const _voice = MethodChannel('app.tibyan/study_voice');
  bool _listening = false;
  String? _result;
  String? _error;

  Future<void> _listen() async {
    setState(() {
      _listening = true;
      _result = null;
      _error = null;
    });
    try {
      final locale = Localizations.localeOf(context);
      final words = await _voice.invokeListMethod<String>(
        'listen',
        locale.languageCode == 'ar' ? 'ar-EG' : 'en-US',
      );
      if (!mounted) return;
      if (words?.any(isTafsirVoiceCommand) ?? false) {
        Navigator.of(context).pop(true);
        return;
      }
      setState(() => _result = words?.firstOrNull ?? '');
    } on PlatformException catch (e) {
      if (mounted) setState(() => _error = e.code);
    } on MissingPluginException {
      if (mounted) setState(() => _error = 'unavailable');
    } finally {
      if (mounted) setState(() => _listening = false);
    }
  }

  @override
  void dispose() {
    if (_listening) {
      unawaited(_voice.invokeMethod<void>('cancel').catchError((Object _) {}));
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            studyText(context, 'الوضع الصوتي', 'Voice controls'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          Text(
            studyText(
              context,
              'قل: «افتح تفسير الآية». يستخدم الزر خدمة التعرّف على الكلام في جهازك.',
              'Say “Open the verse explanation”. The button uses your device’s speech service.',
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _listening ? null : _listen,
            icon: const Icon(Icons.mic_none),
            label: Text(
              studyText(
                context,
                _listening ? 'جاري الاستماع…' : 'اضغط وتكلّم',
                _listening ? 'Listening…' : 'Press and speak',
              ),
            ),
          ),
          if (_error case final String code)
            Semantics(
              liveRegion: true,
              child: Text(voiceErrorText(context, code)),
            ),
          if (_result case final String result)
            Semantics(
              liveRegion: true,
              child: Text(
                result.isEmpty
                    ? studyText(
                        context,
                        'لم يصل أمر صوتي. جرّب مرة أخرى.',
                        'No voice command received. Try again.',
                      )
                    : studyText(
                        context,
                        'سمعت: «$result». جرّب «افتح تفسير الآية».',
                        'Heard “$result”. Try “Open the verse explanation”.',
                      ),
              ),
            ),
          TextButton(
            onPressed: _listening
                ? null
                : () => Navigator.of(context).pop(true),
            child: Text(
              studyText(context, 'افتح التفسير باللمس', 'Open tafsir by touch'),
            ),
          ),
        ],
      ),
    ),
  );
}

/// A clear message for each way listening can fail; the touch button
/// stays under it as the fallback.
String voiceErrorText(BuildContext context, String code) {
  final (ar, en) = switch (code) {
    'permission' || 'recognition_9' => (
      'لم يُسمح باستخدام الميكروفون. اسمح به من إعدادات الجهاز، أو افتح التفسير باللمس.',
      'Microphone access was not allowed. Allow it in the device settings, or open tafsir by touch.',
    ),
    'unavailable' ||
    'recognition_5' ||
    'recognition_10' ||
    'recognition_11' => (
      'خدمة التعرّف على الكلام غير متاحة على هذا الجهاز. افتح التفسير باللمس.',
      'Speech recognition is not available on this device. Open tafsir by touch.',
    ),
    'recognition_12' || 'recognition_13' => (
      'لغة التعرّف على الكلام غير متاحة في خدمة جهازك. افتح التفسير باللمس.',
      'Your device\'s speech service does not support this language. Open tafsir by touch.',
    ),
    'recognition_1' || 'recognition_2' || 'recognition_4' => (
      'تعذّر الوصول إلى خدمة التعرّف على الكلام، وقد تحتاج إلى الإنترنت. جرّب مرة أخرى أو افتح التفسير باللمس.',
      'Could not reach the speech service; it may need the internet. Try again or open tafsir by touch.',
    ),
    'timeout' || 'recognition_6' || 'recognition_7' => (
      'لم أسمع أمرًا واضحًا. جرّب مرة أخرى وقل «افتح تفسير الآية».',
      'No clear command was heard. Try again and say “Open the verse explanation”.',
    ),
    'busy' || 'recognition_8' => (
      'خدمة التعرّف مشغولة الآن. جرّب بعد لحظة.',
      'The speech service is busy. Try again in a moment.',
    ),
    _ => (
      'تعذّر التعرّف على الكلام. جرّب مرة أخرى أو افتح التفسير باللمس.',
      'Speech could not be recognized. Try again or open tafsir by touch.',
    ),
  };
  return studyText(context, ar, en);
}

bool isTafsirVoiceCommand(String input) {
  final command = input
      .toLowerCase()
      .replaceAll(RegExp('[أإآ]'), 'ا')
      .replaceAll(RegExp('[ً-ْـ]'), '')
      .replaceAll(RegExp(r'[^a-z\u0621-\u064a ]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return const {
    'افتح تفسير الاية',
    'افتح تفسير الايه',
    'افتح التفسير',
    'تفسير الاية',
    'open the verse explanation',
    'open tafsir',
    'open the tafsir',
  }.contains(command);
}

class QiraatStudyPreview extends ConsumerStatefulWidget {
  const QiraatStudyPreview({
    super.key,
    required this.surah,
    required this.ayah,
    required this.reference,
  });
  final int surah;
  final int ayah;
  final String reference;

  @override
  ConsumerState<QiraatStudyPreview> createState() => _QiraatStudyPreviewState();
}

class _QiraatStudyPreviewState extends ConsumerState<QiraatStudyPreview> {
  late final Future<RiwayaVerse?> _warsh = _mappedWarsh();
  late final _hafs = ref
      .read(mushafRepositoryProvider)
      .ayah(widget.surah, widget.ayah);
  bool _loading = false;
  bool _unavailable = false;

  Future<RiwayaVerse?> _mappedWarsh() async {
    final match = await exactRiwayaVerse(
      ref.read(packsDirProvider),
      MushafEdition.warsh,
      widget.surah,
      widget.ayah,
    );
    if (match == null) return null;
    final (verse, data, dir) = match;
    final bytes = await File('${dir.path}/${data.fontFile}').readAsBytes();
    await (FontLoader(
      'TibyanComparisonWarsh',
    )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    return verse;
  }

  Future<void> _play(Riwaya riwaya, int ayah) async {
    setState(() {
      _loading = true;
      _unavailable = false;
    });
    try {
      final reciters = await ref.read(allRecitersProvider.future);
      for (final reciter in reciters.where((r) => r.riwaya == riwaya.name)) {
        if (!mounted) return;
        final timings = await ref
            .read(mushafRepositoryProvider)
            .timings(reciter.id, widget.surah);
        if (!mounted) return;
        if (!timings.any((timing) => timing.ayah == ayah)) continue;
        await ref
            .read(recitationProvider.notifier)
            .play(widget.surah, from: ayah, to: ayah, reciter: reciter);
        return;
      }
      if (mounted) setState(() => _unavailable = true);
    } on Exception {
      if (mounted) setState(() => _unavailable = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(studyText(context, 'مختبر القراءات', 'Qiraat lab')),
    ),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          MetaText(
            widget.reference,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          FutureBuilder(
            future: _hafs,
            builder: (context, hafs) => FutureBuilder(
              future: _warsh,
              builder: (context, warsh) {
                final source = hafs.data;
                final verse = warsh.data;
                // The KFGQPC text, made for the KFGQPC font: the Tanzil
                // text's marks (the small high rounded zero of «أُو۟لَٰٓئِكَ»)
                // drew as black circles on a dotted ring in it.
                final hafsWords = RiwayaData.riwayaWords(
                  source?.displayText ?? '',
                );
                final warshWords = RiwayaData.riwayaWords(verse?.text ?? '');
                final changed = <int>{
                  if (hafsWords.length == warshWords.length)
                    for (var i = 0; i < hafsWords.length; i++)
                      if (_writtenForm(hafsWords[i]) !=
                          _writtenForm(warshWords[i]))
                        i,
                };
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (source != null)
                      _readingText(
                        studyText(context, 'حفص عن عاصم', 'Hafs from Asim'),
                        hafsWords,
                        'UthmanicHafs',
                        changed,
                      ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _loading
                          ? null
                          : () => _play(Riwaya.hafs, widget.ayah),
                      icon: const Icon(Icons.play_arrow),
                      label: Text(
                        studyText(context, 'استمع إلى حفص', 'Listen to Hafs'),
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (warsh.connectionState != ConnectionState.done)
                      const Center(child: CircularProgressIndicator())
                    else if (verse == null)
                      Text(
                        studyText(
                          context,
                          'تحتاج مقارنة ورش إلى مصحفه المثبّت وموضع يطابق آية حفص بدقة.',
                          'Warsh comparison requires an installed Warsh mushaf and an exact verse match.',
                        ),
                      )
                    else ...[
                      _readingText(
                        studyText(context, 'ورش عن نافع', 'Warsh from Nafi'),
                        warshWords,
                        'TibyanComparisonWarsh',
                        changed,
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _loading
                            ? null
                            : () => _play(Riwaya.warsh, verse.ayah),
                        icon: const Icon(Icons.play_arrow),
                        label: Text(
                          studyText(
                            context,
                            'استمع إلى ورش',
                            'Listen to Warsh',
                          ),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          if (_unavailable)
            Text(
              studyText(
                context,
                'لا يتوفر توقيت صوتي لهذا الموضع.',
                'No timed audio is available here.',
              ),
            ),
          TextButton(
            onPressed: () => ref.read(recitationProvider.notifier).stop(),
            child: Text(studyText(context, 'أوقف التلاوة', 'Stop recitation')),
          ),
          const SizedBox(height: 12),
          Text(
            studyText(
              context,
              'النصان من مصحفَي الروايتين. قارن الرسم وعلامات الضبط كما تظهر في كل مصحف.',
              'Compare the spelling and marks as printed in the two mushafs.',
            ),
          ),
        ],
      ),
    ),
  );

  String _writtenForm(String word) => word.replaceAll(RegExp('[ـۖ-ۜ]'), '');

  Widget _readingText(
    String name,
    List<String> words,
    String font,
    Set<int> changed,
  ) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(name, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          Text.rich(
            TextSpan(
              children: [
                for (var i = 0; i < words.length; i++) ...[
                  if (i != 0) const TextSpan(text: ' '),
                  TextSpan(
                    text: words[i],
                    style: changed.contains(i)
                        ? TextStyle(
                            backgroundColor: Theme.of(context)
                                .colorScheme
                                .primary
                                .withValues(alpha: .17),
                          )
                        : null,
                  ),
                ],
              ],
            ),
            textDirection: TextDirection.rtl,
            style: TextStyle(fontFamily: font, fontSize: 27, height: 1.9),
          ),
        ],
      ),
    ),
  );
}

/// The one riwaya verse that is exactly Hafs [surah]:[ayah], from the
/// installed pack of [edition]; null when the pack is not on the device or
/// the verse is split, merged or not counted there (no reliable match).
Future<(RiwayaVerse, RiwayaData, Directory)?> exactRiwayaVerse(
  Directory packsDir,
  MushafEdition edition,
  int surah,
  int ayah,
) async {
  final installer = PagePackInstaller(
    root: packsDir,
    spec: PagePackSpec.of(edition),
  );
  if (!installer.isInstalled) return null;
  final data = await RiwayaData.load(installer.dir);
  final matches = data.verses.where(
    (verse) =>
        verse.surah == surah && verse.hafsFrom == ayah && verse.hafsTo == ayah,
  );
  if (matches.length != 1) return null;
  return (matches.single, data, installer.dir);
}
