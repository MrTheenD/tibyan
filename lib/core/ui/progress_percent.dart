import 'package:flutter/material.dart';

import '../../features/mushaf/presentation/widgets/illuminated_frame.dart'
    show NumberFormatter;

/// A circular progress ring with the percentage inside it, for a download
/// button that turned into a spinner: [value] null (or 0) shows the plain
/// ring, a fraction 0–1 shows its percent («٤٢٪»).
class ProgressPercent extends StatelessWidget {
  const ProgressPercent({
    super.key,
    required this.value,
    this.size = 32,
    this.strokeWidth = 2.5,
    this.semanticLabel,
  });

  final double? value;
  final double size;
  final double strokeWidth;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final v = value?.clamp(0.0, 1.0);
    final shown = v != null && v > 0.02 ? v : null;
    final digits = NumberFormatter(Localizations.localeOf(context));
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: shown,
              strokeWidth: strokeWidth,
              semanticsLabel: semanticLabel,
            ),
          ),
          if (shown != null)
            Text(
              '${digits((shown * 100).round())}٪',
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                fontSize: size * 0.3,
                height: 1,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
        ],
      ),
    );
  }
}
