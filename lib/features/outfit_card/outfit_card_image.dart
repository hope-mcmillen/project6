import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/data/models.dart';
import 'outfit_card.dart';

/// Turns the on-screen card under [cardKey] into PNG bytes.
typedef CaptureOutfitCard = Future<Uint8List> Function(
  BuildContext context,
  GlobalKey cardKey,
  List<ClothingItem> items,
);

/// Hands a PNG of the card to the phone's share sheet.
///
/// [origin] anchors the share popover on iPads; phones ignore it.
typedef ShareOutfitImage = Future<void> Function(
  Uint8List png, {
  required String text,
  Rect? origin,
});

/// The card could not be turned into an image.
class OutfitCardCaptureException implements Exception {
  const OutfitCardCaptureException(this.message);

  final String message;

  @override
  String toString() => 'OutfitCardCaptureException: $message';
}

/// Pixel ratio that turns [OutfitCard.size] into a 1080 × 1350 image.
const outfitCardPixelRatio = 3.0;

/// Waits for every item photo to decode, then captures the card.
///
/// Throws an [OutfitCardCaptureException] if the card is not on screen or
/// cannot be encoded.
Future<Uint8List> captureOutfitCard(
  BuildContext context,
  GlobalKey cardKey,
  List<ClothingItem> items,
) async {
  // A photo that fails to load is drawn as a placeholder icon instead, so
  // its error does not need to stop the capture.
  await Future.wait([
    for (final item in items.take(OutfitCard.maxItems))
      precacheImage(OutfitCard.photoFor(item), context, onError: (_, _) {}),
  ]);
  // Let newly decoded photos paint before reading the layer.
  final binding = WidgetsBinding.instance;
  if (binding.hasScheduledFrame) await binding.endOfFrame;

  final boundary = cardKey.currentContext?.findRenderObject();
  if (boundary is! RenderRepaintBoundary) {
    throw const OutfitCardCaptureException('The card is not on screen.');
  }
  final image = await boundary.toImage(pixelRatio: outfitCardPixelRatio);
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (data == null) {
      throw const OutfitCardCaptureException('The card could not be encoded.');
    }
    return data.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}

/// File name for the shared image. It is reused so old cards never pile up
/// in the phone's temporary folder.
const outfitCardFileName = 'fitcheck-outfit.png';

/// Saves [png] to the temporary folder and opens the share sheet with it.
Future<void> shareOutfitImage(
  Uint8List png, {
  required String text,
  Rect? origin,
}) async {
  final folder = await getTemporaryDirectory();
  final file = File('${folder.path}/$outfitCardFileName');
  await file.writeAsBytes(png, flush: true);
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile(file.path, mimeType: 'image/png')],
      text: text,
      sharePositionOrigin: origin,
    ),
  );
}

/// The caption sent with the image, for apps that keep text.
String outfitShareText(Outfit outfit) {
  final occasion = outfit.occasion.trim().toLowerCase();
  final what = occasion.isEmpty ? 'My outfit' : 'My $occasion outfit';
  return '$what, picked from my own closet with FitCheck AI.';
}
