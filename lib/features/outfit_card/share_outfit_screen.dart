import 'package:flutter/material.dart';

import '../../core/data/models.dart';
import '../../core/logging/app_log.dart';
import 'outfit_card.dart';
import 'outfit_card_image.dart';

/// Shows the outfit card as it will be shared, with one button to share it.
class ShareOutfitScreen extends StatefulWidget {
  const ShareOutfitScreen({
    required this.outfit,
    required this.items,
    this.capture = captureOutfitCard,
    this.share = shareOutfitImage,
    super.key,
  });

  final Outfit outfit;

  /// The outfit's pieces, in the order the card shows them.
  final List<ClothingItem> items;

  final CaptureOutfitCard capture;
  final ShareOutfitImage share;

  @override
  State<ShareOutfitScreen> createState() => _ShareOutfitScreenState();
}

class _ShareOutfitScreenState extends State<ShareOutfitScreen> {
  static const _screen = 'Share outfit';
  static const _failedMessage =
      "Couldn't create the outfit image. Please try again.";

  final _cardKey = GlobalKey();
  final _buttonKey = GlobalKey();
  bool _sharing = false;

  Future<void> _shareCard() async {
    AppLog.tap('Share image', screen: _screen);
    setState(() => _sharing = true);
    try {
      final png = await widget.capture(context, _cardKey, widget.items);
      if (!mounted) return;
      await widget.share(
        png,
        text: outfitShareText(widget.outfit),
        origin: _buttonRect(),
      );
      AppLog.ui('Outfit card handed to the share sheet');
    } on Exception catch (error) {
      _showFailure(error);
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  void _showFailure(Exception error) {
    AppLog.ui('Outfit card share failed: $error');
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text(_failedMessage)));
  }

  /// Where the share button is on screen, so iPads anchor the popover to it.
  Rect? _buttonRect() {
    final box = _buttonKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(_screen)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: FittedBox(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.18),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: RepaintBoundary(
                        key: _cardKey,
                        child: OutfitCard(
                          outfit: widget.outfit,
                          items: widget.items,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: _buttonKey,
                  onPressed: _sharing ? null : _shareCard,
                  icon: _sharing
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.share),
                  label: Text(_sharing ? 'Preparing image…' : 'Share image'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
