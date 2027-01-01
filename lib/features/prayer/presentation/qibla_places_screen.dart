import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/ui/look_kit.dart';
import '../../../core/ui/responsive.dart';
import '../../../l10n/app_localizations.dart';
import '../../mushaf/presentation/widgets/illuminated_frame.dart'
    show NumberFormatter;
import '../../sync/sync_controller.dart';
import '../data/qibla_photo_sync.dart';
import '../data/qibla_places_repository.dart';
import '../domain/qibla.dart';
import '../domain/qibla_places.dart';
import 'qibla_places_widgets.dart';
import '../../../core/ui/meta_separator.dart';

/// Whether this device takes a room's qibla photo: a phone (camera and
/// compass). The Mac shows and shares photos taken on the phone.
final qiblaCanCaptureProvider = Provider<bool>(
  (ref) => !kIsWeb && (Platform.isAndroid || Platform.isIOS),
);

/// Sends a room's photo with its caption (the system's share sheet).
typedef QiblaShare = Future<void> Function(File photo, String caption);

final qiblaShareProvider = Provider<QiblaShare>(
  (ref) =>
      (photo, caption) => SharePlus.instance.share(
        ShareParams(
          files: [XFile(photo.path, mimeType: 'image/jpeg')],
          text: caption,
        ),
      ),
);

/// The rooms' photos from the reader's cloud, while sync is on here.
final qiblaPhotoSyncProvider = Provider<QiblaPhotoSync?>((ref) {
  final store = ref.watch(cloudStoreProvider);
  final on = ref.watch(cloudSyncProvider.select((s) => s.enabled));
  if (store == null || !on) return null;
  return QiblaPhotoSync(store, ref.watch(qiblaPlacesRepositoryProvider));
});

/// «أماكني»: the saved places with their rooms. Opened only from the
/// qibla screen.
class QiblaPlacesScreen extends ConsumerWidget {
  const QiblaPlacesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final places = ref.watch(qiblaPlacesProvider);
    return LookScaffold(
      maxWidth: ContentWidth.text,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            LookTopBar(title: l.qiblaPlacesTitle),
            Expanded(
              child: switch (places) {
                AsyncData(value: final list) when list.isEmpty => Padding(
                  key: const ValueKey('qibla-places-none'),
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    l.qiblaPlacesNone,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: t.muted, height: 1.6),
                  ),
                ),
                AsyncData(value: final list) => ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    for (final p in list) ...[
                      _PlaceCard(place: p),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
                _ => const Center(child: CircularProgressIndicator()),
              },
            ),
          ],
        ),
      ),
    );
  }
}

enum _Action { rename, kind, delete }

class _PlaceCard extends ConsumerWidget {
  const _PlaceCard({required this.place});

  final QiblaPlace place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final digits = NumberFormatter(Locale(l.localeName));
    final repo = ref.read(qiblaPlacesRepositoryProvider);
    Future<void> act(_Action a) async {
      switch (a) {
        case _Action.rename:
          final name = await askQiblaText(
            context,
            title: l.qiblaRename,
            label: l.qiblaPlaceName,
            initial: place.row.name,
          );
          if (name != null && name.isNotEmpty) {
            await repo.editPlace(place.uuid, name: name);
          }
        case _Action.kind:
          final kind = await askQiblaKind(
            context,
            title: l.qiblaChangeKind,
            values: QiblaPlaceKind.values,
            label: (k) => placeKindLabel(l, k),
            icon: placeKindIcon,
            selected: place.kind,
          );
          if (kind != null) await repo.editPlace(place.uuid, kind: kind);
        case _Action.delete:
          if (await confirmQiblaDelete(context, place.row.name)) {
            await repo.deletePlace(place.uuid);
          }
      }
    }

    return Card(
      key: ValueKey('qibla-place-${place.uuid}'),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            leading: Icon(placeKindIcon(place.kind), color: t.goldText),
            title: Text(
              place.row.name,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              l.qiblaRooms(place.spots.length, digits(place.spots.length)),
            ),
            trailing: _Menu(
              key: ValueKey('qibla-place-menu-${place.uuid}'),
              onSelected: act,
            ),
          ),
          for (final s in place.spots)
            ListTile(
              key: ValueKey('qibla-room-${s.uuid}'),
              contentPadding: const EdgeInsetsDirectional.fromSTEB(
                32,
                0,
                16,
                0,
              ),
              leading: Icon(roomKindIcon(roomKindOf(s))),
              title: Text(s.name),
              subtitle: s.mark.isEmpty ? null : Text(s.mark),
              trailing: s.photo.isEmpty
                  ? null
                  : Icon(Icons.photo_outlined, color: t.muted),
              onTap: () => openQiblaRoom(context, s.uuid),
            ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(8, 0, 8, 8),
              child: TextButton.icon(
                key: ValueKey('qibla-add-room-${place.uuid}'),
                onPressed: () => addQiblaRoom(context, ref, place),
                icon: const Icon(Icons.add),
                label: Text(l.qiblaAddRoom),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu({super.key, required this.onSelected});

  final ValueChanged<_Action> onSelected;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return PopupMenuButton<_Action>(
      onSelected: onSelected,
      itemBuilder: (_) => [
        PopupMenuItem(
          key: const ValueKey('qibla-menu-rename'),
          value: _Action.rename,
          child: Text(l.qiblaRename),
        ),
        PopupMenuItem(
          key: const ValueKey('qibla-menu-kind'),
          value: _Action.kind,
          child: Text(l.qiblaChangeKind),
        ),
        PopupMenuItem(
          key: const ValueKey('qibla-menu-delete'),
          value: _Action.delete,
          child: Text(l.qiblaDelete),
        ),
      ],
    );
  }
}

/// Opens a room's qibla (its photo, mark and bearing).
Future<void> openQiblaRoom(BuildContext context, String spot) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LookTheme(child: QiblaRoomScreen(spot: spot)),
      ),
    );

/// «أضف غرفة»: the room's kind, then its name (the kind's by default),
/// then the room itself to add a photo or a mark. [bearing] and
/// [accuracy] are the live compass's when saved from the qibla screen;
/// otherwise the bearing is the place's. Returns the room's id.
Future<String?> addQiblaRoom(
  BuildContext context,
  WidgetRef ref,
  QiblaPlace place, {
  double? bearing,
  double? accuracy,
}) async {
  final l = AppLocalizations.of(context);
  final kind = await askQiblaKind(
    context,
    title: l.qiblaAddRoom,
    values: QiblaRoomKind.values,
    label: (k) => roomKindLabel(l, k),
    icon: roomKindIcon,
  );
  if (kind == null || !context.mounted) return null;
  final name = await askQiblaText(
    context,
    title: l.qiblaAddRoom,
    label: l.qiblaRoomName,
    initial: roomKindLabel(l, kind),
  );
  if (name == null || name.isEmpty || !context.mounted) return null;
  final lat = place.row.lat, lon = place.row.lon;
  final id = await ref
      .read(qiblaPlacesRepositoryProvider)
      .addSpot(
        place.uuid,
        kind,
        name,
        bearing:
            bearing ??
            (lat == null || lon == null ? null : qiblaBearing(lat, lon)),
        accuracy: accuracy,
      );
  if (context.mounted) await openQiblaRoom(context, id);
  return id;
}

/// A room's qibla: its photo (or why it is not here yet), its written
/// mark, the bearing and when it was saved; take or retake the photo
/// (phones), share it, rename, change the kind, delete.
class QiblaRoomScreen extends ConsumerWidget {
  const QiblaRoomScreen({super.key, required this.spot});

  final String spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final digits = NumberFormatter(Locale(l.localeName));
    final repo = ref.read(qiblaPlacesRepositoryProvider);
    final places = ref.watch(qiblaPlacesProvider).value ?? const [];
    final place = places.where((p) => p.spots.any((s) => s.uuid == spot));
    final s = place.isEmpty
        ? null
        : place.first.spots.firstWhere((s) => s.uuid == spot);
    if (s == null) {
      return const LookScaffold(body: SafeArea(child: LookTopBar()));
    }
    final owner = place.first;
    final file = s.photo.isEmpty ? null : repo.photoFile(s.photo);
    final hasPhoto = file != null && file.existsSync();

    Future<void> act(_Action a) async {
      switch (a) {
        case _Action.rename:
          final name = await askQiblaText(
            context,
            title: l.qiblaRename,
            label: l.qiblaRoomName,
            initial: s.name,
          );
          if (name != null && name.isNotEmpty) {
            await repo.editSpot(s.uuid, name: name);
          }
        case _Action.kind:
          final kind = await askQiblaKind(
            context,
            title: l.qiblaChangeKind,
            values: QiblaRoomKind.values,
            label: (k) => roomKindLabel(l, k),
            icon: roomKindIcon,
            selected: roomKindOf(s),
          );
          if (kind != null) await repo.editSpot(s.uuid, kind: kind);
        case _Action.delete:
          if (await confirmQiblaDelete(context, s.name)) {
            await repo.deleteSpot(s.uuid);
            if (context.mounted) Navigator.of(context).pop();
          }
      }
    }

    Future<void> editMark() async {
      final mark = await askQiblaText(
        context,
        title: l.qiblaMark,
        hint: l.qiblaMarkHint,
        initial: s.mark,
        maxLength: qiblaMarkMax,
      );
      if (mark != null) await repo.editSpot(s.uuid, mark: mark);
    }

    final info = <String>[
      if (s.bearing case final b?) l.qiblaBearingRow(digits(b.round())),
      if (s.accuracy case final a?) l.qiblaAccuracy(digits(a.round())),
      l.qiblaSavedAt(
        MaterialLocalizations.of(context).formatMediumDate(s.createdAt),
      ),
    ];

    return LookScaffold(
      key: const ValueKey('qibla-room-screen'),
      maxWidth: ContentWidth.text,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            LookTopBar(
              title: '${s.name} · ${owner.row.name}',
              actions: [_Menu(onSelected: act)],
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  if (hasPhoto)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.file(
                        file,
                        key: const ValueKey('qibla-room-photo'),
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    )
                  else if (s.photo.isNotEmpty)
                    QiblaPhotoMissing(spot: s.uuid, photo: s.photo),
                  const SizedBox(height: 12),
                  Card(
                    margin: EdgeInsets.zero,
                    child: ListTile(
                      key: const ValueKey('qibla-room-mark'),
                      leading: const Icon(Icons.edit_note),
                      title: Text(s.mark.isEmpty ? l.qiblaMark : s.mark),
                      subtitle: s.mark.isEmpty ? Text(l.qiblaMarkHint) : null,
                      onTap: editMark,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final line in info)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text(line, style: TextStyle(color: t.muted)),
                    ),
                  const SizedBox(height: 16),
                  if (ref.watch(qiblaCanCaptureProvider))
                    FilledButton.icon(
                      key: const ValueKey('qibla-room-capture'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: () =>
                          context.push(qiblaCaptureLocation(s.uuid)),
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: Text(
                        hasPhoto ? l.qiblaRetakePhoto : l.qiblaTakePhoto,
                      ),
                    ),
                  if (hasPhoto) ...[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      key: const ValueKey('qibla-room-share'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: () => ref.read(qiblaShareProvider)(
                        file,
                        plainMeta(l.qiblaShareCaption(s.name, owner.row.name)),
                      ),
                      icon: const Icon(Icons.share_outlined),
                      label: Text(l.qiblaShare),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A photo taken on another device that is not here yet: fetched from
/// the cloud once the room opens (the room then shows it), or a note.
class QiblaPhotoMissing extends ConsumerStatefulWidget {
  const QiblaPhotoMissing({super.key, required this.spot, required this.photo});

  final String spot;
  final String photo;

  @override
  ConsumerState<QiblaPhotoMissing> createState() => _QiblaPhotoMissingState();
}

class _QiblaPhotoMissingState extends ConsumerState<QiblaPhotoMissing> {
  bool _fetching = false;

  @override
  void initState() {
    super.initState();
    final sync = ref.read(qiblaPhotoSyncProvider);
    if (sync == null) return;
    _fetching = true;
    sync
        .fetch(widget.photo)
        .then((file) {
          if (!mounted) return;
          setState(() => _fetching = false);
          // The room looks again and finds the file.
          if (file != null) ref.invalidate(qiblaPlacesProvider);
        })
        .catchError((Object _) {
          if (mounted) setState(() => _fetching = false);
        });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    return Container(
      key: const ValueKey('qibla-photo-missing'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.border),
      ),
      child: Row(
        children: [
          if (_fetching)
            const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            Icon(Icons.cloud_download_outlined, color: t.muted),
          const SizedBox(width: 10),
          Expanded(child: Text(l.qiblaPhotoMissing)),
        ],
      ),
    );
  }
}

/// A short text: a name or a written mark. Null when cancelled; the text
/// trimmed otherwise.
Future<String?> askQiblaText(
  BuildContext context, {
  required String title,
  String? label,
  String? hint,
  String initial = '',
  int? maxLength,
}) => showDialog<String>(
  context: context,
  builder: (_) => _TextDialog(
    title: title,
    label: label,
    hint: hint,
    initial: initial,
    maxLength: maxLength,
  ),
);

class _TextDialog extends StatefulWidget {
  const _TextDialog({
    required this.title,
    required this.initial,
    this.label,
    this.hint,
    this.maxLength,
  });

  final String title;
  final String? label;
  final String? hint;
  final String initial;
  final int? maxLength;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final _c = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = MaterialLocalizations.of(context);
    void done() => Navigator.pop(context, _c.text.trim());
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        key: const ValueKey('qibla-text-field'),
        controller: _c,
        autofocus: true,
        maxLength: widget.maxLength,
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: widget.hint,
        ),
        onSubmitted: (_) => done(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(m.cancelButtonLabel),
        ),
        FilledButton(
          key: const ValueKey('qibla-text-save'),
          onPressed: done,
          child: Text(l.qiblaSave),
        ),
      ],
    );
  }
}

/// One of [values], each with its icon and label.
Future<T?> askQiblaKind<T extends Enum>(
  BuildContext context, {
  required String title,
  required List<T> values,
  required String Function(T) label,
  required IconData Function(T) icon,
  T? selected,
}) => showDialog<T>(
  context: context,
  builder: (context) => SimpleDialog(
    title: Text(title),
    children: [
      for (final v in values)
        ListTile(
          key: ValueKey('qibla-kind-${v.name}'),
          leading: Icon(icon(v)),
          title: Text(label(v)),
          selected: v == selected,
          onTap: () => Navigator.pop(context, v),
        ),
    ],
  ),
);

/// «حذف «…»؟»: true when the reader confirms.
Future<bool> confirmQiblaDelete(BuildContext context, String name) async {
  final l = AppLocalizations.of(context);
  final m = MaterialLocalizations.of(context);
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l.qiblaDeleteAsk(name)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(m.cancelButtonLabel),
        ),
        FilledButton(
          key: const ValueKey('qibla-delete-yes'),
          onPressed: () => Navigator.pop(context, true),
          child: Text(l.qiblaDelete),
        ),
      ],
    ),
  );
  return yes ?? false;
}
