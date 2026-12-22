import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/user_database.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/app_toast.dart';
import '../../../core/ui/look_kit.dart';
import '../../../core/ui/responsive.dart';
import '../../tasmee/data/mistake_audio_player.dart';
import '../../tasmee/domain/recitation_engine.dart';
import '../data/tilawa_analytics_repository.dart';
import '../domain/hifz_analytics_calculator.dart';

/// Phase 5: Tarteel-style Hifz & Progress Hub.
///
/// Displays:
/// 1. Streaks, 7-day activity calendar, daily goals & local milestone badges
/// 2. Filterable Mistake History & Weak Spots with timestamped audio playback
/// 3. Completion % & error-type breakdown analytics
/// 4. "Add External Session" logger for off-app revision
class HifzProgressHubScreen extends ConsumerStatefulWidget {
  const HifzProgressHubScreen({
    super.key,
    this.onPracticeWeakVerse,
    this.onListenToQari,
  });

  final void Function(int surah, int ayah)? onPracticeWeakVerse;
  final void Function(int surah, int ayah)? onListenToQari;

  @override
  ConsumerState<HifzProgressHubScreen> createState() =>
      _HifzProgressHubScreenState();
}

class _HifzProgressHubScreenState extends ConsumerState<HifzProgressHubScreen> {
  final _audioPlayer = MistakeAudioPlayer();
  String? _categoryFilter; // null = all, 'memorization', 'pronunciation'
  int _refreshTick = 0;

  @override
  void dispose() {
    unawaited(_audioPlayer.dispose());
    super.dispose();
  }

  void _reload() => setState(() => _refreshTick++);

  Future<void> _showAddExternalSessionSheet() async {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final durationCtrl = TextEditingController(text: '15');
    final surahCtrl = TextEditingController(text: '1');
    final fromAyahCtrl = TextEditingController(text: '1');
    final toAyahCtrl = TextEditingController(text: '7');
    final notesCtrl = TextEditingController();

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isAr ? 'إضافة جلسة خارجية' : 'Add External Session',
              style: Theme.of(ctx).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: durationCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: isAr ? 'المدة (دقائق)' : 'Duration (min)',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: surahCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: isAr ? 'رقم السورة' : 'Surah #',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: fromAyahCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: isAr ? 'من آية' : 'From Ayah',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: toAyahCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: isAr ? 'إلى آية' : 'To Ayah',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: notesCtrl,
              decoration: InputDecoration(
                labelText: isAr ? 'ملاحظات (اختياري)' : 'Notes (optional)',
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () async {
                final dur = int.tryParse(durationCtrl.text) ?? 15;
                final surah = (int.tryParse(surahCtrl.text) ?? 1).clamp(1, 114);
                final fromA = (int.tryParse(fromAyahCtrl.text) ?? 1).clamp(
                  1,
                  286,
                );
                final toA = (int.tryParse(toAyahCtrl.text) ?? fromA).clamp(
                  fromA,
                  286,
                );
                await ref
                    .read(tilawaAnalyticsRepositoryProvider)
                    .logExternalSession(
                      date: DateTime.now(),
                      durationMinutes: dur,
                      surahStart: surah,
                      ayahStart: fromA,
                      surahEnd: surah,
                      ayahEnd: toA,
                      versesRecited: (toA - fromA) + 1,
                      notes: notesCtrl.text.trim().isEmpty
                          ? null
                          : notesCtrl.text.trim(),
                    );
                if (ctx.mounted) Navigator.pop(ctx, true);
              },
              child: Text(isAr ? 'حفظ الجلسة' : 'Save Session'),
            ),
          ],
        ),
      ),
    );
    durationCtrl.dispose();
    surahCtrl.dispose();
    fromAyahCtrl.dispose();
    toAyahCtrl.dispose();
    notesCtrl.dispose();
    if (saved == true) _reload();
  }

  Future<void> _playWeakSpot(WeakSpotSummary spot) async {
    final sid = spot.latestSessionId;
    final offset = spot.latestAudioOffsetMs;
    if (sid == null || offset == null) return;
    final session = await ref
        .read(tilawaAnalyticsRepositoryProvider)
        .getSession(sid);
    final path = session?.audioFilePath;
    if (path == null || path.isEmpty) {
      if (!mounted) return;
      final isAr = Localizations.localeOf(context).languageCode == 'ar';
      ScaffoldMessenger.of(context).showSnackBar(
        appToast(
          content: Text(
            isAr
                ? 'التسجيل الصوتي لهذه الجلسة غير متوفر.'
                : 'Audio recording is unavailable for this session.',
          ),
        ),
      );
      return;
    }
    try {
      await _audioPlayer.playMistake(wavPath: path, elapsedAudioMs: offset);
    } catch (_) {
      if (!mounted) return;
      final isAr = Localizations.localeOf(context).languageCode == 'ar';
      ScaffoldMessenger.of(context).showSnackBar(
        appToast(
          content: Text(
            isAr
                ? 'تعذّر تشغيل مقطع التلاوة.'
                : 'Could not play recitation clip.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens.colors;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final repo = ref.watch(tilawaAnalyticsRepositoryProvider);

    return LookScaffold(
      maxWidth: ContentWidth.text,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            LookTopBar(
              title: isAr ? 'مركز الحفظ والتقدم' : 'Hifz & Progress Hub',
              actions: [
                IconButton(
                  tooltip: isAr ? 'إضافة جلسة خارجية' : 'Add External Session',
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: _showAddExternalSessionSheet,
                ),
              ],
            ),
            Expanded(
              child: FutureBuilder<_HubSnapshot>(
                key: ValueKey('$_refreshTick-$_categoryFilter'),
                future: _load(repo),
                builder: (context, snap) {
                  if (snap.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          isAr
                              ? 'تعذّر تحميل بيانات التقدم.'
                              : 'Could not load progress analytics.',
                          style: TextStyle(color: t.muted),
                        ),
                      ),
                    );
                  }
                  if (!snap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final data = snap.data!;
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                    children: [
                      _StreakCard(streaks: data.streaks, isAr: isAr, t: t),
                      const SizedBox(height: 12),
                      _BadgesCard(badges: data.badges, isAr: isAr, t: t),
                      const SizedBox(height: 12),
                      _ErrorBreakdownCard(
                        breakdown: data.breakdown,
                        isAr: isAr,
                        t: t,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Text(
                            isAr
                                ? 'مواضع الضعف والأخطاء'
                                : 'Weak Spots & Mistakes',
                            style: TextStyle(
                              color: t.goldText,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          ChoiceChip(
                            label: Text(isAr ? 'الكل' : 'All'),
                            selected: _categoryFilter == null,
                            onSelected: (_) =>
                                setState(() => _categoryFilter = null),
                          ),
                          const SizedBox(width: 6),
                          ChoiceChip(
                            label: Text(isAr ? 'حفظ' : 'Hifz'),
                            selected: _categoryFilter == 'memorization',
                            onSelected: (_) => setState(
                              () => _categoryFilter = 'memorization',
                            ),
                          ),
                          const SizedBox(width: 6),
                          ChoiceChip(
                            label: Text(isAr ? 'تجويد' : 'Tajweed'),
                            selected: _categoryFilter == 'pronunciation',
                            onSelected: (_) => setState(
                              () => _categoryFilter = 'pronunciation',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (data.weakSpots.isEmpty)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              isAr
                                  ? 'لا توجد أخطاء مسجلة بعد.'
                                  : 'No recorded mistakes yet.',
                              style: TextStyle(color: t.muted),
                            ),
                          ),
                        )
                      else
                        for (final spot in data.weakSpots)
                          Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              title: Text(
                                '${spot.wordText.isEmpty ? "${spot.surah}:${spot.ayah}" : spot.wordText}  (${spot.surah}:${spot.ayah})',
                              ),
                              subtitle: Text(
                                '${TajweedRuleCatalog.describe(spot.errorType).titleFor(isAr ? "ar" : "en")} · ×${spot.count}',
                                style: TextStyle(color: t.muted),
                              ),
                              trailing: Wrap(
                                spacing: 4,
                                children: [
                                  if (spot.latestSessionId != null)
                                    IconButton(
                                      tooltip: isAr
                                          ? 'استمع لتلاوتي'
                                          : 'Play my clip',
                                      icon: const Icon(Icons.play_arrow),
                                      onPressed: () =>
                                          unawaited(_playWeakSpot(spot)),
                                    ),
                                  if (widget.onListenToQari != null)
                                    IconButton(
                                      tooltip: isAr
                                          ? 'استمع للقارئ'
                                          : 'Listen to Qari',
                                      icon: const Icon(
                                        Icons.record_voice_over_outlined,
                                      ),
                                      onPressed: () => widget.onListenToQari!(
                                        spot.surah,
                                        spot.ayah,
                                      ),
                                    ),
                                  if (widget.onPracticeWeakVerse != null)
                                    IconButton(
                                      tooltip: isAr
                                          ? 'تدرّب على الآية'
                                          : 'Practice verse',
                                      icon: const Icon(Icons.mic_none),
                                      onPressed: () =>
                                          widget.onPracticeWeakVerse!(
                                            spot.surah,
                                            spot.ayah,
                                          ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<_HubSnapshot> _load(TilawaAnalyticsRepository repo) async {
    final streaks = await repo.computeStreaks();
    final badges = await repo.listBadges();
    final breakdown = await repo.errorBreakdown();
    final weakSpots = await repo.weakSpots(category: _categoryFilter);
    return _HubSnapshot(
      streaks: streaks,
      badges: badges,
      breakdown: breakdown,
      weakSpots: weakSpots,
    );
  }
}

class _HubSnapshot {
  const _HubSnapshot({
    required this.streaks,
    required this.badges,
    required this.breakdown,
    required this.weakSpots,
  });

  final StreakSummary streaks;
  final List<UserBadgeRow> badges;
  final Map<String, int> breakdown;
  final List<WeakSpotSummary> weakSpots;
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({
    required this.streaks,
    required this.isAr,
    required this.t,
  });

  final StreakSummary streaks;
  final bool isAr;
  final dynamic t;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    Text(
                      '${streaks.currentStreak}',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    Text(
                      isAr ? 'السلسلة الحالية' : 'Current Streak',
                      style: TextStyle(color: t.muted, fontSize: 12),
                    ),
                  ],
                ),
                Column(
                  children: [
                    Text(
                      '${streaks.longestStreak}',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    Text(
                      isAr ? 'أطول سلسلة' : 'Longest Streak',
                      style: TextStyle(color: t.muted, fontSize: 12),
                    ),
                  ],
                ),
                Column(
                  children: [
                    Text(
                      '${streaks.totalActiveDays}',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    Text(
                      isAr ? 'إجمالي الأيام' : 'Active Days',
                      style: TextStyle(color: t.muted, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (final active in streaks.activeDaysLast7)
                  Icon(
                    active ? Icons.check_circle : Icons.radio_button_unchecked,
                    color: active ? Colors.green.shade700 : t.muted,
                    size: 22,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BadgesCard extends StatelessWidget {
  const _BadgesCard({
    required this.badges,
    required this.isAr,
    required this.t,
  });

  final List<UserBadgeRow> badges;
  final bool isAr;
  final dynamic t;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isAr ? 'الإنجازات والأوسمة' : 'Milestones & Badges',
              style: TextStyle(color: t.goldText, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            if (badges.isEmpty)
              Text(
                isAr
                    ? 'واصل التلاوة لفتح أوسمة السلسلة والإتقان.'
                    : 'Keep reciting to unlock streak and mastery badges.',
                style: TextStyle(color: t.muted),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final b in badges)
                    Chip(
                      avatar: Icon(
                        Icons.emoji_events_outlined,
                        color: t.goldText,
                        size: 18,
                      ),
                      label: Text(_badgeTitle(b.badgeKey, isAr)),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBreakdownCard extends StatelessWidget {
  const _ErrorBreakdownCard({
    required this.breakdown,
    required this.isAr,
    required this.t,
  });

  final Map<String, int> breakdown;
  final bool isAr;
  final dynamic t;

  @override
  Widget build(BuildContext context) {
    if (breakdown.isEmpty) return const SizedBox.shrink();
    final total = breakdown.values.fold<int>(0, (a, b) => a + b);
    final entries = breakdown.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isAr ? 'توزيع أنواع الأخطاء' : 'Error Type Breakdown',
              style: TextStyle(color: t.goldText, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            for (final e in entries) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      TajweedRuleCatalog.describe(e.key)
                          .titleFor(isAr ? 'ar' : 'en'),
                    ),
                  ),
                  Text('${e.value}'),
                ],
              ),
              const SizedBox(height: 4),
              LinearProgressIndicator(value: total > 0 ? e.value / total : 0),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}

String _badgeTitle(String key, bool isAr) => switch (key) {
  'streak_3' => isAr ? 'سلسلة ٣ أيام' : '3-Day Streak',
  'streak_7' => isAr ? 'سلسلة ٧ أيام' : '7-Day Streak',
  'streak_30' => isAr ? 'سلسلة ٣٠ يوماً' : '30-Day Streak',
  'streak_100' => isAr ? 'سلسلة ١٠٠ يوم' : '100-Day Streak',
  'first_session' => isAr ? 'أول جلسة تسميع' : 'First Recitation',
  'verses_100' => isAr ? '١٠٠ آية' : '100 Verses',
  'verses_500' => isAr ? '٥٠٠ آية' : '500 Verses',
  'verses_1000' => isAr ? '١٠٠٠ آية' : '1,000 Verses',
  _ => key.replaceAll('_', ' '),
};
