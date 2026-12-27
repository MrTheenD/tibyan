import 'package:flutter/material.dart';

import '../../../core/ui/app_toast.dart';

import '../../../core/ui/look_kit.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/user_database.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../mushaf/mushaf_providers.dart';
import '../../mushaf/presentation/mushaf_screen.dart' show surahName;
import '../../mushaf/presentation/navigation.dart';
import '../../mushaf/presentation/widgets/illuminated_frame.dart'
    show NumberFormatter;
import '../domain/day.dart';
import '../khatma_providers.dart';
import 'khatma_screen.dart' show formatDay;
import '../../../core/ui/responsive.dart';

final _journalProvider = StreamProvider.family<List<ReflectionRow>, String>(
  (ref, query) =>
      ref.watch(activityRepositoryProvider).watchReflections(query: query),
);

final _notesOnVerseProvider =
    StreamProvider.family<List<ReflectionRow>, (int, int)>(
      (ref, v) =>
          ref.watch(activityRepositoryProvider).watchReflectionsOn(v.$1, v.$2),
    );

/// "Surah al-Baqarah · verse 255", in the interface language.
String verseLabel(BuildContext context, WidgetRef ref, int surah, int ayah) {
  final l = AppLocalizations.of(context);
  final surahs = ref.watch(surahsProvider).value;
  final digits = NumberFormatter(Localizations.localeOf(context));
  return l.journalVerseRef(
    surahs == null ? '$surah' : surahName(context, surahs[surah - 1]),
    digits(ayah),
  );
}

/// A note's verses: one verse as [verseLabel]; several in one surah as
/// «سورة الفاتحة | الآيات ٢–٣».
String noteVersesLabel(
  BuildContext context,
  WidgetRef ref,
  int surah,
  int ayah,
  List<(int, int)> more,
) {
  final same = [
    for (final (s, a) in more)
      if (s == surah) a,
  ];
  if (same.isEmpty || same.length != more.length) {
    return verseLabel(context, ref, surah, ayah);
  }
  final l = AppLocalizations.of(context);
  final surahs = ref.watch(surahsProvider).value;
  final digits = NumberFormatter(Localizations.localeOf(context));
  final all = [ayah, ...same]..sort();
  return l.journalVersesRef(
    surahs == null ? '$surah' : surahName(context, surahs[surah - 1]),
    digits(all.first),
    digits(all.last),
  );
}

/// The reader's notes on verses: newest first, searchable; each opens
/// its verse.
class JournalScreen extends ConsumerStatefulWidget {
  const JournalScreen({super.key, this.surah});

  /// Only the notes on this surah (a suggestion's link); null: all.
  final int? surah;

  @override
  ConsumerState<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends ConsumerState<JournalScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final only = widget.surah;
    final notes = ref
        .watch(_journalProvider(_query))
        .value
        ?.where((n) => only == null || n.surah == only)
        .toList();
    return LookScaffold(
      maxWidth: ContentWidth.text,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            LookTopBar(title: l.journalTitle),
            Expanded(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: TextField(
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search),
                        hintText: l.journalSearch,
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                      onChanged: (v) => setState(() => _query = v),
                    ),
                  ),
                  Expanded(
                    child: notes == null
                        ? const Center(child: CircularProgressIndicator())
                        : notes.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(32),
                            child: Column(
                              children: [
                                Text(
                                  _query.trim().isEmpty
                                      ? l.journalEmpty
                                      : l.journalNoMatch,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: t.muted, height: 1.7),
                                ),
                                if (_query.trim().isEmpty) ...[
                                  const SizedBox(height: 16),
                                  // A note on the verse last read.
                                  FilledButton.icon(
                                    onPressed: () async {
                                      final at = await ref.read(
                                        readingPositionProvider.future,
                                      );
                                      if (!context.mounted) return;
                                      await showReflectionSheet(
                                        context,
                                        surah: at?.surah ?? 1,
                                        ayah: at?.ayah ?? 1,
                                      );
                                    },
                                    icon: const Icon(Icons.edit_note),
                                    label: Text(l.journalAddNote),
                                  ),
                                ],
                              ],
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: notes.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, i) =>
                                _NoteCard(note: notes[i]),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoteCard extends ConsumerWidget {
  const _NoteCard({required this.note});

  final ReflectionRow note;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    return Card(
      child: InkWell(
        onTap: () => openVerse(
          context,
          ref,
          surah: note.surah,
          ayah: note.ayah,
          glow: true,
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 4, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      verseLabel(context, ref, note.surah, note.ayah),
                      style: TextStyle(
                        color: t.goldText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(note.body, style: const TextStyle(height: 1.6)),
                    const SizedBox(height: 4),
                    Text(
                      formatDay(context, Day.of(note.createdAt)),
                      style: TextStyle(color: t.muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (v) async {
                  final repo = ref.read(activityRepositoryProvider);
                  if (v == 'edit') {
                    final text = await _editText(context, note.body);
                    if (text != null && text.isNotEmpty) {
                      await repo.editReflection(note.uuid, text);
                    }
                  } else if (v == 'delete') {
                    await repo.deleteReflection(note.uuid);
                  } else if (context.mounted) {
                    await openVerse(
                      context,
                      ref,
                      surah: note.surah,
                      ayah: note.ayah,
                      glow: true,
                    );
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'open', child: Text(l.journalOpenVerse)),
                  PopupMenuItem(value: 'edit', child: Text(l.journalEdit)),
                  PopupMenuItem(value: 'delete', child: Text(l.delete)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<String?> _editText(BuildContext context, String initial) {
  final l = AppLocalizations.of(context);
  final c = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (_) => LookTheme(
      child: Builder(
        builder: (d) => AlertDialog(
          title: Text(l.journalEdit),
          content: TextField(
            controller: c,
            autofocus: true,
            minLines: 3,
            maxLines: 8,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(d).pop(),
              child: Text(l.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(d).pop(c.text.trim()),
              child: Text(l.save),
            ),
          ],
        ),
      ),
    ),
  ).whenComplete(c.dispose);
}

/// Writes a note on a verse, from the verse services; the earlier notes
/// on the verse are listed under it.
Future<void> showReflectionSheet(
  BuildContext context, {
  required int surah,
  required int ayah,
  List<(int, int)> additionalVerses = const [],
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => LookTheme(
    child: Builder(
      builder: (_) => _ReflectionSheet(
        surah: surah,
        ayah: ayah,
        additionalVerses: additionalVerses,
      ),
    ),
  ),
);

/// One tap on a shaded verse: its reflection notes, each with an «×» that
/// deletes the note (after a confirm) and with it the verse's shading.
/// [onVerseMenu] (a long press): a button that opens the verse's menu.
Future<void> showReflectionNotes(
  BuildContext context, {
  required int surah,
  required int ayah,
  VoidCallback? onVerseMenu,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => LookTheme(
    child: _ReflectionNotes(surah: surah, ayah: ayah, onVerseMenu: onVerseMenu),
  ),
);

/// The page's «×» on a shaded verse: asks, then deletes every note on the
/// verse (their shading goes with them).
Future<void> removeReflectionsOn(
  BuildContext context,
  WidgetRef ref, {
  required int surah,
  required int ayah,
}) async {
  final l = AppLocalizations.of(context);
  // Before the wait: the caller may be gone when the dialog closes.
  final repo = ref.read(activityRepositoryProvider);
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      key: const ValueKey('reflection-remove-confirm'),
      title: Text(l.reflectionRemoveTitle),
      content: Text(l.reflectionRemoveBody),
      actions: [
        TextButton(
          autofocus: true,
          onPressed: () => Navigator.pop(context, false),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l.deleteDownloadOk),
        ),
      ],
    ),
  );
  if (ok != true) return;
  final notes = await repo.watchReflectionsOn(surah, ayah).first;
  for (final n in notes) {
    await repo.deleteReflection(n.uuid);
  }
}

class _ReflectionNotes extends ConsumerWidget {
  const _ReflectionNotes({
    required this.surah,
    required this.ayah,
    this.onVerseMenu,
  });

  final int surah;
  final int ayah;
  final VoidCallback? onVerseMenu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final notes = ref.watch(_notesOnVerseProvider((surah, ayah))).value;
    if (notes != null && notes.isEmpty) {
      // The last one was deleted: nothing left to show.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) Navigator.of(context).maybePop();
      });
    }
    return Padding(
      key: const ValueKey('reflection-notes'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.journalEarlier,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          Text(
            verseLabel(context, ref, surah, ayah),
            style: TextStyle(color: t.muted, fontSize: 13),
          ),
          const SizedBox(height: 8),
          for (final n in notes ?? const <ReflectionRow>[])
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(n.body),
              subtitle: Text(formatDay(context, Day.of(n.createdAt))),
              trailing: IconButton(
                key: ValueKey('reflection-remove-${n.uuid}'),
                tooltip: l.reflectionRemove,
                icon: const Icon(Icons.close),
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text(l.reflectionRemoveTitle),
                      content: Text(l.reflectionRemoveBody),
                      actions: [
                        TextButton(
                          autofocus: true,
                          onPressed: () => Navigator.pop(context, false),
                          child: Text(l.cancel),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: Text(l.deleteDownloadOk),
                        ),
                      ],
                    ),
                  );
                  if (ok != true) return;
                  await ref
                      .read(activityRepositoryProvider)
                      .deleteReflection(n.uuid);
                },
              ),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              showReflectionSheet(context, surah: surah, ayah: ayah);
            },
            icon: const Icon(Icons.edit_note),
            label: Text(l.journalAdd),
          ),
          if (onVerseMenu != null) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              key: const ValueKey('reflection-verse-menu'),
              onPressed: () {
                Navigator.of(context).pop();
                onVerseMenu!();
              },
              icon: const Icon(Icons.more_horiz),
              label: Text(l.reflectionVerseMenu),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReflectionSheet extends ConsumerStatefulWidget {
  const _ReflectionSheet({
    required this.surah,
    required this.ayah,
    required this.additionalVerses,
  });

  final int surah;
  final int ayah;
  final List<(int, int)> additionalVerses;

  @override
  ConsumerState<_ReflectionSheet> createState() => _ReflectionSheetState();
}

class _ReflectionSheetState extends ConsumerState<_ReflectionSheet> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final earlier =
        ref.watch(_notesOnVerseProvider((widget.surah, widget.ayah))).value ??
        const [];
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.journalAdd,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          Text(
            noteVersesLabel(
              context,
              ref,
              widget.surah,
              widget.ayah,
              widget.additionalVerses,
            ),
            key: const ValueKey('reflection-sheet-verses'),
            style: TextStyle(color: t.muted, fontSize: 13),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _text,
            autofocus: true,
            minLines: 3,
            maxLines: 8,
            decoration: InputDecoration(
              hintText: l.journalHint,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          FilledButton(
            onPressed: () async {
              final text = _text.text.trim();
              if (text.isEmpty) return;
              await ref
                  .read(activityRepositoryProvider)
                  .addReflection(
                    surah: widget.surah,
                    ayah: widget.ayah,
                    text: text,
                    additionalVerses: widget.additionalVerses,
                  );
              if (!context.mounted) return;
              Navigator.of(context).pop();
              ScaffoldMessenger.maybeOf(context)
                  ?.showSnackBar(appToast(content: Text(l.journalSaved)));
            },
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            child: Text(l.save),
          ),
          if (earlier.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              l.journalEarlier,
              style: TextStyle(color: t.goldText, fontWeight: FontWeight.w600),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 200),
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final n in earlier)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(n.body),
                      subtitle: Text(formatDay(context, Day.of(n.createdAt))),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
