import 'package:flutter/material.dart';

import '../../features/mushaf/presentation/widgets/illuminated_frame.dart'
    show NumberFormatter;
import '../../l10n/app_localizations.dart';
import 'meta_separator.dart';

/// [bytes] as the app writes a size («١٢٫٥ ميجا»).
String downloadSizeLabel(BuildContext context, int bytes) {
  final l = AppLocalizations.of(context);
  final digits = NumberFormatter(Localizations.localeOf(context));
  return l.storageSize(
    digits.decimal((bytes / 1e6).toStringAsFixed(bytes < 1e7 ? 1 : 0)),
  );
}

/// The app's one «delete this download?» dialog, for every downloaded
/// content (tafsir and book packs, mushaf editions, recitations, the
/// adhan, the tasmee model…). Cancel is the default; true only when the
/// reader chose «حذف».
Future<bool> confirmDeleteDownload(
  BuildContext context, {
  required String name,
  int? bytes,
}) async {
  final l = AppLocalizations.of(context);
  final body = [
    if (bytes != null && bytes > 0)
      l.deleteDownloadSize(downloadSizeLabel(context, bytes)),
    l.deleteDownloadBody,
  ].join('\n');
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) {
      final scheme = Theme.of(context).colorScheme;
      return AlertDialog(
        key: const ValueKey('confirm-delete-download'),
        title: MetaText(l.deleteDownloadTitle(name)),
        content: Text(body),
        actions: [
          TextButton(
            autofocus: true,
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.deleteDownloadOk),
          ),
        ],
      );
    },
  );
  return ok ?? false;
}

/// The one delete button of an installed download (the downloads center
/// and the libraries): asks with [confirmDeleteDownload], then runs
/// [onDelete]. [blocked], when set, is shown instead (the edition being
/// read, for one).
class DeleteDownloadButton extends StatelessWidget {
  const DeleteDownloadButton({
    super.key,
    required this.name,
    required this.bytes,
    required this.onDelete,
    this.blocked,
  });

  final String name;
  final int? bytes;
  final Future<void> Function() onDelete;
  final Future<void> Function(BuildContext context)? blocked;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return IconButton(
      tooltip: l.deleteDownloadButton(name),
      icon: const Icon(Icons.delete_outline),
      onPressed: () async {
        final b = blocked;
        if (b != null) return b(context);
        if (await confirmDeleteDownload(context, name: name, bytes: bytes)) {
          await onDelete();
        }
      },
    );
  }
}
