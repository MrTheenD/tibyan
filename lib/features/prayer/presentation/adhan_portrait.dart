import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/adhan_catalog.dart';
import '../data/adhan_downloads.dart';
import '../prayer_providers.dart';
import '../services/prayer_native.dart';
import 'salawat_reciter_tile.dart' show salawatReciterOf;

/// The photo of the sheikh sounding now, in a circle: the muezzin's while
/// his adhan plays, Sheikh al-Sha'rawi for the dua (bundled, public
/// domain), Sheikh al-Minshawi for the salawat. The name's first letter
/// while the photo loads or when offline.
class AdhanPortrait extends ConsumerWidget {
  const AdhanPortrait({
    super.key,
    required this.kind,
    this.adhanSlug,
    this.size = 126,
  });

  final AdhanPartKind kind;

  /// The muezzin of the adhan part (ignored for the dua and the salawat).
  final String? adhanSlug;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final adhan = ref.watch(adhanDownloadsProvider);
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final Widget inner;
    if (kind == AdhanPartKind.dua) {
      inner = Image.asset(
        shaarawyPhotoAsset,
        key: const ValueKey('adhan-photo-dua'),
        fit: BoxFit.cover,
        width: size,
        height: size,
        errorBuilder: (_, _, _) => _letter('ش'),
      );
    } else {
      // The salawat: the reciter the reader chose (Minshawi by default).
      final m = kind == AdhanPartKind.salawat
          ? salawatReciterOf(
              ref.watch(prayerSettingsProvider.select((s) => s.salawatReciter)),
            )
          : muezzinOf(adhanSlug ?? 'refaat');
      final slug = m.slug;
      final letter = _letter(m.name(arabic).characters.first);
      final bundled = muezzinPhotoAsset(slug);
      Widget fallback({Key? key}) => bundled == null
          ? letter
          : Image.asset(
              bundled,
              key: key,
              fit: BoxFit.cover,
              width: size,
              height: size,
              cacheWidth: (size * 3).round(),
              errorBuilder: (_, _, _) => letter,
            );
      inner = ValueListenableBuilder<int>(
        valueListenable: adhan.changes,
        builder: (context, _, _) => FutureBuilder<File?>(
          future: adhan.photoOf(slug),
          builder: (context, snap) => snap.data == null
              ? fallback(key: ValueKey('adhan-photo-$slug'))
              : Image.file(
                  snap.data!,
                  key: ValueKey('adhan-photo-$slug'),
                  fit: BoxFit.cover,
                  width: size,
                  height: size,
                  cacheWidth: (size * 3).round(),
                  errorBuilder: (_, _, _) => fallback(),
                ),
        ),
      );
    }
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withValues(alpha: .55),
            width: 3,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .28),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipOval(
          child: ColoredBox(
            color: Colors.white.withValues(alpha: .14),
            child: inner,
          ),
        ),
      ),
    );
  }

  Widget _letter(String letter) => Center(
    child: Text(
      letter,
      style: TextStyle(
        color: Colors.white,
        fontSize: size * .4,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
