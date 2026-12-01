import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/data/models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_logo.dart';

/// A poster-style image of one outfit, sized to be captured and shared.
///
/// The card is always drawn in the light palette at a fixed 4:5 size, so the
/// shared image looks the same whatever the phone's theme or text size.
class OutfitCard extends StatelessWidget {
  const OutfitCard({required this.outfit, required this.items, super.key});

  /// Logical size of the card. Captured at 3× it is 1080 × 1350 pixels, the
  /// portrait size most photo apps accept without cropping.
  static const size = Size(360, 450);

  /// The most items the grid shows. Outfits are usually 3–5 pieces.
  static const maxItems = 6;

  /// The image the card draws for [item]. Capturing code precaches the same
  /// provider so every photo is decoded before the card becomes an image.
  static ImageProvider photoFor(ClothingItem item) =>
      ResizeImage.resizeIfNeeded(720, null, FileImage(File(item.photoPath)));

  /// "black shoes", or an empty string if the item has no tags.
  static String itemLabel(ClothingItem item) =>
      '${item.tags.color} ${item.tags.category}'.trim();

  /// The outfit's pieces as one line, for screen readers and share text.
  static String describe(List<ClothingItem> items) =>
      items.map(itemLabel).where((label) => label.isNotEmpty).join(', ');

  final Outfit outfit;

  /// The outfit's pieces, in the order they should appear.
  final List<ClothingItem> items;

  @override
  Widget build(BuildContext context) {
    final shown = items.take(maxItems).toList();
    final occasion = outfit.occasion.trim();
    final reason = outfit.reason.trim();
    final pieces = describe(shown);
    return Theme(
      data: buildAppTheme(Brightness.light),
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
        child: Builder(
          builder: (context) {
            final text = Theme.of(context).textTheme;
            return Semantics(
              container: true,
              image: true,
              label: [
                occasion.isEmpty ? 'Outfit card' : 'Outfit card for $occasion',
                if (pieces.isNotEmpty) pieces,
              ].join(': '),
              child: ExcludeSemantics(
                child: SizedBox.fromSize(
                  size: size,
                  child: CustomPaint(
                    painter: const _GridPaperPainter(),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _Header(occasion: occasion, text: text),
                          const SizedBox(height: 14),
                          _Headline(text: text),
                          const SizedBox(height: 22),
                          Expanded(
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Positioned.fill(
                                  child: _ItemGrid(items: shown, text: text),
                                ),
                                const Positioned(
                                  top: -24,
                                  right: -12,
                                  child: _AiPickSticker(),
                                ),
                              ],
                            ),
                          ),
                          if (reason.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            Text(
                              reason,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: text.bodyMedium?.copyWith(
                                color: FitColors.ink,
                                height: 20 / 14,
                              ),
                            ),
                          ],
                          const SizedBox(height: 10),
                          Text(
                            'Picked from my own closet',
                            style: text.bodySmall?.copyWith(
                              color: FitColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.occasion, required this.text});

  final String occasion;
  final TextTheme text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const AppLogo(size: 32),
        const SizedBox(width: 8),
        Text(
          'FitCheck AI',
          style: text.titleMedium?.copyWith(
            color: FitColors.ink,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(width: 12),
        if (occasion.isNotEmpty)
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: FitColors.ink,
                    width: fitBorderWidth,
                  ),
                ),
                child: Text(
                  occasion,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelMedium?.copyWith(
                    color: FitColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// "FOUND MY FIT", with FIT on a tomato pill like the logo's found word.
class _Headline extends StatelessWidget {
  const _Headline({required this.text});

  final TextTheme text;

  @override
  Widget build(BuildContext context) {
    final style = text.displaySmall?.copyWith(
      color: FitColors.ink,
      fontSize: 34,
      height: 1,
      fontWeight: FontWeight.w900,
    );
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          Text('FOUND MY ', style: style),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
            decoration: BoxDecoration(
              color: FitColors.tomato,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: FitColors.ink, width: fitBorderWidth),
            ),
            child: Text('FIT', style: style),
          ),
        ],
      ),
    );
  }
}

/// Item tiles sharing ink grid lines, like the poster's letter grid.
class _ItemGrid extends StatelessWidget {
  const _ItemGrid({required this.items, required this.text});

  final List<ClothingItem> items;
  final TextTheme text;

  /// 1 item fills the grid, 2 or 4 sit in two columns, and 3, 5 or 6 in three.
  static int columnsFor(int count) => switch (count) {
    <= 1 => 1,
    2 || 4 => 2,
    _ => 3,
  };

  @override
  Widget build(BuildContext context) {
    final columns = columnsFor(items.length);
    final rows = math.max((items.length / columns).ceil(), 1);

    Widget cell(int index) => Expanded(
      child: ColoredBox(
        color: FitColors.card,
        child: index < items.length
            ? _ItemTile(items[index], text)
            : const SizedBox.expand(),
      ),
    );

    // The ink background shows through the gaps between tiles as grid lines.
    return Container(
      padding: const EdgeInsets.all(fitBorderWidth),
      color: FitColors.ink,
      child: Column(
        children: [
          for (var row = 0; row < rows; row++) ...[
            if (row > 0) const SizedBox(height: fitBorderWidth),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var col = 0; col < columns; col++) ...[
                    if (col > 0) const SizedBox(width: fitBorderWidth),
                    cell(row * columns + col),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile(this.item, this.text);

  final ClothingItem item;
  final TextTheme text;

  @override
  Widget build(BuildContext context) {
    final label = OutfitCard.itemLabel(item);
    return Padding(
      padding: const EdgeInsets.all(6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Image(
              image: OutfitCard.photoFor(item),
              fit: BoxFit.contain,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => const Center(
                child: Icon(Icons.checkroom, color: FitColors.muted, size: 32),
              ),
            ),
          ),
          if (label.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: text.labelSmall?.copyWith(
                color: FitColors.ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The style guide's yellow "AI pick" starburst, rotated about −8°.
class _AiPickSticker extends StatelessWidget {
  const _AiPickSticker();

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -8 * math.pi / 180,
      child: CustomPaint(
        painter: const _StarburstPainter(),
        child: SizedBox.square(
          dimension: 64,
          child: Center(
            child: Text(
              'AI\nPICK',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: FitColors.ink,
                fontWeight: FontWeight.w900,
                height: 1.05,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StarburstPainter extends CustomPainter {
  const _StarburstPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const points = 14;
    final center = size.center(Offset.zero);
    final outer = size.shortestSide / 2;
    final inner = outer * 0.8;
    final path = Path();
    for (var i = 0; i < points * 2; i++) {
      final radius = i.isEven ? outer : inner;
      final angle = i * math.pi / points - math.pi / 2;
      final x = center.dx + math.cos(angle) * radius;
      final y = center.dy + math.sin(angle) * radius;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas
      ..drawPath(path, Paint()..color = FitColors.sun)
      ..drawPath(
        path,
        Paint()
          ..color = FitColors.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(_StarburstPainter oldDelegate) => false;
}

/// Paper with faint word-search grid lines behind the card.
class _GridPaperPainter extends CustomPainter {
  const _GridPaperPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = FitColors.paper);
    const step = 30.0;
    final line = Paint()
      ..color = FitColors.hairline
      ..strokeWidth = 1;
    for (var x = step; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
    }
    for (var y = step; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
  }

  @override
  bool shouldRepaint(_GridPaperPainter oldDelegate) => false;
}
