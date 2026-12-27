import 'meta_separator.dart';

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/interface_style.dart';
import '../theme/ornaments.dart';
import 'look_kit.dart';

/// A section's emblem in the look's medallion: a filled tile (هندسي), an
/// eight-pointed star (مخطوطة) or a pointed arch (ليلي ذهبي). [size] is
/// the tile's side (the star and the arch keep its proportions).
class LookEmblem extends StatelessWidget {
  const LookEmblem(this.icon, {super.key, this.size = 46});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    final k = size / 46;
    return switch (look.style) {
      InterfaceStyle.makhtuta => SizedBox.square(
        dimension: 48 * k,
        child: CustomPaint(
          painter: StarPainter(look.frame, look.gold),
          child: Icon(icon, size: 22 * k, color: look.onFrame),
        ),
      ),
      InterfaceStyle.handasi => Container(
        width: 46 * k,
        height: 46 * k,
        decoration: BoxDecoration(
          color: look.control,
          borderRadius: BorderRadius.circular(13 * k),
          boxShadow: [
            BoxShadow(
              color: look.control.withValues(alpha: look.night ? .35 : .28),
              offset: const Offset(0, 3),
              blurRadius: 8,
            ),
          ],
        ),
        child: Icon(icon, size: 24 * k, color: look.onControl),
      ),
      InterfaceStyle.layli => SizedBox(
        width: 40 * k,
        height: 50 * k,
        child: CustomPaint(
          painter: ArchBorder(look.gold, spring: .5, inset: 2),
          child: Padding(
            padding: EdgeInsets.only(top: 12 * k),
            child: Icon(icon, size: 22 * k, color: look.goldText),
          ),
        ),
      ),
    };
  }
}

/// A raised card of the look: its surface over the look's soft shadow, its
/// edge, and the style's ornament fading from the corner. [inset] adds the
/// thin inner frame (مخطوطة and ليلي ذهبي); [band], the illuminated band
/// along مخطوطة's foot. The whole card is one button named [label].
class LookCard extends StatelessWidget {
  const LookCard({
    super.key,
    required this.label,
    required this.onTap,
    required this.child,
    this.hint,
    this.ornament = 96,
    this.inset = false,
    this.band = false,
    this.inkKey,
  });

  final String label;
  final String? hint;
  final VoidCallback onTap;
  final Widget child;

  /// The side of the ornament's square in the corner.
  final double ornament;
  final bool inset;
  final bool band;

  /// The key of the tappable area (tests find the card by it).
  final Key? inkKey;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    final shape = lookCardShape(context);
    final painter = switch (look.style) {
      InterfaceStyle.makhtuta => StarPainter(
        look.gold.withValues(alpha: .08),
        look.gold.withValues(alpha: .35),
      ),
      InterfaceStyle.handasi => GirihPainter(
        look.accent.withValues(alpha: look.night ? .22 : .16),
        cell: 26,
      ),
      InterfaceStyle.layli => StarPainter(
        Colors.transparent,
        look.gold.withValues(alpha: .35),
      ),
    };
    final shift = -ornament * .27;
    return Semantics(
      button: true,
      label: label,
      hint: hint,
      excludeSemantics: true,
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: shape.borderRadius,
          boxShadow: look.cardShadows,
        ),
        child: Material(
          color: look.surface,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: inkKey,
            onTap: onTap,
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                PositionedDirectional(
                  top: shift,
                  end: shift,
                  width: ornament,
                  height: ornament,
                  child: ExcludeSemantics(
                    // The pattern fades out from the corner.
                    child: ShaderMask(
                      blendMode: BlendMode.dstIn,
                      shaderCallback: (rect) => const RadialGradient(
                        colors: [Colors.white, Colors.transparent],
                        stops: [.45, 1],
                      ).createShader(rect),
                      child: ClipRect(child: CustomPaint(painter: painter)),
                    ),
                  ),
                ),
                if (inset && !look.isHandasi)
                  const Positioned.fill(child: LookCardInset()),
                if (band && look.isMakhtuta)
                  const PositionedDirectional(
                    start: 0,
                    end: 0,
                    bottom: 0,
                    child: ExcludeSemantics(child: TazhibBand(height: 6)),
                  ),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The outer frame shared by the cards in each interface style.
RoundedRectangleBorder lookCardShape(BuildContext context) {
  final look = context.look;
  final side = switch (look.style) {
    InterfaceStyle.makhtuta => BorderSide(color: look.gold, width: 1.4),
    InterfaceStyle.layli => BorderSide(color: look.gold.withValues(alpha: .45)),
    InterfaceStyle.handasi => BorderSide(
      color: look.night ? look.line : look.ink.withValues(alpha: .06),
    ),
  };
  return RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(look.radius),
    side: side,
  );
}

/// The inner gold rule of a manuscript or golden-night card.
class LookCardInset extends StatelessWidget {
  const LookCardInset({super.key});

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    return IgnorePointer(
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(
              color: look.gold.withValues(alpha: look.isMakhtuta ? .5 : .22),
            ),
            borderRadius: BorderRadius.circular(
              look.isMakhtuta ? 2 : math.max(look.radius - 4, 2),
            ),
          ),
        ),
      ),
    );
  }
}

/// A card's name in the look's heading face: Aref Ruqaa (مخطوطة, ليلي
/// ذهبي) draws smaller than the interface face at one size, so it takes
/// [ruqaa] where the interface face takes [size].
TextStyle lookCardName(
  BuildContext context, {
  required double size,
  required double ruqaa,
  FontWeight weight = FontWeight.w700,
}) {
  final look = context.look;
  final arabic = Localizations.localeOf(context).languageCode == 'ar';
  final head = arabic && look.headFont != null;
  return TextStyle(
    fontFamily: head ? look.headFont : null,
    fontWeight: head ? null : weight,
    fontSize: head ? ruqaa : size,
    height: 1.2,
    color: look.ink,
  );
}

/// A soft round halo behind an emblem (the home's medallions): the
/// look's colour glowing from the centre, ringed by a hairline (dashed in
/// مخطوطة).
class LookHalo extends StatelessWidget {
  const LookHalo({super.key, required this.size, required this.child});

  final double size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    final ring = look.isHandasi ? look.accent : look.gold;
    return CustomPaint(
      painter: _HaloRing(
        ring.withValues(alpha: look.night ? .40 : .30),
        dashed: look.isMakhtuta,
      ),
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              ring.withValues(alpha: look.night ? .20 : .13),
              ring.withValues(alpha: 0),
            ],
            stops: const [0, .7],
          ),
        ),
        child: child,
      ),
    );
  }
}

class _HaloRing extends CustomPainter {
  _HaloRing(this.color, {required this.dashed});

  final Color color;
  final bool dashed;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final rect = (Offset.zero & size).deflate(.5);
    if (!dashed) {
      canvas.drawOval(rect, paint);
      return;
    }
    const dashes = 36;
    const sweep = 2 * math.pi / dashes;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(rect, i * sweep, sweep * .55, false, paint);
    }
  }

  @override
  bool shouldRepaint(_HaloRing o) => o.color != color || o.dashed != dashed;
}

/// The settings' section card: the emblem, the name at the foot and what
/// the section holds.
class LookTile extends StatelessWidget {
  const LookTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.hint,
    this.hintLines = 2,
    this.large = false,
    this.inkKey,
  });

  final IconData icon;
  final String title;
  final String? hint;

  /// Lines kept for [hint], so every card's title sits on the same line.
  final int hintLines;
  final VoidCallback onTap;

  /// Larger text (elderly mode).
  final bool large;

  /// The key of the tappable area (tests find the card by it).
  final Key? inkKey;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    final hint = this.hint;
    final hintSize = large ? 14.0 : 12.0;
    return LookCard(
      inkKey: inkKey,
      label: hint == null ? title : spokenMeta('$title · $hint'),
      onTap: onTap,
      band: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LookEmblem(icon),
            const Spacer(),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: lookCardName(
                context,
                size: large ? 20 : 16,
                ruqaa: large ? 22 : 18,
              ),
            ),
            if (hint != null) ...[
              const SizedBox(height: 2),
              SizedBox(
                height:
                    MediaQuery.textScalerOf(context).scale(hintSize) *
                    1.35 *
                    hintLines,
                child: Align(
                  alignment: AlignmentDirectional.topStart,
                  child: MetaText(
                    hint,
                    maxLines: hintLines,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: hintSize,
                      height: 1.35,
                      color: look.sub,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
