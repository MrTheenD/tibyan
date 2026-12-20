import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/recitation_engine.dart';

/// Bottom sheet showing a bilingual (Arabic + English) explanation of a
/// detected Tajweed/pronunciation or memorization mistake, with optional
/// "Play My Recitation" and "Listen to Qari" actions.
class TajweedMistakeSheet extends StatelessWidget {
  const TajweedMistakeSheet({
    super.key,
    required this.mistake,
    required this.wordText,
    this.onPlayRecording,
    this.onListenToQari,
    this.onShareClip,
  });

  final RecitationMistake mistake;
  final String wordText;
  final VoidCallback? onPlayRecording;
  final VoidCallback? onListenToQari;
  final VoidCallback? onShareClip;

  static Future<void> show(
    BuildContext context, {
    required RecitationMistake mistake,
    required String wordText,
    VoidCallback? onPlayRecording,
    VoidCallback? onListenToQari,
    VoidCallback? onShareClip,
  }) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => TajweedMistakeSheet(
      mistake: mistake,
      wordText: wordText,
      onPlayRecording: onPlayRecording,
      onListenToQari: onListenToQari,
      onShareClip: onShareClip,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final t = context.tokens.colors;
    final lang = Localizations.localeOf(context).languageCode;
    final isAr = lang == 'ar';
    final rule = TajweedRuleCatalog.describe(mistake.errorClass);
    final isTajweed =
        mistake.category == RecitationErrorCategory.pronunciation;
    final accent = isTajweed ? Colors.orange.shade800 : Colors.red.shade700;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    rule.titleFor(lang),
                    style: TextStyle(
                      color: accent,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  '${mistake.location.surah}:${mistake.location.ayah}',
                  style: TextStyle(color: t.muted, fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              wordText,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'UthmanicHafs',
                fontSize: 28,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              rule.explanationFor(lang),
              style: TextStyle(color: t.ink, height: 1.6),
            ),
            if (mistake.due &&
                mistake.state == RecitationMistakeState.suspected) ...[
              const SizedBox(height: 6),
              Text(
                isAr
                    ? 'تنبيه مبكر: كلمة متجاوزة لم تُتلَ بعد.'
                    : 'Early alert: skipped word still owed.',
                style: TextStyle(color: accent, fontSize: 12),
              ),
            ],
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (onPlayRecording != null)
                  FilledButton.icon(
                    onPressed: onPlayRecording,
                    icon: const Icon(Icons.play_arrow),
                    label: Text(isAr ? 'استمع لتلاوتي' : 'Play my recitation'),
                  ),
                if (onListenToQari != null)
                  FilledButton.tonalIcon(
                    onPressed: onListenToQari,
                    icon: const Icon(Icons.record_voice_over_outlined),
                    label: Text(isAr ? 'استمع للقارئ' : 'Listen to Qari'),
                  ),
                if (onShareClip != null)
                  OutlinedButton.icon(
                    onPressed: onShareClip,
                    icon: const Icon(Icons.share_outlined),
                    label: Text(isAr ? 'مشاركة المقطع' : 'Share clip'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
